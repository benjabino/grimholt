class_name Level extends RefCounted
## One place: an open moor or a dungeon. Built from its number alone, so every phone in a party gets the same one.
var W := 128; var H := 128
var kind := "over"; var area := 0; var def := {}; var lvl := 1; var tier := 0; var sd := 0
var solid := PackedByteArray(); var img: Image
var props: Array = []       # [x, y, atlas name, solid, light, flag]
var chunk := {}             # chunk id -> prop indices
var packs: Array = []       # {x,y,l,mobs,elite,zone}
var objs: Array = []        # {k,x,y,...}
const CAMP := [ # where things stand, in steps on the screen from where you wake
	{"mark": Vector2(-322, 62), "wagon": Vector2(-300, -128), "gamb": Vector2(-212, -92), "elder": Vector2(74, -134), "stash": Vector2(166, -86), "smith": Vector2(238, 12), "forge": Vector2(300, 34), "flag": Vector2(96, 6), "gate": Vector2(-136, -172)},
	{"mark": Vector2(256, 78), "wagon": Vector2(-306, -10), "gamb": Vector2(-214, 8), "elder": Vector2(-76, -134), "stash": Vector2(-112, 46), "smith": Vector2(178, -112), "forge": Vector2(240, -96), "flag": Vector2(104, 14), "gate": Vector2(-186, -146)},
	{"mark": Vector2(-24, -190), "wagon": Vector2(318, -150), "gamb": Vector2(236, -128), "elder": Vector2(-196, -84), "stash": Vector2(-128, 58), "smith": Vector2(-270, 18), "forge": Vector2(-334, 40), "flag": Vector2(104, 24), "gate": Vector2(214, -34)},
	{"mark": Vector2(272, 60), "wagon": Vector2(-292, 36), "gamb": Vector2(-200, 52), "elder": Vector2(74, -134), "stash": Vector2(94, -14), "smith": Vector2(-196, -92), "forge": Vector2(-258, -78), "flag": Vector2(168, -84), "gate": Vector2(-118, -176)}]
var start := Vector2.ZERO; var hub := Vector2.ZERO; var boss_at := Vector2.ZERO; var door_at := Vector2.ZERO; var door2_at := Vector2.ZERO
var R := RandomNumberGenerator.new(); var N := FastNoiseLite.new(); var N2 := FastNoiseLite.new()
var paths: Array = []; var walls := PackedByteArray(); var rooms: Array = []; var bounty := Vector2.ZERO; var qgiant := Vector2.ZERO; var qslay := Vector2.ZERO
func at(x: int, y: int) -> int: return 1 if x < 0 or y < 0 or x >= W or y >= H else solid[y * W + x]
func wet(p: Vector2) -> bool: # the shore you can see, not the tile it sits in
	if kind != "over": return false
	var q := p - Vector2(0.5, 0.5); var x := int(floorf(q.x)); var y := int(floorf(q.y)); if x < 0 or y < 0 or x >= W - 1 or y >= H - 1: return false
	if at(x, y) != 2 and at(x + 1, y) != 2 and at(x, y + 1) != 2 and at(x + 1, y + 1) != 2: return false
	var f := q - Vector2(x, y); return lerpf(lerpf(img.get_pixel(x, y).a, img.get_pixel(x + 1, y).a, f.x), lerpf(img.get_pixel(x, y + 1).a, img.get_pixel(x + 1, y + 1).a, f.x), f.y) > 0.58
func tclear(p: Vector2, r: float) -> bool:
	return at(int(floor(p.x - r)), int(floor(p.y - r))) != 1 and at(int(floor(p.x + r)), int(floor(p.y - r))) != 1 and at(int(floor(p.x - r)), int(floor(p.y + r))) != 1 and at(int(floor(p.x + r)), int(floor(p.y + r))) != 1 and not wet(p)
const FRAIL := ["pillar", "idol", "prow", "roost", "sarc", "totem", "grave", "rock", "srock", "arock", "table", "rack", "cauldron", "boxes", "hides", "forge", "strunk", "spike", "bram", "char"]
func frail(p: Vector2, r: float) -> int: # what stands in a lord's own hall and would not survive him
	if kind != "dun" or theme >= 0 or p.distance_to(boss_at) > 13.0: return -1
	var b := -1; var bd := r
	for i in props.size():
		var q: Array = props[i]; if int(q[3]) != 1 or float(q[4]) > 0.0 or not (q[2] as String).rstrip("0123456789") in FRAIL: continue
		var d := p.distance_to(Vector2(q[0], q[1])); if d < bd: bd = d; b = i
	return b
func fell(i: int) -> void: # and then it does not stand there any more
	var q: Array = props[i]; q[3] = 0; q[2] = ""; var c := Vector2(q[0], q[1])
	for j in range(int(c.y) - 2, int(c.y) + 3): for k in range(int(c.x) - 2, int(c.x) + 3):
		var l: Array = cir.get(j * W + k, [])
		for n in range(l.size() - 1, -1, -1): if Vector2(l[n].x, l[n].y).distance_to(c) < 0.05: l.remove_at(n)
func clear(p: Vector2, r: float) -> bool:
	if not tclear(p, r): return false
	for c in cir.get(int(p.y) * W + int(p.x), []): if Vector2(p.x - c.x, p.y - c.y).length() < c.z + r: return false
	return true
func slide(p: Vector2, v: Vector2, r: float) -> Vector2: # walls stop you; round things turn you aside
	var o := p; var n := Vector2(p.x + v.x, p.y); if tclear(n, r): p = n
	n = Vector2(p.x, p.y + v.y); if tclear(n, r): p = n
	for c in cir.get(int(p.y) * W + int(p.x), []):
		var d := Vector2(p.x - c.x, p.y - c.y); var m: float = c.z + minf(r, 0.20); if d.length() >= m: continue
		n = Vector2(c.x, c.y) + (d.normalized() if d.length() > 0.001 else Vector2(1, 0)) * m; p = n if tclear(n, r) else o
	return p
const WIDE := {"dead": 0.17, "aut": 0.17, "moor": 0.17, "char": 0.17, "fir": 0.20, "sfir": 0.20, "rock": 0.42, "srock": 0.42, "arock": 0.42, "grave": 0.20, "spike": 0.09, "brazier": 0.17, "pillar": 0.32, "sarc": 0.50, "campfire": 0.34, "barrel": 0.20, "urn": 0.16, "boxes": 0.34, "table": 0.34, "logs": 0.42, "hay": 0.34, "hides": 0.30, "rack": 0.32, "cauldron": 0.24, "forge": 0.42, "wagon": 0.70, "tent": 0.80, "gallows": 0.62, "roost": 0.34, "prow": 0.75, "idol": 0.66, "weeper": 0.82, "kiln": 1.08}
var cir := {} # tile -> the round things that reach into it
func disk(x: float, y: float, r: float) -> void:
	var c := Vector3(x, y, r)
	for j in range(int(floorf(y - r - 0.6)), int(floorf(y + r + 0.6)) + 1): for i in range(int(floorf(x - r - 0.6)), int(floorf(x + r + 0.6)) + 1): var k := j * W + i; if not cir.has(k): cir[k] = []
	for j in range(int(floorf(y - r - 0.6)), int(floorf(y + r + 0.6)) + 1): for i in range(int(floorf(x - r - 0.6)), int(floorf(x + r + 0.6)) + 1): cir[j * W + i].append(c)
