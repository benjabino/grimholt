class_name P
## Heroes, items, the shared stash and the save file.
const FILE := "user://grimholt.json"
static var d := {}          # {gold, stash[], heroes[], cur, seen, opt}
static var persist := true
static var rng := RandomNumberGenerator.new()
# ------------------------------------------------------------ the company you keep
static func uid() -> String: # who this phone is to the others: a random word, nothing about you
	if str(d.get("uid", "")).length() == 16: return d.uid
	var s := ""
	for i in 16: s += "abcdefghjkmnpqrstuvwxyz23456789"[rng.randi() % 31]
	d["uid"] = s; return s
static func is_blocked(u: String) -> bool: return u != "" and (d.get("block", {}) as Dictionary).has(u)
static func block(u: String, n: String) -> void:
	if u == "": return
	if not d.has("block"): d["block"] = {}
	d.block[u] = n; save()
static func unblock(u: String) -> void: (d.get("block", {}) as Dictionary).erase(u); save()
const RUDE := "shpx zbgureshpxre fuvg ohyyfuvg ovgpu phag pbpx qvpx chffl nffubyr onfgneq juber fyhg gjng jnaxre cevpx wvmm phz oybjwbo unaqwbo encr encvfg avttre avttn snttbg snt qlxr genaal ergneq fcvp puvax tbbx xvxr jrgonpx pbba cnxv enturnq ornare gbjryurnq anmv uvgyre xlf crqb cbea qvyqb cravf intvan" # kept turned by thirteen letters
const LOOK := {"a": "[a@4]", "e": "[e3]", "i": "[i1!]", "o": "[o0]", "s": "[s$5]", "t": "[t7]"}
static var rude: RegEx
static func soft(s: String) -> String: # what other people say, with the worst words covered. A switch in the menu turns it off
	if int((d.get("opt", {}) as Dictionary).get("raw", 0)) == 1: return s
	if rude == null:
		var l := PackedStringArray()
		for q in RUDE.split(" "):
			var o := PackedStringArray()
			for i in q.length():
				var ch := String.chr(97 + (q.unicode_at(i) - 97 + 13) % 26); o.append(LOOK.get(ch, ch) + "+")
			l.append("[\\W_]?".join(o))
		rude = RegEx.new(); rude.compile("(?i)(?<![a-z])(" + "|".join(l) + ")(e?s|ed|ers?|ing?|y|ty|ted|ting?|face|head|heads|hole|wit|bag)?(?![a-z])")
	var at := s
	for g in rude.search_all(s): at = at.replace(g.get_string(), "*".repeat(g.get_string().length()))
	return at
const GEN := 2 ## raise it by one and everybody begins again. what they had goes to one side, never in the bin
static func fresh() -> Dictionary: return {"v": 1, "gen": GEN, "cur_": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "gold": 0, "stash": [], "heroes": [], "cur": -1, "opt": {"snd": 1.0, "mus": 0.7, "shake": 1.0}}
static func boot() -> void:
	rng.randomize(); d = fresh()
	for f in [FILE, FILE + ".bak"]:
		if not FileAccess.file_exists(f): continue
		var j = JSON.parse_string(FileAccess.get_file_as_string(f))
		if j is Dictionary and j.has("heroes"):
			if int(j.get("gen", 1)) >= GEN: d.merge(j, true); break
			var old_ := "user://grimholt_before_%d.json" % GEN # still on the phone, in case anybody ever wants it back
			if not FileAccess.file_exists(old_): DirAccess.open("user://").copy(f, old_)
			if not FileAccess.file_exists(old_): d.merge(j, true); break # no copy, no wipe
			for k in ["opt", "uid", "block"]: if j.has(k): d[k] = j[k] # how you like it, who you are, and who you never want to see again
			d["again"] = 1; save(); break
	if not d.has("gbv_"): # what the first testers had dug up turns to gold
		var old := 0; for x in d.cur_: old += int(x)
		d.gold += old * 150; d.cur_ = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]; d["gbv_"] = 1
	for k in ["held", "away"]: # the game closed in the middle of a trade
		for it in d.get(k, []): d.stash.append(it)
		d[k] = []
	uid()
	for h in d.heroes: fix(h)
static func fix(h: Dictionary) -> void:
	var b := blank(h.get("cls", "warrior"), h.get("n", "Nameless"))
	if int(h.get("tv", 0)) < 2: # the board asks for other things now: what was done stays done, what was begun begins again
		h["tv"] = 2
		for a2 in 4:
			var t2: Dictionary = h.get("tasks", {}).get(str(a2), {})
			for i2 in D.TASK2[a2]: if t2.has(str(i2)) and int(t2[str(i2)]) >= 0: t2[str(i2)] = 9999 if int(t2[str(i2)]) >= int(D.TASK2[a2][i2]) else 0
	if int(h.get("tv", 0)) < 3: # the three ladders are gone. there is one web now, and every point is back in the hand
		h["tv"] = 3; var got := 0; for k3 in h.get("tree", {}): got += int(h.tree[k3])
		h["sp"] = int(h.get("sp", 0)) + got + int(h.get("par", 0)); h["tree"] = {}; h["bar"] = []; if got > 0: h["ash"] = 1
	if not h.has("q"): # they set out before there was a road
		var a_ := clampi(int(h.get("area", 0)), 0, 3); var had := 0; var tk: Dictionary = h.get("tasks", {}).get(str(a_), {}); for k in tk: if int(tk[k]) >= int(D.TASKS[a_][int(k)][2]): had += 1
		var bi := 0; for i in D.QUEST[a_].size(): if D.QUEST[a_][i][0] == "boss": bi = i
		h["q"] = bi + 1 if h.has("bd%d_%d" % [a_, int(h.get("tier", 0))]) else bi if had >= 5 else 0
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
	return {"cls": c, "n": n, "l": 1, "xp": 0, "sp": 0, "tree": {}, "bar": [], "wl": {}, "eq": {}, "bag": [], "area": 0, "open": 1, "q": 0, "tv": 3, "tier": 0, "tasks": {}, "kills": 0, "found": 0, "time": 0.0, "best": 0}
