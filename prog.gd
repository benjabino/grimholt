class_name P
## Heroes, items, the shared stash and the save file.
const FILE := "user://grimholt.json"
static var d := {}          # {gold, stash[], heroes[], cur, seen, opt}
static var persist := true
static var rng := RandomNumberGenerator.new()
static func fresh() -> Dictionary: return {"v": 1, "cur_": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "gold": 0, "stash": [], "heroes": [], "cur": -1, "opt": {"snd": 1.0, "mus": 0.7, "shake": 1.0}}
static func boot() -> void:
	rng.randomize(); d = fresh()
	for f in [FILE, FILE + ".bak"]:
		if not FileAccess.file_exists(f): continue
		var j = JSON.parse_string(FileAccess.get_file_as_string(f))
		if j is Dictionary and j.has("heroes"): d.merge(j, true); break
	while d.cur_.size() < CNAME.size(): d.cur_.append(0) # runes that were not known yet
	for h in d.heroes: fix(h)
static func fix(h: Dictionary) -> void:
	var b := blank(h.get("cls", "warrior"), h.get("n", "Nameless"))
	for k in b: if not h.has(k): h[k] = b[k]
static func save() -> void:
	if not persist: return
	var s := JSON.stringify(d); var f := FileAccess.open(FILE + ".tmp", FileAccess.WRITE)
	if f == null: return
	f.store_string(s); f.close()
	var dir := DirAccess.open("user://")
	if dir.file_exists("grimholt.json"): dir.rename("grimholt.json", "grimholt.json.bak")
	dir.rename("grimholt.json.tmp", "grimholt.json")
static func blank(c: String, n: String) -> Dictionary:
	return {"cls": c, "n": n, "l": 1, "xp": 0, "sp": 0, "tree": {}, "bar": [], "wl": {}, "eq": {}, "bag": [], "area": 0, "open": 1, "tier": 0, "tasks": {}, "kills": 0, "found": 0, "time": 0.0, "best": 0}
static func create(c: String, n: String) -> Dictionary:
	var h := blank(c, n)
	h.eq["weapon"] = plain("weapon", D.CLS[c].w[0], 1); put(h.bag, plain("weapon", D.CLS[c].w[1], 1)); h.eq["armor"] = plain("armor", "", 1); h.sp = 0
	d.heroes.append(h); d.cur = d.heroes.size() - 1
	return h
static func cur() -> Dictionary: return d.heroes[int(d.cur)]
# ------------------------------------------------------------ items
static func tier(l: int) -> int: return clampi(1 + int(l / 9.0), 1, 5)
static func plain(k: String, w: String, l: int) -> Dictionary:
	var it := {"k": k, "w": w, "l": l, "r": 0, "t": tier(l), "a": [], "id": rng.randi(), "v": rng.randi() % 4}
	it["n"] = D.BASE[w if k == "weapon" else k][int(it.t) - 1]; it["b"] = base(k, w, l); return it
static func base(k: String, w: String, l: int) -> float:
	var v := rng.randf_range(0.92, 1.08)
	if k == "weapon": return snappedf(D.wd_at(l) * v, 0.1)
	return round({"helm": 5.0, "armor": 11.0, "gloves": 3.5, "boots": 3.5}.get(k, 0.0) * pow(1.085, l) * v)
static func affv(s: String, l: int, m: float) -> float:
	var a: Array = D.AFF[s]
	if s in D.WHOLE: return 1.0 if l < 24 or m < 1.0 else 2.0
	var v: float = (a[1] * 0.55 + a[2] * l * 0.42) * m
	if s in ["flat", "hp", "arm", "thorn", "reg"]: v *= pow(1.055, l)
	return snappedf(v, 0.1) if v < 10 else round(v)