var pal := {} # which stretches of the palisade really stand
func fenced(a: Vector2, b: Vector2) -> bool: # stakes between here and there
	if kind != "over" or pal.is_empty(): return false
	var hb := Vector2(floorf(hub.x), floorf(hub.y)); if maxf(absf(a.x - hb.x), absf(a.y - hb.y)) < 12.0 == (maxf(absf(b.x - hb.x), absf(b.y - hb.y)) < 12.0): return false
	for sd in [-12.0, 12.0]:
		var ly: float = hb.y + sd; if (a.y - ly) * (b.y - ly) < 0.0: var x := lerpf(a.x, b.x, (ly - a.y) / (b.y - a.y)); if pal.has(int(ly) * W + int(x)): return true
		var lx: float = hb.x + sd; if (a.x - lx) * (b.x - lx) < 0.0: var y := lerpf(a.y, b.y, (lx - a.x) / (b.x - a.x)); if pal.has(-(int(y) * W + int(lx)) - 1): return true
	return false
const BRUSH := [["trunk1", "stump1", "bram1", "fern1", "fern1", "fern3", "fern2", "fern1", "stump1"], ["trunk2", "stump2", "bram2", "fern2", "fern2", "fern1", "bram2", "fern3"], ["strunk", "stump2", "bram4", "fern3", "bram4", "fern3"], ["ctrunk", "bram3", "bram3", "stump2"]]
func brush(x: float, y: float) -> void: var l: Array = BRUSH[area]; var n: String = l[R.randi() % l.size()]; prop(x, y, n, 1 if n.contains("trunk") or n.contains("stump") else 0) # what grows and rots between the trees
const ROOM := {"rock1": 5.0, "rock2": 3.5, "rock3": 17.0, "srock1": 5.0, "srock2": 13.0, "arock1": 4.5, "arock2": 10.0, "grave1": 6.0, "grave2": 6.0, "grave3": 6.0} # how far off the next one just like it must be
var last_of := {}
func odd(l: Array, x: float, y: float) -> void: # a stone you have not just seen
	var i0 := R.randi() % l.size(); var p := Vector2(x, y)
	for k in l.size():
		var n: String = l[(i0 + k) % l.size()]; var g: float = ROOM.get(n, 5.0); var seen: PackedVector2Array = last_of.get(n, PackedVector2Array()); var ok := true
		for i in range(seen.size() - 1, -1, -1): if seen[i].distance_squared_to(p) < g * g: ok = false; break
		if ok: seen.append(p); last_of[n] = seen; prop(x, y, n, 1); return
	if kind == "over": brush(x, y)
func prop(x: float, y: float, n: String, s := 0, light := 0.0, fl := "") -> void:
	props.append([x, y, n, s, light, fl])
	if s:
		if n == "palx" or n == "paly": for k in [-0.34, 0.0, 0.34]: disk(x + (k if n == "palx" else 0.0), y + (0.0 if n == "palx" else k), 0.20)
		elif n == "larder": disk(x + 1.11, y - 0.61, 0.38); disk(x - 1.11, y + 0.61, 0.38); for i in 5: disk(x + (i - 2) * 0.34, y - (i - 2) * 0.19, 0.12)
		elif n == "fallen": disk(x, y, 0.80); for q in [[0.98, -0.02, 0.36], [0.10, 1.16, 0.36], [-0.62, 0.95, 0.12]]: disk(x + q[0], y + q[1], q[2])
		elif n.contains("trunk"): for k in [-1.0, -0.5, 0.0, 0.5, 1.0]: disk(x + 0.25 * k, y - 0.62 * k, 0.15)
		else: disk(x, y, float(WIDE.get(n, WIDE.get(n.rstrip("0123456789"), 0.24))))
func block(x: float, y: float, rx: int, ry: int) -> void:
	for j in range(-ry, ry + 1): for i in range(-rx, rx + 1): solid[clampi(int(y) + j, 0, H - 1) * W + clampi(int(x) + i, 0, W - 1)] = 1
func setup(s: int) -> void:
	sd = s; R.seed = s; N.seed = s; N.frequency = 0.075; N.fractal_octaves = 3; N2.seed = s + 7; N2.frequency = 0.035
	solid.resize(W * H); img = Image.create(W, H, false, Image.FORMAT_RGBA8)
static func dseg(p: Vector2, a: Vector2, b: Vector2) -> float: var t := clampf((p - a).dot(b - a) / maxf((b - a).length_squared(), 0.001), 0, 1); return p.distance_to(a + (b - a) * t)
func dpath(p: Vector2) -> float:
	var m := 99.0
	for s in paths: m = minf(m, dseg(p, s[0], s[1]))
	return m
func prog(p: Vector2) -> float: return clampf(((p.x - hub.x) + (hub.y - p.y)) / 158.0, 0.0, 1.0)
func lv_at(p: Vector2) -> int: return int(round(lerpf(def.lv[0], def.lv[1], prog(p)))) + tier * 38 if kind == "over" else lvl
func lvl_hi() -> int: return lvl if deep > 0 else (int(def.lv[1]) if kind == "over" else int(def.lv)) + tier * 38
func zone_at(p: Vector2) -> int: return clampi(int(prog(p) * 3.0), 0, 2)
func wind(a: Vector2, b: Vector2, n: int, amp: float) -> Vector2:
	var l := a; var nr := (b - a).normalized().orthogonal()
	for i in range(1, n + 1):
		var q := a.lerp(b, i / float(n)); if i < n: q += nr * R.randf_range(-amp, amp)
		q = q.clamp(Vector2(15, 15), Vector2(W - 15, H - 15)); paths.append([l, q]); l = q
	return b
