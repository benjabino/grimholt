class_name Cloud extends Node
## A shelf everyone shares, kept by Apple (ios/plugins/gc/cloud_core.h): open parties, the market, reports.
## The parties themselves stay between the phones; only the notice on the wall is here.
const OLD := 130          # seconds until a notice nobody renews is ignored
const MOST := 8           # things one player may have for sale
const CUT := 0.05         # what the market keeps
var m; var w: World; var _busy := false
static var mock := ""     # a folder that plays the part of iCloud in the tests
static func here() -> bool: return mock != "" or OS.get_environment("GH_CK_HERE") == "1"
func ask(op: String, more := {}, wait := 14.0) -> Dictionary:
	if not here(): return {"error": "off"}
	while _busy: await get_tree().process_frame
	_busy = true; var got := {"error": "net"}
	if mock != "": await get_tree().create_timer(0.15).timeout; got = play_(op, more)
	else:
		var n := int(Time.get_ticks_usec() % 1000000000) + 1; var q: Dictionary = more.duplicate(); q["op"] = op; q["n"] = n; OS.set_environment("GH_CK_CMD", JSON.stringify(q)); var end := Time.get_ticks_msec() + int(wait * 1000.0)
		while Time.get_ticks_msec() < end:
			await get_tree().process_frame
			var raw := OS.get_environment("GH_CK_OUT"); if raw == "" or not raw.contains(str(n)): continue
			var d = JSON.parse_string(raw)
			if d is Dictionary and int(d.get("n", 0)) == n: got = d; break
	_busy = false; return got
static func words(d: Dictionary) -> String:
	return {"signin": "Sign in to iCloud in your iPhone's Settings first.", "late": "Someone was faster.", "gone": "That is no longer there.", "busy": "Too many people at once. Try again in a moment.", "setup": "This is not switched on yet.", "off": "This is not switched on yet."}.get(str(d.get("error", "")), "No connection. Try again.")
# ------------------------------------------------------------ open parties
var open := false; var code := 0; var listed := false; var beat := 0.0; var seen_n := -1; var meet_t := 0.0; var joining := 0.0; var who := ""; var folk: Array = []; var state := ""
func can_open() -> bool: return m.net == null or m.net.is_host()
func open_party(on: bool) -> void:
	if on == open: return
	open = on; w.sfx("quest" if on else "close", -5)
	if on: code = randi_range(10000, 1900000000); beat = 0.0; seen_n = -1; meet_t = 0.0; m.party_say = "Your party is open. Anyone can join."
	else: close_()
func close_() -> void:
	open = false; m.party_unmeet()
	if listed: listed = false; ask("del", {"id": "p_" + P.uid()})
func _process(dt: float) -> void:
	if joining > 0.0:
		joining -= dt
		if m.net != null and m.net.settled: joining = 0.0
		elif joining <= 0.0: m.party_unmeet(); m.party_say = "%s's party did not answer. Try another." % who; state = m.party_say
	if not open: return
	if w.attract or not can_open(): close_(); return
	var n: int = w.party(); meet_t -= dt; beat -= dt
	if n >= 4:
		if listed: listed = false; m.party_unmeet(); ask("del", {"id": "p_" + P.uid()})
		seen_n = n; return
	if not m.meeting and meet_t <= 0.0: meet_t = 6.0; m.party_meet(code, "Your party is open. Anyone can join.")
	if beat <= 0.0 or n != seen_n or not listed:
		beat = 50.0; seen_n = n; listed = true; put_()
func put_() -> void:
	var r := await ask("put", {"type": "Party", "id": "p_" + P.uid(), "f": {"name": P.soft(str(w.H.n)).left(16), "level": int(w.H.l), "area": int(w.L.area) if w.L else 0, "num": w.party(), "code": code, "uid": P.uid(), "ver": Net.VER}})
	if r.has("error") and open: open = false; listed = false; m.party_unmeet(); m.party_say = words(r)