static func roll(l: int, r: int, cls: String, k := "", w := "") -> Dictionary:
	if r == 4: return relic(l)
	if r == 3:
		var o := []
		for e in D.LEG: if (k == "" or k == e[0] or (k == "weapon" and D.WPN.has(e[0]))) and (not D.WPN.has(e[0]) or cls == "" or D.WPN[e[0]].c == cls) and (w == "" or w == e[0] or not D.WPN.has(e[0])): o.append(e)
		if o.is_empty(): r = 2
		else:
			var e = o[rng.randi() % o.size()]; var wp: bool = D.WPN.has(e[0]); var it := plain("weapon" if wp else e[0], e[0] if wp else "", l); it.r = 3; it.n = e[1]; it.b = snappedf(it.b * 1.25, 0.1)
			for a in e[2]: it.a.append([a[0], affv(a[0], l, a[1] * rng.randf_range(0.85, 1.1))])
			var ex := pick(it.k, it.a); if ex != "": it.a.append([ex, affv(ex, l, 1.2)])
			if e[3] != "": it["g"] = e[3]
			return it
	if k == "": k = ["weapon", "weapon", "weapon", "helm", "armor", "gloves", "boots", "ring", "ring", "amulet"][rng.randi() % 10]
	if k == "weapon" and w == "":
		var ws: Array = D.CLS[cls].w if cls != "" else D.WPN.keys(); w = ws[rng.randi() % ws.size()]
	var it := plain(k, w if k == "weapon" else "", l)
	if k in ["ring", "amulet"] and r == 0: r = 1
	it.r = r
	var n: int = [0, rng.randi_range(1, 2), rng.randi_range(3, 5)][r]
	for i in n:
		var s := pick(k, it.a)
		if s != "": it.a.append([s, affv(s, l, rng.randf_range(0.7, 1.15) * (1.0 if r == 1 else 1.18))])
	if r == 2: it.n = D.PRE[rng.randi() % D.PRE.size()] + D.SUF[rng.randi() % D.SUF.size()] if rng.randf() < 0.6 else D.PRE[rng.randi() % D.PRE.size()] + " " + (D.SUF[rng.randi() % D.SUF.size()] as String).capitalize()
	elif r == 1: it.n = ["Fine ", "Runed ", "Blessed ", "Cruel ", "Seasoned "][rng.randi() % 5] + it.n
	return it
static func pick(k: String, has: Array) -> String:
	var o := []
	for s in D.POOL.get(k, []):
		var u := false
		for a in has: if a[0] == s: u = true
		if not u and not (s == "sk" and rng.randf() < 0.75) and not (s in ["b0", "b1", "b2"] and rng.randf() < 0.5): o.append(s)
	return o[rng.randi() % o.size()] if o.size() else ""
static func relic(l: int) -> Dictionary:
	var i := rng.randi() % D.RELIC.size(); var e: Array = D.RELIC[i]
	var it := {"k": "relic", "w": "", "l": l, "r": 4, "t": 1, "a": [], "id": rng.randi(), "n": e[0], "b": 0, "rel": i, "g": e[3], "say": e[1]}
	for a in e[2]: it.a.append([a[0], affv(a[0], l, a[1] * rng.randf_range(0.9, 1.15))])
	return it
## Diablo's old rule: magic find helps the best tiers less and less
static func drop_rar(mf: float, luck: float) -> int:
	var m := mf / 100.0; var u := 0.0032 * (1.0 + m * 2.5 / (m + 2.5)) * luck; var ra := 0.032 * (1.0 + m * 6.0 / (m + 6.0)) * luck; var ma := 0.19 * (1.0 + m) * luck; var x := rng.randf()
	if x < u: return 4 if rng.randf() < 0.28 else 3
	if x < u + ra: return 2
	if x < u + ra + ma: return 1
	return 0
