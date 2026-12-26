class_name Net extends Node
## A party of two to four. Everyone hears everything; the lowest dice roll keeps the monsters.
const VER := 5
signal changed
signal zone(z: Dictionary)
signal lost(why: String)
var id := 0; var w: World; var peers: Array = []; var bufs: Array = []; var srv: TCPServer; var relay := false; var known := {}; var expect := 2; var settled := false; var t := 0.0; var te := 0.0; var cur_zone := {}; var up := false; var closed := false; var age := 0.0; var hi_t := 0.0; var bytes := 0; var mates := {}; var ws: WebSocketPeer; var code := ""; var sen := 0; var sens := {}
func _init() -> void: randomize(); id = randi_range(1, 1 << 30)
func listen(port: int, n: int) -> bool: relay = true; expect = n; srv = TCPServer.new(); id = 1; return srv.listen(port) == OK
func dial(addr: String, port: int, n: int) -> void: expect = n; var p := StreamPeerTCP.new(); p.connect_to_host(addr, port); peers.append(p); bufs.append(PackedByteArray())
func dial_ws(url: String, c: String, lead: bool) -> void:
	code = c; expect = 2; id = randi_range(1, 900) if lead else randi_range(1000, 1 << 30); ws = WebSocketPeer.new(); ws.inbound_buffer_size = 1 << 20; ws.outbound_buffer_size = 1 << 20; ws.connect_to_url("%s/party?code=%s" % [url, c]); bufs.append(PackedByteArray())
func is_host() -> bool: # whoever has been here longest; the lowest roll breaks a tie
	for k in known: if before(k): return false
	return true
func leader() -> int: # whose quest it is. The same one who keeps the monsters
	var b := id
	for k in known: if before(k) and (b == id or sens.get(k, 0) < sens.get(b, 0) or sens.get(k, 0) == sens.get(b, 0) and k < b): b = k
	return b
func give_lead(to: int) -> void: # the leader hands it over, and nobody else can
	if not is_host() or not known.has(to): return
	var v := sen
	for k in sens: v = mini(v, int(sens[k]))
	send({"k": "lead", "to": to, "v": v - 1}); crown(to, v - 1)
func crown(to: int, v: int) -> void:
	var led := is_host()
	if to == id: sen = v
	elif known.has(to): sens[to] = v
	if is_host() and not led and w.L: w.adopt(); te = 0.0
	hi_t = 0.0; lead.emit(leader()); changed.emit()
signal lead(id: int)
func before(k: int) -> bool: var a: int = sens.get(k, 0); return a < sen or (a == sen and k < id)
func hello() -> Dictionary: return {"k": "hi", "v": VER, "n": w.H.n, "l": w.H.l, "w": w.S.get("w", "s"), "c": w.H.cls, "sen": sen, "in": settled, "q": w.own_q(), "u": P.uid(), "vc": vc, "vg": vg}
var vc := 0; var vg := 0 # my voice: off, listening or talking, and how much I have heard
func send(d: Dictionary) -> void:
	if closed: return
	d["f"] = id; raw(pack(d), -1)
func pack(d: Dictionary) -> PackedByteArray:
	var b := squash(d); var o := PackedByteArray(); o.resize(5); o.encode_u32(0, b.size()); return o + b
static func squash(d: Dictionary) -> PackedByteArray:
	var b := var_to_bytes(d); if b.size() <= 500: return PackedByteArray([0]) + b
	var h := PackedByteArray(); h.resize(5); h[0] = 1; h.encode_u32(1, b.size()); return h + b.compress(FileAccess.COMPRESSION_ZSTD)
static func unsquash(b: PackedByteArray):
	if b.size() < 5: return null
	if b[0] == 0: return bytes_to_var(b.slice(1))
	var n := b.decode_u32(1); if n > 2000000: return null
	return bytes_to_var(b.slice(5).decompress(n, FileAccess.COMPRESSION_ZSTD))
static func clean(s: String) -> String: # one line, nothing odd in it
	var o := ""
	for i in mini(s.length(), 120): var c := s.unicode_at(i); if c >= 32 and c != 127 and not (c >= 0x200b and c <= 0x202e) and not (c >= 0x2060 and c <= 0x206f): o += s[i]
	return o.strip_edges()
func raw(b: PackedByteArray, but: int) -> void:
	bytes += b.size(); if ws and ws.get_ready_state() == WebSocketPeer.STATE_OPEN: ws.put_packet(b)
	for i in peers.size(): if i != but and peers[i].get_status() == StreamPeerTCP.STATUS_CONNECTED: peers[i].put_data(b)
func shut(why := "") -> void:
	if closed: return
	if up: send({"k": "bye"})
	closed = true; if ws: ws.poll(); ws.close()
	for p in peers: p.poll(); p.disconnect_from_host()
	if srv: srv.stop()
	lost.emit(why)