static func create(c: String, n: String) -> Dictionary:
	var h := blank(c, n)
	h.eq["weapon"] = plain("weapon", D.CLS[c].w[0], 1); put(h.bag, plain("weapon", D.CLS[c].w[1], 1)); h.eq["armor"] = plain("armor", "", 1); h.sp = 0
	d.heroes.append(h); d.cur = d.heroes.size() - 1
	return h
static func task_text(t: Array) -> String: # what to do, and nothing else
	var n := int(t[2])
	match t[0]:
		"kill": return "Kill %d %s" % [n, D.MANY[int(t[1])]]
		"elite": return "Kill %d champions" % n
		"quick": return "Wipe out %d packs in 8 seconds each" % n
		"item": return "Collect %d %s from %s" % [n, {2: "pelts", 5: "spools of silk", 4: "hearts"}.get(int(t[1]), "things"), D.MANY[int(t[1])]]
		"chest": return "Open %d chests" % n
		"shrine": return "Break %d standing stones" % n
		"hollow": return "Clear %d hidden dungeons" % n
		"event": return "Win %d events" % n
		"ev": return ["Hold %d singing stones", "Beat %d cursed chests", "Win %d duels at open graves", "Save %d pedlars"][int(t[1])] % n
		"burst": return "Kill %d at once,  %d times" % [int(t[1]), n]
		"streak": return "Reach %d kills in a row,  %s" % [int(t[1]), "twice" if n == 2 else "%d times" % n]
		"pot": return "Smash %d urns and barrels" % n
		"dodge": return "Dodge %d attacks" % n
		"sober": return "Kill %d champions without a potion" % n
		"pillar": return "Make a boss stun himself on a pillar"
		"bounty": return "Kill %s" % (t[3] as String).trim_prefix("Bounty: ")
		"zone": return "Kill %d enemies in one place" % n
	return str(t[3])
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
			var ex := pick(it.k, it.a, cls); if ex != "": it.a.append([ex, affv(ex, l, 1.2)])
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
		var s := pick(k, it.a, cls)
		if s != "": it.a.append([s, affv(s, l, rng.randf_range(0.7, 1.15) * (1.0 if r == 1 else 1.18))])
	if r == 2: it.n = D.PRE[rng.randi() % D.PRE.size()] + D.SUF[rng.randi() % D.SUF.size()] if rng.randf() < 0.6 else D.PRE[rng.randi() % D.PRE.size()] + " " + (D.SUF[rng.randi() % D.SUF.size()] as String).capitalize()
	elif r == 1: it.n = ["Fine ", "Sturdy ", "Blessed ", "Cruel ", "Seasoned "][rng.randi() % 5] + it.n
	return it
static func els(cls: String) -> Dictionary: # the elements this class can really use
	var o := {}
	if not D.CLS.has(cls): return o
	for b in D.TREE[cls]: for x in b.x: if x[0] == "s": o["e%d" % int(D.SK[x[1]].el)] = 1
	for w in D.CLS[cls].w: o["e%d" % int(D.WPN[w].el)] = 1
	return o
static func pick(k: String, has: Array, cls := "") -> String:
	var o := []; var mine := els(cls)
	for s in D.POOL.get(k, []):
		var u := false
		for a in has: if a[0] == s: u = true
		if mine.size() and (s as String).length() == 2 and (s as String)[0] == "e" and not mine.has(s): continue # no ice on the axe of a man who has never been cold
		if not u and not (s == "sk" and rng.randf() < 0.75) and not (s in ["b0", "b1", "b2"] and rng.randf() < 0.5): o.append(s)
	return o[rng.randi() % o.size()] if o.size() else ""
static func relic(l: int) -> Dictionary:
	var i := rng.randi() % D.RELIC.size(); var e: Array = D.RELIC[i]
	var it := {"k": "relic", "w": "", "l": l, "r": 4, "t": 1, "a": [], "id": rng.randi(), "n": e[0], "b": 0, "rel": i, "g": e[3], "say": e[1]}
	for a in e[2]: it.a.append([a[0], affv(a[0], l, a[1] * rng.randf_range(0.9, 1.15))])
	return it