static func price(it: Dictionary) -> int: return int((6 + it.l * 1.8) * pow(1.035, it.l) * [1, 3, 8, 26, 40][int(it.r)])
# ------------------------------------------------ everything takes up room
const DIMS := {"s": [1, 3], "a": [2, 3], "t": [1, 4], "n": [1, 2], "d": [1, 2], "c": [2, 2], "b": [2, 3], "x": [2, 3], "helm": [2, 2], "armor": [2, 3], "gloves": [2, 2], "boots": [2, 2], "ring": [1, 1], "amulet": [1, 1], "relic": [2, 2]}
const GW := 10; const GH := 7; const PAGES := 6
static func dim(it: Dictionary, ro := -1) -> Vector2i: var q: Array = DIMS.get(it.w if it.k == "weapon" else it.k, [1, 1]); var r: int = int(it.get("ro", 0)) if ro < 0 else ro; return Vector2i(q[1], q[0]) if r else Vector2i(q[0], q[1])
static func occ(l: Array, pg: int, skip = null) -> PackedByteArray:
	var o := PackedByteArray(); o.resize(GW * GH)
	for q in l:
		if (skip != null and q.id == skip.id) or int(q.get("gx", -1)) < 0 or int(q.get("pg", 0)) != pg: continue
		var z := dim(q)
		for y in z.y: for x in z.x: var c: int = (int(q.gy) + y) * GW + int(q.gx) + x; if c < o.size(): o[c] = 1
	return o
static func open_(o: PackedByteArray, x: int, y: int, z: Vector2i) -> bool:
	if x < 0 or y < 0 or x + z.x > GW or y + z.y > GH: return false
	for j in z.y: for i in z.x: if o[(y + j) * GW + x + i]: return false
	return true
static func place(l: Array, it: Dictionary, pages := 1, first := 0) -> bool: # the first gap it fits, turned if need be
	for n in pages:
		var pg := (first + n) % pages; var o := occ(l, pg, it)
		for t in 2:
			var ro := (int(it.get("ro", 0)) + t) % 2; var z := dim(it, ro)
			for x in GW: for y in GH: if open_(o, x, y, z): it["gx"] = x; it["gy"] = y; it["pg"] = pg; it["ro"] = ro; return true
	return false
static func put(l: Array, it: Dictionary, pages := 1, first := 0) -> bool:
	if not place(l, it, pages, first): return false
	l.append(it); return true
static func settle(l: Array, pages := 1) -> Array: # everything where it says it is; hand back what will not fit
	var ok: Array = []; var lost: Array = []; var loose: Array = []
	for it in l:
		if int(it.get("gx", -1)) >= 0 and int(it.get("pg", 0)) < pages and open_(occ(ok, int(it.get("pg", 0))), int(it.gx), int(it.gy), dim(it)): ok.append(it)
		else: loose.append(it)
	for it in loose:
		if place(ok, it, pages): ok.append(it)
		else: lost.append(it)
	l.assign(ok); return lost
static func tidy(l: Array, pages := 1) -> void: # biggest first, best first
	var o: Array = l.duplicate(true); var s: Array = l.duplicate(); s.sort_custom(func(a, b): var za := dim(a, 0); var zb := dim(b, 0); var ka := za.x * 100 + za.y * 10; var kb := zb.x * 100 + zb.y * 10; return ka > kb if ka != kb else str(a.k) + str(a.get("w", "")) < str(b.k) + str(b.get("w", "")) if str(a.k) + str(a.get("w", "")) != str(b.k) + str(b.get("w", "")) else a.r * 1000 + a.l > b.r * 1000 + b.l)
	var done: Array = []
	for it in s:
		it["gx"] = -1; it["ro"] = 0
		if not place(done, it, pages): l.assign(o); return
		done.append(it)
	l.assign(done)
static func settle_all() -> void: # old saves packed more than fits; nothing is ever thrown away
	for h in d.heroes: d.stash.append_array(settle(h.bag))
	var n := PAGES; var l: Array = settle(d.stash, n)
	while l.size() and n < 40: d.stash.append_array(l); n += 2; l = settle(d.stash, n)
	d.stash.append_array(l)
static func big(it: Dictionary) -> String: return "V" + icon(it).trim_prefix("I")
static func icon(it: Dictionary) -> String:
	if it.k == "relic": return "R%d" % int(it.rel)
	var v: int = int(it.get("v", 0)) % 4; return "I%s%d%s" % [it.w if it.k == "weapon" else it.k, int(it.t), ["", "b", "c", "d"][v]]