func overworld(i: int, t := 0) -> Level:
	kind = "over"; area = i; def = D.AREAS[i]; tier = t; setup(def.seed + 1)
	hub = Vector2(25, 103); start = hub + Vector2(1.5, 2.5); door_at = Vector2(104, 24); var mid := Vector2(64, 64)
	wind(hub, mid, 4, 13.0); wind(mid, door_at, 4, 13.0); var spots: Array = []
	for q in [Vector2(28, 58), Vector2(58, 98), Vector2(98, 72), Vector2(66, 26), Vector2(100, 100), Vector2(34, 28)]:
		var p: Vector2 = q + Vector2(R.randf_range(-6, 6), R.randf_range(-6, 6)); spots.append(p); var near := mid; var bd := 1e9
		for s in paths: if p.distance_to(s[1]) < bd and p.distance_to(s[1]) > 4: bd = p.distance_to(s[1]); near = s[1]
		wind(near, p, 3, 7.0)
	if def.has("dun2"): door2_at = spots[4]
	bounty = spots[3]
	var sites: Array = [] # places somebody would remember, a little way off the road
	for k in 1500:
		if sites.size() >= 18: break
		var q := Vector2(R.randf_range(16, W - 16), R.randf_range(16, H - 16)); var dq := dpath(q)
		if dq < 4.6 or dq > 9.0 or q.distance_to(hub) < 19.0 or q.distance_to(door_at) < 9.0 or N2.get_noise_2d(q.x + 300, q.y) < -0.26: continue
		if spots.any(func(a): return (a as Vector2).distance_to(q) < 8.5) or sites.any(func(a): return (a as Vector2).distance_to(q) < 12.5): continue
		sites.append(q)
	var tr: Array = def.trees; var rk: Array = def.rocks
	for y in H:
		for x in W:
			var p := Vector2(x + 0.5, y + 0.5); var dp := dpath(p); var dh := p.distance_to(hub); var edge := mini(mini(x, y), mini(W - 1 - x, H - 1 - y)); var ds := 99.0
			for s in spots: ds = minf(ds, p.distance_to(s))
			ds = minf(ds, p.distance_to(door_at)); var n := N.get_noise_2d(x, y); var n2 := N2.get_noise_2d(x + 300, y)
			var wood := n > 0.13 and dp > 2.6 and dh > 13.5 and ds > 6.5
			var near_ := 99.0
			for s in sites: near_ = minf(near_, p.distance_to(s))
			if near_ < 4.8: wood = false
			if edge < 11: wood = true
			var cl := N.get_noise_2d(x * 2.3 + 500.0, y * 2.3); var thick := clampf(0.62 + cl * 2.6, 0.22, 1.40); var tuft := 3.0 if cl > 0.13 else 0.30 # things grow in company
			var bog := n2 < -0.36 and dp > 4.5 and dh > 17 and ds > 8 and edge > 12 and not wood
			img.set_pixel(x, y, Color(clampf(1.25 - dp * 0.42, 0, 1) * (0.86 if dh > 9 else 0.4), clampf(1.45 - dh / 7.0, 0, 1), clampf(n2 * 2.6 - (0.30 if area == 0 else 0.0), 0, 0.85), 0.0))
			if bog: img.set_pixel(x, y, Color(0, 0, 0, clampf((-0.30 - n2) * 9.0, 0.0, 1.0)))
			if bog and n2 < -0.40: solid[y * W + x] = 2
			var u := R.randf(); var jx := x + R.randf_range(0.2, 0.8); var jy := y + R.randf_range(0.2, 0.8)
			if wood:
				if edge < 9: solid[y * W + x] = 1 # only the end of the world is a wall; a wood is just trees
				if edge < 11: # and it looks like one: nothing but trunks and stone
					if u < 0.66: prop(jx, jy, tr[R.randi() % tr.size()], 1)
					elif u < 0.95: odd(rk, jx, jy)
				elif (x + y * 2) % 3 != 0:
					if u < 0.34 * thick: prop(jx, jy, tr[R.randi() % tr.size()], 1)
					elif u < 0.41 * thick: odd(rk, jx, jy)
					elif u < 0.62 * thick: brush(jx, jy)
			elif not bog and dh > 13 and near_ > 4.4:
				var v_ := R.randf()
				if dp > 1.6 and v_ > 1.0 - 0.040 * tuft: brush(jx, jy)
				if dp > 1.9 and v_ < 0.012 * tuft: prop(jx, jy, tr[R.randi() % tr.size()], 1)
				elif dp > 1.6 and v_ < 0.024 * tuft: odd(rk, jx, jy)
				elif u < 0.0008: prop(jx, jy, ["skulls", "skulls1", "skulls2"][R.randi() % 3])
				elif dp > 1.2 and u < 0.0022: prop(jx, jy, "spike", 1)
				elif dp > 1.5 and u < 0.0040 and x > 40: odd(["grave1", "grave2", "grave3"], jx, jy)
				elif u < 0.0095: objs.append({"k": "pot", "x": jx, "y": jy, "n": ["urn", "barrel"][R.randi() % 2]})
	for k in sites.size(): site(sites[k], (k * 5 + area) % 6, k)
	# the hub: a walled yard around one fire. Everything you need is on one screen, and no two camps are laid out alike
	start = hub + Vector2(2.9, 2.9)
	var C: Dictionary = CAMP[area]; var keep: Array = [] # [where on screen, half width, room behind, room in front]
	var at_ := func(q: Vector2) -> Vector2: return start + Vector2(q.x / 32.0 + q.y / 16.0, q.y / 16.0 - q.x / 32.0) * 0.5
	var big := func(k: String, n: String, light: float, hw: float, up: float, dn: float, bl: int) -> void:
		var p: Vector2 = at_.call(C[k]); prop(p.x, p.y, n, 1, light)
		keep.append([C[k], hw, up, dn])
	big.call("mark", ["gallows", "roost", "prow", "idol"][area], 0.6 if area == 3 else 0.0, 104.0, 150.0, 44.0, 2); big.call("wagon", "wagon", 0.0, 84.0, 84.0, 34.0, 1); big.call("forge", "forge", 0.8, 58.0, 64.0, 30.0, 0)
	for e in [["elder", "elder", "N" + def.elder], ["stash", "stash", "stash"], ["smith", "smith", "Nsmith"], ["gamb", "gamb", "Ngamb"], ["flag", "flag", "flag"], ["gate", "gate", "gate"]]:
		var p: Vector2 = at_.call(C[e[0]]); objs.append({"k": e[1], "x": p.x, "y": p.y, "n": e[2]}); keep.append([C[e[0]], 40.0 if e[0] != "gate" else 58.0, 50.0 if e[0] != "gate" else 74.0, 34.0])
	prop(hub.x, hub.y, "campfire", 1, 1.15); keep.append([Vector2(0, -93), 50.0, 60.0, 40.0]); keep.append([Vector2.ZERO, 60.0, 30.0, 50.0])
	var turn := func(x: float, y: float) -> Vector2: return hub + [Vector2(x, y), Vector2(y, x), Vector2(-x, -y), Vector2(-y, -x)][area]
	var free := func(p: Vector2, g: float) -> bool:
		var q: Vector2 = (p - start); q = Vector2((q.x - q.y) * 32.0, (q.x + q.y) * 16.0)
		for e in keep: var d: Vector2 = q - e[0]; if absf(d.x) < float(e[1]) + g and d.y > -float(e[2]) - g * 0.4 and d.y < float(e[3]) + g * 0.4: return false
		return true
	var lh: Vector2 = hub + (Vector2(-5.6, -7.4) if area % 2 == 0 else Vector2(-7.4, -5.6)); prop(lh.x, lh.y, "longhouse", 0); block(lh.x, lh.y, 2, 2)
	for e in [[-9.0, -1.6], [-1.2, 8.8], [7.6, 3.2], [8.6, -5.0], [1.8, -8.8], [5.4, 7.8]]:
		var p: Vector2 = turn.call(e[0], e[1]); if free.call(p, 34.0) and p.distance_to(lh) > 4.5: prop(p.x, p.y, "tent", 1); var d := p - start; keep.append([Vector2((d.x - d.y) * 32.0, (d.x + d.y) * 16.0), 44.0, 40.0, 26.0])
	for e in [[-2.6, -1.4], [2.6, 2.0], [6.2, -2.6], [-3.0, 4.0], [0.6, -5.4], [-6.4, 0.4]]: var p: Vector2 = turn.call(e[0], e[1]); if free.call(p, 6.0): prop(p.x, p.y, "brazier", 1, 0.75); var d := p - start; keep.append([Vector2((d.x - d.y) * 32.0, (d.x + d.y) * 16.0), 22.0, 26.0, 16.0])
	var stuff := [[-1.0, -5.2, "boxes"], [-4.6, -3.4, "table"], [-6.6, -3.6, "barrel"], [-2.6, -5.9, "barrel"], [-7.2, -4.3, "logs"], [1.4, -6.6, "hides"], [3.2, -7.6, "logs"], [4.4, -3.9, "boxes"], [2.4, -4.5, "barrel"], [6.9, -6.2, "rack"], [8.2, -3.4, "barrel"], [8.0, -1.2, "hay"], [5.4, 0.6, "boxes"], [7.2, 5.6, "hay"], [4.6, 6.6, "cauldron"], [6.4, 1.4, "barrel"], [2.0, 6.6, "table"], [-5.6, 2.2, "barrel"], [-7.0, 1.2, "hides"], [-8.0, 3.4, "hay"], [-4.4, 1.2, "urn"], [-7.6, 6.2, "barrel"], [0.6, 7.8, "urn"], [-9.4, 1.4, "logs"], [-0.2, -8.2, "hay"], [3.4, 9.0, "boxes"], [-5.0, 7.6, "rack"], [9.4, 1.0, "logs"]]
	for k in stuff.size():
		var e: Array = stuff[k]; var p: Vector2 = turn.call(e[0], e[1]); if not free.call(p, 16.0) or p.distance_to(lh) < 3.6: continue
		prop(p.x, p.y, stuff[(k + area * 7) % stuff.size()][2], 1); var d := p - start; keep.append([Vector2((d.x - d.y) * 32.0, (d.x + d.y) * 16.0), 24.0, 20.0, 12.0])
	var hb := Vector2(floorf(hub.x), floorf(hub.y)); var E := 12 # a palisade on the grid, open only where a road goes through
	for k in range(-E, E):
		for sd in [-1, 1]:
			for ax in 2:
				var q := hb + (Vector2(k + 0.5, sd * E) if ax == 0 else Vector2(sd * E, k + 0.5)); if dpath(q) < 2.6: continue
				prop(q.x, q.y, "palx" if ax == 0 else "paly", 1); pal[(int(q.y) * W + int(q.x)) if ax == 0 else -(int(q.y) * W + int(q.x)) - 1] = 1
				if k % 6 == 3 and sd == 1: prop(q.x + (0.0 if ax == 0 else 1.2), q.y + (1.2 if ax == 0 else 0.0), "spike", 1)
	for y in range(int(hub.y) - 13, int(hub.y) + 14): # trodden mud, with stone only where feet need it
		for x in range(int(hub.x) - 13, int(hub.x) + 14):
			var p := Vector2(x + 0.5, y + 0.5); var dh := p.distance_to(hub); if dh > 13.0: continue
			var c := img.get_pixel(x, y); var nz := N.get_noise_2d(x * 3.1, y * 3.1); c.g = clampf(1.05 - dh / 5.2 + nz * 0.9, 0, 1); if dpath(p) < 1.3 and dh < 11: c.g = maxf(c.g, 0.62 + nz * 0.5)
			c.r = clampf(0.95 - maxf(0.0, dh - 9.0) * 0.25 + nz * 0.5, 0, 1); c.b = 0.0; c.a = 0.0
			if area == 2 and dh > 2.6: var dr := clampf((N2.get_noise_2d(x * 9.0, y * 9.0) + 0.10 + dh * 0.018) * 4.0, 0.0, 1.0); c.r *= 1.0 - dr; c.g *= 1.0 - dr * 0.7 # the snow gets in
			if dh > 8.2 and dpath(p) > 2.0 and R.randf() < 0.05: prop(p.x, p.y, [["fern1", "fern3", "bram1"], ["fern2", "bram2", "fern3"], ["bram4", "fern3", "bram4"], ["bram3", "bram3", "bram3"]][area][R.randi() % 3], 0)
			img.set_pixel(x, y, c)
	# doors
	prop(door_at.x, door_at.y, def.dun.ent, 0); block(door_at.x - 1, door_at.y - 1, 1, 1); objs.append({"k": "door", "x": door_at.x + 1.4, "y": door_at.y + 1.4, "n": "", "to": 1})
	if def.has("dun2"): prop(door2_at.x, door2_at.y, def.dun2.ent, 0); block(door2_at.x - 1, door2_at.y - 1, 1, 1); objs.append({"k": "door", "x": door2_at.x + 1.4, "y": door2_at.y + 1.4, "n": "", "to": 2})
	for j in spots.size():
		var s: Vector2 = spots[j]
		for m in 5: var a := R.randf() * TAU; var q := s + Vector2(cos(a), sin(a)) * R.randf_range(2.5, 5.0); prop(q.x, q.y, ["grave1", "spike", "skulls", "brazier", "grave3"][m], 0 if m == 2 else 1, 0.8 if m == 3 else 0.0)
		if j != 4 or not def.has("dun2"): objs.append({"k": "rune", "x": s.x, "y": s.y, "n": "%s_%d" % [def.rune, (j + 1) % 4]})
	for k in 12: var q := spot(); objs.append({"k": "rune", "x": q.x, "y": q.y, "n": "%s_%d" % [def.rune, k % 4]})
	for k in 13: var q := spot(); objs.append({"k": "chest", "x": q.x, "y": q.y, "n": "chest"})
	for s in spots: packs.append(mkpack(s + Vector2(2, 1), R.randf() < 0.5))
	for q in props: # and two places on every road: the thing you came to see, and the one the whole land is afraid of
		if q[2] == D.QMARK[area] and q[3] == 1 and Vector2(q[0], q[1]).distance_to(hub) > 16.0 and qslay == Vector2.ZERO: qslay = Vector2(q[0], q[1])
		if q[2] == D.GIANT[area] and (qgiant == Vector2.ZERO or Vector2(q[0], q[1]).distance_to(hub) < qgiant.distance_to(hub)): qgiant = Vector2(q[0], q[1])
	if qslay != Vector2.ZERO:
		var qk := mkpack(qslay + Vector2(1.9, 1.9), true)
		while qk.mobs.size() < 6: qk.mobs.append(qk.mobs[R.randi() % qk.mobs.size()])
		qk.mobs = qk.mobs.slice(0, 7); qk["quest"] = 1; qk.elite = true; qk.l = int(qk.l) + 1; packs.append(qk)
	for k in 42: # room between them, so that each one is a fight and not a crowd
		var q := spot()
		for tr_ in 10: # a pack to itself, and ground between them to breathe on
			if q.distance_to(hub) > 17 and not packs.any(func(o): return Vector2(o.x, o.y).distance_squared_to(q) < 132.0): break
			q = spot()
		if q.distance_to(hub) > 17: packs.append(mkpack(q, R.randf() < 0.16))
	return done()