## Diablo's old rule: magic find helps the best tiers less and less
static func drop_rar(mf: float, luck: float) -> int:
	var m := mf / 100.0; var u := 0.0004 * (1.0 + m * 2.5 / (m + 2.5)) * luck; var ra := 0.006 * (1.0 + m * 6.0 / (m + 6.0)) * luck; var ma := 0.16 * (1.0 + m * 0.6) * minf(luck, 3.0); var x := rng.randf()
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
	if int(it.r) == 3 and it.k == "weapon": return "IL" + str(it.w)
	if int(it.r) == 3 and it.k in ["helm", "armor"]: return "IL%s%s" % [it.k, D.WC[D.CLS[d.heroes[int(d.cur)].cls].w[0]] if int(d.cur) >= 0 and int(d.cur) < d.heroes.size() else "w"]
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
	for s in h.bar: var br := skill_branch(h, s); fa += D.GRIP if br.is_empty() or (br.w as String).contains(a.w) else 1.0; fb += D.GRIP if br.is_empty() or (br.w as String).contains(b.w) else 1.0
	var da: float = a.wd * D.WPN[a.w].m * a.rate * (1.0 + a.critc * (a.critm - 1.0)); var db: float = b.wd * D.WPN[b.w].m * b.rate * (1.0 + b.critc * (b.critm - 1.0))
	for e in [["Damage", da, db], ["Life", a.maxhp, b.maxhp], ["Armor", a.armor, b.armor]]: var d: float = (e[2] / maxf(e[1], 0.1) - 1.0) * 100.0; if absf(d) >= 0.5: rows.append([e[0], D.num(e[1]), D.num(e[2]), d, absf(d) + 200.0, roundf(e[2]) - roundf(e[1]) if absf(e[2] - e[1]) >= 1.0 and e[1] > 9.0 else e[2] - e[1], ""])
	var util := 0.0
	for k in D.AFF:
		if k in ["flat", "dmg", "as", "crit", "critd", "hp", "life", "arm"]: continue
		var d: float = b[k] - a[k]; if absf(d) < 0.05: continue
		var n: float = d / maxf(affv(k, l, 1.0), 0.01); util += n * (0.12 if k == "sk" else 0.06 if k in D.WHOLE else 0.022); rows.append([aff_line(k, h.cls) % (str(int(roundf(absf(d)))) if absf(absf(d) - roundf(absf(d))) < 0.05 else str(snappedf(absf(d), 0.1))), "", "", d, absf(n) * 10.0, d, k])
	if fb < fa - 0.1: rows.append(["Weakens abilities you use", "", "", -1.0, 500.0, 0.0, "weak"])
	elif fb > fa + 0.1: rows.append(["Strengthens abilities you use", "", "", 1.0, 500.0, 0.0, "strong"])
	if it.has("g") and it.get("g") != cur.get("g", ""): util += 0.08; rows.append(["Gains %s" % D.SK[it.g].n, "", "", 1.0, 400.0, 0.0, "gain"])
	if cur.has("g") and it.get("g", "") != cur.g: util -= 0.08; rows.append(["Loses %s" % D.SK[cur.g].n, "", "", -1.0, 400.0, 0.0, "lose"])
	rows.sort_custom(func(x, y): return x[4] > y[4])
	var off := db / maxf(da, 0.1) * (fb / maxf(fa, 0.01) if h.bar.size() else 1.0); var def = (b.maxhp / (1.0 - b.mit)) / maxf(a.maxhp / (1.0 - a.mit), 0.1)
	return {"pct": (pow(off, 0.6) * pow(def, 0.4) * maxf(0.2, 1.0 + util) - 1.0) * 100.0, "rows": rows, "cur": cur, "dmg": (db / maxf(da, 0.1) - 1.0) * 100.0, "life": (b.maxhp / maxf(a.maxhp, 0.1) - 1.0) * 100.0, "arm": (b.armor / maxf(a.armor, 0.1) - 1.0) * 100.0}
static func can(it: Dictionary, cls: String) -> bool: return it.k != "weapon" or D.WPN[it.w].c == cls
# ------------------------------------------------------------ the workshop: gold in, better iron out, but only so many times
const WORK := ["Add", "Reroll", "Upgrade", "Lock"]
static func room(it: Dictionary) -> int: return 2 if int(it.r) == 1 else 5 if int(it.r) in [2, 3] else 0
static func work_max(it: Dictionary) -> int: return [0, 5, 8, 8, 0][int(it.r)]
static func work_left(it: Dictionary) -> int: return maxi(0, work_max(it) - int(it.get("wk", 0)))
static func locks(it: Dictionary) -> Array:
	var o: Array = it.get("lks", [])
	return o.filter(func(k): return it.a.any(func(a): return a[0] == k))
static func work_cost(it: Dictionary, op: int) -> int:
	return int(price(it) * float([5.0, 3.5, 5.0, 8.0][op]) * (1.0 + 0.22 * int(it.get("wk", 0))) * (1.0 + 0.5 * locks(it).size() if op in [1, 3] else 1.0))
static func work_no(it: Dictionary, op: int, i := -1) -> String: # "" when he will do it
	if it.is_empty(): return "Choose an item"
	if it.k == "relic": return "He will not touch a relic"
	if int(it.r) == 0: return "Nothing on it to work with"
	if work_left(it) <= 0: return "It cannot take any more work"
	if op == 0 and it.a.size() >= room(it): return "No room for another"
	if op == 1 and locks(it).size() >= it.a.size(): return "Everything on it is locked"
	if op >= 2:
		if i < 0 or i >= it.a.size(): return "Tap a modifier first"
		if op == 2 and (it.a[i][0] in D.WHOLE or float(it.a[i][1]) >= top(it, it.a[i][0]) * 0.985): return "It is as strong as it gets"
		if op == 3 and it.a[i][0] in locks(it): return "Already locked"
		if op == 3 and locks(it).size() >= it.a.size() - 1: return "One has to stay loose"
	if int(d.gold) < work_cost(it, op): return "Not enough gold"
	return ""