static func score(it: Dictionary, h: Dictionary) -> float:
	if it.is_empty(): return 0.0
	var v := 0.0
	if it.k == "weapon": v += it.b / D.wd_at(int(h.l)) * 100.0 * D.WPN[it.w].m * D.WPN[it.w].rate / 1.4
	else: v += it.b / pow(1.085, int(h.l)) * 1.2
	for a in it.a: v += a[1] / maxf(affv(a[0], int(h.l), 1.0), 0.01) * 14.0
	return v + (22.0 if it.has("g") else 0.0)
## What would change if you put this on. pct is one honest number; rows say where it comes from
static func compare(h: Dictionary, it: Dictionary) -> Dictionary:
	var cur: Dictionary = h.eq.get(it.k, {}); var h2: Dictionary = h.duplicate(false); h2.eq = (h.eq as Dictionary).duplicate(false); h2.eq[it.k] = it
	var a := stats(h); var b := stats(h2); var rows: Array = []; var l := int(h.l)
	var fa := 0.0; var fb := 0.0
	for s in h.bar: var br := skill_branch(h, s); fa += 1.0 if br.is_empty() or (br.w as String).contains(a.w) else 0.68; fb += 1.0 if br.is_empty() or (br.w as String).contains(b.w) else 0.68
	var da: float = a.wd * D.WPN[a.w].m * a.rate * (1.0 + a.critc * (a.critm - 1.0)); var db: float = b.wd * D.WPN[b.w].m * b.rate * (1.0 + b.critc * (b.critm - 1.0))
	for e in [["Damage", da, db], ["Life", a.maxhp, b.maxhp], ["Armor", a.armor, b.armor]]: var d: float = (e[2] / maxf(e[1], 0.1) - 1.0) * 100.0; if absf(d) >= 0.5: rows.append([e[0], D.num(e[1]), D.num(e[2]), d, absf(d) + 200.0])
	var util := 0.0
	for k in D.AFF:
		if k in ["flat", "dmg", "as", "crit", "critd", "hp", "life", "arm"]: continue
		var d: float = b[k] - a[k]; if absf(d) < 0.05: continue
		var n: float = d / maxf(affv(k, l, 1.0), 0.01); util += n * (0.12 if k == "sk" else 0.06 if k in D.WHOLE else 0.022); rows.append([aff_line(k, h.cls) % (str(int(roundf(absf(d)))) if absf(absf(d) - roundf(absf(d))) < 0.05 else str(snappedf(absf(d), 0.1))), "", "", d, absf(n) * 10.0])
	if fb < fa - 0.1: rows.append(["Weakens abilities you use", "", "", -1.0, 500.0])
	elif fb > fa + 0.1: rows.append(["Strengthens abilities you use", "", "", 1.0, 500.0])
	if it.has("g") and it.get("g") != cur.get("g", ""): util += 0.08; rows.append(["Gains %s" % D.SK[it.g].n, "", "", 1.0, 400.0])
	if cur.has("g") and it.get("g", "") != cur.g: util -= 0.08; rows.append(["Loses %s" % D.SK[cur.g].n, "", "", -1.0, 400.0])
	rows.sort_custom(func(x, y): return x[4] > y[4])
	var off := db / maxf(da, 0.1) * (fb / maxf(fa, 0.01) if h.bar.size() else 1.0); var def = (b.maxhp / (1.0 - b.mit)) / maxf(a.maxhp / (1.0 - a.mit), 0.1)
	return {"pct": (pow(off, 0.6) * pow(def, 0.4) * maxf(0.2, 1.0 + util) - 1.0) * 100.0, "rows": rows, "cur": cur, "dmg": (db / maxf(da, 0.1) - 1.0) * 100.0, "life": (b.maxhp / maxf(a.maxhp, 0.1) - 1.0) * 100.0, "arm": (b.armor / maxf(a.armor, 0.1) - 1.0) * 100.0}