func site(c: Vector2, kd: int, k: int) -> void:
	var put_ := func(x: float, y: float, n: String, s := 1, li := 0.0) -> void: prop(c.x + x, c.y + y, n, s, li)
	var rk: Array = def.rocks; var tr: Array = def.trees; var a0 := R.randf() * TAU
	if k == 1 or k == 6: # one thing in each land you will tell somebody about
		put_.call(0.0, 0.0, ["weeper", "larder", "fallen", "kiln"][area], 1, [0.0, 0.0, 0.0, 1.0][area]); for i in 5: var a := a0 + i * TAU / 5.0; put_.call(cos(a) * 3.0, sin(a) * 3.0, [["grave1", "skulls", "grave2", "skulls1", "grave3"], ["bram2", "skulls", "fern2", "skulls1", "bram2"], ["skulls", "spike", "skulls2", "spike", "skulls1"], ["skulls1", "bram3", "skulls", "spike", "skulls2"]][area][i], 1 if area == 0 and i % 2 == 0 else 0)
		return
	if k == 9: put_.call(0.0, 0.0, ["gallows", "roost", "prow", "idol"][area], 1, 0.6 if area == 3 else 0.0); for i in 4: var a := a0 + i * TAU / 4.0; put_.call(cos(a) * 2.4, sin(a) * 2.4, ["skulls", "spike", "skulls1", "spike"][i], i % 2); return
	match kd:
		0: # a ring of stones, and what was left in the middle
			for i in 8: var a := a0 + i * TAU / 8.0; if i != 3: put_.call(cos(a) * 3.1, sin(a) * 3.1, "grave2" if i % 3 == 1 else rk[i % rk.size()])
			put_.call(0.0, 0.0, "brazier", 1, 0.8); put_.call(0.9, 0.7, "skulls", 0); put_.call(-1.0, 0.5, "skulls2", 0)
		1: # somebody's last journey
			put_.call(0.0, 0.0, "wagon"); for e in [[2.0, 0.6, "barrel"], [1.5, 1.7, "boxes"], [-1.8, 1.3, "barrel"], [-0.4, 2.3, "logs"], [2.8, -0.9, "skulls1"], [-2.3, -0.8, "skulls"], [0.7, 2.9, "hides"]]: put_.call(e[0], e[1], e[2], 0 if (e[2] as String).begins_with("sk") else 1)
		2: # a graveyard, in rows, as the living like it
			for i in 4: for j in 3: if R.randf() < 0.84: put_.call(-2.7 + i * 1.8 + R.randf_range(-0.15, 0.15), -1.9 + j * 1.9 + R.randf_range(-0.15, 0.15), ["grave1", "grave2", "grave3"][R.randi() % 3])
			put_.call(3.9, 0.0, tr[R.randi() % tr.size()]); put_.call(-3.9, -0.3, "brazier", 1, 0.7); put_.call(0.1, 3.4, "skulls2", 0)
		3: # they stood here with their backs together
			for i in 7: var a := a0 + i * 0.62; put_.call(cos(a) * 3.0, sin(a) * 3.0, "spike")
			for e in [[0.3, 0.2, "skulls"], [-0.9, 0.9, "skulls1"], [1.1, -0.8, "skulls2"], [0.4, 1.5, "skulls"]]: put_.call(e[0], e[1], e[2], 0)
			put_.call(-0.6, -0.9, "rack"); put_.call(1.9, 1.2, "totem")
		4: # the old wood, lying down
			var l: Array = BRUSH[area]; put_.call(-1.2, -0.4, l[0]); put_.call(1.6, 1.1, l[0]); put_.call(0.6, -1.9, l[1] if area != 3 else "bram3", 1 if area != 3 else 0)
			for i in 9: var a := a0 + i * 0.7; put_.call(cos(a) * R.randf_range(1.6, 3.4), sin(a) * R.randf_range(1.6, 3.4), l[R.randi_range(2, l.size() - 1)], 0)
		5: # a camp that did not wake up
			put_.call(-1.6, -1.6, "tent"); put_.call(1.9, -1.2, "tent"); put_.call(0.0, 0.8, "cauldron"); for e in [[2.6, 1.4, "logs"], [-2.4, 1.2, "hides"], [-0.9, 2.3, "skulls"], [1.2, 2.5, "skulls2"], [3.3, 0.1, "barrel"], [-3.4, -0.4, "boxes"]]: put_.call(e[0], e[1], e[2], 0 if (e[2] as String).begins_with("sk") else 1)