func pump(dt: float) -> void:
	if closed: return
	age += dt; hi_t -= dt
	if srv and srv.is_connection_available(): var p := srv.take_connection(); p.set_no_delay(true); peers.append(p); bufs.append(PackedByteArray())
	for i in peers.size():
		var p: StreamPeerTCP = peers[i]; p.poll(); var st := p.get_status()
		if st == StreamPeerTCP.STATUS_CONNECTED:
			up = true; var n := p.get_available_bytes(); if n > 0: bufs[i] = (bufs[i] as PackedByteArray) + (p.get_data(n)[1] as PackedByteArray)
			read(i)
		elif not relay and (st == StreamPeerTCP.STATUS_ERROR or st == StreamPeerTCP.STATUS_NONE): shut("The party broke up."); return
		if closed: return
	if ws:
		ws.poll(); var st := ws.get_ready_state()
		if st == WebSocketPeer.STATE_OPEN:
			up = true
			while ws.get_available_packet_count() > 0: bufs[0] = (bufs[0] as PackedByteArray) + ws.get_packet()
			read(0); if closed: return
		elif st == WebSocketPeer.STATE_CLOSED: shut("The party is full or gone." if not up else "The party broke up."); return
	if up and hi_t <= 0.0: hi_t = 1.0 if not settled else 3.0; send(hello())
	for k in known.keys(): known[k] += dt; if known[k] > 9.0: drop(k)
	if closed: return
	if not settled and known.size() >= expect - 1 and age > 0.4: settled = true; changed.emit()
	if not settled and age > (45.0 if code == "" else 120.0): shut("Nobody came."); return
	if settled and not cur_zone.is_empty() or settled and not is_host():
		t -= dt
		if t <= 0.0 and w.me.has("p"): t = 0.075; send({"k": "p", "x": w.me.p.x, "y": w.me.p.y, "d": w.me.dir, "a": w.me.an, "h": w.me.hp, "m": w.S.maxhp, "l": w.H.l, "w": w.S.w, "q": w.lk, "s": w.shard.id if w.sh() else -1})
		te -= dt
		if te <= 0.0 and is_host() and not w.sh(): te = 0.1; var s = w.snap(); if s.a.size(): send(s)
func read(i: int) -> void:
	var b: PackedByteArray = bufs[i]; var at := 0
	while b.size() - at >= 5:
		var n := b.decode_u32(at); if n > 2000000: shut("The connection sent something odd."); return
		if b.size() - at < 5 + n: break
		var c := b.slice(at + 5, at + 5 + n); if relay: raw(b.slice(at, at + 5 + n), i)
		at += 5 + n; var d = unsquash(c); if d is Dictionary and d.has("k") and d.has("f"): hear(d)
		if closed: return
	bufs[i] = b.slice(at)
func drop(k: int) -> void:
	var led := before(k); known.erase(k); mates.erase(k); sens.erase(k)
	if led and is_host() and w.L: w.adopt()
	changed.emit(); if known.is_empty() and code == "": shut("Everyone else has left.")
func hear(d: Dictionary) -> void:
	var f := int(d.f); if f == id: return
	if d.k == "bye": if known.has(f): drop(f); return
	if d.k == "hi":
		if d.v != VER: shut("Your friend has a different version of the game."); return
		if P.is_blocked(str(d.get("u", ""))): shut("You left. Someone you blocked was in that party."); return
		var fresh := not known.has(f); known[f] = 0.0; sens[f] = int(d.get("sen", 0))
		if not settled and bool(d.get("in", false)) and sen <= int(d.get("sen", 0)): sen = int(d.get("sen", 0)) + 1; settled = true; hi_t = 0.0; changed.emit() # they were already on the road: I follow
		if not mates.has(f): mates[f] = {"p": Vector2(-50, -50), "net": Vector2(-50, -50), "dir": 0, "an": "i", "ft": 0.0, "atk": 0.0, "hp": 1.0, "mhp": 1.0, "sid": -1, "e": 0, "et": 0.0}
		mates[f].merge({"u": str(d.get("u", "")).left(24), "n": P.soft(clean(str(d.n))).left(16), "l": d.l, "w": d.w, "c": d.c, "q": w.safe_q(d.get("q"))}, true)
		if d.has("vc"): mates[f]["vc"] = clampi(int(d.vc), 0, 2); mates[f]["vg"] = int(d.get("vg", 0))
		if fresh: hi_t = 0.0; changed.emit(); if is_host() and not cur_zone.is_empty(): send(cur_zone)
		return
	if not known.has(f): return
	known[f] = 0.0; var o: Dictionary = mates[f]
	match d.k:
		"p":
			var q := Vector2(d.x, d.y); if o.net.x < -40 or o.net.distance_to(q) > 6: o.p = q
			o.sid = int(d.get("s", -1)); o.net = q; o.hp = d.h; o.mhp = d.m; o.l = d.l; o.w = d.w if D.WPN.has(d.w) else "s"; o["lk"] = P.safe_look(d.get("q"))
			if o.atk <= 0.0: o.dir = int(d.d) & 7; if o.an != d.a: o.an = d.a; o.ft = 0.0
		"lead": if f == leader(): crown(int(d.to), int(d.v))
		"chat": w.chat.emit(f, str(o.n), P.soft(clean(str(d.get("s", "")))))
		"tr": if int(d.get("to", 0)) == id and w.ui: w.ui.trade_msg(f, d)
		"z": if before(f): cur_zone = d; zone.emit(d)
		_: if not w.sh(): w.hear(d, f, id)