static func can(it: Dictionary, cls: String) -> bool: return it.k != "weapon" or D.WPN[it.w].c == cls
# ------------------------------------------------------------ carving runes: the currency
const CNAME := ["Iron Rune", "Ember Rune", "Raven Rune", "Blood Rune", "Star Rune", "Hel Rune", "Knife Rune", "Oath Rune", "Hammer Rune", "Norn Rune", "Draupnir's Tear"]
const CEL := [0, 2, 3, 1, 7, 5, 0, 2, 4, 6, 3]
const CDROP := [0.060, 0.026, 0.013, 0.0060, 0.0012, 0.0024, 0.011, 0.0070, 0.0075, 0.0036, 0.000016]
const CRANK := [0, 1, 2, 3, 5, 4, 2, 3, 3, 4, 6] # how much of the sky it earns when it lands
const CORDER := [0, 1, 2, 6, 8, 7, 3, 9, 5, 4, 10] # common to priceless
const CTEXT := ["Cuts every line of a magic item anew.", "Raises a worn item to magic, or a magic one to rare.", "Cuts every line of a rare item anew.", "Carves one more line, at random, into a rare or legendary. Six at most.", "Lifts every number on an item. Five times at most.", "Give it to Hel. It comes back changed for good, or not at all.",
	"Scrapes off one line. You choose which.", "Swears one line to stay. The next time the item is cut anew, it keeps that line.", "Strikes one line harder. The number can only go up.", "The Norns show you three lines. You choose which one is carved.", "Odin's ring wept copies of itself. So does this: it makes a second of any item, grown to your own level. The second can never be carved."]
static func room(it: Dictionary) -> int: return 3 if int(it.r) == 1 else 6 if int(it.r) in [2, 3] else 0
static func rune_no(it: Dictionary, c: int, pk := -1) -> String: # "" when the rune will take
	if it.is_empty(): return "Choose an item"
	if int(d.cur_[c]) <= 0: return "You have none of those"
	if it.has("nf"): return "Choose one of the three lines first"
	if c == 10: return "A copy cannot be copied" if it.has("cp") else ""
	if it.has("cp"): return "A copy cannot be carved"
	if it.has("hel"): return "Hel has already touched it"
	if it.k == "relic" and c != 4: return "Relics take only the Star Rune"
	match c:
		0: if it.r != 1: return "Only for magic items"
		1: if it.r > 1: return "Only for worn or magic items"
		2: if it.r != 2: return "Only for rare items"
		3: if it.r < 2 or it.a.size() >= 6: return "Only for a rare or legendary with fewer than six lines"
		4: if it.a.is_empty() or int(it.get("st", 0)) >= 5: return "It cannot shine any brighter"
		9: if it.a.size() >= room(it): return "No room for another line. Scrape one off first" if room(it) else "Not for worn items"
	if c in [6, 7, 8]:
		if it.a.is_empty(): return "It has no lines"
		if pk < 0 or pk >= it.a.size(): return "Tap a line"
		if c == 6 and str(it.get("lk", "")) == it.a[pk][0]: return "That line is sworn to stay"
		if c == 8 and (it.a[pk][0] in D.WHOLE or float(it.a[pk][1]) >= top(it, it.a[pk][0]) * 0.985): return "That line is as strong as it gets"
	return ""
static func top(it: Dictionary, k: String) -> float: return affv(k, int(it.l), 1.45)
static func grade(it: Dictionary, a: Array) -> float: # how good a roll it is, nought to one
	if a[0] in D.WHOLE: return 1.0
	return clampf((float(a[1]) / maxf(affv(a[0], int(it.l), 1.0), 0.01) - 0.68) / 0.77, 0.04, 1.0)
static func recut(it: Dictionary, fresh_: Array) -> void: # new lines, but an oath is an oath
	var k: String = it.get("lk", ""); it.erase("lk"); var keep: Array = it.a.filter(func(a): return a[0] == k)
	it.a = keep + fresh_.filter(func(a): return a[0] != k); if keep.size() and it.a.size() > maxi(fresh_.size(), 1): it.a.pop_back()
static func fuse(c: int) -> int: # three of one make one of the next. nothing makes a Tear
	var i := CORDER.find(c); if i < 0 or i >= 9 or int(d.cur_[c]) < 3: return -1
	d.cur_[c] = int(d.cur_[c]) - 3; d.cur_[CORDER[i + 1]] = int(d.cur_[CORDER[i + 1]]) + 1; return CORDER[i + 1]