static func top(it: Dictionary, k: String) -> float: return affv(k, int(it.l), 1.45)
static func grade(it: Dictionary, a: Array) -> float: # how good a roll it is, nought to one
	if a[0] in D.WHOLE: return 1.0
	return clampf((float(a[1]) / maxf(affv(a[0], int(it.l), 1.0), 0.01) - 0.68) / 0.77, 0.04, 1.0)
static func work(it: Dictionary, op: int, i: int) -> bool:
	if work_no(it, op, i) != "": return false
	d.gold = int(d.gold) - work_cost(it, op); it["wk"] = int(it.get("wk", 0)) + 1
	match op:
		0, 1:
			var lk := locks(it); var n: int = it.a.size() + (1 if op == 0 else 0); if op == 1: it.a = it.a.filter(func(a): return a[0] in lk)
			for tr in 40:
				if it.a.size() >= n: break
				var s := pick(it.k, it.a, str(D.WPN[it.w].c) if it.k == "weapon" else str(cur().get("cls", "")) if d.heroes.size() else "")
				if s != "": it.a.append([s, affv(s, int(it.l), rng.randf_range(0.75, 1.3))])
		2:
			var a: Array = it.a[i]; var hi := top(it, a[0]); var v0: float = a[1]; var v1: float = minf(hi, v0 + (hi - v0) * rng.randf_range(0.35, 0.75))
			a[1] = snappedf(maxf(v1, v0 + 0.1), 0.1) if v1 < 10.0 else minf(maxf(ceilf(v1), v0 + 1.0), ceilf(hi))
		3:
			if not it.has("lks"): it["lks"] = []
			it.lks.append(it.a[i][0])
	return true
# ------------------------------------------------------------ godblood
static func gwake(it: Dictionary) -> int: return 0 if not it.has("gb") else 2 if int(it.gb.v) >= 10 else 1 if int(it.gb.v) >= 5 else 0
static func pour_no(it: Dictionary, g: int) -> String: # "" when it will take
	if it.is_empty(): return "Choose an item"
	if it.has("gb"):
		if int(it.gb.g) != g and (int(it.gb.v) > 0 or int(it.gb.p) > 0): return "%s's blood is already in it" % D.GODS[int(it.gb.g)][0]
		if int(it.gb.g) == g and int(it.gb.v) >= 10: return "It is full of him" if not g in [2, 4, 9] else "It is full of her"
	if int(d.cur_[g]) <= 0: return "You have none of that blood"
	return ""
static func pour(it: Dictionary, g: int) -> int: # one drop. 0 it drinks, 1 it grows, 2 something in it wakes
	if not it.has("gb") or int(it.gb.g) != g: it["gb"] = {"g": g, "v": 0, "p": 0}
	d.cur_[g] = int(d.cur_[g]) - 1; it.gb.p = int(it.gb.p) + 1
	if int(it.gb.p) < int(D.GCOST[int(it.gb.v)]): return 0
	it.gb.p = 0; it.gb.v = int(it.gb.v) + 1; return 2 if int(it.gb.v) in [5, 10] else 1
static func held_in(it: Dictionary) -> int:
	var n := int(it.gb.p)
	for i in int(it.gb.v): n += int(D.GCOST[i])
	return n
static func wash(it: Dictionary) -> int: # half of it comes back out
	if not it.has("gb"): return 0
	var n := int(held_in(it) / 2.0); d.cur_[int(it.gb.g)] = int(d.cur_[int(it.gb.g)]) + n; it.erase("gb"); return n
static func horn_need() -> int: return 100 + 50 * mini(int(d.get("horns", 0)), 14)
static func horn(n: int) -> bool: # every drop you take fills it. true when it runs over
	d["horn"] = int(d.get("horn", 0)) + n
	if int(d.horn) < horn_need(): return false
	d["horn"] = int(d.horn) - horn_need(); d["horns"] = int(d.get("horns", 0)) + 1; return true
static func blood(s: Dictionary, h: Dictionary) -> void: # what the gods in your gear do to you
	var g: Array = []; g.resize(12); g.fill(0); var b := {}
	for k in h.eq:
		var it: Dictionary = h.eq[k]; if it.is_empty() or not it.has("gb"): continue
		var q: Array = D.GODS[int(it.gb.g)]; g[int(it.gb.g)] += gwake(it); s[q[3]] += float(q[4]) * int(it.gb.v)
		if q[3] == "arm": s.arm += 0.05 * int(it.gb.v) * (30.0 + 14.0 * h.l * pow(1.04, h.l)) * 0.35
	for i in D.BONDS.size(): if g[int(D.BONDS[i][0])] > 0 and g[int(D.BONDS[i][1])] > 0: b[i] = 1
	var a: Dictionary = h.eq.get("weapon", {}); var heir := -1
	if gwake(a) == 2 and gwake(h.eq.get("helm", {})) == 2 and gwake(h.eq.get("armor", {})) == 2 and h.eq.helm.gb.g == a.gb.g and h.eq.armor.gb.g == a.gb.g: heir = int(a.gb.g); s.dmg += 40.0; s.life += 30.0; g[heir] += 2
	s.sk += g[6]; s["gods"] = g; s["bond"] = b; s["heir"] = heir
