class_name Shard extends Node
## The open world, shared. One copy of an area holds up to forty travellers; this keeps you in touch with them.
signal joined
signal lost
signal asked(d: Dictionary)
var w: World; var url := ""; var ws: WebSocketPeer; var id := 0; var room := 0; var ok := false; var folk := {}; var t := 0.0; var te := 0.0; var age := 0.0; var want: Array = []; var retry := 0.0; var last := []; var bytes := 0; var claims := {}
const WC := ["s", "a", "t", "n", "d", "c", "b", "x"]
const CC := ["warrior", "sorcerer", "rogue", "archer"]
func has() -> bool: return url != ""
func go(area: int, tier: int, r := -1) -> void:
	leave(); if not has(): return
	want = [area, tier, r]; ws = WebSocketPeer.new(); ws.inbound_buffer_size = 1 << 20; ws.outbound_buffer_size = 1 << 20; ws.max_queued_packets = 4096; age = 0.0
	if ws.connect_to_url("%s/zone?area=%d&tier=%d%s" % [url, area, tier, "&room=%d" % r if r >= 0 else ""]) != OK: fail()
func leave() -> void:
	if ws: ws.close(); ws = null
	ok = false; folk.clear(); claims.clear(); want = []
func fail() -> void: ws = null; var was := ok; ok = false; folk.clear(); retry = 12.0; if was or age < 99: lost.emit()
func say(d: Dictionary) -> void: if ok: ws.send_text(JSON.stringify(d))
func bin(kind: int, to: int, d: Dictionary) -> void:
	if not ok: return
	var h := PackedByteArray(); h.resize(5); h[0] = kind; h.encode_u32(1, to); var b := h + Net.squash(d); if b.size() < 24000: bytes += b.size(); ws.put_packet(b)
func near(d: Dictionary) -> void:
	for k in folk: if (folk[k].p as Vector2).distance_to(w.me.p) < 32.0: bin(1, 0, d); return
func to(k: int, d: Dictionary) -> void: bin(2, k, d)
func claim(i: int) -> void: if not claims.has(i): claims[i] = w.T; say({"k": "claim", "i": i})
func count(i: int, n: int, free := false) -> void:
	var d := {"k": "count", "i": i, "n": n}
	if free: d["free"] = 1
	say(d)
func pump(dt: float) -> void:
	if ws == null:
		if want.size(): retry -= dt; if retry <= 0.0: var q := want; go(q[0], q[1], q[2])
		return
	ws.poll(); age += dt; var st := ws.get_ready_state()
	if st == WebSocketPeer.STATE_CLOSED or (st == WebSocketPeer.STATE_CONNECTING and age > 9.0): fail(); return
	if st != WebSocketPeer.STATE_OPEN: return
	while ws and ws.get_available_packet_count() > 0:
		var b := ws.get_packet()
		if ws.was_string_packet():
			var j = JSON.parse_string(b.get_string_from_utf8())
			if j is Dictionary: hear(j)
		elif b.size() > 5:
			var f := b.decode_u32(0); var d = Net.unsquash(b.slice(4))
			if d is Dictionary and d.has("k") and folk.has(f):
				if d.k == "ask": asked.emit({"n": folk[f].n, "l": folk[f].l, "code": str(d.get("code", "")).left(16)})
				else: w.hear(d, f, id)
	if not ok or not w.me.has("p"): return
	t -= dt
	if t <= 0.0:
		t = 0.2; var now := [snappedf(w.me.p.x, 0.05), snappedf(w.me.p.y, 0.05), w.me.dir, 3 if w.me.hp <= 0 else {"i": 0, "w": 1}.get(w.me.an, 2), WC.find(w.S.w), int(w.H.l)]
		if now != last: last = now; say({"k": "p", "x": now[0], "y": now[1], "d": now[2], "a": now[3], "w": now[4], "l": now[5]})
	te -= dt
	if te <= 0.0: te = 0.125; var s = w.snap(); if s.a.size(): near(s)
func hear(d: Dictionary) -> void:
	match str(d.get("k", "")):
		"you": id = int(d.id); room = int(d.room); ok = true; last = []; ws.send_text(JSON.stringify({"k": "hi", "n": w.H.n, "c": CC.find(w.H.cls), "w": WC.find(w.S.w), "l": int(w.H.l), "g": GC.who.left(20), "x": w.me.p.x, "y": w.me.p.y})); joined.emit()
		"all": for r in d.a: if int(r[0]) != id: born(r)
		"t":
			for r in d.b: if int(r[0]) != id: born(r)
			for r in d.m: if folk.has(int(r[0])): move(folk[int(r[0])], r, 1)
		"bye": var k := int(d.id); if folk.has(k): w.farewell(k); folk.erase(k)
		"claim": claims.erase(int(d.i)); w.claimed(d)
func born(r: Array) -> void:
	var p := Vector2(r[3], r[4]); var o := {"n": str(r[1]).left(12), "c": CC[clampi(int(r[2]), 0, 3)], "p": p, "net": p, "dir": 0, "an": "i", "ft": 0.0, "atk": 0.0, "hp": 1.0, "mhp": 1.0, "e": 0, "et": 0.0, "g": str(r[10]).left(20) if r.size() > 10 else ""}; folk[int(r[0])] = o; move(o, r, 3)
func move(o: Dictionary, r: Array, i: int) -> void:
	var p := Vector2(r[i], r[i + 1]); if (o.net as Vector2).distance_to(p) > 7: o.p = p
	o.net = p; o.w = WC[clampi(int(r[i + 4]), 0, 7)]; o.l = int(r[i + 5]); var a := int(r[i + 3]); o.hp = 0.0 if a == 3 else 1.0
	if o.atk <= 0.0: o.dir = int(r[i + 2]) & 7; var an: String = ["i", "w", "i", "d"][clampi(a, 0, 3)]; if an != o.an: o.an = an; o.ft = 0.0
	if int(r[i + 6]) > 0: o.e = int(r[i + 6]); o.et = 3.0