static func hoard_need() -> int: return 40 + 12 * mini(int(d.get("hoards", 0)), 20)
static func hoard(c: int) -> bool: # every rune counts toward the next great one. true when it is due
	d["hoard"] = int(d.get("hoard", 0)) + CRANK[c] + 1
	if int(d.hoard) < hoard_need(): return false
	d["hoard"] = int(d.hoard) - hoard_need(); d["hoards"] = int(d.get("hoards", 0)) + 1; return true
static func pick_rune(r: float) -> int: # one for certain, weighted the way they fall
	var sum := 0.0
	for x in CDROP: sum += pow(x, 0.62)
	for i in CDROP.size():
		if i == 10: continue
		r -= pow(CDROP[i], 0.62) / sum; if r <= 0.0: return i
	return 0
static func craft(it: Dictionary, c: int, cls: String, pk := -1, h := {}) -> String: # "" when it worked, "gone" when Hel kept it
	var no := rune_no(it, c, pk); if no != "": return no
	if c == 10:
		var two: Dictionary = it.duplicate(true); two.id = rng.randi(); two["cp"] = 1; two.erase("lk"); two.erase("x"); two.erase("y")
		var l0 := int(it.l); var l1 := maxi(l0, int(h.get("l", 1))) # an old love comes back at your height
		if l1 > l0:
			two.l = l1; two.t = tier(l1); two.b = snappedf(two.b * (D.wd_at(l1) / D.wd_at(l0) if two.k == "weapon" else pow(1.085, l1 - l0)), 0.1)
			for a in two.a: if not a[0] in D.WHOLE: var g_ := affv(a[0], l1, 1.0) / maxf(affv(a[0], l0, 1.0), 0.01); a[1] = snappedf(a[1] * g_, 0.1) if a[1] * g_ < 10 else roundf(a[1] * g_)
		if h.is_empty() or not put(h.bag, two): return "Make room in the bag for it first"
	d.cur_[c] = int(d.cur_[c]) - 1
	match c:
		0, 2: recut(it, roll(int(it.l), int(it.r), cls, it.k, it.w).a)
		1: var n := roll(int(it.l), int(it.r) + 1, cls, it.k, it.w); it.r = int(it.r) + 1; recut(it, n.a); it.n = n.n
		6: it.a.remove_at(pk)
		7: it["lk"] = it.a[pk][0]
		8: var hi := top(it, it.a[pk][0]); var v0: float = it.a[pk][1]; var v1: float = minf(hi, v0 + (hi - v0) * rng.randf_range(0.25, 0.7)); it.a[pk][1] = snappedf(maxf(v1, v0 + 0.1), 0.1) if v1 < 10.0 else minf(maxf(ceilf(v1), v0 + 1.0), ceilf(hi))
		9:
			var of: Array = []
			for q in 3: var s := pick(it.k, it.a + of); if s != "": of.append([s, affv(s, int(it.l), rng.randf_range(0.95, 1.35))])
			it["nf"] = of
		3: var s := pick(it.k, it.a); if s != "": it.a.append([s, affv(s, int(it.l), rng.randf_range(0.9, 1.3))])
		4:
			it["st"] = int(it.get("st", 0)) + 1; it.b = snappedf(it.b * 1.04, 0.1)
			for a in it.a: if not a[0] in D.WHOLE: a[1] = snappedf(a[1] * rng.randf_range(1.04, 1.12), 0.1) if a[1] < 10 else ceilf(a[1] * rng.randf_range(1.04, 1.12))
		5:
			if rng.randf() < 0.25: return "gone"
			it["hel"] = 1; it.b = snappedf(it.b * 1.18, 0.1); for a in it.a: if a[0] != "sk": a[1] = snappedf(a[1] * 1.22, 0.1)
			if not it.has("g"): var ks: Array = D.SK.keys(); it["g"] = ks[rng.randi() % ks.size()]
	return ""