# ------------------------------------------------------------ what you look like: [body, tint, head, tint, weapon, tint, body's god, head's, weapon's, heir]
static func cut_of(it: Dictionary) -> int: return 0 if it.is_empty() else 3 if int(it.r) >= 3 else clampi([0, 0, 1, 2, 2, 2][clampi(int(it.t), 0, 5)] + (1 if int(it.r) >= 1 and int(it.t) < 2 or int(it.r) == 2 and int(it.t) < 3 else 0), 0, 2)
static func dye(it: Dictionary) -> int:
	if it.is_empty() or int(it.r) == 0: return 0
	var n := absi(str(it.n).hash()); return n % 5 if int(it.r) == 1 else 5 + n % 7
static func look(h: Dictionary) -> Array:
	var o: Array = []; var e: Array = [h.eq.get("armor", {}), h.eq.get("helm", {}), h.eq.get("weapon", {})]
	for q in e: o.append(cut_of(q)); o.append(dye(q))
	for q in e: o.append(int(q.gb.g) if gwake(q) > 0 else -1)
	o.append(int(stats(h).get("heir", -1)))
	if Store.here() and Store.full() and int((d.get("opt", {}) as Dictionary).get("glow", 1)) == 1: o.append(1 + ["warrior", "sorcerer", "rogue", "archer"].find(h.cls)) # they paid for it, let it show
	return o
static func safe_look(x) -> Array:
	var o := [1, 0, 1, 0, 1, 0, -1, -1, -1, -1]; if not x is Array or not x.size() in [10, 11]: return o
	for i in 10: o[i] = clampi(int(x[i]), 0, 3) if i in [0, 2, 4] else clampi(int(x[i]), 0, D.TINT.size() - 1) if i < 6 else clampi(int(x[i]), -1, 11)
	if x.size() == 11: o.append(clampi(int(x[10]), 0, 4))
	return o
static func clean(x) -> Dictionary: # never trust an item that came down a wire
	if not x is Dictionary or not x.get("k") is String or not (x.k in D.SLOTS): return {}
	var l := clampi(int(x.get("l", 1)), 1, 400); var it := {"k": x.k, "w": "", "l": l, "r": clampi(int(x.get("r", 0)), 0, 4), "t": clampi(int(x.get("t", 1)), 1, 5), "a": [], "id": rng.randi(), "v": clampi(int(x.get("v", 0)), 0, 3), "n": str(x.get("n", "Thing")).left(40), "b": 0.0}
	if x.k == "weapon": if not D.WPN.has(x.get("w", "")): return {}
	if x.k == "weapon": it.w = x.w; it.b = clampf(float(x.get("b", 0)), 0, D.wd_at(l) * 2.0)
	elif x.k != "relic": it.b = clampf(float(x.get("b", 0)), 0, 24.0 * pow(1.085, l))
	else: it["rel"] = clampi(int(x.get("rel", 0)), 0, 19); it["say"] = D.RELIC[it.rel][1]; it.n = D.RELIC[it.rel][0]; it.r = 4
	for a in (x.get("a", []) as Array).slice(0, 6): if a is Array and a.size() == 2 and D.AFF.has(a[0]): it.a.append([a[0], clampf(float(a[1]), 0, maxf(affv(a[0], l, 1.0) * 6.0, 3.0))])
	if D.SK.has(x.get("g", "")): it["g"] = x.g
	if x.get("lks") is Array: it["lks"] = (x.lks as Array).filter(func(q): return q is String and D.AFF.has(q)).slice(0, 4)
	for k in ["st", "hel", "rr", "cp", "wk"]: if x.has(k): it[k] = clampi(int(x[k]), 0, 20)
	if x.get("gb") is Dictionary: it["gb"] = {"g": clampi(int(x.gb.get("g", 0)), 0, 11), "v": clampi(int(x.gb.get("v", 0)), 0, 10), "p": clampi(int(x.gb.get("p", 0)), 0, 99)}
	return it
# ------------------------------------------------------------ levels
static func need_of(h: Dictionary) -> int: return D.need(int(h.l)) if int(h.l) < 60 else int(D.need(60) * (0.5 + 0.05 * int(h.get("par", 0))))
static func gain_xp(h: Dictionary, v: float) -> int:
	h.xp += v; var up := 0
	while h.xp >= D.need(int(h.l)) and h.l < 60: h.xp -= D.need(int(h.l)); h.l += 1; h.sp += 1; up += 1
	while h.l >= 60 and h.xp >= need_of(h): h.xp -= need_of(h); h["par"] = int(h.get("par", 0)) + 1; h.sp += 1; up += 1 # and past sixty there is always more stone to carve
	return up
static func gain_w(h: Dictionary, w: String, v: float) -> int:
	if not h.wl.has(w): h.wl[w] = [1, 0.0]
	var e: Array = h.wl[w]; e[1] += v; var up := 0
	while e[1] >= D.wneed(int(e[0])) and e[0] < 60: e[1] -= D.wneed(int(e[0])); e[0] += 1; up += 1
	return up