func spot() -> Vector2:
	for k in 400:
		var q := Vector2(R.randf_range(13, W - 13), R.randf_range(13, H - 13))
		if at(int(q.x), int(q.y)) == 0 and q.distance_to(hub) > 16 and dpath(q) < 13 and clear(q, 0.9): return q
	return hub + Vector2(18, 0)
func mkpack(p: Vector2, el: bool) -> Dictionary:
	var ms: Array = def.mobs if kind == "over" else def.mobs; var m: int = ms[R.randi() % ms.size()]; var n := R.randi_range(4, 7); var l: Array = []
	if m == 7: n = R.randi_range(8, 13)
	if m == 4: n = R.randi_range(1, 3)
	if m == 3: n = 1
	for i in n: l.append(m)
	if m in [0, 3, 4] or R.randf() < 0.3: for i in R.randi_range(1, 3): l.append(ms[R.randi() % ms.size()])
	var lv: int = lv_at(p); var g := lerpf(0.34, 1.5, clampf((lv - 1) / 33.0, 0.0, 1.0)); if m == 4: g = maxf(g, 0.8)
	if lv < 6: l = l.slice(0, n) # one kind of trouble at a time
	var full := l.size(); var goal := clampi(roundi(full * g * 0.82 * pow(D.mass(lv), -0.9)), 1 if m in [3, 4] else 2, 18)
	if deep > 0: goal = clampi(roundi(goal * (1.45 + 0.05 * mini(deep, 20))), 9, 32) # under the world nobody comes alone
	while l.size() > goal: l.pop_back()
	while l.size() < goal: l.append(l[R.randi() % full])
	if mods.has("crowd"): for i in int(l.size() * 0.4): l.append(l[i])
	if mods.has("banner") and R.randf() < 0.6: el = true
	el = el and lv >= 4
	return {"x": p.x, "y": p.y, "l": lv, "mobs": l, "elite": el, "zone": zone_at(p), "seed": R.randi(), "t": 0.0}