static func clean(x) -> Dictionary: # never trust an item that came down a wire
	if not x is Dictionary or not x.get("k") is String or not (x.k in D.SLOTS): return {}
	var l := clampi(int(x.get("l", 1)), 1, 400); var it := {"k": x.k, "w": "", "l": l, "r": clampi(int(x.get("r", 0)), 0, 4), "t": clampi(int(x.get("t", 1)), 1, 5), "a": [], "id": rng.randi(), "v": clampi(int(x.get("v", 0)), 0, 3), "n": str(x.get("n", "Thing")).left(40), "b": 0.0}
	if x.k == "weapon": if not D.WPN.has(x.get("w", "")): return {}
	if x.k == "weapon": it.w = x.w; it.b = clampf(float(x.get("b", 0)), 0, D.wd_at(l) * 2.0)
	elif x.k != "relic": it.b = clampf(float(x.get("b", 0)), 0, 24.0 * pow(1.085, l))
	else: it["rel"] = clampi(int(x.get("rel", 0)), 0, 19); it["say"] = D.RELIC[it.rel][1]; it.n = D.RELIC[it.rel][0]; it.r = 4
	for a in (x.get("a", []) as Array).slice(0, 6): if a is Array and a.size() == 2 and D.AFF.has(a[0]): it.a.append([a[0], clampf(float(a[1]), 0, maxf(affv(a[0], l, 1.0) * 6.0, 3.0))])
	if D.SK.has(x.get("g", "")): it["g"] = x.g
	for k in ["st", "hel", "rr", "cp"]: if x.has(k): it[k] = clampi(int(x[k]), 0, 20)
	return it
# ------------------------------------------------------------ levels
static func gain_xp(h: Dictionary, v: float) -> int:
	h.xp += v; var up := 0
	while h.xp >= D.need(int(h.l)) and h.l < 60: h.xp -= D.need(int(h.l)); h.l += 1; h.sp += 1; up += 1
	return up
static func gain_w(h: Dictionary, w: String, v: float) -> int:
	if not h.wl.has(w): h.wl[w] = [1, 0.0]
	var e: Array = h.wl[w]; e[1] += v; var up := 0
	while e[1] >= D.wneed(int(e[0])) and e[0] < 60: e[1] -= D.wneed(int(e[0])); e[0] += 1; up += 1
	return up
static func wl(h: Dictionary, w: String) -> int: return int(h.wl[w][0]) if h.wl.has(w) else 1
static func spent(h: Dictionary, b: int) -> int:
	var n := 0
	for i in 9: n += int(h.tree.get("%d_%d" % [b, i], 0))
	return n
static func rank(h: Dictionary, b: int, i: int) -> int: return int(h.tree.get("%d_%d" % [b, i], 0))
static func why_not(h: Dictionary, b: int, i: int) -> String:
	var x: Array = D.TREE[h.cls][b].x[i]
	if rank(h, b, i) >= D.RMAX[x[0]]: return "Mastered"
	if spent(h, b) < D.NEED[i]: return "Needs %d points in this branch" % D.NEED[i]
	if int(h.sp) <= 0: return "No points to spend"
	return ""
static func learn(h: Dictionary, b: int, i: int) -> bool:
	if why_not(h, b, i) != "": return false
	var k := "%d_%d" % [b, i]; h.tree[k] = int(h.tree.get(k, 0)) + 1; h.sp -= 1
	var x: Array = D.TREE[h.cls][b].x[i]
	if x[0] == "s" and not h.bar.has(x[1]) and h.bar.size() < 5: h.bar.append(x[1])
	return true
static func rkm(r: int) -> float: return 0.58 + 0.23 * (r - 1) # a first rank is a promise, a fifth is a storm
static func rkn(k: Dictionary, r: int) -> int: var n: int = k.get("n_", 1); return n if n < 3 or r >= 3 else maxi(2, ceili(n * (0.5 if r < 2 else 0.75)))
static func aff_line(k: String, cls: String) -> String: # the words for a stat, with your own paths by name
	return "+%s to " + str(D.TREE[cls][int(k[1])].n) + " abilities" if k in ["b0", "b1", "b2"] and D.TREE.has(cls) else D.AFF[k][0]