static func wl(h: Dictionary, w: String) -> int: return int(h.wl[w][0]) if h.wl.has(w) else 1
## the web. inside one hero's side: b 0 to 2 the limbs, 3 where they touch, 4 to 21 the wheels, 22 the bargains, 23 the heartwood.
## i 0 to 9 along a limb, 10 to 15 the six ways its abilities split. 24 more to b is the next hero's side along the ring, and so on round
static func bough(b: int) -> int:
	if b == 96: return 37
	b %= 24; return 16 if b < 3 else 2 if b == 3 else 4 if b < 22 else 6 if b == 22 else 1
static func cls_at(h: Dictionary, b: int) -> String: return D.RING[(D.RING.find(h.cls) + b / 24) % 4]
static func leaf(h: Dictionary, b: int, i: int) -> Array: # what is cut there
	if b == 96: # the middle: the same for everyone, wherever they stand
		if i < 8 or i > 28: var m8: Array = D.MIDC[[0, 7, 0, 7, 1, 2, 3, 4][i] if i < 8 else [5, 6, 8][(i - 29) % 3]]; return ["c", "The Old Road" if i < 4 or i > 28 else "The Inner Ring", m8[0], m8[1]]
		if i == 28: return ["n", "m4"]
		var a8: int = (D.RING.find(h.cls) + (i - 8 if i < 12 else (i - 12) / 4)) % 4; if i < 12: return ["n", "m%d" % a8]
		var g8 := "g%d" % a8; var q8: int = (i - 12) % 4; return ["n", g8] if q8 == 3 else ["c", D.WHEEL[g8][0], D.WHEEL[g8][1][q8][0], D.WHEEL[g8][1][q8][1]]
	var c := cls_at(h, b); b %= 24
	if b == 3: return ["k", D.MEET[c][i]]
	if b == 23: return ["h", "heart"]
	if b == 22: return ["o", D.PACTS[i]]
	if b > 3: var w8: String = D.WHEELS[c][b - 4]; var wl8: Array = D.WHEEL[w8]; return ["n", w8] if i == 3 else ["c", wl8[0], wl8[1][i][0], wl8[1][i][1]]
	if i < 10: return D.TREE[c][b].x[i]
	return ["t", D.TREE[c][b].x[D.PAR[i]][1], i % 2]
static func leaf_n(e: Array) -> String: return e[1] if e[0] == "c" else D.WHEEL[e[1]][2] if e[0] == "n" else D.PACT[e[1]][0] if e[0] == "o" else D.HEART[0] if e[0] == "h" else D.SK[e[1]].n if e[0] == "s" else e[1] if e[0] == "p" else D.TW[e[1]][e[2]][0] if e[0] == "t" else D.KEY[e[1]][0]
static func roots(b: int, i: int) -> Array: # what it hangs frominside its own tree
	if b == 3: return [[i, 8], [i + 1, 4]]
	if b == 23 or b == 96: return []
	if b == 22: return [D.OAT[i]]
	if b > 3: return [D.WAT[b - 4]] if i == 0 else [[b, 0]] if i < 3 else [[b, 1], [b, 2]]
	return [] if i == 0 else [[b, D.PAR[i]]]
static var adj := {}
static func beside(b: int, i: int) -> Array: # everything it touches. a line runs both ways
	if adj.is_empty():
		for b2 in 24: for i2 in bough(b2): adj[b2 * 100 + i2] = []
		for b2 in 24:
			if b2 == 3: continue
			for i2 in bough(b2): if b2 > 2 or i2 < 10: for r in roots(b2, i2): adj[b2 * 100 + i2].append([int(r[0]), int(r[1])]); adj[int(r[0]) * 100 + int(r[1])].append([b2, i2])
	var k := b / 24 * 24; var o: Array = []
	if b == 96:
		if i < 4: for q in 3: o.append([i * 24 + q, 0])
		elif i > 28: o.append([(i - 29) / 2 * 24 + 2, 6] if i % 2 else [((i - 29) / 2 + 1) % 4 * 24, 2])
		for r in mids():
			if r[0] == i: o.append([96, r[1]])
			elif r[1] == i: o.append([96, r[0]])
		return o
	if b % 24 < 3 and i == 0: o.append([96, b / 24])
	if [b % 24, i] == [2, 6]: o.append([96, 29 + b / 24 * 2])
	if [b % 24, i] == [0, 2]: o.append([96, 30 + (b / 24 + 3) % 4 * 2])
	for r in adj[(b % 24) * 100 + i]: o.append([k + r[0], r[1]])
	if [b % 24, i] == D.CROSS[0]: o.append([(k + 72) % 96 + D.CROSS[1][0], D.CROSS[1][1]])
	if [b % 24, i] == D.CROSS[1]: o.append([(k + 24) % 96 + D.CROSS[0][0], D.CROSS[0][1]])
	return o
static var mid_ := []
static func mids() -> Array: # the lines of the middle: from, to, and whether it bends round
	if mid_.is_empty():
		for k in 4: var g := 12 + 4 * k; mid_.append_array([[k, 4 + k, 0], [4 + k, 8 + k, 1], [8 + k, 4 + (k + 1) % 4, 1], [8 + k, 28, 0], [8 + k, g, 0], [g, g + 1, 0], [g, g + 2, 0], [g + 1, g + 3, 0], [g + 2, g + 3, 0], [g + 1, 29 + 2 * k, 0], [g + 2, 30 + 2 * k, 0]])
	return mid_