func look() -> void:
	state = "Looking..."; folk = []
	var r := await ask("find", {"type": "Party", "where": [["ver", "=", Net.VER], ["", "young", OLD]], "by": "age", "up": false, "most": 40})
	if r.has("error"): state = words(r); return
	folk = (r.rows as Array).filter(func(q): return str(q.get("uid", "")) != P.uid() and not P.is_blocked(str(q.get("uid", ""))) and int(q.get("num", 4)) < 4)
	folk.sort_custom(func(a, b): return absi(int(a.get("level", 1)) - int(w.H.l)) < absi(int(b.get("level", 1)) - int(w.H.l))); state = "" # closest to your own level first
func join(q: Dictionary) -> void:
	if open: close_()
	if m.net: m.party_leave()
	who = P.soft(Net.clean(str(q.get("name", "")))); joining = 35.0; state = "Joining %s..." % who; m.party_meet(int(q.get("code", 0)), "Joining %s..." % who)
# ------------------------------------------------------------ reports
func report(o: Dictionary, why: String, said: Array) -> void:
	var r := await ask("put", {"type": "Report", "id": "r_%s_%d" % [P.uid(), int(Time.get_unix_time_from_system())], "new": true, "f": {"about": str(o.get("u", "")), "name": str(o.get("n", "")), "why": why, "words": " / ".join(said).left(600), "who": P.uid()}})
	w.feed.emit(words(r) if r.has("error") else "Reported. Thank you.", UI.RED if r.has("error") else UI.GOLD)
# ------------------------------------------------------------ the market
var rows: Array = []; var mine: Array = []; var mstate := ""; var got_mine := false
func away() -> Array:
	if not P.d.has("away"): P.d["away"] = []
	return P.d.away
func home(it: Dictionary) -> void: if not P.put(w.H.bag, it): P.d.stash.append(it)
func sell(it: Dictionary, price: int) -> void: # it leaves the bag first, and comes back if the market never heard
	if mine.filter(func(q): return int(q.get("sold", 0)) == 0).size() >= MOST: w.feed.emit("Only %d things at a time" % MOST, UI.RED); return
	w.H.bag.erase(it); away().append(it); P.save(); var js := it.duplicate(true); for k in ["gx", "gy", "ro", "pg", "new", "id"]: js.erase(k)
	var r := await ask("put", {"type": "Sale", "id": "s_%s_%d" % [P.uid(), randi()], "new": true, "f": {"item": JSON.stringify(js), "name": str(it.n).left(40), "kind": it.k, "level": int(it.l), "rar": int(it.r), "price": price, "seller": P.uid(), "buyer": "", "sold": 0}})
	away().erase(it)
	if r.has("error"): home(it); w.feed.emit(words(r), UI.RED)
	else: w.sfx("sell"); w.feed.emit("%s is up for sale" % it.n, UI.GOLD); collect()
	P.save()
func collect() -> void: # what of mine is out there, and has anyone paid
	var r := await ask("find", {"type": "Sale", "where": [["seller", "=", P.uid()]], "by": "age", "up": false, "most": 40}); if r.has("error"): mstate = words(r); return
	mine = (r.rows as Array).filter(func(q): return int(q.get("sold", 0)) < 2); got_mine = true; mstate = ""
	for q in mine.duplicate():
		if int(q.get("sold", 0)) != 1: continue
		var x := await ask("del", {"id": q.id}); mine.erase(q)
		if x.has("error"): continue # next time
		var g := int(int(q.price) * (1.0 - CUT)); P.d.gold += g; P.save(); w.banner.emit("Sold", "%s,  +%s gold" % [str(q.name), D.num(g)], UI.GOLD); w.sfx("sell")