var deep := 0; var mods: Array = []
var holes: Array = []; var theme := -1; var hlv := 1
func hollows(sd: int, done_: Dictionary) -> void: # small dark places nobody told you about. somewhere else every time you come
	var g := RandomNumberGenerator.new(); g.seed = sd; var keep: Array = []; for i in D.HOLLOW.size(): keep.append(i)
	for i in range(keep.size() - 1, 0, -1): var j := g.randi() % (i + 1); var x = keep[i]; keep[i] = keep[j]; keep[j] = x
	var big_: Array = props.filter(func(p_): return p_[2] in ["weeper", "larder", "fallen", "kiln", "gallows", "roost", "prow", "idol"] and p_[3] == 1).map(func(p_): return Vector2(p_[0], p_[1])) # these were here first
	if g.randf() < 0.65: keep.erase(9) # he is not always at home
	for n in mini(9, keep.size()):
		var q := Vector2.ZERO; var ok := false
		for k in 260:
			q = Vector2(floorf(g.randf_range(12, W - 12)), floorf(g.randf_range(12, H - 12))) + Vector2(0.5, 0.5)
			if q.distance_to(hub) < 19.0 or q.distance_to(door_at) < 9.0 or door2_at != Vector2.ZERO and q.distance_to(door2_at) < 9.0 or dpath(q) < 2.4 or holes.any(func(h): return (h as Vector2).distance_to(q) < 13.0) or big_.any(func(h): return (h as Vector2).distance_to(q) < 7.5): continue
			var free := true
			for y in range(-2, 4): for x in range(-2, 4): if at(int(q.x) + x, int(q.y) + y): free = false
			if free: ok = true; break
		if not ok: holes.append(Vector2(-90, -90)); continue
		for i in props.size(): if absf(props[i][0] - q.x) < 3.6 and absf(props[i][1] - q.y) < 3.6: props[i][0] = -90.0; props[i][1] = -90.0
		for y in range(-4, 5): for x in range(-4, 5): # and what stood there no longer stops you
			var ck := (int(q.y) + y) * W + int(q.x) + x
			if cir.has(ck): cir[ck] = cir[ck].filter(func(c): return absf(c.x - q.x) >= 3.6 or absf(c.y - q.y) >= 3.6)
		var h: Array = D.HOLLOW[keep[n]]; holes.append(q); prop(q.x, q.y, h[6], 0); block(q.x - 1, q.y - 1, 1, 1)
		if not done_.has(n + 3): objs.append({"k": "door", "x": q.x + 1.4, "y": q.y + 1.4, "n": "", "to": n + 3, "hn": h[0], "th": keep[n], "lv": lv_at(q) + 1})
	for n in 9: # and trouble, wherever there was room for it
		var kd := n % 4; var q := Vector2.ZERO; var ok := false
		for k in 200:
			q = Vector2(g.randf_range(12, W - 12), g.randf_range(12, H - 12)); if q.distance_to(hub) < 21.0 or not clear(q, 1.6) or dpath(q) < 1.0 or holes.any(func(h): return (h as Vector2).distance_to(q) < 9.0) or big_.any(func(h): return (h as Vector2).distance_to(q) < 6.5) or objs.any(func(o): return o.k == "ev" and Vector2(o.x, o.y).distance_to(q) < 16.0): continue
			ok = true; break
		if not ok: continue
		for i in props.size(): if absf(props[i][0] - q.x) < 3.0 and absf(props[i][1] - q.y) < 3.0 and props[i][3] == 1: props[i][0] = -90.0; props[i][1] = -90.0
		for y in range(-3, 4): for x in range(-3, 4):
			var ck := (int(q.y) + y) * W + int(q.x) + x
			if cir.has(ck): cir[ck] = cir[ck].filter(func(c): return absf(c.x - q.x) >= 3.0 or absf(c.y - q.y) >= 3.0)
		if kd == 3: prop(q.x, q.y, "wagon", 1)
		objs.append({"k": "ev", "x": q.x + (0.0 if kd != 3 else 1.6), "y": q.y + (0.0 if kd != 3 else 1.6), "n": ["%s_%d" % [def.rune, n % 4], "chest", "grave3", ""][kd], "e": kd})
		if kd == 3:
			var kp := mkpack(q + Vector2(1.8, 1.8), true); while kp.mobs.size() < 11: kp.mobs.append(kp.mobs[g.randi() % kp.mobs.size()])
			kp["siege"] = 1; packs.append(kp)
	chunk.clear(); done()
var marks: Array = [] # what lies on the floor: [x, y, which]
static func dig(i: int, which: int, seed_: int, t := 0, dp := 0, ds := 0, th := -1, hl := 1) -> Level: # a dungeon you can walk to the end of. once in a thousand times the first try has no way through
	var l: Level = null
	for k in 6:
		l = Level.new(); l.theme = th; l.hlv = hl; l.dungeon(i, which, seed_ + k * 90001, t, dp, ds)
		if l.whole(): break
	return l
func whole() -> bool: # from the door to the last hall, on foot, past everything that stands in the way
	var a := Vector2i((start * 2.0).round()); var q: Array[Vector2i] = [a]; var seen := {a: 1}; var h := 0; var end := boss_at; var far := {}
	while h < q.size():
		var c := q[h]; h += 1; if (Vector2(c) * 0.5).distance_squared_to(end) < 1.44: far["b"] = 1
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var z: Vector2i = c + o
			if not seen.has(z) and clear(Vector2(z) * 0.5, 0.28): seen[z] = 1; q.append(z)
	if not far.has("b"): return false
	for pk in packs: # and nobody walled in alive
		var p := Vector2i((Vector2(pk.x, pk.y) * 2.0).round()); var ok := false
		for y in range(-2, 3): for x in range(-2, 3): if seen.has(p + Vector2i(x, y)): ok = true
		if not ok: return false
	return true