static func seed_at(b: int, i: int) -> bool: return b == 23 or b < 3 and i == 0 # where your own begins
static func fed(h: Dictionary) -> int: # every point in the whole tree
	var n := 0
	for k in h.tree: n += int(h.tree[k])
	return n
static func spent(h: Dictionary, b: int) -> int:
	var n := 0
	for i in 16: n += int(h.tree.get("%d_%d" % [b, i], 0))
	return n
static func rank(h: Dictionary, b: int, i: int) -> int: return int(h.tree.get("%d_%d" % [b, i], 0))
static func why_not(h: Dictionary, b: int, i: int) -> String:
	var x := leaf(h, b, i); var k := b / 24 * 24; var lb := b % 24
	if rank(h, b, i) >= D.RMAX[x[0]]: return "Mastered"
	if x[0] == "h" and b != 23: return "The %s's own" % D.CLS[cls_at(h, b)].n
	if x[0] == "t":
		if rank(h, b, i ^ 1) > 0: return "You took the other road"
		if rank(h, b, D.PAR[i]) < 3: return "Needs %s at rank 3" % D.SK[x[1]].n
	elif lb == 3:
		for r in roots(3, i): if rank(h, k + r[0], r[1]) < 1: return "Comes after %s" % leaf_n(leaf(h, k + r[0], r[1]))
	elif rank(h, b, i) == 0 and not seed_at(b, i) and not beside(b, i).any(func(r): return rank(h, r[0], r[1]) > 0):
		return ("Opens from your first ability" if b == 96 and i == 0 else "Carve your way here first") if b > 23 else "Comes after its ring" if x[0] == "n" else "Comes after %s" % leaf_n(leaf(h, int(roots(b, i)[0][0]), int(roots(b, i)[0][1])))
	var need: int = D.NMEET if lb == 3 else D.NPACT if lb == 22 else D.NEED[i] if b < 3 else 5 if b == 23 else D.NMID if b == 96 and i < 4 else 0
	if fed(h) < need: return "Opens after %d points" % need
	if int(h.sp) <= 0: return "No points to spend"
	return ""
static func learn(h: Dictionary, b: int, i: int) -> bool:
	if why_not(h, b, i) != "": return false
	var k := "%d_%d" % [b, i]; h.tree[k] = int(h.tree.get(k, 0)) + 1; h.sp -= 1
	var x := leaf(h, b, i)
	if x[0] == "s" and not h.bar.has(x[1]) and h.bar.size() < 5: h.bar.append(x[1])
	return true
static func at_key(k: String) -> Array: return [int(k.get_slice("_", 0)), int(k.get_slice("_", 1))]
static func stuck(h: Dictionary, b: int, i: int) -> String: # what would fall if you took this away
	var r := rank(h, b, i); var x := leaf(h, b, i); var k := b / 24 * 24
	if x[0] == "s" and r <= 3: for q in [10, 11, 12, 13, 14, 15]: if D.PAR[q] == i and rank(h, b, q) > 0: return leaf_n(leaf(h, b, q))
	if r > 1 or x[0] in ["t", "h", "o"] or b % 24 == 3: return ""
	for q in 2: if roots(3, q).has([b % 24, i]) and b < 96 and rank(h, k + 3, q) > 0: return leaf_n(leaf(h, k + 3, q))
	var seen := {}; var todo: Array = [] # walk the lit lines from the start, and see what the walk no longer finds
	for q in 3: if rank(h, q, 0) > 0 and not (q == b and i == 0): todo.append([q, 0]); seen["%d_0" % q] = 1
	while todo.size():
		var n: Array = todo.pop_back()
		for e in beside(n[0], n[1]): var ek := "%d_%d" % e; if not seen.has(ek) and rank(h, e[0], e[1]) > 0 and not (e[0] == b and e[1] == i): seen[ek] = 1; todo.append(e)
	for ek in h.tree:
		var e := at_key(ek); if int(h.tree[ek]) < 1 or seen.has(ek) or e[0] == b and e[1] == i or e[0] == 23 or e[0] % 24 == 3 or e[0] < 96 and e[0] % 24 < 3 and e[1] > 9: continue
		return leaf_n(leaf(h, e[0], e[1]))
	return ""
static func back_cost(h: Dictionary) -> int: return 15 * int(h.l)
static func unlearn(h: Dictionary, b: int, i: int) -> bool: # one point back in your hand
	var k := "%d_%d" % [b, i]; if rank(h, b, i) < 1 or stuck(h, b, i) != "": return false
	var x := leaf(h, b, i); h.tree[k] = int(h.tree[k]) - 1; h.sp += 1
	if int(h.tree[k]) <= 0: h.tree.erase(k); if x[0] == "s": h.bar.erase(x[1])
	return true
static var twc := {}
static func skt(s: String, tw: int) -> Dictionary: # an ability, the way you have shaped it
	if tw <= 0 or not D.TW.has(s): return D.SK[s]
	var c := s + str(tw); if twc.has(c): return twc[c]
	var k: Dictionary = (D.SK[s] as Dictionary).duplicate(); var m: Dictionary = D.TW[s][clampi(tw, 1, 2) - 1][3]
	for q: String in m:
		if q.begins_with("x_"): var t := q.substr(2); k[t] = k.get(t, 1.0) * m[q]
		elif q.begins_with("a_"): var t := q.substr(2); k[t] = k.get(t, 0) + m[q]
		else: k[q] = m[q]
	twc[c] = k; return k