func browse(kind: String, cheap: bool) -> void:
	mstate = "Looking..."; rows = []; var wh: Array = [["sold", "=", 0]]; if kind != "": wh.append(["kind", "=", kind])
	var r := await ask("find", {"type": "Sale", "where": wh, "by": "price" if cheap else "age", "up": cheap, "most": 60}); if r.has("error"): mstate = words(r); return
	rows = []
	for q in r.rows:
		var it := P.clean(JSON.parse_string(str(q.get("item", "")))); if it.is_empty() or str(q.get("seller", "")) == P.uid() or P.is_blocked(str(q.get("seller", ""))): continue
		q["it"] = it; q["price"] = maxi(1, int(q.get("price", 1))); rows.append(q)
	mstate = ""
func buy(q: Dictionary) -> void:
	if P.d.gold < int(q.price): return
	mstate = "Paying..."; var r := await ask("swap", {"id": q.id, "field": "sold", "from": 0, "f": {"sold": 1, "buyer": P.uid()}}); mstate = ""; rows.erase(q)
	if r.has("error"): w.feed.emit(words(r), UI.RED); return
	P.d.gold -= int(q.price); q.it["new"] = 1; home(q.it); P.save(); w.sfx("sell"); w.sfx("take", -3); w.feed.emit("%s is yours" % q.it.n, UI.GOLD)
func back(q: Dictionary) -> void: # changed my mind. If somebody just bought it, too late
	mstate = "Asking for it back..."; var r := await ask("swap", {"id": q.id, "field": "sold", "from": 0, "f": {"sold": 2}}); mstate = ""
	if r.has("error"): w.feed.emit("It has just been sold" if r.error == "late" else words(r), UI.GOLD if r.error == "late" else UI.RED); collect(); return
	mine.erase(q); var it := P.clean(JSON.parse_string(str(q.get("item", "")))); if it.size(): home(it)
	P.save(); w.sfx("take", -3); await ask("del", {"id": q.id})
# ------------------------------------------------------------ iCloud, played by a folder of files
func play_(op: String, q: Dictionary) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(mock); var path: String = mock + "/" + str(q.get("id", "x")) + ".json"; var now := Time.get_unix_time_from_system()
	var load_ := func(p: String) -> Dictionary: var j = JSON.parse_string(FileAccess.get_file_as_string(p)); return j if j is Dictionary else {}
	var save_ := func(p: String, d: Dictionary) -> void: var f := FileAccess.open(p + ".tmp%d" % OS.get_process_id(), FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close(); DirAccess.rename_absolute(p + ".tmp%d" % OS.get_process_id(), p)
	match op:
		"state": return {"in": true}
		"put":
			if q.get("new", false) and FileAccess.file_exists(path): return {"error": "late"}
			save_.call(path, {"type": q.type, "at": now, "f": q.f}); return {"ok": true}
		"del": if FileAccess.file_exists(path): DirAccess.remove_absolute(path); return {"ok": true}
		"swap":
			if not FileAccess.file_exists(path): return {"error": "gone"}
			var d: Dictionary = load_.call(path); if int(d.f.get(q.field, 0)) != int(q.from): return {"error": "late"}
			d.f.merge(q.f, true); d.at = now; save_.call(path, d); return {"ok": true}
		"find":
			var out: Array = []
			for fn in DirAccess.get_files_at(mock):
				if not fn.ends_with(".json"): continue
				var d: Dictionary = load_.call(mock + "/" + fn); if d.get("type", "") != q.type: continue
				var ok := true
				for c in q.where:
					var v = d.f.get(c[0]); if c[1] == "young": ok = ok and now - d.at < c[2]
					elif c[1] == "=": ok = ok and str(v) == str(c[2]) if v is String else ok and int(v) == int(c[2])
				if ok: var r: Dictionary = d.f.duplicate(); r["id"] = fn.trim_suffix(".json"); r["age"] = int(now - d.at); out.append(r)
			var by: String = q.get("by", ""); var up: bool = q.get("up", false); out.sort_custom(func(a, b): return a[by] < b[by] if up == (by != "age") else a[by] > b[by]); return {"rows": out.slice(0, int(q.most))}
	return {"error": "op"}