static func HALLS() -> Array: return [D.AREAS[0].dun, D.AREAS[3].dun2, D.AREAS[1].dun, D.AREAS[2].dun, D.AREAS[3].dun]
static func under(dp: int) -> String: return "%s, depth %d" % [HALLS()[(dp - 1) % 5].n, dp]
func dungeon(i: int, which: int, seed_: int, t := 0, dp := 0, ds := 0) -> Level:
	kind = "dun"; area = i; tier = t; W = 112 if dp == 0 else 144; H = W # it goes on for longer, under the world
	if theme >= 0:
		var h: Array = D.HOLLOW[theme]; W = 66; H = 66; def = {"n": h[0], "lv": hlv, "st": h[1], "fl": h[2], "amb": h[3], "tint": h[4], "mobs": h[5], "ent": h[6], "boss": 1 if h[1] == 1 else 3, "seed": seed_}
	else: def = D.AREAS[i].dun if which == 1 else D.AREAS[i].get("dun2", D.AREAS[i].dun)
	if dp > 0: # Helgrind borrows a hall, a guest list and a host
		var rg := RandomNumberGenerator.new(); rg.seed = seed_ + 11; def = (HALLS()[(dp - 1) % 5] as Dictionary).duplicate(true) # the same five halls, in the same order, and nothing in them is the same
		deep = dp; mods = D.deep_mods(dp, ds); def.n = under(dp); if dp > 5: def.mobs.append(rg.randi() % 8)
	setup(seed_); lvl = (def.lv if theme >= 0 else def.lv + t * 38) if dp == 0 else D.deep_lv(dp)
	solid.fill(1); var p := Vector2(16, H - 18); var cave: bool = def.st >= 1; var horiz := true; rooms = [Rect2i(11, H - 23, 11, 11)]; var n := 0
	while n < 40:
		n += 1; var last: Rect2i = rooms[-1]; var c := Vector2(last.get_center()); var step := R.randi_range(17, 21); var q := c + (Vector2(step, R.randi_range(-3, 3)) if horiz else Vector2(R.randi_range(-3, 3), -step)); horiz = not horiz if R.randf() < 0.75 else horiz
		if q.x > W - 14 or q.y < 14:
			if c.x > W - 34 and c.y < 34: break
			q = c + (Vector2(0, -step) if q.x > W - 14 else Vector2(step, 0))
			if q.x > W - 12 or q.y < 12: break
		q = q.clamp(Vector2(13, 13), Vector2(W - 13, H - 13)); var s := Vector2i(R.randi_range(9, 13), R.randi_range(9, 13)); rooms.append(Rect2i(Vector2i(q) - s / 2, s)); hall(c, q)
	var lb: Rect2i = rooms[-1]; var bc := lb.get_center(); bc = bc.clamp(Vector2i(13, 13), Vector2i(W - 14, H - 14)); rooms[-1] = Rect2i(bc - Vector2i(9, 9), Vector2i(19, 19)); boss_at = Vector2(bc) + Vector2(0.5, 0.5); var main := rooms.size()
	for k in range(1, main - 1):
		if R.randf() < 0.55:
			var c := Vector2((rooms[k] as Rect2i).get_center()); var q := c + ([Vector2(-1, -1), Vector2(1, 1)][R.randi() % 2] as Vector2) * R.randi_range(12, 15); var s := Vector2i(7, 7); var rr := Rect2i(Vector2i(q) - s / 2, s); var ok := rr.position.x > 4 and rr.position.y > 4 and rr.end.x < W - 4 and rr.end.y < H - 4
			for o in rooms: if (o as Rect2i).grow(4).intersects(rr): ok = false
			if ok: rooms.append(rr); hall(c, q, 1)
	for r in rooms:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if cave:
					var u := Vector2((x + 0.5 - r.position.x) / r.size.x * 2 - 1, (y + 0.5 - r.position.y) / r.size.y * 2 - 1)
					if u.length() > 1.12 + N.get_noise_2d(x * 2.0, y * 2.0) * 0.6: continue
				if r == rooms[main - 1] and not cave: # each of them ruled from a hall of their own shape
					var dv := Vector2(x + 0.5, y + 0.5) - boss_at; var ra := (dv.x - dv.y) * 0.5; var rb := (dv.x + dv.y) * 0.5
					match int(def.boss):
						0: if absf(rb) > 6.2 * (1.0 - pow(ra / 9.6, 2.0)) + 0.5: continue # the hull of a buried ship
						2: if dv.length() > 8.9: continue
						4: if absf(dv.x) + absf(dv.y) > 12.6: continue
				solid[y * W + x] = 0
	if cave: # knock the corners off
		for k in 2:
			var c := solid.duplicate()
			for y in range(2, H - 2): for x in range(2, W - 2):
				var w := 0
				for j in range(-1, 2): for h in range(-1, 2): w += solid[(y + j) * W + x + h]
				if w >= 6: c[y * W + x] = 1
				elif w <= 3: c[y * W + x] = 0
			solid = c
	start = Vector2((rooms[0] as Rect2i).get_center()) + Vector2(0.5, 0.5); hub = Vector2(-99, -99); walls.resize(W * H)
	for y in H: for x in W:
		img.set_pixel(x, y, Color(0, 0, clampf(N2.get_noise_2d(x * 3, y * 3) * 2.2, 0, 0.75) if cave else 0.0, 0))
		if solid[y * W + x] == 0: continue
		var back := at(x + 1, y) == 0 or at(x, y + 1) == 0 or at(x + 1, y + 1) == 0; var front := at(x - 1, y) == 0 or at(x, y - 1) == 0 or at(x - 1, y - 1) == 0
		if back: var u := R.randf(); walls[y * W + x] = 1 + ([0, 7, 8][R.randi() % 3] if u < 0.62 else 6 if (x + y) % 5 == 0 else 1 if u < 0.70 else 2 if u < 0.78 else 3 if u < 0.83 else 4 if u < 0.89 else 5) if not cave else 1 + ([0, 3, 4][R.randi() % 3] if u < 0.66 else 2 if u < 0.86 else 1) if def.st == 1 else 1 + (0 if u < 0.55 else 2 if u < 0.95 else 1)
		elif front: walls[y * W + x] = 11 + R.randi() % 3
	for k in rooms.size():
		var r: Rect2i = rooms[k]; var c := Vector2(r.get_center()) + Vector2(0.5, 0.5); var boss := k == main - 1
		var cs := [Vector2(r.position) + Vector2(1.5, 1.5), Vector2(r.end.x - 1.5, r.position.y + 1.5), Vector2(r.position.x + 1.5, r.end.y - 1.5), Vector2(r.end) - Vector2(1.5, 1.5)]
		for j in 4: if at(int(cs[j].x), int(cs[j].y)) == 0 and (boss or (j + k) % 2 == 0 or k == 0): prop(cs[j].x, cs[j].y, "brazier", 1, 1.0)
		if r.size.x >= 11 and not cave and not boss: for v in [Vector2(-3, -3), Vector2(3, -3), Vector2(-3, 3), Vector2(3, 3)]: prop(c.x + v.x, c.y + v.y, "pillar", 1)
		if boss: # a place somebody ruled from
			var th: String = ["prow", "roost", "idol", "prow", "idol"][int(def.boss)]; var tp_ := Vector2(-6.6, 5.4) if int(def.boss) == 0 else Vector2(-5.6, -5.6); prop(c.x + tp_.x, c.y + tp_.y, th, 1)
			if int(def.boss) == 0: for v in [Vector2(-5.4, -0.6), Vector2(-2.6, -3.4), Vector2(0.4, -5.6)]: prop(c.x + v.x, c.y + v.y, "sarc", 1)
			if int(def.boss) == 2: for pi_ in 8: var pa := pi_ * TAU / 8 + 0.39; prop(c.x + cos(pa) * 7.2, c.y + sin(pa) * 7.2, "pillar", 1)
			objs.append({"k": "pot", "x": c.x - 4.0, "y": c.y - 6.6, "n": "urn"}); objs.append({"k": "pot", "x": c.x - 6.6, "y": c.y - 4.0, "n": "urn"})
			for v in [Vector2(-7.4, -3.4), Vector2(-3.4, -7.4), Vector2(-4.6, 6.6), Vector2(6.0, -6.4)]: if at(int(c.x + v.x), int(c.y + v.y)) == 0: prop(c.x + v.x, c.y + v.y, "brazier", 1, 1.0)
			for v in [Vector2(-5.2, -3.2), Vector2(-3.0, -5.0), Vector2(5.0, -4.0)]: prop(c.x + v.x, c.y + v.y, ["skulls", "skulls1", "skulls2"][R.randi() % 3])
		if boss: # and what he kept around him. the way in stays open
			var bits: Array = [["totem", "grave1", "flag", "spike", "grave3", "boxes", "table"], ["roost", "bram1", "root", "bram3", "strunk", "roost", "bram2"], ["srock1", "hides", "spike", "srock2", "totem", "rack", "srock1"], ["grave2", "sarc", "totem", "grave1", "spike", "grave3", "cauldron"], ["forge", "char1", "spike", "rack", "arock1", "char2", "arock2"]][int(def.boss)]
			var no_ := 0
			for bi in 22:
				var ba := bi * TAU / 22.0 + 0.14; var v := Vector2.from_angle(ba) * (6.9 + 1.5 * float((bi * 5) % 4) / 3.0); if absf(v.x) < 2.3 or absf(v.y) < 2.3: continue
				var pp := c + v; if at(int(pp.x), int(pp.y)) != 0 or at(int(pp.x + 1), int(pp.y)) != 0 or at(int(pp.x), int(pp.y + 1)) != 0 or props.any(func(z): return Vector2(z[0], z[1]).distance_to(pp) < 1.25): continue
				if bi % 4 == 3: objs.append({"k": "pot", "x": pp.x, "y": pp.y, "n": ["urn", "barrel"][bi % 2]})
				else: prop(pp.x, pp.y, bits[no_ % bits.size()], 1, 0.0); no_ += 1
		if boss and int(def.boss) != 2: for v in [Vector2(6, -6), Vector2(-6, 1), Vector2(1, -6), Vector2(6, 5)]: if at(int(c.x + v.x), int(c.y + v.y)) == 0 and int(def.boss) != 0: prop(c.x + v.x, c.y + v.y, "pillar" if not cave else "rock2", 1)
		for j in R.randi_range(3, 7):
			var q := Vector2(R.randf_range(r.position.x + 0.8, r.end.x - 0.8), R.randf_range(r.position.y + 0.8, r.end.y - 0.8))
			if at(int(q.x), int(q.y)) or q.distance_to(c) < 2.2 or k == 0: continue
			var u := R.randf()
			if u < 0.45: objs.append({"k": "pot", "x": q.x, "y": q.y, "n": ["urn", "barrel"][R.randi() % 2]})
			elif u < 0.65: prop(q.x, q.y, ["skulls", "skulls1", "skulls2"][R.randi() % 3])
			elif u < 0.8 and not cave: prop(q.x, q.y, "sarc", 1)
			elif cave: prop(q.x, q.y, "rock2", 1)
		if k >= main: objs.append({"k": "chest", "x": c.x, "y": c.y, "n": "chest", "good": 1}); packs.append(mkpack(c + Vector2(1, 1), true))
		elif k > 0 and not boss: packs.append(mkpack(c, k % 3 == 2)); if r.size.x * r.size.y > (125 if deep == 0 else 60): packs.append(mkpack(c + Vector2(2, -2), false))
	var mg := RandomNumberGenerator.new(); mg.seed = seed_ + 505; var mk: Array = [2, 5, 0, 6] if cave else [0, 2, 6]; var mi := mg.randi() % mk.size() # the ones that only say where you are
	for k in range(1, rooms.size()): # no two rooms in a row have the same floor
		if k == main - 1 and theme < 0: continue
		var mc := Vector2((rooms[k] as Rect2i).get_center()) + Vector2(0.5, 0.5); var many := 0; var champ := false
		for pk in packs: if Vector2(pk.x, pk.y).distance_to(mc) < 4.5: many += pk.mobs.size(); champ = champ or pk.elite
		var say_ := (7 if def.st == 0 else 4) if k >= main else 1 if champ else 3 if many >= (6 if deep == 0 else 26) else -1 # and the ones that say what is in here with you
		if say_ >= 0: marks.append([mc.x + mg.randf_range(-0.6, 0.6), mc.y + mg.randf_range(-0.6, 0.6), say_])
		elif mg.randf() < 0.8: marks.append([mc.x + mg.randf_range(-2.0, 2.0), mc.y + mg.randf_range(-2.0, 2.0), mk[mi % mk.size()]])
		mi += 1
	objs.append({"k": "exit", "x": start.x - 3.0, "y": start.y + 1.0, "n": "gate"})
	if theme >= 0: # no lord here, only whoever got in first, and what he is sitting on
		var kp := mkpack(boss_at, true); while kp.mobs.size() < 6: kp.mobs.append(kp.mobs[0])
		kp["keeper"] = 1; kp.l = lvl + 1; packs.append(kp)
		for v in [Vector2(-3.0, -3.0), Vector2(3.0, -3.4)]: if clear(boss_at + v, 0.4): objs.append({"k": "chest", "x": boss_at.x + v.x, "y": boss_at.y + v.y, "n": "chest", "good": 1})
	return done()
func hall(a: Vector2, b: Vector2, w := 2) -> void:
	var c := Vector2(b.x, a.y) if R.randf() < 0.5 else Vector2(a.x, b.y)
	for s in [[a, c], [c, b]]:
		var n := int(s[0].distance_to(s[1])) + 1
		for i in n + 1: var p: Vector2 = s[0].lerp(s[1], i / float(n)); for y in range(-w + 1, w): for x in range(-w + 1, w): solid[clampi(int(p.y) + y, 3, H - 4) * W + clampi(int(p.x) + x, 3, W - 4)] = 0
func done() -> Level:
	for i in props.size(): var p: Array = props[i]; var k := int(p[1] / 8.0) * 64 + int(p[0] / 8.0); if not chunk.has(k): chunk[k] = PackedInt32Array(); 
	for i in props.size(): var p: Array = props[i]; var k := int(p[1] / 8.0) * 64 + int(p[0] / 8.0); var c: PackedInt32Array = chunk[k]; c.append(i); chunk[k] = c
	return self