static func path_bonus(h: Dictionary, s: Dictionary, sk: String) -> int: # gear that favours one path
	for b in 3: for x in D.TREE[h.cls][b].x: if x[0] == "s" and x[1] == sk: return int(s["b%d" % b])
	return 0
static func grant_wait(s: Dictionary, sk: String) -> float: return maxf(6.0, D.SK[sk].cd * 1.15) * s.cd
static func skill_rank(h: Dictionary, s: String) -> int:
	for b in 3:
		for i in 9:
			var x: Array = D.TREE[h.cls][b].x[i]
			if x[0] == "s" and x[1] == s: return rank(h, b, i)
	return 0
static func skill_branch(h: Dictionary, s: String) -> Dictionary:
	for b in 3: for x in D.TREE[h.cls][b].x: if x[0] == "s" and x[1] == s: return D.TREE[h.cls][b]
	return {}
static func respec_cost(h: Dictionary) -> int: return 40 * int(h.l) * int(h.l)
static func respec(h: Dictionary) -> void:
	for k in h.tree: h.sp += int(h.tree[k])
	h.tree = {}; h.bar = []
## every number the fight needs, from class, gear, tree and weapon level
static func stats(h: Dictionary) -> Dictionary:
	var c: Dictionary = D.CLS[h.cls]; var s := {}
	for k in D.AFF: s[k] = 0.0
	s.arm = c.arm + 1.6 * h.l
	var arm := 0.0; var gr := []
	for k in h.eq:
		var it: Dictionary = h.eq[k]
		if it.is_empty(): continue
		if k != "weapon": arm += it.b
		for a in it.a: s[a[0]] += a[1]
		if it.has("g"): gr.append([it.g, 1 + int(it.l / 10.0), it.k])
	s["keys"] = {}
	for b in 3:
		for i in 9:
			var r := rank(h, b, i); if r == 0: continue
			var x: Array = D.TREE[h.cls][b].x[i]
			if x[0] == "p": s[x[2]] += x[3] * r
			elif x[0] == "k": s.keys[x[1]] = 1
	var w: String = h.eq.weapon.w if not (h.eq.get("weapon", {}) as Dictionary).is_empty() else c.w[0]; var ml := wl(h, w); var wb: float = h.eq.weapon.b if not (h.eq.get("weapon", {}) as Dictionary).is_empty() else 3.0
	match w:
		"s", "c", "b": s.as += 0.5 * (ml - 1)
		"a", "x": s.critd += 2.0 * (ml - 1)
		"t": s.area += 0.6 * (ml - 1)
		"n": s.cdr += 0.5 * (ml - 1)
		"d": s.crit += 0.4 * (ml - 1)
	s["w"] = w; s["ml"] = ml; s["grant"] = gr
	s["wd"] = (wb + s.flat) * (1.0 + s.dmg / 100.0) * (1.0 + 0.03 * (ml - 1)) * (1.0 + 0.012 * (h.l - 1))
	s["maxhp"] = (c.hp + c.hpl * (h.l - 1) * pow(1.045, h.l - 1) + s.hp) * (1.0 + s.life / 100.0)
	s["armor"] = (s.arm + arm); s["mit"] = clampf(s.armor / (s.armor + 60.0 + 14.0 * h.l * pow(1.04, h.l)), 0.0, 0.75)
	s["critc"] = clampf(0.05 + s.crit / 100.0, 0.0, 0.85); s["critm"] = 1.6 + s.critd / 100.0
	s["rate"] = D.WPN[w].rate * (1.0 + s.as / 100.0); s["spd"] = c.spd * (1.0 + minf(s.ms, 60.0) / 100.0); s["cd"] = 1.0 / (1.0 + s.cdr / 100.0); s["ar"] = sqrt(1.0 + s.area / 100.0)
	return s
static func dps(h: Dictionary) -> float: var s := stats(h); return s.wd * D.WPN[s.w].m * s.rate * (1.0 + s.critc * (s.critm - 1.0))