static var skat := {}
static func home_of(s: String) -> Array: # whose it is, and where it sits: [hero, path, place]
	if skat.is_empty(): for c in D.TREE: for b in 3: for i in 10: if D.TREE[c][b].x[i][0] == "s": skat[D.TREE[c][b].x[i][1]] = [c, b, i]
	return skat.get(s, [])
static func spot(h: Dictionary, s: String) -> Array: # the same, counted from your own start
	var o := home_of(s); return [] if o.is_empty() or not D.RING.has(h.get("cls", "")) else [(D.RING.find(o[0]) - D.RING.find(h.cls) + 4) % 4 * 24 + int(o[1]), int(o[2])]
static func twist(h: Dictionary, s: String) -> int: # 0 as it was, 1 or 2 for the road you took
	var o := spot(h, s); if o.is_empty(): return 0
	var q: int = {0: 10, 3: 12, 7: 14}[o[1]]; return 1 if rank(h, o[0], q) > 0 else 2 if rank(h, o[0], q + 1) > 0 else 0
static func sk(h: Dictionary, s: String) -> Dictionary: return skt(s, twist(h, s))
static func limb(h: Dictionary, s: String) -> int: var o := spot(h, s); return -1 if o.is_empty() else o[0]
static func branch(h: Dictionary, b: int) -> Dictionary: return D.TREE[cls_at(h, b)][b % 24]
static func rkm(r: int) -> float: return 0.58 + 0.23 * (r - 1) # a first rank is a promise, a fifth is a storm
static func rkn(k: Dictionary, r: int) -> int: var n: int = k.get("n_", 1); return n if n < 3 or r >= 3 else maxi(2, ceili(n * (0.5 if r < 2 else 0.75)))
static func aff_line(k: String, cls: String) -> String: # the words for a stat, with your own paths by name
	return "+%s to " + str(D.TREE[cls][int(k[1])].n) + " abilities" if k in ["b0", "b1", "b2"] and D.TREE.has(cls) else D.AFF[k][0]
static func path_bonus(h: Dictionary, s: Dictionary, sk: String) -> int: # gear that favours one path
	var b := limb(h, sk); return int(s["b%d" % b]) if b >= 0 and b < 3 else 0
static func grant_wait(s: Dictionary, sk: String) -> float: return maxf(6.0, D.SK[sk].cd * 1.15) * s.cd
static func skill_rank(h: Dictionary, s: String) -> int: var o := spot(h, s); return 0 if o.is_empty() else rank(h, o[0], o[1])
static func skill_branch(h: Dictionary, s: String) -> Dictionary: var o := home_of(s); return {} if o.is_empty() else D.TREE[o[0]][o[1]]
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
	s["keys"] = {}; blood(s, h)
	for tk in h.tree:
		var r: int = int(h.tree[tk]); if r < 1: continue
		var at := at_key(tk); var x := leaf(h, at[0], at[1])
		match x[0]:
			"p": s[x[2]] += x[3] * r
			"c": s[x[2]] += x[3]
			"k": s.keys[x[1]] = 1
			"o": s.keys["o_" + x[1]] = 1
			"n":
				if s.keys.has("n_" + x[1]): s.dmg += 8.0; s.life += 4.0 # two hearts of one kind
				s.keys["n_" + x[1]] = 1
			"h": s.dmg += 2.0 * r; s.life += 1.0 * r
	if s.keys.has("n_m2"): for wn in h.wl: for q in D.STEP: s.dmg += 1.0 if int(h.wl[wn][0]) >= q else 0.0
	if s.keys.has("n_m4"): for k in 4: for b in 3: s.dmg += 4.0 if [0, 3, 7].any(func(q): return rank(h, k * 24 + b, q) > 0) else 0.0
	if s.keys.has("n_m1") and s.has("gods"): for q in s.gods: s.dmg += 4.0 if int(q) >= 5 else 0.0
	if s.keys.has("o_hands"): s.atk += 80.0; s.abl -= 40.0
	if s.keys.has("o_words"): s.atk -= 50.0; s.abl += 45.0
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
	if s.keys.has("o_glass"): s.maxhp *= 0.5; s.wd *= 1.5
	if s.keys.has("o_dry"): s.reg += 0.03 * s.maxhp
	if s.keys.has("o_blunt"): s.wd *= 1.35
	s["critc"] = 0.0 if s.keys.has("o_blunt") else clampf(0.05 + s.crit / 100.0, 0.0, 0.85); s["critm"] = 1.6 + s.critd / 100.0
	s["rate"] = D.WPN[w].rate * (1.0 + s.as / 100.0); s["spd"] = c.spd * (1.0 + minf(s.ms, 60.0) / 100.0); s["cd"] = (0.5 if s.keys.has("o_paid") else 1.0) / (1.0 + s.cdr / 100.0); s["ar"] = sqrt(1.0 + s.area / 100.0)
	return s
static func dps(h: Dictionary) -> float: var s := stats(h); return s.wd * D.WPN[s.w].m * s.rate * (1.0 + s.critc * (s.critm - 1.0))
