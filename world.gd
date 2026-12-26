class_name World extends Node
## The fight. Runs the place you are in, everything moving in it, and paints it.
signal hollow_won
signal banner(t: String, s: String, c: Color)
signal feed(t: String, c: Color)
signal leveled
signal streaked(t: String)
signal died
signal arrived
signal task_step(i: int)
class Mob:
	var id := 0; var t := 0; var p := Vector2.ZERO; var hp := 1.0; var mhp := 1.0; var dm := 1.0; var l := 1; var dir := 0; var an := "w"; var ft := 0.0; var cd := 0.0; var el := ""; var nm := ""; var pack: Dictionary = {}
	var hit := 0.0; var kb := Vector2.ZERO; var slow := 0.0; var frz := 0.0; var poi := 0.0; var poid := 0.0; var poit := 0.0; var burn := 0.0; var awake := false; var tgt = null; var fired := false; var sp := 1.0; var rad := 0.4; var ward := 0.0; var wt := 0.0; var home := Vector2.ZERO; var wan := Vector2.ZERO; var own := 0; var wt2 := 0.0; var boss := -1; var pat := 0; var pt := 2.0; var chg := 0.0; var cv := Vector2.ZERO; var net := Vector2.ZERO; var seen := 0.0; var bounty := false; var orig := true; var mv := false; var fx := 0.0; var born := 0.0
	var rx := Vector2.ZERO; var rv := Vector2.ZERO; var z := 0.0; var vz := 0.0; var lag := 0.0; var shock := 0.0; var stg := 0.0; var sk := 0.0; var fl := 0.0; var rg := false; var lel := 0; var poise := 0.0; var stun := 0.0; var stunok := 0.0; var ph := 0; var setp := 0.0; var flin := 0.0; var fldir := 1.0; var held := 0.0; var cut := -9.0; var stun0 := 2.3
	func d() -> Dictionary: return D.BOSSES[boss] if boss >= 0 else D.MOB[t]
	func key() -> String: return "B%d" % boss if boss >= 0 else kin(t, id)
	static var hot := false # in the fire land the fire has its own children
	static func kin(k: int, i: int) -> String: return "M8" if k == 8 else "F%d" % k if hot and k in [0, 3, 4, 7] else ("V%d" if (i * 7919) % 100 < 46 else "M%d") % k # two of every kind, and they mix
const EV_R := 26.0
var A := {}; var tex := {}
var L: Level; var H := {}; var S := {}; var Z := 3
var vp: SubViewport; var ground: ColorRect; var lay := {}; var light: ColorRect; var gm: ShaderMaterial; var lm: ShaderMaterial; var fm: ShaderMaterial; var mm: ShaderMaterial; var lvp: SubViewport
var cam := Vector2.ZERO; var camf := Vector2.ZERO; var vs := Vector2(480, 220); var T := 0.0; var stop := 0.0; var slowmo := 0.0; var shake := 0.0; var kick := Vector2.ZERO; var kickv := Vector2.ZERO; var punch_t := 0.0; var dim := 0.0; var dimh := 0.0; var ripples: Array = []; var flares: Array = []; var chn := 0; var cht := 0.0; var vm: ShaderMaterial; var skya := Color(0, 0, 0, 0); var skys := Color.BLACK
var me := {}; var others := {}          # peer id -> remote hero
var floors: Texture2D = preload("res://art/floors.png"); var marks_: Texture2D = preload("res://art/marks.png"); var hurtn := {}; var gone_t := -9.0; var volley := -9.0; var vol_dm := 0.0; var burst_t := -9.0; var burst_v := 0.0; var lost := 0.0; var rat_t := -60.0; var fired_ := {}; var thick := 0; var thick3 := 0; var turn := {}; var turn0 := {}; var press := 0.0; var mobs := {}; var nid := 1; var corpses: Array = []; var shots: Array = []; var teles: Array = []; var fxs: Array = []; var pets: Array = []; var zones: Array = []; var loot: Array = []; var texts: Array = []; var orbit: Array = []; var gibs: Array = []; var decals: Array = []; var later: Array = []; var wisps: Array = []; var rocks: Array = []
var pp := PackedVector2Array(); var pv := PackedVector2Array(); var pz := PackedFloat32Array(); var pvz := PackedFloat32Array(); var pt := PackedFloat32Array(); var pl := PackedFloat32Array(); var pc := PackedColorArray(); var pk := PackedByteArray()
var flow := PackedInt32Array(); var flow_t := 0.0; var flow_c := Vector2i(-1, -1)
var stick := Vector2.ZERO; var auto_on := true; var fury := 0.0; var streak := 0; var streak_t := 0.0; var flask := 3.0; var near = null; var paused := true; var shotn := 0; var kill_as := 0; var kill_t := 0.0; var wound := 0; var walked := 0.0; var ultt := 0.0; var combat := 0.0; var bosses_alive := {}; var dead_t := 0.0
var net = null; var shard = null; var ui = null; var snd = null; var attract := false; var guests: Array = []; var R := RandomNumberGenerator.new(); var nmf := 0; var last_hit := 0.0; var drops := 0; var kills := 0
static func iso(p: Vector2) -> Vector2: return Vector2((p.x - p.y) * 32.0, (p.x + p.y) * 16.0)
static func uniso(s: Vector2) -> Vector2: return Vector2(s.x / 64.0 + s.y / 32.0, s.y / 32.0 - s.x / 64.0)
static func dirof(v: Vector2) -> int: var s := iso(v); return posmod(int(round(atan2(s.x, s.y * 2.0) / (PI / 4.0))), 8)
func sh() -> bool: return shard != null and shard.ok and L != null and L.kind == "over"
func host() -> bool: return sh() or net == null or net.is_host()
func owns(m: Mob) -> bool: return m.own == 0 if sh() else host()
func party() -> int: return 1 + (net.mates.size() if net else 0)
func alone() -> bool: return party() == 1 and not sh()
func out(d: Dictionary) -> void: # to everyone who shares this place
	if sh(): shard.near(d)
	elif net: net.send(d)
func friend(id: int) -> bool:
	if net: for k in net.mates: if (net.mates[k].sid == id) if sh() else (k == id): return true
	return false
func crowd() -> void: others = shard.folk if sh() else (net.mates if net else {})
# ------------------------------------------------------------ setting up
var wardrobe := {}; var worn_ := {}
func fetch(n: String) -> void:
	worn_[n] = T
	if tex.has(n) or not wardrobe.has(n): return
	tex[n] = load("res://art/%s.png" % n); for k in wardrobe[n]: A[k][0] = tex[n]
	var out: Array = worn_.keys().filter(func(q): return tex.has(q) and q != n and T - float(worn_[q]) > 20.0)
	if worn_.size() > 16: for q in out: tex.erase(q); worn_.erase(q); for k in wardrobe[q]: A[k][0] = null
func hue(c: Color, k: Array, i: int) -> Color: # the dye, and the god underneath it
	if c.a > 1.45 and c.a < 1.62: return Color(int(k[i * 2 + 1]) + 12 * (int(k[6 + i]) + 1), c.g, c.b, c.a) # the shader knows the dyes by number
	if c.a > 1.04: return c
	var t: Color = D.TINT[int(k[i * 2 + 1])]; var g := int(k[6 + i])
	if g >= 0: t = t.lerp((D.GODS[g][1] as Color) * 1.45, 0.42 + 0.10 * sin(T * 3.0 + i))
	return Color(c.r * t.r, c.g * t.g, c.b * t.b, c.a)
func wear(ci: CanvasItem, w: String, k: Array, f: String, q: Vector2, c: Color, dark_ := false) -> void: # body, then head, then what is in the hands
	var cl: String = D.WC[w]; var dead := f.begins_with("_d"); var b: String = D.DIE[w] if dead else D.BC[w]; fetch("hb_%s%d" % [cl, int(k[0])]); fetch("hh_" + cl); fetch("gw_" + w)
	var n := ["H%s%d%s" % [b, int(k[0]), f], "Y%s%d%s" % [b, int(k[2]), f], "" if dead else "Z%s%d%s" % [w, int(k[4]), f]]
	for i in 3:
		if n[i] == "" or not A.has(n[i]): continue
		if dark_: shadow(ci, n[i], q, c)
		else: spr(ci, n[i], q, hue(c, k, i))
	if not dark_ and int(k[8]) >= 0 and A.has(n[2]) and (c.a > 1.45 or c.a <= 1.0): var gc: Color = (D.GODS[int(k[8])][1] as Color) * 1.7; gc.a = minf(c.a, 1.0) * (0.30 + 0.14 * sin(T * 5.0)); spr(ci, n[2], q, gc) # it glows like something just out of the forge
func _ready() -> void:
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/atlas.json"))
	for n in ["mob0", "mob1", "mob2", "mob3", "mob4", "mob5", "boss0", "boss1", "gboss", "env", "ui", "fx", "ico", "ico2", "doll", "dolls", "inv", "leg"]: tex[n] = load("res://art/%s.png" % n)
	for k in j:
		var a: Array = j[k]; A[k] = [tex.get(a[0]), Rect2(a[1], a[2], a[3], a[4]), int(a[5]), int(a[6])]
		if (a[0] as String).substr(0, 3) in ["hb_", "hh_", "gw_"]: if not wardrobe.has(a[0]): wardrobe[a[0]] = [];
		if wardrobe.has(a[0]): wardrobe[a[0]].append(k)
	for b in 5: # a boss drawn with fewer frames stands in for itself
		if A.has("B%d_i0_0" % b): continue
		for q in 8:
			for k in 6: A["B%d_i%d_%d" % [b, q, k]] = A["B%d_w%d_0" % [b, q]]
			for k in range(9, -1, -1): A["B%d_w%d_%d" % [b, q, k]] = A["B%d_w%d_%d" % [b, q, int(k * 0.6)]]
			for k in range(11, -1, -1): A["B%d_a%d_%d" % [b, q, k]] = A["B%d_a%d_%d" % [b, q, k / 2]]
			if A.has("B%d_d%d_0" % [b, q]): for k in range(7, -1, -1): A["B%d_d%d_%d" % [b, q, k]] = A["B%d_d%d_%d" % [b, q, k / 2]]
	vp = SubViewport.new(); vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; add_child(vp)
	var noise: Texture2D = load("res://art/noise.png")
	ground = ColorRect.new(); gm = ShaderMaterial.new(); gm.shader = load("res://shaders/ground.gdshader"); gm.set_shader_parameter("tex", load("res://art/ground.png")); gm.set_shader_parameter("noise", noise); ground.material = gm; vp.add_child(ground)
	lvp = SubViewport.new(); lvp.disable_3d = true; lvp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.add_child(lvp); light = ColorRect.new(); lm = ShaderMaterial.new(); lm.shader = load("res://shaders/light.gdshader"); light.material = lm; lvp.add_child(light); var lt := lvp.get_texture(); gm.set_shader_parameter("lightmap", lt)
	var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/sprite.gdshader"); sm.set_shader_parameter("lightmap", lt); fm = ShaderMaterial.new(); fm.shader = load("res://shaders/floor.gdshader"); fm.set_shader_parameter("noise", noise); mm = ShaderMaterial.new(); mm.shader = load("res://shaders/stand.gdshader"); mm.set_shader_parameter("noise", noise); mm.set_shader_parameter("lightmap", lt)
	lay["under"] = mklayer("under", sm); lay["gfx"] = mklayer("gfx", fm); lay["main"] = mklayer("main", mm); lay["spark"] = mklayer("spark", null)
	var am := CanvasItemMaterial.new(); am.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; lay.spark.material = am
	R.randomize(); process_priority = -5
func mklayer(n: String, m: Material) -> Node2D: var c := Node2D.new(); c.material = m; c.draw.connect(Callable(self, "draw_" + n)); vp.add_child(c); return c
func resize(px: Vector2, z: int) -> void:
	Z = z; vs = Vector2(ceilf(px.x / z) + 2, ceilf(px.y / z) + 2); vp.size = Vector2i(vs); lvp.size = Vector2i(vs)
	for c in [ground, light]: c.size = vs
	gm.set_shader_parameter("size", vs); lm.set_shader_parameter("size", vs)
func enter(lv: Level, p := Vector2.INF) -> void:
	L = lv; Mob.hot = lv.area == 3
	if not attract: fury = maxf(fury, 0.35)
	for o in loot: if int(o.get("c", -1)) >= 0 and o.it.is_empty(): P.d.cur_[o.c] = int(P.d.cur_[o.c]) + 1 # no blood is left lying
	port_t = -1.0; for a in [corpses, shots, teles, fxs, pets, zones, loot, texts, orbit, gibs, decals, later, wisps, rocks, ripples, flares, gates]: a.clear()
	happ = {}
	kick = Vector2.ZERO; kickv = Vector2.ZERO; dim = 0.0; dimh = 0.0; skya.a = 0.0
	mobs.clear(); bosses_alive.clear(); pp.clear(); pv.clear(); pz.clear(); pvz.clear(); pt.clear(); pl.clear(); pc.clear(); pk.clear(); flow = PackedInt32Array(); flow.resize(L.W * L.H); flow_c = Vector2i(-1, -1); near = null
	gm.set_shader_parameter("splat", ImageTexture.create_from_image(L.img)); gm.set_shader_parameter("lsize", Vector2(L.W, L.H)); fm.set_shader_parameter("lsize", Vector2(L.W, L.H)); fm.set_shader_parameter("walled", L.kind == "dun")
	var wk := Image.create(L.W, L.H, false, Image.FORMAT_L8)
	for y in L.H: for x in L.W: if L.at(x, y) == 1: wk.set_pixel(x, y, Color.WHITE)
	var wt_ := ImageTexture.create_from_image(wk); fm.set_shader_parameter("walk", wt_); gm.set_shader_parameter("walk", wt_); gm.set_shader_parameter("walled", L.kind == "dun"); gm.set_shader_parameter("ember", L.kind == "over" and L.area == 3); gm.set_shader_parameter("drift", L.kind == "over" and L.area == 2)
	if L.kind == "over": gm.set_shader_parameter("base", L.def.base); gm.set_shader_parameter("alt", L.def.alt); gm.set_shader_parameter("path", 1 if L.area != 3 else 7); gm.set_shader_parameter("wet", 8 if L.area != 3 else 4)
	else: gm.set_shader_parameter("base", L.def.fl); gm.set_shader_parameter("alt", 1 if L.def.st == 1 else 3 if L.def.st == 2 else 7)
	refresh(); me = {"p": p if p != Vector2.INF else L.start, "dir": 0, "an": "i", "ft": 0.0, "hp": S.maxhp, "cd": 0.0, "cds": {}, "roll": 0.0, "rollv": Vector2.ZERO, "rollcd": 0.0, "inv": 1.0, "hit": 0.0, "slow": 0.0, "mv": Vector2.ZERO, "atk": 0.0, "adur": 0.4, "act": null, "dash": [], "o": Vector2.ZERO, "ov": Vector2.ZERO, "z": 0.0}
	crowd(); if S.keys.has("pack"): add_pet("wolf", 3, 1e9, 0.7, true)
	paused = false; dead_t = 0.0; camf = iso(me.p) - vs / 2; arrived.emit()
	if L.kind == "dun" and host() and not L.has_meta("quiet") and L.theme < 0: spawn_boss()
	if L.theme == 9 and host() and not L.has_meta("quiet"): var rn := spawn(D.RAT, L.boss_at + Vector2(1.5, 1.5), L.lvl); rn.pack = {}; rn.orig = false
	if snd: snd.music("a%d" % L.area if L.kind == "over" else "dun"); hearth_t = 0.0
signal got(it: Dictionary)
var eqv := 0
const LK1 := [1, 0, 1, 0, 1, 0, -1, -1, -1, -1]
var lk: Array = [0, 0, 0, 0, 0, 0, -1, -1, -1, -1]
func refresh() -> void:
	eqv += 1
	S = P.stats(H); if capl > 0 and capl < int(H.l): S.wd *= D.hp_at(capl) / D.hp_at(int(H.l)); S.maxhp *= D.dm_at(capl) / D.dm_at(int(H.l))
	var lk0: Array = lk; lk = P.look(H); if lk0 != lk and not attract: tell("look", {"w": S.w, "k": lk})
	meet_bonds()
	armt = maxi(1, int((H.eq.get("armor", {}) as Dictionary).get("t", 1)))
	if me.has("hp"): me.hp = minf(me.hp, S.maxhp)
func mf_total() -> float: return S.mf + (60.0 if has_boon(2) else 0.0) + (D.deep_find(L.deep, L.mods) if L and L.deep > 0 else 0.0) + 35.0 * (party() - 1)
func scale_hp() -> float: return 1.0 + 0.8 * (party() - 1)
func scale_dm() -> float: return 1.0 + 0.16 * (party() - 1)
# ------------------------------------------------------------ the clock
func _process(dt: float) -> void:
	if L == null: return
	dt = minf(dt, 0.05); T += dt
	if net: net.pump(dt)
	if shard: shard.pump(dt)
	if L == null: return
	crowd()
	var sd := dt
	if stop > 0.0: stop -= dt; sd = dt * (0.04 if party() == 1 else 1.0)
	elif slowmo > 0.0: slowmo -= dt; sd = dt * (0.28 if party() == 1 else 1.0)
	if paused and alone() or attract: sd = 0.0
	if sd > 0.0: sim(sd)
	if not attract and me.size(): airs(dt)
	effects(dt if sd > 0 else 0.0)
	var lean := Vector2.ZERO
	for b in bosses_alive.values(): if b.awake and b.hp > 0.0 and (b.p as Vector2).distance_to(me.p) < 11.0: var to_: Vector2 = iso(b.p) - iso(me.p); lean = Vector2(clampf(to_.x * 0.35, -105.0, 105.0), clampf(to_.y * 0.5 - 0.34 * float(b.d().h), -88.0, 20.0)); break
	camlean = camlean.lerp(lean, 1.0 - exp(-dt * 2.6)); var want := iso(me.p) - vs / 2.0 + Vector2(0 if attract else 34, 8) + camlean; camf = camf.lerp(want, 1.0 - exp(-dt * 11.0)); shake = maxf(0.0, shake - dt * (14.0 + shake * 4.0))
	kickv += (-kick * 430.0 - kickv * 27.0) * dt; kick += kickv * dt; punch_t -= dt; cht -= dt; dimh -= dt
	if dimh <= 0.0: dim = maxf(0.0, dim - dt * 3.4)
	var c := camf + (Vector2(R.randf_range(-1, 1), R.randf_range(-1, 1)) * shake * 0.6 + kick) * float(P.d.opt.get("shake", 1.0)); cam = c.floor(); post(dt)
	gm.set_shader_parameter("cam", cam); gm.set_shader_parameter("t", T); fm.set_shader_parameter("t", T); fm.set_shader_parameter("cam", cam); mm.set_shader_parameter("t", T); lm.set_shader_parameter("cam", cam); lights()
	for n in lay: lay[n].queue_redraw()
# ------------------------------------------------------------ weight: how a blow is felt without being painted over the fight
func punch(d: Vector2, n: float) -> void: # the eye is knocked the way the blow went
	if d.length_squared() < 0.0001: return
	if punch_t > 0.0 and n < 4.0: return
	punch_t = 0.05; kickv = (kickv + iso(d).normalized() * n * 44.0).limit_length(420.0)
func ring(p: Vector2, r: float, k: float) -> void: # the air itself buckles
	if ripples.size() > 5: ripples.pop_front()
	ripples.append({"p": iso(p), "r": r, "k": k, "t": 0.0, "d": 0.20 + r * 0.0012})
func dark(v: float, hold := 0.0) -> void: dim = maxf(dim, v); dimh = maxf(dimh, hold)
func flare(p: Vector2, r: float, el: int, k := 1.7) -> void: if flares.size() < 8: flares.append({"p": iso(p) - Vector2(0, 12), "r": r, "c": D.ECOL[el].lerp(Color.WHITE, 0.45), "t": 0.16, "k": k})
func hop(m: Mob, v: float) -> void: # off their feet
	if m.boss >= 0: return
	m.vz = maxf(m.vz, v / (0.7 + m.rad)); m.z = maxf(m.z, 0.1)
func jolt(q: Vector2, r: float, k: float) -> void: for m in mobs.values(): var d: Vector2 = m.p - q; if d.length() < r: m.rv += iso(d).normalized() * k * (1.0 - d.length() / r)
func post(dt: float) -> void:
	var a := PackedVector4Array(); a.resize(6); var n := 0
	for i in range(ripples.size() - 1, -1, -1):
		var q: Dictionary = ripples[i]; q.t += dt; var k: float = q.t / q.d
		if k >= 1.0: ripples.remove_at(i); continue
		var c: Vector2 = q.p - cam; a[n] = Vector4(c.x, c.y, q.r * (1.0 - pow(1.0 - k, 2.0)), q.k * (1.0 - k) * float(P.d.opt.get("shake", 1.0))); n += 1
	if vm and L:
		vm.set_shader_parameter("rip", a); vm.set_shader_parameter("n", n); vm.set_shader_parameter("size", vs); vm.set_shader_parameter("hurt", hurtp); vm.set_shader_parameter("cam", cam); vm.set_shader_parameter("t", T); var fg: Color = [Color(0.66, 0.74, 0.72, 0.42), Color(0.94, 0.72, 0.44, 0.24), Color(0.86, 0.94, 1.0, 0.46), Color(0.62, 0.36, 0.24, 0.40)][L.area] if L.kind == "over" else Color(0.50, 0.60, 0.56, 0.14); if L.kind == "over": fg.a *= clampf((iso(me.p).distance_to(iso(L.hub)) - 260.0) / 500.0, 0.12, 1.0)
		if not vm.get_shader_parameter("noise"): vm.set_shader_parameter("noise", load("res://art/noise.png"))
		vm.set_shader_parameter("fog", fg)
	for i in range(flares.size() - 1, -1, -1): flares[i].t -= dt; if flares[i].t <= 0.0: flares.remove_at(i)
func sim(dt: float) -> void:
	for i in range(later.size() - 1, -1, -1):
		later[i][0] -= dt
		if later[i][0] <= 0.0: var f: Callable = later[i][1]; later.remove_at(i); f.call()
	hero(dt); doorway(dt)
	if host(): if not packs_off: packs(dt)
	if host(): flowfield(dt)
	rules(dt)
	var grid := {}
	for id in mobs:
		var m: Mob = mobs[id]; var k := Vector2i(m.p)
		if grid.has(k): grid[k].append(m)
		else: grid[k] = [m]
	happening(dt)
	turn0 = turn; turn = {}; thick3 = 0; thick = 0 # one fight at a time: the next pack watches until this one thins
	for id in mobs:
		var dq: float = mobs[id].p.distance_squared_to(me.p)
		if mobs[id].awake and dq < 100.0: thick += 1
		if dq < 12.0: thick3 += 1
		if mobs[id].stun > 0.0: mobs[id].stun -= dt
	for id in mobs.keys(): if mobs.has(id): think(mobs[id], dt, grid)
	tips_tick(dt); projectiles(dt); telegraphs(dt); aoe(dt); companions(dt); pickups(dt)
	for id in others: var o: Dictionary = others[id]; o.p = (o.p as Vector2).lerp(o.net, 1.0 - exp(-dt * 12.0)); o.ft += dt; o.atk = maxf(0.0, o.atk - dt)
	streak_t -= dt; boon_t = maxf(0.0, boon_t - dt)
	if streak_t <= 0.0: streak = 0
	god_time(dt); qwatch(dt); kill_t -= dt
	if kill_t <= 0.0: kill_as = 0
	combat = maxf(0.0, combat - dt); H.time += dt
# ------------------------------------------------------------ you
func hero(dt: float) -> void:
	me.inv = maxf(0.0, me.inv - dt); me.hit = maxf(0.0, me.hit - dt); me.rollcd = maxf(0.0, me.rollcd - dt); me.slow = maxf(0.0, me.slow - dt); me.cd = maxf(0.0, me.cd - dt); me.atk = maxf(0.0, me.atk - dt); me.ft += dt; ultt = maxf(0.0, ultt - dt)
	me["busy"] = maxf(0.0, me.get("busy", 0.0) - dt)
	var qk_ := dt * (1.0 + D.rush(streak)); for k in me.cds: me.cds[k] = maxf(0.0, me.cds[k] - qk_)
	if me.hp <= 0.0:
		dead_t += dt; me.an = "d"
		if dead_t > 3.2: revive()
		return
	me.hp = minf(S.maxhp, me.hp + (S.reg + S.maxhp * ((0.05 if combat <= 0.0 else 0.0) + (0.03 if has_boon(3) else 0.0))) * dt)
	me.ov += (-me.o * 620.0 - me.ov * 30.0) * dt; me.o += me.ov * dt
	if me.has("leap"): # up, over, and down on their heads
		var lp: Dictionary = me.leap; lp.t += dt; var k: float = minf(1.0, lp.t / 0.32); me.p = (lp.a as Vector2).lerp(lp.b, k); me.z = sin(k * PI) * 78.0; me.an = "a"; me.ft = me.adur * k * 0.62; me.inv = 0.3
		if k >= 1.0: me.erase("leap"); me.z = 0.0
		return
	if me.dash.size(): # flickering from throat to throat
		me.dasht = me.get("dasht", 0.0) - dt
		if me.dasht <= 0.0:
			me.dasht = 0.085; var a: Array = me.dash.pop_front(); var m = mobs.get(a[0]); var q: Vector2 = m.p if m else a[1]; var from: Vector2 = me.p; ghosttrail(from, q, a[2]); var g := q + (from - q).normalized() * 0.7
			if L.clear(g, 0.3): me.p = g
			me.dir = dirof(q - from); fx(1, a[2], q, 66, 66, 0.22, iso(q - from).angle(), 0.9, 14); me.inv = 0.4; if snd: snd.play("slash", -3, 1.0 + 0.09 * me.dl.size())
			punch(q - from, 4.0); dark(0.55, 0.12); me.dl.append([q, a[2], a[3], a[4], q - from]); if m: m.lag = maxf(m.lag, 0.5); m.rv += iso(q - from).normalized() * 160.0
			if a[2] == 4: boom(q, a[3], a[4] * 0.6, 4, 0.3, {})
			if me.dash.is_empty(): dash_end(me.dl); me.dl = []
		return
	var v := Vector2.ZERO
	if me.roll > 0.0:
		me.roll -= dt; v = me.rollv * (12.5 if me.roll > 0.08 else 5.0); me.an = "w"
		if int(T * 60) % 3 == 0: dust(me.p, 2)
	else:
		var t = target(maxf(D.WPN[S.w].r + 0.3, 9.0)); var wr: float = D.WPN[S.w].r
		if stick.length() > 0.12:
			var w := uniso(stick).normalized(); v = w * S.spd * (1.0 + 0.6 * D.rush(streak) + (0.15 if has_boon(1) else 0.0) + 0.02 * wind_n + (0.15 if me.hp < S.maxhp * 0.5 and S.keys.has("n_wall") else 0.0)) * clampf(stick.length() * 1.25, 0.35, 1.0)
		elif auto_on and (hold or robot) and t != null and wr < 3.0:
			var gap: float = (t.p as Vector2).distance_to(me.p) - t.rad
			if gap > wr - 0.55 and gap < 4.2: v = ((t.p as Vector2) - (me.p as Vector2)).normalized() * S.spd * 0.95
		if me.slow > 0.0: v *= 0.6
		if me.atk > 0.0: v *= 0.62 if wr > 3.0 else 0.50
		if want != "": want_t -= dt; if want_t <= 0.0 or cast(want): want = ""
		fight(t, wr)
	if float(me.get("stept", 0.0)) > 0.0: me["stept"] = float(me.stept) - dt; me.p = L.slide(me.p, (me.stepv as Vector2) * dt, 0.28)
	if v != Vector2.ZERO:
		var o: Vector2 = me.p; me.p = L.slide(me.p, v * dt, 0.28); walked += o.distance_to(me.p)
		if me.atk > 0.0 and me.atk < me.adur * 0.48 and stick.length() > 0.2: me.atk = 0.0 # the blow is struck. nobody waits for the sword to come back
		if me.atk <= 0.0: me.dir = dirof(v)
		if me.an != "w" and me.atk <= 0.0: me.an = "w"; me.ft = 0.0
		stepd += o.distance_to(me.p)
		if S.keys.has("dance") and walked > 5.0: walked = 0.0; cast_at("knives", 1, me.p, me.p, 0.55)
		if stepd > S.spd / 2.83: stepd = 0.0; sfx(underfoot(me.p), -21.0 if S.armor < 200 else -20.0); 
	elif me.atk <= 0.0 and me.an != "i": me.an = "i"; me.ft = 0.0
	if me.an == "f" and S.w in ["s", "a"]: var hk: float = me.ft / maxf(me.adur, 0.05); me.z = 24.0 * sin(PI * clampf(hk / 0.42, 0.0, 1.0)) # off the ground for it
	elif me.z > 0.0 and not me.has("leap"): me.z = maxf(0.0, me.z - 260.0 * dt)
	me.mv = v; near = null; var bd := 1.9
	for o in L.objs:
		if o.has("gone") or o.k in ["pot", "rune"] or o.k == "ev" and (int(o.e) == 3 or happ.size()): continue
		var q := Vector2(o.x, o.y).distance_to(me.p)
		if q < bd and not (o.k == "chest" and o.has("open")): bd = q; near = o
	for o in L.objs: # things that break when you brush past them
		if o.k == "pot" and not o.has("gone") and Vector2(o.x, o.y).distance_squared_to(me.p) < 0.9: smash(o)
	if near and near.k == "chest": open_chest(near)
func dash_end(l: Array) -> void: # nothing happens. then all of it happens
	later.append([0.16, func():
		stop = maxf(stop, 0.07); add_shake(5); if snd: snd.play("heavy", -2)
		for i in l.size():
			var e: Array = l[i]; var q: Vector2 = e[0]
			if e[1] == 4: skybolt(q, 4); boom(q, e[2], e[3] * 0.6, 4, 0.9, {"pop": 170.0}); fx(16, 4, q, 110, 55, 1.6, R.randf(), 1.0, 0)
			else: fx(1, 1, q, 84, 84, 0.16, iso(e[4]).angle() + 0.5, 0.9, 24); boom(q, e[2], e[3], e[1], 0.9, {"cut": 1})
			if i == 0: ring(q, 90, 3.0)])
var hold := false; var robot := false; var want := ""; var want_t := 0.0 # hold: a thumb on Attack. robot: the test player
func facing() -> Vector2: return uniso(stick).normalized() if stick.length() > 0.15 else uniso(Vector2(sin(me.dir * PI / 4), cos(me.dir * PI / 4) * 0.5)).normalized()
func ahead(r: float) -> Vector2: # as far as you can see that way, and no further than the wall
	var d := facing(); var p: Vector2 = me.p
	for i in int(r * 2.0): var q := p + d * 0.5; if L.at(int(q.x), int(q.y)) == 1: break; p = q
	return p
func reach(s: String) -> float: var k: Dictionary = P.sk(H, s); return 4.0 if k.has("follow") else {"whirl": 2.8, "cleave": k.get("r", 2.0) - 0.4, "nova": k.get("r", 3.0) - 0.8, "orbit": 4.5, "slam": 6.5, "dash": 6.5, "summon": 7.5, "volley": 7.0, "line": 6.5, "chain": 7.0, "rain": 7.5, "zone": 6.5}.get(k.a, 6.0)
func cast(s: String) -> bool: # a thumb on an ability
	if me.hp <= 0.0 or not H.bar.has(s) or not me.dash.is_empty(): return false
	var cd: float = me.cds.get(s, 0.0)
	if cd > 0.0 or me.get("busy", 0.0) > 0.0:
		if cd < 0.35: want = s; want_t = 0.35 # a little early is not too early
		elif not robot: nope = s; nope_t = 0.28; sfx("denied", -9.0)
		return false
	var tw := P.twist(H, s); var k: Dictionary = P.skt(s, tw); var t = target(8.5); var tp: Vector2 = t.p if t != null else ahead(minf(reach(s), 4.5))
	if t == null and k.a in ["dash", "chain"]: return false
	if t != null and k.a == "cleave": # close the last few steps with the blow
		var gap: float = (t.p as Vector2).distance_to(me.p) - t.rad - reach(s)
		if gap > 0.0 and gap < 3.0: var o: Vector2 = me.p; me.p = L.slide(me.p, ((t.p as Vector2) - o).normalized() * (gap + 0.4), 0.28); ghosttrail(o, me.p, k.el)
	var rk := P.skill_rank(H, s) + int(S.sk) + P.path_bonus(H, S, s); me.cds[s] = k.cd * S.cd; me["busy"] = 0.16; want = ""; swing(tp, 0.34); var wv := weave(s); if S.keys.has("o_paid"): me.hp = maxf(1.0, me.hp - S.maxhp * 0.05)
	if wv > 1.0 and S.keys.has("n_tight"): me.cds[s] *= 0.67
	if wv > 1.0 and S.keys.has("n_m3") and me.hp > 0.0: me.hp = minf(S.maxhp, me.hp + S.maxhp * 0.03)
	if S.keys.has("n_m0") and P.limb(H, s) > 23: wv *= 1.25
	both_t = T + 2.0
	if S.keys.has("n_verse"): verse_n += 1; if verse_n % 5 == 0: me.cds[s] = 0.3; ring(me.p, 90, 2.0); sfx("weave", -6.0)
	cast_at(s, rk, me.p, tp, aff(s) * wv, -1, true, tw); combat = 4.0; H["cast"] = int(H.get("cast", 0)) + 1; if S.has("gods"): god_cast(s, rk, tp)
	if S.keys.has("echo") and R.randf() < 0.25: later.append([0.22, func(): if t and mobs.has(t.id): cast_at(s, rk, me.p, t.p, aff(s) * 0.8 * wv, -1, true, tw)])
	if S.keys.has("thunderhead"): thunder(3)
	return true
func fight(t, wr: float) -> void:
	var gap: float = (t.p as Vector2).distance_to(me.p) - t.rad if t != null else 99.0
	if robot: for s in H.bar: if gap <= reach(s) and me.atk <= me.adur * 0.4 and cast(s): return
	if t != null:
		for g in S.grant: # what your gear does on its own
			var key: String = "g_" + g[0] + g[2]
			if not me.cds.has(key): me.cds[key] = R.randf_range(1.0, 4.0)
			if me.cds[key] <= 0.0 and gap < 6.5: me.cds[key] = P.grant_wait(S, g[0]); fired_[key] = 0.5; cast_at(g[0], g[1], me.p, t.p, 0.9, -1, true, P.twist(H, g[0]))
	if me.cd <= 0.0 and me.get("busy", 0.0) <= 0.0 and (gap <= wr * 0.8 if robot else hold):
		var rate: float = S.rate * (1.0 + 0.04 * kill_as) * (1.0 + 0.035 * fren) * (1.35 if ultt > 0.0 else 1.0) * (1.0 + D.rush(streak) + (0.15 if has_boon(1) else 0.0) + 0.02 * wind_n); me.cd = 1.0 / rate; var fin := false; combo = combo + 1 if T - combo_t < 1.0 + 1.6 / rate else 0; combo_t = T; fin = combo % 3 == 2; if fin: me.cd = 1.45 / rate
		swing(t.p if t != null and gap <= wr + 2.0 else me.p + facing(), minf(0.58, 0.97 / rate) if not fin else minf(0.80, 1.42 / rate), fin); if t != null and wr < 3.0 and gap > 0.62 and gap < wr + 0.9: me["stepv"] = ((t.p as Vector2) - (me.p as Vector2)).normalized() * minf(gap - 0.5, 1.15) / 0.10; me["stept"] = 0.10
		later.append([me.adur * (0.42 if fin else 0.30), func(): basic(t, fin)])
		if t != null: combat = 4.0
func aff(s: String) -> float: var b := P.skill_branch(H, s); return D.GRIP if b.is_empty() or (b.w as String).contains(S.w) else 1.0
var both_t := -9.0; var wv_say := -9.0; var weave_b := -1; var weave_t := -99.0; var woven := 0.0 # the path you used last, and when
func can_weave(s: String) -> bool: return weave_b >= 0 and T - weave_t < 6.0 and P.limb(H, s) != weave_b
func weave(s: String) -> float: # something else than last time
	var w8 := can_weave(s); var was := weave_b; weave_b = P.limb(H, s); weave_t = T
	if not w8 or weave_b < 0: return 1.0
	woven = 0.5; var a_: int = P.branch(H, was).el; var b_: int = P.branch(H, weave_b).el; fx(8, a_, me.p, 96, 48, 0.34, 0, 0.7, 0); fx(8, b_, me.p, 62, 31, 0.42, 0, 0.9, 0); sfx("weave", -9.0); if int(H.get("wv", 0)) < 4 and T - wv_say > 3.0: wv_say = T; H["wv"] = int(H.get("wv", 0)) + 1; feed.emit("Woven: %d%% harder" % (40 if S.keys.has("n_tight") else 25), Color("ffe29a"))
	return 1.4 if S.keys.has("n_tight") else D.WEAVE
func thunder(n: int) -> void:
	var l: Array = mobs.values().filter(func(m): return m.p.distance_to(me.p) < 7.5 and m.hp > 0.0); l.sort_custom(func(a, b): return a.p.distance_squared_to(me.p) < b.p.distance_squared_to(me.p))
	for i in mini(n, l.size()): var q: Vector2 = l[i].p; later.append([0.12 + 0.07 * i, func(): skybolt(q, 4); boom(q, 1.1, 0.6, 4, 0.3, {"proc": 1})])
var wind_n := 0; var wind_t := -9.0; var stony := false; var shl := 0.0; var troph := 0; var troph_t := -9.0; var eye_n := 0; var eye_t := -9.0; var verse_n := 0; var pass_t := -9.0; var cup_t := -9.0; var bang_n := 0; var bang_t := -9.0; var over_n := 0
func shield(v: float) -> void: shl = minf(S.maxhp * 0.2, shl + v)
func heal(v: float) -> void:
	if me.hp <= 0.0: return
	var o: float = me.hp + v - S.maxhp; me.hp = minf(S.maxhp, me.hp + v); if o > 0.0 and S.keys.has("n_over"): shield(o)
var still_t := 0.0; var move_t := 0.0; var van_t := -9.0; var phx_t := -99.0; var oath_n := 0; var oath_t := -9.0; var ans_t := -9.0; var kin := 0; var grave_n := 0
func tips_tick(dt: float) -> void: # what the far powers ask of you, kept up to date
	var going: bool = stick.length() > 0.12 or me.roll > 0.0 or not me.dash.is_empty()
	if going: move_t = minf(8.0, move_t + dt); still_t = 0.0
	else:
		if still_t < 0.5 and still_t + dt >= 0.5 and S.keys.has("holdfast"): fx(8, 7, me.p, 88, 44, 0.7, 0, 0.9, 0); sfx("clang", -20.0)
		still_t += dt; if still_t > 0.4: move_t = maxf(0.0, move_t - dt * 8.0)
	if T > oath_t: oath_n = 0
	if T > wind_t: wind_n = 0
	if T > troph_t: troph = 0
	if S.keys.has("n_stone") and T - last_hit > 4.0 and not stony: stony = true; fx(8, 7, me.p, 74, 37, 0.6, 0, 0.7, 0); sfx("clang", -22.0)
	woven = maxf(0.0, woven - dt); kin = 0
	if S.keys.has("kinship"): for c in pets: if c.mine: kin += 1
var hand := false; var stepd := 0.0
var combo := 0; var combo_t := -9.0; var boon := -1; var boon_t := 0.0; var set_t := -9.0
func has_boon(i: int) -> bool: return boon == i and boon_t > 0.0
func swing(p: Vector2, dur: float, fin := false) -> void: me.dir = dirof(p - me.p); hand = not hand and T - float(me.get("sw", -9.0)) < 1.6 and not fin; me["sw"] = T; me.an = "f" if fin else "b" if hand and not S.w in ["b", "x"] else "a"; me.ft = 0.0; me.atk = dur; me.adur = dur; tell("atk", {"d": me.dir, "t": dur, "h": hand, "f": fin})
func basic(t, fin := false) -> void:
	if me.hp <= 0: return
	var w: String = S.w; var d: Dictionary = D.WPN[w]; var to: Vector2 = t.p - me.p if t and mobs.has(t.id) else facing(); var an := iso(to).angle()
	var up := D.step_at(int(S.ml)); shotn += 1 if d.arc > 0.0 else 0
	if d.arc > 0.0:
		var rr: float = d.r * (1.18 if up >= 1 else 1.0) * (1.16 if fin else 1.0); var ac_: float = TAU if up >= 2 and w == "a" else d.arc * (1.5 if up >= 2 else 1.0) * (1.25 if fin else 1.0); var hd: float = d.m * (1.72 if fin else 0.92) * (1.6 if fin and S.keys.has("n_butcher") else 1.0)
		if fin and S.keys.has("reaper"): boom(me.p, 2.3 * S.ar, 1.2, 1, 0.9, {"cut": 1, "proc": 1}); for h8 in 2: fx(1, 0, me.p, 200.0 * S.ar, 200.0 * S.ar, 0.24, an + 1.3 + PI * h8, 0.9, 18)
		if fin: # everything he has, straight down
			var hp_: Vector2 = me.p + to.normalized() * minf(to.length(), rr * 0.7); fx(2, d.el, hp_, 128 if w in ["s", "a"] else 92, 64 if w in ["s", "a"] else 46, 0.34, 0, 0.95, 0); dust(hp_, 12 if w in ["s", "a"] else 6); add_shake(3.0 if w in ["s", "a"] else 1.4); punch(to, 4.0); sfx("heavy", -5.0 if w in ["s", "a"] else -11.0, hp_); if w in ["s", "a"]: ring(hp_, 90, 2.4)
		if up >= 4 or up == 3 and fin: var wv := to.normalized(); shoot(me.p + wv * 0.6, wv * 12.0, {"k": "wave", "el": d.el, "m": d.m * 0.55, "pierce": 99, "boom": 0.0, "mine": true, "slow": 0.0, "life": 0.42, "home": false, "kb": 0.5, "cut": 1, "wave": 1, "r": 0.9, "w2": 1.0, "w": 1})
		var sz = 34.0 + rr * 66.0 * (1.12 if fin else 1.0); if w in ["d", "c"] and me.an == "a": fx(20 if w == "d" else 21, d.el, me.p, sz, sz, 0.17, an, 1.0, 22)
		else: fx(1, d.el, me.p, sz * (1.0 if w in ["s", "a"] else 0.84), sz * (1.0 if w in ["s", "a"] else 0.84), 0.20, an, 0.80 if w in ["s", "a"] else 0.7, 22)
		me.ov += iso(to).normalized() * (190.0 if w != "a" else 250.0); sfx("go_" + w, -11 if w != "a" else -9); var n := 0; var nm = null
		for id in mobs.keys():
			if not mobs.has(id): continue
			var m: Mob = mobs[id]; var q: Vector2 = m.p - me.p
			if q.length() - m.rad * 0.7 < rr * 0.92 and (absf(q.angle_to(to)) < ac_ * 0.5 or q.length() < 0.8): strike(m, hd * (1.0 if n == 0 else 0.7), d.el, me.p, {"w": 1, "cut": 1, "kb": (0.9 if w == "a" else 0.6) * (2.2 if fin else 1.0), "held": 0.7} if fin and S.keys.has("n_butcher") else {"w": 1, "cut": 1, "kb": (0.9 if w == "a" else 0.6) * (2.2 if fin else 1.0)}); n += 1; nm = m.p if nm == null else nm
		if n: stop = maxf(stop, {"a": 0.058, "s": 0.036, "d": 0.020, "c": 0.024}[w] * (2.1 if fin else 1.0)); add_shake({"a": 2.0, "s": 1.1, "d": 0.4, "c": 0.6}[w]); sfx("hit_" + w, -2.0 + minf(n, 4) * 0.8, nm); buzz(12 if w == "a" else 7)
	else:
		var v := to.normalized(); me.ov -= iso(to).normalized() * {"t": 70.0, "n": 50.0, "b": 90.0, "x": 190.0}[w]; if w == "x": punch(-to, 2.0)
		var kind: String = {"t": "bolt", "n": "bolt", "b": "arrow", "x": "arrow"}[w]
		var many: int = [1, 1, 2, 3, 5][up]; var thru := (2 if w == "x" else 0) + (1 if up >= 1 and w != "t" else 0)
		var pitch: bool = S.keys.has("firearrow") and shotn % 2 == 0
		for i in many: var va := v.rotated((i - (many - 1) * 0.5) * (0.10 if many < 5 else 0.13)); shoot(me.p + va * 0.4, va * {"t": 11.0, "n": 14.0, "b": 17.0, "x": 19.0}[w], {"k": kind, "el": 2 if pitch else d.el, "m": d.m * (1.72 if fin else 0.92) * (1.6 if fin and S.keys.has("n_butcher") else 1.0) * (1.0 if many == 1 else 0.70 if many == 2 else 0.62 if many == 3 else 0.55), "pierce": thru + (2 if fin and w != "t" else 0), "big": fin, "boom": (1.1 if up < 1 else 1.4) * (1.35 if fin else 1.0) if w == "t" else 1.25 if pitch else 0.0, "w": 1, "mine": true})
		sfx({"t": "go_t", "n": "go_n", "b": "bow", "x": "go_x"}[w], -5); shotn += 1
		if fin: punch(-to, 4.0); add_shake(1.6); fx(12, d.el, me.p + v * 0.8, 74, 74, 0.16, R.randf(), 1.2, 24); fx(2, d.el, me.p, 86, 43, 0.26, 0, 0.7, 0); sfx("heavy", -12.0)
		if S.keys.has("skyfall") and shotn % 6 == 0: cast_at("arain", 2, me.p, t.p if t and mobs.has(t.id) else ahead(5.0), 0.8)
func target(r: float):
	var b = null; var bd := r * 1.4; var fd := facing()
	for id in mobs:
		var m: Mob = mobs[id]
		if m.ward > 0.0: continue
		var q: float = m.p.distance_to(me.p) - m.rad; if q > r: continue
		if stick.length() > 0.2: q *= 1.0 - 0.38 * fd.dot((m.p - me.p).normalized()) # whoever you are pushing toward comes first
		if q < bd and sees(me.p, m.p): bd = q; b = m
	return b
func sees(a: Vector2, b: Vector2) -> bool:
	if L.fenced(a, b): return false
	var n := int(a.distance_to(b) * 1.6) + 1
	for i in range(1, n): var q := a.lerp(b, i / float(n)); if L.at(int(q.x), int(q.y)) == 1: return false
	return true
func roll() -> void:
	if me.rollcd > 0.0 or me.hp <= 0.0: return
	var v := uniso(stick).normalized() if stick.length() > 0.1 else uniso(Vector2(sin(me.dir * PI / 4), cos(me.dir * PI / 4) * 0.5)).normalized()
	me.roll = 0.24; me.rollv = v; me.inv = 0.36; me.rollcd = 1.1 * S.cd; me.dir = dirof(v); sfx("roll"); dust(me.p, 8); ghosttrail(me.p, me.p + v * 1.4, 0 if H.cls != "rogue" else 5)
	if S.keys.has("gone"): van_t = T + 2.0
	if S.keys.has("n_passing") and H.bar.size() and T - pass_t > 0.9:
		var s9: String = H.bar[0]; var t9 = target(8.5); var tw9 := P.twist(H, s9); if not P.skt(s9, tw9).a in ["dash", "slam", "whirl"]: pass_t = T; cast_at(s9, P.skill_rank(H, s9) + int(S.sk), me.p, t9.p if t9 != null else me.p + v * 4.0, 0.5 * aff(s9), -1, true, tw9)
	if S.keys.has("minefield"): var q: Vector2 = me.p; fx(7, 2, q, 88, 44, 0.75, 0, 0.7, 0, 0); later.append([0.75, func(): blast(q, 1.8, 2.0, 2, true, {"kb": 1.4, "pop": 150.0, "proc": 1})])
func drink() -> void:
	if S.keys.has("o_dry"): return
	if flask < 1.0 or me.hp <= 0.0 or me.hp >= S.maxhp * 0.99: return
	flask -= 1.0; heal(S.maxhp * (0.22 if L.mods.has("dry") else 0.45)); cup_t = T + 6.0; fx(15, 1, me.p, 90, 45, 0.7, 0, 1.2, 0); sparks(me.p, 1, 16, 2.0); sfx("drink"); tasks("drink", {})
func unleash() -> void:
	if fury < 1.0 or me.hp <= 0.0: return
	fury = 0.0; ultt = 6.0
	if S.keys.has("n_twice"): for s9 in H.bar: me.cds[s9] = 0.0
	var el: int = D.ULT[H.cls][1]; banner.emit(D.ULT[H.cls][0], "", D.ECOL[el]); sfx("ult"); slowmo = 0.7; me.inv = 1.6; ultfx(me.p, el, true); buzz(110); tell("ult", {"el": el})
func ultfx(p: Vector2, el: int, mine: bool) -> void:
	dark(1.0, 1.5); add_shake(5); ring(p, 260, 6.0); fx({7: 17, 2: 18, 5: 19}.get(el, 20), el, p, 380, 190, 2.4, 0.2, 1.0, 0, 0)
	match el:
		7: # three blows on the gate
			for w in 3: later.append([0.30 + w * 0.42, func():
				var c: Vector2 = me.p if mine else p; ring(c, 230 + w * 90, 7.0); fx(2, 7, c, 380 + w * 170, 190 + w * 85, 0.6, w * 0.3, 1.0, 4); fx(16, 7, c, 260 + w * 90, 130 + w * 45, 2.6, w * 0.31, 1.2, 0); flare(c, 460, 7, 2.2); add_shake(8); stop = maxf(stop, 0.06); sfx("heavy", 2); sfx("holy", -4)
				if mine: boom(c, 5.0 + w * 2.0, 3.2, 7, 1.5, {"pop": 230.0})
				for k in 5: var q := c + Vector2.from_angle(k * TAU / 5 + w) * (2.2 + w * 1.6); fx(4, 7, q, 50, 230, 0.45, R.randf(), 1.1, 0); rock(q, 7, 0.0)])
		2: # a burning sky, falling in a spiral
			for i in 13: var q := p + Vector2.from_angle(i * 2.4) * (0.6 + i * 0.52); later.append([0.15 + i * 0.105, func(): meteor(q, 2.7, 1.9, 2, mine)])
		5: # the light goes out. when it comes back they are already dead
			for i in 18: later.append([0.12 + i * 0.05, func():
				var l: Array = mobs.values().filter(func(m): return m.p.distance_to(p) < 9.0); if l.is_empty(): return
				var m: Mob = l[i % l.size()]; m.lag = 1.2; fx(1, 5, m.p, 78, 78, 0.18, R.randf() * TAU, 1.0, 24); if snd: snd.play("slash", -6, 0.9 + i * 0.045)])
			later.append([1.18, func(): dark(0.0); dimh = 0.0; dim = 0.0; stop = maxf(stop, 0.14); flare(p, 520, 5, 2.4); ring(p, 320, 8.0); add_shake(12); sfx("heavy", 3); sfx("cut", 0); fx(2, 5, p, 700, 350, 0.6, 0, 0.8, 0); if mine: boom(p, 9.0, 9.6, 5, 1.2, {"cut": 1})])
		_: # the string sings and the sky answers
			for i in 130: later.append([0.10 + i * 0.013, func(): var q := p + Vector2.from_angle(R.randf() * TAU) * 7.5 * sqrt(R.randf()); gibs.append({"p": q - Vector2(1.1, 0.2), "v": Vector2(4.4, 0.8), "z": 220.0, "vz": -900.0, "t": 0.0, "k": "arrow", "r": 0.0, "g": 0}); if i % 6 == 0: sfx("bow", -8)])
			for w in 6: later.append([0.42 + w * 0.27, func(): add_shake(4); ring(p, 200, 3.5); if snd: snd.play("heavy", -6, 1.3); if mine: boom(p, 7.5, 1.6, 0, 0.3, {"pop": 120.0})])
func hurt(dmg: float, el: int, from: Vector2, who = null) -> void:
	if me.hp <= 0.0 or paused and alone(): return
	if me.inv > 0.0:
		if me.roll > 0.0 and T - evade_t > 0.5: evade_t = T; say(me.p, "Dodged", Color("e8e0c8"), 0); sfx("evade", -6.0); slowmo = maxf(slowmo, 0.16); fury = minf(1.0, fury + 0.03); tasks("dodge", {})
		return
	if H.get("cls", "") == "rogue" and el == 0 and R.randf() < 0.24: # quick feet: about one blow in four finds only the cloak
		if T - evade_t > 0.6: evade_t = T; tasks("dodge", {}); say(me.p, "Slipped", Color("b9a8d8"), 0); sfx("evade", -11.0)
		return
	var v = dmg * (1.0 - S.mit) * (1.0 if el <= 0 else 1.0 - clampf(S.res / 100.0, 0.0, 0.7)); if L and L.deep == 0: v *= 1.0 + 0.13 * D.gap(L.lvl if L.kind == "dun" else L.lv_at(me.p), int(H.l))
	v = maxf(v, 1.0)
	if still_t > 0.5 and S.keys.has("holdfast"): v *= 0.6
	if me.hp < S.maxhp * 0.5 and S.keys.has("n_wall"): v *= 0.75
	if stony and S.keys.has("n_stone") and v > S.maxhp * 0.015: stony = false; last_hit = T; say(me.p, "Stone", Color("c8ccd8"), 0); sfx("clang", -6.0); ring(me.p, 90, 3.0); dust(me.p, 10); return
	if shl > 0.0:
		var ab := minf(shl, v); shl -= ab; v -= ab; if v < 1.0: say(me.p, "Held", Color("a8d0ff"), 0); sfx("clang", -14.0); last_hit = T; return
	if T < float(me.get("gdt", -9.0)): v *= 1.0 - float(me.gd)
	if S.keys.has("rot") and who is Mob and who.poi > 0.0: v *= 0.7
	if T - burst_t > 0.5: burst_t = T; burst_v = 0.0
	if burst_v > 0.0: v = clampf(S.maxhp * 0.42 - burst_v, v * 0.2, v) # never dead from one crowded instant you could not have read
	burst_v += v; me.hp -= v; if me.hp <= 0.0 and S.has("gods"): god_save()
	if me.hp <= 0.0 and S.keys.has("phoenix") and T - phx_t > 60.0: # not ash yet
		phx_t = T; me.hp = S.maxhp * 0.4; me.inv = 2.0; slowmo = 0.6; blast(me.p, 5.0, 5.0, 2, true, {"proc": 1, "pop": 220.0}); fx(3, 2, me.p, 420, 420, 0.8, 0, 1.4, 20); fx(4, 2, me.p, 150, 380, 1.0, 0, 1.4, 0); flare(me.p, 460, 2, 2.6); add_shake(9); sfx("bigkill"); buzz(90); banner.emit("Ash Bird", "Not today", Color("ffa040"))
	if S.keys.has("redoath"): oath_n = mini(5, oath_n + 1); oath_t = T + 6.0
	if S.keys.has("answer") and T - ans_t > 0.25:
		var foe_: Mob = who if who is Mob and mobs.has(who.id) else null
		if foe_ == null: for m2 in mobs.values(): if m2.hp > 0.0 and m2.p.distance_to(me.p) < 6.0 and (foe_ == null or m2.p.distance_to(from) < foe_.p.distance_to(from)): foe_ = m2
		if foe_ != null: ans_t = T; var fid: int = foe_.id; later.append([0.05, func(): if mobs.has(fid): skybolt(mobs[fid].p, 4); boom(mobs[fid].p, 1.0, 1.5, 4, 0.8, {"proc": 1})])
	me.hit = 0.16; combat = 5.0; add_shake(2.0 + 8.0 * v / S.maxhp); blood(me.p, (me.p - from).normalized(), 5, 0); sfx("hurt", -4); last_hit = T
	if hurtn.size() and hurtn.t < 0.45 and texts.has(hurtn): hurtn.v += v; hurtn.s = D.num(hurtn.v); hurtn.t = minf(hurtn.t, 0.06) # one number for one beating
	else: say(me.p, D.num(v), Color("ff5040"), 1, -20.0); hurtn = texts[-1]; hurtn["v"] = v
	if v > S.maxhp * 0.10: # that one landed: he is thrown back on his heels and the world stops to look
		var hv8 := clampf(v / S.maxhp, 0.1, 0.45); var bk := iso(me.p - from).normalized(); if bk == Vector2.ZERO: bk = Vector2.DOWN
		me.ov += bk * (420.0 + 900.0 * hv8); stop = maxf(stop, 0.03 + 0.10 * hv8); punch((me.p - from).normalized(), 3.0 + 9.0 * hv8); buzz(int(20 + 60 * hv8)); if me.roll <= 0.0 and me.dash.is_empty(): me.p = L.slide(me.p, (me.p - from).normalized() * hv8 * 0.9, 0.28)
	if S.thorn > 0 and who is Mob and mobs.has(who.id): strike(who, S.thorn / maxf(S.wd, 1.0), 0, me.p, {"nocrit": 1})
	if S.keys.has("unbroken"): wound += 1; if wound % 5 == 0: cast_at("nova", 3, me.p, me.p, 1.6, 7)
	if me.hp <= 0.0:
		me.hp = 0.0; me.ft = 0.0; dead_t = 0.0; streak = 0; var loss := int(P.d.gold * 0.08); P.d.gold -= loss; sfx("death"); slowmo = 0.8; add_shake(10); blood(me.p, Vector2.UP, 40, 0); decal(me.p, 1.0); died.emit(); tell("dead", {})
func revive() -> void: me.p = L.start; me.hp = S.maxhp; me.inv = 2.5; dead_t = 0.0; me.an = "i"; flask = maxf(flask, 2.0); camf = iso(me.p) - vs / 2.0; fx(4, 7, me.p, 80, 200, 0.9, 0, 1.2, 0); sfx("level")
# ------------------------------------------------------------ hurting them
func strike(m: Mob, mult: float, el: int, from: Vector2, o := {}) -> void:
	if not mobs.has(m.id) or m.hp <= 0.0: return
	if m.ward > 0.0:
		if T - float(m.get_meta("wsay", -9.0)) > 1.2: m.set_meta("wsay", T); say(m.p, "Warded", D.ECOL[7], 0)
		return
	var full := m.hp >= m.mhp * 0.999; var cr: bool = not o.has("nocrit") and (R.randf() < S.critc + (0.15 if m.poi > 0.0 and S.keys.has("helkiss") else 0.0) or (S.keys.has("firstb") and full)); var v: float = S.wd * mult * (1.25 if has_boon(0) else 1.0) * (1.0 + (S["e%d" % el] if el > 0 else 0.0) / 100.0) * R.randf_range(0.88, 1.12) * (S.critm if cr else 1.0)
	if o.has("exec") and m.hp < m.mhp * 0.4: v *= 1.8
	if m.stun > 0.0: v *= 1.35
	var bon: float = S.atk if o.has("w") else S.abl # what your gear asks you to be good at
	if m.boss >= 0 or m.el != "": bon += S.bossd
	if S.full > 0.0 and me.hp > S.maxhp * 0.8: bon += S.full
	if S.low > 0.0 and me.hp < S.maxhp * 0.5: bon += S.low
	if S.crowd > 0.0: bon += S.crowd * mini(8, thick3)
	if S.ail > 0.0 and (m.burn > 0.0 or m.poi > 0.0 or m.slow > 0.0 or m.frz > 0.0): bon += S.ail
	if not S.keys.is_empty(): bon += tips(m, el, o)
	v *= 1.0 + bon / 100.0
	if L.deep == 0: v *= maxf(0.25, 1.0 - 0.09 * D.gap(int(m.l), int(H.l))) # too big for you yet. good enough gear does it anyway
	if el == 2 and m.boss < 0 and m.el == "" and m.hp < m.mhp * 0.2 and S.keys.has("n_e2"): v = maxf(v, m.hp + 1.0)
	if T < van_t and not o.has("proc") and not o.has("nocrit"): van_t = -9.0; v *= 3.0; fx(5, 5, m.p, 96, 48, 0.32, 0, 0.8, 0); sfx("cut", -2.0); stop = maxf(stop, 0.05)
	if cr and S.keys.has("n_eye"):
		if T - eye_t > 1.0: eye_t = T; eye_n = 0
		if eye_n < 6: eye_n += 1; for s9 in H.bar: me.cds[s9] = maxf(0.0, float(me.cds.get(s9, 0.0)) - 0.1)
	if cr and S.keys.has("static") and R.randf() < 0.5 and not o.has("proc"): chain(m, 3, 0.5, 4)
	if cr and full and S.keys.has("firstb"): fx(5, 5, m.p, 74, 37, 0.32, 0, 0.55, 0)
	if S.keys.has("frenzy") and kill_as >= 10 and not o.has("proc") and R.randf() < 0.3: boom(m.p, 1.3, 0.5, 1, 0.4, {"proc": 1}); fx(3, 1, m.p, 80, 80, 0.4, R.randf(), 1.0, 20)
	if o.has("w"):
		m.set_meta("w", S.w)
		if T - bar_t > 0.05: bar_id = m.id; bar_t = T
	if not o.has("proc") and S.has("gods"): later.append([0.0, func(): if mobs.has(m.id) and m.hp > 0.0: god_hit(m)])
	m.set_meta("me", T); var kb: float = o.get("kb", 0.5) * (1.5 if cr else 1.0); show_hit(m, v, cr, el, from, kb)
	var st := {"slow": o.get("slow", 0.0), "frz": maxf(o.get("freeze", 0.0), 1.2 if el == 3 and S.keys.has("n_e3") and not o.has("nocrit") and R.randf() < 0.166 else 0.0), "poi": (1.6 if S.keys.has("n_e6") else 1.0) * (o.get("poison", 0.0) + (0.6 if cr and S.keys.has("helkiss") else 0.0)) * S.wd * 0.35 * (1.0 + S.e6 / 100.0), "el": el}
	if o.has("cut"): st["cut"] = 1
	if o.has("pile"): st["pile"] = 1
	if S.has("bond") and S.bond.has(15) and m.frz > 0.0: st.poi *= 2.0
	if o.has("pop"): hop(m, o.pop)
	if o.has("held") and m.boss < 0: m.held = o.held
	if owns(m): wound_mob(m, v, from, kb, st, 0)
	else:
		var d := {"k": "d", "e": m.id, "v": v, "x": from.x, "y": from.y, "kb": kb, "st": st}
		if sh(): shard.to(m.own, d)
		else: net.send(d)
func tips(m: Mob, el: int, o: Dictionary) -> float: # what the far powers add to a blow, in percent
	var b := 0.0; var k: Dictionary = S.keys
	if k.has("thinice") and m.frz > 0.0: b += 40.0
	if k.has("n_g0") and m.hp >= m.mhp * 0.999: b += 40.0
	if k.has("n_g1"): b += 4.0 * mini(thick3, 10)
	if k.has("n_g2") and o.has("w") and T < both_t: b += 40.0
	if k.has("n_g3") and int(m.l) > int(H.l): b += 25.0
	if k.has("rot") and m.poi > 0.0: b += 20.0
	if k.has("neverstill"): b += 5.0 * move_t
	if k.has("longshot"): b += 50.0 * clampf((m.p.distance_to(me.p) - 1.5) / 6.5, 0.0, 1.0)
	if k.has("kinship"): b += 8.0 * mini(kin, 5)
	if oath_n > 0 and k.has("redoath"): b += 12.0 * oath_n
	b += 5.0 * troph + (30.0 if T < cup_t and k.has("n_cup") else 0.0)
	if el == 1 and k.has("n_e1") and m.hp < m.mhp * 0.5: b += 40.0
	if k.has("n_e0") or k.has("n_e5"): # each one opens the door a little wider
		if T - float(m.get_meta("opt", -9.0)) > 5.0: m.set_meta("op0", 0); m.set_meta("op5", 0)
		if k.has("n_e0"): b += 3.0 * int(m.get_meta("op0", 0)); if el == 0: m.set_meta("op0", mini(8, int(m.get_meta("op0", 0)) + 1)); m.set_meta("opt", T)
		if k.has("n_e5") and el == 5: b += 6.0 * int(m.get_meta("op5", 0)); m.set_meta("op5", mini(8, int(m.get_meta("op5", 0)) + 1)); m.set_meta("opt", T)
	if el == 4 and k.has("n_e4") and not o.has("proc"):
		over_n += 1; if over_n % 10 == 0: var q4: Vector2 = m.p; later.append([0.05, func(): skybolt(q4, 4); boom(q4, 1.4, 3.0, 4, 0.8, {"proc": 1})])
	if el == 7 and k.has("n_e7"): shield(S.maxhp * 0.004)
	if el == 2 and k.has("meltwater") and not o.has("proc") and (m.frz > 0.0 or m.slow > 0.0) and T - float(m.get_meta("mw", -9.0)) > 0.8:
		m.set_meta("mw", T); var q: Vector2 = m.p; later.append([0.04, func(): boom(q, 1.7, 1.2, 2, 0.6, {"proc": 1}); fx(3, 3, q, 120, 100, 0.5, R.randf(), 1.0, 14); fx(2, 3, q, 130, 65, 0.36, 0, 0.8, 0); sfx("sizzle", -6.0, q)])
		if owns(m): m.frz = 0.0; m.slow = 0.0
	return b
func tally(m: Mob, v: float, cr: bool, el: int) -> void: # one number for each knot of enemies, not a snowstorm
	var few := 0; var at := iso(m.p)
	for x in texts:
		if not x.has("m"): continue
		few += 1
		if x.m == m.id and x.t < 0.55 or x.t < 0.40 and (x.at as Vector2).distance_to(at) < (76.0 if cr else 52.0) and (x.b == 2 or not cr):
			if (x.m != m.id and v <= float(x.v)) or (x.b == 2 and not cr and x.t < 0.30): return # a number is always one real blow: the best of the moment
			x.v = v; x.m = m.id; x.b = 2 if cr else 0; x.c = Color("ffd860") if cr else D.ECOL[el].lightened(0.45); x.s = D.num(v) + ("!" if cr else ""); x.t = minf(x.t, 0.08)
			return
	if few >= (6 if cr else 5): return
	say(m.p, D.num(v) + ("!" if cr else ""), Color("ffd860") if cr else D.ECOL[el].lightened(0.45), 2 if cr else 0, m.d().h + 8.0); var n: Dictionary = texts[-1]; n["m"] = m.id; n["v"] = v; n["at"] = at
	for x in texts: if x != n and x.has("m") and x.t < 0.6 and absf(x.p.x - n.p.x) < 44.0 and absf(x.p.y - n.p.y) < 15.0: n.p.y = x.p.y - 16.0
func show_hit(m: Mob, v: float, cr: bool, el: int, from: Vector2, kb: float, mine := true) -> void:
	m.hit = 0.11; m.stg = 0.17 if m.boss < 0 and (m.t != 4 or v > m.mhp * 0.12) else 0.0; var dv := (m.p - from).normalized(); var w8 := clampf(v / maxf(m.mhp, 1.0) * 2.4, 0.15, 1.0) * (1.0 if m.boss < 0 else 2.0); if mine: tally(m, v, cr, el)
	m.rv += iso(dv).normalized() * (120.0 + 300.0 * w8) * (1.4 if cr else 1.0) / (0.8 + m.rad * 0.6); m.lel = el
	if m.boss < 0: m.lag = maxf(m.lag, 0.025 + 0.055 * w8)
	if el == 2: m.burn = 1.3
	if el in [4, 5]: m.shock = 0.20
	if kb >= 1.2: hop(m, 60.0 + 70.0 * kb)
	if mine: punch(dv, (0.9 + 2.6 * w8) * (1.5 if cr else 1.0))
	if cr or fxs.size() < 40: fx(12, el if el else 1, m.p, 46 if cr else 26, 46 if cr else 26, 0.12, R.randf() * TAU, 1.1, m.d().h * 0.5)
	bleed(m, dv, 8 if cr else 4)
	if m.boss >= 0: # even he feels it
		m.rv += iso(dv).normalized() * (90.0 if cr else 34.0)
		if (cr or v > m.mhp * 0.010) and m.flin < -0.35 and m.stun <= 0.0: m.flin = 0.30; m.fldir = signf(iso(dv).x) if absf(iso(dv).x) > 0.1 else 1.0
		if cr: for k in 2: gib(m.p, dv, 5, m.d().h * 0.7)
	if cr:
		stop = maxf(stop, 0.035)
		add_shake(1.4)
	hitsnd(m, cr, el, w8)
func bleed(m: Mob, dv: Vector2, n: int) -> void: var g: String = m.d().gore; blood(m.p, dv, n, 1 if g == "o" else 2 if g == "v" else 0, m.d().h * 0.5)
func wound_mob(m: Mob, v: float, from: Vector2, kb: float, st: Dictionary, who: int) -> void: # host only
	if not mobs.has(m.id): return
	m.hp -= v; m.awake = true; wake(m)
	if m.boss >= 0 and m.stun <= 0.0 and m.hp > 0.0: # hit him hard enough for long enough and he goes to one knee
		m.poise += v * (1.0 if T > m.stunok else 0.35)
		if m.poise > m.mhp * 0.15 and T > m.stunok and m.setp <= 0.0 and m.chg <= 0.0: m.poise = 0.0; m.stunok = T + 12.0; ev("stun", {"id": m.id, "d": 2.3})
	if m.boss < 0: m.kb += (m.p - from).normalized() * kb * 7.0 / (1.0 + m.rad * 1.2)
	if st.slow > 0: m.slow = maxf(m.slow, 2.2)
	if st.frz > 0: m.frz = maxf(m.frz, st.frz * (0.25 if m.boss >= 0 else 0.6 if m.el != "" else 1.0)); m.slow = maxf(m.slow, 3.0)
	if st.poi > 0: m.poid = minf(m.poid + st.poi, st.poi * 14.0) if st.has("pile") else maxf(m.poid, st.poi); m.poi = 4.0
	m.lel = int(st.get("el", 0)); if st.has("cut"): m.cut = T
	if m.el == "storm" and T > m.wt: m.wt = T + 1.3; for k in 3: tele(m.p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(1.2, 3.0), 0.9, 0.7, m.dm * 0.8, 4)
	if m.hp <= 0.0: slay(m, v, from, who)
func slay(m: Mob, v: float, from: Vector2, who: int) -> void:
	mobs.erase(m.id); var e := {"k": "k", "t": m.t, "b": m.boss, "x": m.p.x, "y": m.p.y, "l": m.l, "el": m.el, "nm": m.nm, "d": m.dir, "ov": v / m.mhp, "fx": from.x, "fy": from.y, "who": who, "mh": m.mhp, "s": m.slow > 0 or m.frz > 0, "p": m.poi > 0, "bo": m.bounty, "qs": m.has_meta("quest"), "o": m.orig, "z": int(m.pack.get("zone", 0)), "w": m.get_meta("w", ""), "id": m.id, "ke": m.lel, "cut": T - m.cut < 0.05}
	if m.pack.size():
		m.pack.n = int(m.pack.get("n", 1)) - 1
		if m.pack.n <= 0 and m.pack.has("awt") and T - float(m.pack.awt) < 8.0 and m.pack.get("mobs", []).size() >= 2: tasks("quick", {})
		if m.pack.n <= 0 and m.pack.has("siege") and not m.pack.has("paid"): m.pack["paid"] = 1; ev("saved", {"x": m.p.x, "y": m.p.y})
		if m.pack.n <= 0 and m.pack.has("keeper") and not m.pack.has("paid"): m.pack["paid"] = 1; ev("hollow", {"x": m.p.x, "y": m.p.y})
		if m.pack.n <= 0: m.pack.t = 110.0 if L.kind == "over" else 1e9; m.pack.up = false
		if sh() and m.pack.has("i"): shard.count(m.pack.i, m.pack.n)
	if m.boss >= 0: bosses_alive.erase(m.id)
	out(e); on_kill(e, who == 0, not sh() or m.has_meta("me") or friend(who))
	if m.el == "ember": tele(m.p, 2.0, 0.9, m.dm * 1.6, 2)
	elif L.mods.has("burst") and m.boss < 0: tele(m.p, 1.35, 0.85, m.dm * 1.1, 1)
	if m.el == "plague": tele(m.p, 2.2, 1.0, m.dm * 1.2, 6)
func on_kill(e: Dictionary, mine: bool, credit := true) -> void:
	var p := Vector2(e.x, e.y); var from := Vector2(e.fx, e.fy); var dv := (p - from).normalized(); var df: Dictionary = D.BOSSES[e.b] if e.b >= 0 else D.MOB[e.t]; var g := 1 if df.gore == "o" else 2 if df.gore == "v" else 0; var big: bool = e.el != "" or e.b >= 0; var over: bool = e.ov > 0.85 and e.b < 0
	if e.b < 0 and int(e.t) == D.RAT: spill(p, 7); banner.emit("Caught him", "Everything in the sack is yours", Color("ffb060")); sfx("quest", -3); fx(8, 7, p, 220, 110, 1.6, 0, 1.0, 0); fx(4, 7, p, 80, 240, 0.8, 0, 1.1, 0); for q in 5: later.append([0.1 + q * 0.1, func(): gold(p, 20 + 8 * int(e.l))])
	if happ.size() and happ.e == 1 and p.distance_to(happ.p) < 8.0: happ.k += 1
	# this is the good part: everything dies of what killed it
	var ke := int(e.get("ke", 0)); var st: String = "" if e.b >= 0 else {2: "ash", 3: "ice", 4: "jolt", 5: "soul", 6: "melt", 7: "light"}.get(ke, "cut" if e.get("cut", false) and R.randf() < 0.62 else ""); var wet: bool = st in ["", "cut"]
	blood(p, dv, (30 if over else 17) if wet else 5, g, df.h * 0.45); if wet: decal(p, 1.3 if big else 0.9, g); decal(p + dv * R.randf_range(0.5, 1.1), 0.5, g)
	if wet and (over or big): fx(3, [1, 0, 6][g], p, 60 if not big else 130, 60 if not big else 130, 0.28, R.randf(), 0.6, df.h * 0.4)
	for k in ((9 if over and st == "" else 3) if wet else 2 if st in ["ash", "jolt"] else 0) + (8 if big else 0): gib(p, dv, g if wet or big else 5, df.h)
	if not (over and st == ""):
		corpses.append({"p": p, "v": dv * (5.0 + minf(e.ov, 2.0) * 5.0) * (1.0 if wet else 0.35), "k": "B%d" % e.b if e.b >= 0 else Mob.kin(int(e.t), int(e.get("id", 0))), "d": (1 if e.d in [0, 1, 2, 3] else 7) if e.b >= 0 else e.d, "t": 0.0, "frz": e.s, "mt": e.t, "ml": e.l, "st": st, "h": df.h, "g": g, "z": 0.1, "vz": (90.0 + 130.0 * minf(e.ov, 2.0)) if st == "" and e.b < 0 else 0.0, "s": 1.0 if iso(dv).x >= 0 else -1.0, "r": R.randf()})
	while corpses.size() > 70: corpses.pop_front()
	chn = chn + 1 if cht > 0.0 else 0; cht = 0.55; var pit := 1.0 + minf(chn, 14) * 0.035 # a massacre climbs the scale
	if e.b < 0: throat(e.t, -1, e.el, p, "d", -9.0)
	if e.t == 7 and e.b < 0: for m in mobs.values(): if m.t == 7 and m.el == "" and m.fl <= 0.0 and m.p.distance_to(p) < 3.6 and R.randf() < 0.5: m.fl = R.randf_range(0.6, 1.2) # nisse are brave until one of them dies
	if snd: var off_: Vector2 = iso(p) - iso(me.p); snd.play({"": "splat" if g != 1 else "bones", "cut": "cut", "ash": "sizzle", "ice": "ice", "jolt": "zap", "soul": "soul", "melt": "melt", "light": "holy"}[st], -3 if wet else -6, pit * R.randf_range(0.95, 1.05), off_); snd.play("kill", -7, pit, off_)
	jolt(p, 2.2, 150.0); set_t = -9.0 if e.b >= 0 else set_t; stop = maxf(stop, 0.5 if e.b >= 0 else 0.13 if big else 0.05 if over else 0.028); add_shake(14 if e.b >= 0 else 5 if big else 1.6 if over else 0.8)
	if big: ring(p, 190, 6.0); dark(0.7, 0.10); flare(p, 330, D.ELITE[e.el][1] if e.el != "" else D.BOSSES[e.b].el, 2.0); fx(2, D.ELITE[e.el][1] if e.el != "" else D.BOSSES[e.b].el, p, 260, 130, 0.6, 0, 0.9, 6); fx(4, 7, p, 54, 220, 0.6, 0.2, 0.9, 0); sfx("bigkill"); sfx("heavy"); buzz(45)
	if e.b >= 0: teles.clear(); gone_t = T; shots = shots.filter(func(s): return not s.get("foe", false)); zones = zones.filter(func(z): return not z.has("foe")) # what he had begun dies with him
	if e.b >= 0: slowmo = 1.6; for k in 10: later.append([k * 0.14, func(): var q := p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0, 2.2); fx(3, D.BOSSES[e.b].el, q, 110, 110, 0.5, R.randf(), 1.0, 30); ring(q, 120, 3.0); flare(q, 260, D.BOSSES[e.b].el); add_shake(5); sfx("boom", -4); blood(q, Vector2.UP, 14, g, 40)])
	if p.distance_to(me.p) > EV_R or not credit: return
	kills += 1; H.kills += 1; streak += 1; streak_t = 3.2; H.best = maxi(int(H.best), streak)
	for k in (5 if big else 1): if wisps.size() < 26: wisps.append({"p": iso(p) - Vector2(0, df.h * 0.4), "v": Vector2.from_angle(R.randf() * TAU) * R.randf_range(60, 150), "t": 0.0, "el": 1 if g != 2 else 6})
	var fw_: float = sqrt(D.mass(int(e.l))) if e.b < 0 and e.el == "" else 1.0; fury = minf(1.0, fury + fw_ * (0.012 if e.b < 0 else 0.4) * (4.0 if e.el != "" else 1.0) * (1.0 + minf(streak, 60) * 0.012) * (1.4 if S.keys.has("n_twice") else 1.0)); flask = minf(3.0, flask + fw_ * (0.055 if not big else 0.6)); heal(fw_ * S.maxhp * S.ls / 100.0)
	if streak in [10, 25, 50, 100, 200]: streaked.emit({10: "Bloodied", 25: "Merciless", 50: "Reaver", 100: "Widowmaker", 200: "Ragnarok"}[streak]); sfx("streak")
	if mine:
		if S.has("gods"): god_kill(p)
		if S.keys.has("frenzy"): kill_as = mini(10, kill_as + 1); kill_t = 4.0
		if S.keys.has("kindle"): boom(p, 1.8, 0.7, 2, 0.8, {"proc": 1}); fx(3, 2, p, 130, 130, 0.5, R.randf(), 1.2, 16); sfx("boom", -10)
		if S.keys.has("demol") and R.randf() < 0.6: boom(p, 2.0, 0.8, 2, 1.0, {"proc": 1}); fx(3, 2, p, 150, 150, 0.5, R.randf(), 1.2, 12); fx(2, 2, p, 150, 75, 0.4, 0, 1.0, 0); sfx("boom", -8)
		if S.keys.has("shatter") and e.s: for k in 8: shoot(p, Vector2.from_angle(k * TAU / 8 + 0.2) * 11.0, {"k": "shard", "el": 3, "m": 0.45, "pierce": 1, "mine": true, "life": 0.45, "proc": 1}); sfx("ice", -6)
		if S.keys.has("contag") and e.p: zones.append({"p": p, "r": 1.7, "t": 0.0, "dur": 3.0, "m": 0.3, "el": 6, "k": "venom", "mine": true, "tk": 0.0, "poison": 1.0, "s": R.randf()})
		if S.keys.has("greensteel") and e.p: for k in 6: shoot(p, Vector2.from_angle(k * TAU / 6 + 0.3) * 11.0, {"k": "knife", "el": 6, "m": 0.5, "pierce": 1, "mine": true, "life": 0.5, "proc": 1, "poison": 0.5}); sfx("slash", -8, p)
		if S.keys.has("blackcurse") and e.s:
			var nx = null; for m2 in mobs.values(): if m2.hp > 0.0 and m2.p.distance_to(p) < 5.0 and (nx == null or m2.p.distance_to(p) < nx.p.distance_to(p)): nx = m2
			if nx != null: chain(nx, 4, 0.7, 5, p)
		if S.keys.has("n_wind"): wind_n = mini(10, wind_n + 1); wind_t = T + 5.0
		if S.keys.has("n_trophy") and (e.el != "" or e.b >= 0): troph = mini(5, troph + 1); troph_t = T + 60.0; say(me.p, "Trophy  %d" % troph, Color("ffd860"), 0)
		if S.keys.has("n_kennel"): for c in pets: if c.mine and c.dur < 1e8: c.dur = minf(c.dur + 1.0, c.t + 30.0)
		if S.keys.has("n_burst") and R.randf() < 0.2:
			if T - bang_t > 0.12: bang_t = T; bang_n = 0
			if bang_n < 5: bang_n += 1; var mb: float = float(e.get("mh", 0.0)) * 0.15 / maxf(S.wd, 1.0); later.append([0.06, func(): boom(p, 2.1, mb, 1, 0.9, {"proc": 1, "nocrit": 1}); fx(3, 1, p, 150, 150, 0.42, R.randf(), 1.1, 14); fx(2, 1, p, 170, 85, 0.36, 0, 0.8, 0); sfx("splat", -3.0, p)])
		if S.keys.has("n_e6") and e.p: for m2 in mobs.values(): if m2.hp > 0.0 and m2.poi <= 0.0 and m2.p.distance_to(p) < 3.2: strike(m2, 0.15, 6, p, {"proc": 1, "poison": 1.5, "kb": 0.0}); break
		if S.keys.has("opengrave"): grave_n += 1; if grave_n >= 12: grave_n = 0; if pets.filter(func(c): return c.mine).size() < 8: add_pet("ghost", 5, 10.0, 0.9, true, p)
	var few: float = D.mass(int(e.l)) if e.b < 0 and e.el == "" else 1.0 # a smaller piece of a bigger crowd
	# xp for the hero and for the weapon in hand
	var el_: int = maxi(int(e.l), int(H.l) - 1) if capl > 0 else int(e.l); var xp: float = D.xp_at(el_) * (0.6 if el_ > int(e.l) else 1.0) * 1.3 * few * (1.0 if e.b < 0 else 26.0) * (4.0 if e.el != "" else 1.0) * df.hp ** 0.6 * (1.0 + S.xp / 100.0) * (1.0 if party() == 1 else 0.72 + 0.1 * party()) * (1.0 if e.o else 0.15); var gap: int = int(H.l) - el_
	if gap > 4: xp *= maxf(0.08, 1.0 - 0.14 * (gap - 4))
	if P.gain_xp(H, xp) > 0: levelup()
	if P.gain_w(H, S.w, 1.25 * (4.0 if e.el != "" else 25.0 if e.b >= 0 else 1.0) * sqrt(few) * (1.0 if gap < 9 else 0.4)) > 0: refresh(); var ml_: int = P.wl(H, S.w); var new_: bool = ml_ in D.STEP; banner.emit("%s mastery %d" % [D.WPN[S.w].n, ml_], D.FEAT[S.w][D.step_at(ml_) - 1] if new_ else D.WPN[S.w].gain, Color("ffd860") if new_ else Color("e0c080")); sfx("wlevel"); fx(15, 7, me.p, 110, 55, 0.9, 0, 1.2, 0); if new_: fx(4, 7, me.p, 90, 240, 1.0, 0, 1.3, 0); fx(8, 7, me.p, 220, 110, 1.6, 0, 1.0, 0); flare(me.p, 300, 7, 1.8); sfx("quest", -2)
	if e.o: var e3: Dictionary = e.duplicate() if el_ != int(e.l) else e; e3.l = el_; drop_from(e3, p, df) # and what falls is still worth your while
	tasks("kill", e); tasks("streak", {"n": streak})
	if mine:
		if T - many_t > 0.45: many_t = T; many_n = 0
		many_n += 1; tasks("burst", {"n": many_n})
	if e.b >= 0: boss_down(e)
func levelup() -> void:
	refresh(); me.hp = S.maxhp if me.hp > 0.0 else 0.0; flask = 3.0; banner.emit("Level %d" % int(H.l) + ("  +%d" % int(H.par) if int(H.get("par", 0)) > 0 else ""), "Ability point earned", Color("f0c860")); fx(4, 7, me.p, 110, 260, 1.1, 0, 1.4, 0); fx(2, 7, me.p, 300, 150, 0.8, 0, 1.2, 0); fx(8, 7, me.p, 170, 85, 1.6, 0, 1.0, 0, 0); sparks(me.p, 7, 40, 4.0); add_shake(5); sfx("level"); buzz(70); leveled.emit(); boom(me.p, 4.0, 0.8, 7, 2.5, {"nocrit": 1})
# ------------------------------------------------------------ loot
func drop_from(e: Dictionary, p: Vector2, df: Dictionary) -> void:
	var luck := 1.0; var n := 0; var mf := mf_total()
	if S.keys.has("n_hoard") and e.el != "": n = 1
	if e.b >= 0: luck = 6.0; n = 5
	elif e.bo: luck = 5.0; n = 3
	elif e.el != "": luck = 3.5; n += R.randi_range(1, 2)
	elif R.randf() < 0.075 * (0.6 + df.hp * 0.4) * D.mass(int(e.l)) * (1.0 if L.deep == 0 else 0.7): n = 1
	for k in n:
		var r := P.drop_rar(mf, luck)
		if e.b >= 0 and k == 0: r = maxi(r, 3 if R.randf() < (0.08 if H.has("bd%d_%d" % [L.area, int(H.tier)]) else 0.30) else 2) # the first time he falls is the best time
		if (e.el != "" or e.bo) and k == 0: r = maxi(r, 1)
		drop(P.roll(maxi(1, int(e.l)), r, H.cls), p)
	godfall(p, 12 if e.b >= 0 else R.randi_range(3, 4) if e.el != "" else 1 if R.randf() < 0.16 * D.mass(int(e.l)) * 1.25 else 0)
	if R.randf() < 0.34 * D.mass(int(e.l)) or e.b >= 0 or e.el != "": gold(p, int((3 + e.l * 1.9) * pow(1.044, e.l) * R.randf_range(0.6, 1.5) * (12.0 if e.b >= 0 else 4.0 if e.el != "" else 1.0) * (1.0 + S.gf / 100.0)))
func prize(top: float, good: float) -> int: # for work done: always worth a look, now and then worth a shout
	var m := 1.0 + mf_total() / 300.0; var x := R.randf(); return 3 if x < top * m else 2 if x < (top + good) * m else 1
func owed(l: int, r: int) -> Dictionary: # they looked at what you were wearing before they paid you
	var k := ""; var lo := 1e9
	for q in ["weapon", "helm", "armor", "gloves", "boots", "ring", "amulet"]: var e: Dictionary = H.eq.get(q, {}); var v: float = (float(e.get("l", 0)) + 2.0 * int(e.get("r", 0))) * (0.8 if q == "weapon" else 1.15 if q in ["ring", "amulet"] else 1.0) + R.randf() * 3.0; if v < lo: lo = v; k = q
	return P.roll(l, r, H.cls, k, String((H.eq.get("weapon", {}) as Dictionary).get("w", "")) if k == "weapon" else "")
func opt(k: String) -> int: return int(P.d.opt.get(k, 0))
var tell_ := false; var fell_ := [0, 0, 0, 0, 0] # what has come out of them so far, by rarity
func drop(it: Dictionary, p: Vector2) -> void:
	fell_[int(it.r)] += 1; if tell_ and int(it.r) >= 3: print("BIG ", it.n, " ", Engine.capture_script_backtraces()[0].format().get_slice("\n", 2))
	if int(it.r) < opt("fi"): P.d.gold += maxi(1, int(P.price(it) * 0.3)); return # filtered: quietly turned to coin
	var a := R.randf() * TAU; var q := p
	for k in 8: q = p + Vector2.from_angle(a + k) * R.randf_range(0.6, 1.7); if L.clear(q, 0.2): break
	if not L.clear(q, 0.15): q = p
	var o := {"it": it, "p": p, "q": q, "a": p, "t": 0.0, "g": 0, "c": -1, "land": false, "fly": false}; o["pct"] = P.compare(H, it).pct if P.can(it, H.cls) else 0.0; o["up"] = float(o.pct) >= 1.0 or (P.can(it, H.cls) and (H.eq.get(it.k, {}) as Dictionary).is_empty()); loot.append(o); drops += 1; sfx("flip", -8)
	if int(it.r) >= 3: stop = maxf(stop, 0.10); slowmo = maxf(slowmo, 0.45 if it.r == 3 else 0.9) # the world holds its breath
func toss(p: Vector2, g: int, c: int) -> void: var q := p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.5, 1.3); loot.append({"it": {}, "p": p, "q": q if L.clear(q, 0.2) else p, "a": p, "t": 0.0, "g": g, "c": c, "land": false, "fly": false, "up": false})
func gold(p: Vector2, v: int) -> void:
	v = maxi(1, v); var small: bool = v < 12 + 14 * int(H.l)
	if opt("fg") == 2 or opt("fg") == 1 and small: P.d.gold += v; return
	toss(p, v, -1)
func drop_of() -> int: return 1 + int(L.deep / 3.0) # it is thicker further down
func taste(p: Vector2) -> void: # one time, early: enough to wake a god in one thing you own, so you know what waits under the world
	H["taste"] = 1; var g: int = D.TASTE.get(H.cls, 0); var need := 0; for i in 5: need += int(D.GCOST[i])
	for i in need: later.append([0.9 + i * 0.05, func(): toss(p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.0, 0.8), 0, g)])
	later.append([0.8, func(): flare(p, 360, int(D.GODS[g][2]), 2.0); ring(p, 220, 5.0); sfx("holy", -2)])
	later.append([4.6, func(): banner.emit("%s's blood" % D.GODS[g][0], "The Jarl was hiding it. Pour it on your weapon.", (D.GODS[g][1] as Color).lightened(0.15)); sfx("quest", -3)])
func godfall(p: Vector2, n: int) -> void: # only the deep places have any left
	if L.deep <= 0: return
	for i in n: later.append([0.03 + i * 0.05, func(): toss(p, 0, D.god_of(L.deep, R.randf() < 0.25))])
func spill(p: Vector2, n: int) -> void: # what a full sack holds: blood below, and gold everywhere else
	if L.deep > 0: godfall(p, n * 2); return
	for i in n: later.append([0.03 + i * 0.08, func(): gold(p, int((5 + 2.2 * L.lv_at(p)) * pow(1.045, L.lv_at(p)) * R.randf_range(0.7, 1.4))); sfx("flip", -7)])
func rat(m: Mob, dt: float, tp: Vector2, bd: float) -> void: # he does not fight. he runs, he looks back, and he drops things
	m.an = "w"
	if not m.awake:
		m.mv = false
		if bd < 9.0 and sees(m.p, tp): m.awake = true; m.pt = 17.0; ev("rat", {"x": m.p.x, "y": m.p.y})
		return
	m.pt -= dt; var lost_ := int((1.0 - m.hp / m.mhp) * 9.0)
	if lost_ > m.ph: ev("spill", {"x": m.p.x, "y": m.p.y, "n": lost_ - m.ph}); m.ph = lost_
	if m.pt <= 0.0: ev("ratgone", {"x": m.p.x, "y": m.p.y}); mobs.erase(m.id); return
	m.wt2 -= dt
	if m.wt2 <= 0.0: # where is the open ground
		m.wt2 = R.randf_range(0.28, 0.6); var best_ := -99.0; var a0 := R.randf() * TAU
		for k in 12:
			var v := Vector2.from_angle(a0 + k * TAU / 12.0); var open := 0.0
			for q in [0.8, 1.7, 2.8]:
				if not L.clear(m.p + v * q, 0.3): break
				open += 1.0
			var sc := open * 1.1 + v.dot((m.p - tp).normalized()) * 2.1 + v.dot(m.wan) * 0.5 + R.randf() * 0.5; if sc > best_ and open > 0.0: best_ = sc; m.wan = v
	var sp: float = m.sp * (1.0 if bd < 4.5 else 0.72 if bd < 8.0 else 0.0) * (0.55 if m.slow > 0.0 else 1.0); m.mv = sp > 0.1
	if m.mv: m.p = L.slide(m.p, m.wan * sp * dt, 0.28); m.dir = dirof(m.wan)
	else: m.dir = dirof(tp - m.p)
	if m.mv and R.randf() < dt * 9.0: part(m.p, Vector2.ZERO, 16, 26, 0.6, D.ECOL[[3, 2, 7][R.randi() % 3]], 2)
func grand(o: Dictionary) -> void: # the moment it lands. Each rarity earns more of the screen than the last
	var r := int(o.it.r); var p: Vector2 = o.p; sfx("drop%d" % r, [-9, -7, -3, 0, 2][r])
	if r == 1: sparks(p, 4, 8, 1.6)
	elif r == 2: sparks(p, 7, 26, 3.0); fx(2, 7, p, 150, 75, 0.5, 0, 1.0, 0); fx(4, 7, p, 40, 150, 0.5, 0, 0.9, 0); add_shake(2.0)
	elif r == 3:
		stop = maxf(stop, 0.14); add_shake(8); fx(4, 7, p, 110, 320, 1.0, 0, 1.5, 0); fx(8, 7, p, 210, 105, 2.6, 0, 1.0, 0); fx(2, 7, p, 330, 165, 0.8, 0, 1.3, 0); fx(3, 2, p, 130, 130, 0.6, 0.3, 1.1, 0); sparks(p, 7, 70, 5.0); banner.emit(o.it.n, "Legendary", D.RCOL[3]); later.append([0.25, func(): fx(2, 7, p, 460, 230, 0.9, 0.4, 0.9, 0); sparks(p, 2, 30, 4.0)])
	elif r == 4:
		stop = maxf(stop, 0.22); add_shake(13); banner.emit(o.it.n, o.it.get("say", "A relic"), D.RCOL[4]); fx(8, 1, p, 330, 165, 3.4, 0, 1.2, 0); fx(5, 5, p, 260, 130, 1.6, 0, 1.2, 0)
		for i in 7: later.append([0.10 + i * 0.13, func(): var q := p + Vector2.from_angle(i * 2.4) * (1.8 - i * 0.2); skybolt(q, [1, 5, 7][i % 3]); fx(3, [1, 5, 7][i % 3], q, 110, 110, 0.5, R.randf(), 1.1, 0); add_shake(6)])
		later.append([1.05, func(): fx(4, 7, p, 170, 380, 1.4, 0, 1.6, 0); fx(2, 1, p, 520, 260, 1.0, 0, 1.4, 0); sparks(p, 1, 90, 6.0); sparks(p, 7, 60, 5.0); sfx("bigkill"); add_shake(12); cracks(p, 2.4, 1)])
var chime := 0; var chime_t := 0.0
func pickups(dt: float) -> void:
	chime_t -= dt; if chime_t <= 0.0: chime = 0
	for i in range(loot.size() - 1, -1, -1):
		var o: Dictionary = loot[i]; o.t += dt; var it_: bool = not o.it.is_empty(); var f := minf(o.t / 0.5, 1.0)
		if not o.fly: o.p = (o.a as Vector2).lerp(o.q, f); o["z"] = sin(f * PI) * (46.0 if not it_ or o.it.r < 3 else 90.0)
		if f >= 1.0 and not o.land:
			o.land = true
			if it_: grand(o)
			elif o.c >= 0:
				sfx("melt", -13, o.p, R.randf_range(1.3, 1.7)); sparks(o.p, int(D.GODS[o.c][2]), 7, 2.2)
			else: sfx("coin", -8)
		var q: float = (o.p as Vector2).distance_to(me.p)
		if o.land and me.hp > 0:
			if it_:
				if o.get("want", false): # you asked for it: it comes to your hand
					o.fly = true; o["ft"] = o.get("ft", 0.0) + dt; o.p = (o.p as Vector2).move_toward(me.p, dt * (7.0 + 30.0 * minf(1.0, o.ft * 2.2))); o["z"] = 22.0 * minf(1.0, o.ft * 6.0); q = (o.p as Vector2).distance_to(me.p)
					if q < 0.4:
						if take(o.it):
							if o.it.r >= 2: sparks(me.p, 7 if o.it.r < 4 else 1, 12 + o.it.r * 8, 3.0, 40); fx(15, 7, me.p, 100, 50, 0.6, 0, 1.0, 0)
							loot.remove_at(i)
						else: o["want"] = false; o.fly = false; o["ft"] = 0.0; o["z"] = 0.0; o.a = o.p; o.q = o.p
					continue
				var au := opt("pa"); if q < 0.95 and o.t > 0.8 and (robot or au == 3 or (au == 2 and int(o.it.r) >= 2) or (au >= 1 and int(o.it.r) >= 3)) and take(o.it):
					if o.it.r >= 2: sparks(me.p, 7 if o.it.r < 4 else 1, 12 + o.it.r * 8, 3.0, 40); fx(15, 7, me.p, 100, 50, 0.6, 0, 1.0, 0)
					loot.remove_at(i); continue
			elif o.fly or q < 3.4: # coins and runes come running
				o.fly = true; o.p = (o.p as Vector2).move_toward(me.p, dt * (5.0 + 26.0 * minf(1.0, o.get("ft", 0.0) * 2.0))); o["ft"] = o.get("ft", 0.0) + dt; o["z"] = 16.0 * minf(1.0, o.ft * 5.0)
				if (o.p as Vector2).distance_to(me.p) < 0.35:
					chime = mini(chime + 1, 16); chime_t = 0.9; var pt_ := pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28, 31, 33, 36, 36][chime] / 12.0 * 0.5)
					if o.c >= 0:
						var dn := drop_of(); P.d.cur_[o.c] = int(P.d.cur_[o.c]) + dn; took_.append({"c": o.c, "t": 0.0}); hoard_t = 2.6; blood_t = 1.1; blood_[o.c] = int(blood_.get(o.c, 0)) + dn; if P.horn(dn): horn_over()
						sparks(me.p, int(D.GODS[o.c][2]), 9, 2.4, 40); buzz(6)
						if snd: snd.play("wlevel", -8, pt_)
					else: P.d.gold += o.g; purse_ += o.g; purse_t = 0.7; if snd: snd.play("coin", -4, pt_)
					loot.remove_at(i); continue
		if o.t > 240.0 and (not it_ or int(o.it.r) < 2) and i < loot.size(): loot.remove_at(i)
	purse_t -= dt; if purse_t <= 0.0 and purse_ > 0: say(me.p, "+%s gold" % D.num(purse_), Color("e8c050"), 0, -22); purse_ = 0
var purse_ := 0; var purse_t := 0.0
func take(it: Dictionary) -> bool:
	if not P.put(H.bag, it):
		if T - float(me.get("fullt", -9.0)) > 3.0: me["fullt"] = T; feed.emit("No room in your bag", Color("e06040"))
		return false
	H.found += 1; it["new"] = 1; if int(it.r) >= 3 or combat <= 1.0 and int(it.r) >= 2: feed.emit(it.n, D.RCOL[int(it.r)])
	sfx("take", -4); got.emit(it); return true
func open_chest(o: Dictionary) -> void:
	if o.has("open"): return
	o["open"] = 1; o.n = "chesto"; var p := Vector2(o.x, o.y); sfx("chest"); var l = L.lv_at(p); var good: bool = o.has("good")
	for k in R.randi_range(2, 3) + (1 if good else 0): drop(P.roll(l, maxi(P.drop_rar(mf_total(), 6.0 if good else 2.5), 1 if k == 0 else 0), H.cls), p + Vector2(0.6, 0.6))
	for k in 3: gold(p + Vector2(0.6, 0.6), int((6 + l * 3.0) * pow(1.045, l) * R.randf_range(0.7, 1.4)))
	sparks(p, 7, 26, 3.5); fx(3, 7, p, 120, 120, 0.5, 0, 0.8, 14); tasks("chest", {})
func smash(o: Dictionary) -> void:
	o["gone"] = 1; tasks("pot", {}); var p := Vector2(o.x, o.y); sfx("smash", -6); for k in 7: gib(p, Vector2.from_angle(R.randf() * TAU), 3, 16)
	dust(p, 8); if R.randf() < 0.16 and flask < 3.0: flask = minf(3.0, flask + 0.5); feed.emit("Something to drink", Color("e08070")); sfx("drink", -8)
	if R.randf() < 0.45: gold(p, int((2 + L.lv_at(p)) * R.randf_range(0.6, 1.6))); if R.randf() < 0.05: drop(P.roll(L.lv_at(p), P.drop_rar(mf_total(), 1.5), H.cls), p)
# ------------------------------------------------------------ tasks
signal chat(f: int, n: String, s: String)
func own_q() -> Array: return [clampi(int(H.get("area", 0)), 0, 3), int(H.get("q", 0)), int(H.get("tier", 0))]
static func safe_q(v) -> Array: return [clampi(int(v[0]), 0, 3), clampi(int(v[1]), 0, 9), clampi(int(v[2]), 0, 9)] if v is Array and v.size() == 3 and v.all(func(x): return x is int or x is float) else [0, 0, 0]
func led() -> bool: return net != null and net.mates.size() > 0 and not net.is_host() # someone else leads
func party_q() -> Array: # whose road the party is walking: the leader's
	if led(): var b: int = net.leader(); if net.mates.has(b) and net.mates[b].has("q"): return net.mates[b].q
	return own_q()
func step_of(q: Array) -> Array: var st: Array = D.QUEST[int(q[0])]; return st[int(q[1])] if int(q[1]) < st.size() else []
func quest() -> Array: return step_of(party_q()) # the step you are on
func qarea() -> int: return int(party_q()[0])
func qlv() -> int: # how strong you should be for it
	return int(D.AREAS[qarea()]["dun" if quest()[0] == "boss" else "dun2"].lv) + int(party_q()[2]) * 38 if quest().size() and quest()[0] in ["boss", "boss2"] else 0
func qat() -> Vector2: # where it is, on this ground. INF when it is somewhere else
	var q := quest(); if q.is_empty() or L == null: return Vector2.INF
	if L.kind == "dun": return Vector2.INF
	var near_ := func(f: Callable) -> Vector2:
		var b := Vector2.INF; var bd := 1e9
		for o in L.objs: if not o.has("gone") and f.call(o): var d: float = Vector2(o.x, o.y).distance_to(me.p); if d < bd: bd = d; b = Vector2(o.x, o.y)
		return b
	if q[0] in ["go", "end"] or L.area != qarea(): return near_.call(func(o): return o.k == "gate")
	match q[0]:
		"talk": return near_.call(func(o): return o.k == "elder")
		"reach": return L.qgiant if L.qgiant != Vector2.ZERO else Vector2.INF
		"slay": return L.qslay if L.qslay != Vector2.ZERO else Vector2.INF
		"hollow": return near_.call(func(o): return o.k == "door" and o.has("hn"))
		"event": return near_.call(func(o): return o.k == "ev" and int(o.e) == int(q[1]))
		"boss": return near_.call(func(o): return o.k == "door" and int(o.to) == 1)
		"boss2": return near_.call(func(o): return o.k == "door" and int(o.to) == 2)
	return Vector2.INF
func tracked() -> String: return str(H.get("trk", "main")) # what the arrow follows: "main", the number of a task, or "" for nothing
func track(k: String) -> void: # touch it again and the arrow lets go
	if k != "main" and tracked() == "main": H["trkm"] = 1
	elif k == "main": H["trkm"] = 0
	H["trk"] = "" if tracked() == k else k; P.save()
func short() -> int: # how many levels you are short of the fight that is next. 0 when you are ready
	var q := quest(); if q.is_empty() or not q[0] in ["boss", "boss2"]: return 0
	return maxi(0, qlv() - 1 - int(H.l))
func tat() -> Vector2: # where the arrow points
	var k := tracked()
	if k == "main":
		if short() > 0 and L and L.kind == "over" and L.area == qarea(): # not ready: the nearest place to grow
			var b0 := Vector2.INF; for o in L.objs: if o.k == "door" and o.has("hn") and not o.has("gone") and Vector2(o.x, o.y).distance_to(me.p) < b0.distance_to(me.p): b0 = Vector2(o.x, o.y)
			if b0 != Vector2.INF: return b0
		return qat()
	if k == "" or L == null or L.kind == "dun": return Vector2.INF
	var i := int(k); var ts: Array = D.TASKS[L.area]; var n: int = int((H.tasks.get(str(L.area), {}) as Dictionary).get(k, -1)); if i >= ts.size() or n < 0 or n >= int(ts[i][2]): return Vector2.INF
	var t: Array = ts[i]; var b := Vector2.INF; var bd := 1e9
	if t[0] == "bounty": return L.bounty
	if t[0] == "kill":
		for m in mobs.values(): if m.t == int(t[1]) and m.boss < 0 and m.hp > 0.0: var d: float = m.p.distance_to(me.p); if d < bd: bd = d; b = m.p
		if b == Vector2.INF: for q in L.packs: if float(q.t) <= 0.0 and (q.mobs as Array).has(int(t[1])): var d: float = Vector2(q.x, q.y).distance_to(me.p); if d < bd: bd = d; b = Vector2(q.x, q.y)
		return b
	for o in L.objs:
		if o.has("gone"): continue
		var yes: bool = {"ev": o.k == "ev" and int(o.get("e", -1)) == int(t[1]), "hollow": o.k == "door" and o.has("hn"), "shrine": o.k == "rune", "pot": o.k == "pot"}.get(t[0], false)
		if yes: var d: float = Vector2(o.x, o.y).distance_to(me.p); if d < bd: bd = d; b = Vector2(o.x, o.y)
	return b
func q_is(q: Array, kind: String, pm: int) -> bool: # is this what that step asks for, and are we standing where it asks it
	var st := step_of(q); if st.is_empty() or st[0] != kind: return false
	if kind == "end": return true
	if kind == "go": return int(st[1]) == pm
	return L.area == int(q[0]) and int(q[2]) == L.tier and (kind != "event" or int(st[1]) == pm)
var qlast := []; var qhelp := {}
func qdone(kind: String, pm := -1) -> void: # something was done. It counts for the leader's quest, and for yours if yours asks the same
	if attract or L == null: return
	var o := own_q(); var mine := q_is(o, kind, pm)
	if mine: qstep(kind)
	if net == null or net.mates.is_empty(): return
	if not led():
		if mine: net.send({"k": "qd", "q": o, "kd": kind})
	elif q_is(party_q(), kind, pm): net.send({"k": "qt", "q": party_q(), "kd": kind, "pm": pm})
func qheard(d: Dictionary, f: int) -> void:
	var q := safe_q(d.get("q")); var kind := str(d.get("kd", ""))
	if d.k == "qt": # a friend did it for me
		if not led() and q == own_q(): qdone(kind, int(d.get("pm", -1)))
		return
	if f != net.leader() or not D.QXP.has(kind): return
	if q == own_q() and step_of(q).size() and step_of(q)[0] == kind: qstep(kind); return
	if q == qlast or qhelp.has(q) or kind in ["talk", "go", "end"]: return # we did it together a moment ago
	qhelp[q] = 1; var lv := int(H.l); var g := qgold(lv, kind); P.d.gold += g; drop(owed(lv, 1), me.p); banner.emit("You helped %s" % net.mates[f].n, "+%s gold and a piece of gear" % D.num(g), Color("f0c860")); sfx("quest", -2)
	if P.gain_xp(H, D.need(lv) * float(D.QXP[kind]) * 0.5) > 0: levelup()
func qgold(lv: int, kind: String) -> int: return int((40 + 30 * lv) * pow(1.045, lv) * (0.3 if kind in ["talk", "go"] else 1.0))
func qstep(kind: String) -> void: # one more step along your own road
	var q := step_of(own_q()); qlast = own_q(); var a := int(H.area); H["q"] = int(H.get("q", 0)) + 1; var lv := maxi(L.lv_at(me.p), int(H.l) if capl > 0 else 0); P.d.gold += qgold(lv, kind)
	if kind == "boss": H.open = maxi(int(H.open), mini(a + 2, 4))
	if kind in ["reach", "slay", "hollow", "event", "boss2"]: drop(owed(lv + 1, prize(0.02, 0.5) if kind in ["slay", "boss2"] else 1), me.p); banner.emit(q[3], q[4], Color("f0c860")); sfx("quest", 1); fx(8, 7, me.p, 240, 120, 1.8, 0, 1.0, 0); fx(4, 7, me.p, 80, 260, 0.9, 0, 1.1, 0)
	if kind == "go": H.area = int(q[1]); H["q"] = 0; H.open = maxi(int(H.open), int(q[1]) + 1)
	if P.gain_xp(H, D.need(int(H.l)) * float(D.QXP[kind]) * float(D.QUP[clampi(a, 0, 3)])) > 0: levelup()
	if net: net.hi_t = 0.0
	quest_step.emit(); P.save(); var n := step_of(own_q())
	if n.size() and n[0] == "boss" and H.has("bd%d_%d" % [int(H.area), int(H.tier)]): qstep("boss") # you have been there already
	if n.size() and n[0] == "boss2" and H.has("rg_%d" % int(H.tier)): qstep("boss2")
signal quest_step
# ------------------------------------------------------------ helping someone weaker: you fight at their size
var capl := 0
func cap_now() -> int: # the level you are held to, or 0
	if net == null or net.mates.is_empty() or L == null: return 0
	var lo := int(H.l)
	for k in net.mates: lo = mini(lo, int(net.mates[k].get("l", lo)))
	var c := maxi(L.lvl_hi(), lo) + 1; return c if c < int(H.l) else 0
func resize_me() -> void:
	var c := cap_now(); if c == capl: return
	var k: float = me.hp / maxf(S.maxhp, 1.0) if me.has("hp") else 1.0; capl = c; refresh(); if me.has("hp"): me.hp = k * S.maxhp
	if c > 0: banner.emit("Fighting at level %d" % c, "You are helping a friend. Loot still fits your own level", Color("9fd0ff"))
var hides := {}; var ghosted := {}; var qmiss := 0.0; var qreach := 0.0; var camlean := Vector2.ZERO
func qwatch(dt: float) -> void:
	qreach -= dt; if qreach > 0.0 or attract: return
	qreach = 0.3; resize_me(); if me.hp <= 0.0: return
	if L.kind == "over" and L.qgiant != Vector2.ZERO and L.qgiant.distance_to(me.p) < 5.5: qdone("reach")
	if L.kind == "over": qdone("go", L.area)
	var qm: Array = quest() # what the quest asks for must be there to be done, even if you did them all before anyone asked
	if host() and L.kind == "over" and L.area == qarea() and qm.size() and qm[0] == "event" and happ.is_empty() and qat() == Vector2.INF:
		qmiss += 0.3
		if qmiss > 6.0:
			qmiss = 0.0
			for i in L.objs.size(): if L.objs[i].k == "ev" and int(L.objs[i].e) == int(qm[1]): ev("again", {"i": i}); break
	else: qmiss = 0.0
	if L.deep > 0: qdone("end")
	for q in L.marks:
		if D.FLOOR.has(int(q[2])) and not bosses_alive.values().any(func(b): return b.awake) and not (H.get("fl", {}) as Dictionary).has(str(int(q[2]))) and Vector2(q[0], q[1]).distance_to(me.p) < 5.5: var fl_: Dictionary = H.get("fl", {}); fl_[str(int(q[2]))] = 1; H["fl"] = fl_; feed.emit(D.FLOOR[int(q[2])], Color("e8d090")); break
func tasks(what: String, e: Dictionary) -> void:
	if what == "kill" and e.get("qs", false): qdone("slay")
	if what == "hollow": qdone("hollow")
	if what == "event": qdone("event", int(e.get("e", -1)))
	var a := str(L.area); if not H.tasks.has(a): H.tasks[a] = {}
	var tk: Dictionary = H.tasks[a]; var df: Array = D.TASKS[L.area]
	for i in df.size():
		var k := str(i)
		if not tk.has(k) or tk[k] < 0 or tk[k] >= df[i][2]: continue
		var t: Array = df[i]; var hit := false
		match t[0]:
			"kill": hit = what == "kill" and e.b < 0 and e.t == t[1]
			"elite": hit = what == "kill" and e.el != ""
			"zone": hit = what == "kill" and L.kind == "over" and e.z == t[1]
			"item": hit = what == "kill" and e.b < 0 and e.t == t[1] and R.randf() < 0.6
			"bounty": hit = what == "kill" and e.bo
			"chest", "shrine", "event", "hollow", "pot", "dodge", "pillar", "quick": hit = what == t[0]
			"ev": hit = what == "event" and int(e.get("e", -1)) == int(t[1])
			"burst", "streak": hit = what == t[0] and int(e.n) == int(t[1])
			"sober":
				hit = what == "kill" and e.el != ""
				if what == "drink" and int(tk[k]) > 0: tk[k] = 0; feed.emit("You drank. The count starts again", Color("d0a080"))
		if hit:
			tk[k] += 1; task_step.emit(i)
			if tk[k] >= t[2]:
				var g := int((60 + 40 * L.lvl_hi()) * pow(1.045, L.lvl_hi())); P.d.gold += g; drop(owed(L.lvl_hi(), prize(0.010, 0.28)), me.p); if tracked() == k: H["trk"] = "main" if int(H.get("trkm", 1)) else ""
				banner.emit("Task finished", "%s.  +%s gold" % [P.task_text(t), D.num(g)], Color("e0c080")); sfx("quest"); fx(8, 7, me.p, 200, 100, 1.6, 0, 1.0, 0, 0)
				if P.gain_xp(H, D.need(int(H.l)) * 0.18) > 0: levelup() # tasks are for gold and gear. the main road is what makes you strong
func boss_down(_e: Dictionary) -> void:
	if L.kind != "dun": return
	L.set_meta("quiet", 1)
	if L.deep > 0:
		var best: bool = L.deep > int(H.get("ab", 0)); H["ab"] = maxi(int(H.get("ab", 0)), L.deep); H["dseed"] = R.randi() % 100000
		banner.emit("Depth %d is quiet" % L.deep, ("%s is open to you now." % L.under(L.deep + 1)) if best else "The way down is open.", Color("b890e8")); sfx("quest"); if snd: snd.music("hub")
		var g := int((60 + 40 * L.lvl) * pow(1.045, L.lvl) * 1.6); P.d.gold += g; say(me.p, "+%s gold" % D.num(g), Color("f0c860"), 1); drop(P.roll(L.lvl, prize(0.02 + minf(0.0012 * L.mods.size() * L.deep, 0.10), 0.45), H.cls), L.boss_at)
		L.objs.append({"k": "deeper", "x": L.boss_at.x - 2.4, "y": L.boss_at.y + 2.4, "n": "gate"}); L.objs.append({"k": "exit", "x": L.boss_at.x + 2.6, "y": L.boss_at.y + 3.0, "n": "gate"}); P.save(); return
	var main: bool = L.def.boss != 3
	if main:
		if L.area <= int(H.area) and L.tier == int(H.tier): H["bd%d_%d" % [L.area, L.tier]] = 1; H.open = maxi(int(H.open), mini(L.area + 2, 4)) # a friend's story does not skip yours ahead
		qdone("boss")
		if L.area == 0 and L.tier == 0 and not H.has("taste") and not H.has("ab"): taste(Vector2(_e.x, _e.y))
	elif L.tier == int(H.tier): H["rg_%d" % L.tier] = 1; qdone("boss2")
	var fell := Vector2(_e.x, _e.y); var out_ := L.boss_at + Vector2(0, 3) # the way out opens beside him, not on top of him, and clear of your right thumb
	for a in 16: var q := fell + Vector2(-1, 1).normalized().rotated((a / 2 + a % 2) * 0.39 * (1 if a % 2 else -1)) * 4.2; if L.clear(q, 0.7): out_ = q; break
	banner.emit("%s falls" % (D.BOSSES[L.def.boss].n as String).get_slice(",", 0), "Take what is yours. The way out is open.", Color("f0c860")); L.objs.append({"k": "exit", "x": out_.x, "y": out_.y, "n": "gate"}); P.save(); sfx("quest"); if snd: snd.music("hub")
# ------------------------------------------------------------ packs
func rules(dt: float) -> void: # what Helgrind asks of you tonight
	if L.deep == 0 or me.hp <= 0.0: return
	if L.mods.has("frost"): breath -= dt; if breath <= 0.0: breath = R.randf_range(3.6, 5.4); tele(me.p, 1.5, 1.15, D.dm_at(L.lvl) * 1.5, 3)
var breath := 5.0
var happ := {}
func happen(i: int) -> void: # something you started, and now you see it through
	var o: Dictionary = L.objs[i]; if o.has("gone") or happ.size(): return
	var p := Vector2(o.x, o.y); var h: Array = D.HAPPEN[int(o.e)]; o["gone"] = 1; happ = {"e": int(o.e), "p": p, "c": 0.0, "len": [30.0, 24.0, 999.0, 0.0][int(o.e)], "w": 0, "k": 0, "need": 14, "out": 0.0, "i": i, "id": 0}
	banner.emit(h[0], h[1], D.ECOL[h[3]].lightened(0.35)); sfx("roar" if o.e == 2 else "holy", -3); sfx("quest", -6); add_shake(6); ring(p, 420, 6.0); fx(8, h[3], p, 260, 130, 1.6, 0, 1.1, 0); fx(4, h[3], p, 70, 260, 0.8, 0, 1.2, 0); buzz(35)
	if o.e == 2 and host(): var m := spawn(L.def.mobs.filter(func(t): return t in [0, 1, 4, 6, 2])[0] if L.def.mobs.any(func(t): return t in [0, 1, 4, 6, 2]) else 0, p + Vector2(1.0, 1.0), L.lv_at(p) + 2, ["swift", "storm", "brute", "leech"][R.randi() % 4]); m.mhp *= 4.2; m.hp = m.mhp; m.dm *= 1.15; m.nm = "%s, who was" % named(); m.pack = {}; m.orig = false; m.awake = true; happ.id = m.id; ev("duel", {"id": m.id})
func happening(dt: float) -> void:
	if happ.is_empty(): return
	var h: Dictionary = happ; h.c += dt; var p: Vector2 = h.p; var lv := L.lv_at(p); var away: float = me.p.distance_to(p)
	match int(h.e):
		0, 1:
			var every := 6.5 if h.e == 0 else 5.0
			if h.w < (5 if h.e == 0 else 4) and h.c > 0.8 + h.w * every:
				h.w += 1
				if host():
					var a := R.randf() * TAU
					for g in 2: later.append([g * 0.35, func(): burst_in(p + Vector2.from_angle(a + g * 2.6) * 5.6, lv, 3 + int(lv >= 12) + int(lv >= 24))])
				sfx("growl", -4, p); add_shake(3)
			if h.e == 0:
				h.out = h.out + dt if away > 6.2 or me.hp <= 0.0 else maxf(0.0, h.out - dt)
				if h.out > 5.0: lose_("The stone falls silent")
				elif h.c >= h.len: win_(1.0)
			else:
				if h.k >= h.need: win_(1.5)
				elif h.c >= h.len: win_(0.4 + 0.6 * h.k / float(h.need)) if h.k >= 5 else lose_("The curse closes over it")
		2:
			if h.id != 0 and not mobs.has(h.id) and h.c > 1.0: win_(1.6)
			elif me.hp <= 0.0 and alone() or away > 24.0: mobs.erase(h.id); lose_("He lies down again")
func burst_in(p: Vector2, lv: int, n: int) -> void: # up out of the ground
	var ms: Array = L.def.mobs
	for i in n: var q := p + Vector2.from_angle(i * 2.4) * (0.4 + i * 0.35); if L.clear(q, 0.35): var m := spawn(ms[R.randi() % ms.size()] if R.randf() < 0.6 else 0, q, lv); m.pack = {}; m.orig = false; m.awake = true; m.hp *= 0.8; m.mhp = m.hp; ev("fx", {"k": 4, "el": 5, "x": q.x, "y": q.y, "w": 44, "h": 110, "d": 0.5})
func lose_(why: String) -> void: L.objs[happ.i].erase("gone"); feed.emit(why, Color("d0a080")); sfx("denied", -2); happ = {}
func win_(much: float) -> void:
	var p: Vector2 = happ.p; var h: Array = D.HAPPEN[int(happ.e)]; happ = {}; won_at(p, much, h[0])
func won_at(p: Vector2, much: float, what: String) -> void:
	banner.emit("You held" if what == "The singing stone" else "It is done", "%s pays what it owes" % what if what != "Pedlar under attack" else "\"Take it. Take all of it. I am going home.\"", Color("f0c860")); sfx("quest"); sfx("level", -6); fx(8, 7, p, 260, 130, 2.0, 0, 1.2, 0); fx(4, 7, p, 90, 280, 0.9, 0, 1.2, 0); add_shake(5)
	var lv := L.lv_at(p); spill(p, 2 + roundi(much * 3.0)); for i in 3: later.append([0.1 + i * 0.12, func(): gold(p, 12 + 6 * lv)])
	drop(owed(lv + 1, prize(0.010 * much, 0.24 * much)), p); if much >= 1.0: drop(P.roll(lv + 1, 1, H.cls), p)
	tasks("event", {"e": D.HAPPEN.find(D.HAPPEN.filter(func(q): return q[0] == what)[0])}); if P.gain_xp(H, D.need(int(H.l)) * 0.10 * much) > 0: levelup()
var took_: Array = []; var hoard_t := 0.0
var blood_ := {}; var blood_t := 0.0
func horn_over() -> void: # the horn can hold no more. all of it comes back out at once
	var g := D.god_of(maxi(L.deep, 1)); var p: Vector2 = me.p; var c: Color = D.GODS[g][1]; var el := int(D.GODS[g][2]); hoard_t = 4.0
	banner.emit("The horn runs over", "%s's blood, and more than you can hold" % D.GODS[g][0], c); sfx("level", -2); fx(8, el, p, 260, 130, 1.8, 0, 1.2, 0); fx(4, el, p, 100, 280, 0.9, 0, 1.2, 0); sparks(p, el, 40, 4.0); add_shake(6); buzz(60); godfall(p + Vector2(0.4, 0.4), 14)
# ------------------------------------------------------------ what the gods do with you
var tyr_n := 0; var njord_t := 0.0; var baldr_t := 0.0; var fren := 0; var fren_t := 0.0; var gsay := {}
func gname(g: int, t: String) -> void: # say whose doing it was, but do not shout
	if T - float(gsay.get(g, -9.0)) > 5.0: gsay[g] = T; say(me.p, t, D.GODS[g][1], 0, -30.0)
func gburn(p: Vector2, n: int) -> void:
	if zones.filter(func(z): return z.get("god", false)).size() > 7: return
	zones.append({"p": p, "r": 1.25 + 0.15 * n, "t": 0.0, "dur": 2.6, "m": 0.28 + 0.10 * n, "el": 2, "k": "fire", "mine": true, "tk": 0.0, "rate": 0.4, "slow": 0.0, "poison": 0.0, "pull": false, "follow": -1, "s": R.randf(), "god": true}); fx(3, 2, p, 90, 90, 0.4, R.randf(), 0.9, 8)
func gboom(p: Vector2, n: int) -> void: # a soul leaving in a hurry
	boom(p, 1.7 + 0.2 * n, 0.7 + 0.25 * n, 5, 0.9, {"proc": 1, "nocrit": 1}); fx(3, 5, p, 140, 140, 0.5, R.randf(), 1.2, 14); fx(2, 5, p, 150, 75, 0.4, 0, 1.0, 0); sfx("soul", -7, p)
	if S.bond.has(3): gburn(p, S.gods[1])
	if S.bond.has(4): me.hp = minf(S.maxhp, me.hp + S.maxhp * 0.012) if me.hp > 0.0 else 0.0
	if S.bond.has(5): fren = mini(12, fren + 1); fren_t = 5.0
func gbolt(m: Mob) -> void:
	if not mobs.has(m.id): return
	var ice: bool = m.frz > 0.0; skybolt(m.p, 4); strike(m, 0.9 + 0.35 * S.gods[3], 4, me.p, {"proc": 1, "nocrit": 1})
	if S.bond.has(10): # it follows the poison home
		var k := 0
		for q in mobs.values(): if q != m and q.poi > 0.0 and q.p.distance_to(m.p) < 6.0 and k < 4: k += 1; bolt(m.p, q.p, 4, 0.05 * k); strike(q, 0.7 + 0.2 * S.gods[3], 4, m.p, {"proc": 1, "nocrit": 1})
	if S.bond.has(1) and ice: gname(3, "Shatterbolt"); for k in 8: shoot(m.p, Vector2.from_angle(k * TAU / 8.0 + 0.2) * 11.0, {"k": "shard", "el": 3, "m": 0.8, "pierce": 1, "mine": true, "life": 0.45, "proc": 1})
func god_hit(m: Mob) -> void:
	var g: Array = S.gods
	if g[0] > 0:
		tyr_n += 1; var need: int = maxi(3, 9 - 2 * g[0]); if S.bond.has(9): need = maxi(2, need - fren / 3)
		if tyr_n >= need: tyr_n = 0; strike(m, 2.0, 0, me.p, {"proc": 1, "kb": 1.4}); fx(5, 7, m.p, 96, 48, 0.32, 0, 0.9, 6); add_shake(3); sfx("heavy", -5, m.p); if S.bond.has(8): gbolt(m)
	if g[3] > 0 and R.randf() < 0.06 + 0.04 * g[3]: gbolt(m)
	if g[1] > 0 and R.randf() < 0.06 + 0.03 * g[1]:
		if S.bond.has(2) and m.poi > 0.0: gname(1, "Wildfire"); boom(m.p, 1.9, 0.9 + 0.2 * g[1], 2, 1.0, {"proc": 1, "nocrit": 1}); fx(3, 2, m.p, 150, 150, 0.5, R.randf(), 1.2, 12); sfx("boom", -8, m.p)
		else: gburn(m.p, g[1])
	if g[2] > 0 and R.randf() < 0.05 + 0.03 * g[2]: strike(m, 0.1, 3, me.p, {"proc": 1, "nocrit": 1, "freeze": 0.7 + 0.15 * g[2], "slow": 2.0}); fx(3, 3, m.p, 70, 70, 0.4, R.randf(), 1.0, 14)
	if g[5] > 0 and R.randf() < 0.45: strike(m, 0.04, 6, me.p, {"proc": 1, "nocrit": 1, "poison": 0.35 * g[5], "pile": 1})
func god_kill(p: Vector2) -> void:
	var g: Array = S.gods
	if g[7] > 0: fren = mini(12, fren + 1); fren_t = 4.0 + g[7]
	if g[9] > 0 and me.hp > 0.0: me.hp = minf(S.maxhp, me.hp + S.maxhp * 0.008 * g[9])
	if g[4] > 0 and R.randf() < 0.18 + 0.12 * g[4]: later.append([0.09, func(): gboom(p, g[4])])
	if S.bond.has(11) and R.randf() < 0.10 and pets.size() < 5: gname(6, "Valhalla"); add_pet("ghost", 7, 9.0, 0.7, true, p)
func god_cast(s: String, rk: int, tp: Vector2) -> void:
	var g: Array = S.gods
	if S.bond.has(12): gburn(tp, g[1])
	if g[8] > 0 and R.randf() < 0.07 + 0.05 * g[8]:
		me.cds[s] = 0.15; gname(8, "Again"); sfx("evade", -5); fx(15, 6, me.p, 90, 45, 0.6, 0, 1.0, 0)
		if S.bond.has(6): later.append([0.28, func(): if me.hp > 0.0: cast_at(s, rk, me.p, tp, aff(s))])
		if S.bond.has(13): fren = mini(12, fren + 4); fren_t = 5.0
func god_time(dt: float) -> void:
	if not S.has("gods"): return
	if S.heir >= 0 and R.randf() < dt * 26.0: part(me.p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.2, 0.7), Vector2.ZERO, R.randf_range(2, 20), R.randf_range(34, 80), R.randf_range(0.6, 1.1), D.GODS[S.heir][1], 2 if R.randf() < 0.7 else 3)
	fren_t -= dt; baldr_t = maxf(0.0, baldr_t - dt); njord_t -= dt; if fren_t <= 0.0: fren = 0
	blood_t -= dt; if blood_t <= 0.0 and blood_.size():
		var bl_ := blood_; blood_ = {}
		for g_ in bl_: feed.emit("+%d  %s's blood" % [bl_[g_], D.GODS[g_][0]], (D.GODS[g_][1] as Color).lightened(0.15))
	if S.gods[10] > 0 and njord_t <= 0.0 and me.hp > 0.0 and thick3 > 0:
		njord_t = maxf(3.5, 9.0 - 1.4 * S.gods[10]); fx(2, 3, me.p, 420, 210, 0.7, 0, 1.3, 0); fx(15, 3, me.p, 300, 150, 0.7, 0, 1.2, 0); ring(me.p, 260, 6.0); sfx("ice", -6); add_shake(3); var hitm: Array = mobs.values().filter(func(q): return q.p.distance_to(me.p) < 4.2)
		for q in hitm: strike(q, 0.5 + 0.2 * S.gods[10], 3, me.p, {"proc": 1, "nocrit": 1, "kb": 3.0, "slow": 2.0, "freeze": 1.1 if S.bond.has(7) else 0.0})
		if S.bond.has(0): gname(3, "Storm Surge"); for q in hitm.slice(0, 6): later.append([R.randf() * 0.3, func(): gbolt(q)])
func god_save() -> bool: # not yet
	if S.gods[11] <= 0 or baldr_t > 0.0: return false
	baldr_t = maxf(30.0, 100.0 - 18.0 * S.gods[11]); me.hp = S.maxhp * 0.4; me.inv = 2.2; slowmo = 0.8; banner.emit("Baldr says no", "Not yet", D.GODS[11][1]); sfx("holy", 2); sfx("level", -4); fx(4, 7, me.p, 170, 420, 1.2, 0, 1.6, 0); fx(2, 7, me.p, 460, 230, 0.9, 0, 1.3, 0); flare(me.p, 420, 7, 2.6); add_shake(9); buzz(90)
	if S.bond.has(14): boom(me.p, 5.0, 4.0, 5, 3.0, {"proc": 1}); fx(3, 5, me.p, 380, 380, 0.7, 0, 1.4, 20); sfx("bigkill")
	return true
func meet_bonds() -> void: # two of them have recognised each other
	if attract or not S.has("bond"): return
	if S.heir >= 0 and int(H.get("heir", -1)) != S.heir: H["heir"] = S.heir; var gd: Array = D.GODS[S.heir]; banner.emit("Heir of %s" % gd[0], "There is a god again", gd[1]); sfx("drop4", 2); sfx("holy", 0); fx(4, int(gd[2]), me.p, 220, 460, 1.8, 0, 1.6, 0); fx(8, int(gd[2]), me.p, 380, 190, 2.8, 0, 1.3, 0); add_shake(10); buzz(140)
	if not P.d.has("bonds"): P.d["bonds"] = {}
	for i in S.bond:
		if P.d.bonds.has(str(i)): continue
		P.d.bonds[str(i)] = 1; var b: Array = D.BONDS[i]; var c: Color = (D.GODS[b[0]][1] as Color).lerp(D.GODS[b[1]][1], 0.5); banner.emit(b[2], b[3], c); sfx("drop4", 0); fx(8, int(D.GODS[b[0]][2]), me.p, 300, 150, 2.4, 0, 1.2, 0); fx(15, int(D.GODS[b[1]][2]), me.p, 200, 100, 1.6, 0, 1.2, 0); buzz(80)
const PORT := 0 # the way home is always open
func port_left() -> int: return clampi(int(H.get("pt", 0)) - int(Time.get_unix_time_from_system()), 0, PORT)
func in_camp() -> bool: return L.kind == "over" and me.p.distance_to(L.hub) < 12.5
func portal() -> bool: # a tear in the air beside you. a breath later you are home
	if paused or me.hp <= 0.0 or port_t >= 0.0: return false
	if in_camp(): feed.emit("You are already in camp", Color("f0c860")); sfx("denied", -4); return false
	if port_left() > 0: feed.emit("Portal ready in %d:%02d" % [port_left() / 60, port_left() % 60], Color("f0c860")); sfx("denied", -4); return false
	port_t = 0.0; gates.append({"p": beside(me.p, 1.3), "o": 0.0, "v": 2.6}); sfx("holy", -4); fx(15, 4, gates[-1].p, 90, 45, 1.0, 0, 1.0, 0); buzz(12); return true
func beside(p: Vector2, r: float) -> Vector2: # a free spot next to you, up the screen first so it never hides you
	for k in [r, r * 1.5, r * 0.7]: for a in 12: var q: Vector2 = p + Vector2(-1, -1).normalized().rotated((a + 1) / 2 * (0.52 if a % 2 else -0.52)) * k; if L.clear(q, 0.4): return q
	return p
func doorway(dt: float) -> void:
	for i in range(gates.size() - 1, -1, -1):
		var g: Dictionary = gates[i]; g.o = clampf(g.o + dt * g.v, 0.0, 1.0); if g.v < 0.0 and g.o <= 0.0: gates.remove_at(i)
		elif R.randf() < dt * 7.0: part(g.p + Vector2.from_angle(R.randf() * TAU) * 0.4, Vector2.ZERO, R.randf_range(6, 60), R.randf_range(8, 26), 0.8, D.ECOL[4], 2)
	if port_t < 0.0: return
	port_t += dt
	if me.hp <= 0.0:
		port_t = -1.0
		if gates.size(): gates[-1].v = -3.0
	elif port_t >= 0.9:
		port_t = -1.0; go_home()
func go_home() -> void:
	H["pt"] = int(Time.get_unix_time_from_system()) + PORT; var f := {"p": me.p, "lv": L, "loot": loot.duplicate()}
	if L.kind == "over": gates.clear(); jump_to(L.start); home_from = f
	else:
		for k in L.packs: # whoever is still standing will still be standing
			if not k.get("up", false): continue
			var n := 0; for m in mobs.values(): if m.pack == k and m.hp > 0.0: n += 1
			k["up"] = false; k["was"] = 0; k["n"] = 0; k["left"] = n; k.t = 0.0 if n else 1e9
		if ui: ui.m.port_home(f)
	var q := beside(me.p, 2.0); for r in 40: var c: Vector2 = me.p + Vector2.from_angle(r * 2.4) * (1.9 + r * 0.05); if L.clear(c, 0.5) and not L.objs.any(func(o): return Vector2(o.x, o.y).distance_to(c) < 1.9) and not L.props.any(func(o): return Vector2(o[0], o[1]).distance_to(c) < 1.0): q = c; break
	L.objs.append({"k": "back", "x": q.x, "y": q.y, "n": ""}); gates.append({"p": q, "o": 0.2, "v": 2.6}); P.save(); sfx("holy", -6)
func go_back() -> void: # the same tear, the other way, once
	if home_from.is_empty() or paused or me.hp <= 0.0: return
	var f := home_from; home_from = {}; L.objs = L.objs.filter(func(o): return o.k != "back"); near = null
	if f.lv == L: gates.clear(); jump_to(f.p)
	elif ui: ui.m.port_back(f); loot = f.loot
	me.inv = 2.0; gates.append({"p": beside(me.p, 1.3), "o": 1.0, "v": -1.4}); sfx("holy", -6)
func jump_to(p: Vector2) -> void: # inside one country nobody has to load anything
	me.p = p; me.mv = Vector2.ZERO; me.roll = 0.0; me.inv = maxf(me.inv, 1.0); camf = iso(p) - vs / 2.0; flow_c = Vector2i(-1, -1); near = null; for c in pets: c.p = p
	for a in [shots, teles]: a.clear()
func packs(dt: float) -> void:
	for k in L.packs:
		if k.t > 0.0: k.t -= dt; continue
		var c := Vector2(k.x, k.y); var d := c.distance_to(me.p)
		for id in others: d = minf(d, c.distance_to(others[id].p))
		if not k.get("up", false):
			if d < (19.0 if L.deep == 0 else 16.5) and (d > 11.0 or k.get("was", 0) == 0):
				if sh() and k.has("i"): shard.claim(k.i)
				else: raise(k, c, int(k.get("left", -1)))
		elif d > 40.0:
			if sh() and k.has("i"): shard.count(k.i, int(k.get("n", 0)), true)
			for id in mobs.keys(): if mobs[id].pack == k: mobs.erase(id)
			k.up = false; k.n = 0
	if L.kind == "over" and not L.has_meta("bnt"):
		for i in D.TASKS[L.area].size():
			var t: Array = D.TASKS[L.area][i]
			if t[0] == "bounty" and H.tasks.get(str(L.area), {}).get(str(i), -1) == 0 and L.bounty.distance_to(me.p) < 17: L.set_meta("bnt", 1); bounty_up(t)
func bounty_up(t: Array) -> void:
	var k := {"x": L.bounty.x, "y": L.bounty.y, "l": L.lv_at(L.bounty) + 1, "mobs": [0, 0, 0, 0, 1, 1], "elite": true, "zone": L.zone_at(L.bounty), "seed": 5, "t": 0.0}; raise(k, L.bounty)
	for id in mobs: var m: Mob = mobs[id]; if m.pack == k and m.el != "": m.bounty = true; m.nm = (t[3] as String).trim_prefix("Bounty: "); m.mhp *= 1.6; m.hp = m.mhp
func raise(k: Dictionary, c: Vector2, left := -1) -> void:
	k["up"] = true; k["was"] = 1; k["aw"] = false; var n := 0; var ek: Array = D.ELITE.keys(); var lead: String = ek[R.randi() % ek.size()] if k.elite else ""
	for i in k.mobs.size():
		if left >= 0 and n >= left: break
		var q := c
		for u in 14: q = c + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.2, 1.7 + sqrt(k.mobs.size()) * 1.12); if L.clear(q, 0.4) and not mobs.values().any(func(z): return z.p.distance_to(q) < 0.95): break
		if not L.clear(q, 0.35): continue
		var m := spawn(k.mobs[i], q, k.l, lead if i == 0 else ""); m.pack = k; n += 1; m.dir = R.randi() % 8; m.ft = R.randf() * 3.0
		if i == 0 and k.has("quest"): m.nm = D.QCHAMP[L.area]; m.mhp *= 1.7; m.hp = m.mhp; m.set_meta("quest", 1)
		elif i == 0 and lead != "": m.nm = named()
		elif k.elite: m.mhp *= 1.45; m.hp = m.mhp; m.dm *= 1.15; m.set_meta("guard", lead)
	if left < 0 and int(k.l) >= 2 and not attract and T - rat_t > 90.0 and R.randf() < 0.045: rat_t = T; var rp_ := c + Vector2.from_angle(R.randf() * TAU) * 3.2; if L.clear(rp_, 0.35): var rm := spawn(D.RAT, rp_, int(k.l)); rm.pack = {}; rm.orig = false
	k["n"] = n
	if n == 0: k.t = 60.0; k.up = false
var nbag: Array = []; var ebag: Array = []
func mix_(l: Array) -> Array:
	var o := l.duplicate()
	for i in range(o.size() - 1, 0, -1): var j := R.randi() % (i + 1); var x = o[i]; o[i] = o[j]; o[j] = x
	return o
func named() -> String: # every champion his own name until the bag is empty
	if nbag.is_empty(): nbag = mix_(D.ENAME)
	if ebag.is_empty(): ebag = mix_(D.EEPI)
	return "%s %s" % [nbag.pop_back(), ebag.pop_back()]
func spawn(t: int, p: Vector2, l: int, el := "", boss := -1) -> Mob:
	var m := Mob.new(); m.id = nid; nid += 1; m.t = t; m.boss = boss; m.p = p; m.net = p; m.home = p; m.l = l; m.el = el; var d := m.d(); m.mhp = D.hp_at(l) * d.hp * scale_hp() * (1.0 if el == "" else 5.0) * R.randf_range(0.9, 1.1); m.hp = m.mhp; m.dm = D.dm_at(l) * d.dm * scale_dm() * (1.0 if el == "" else 1.45); m.sp = d.sp * R.randf_range(0.9, 1.1); m.rad = d.rad; m.dir = R.randi() % 8; m.ft = R.randf() * 3; m.cd = R.randf_range(0.2, 1.2); m.born = T
	if boss >= 0: m.mhp *= (1.0 + maxf(0.0, l - 10.0) * 0.030) * (3.0 if L.deep > 0 else 1.0); m.hp = m.mhp # a king should take a while
	if L.deep > 0:
		m.dm *= 1.30 + 0.03 * mini(L.deep, 30) # you are a storm. so are they
		if L.mods.has("swift"): m.sp *= 1.25
		if L.mods.has("thick"): m.mhp *= 1.5; m.hp = m.mhp
		if L.mods.has("warded"): m.dm *= 1.15
	if boss < 0 and el == "": m.mhp *= D.mass(l); m.hp = m.mhp
	if el == "swift": m.sp *= 1.45
	if el == "brute": m.mhp *= 1.6; m.hp = m.mhp; m.dm *= 1.35
	mobs[m.id] = m; return m
func adopt() -> void: # the leader is gone. what they were keeping is mine to keep now
	if sh() or L == null: return
	for id in mobs:
		var m: Mob = mobs[id]; var d := m.d(); m.own = 0; m.net = m.p; nid = maxi(nid, id + 5000); m.rad = d.rad; m.dm = D.dm_at(m.l) * d.dm * scale_dm() * (1.45 if m.el != "" else 1.0) * (1.35 if m.el == "brute" else 1.0) * (1.30 + 0.03 * mini(L.deep, 30) if L.deep > 0 else 1.0); m.sp = d.sp * (1.45 if m.el == "swift" else 1.0)
		if m.boss >= 0: bosses_alive[id] = m
	for k in L.packs:
		var n := 0
		for m in mobs.values(): if m.pack == k: n += 1
		var left: int = k.mobs.size() - int(k.get("kl", 0)); k["n"] = n; k["up"] = n > 0
		if left <= 0: k.t = 1e9
		elif n == 0: k["left"] = left; k["was"] = 0
	feed.emit("The leader is gone. You carry the torch now.", Color("f0c860"))
func spawn_boss() -> void: var m := spawn(0, L.boss_at, L.lvl + 1, "", L.def.boss); m.nm = m.d().n; m.dir = 1; bosses_alive[m.id] = m
func wake(m: Mob) -> void: if m.pack.size() and not m.pack.get("aw", false): m.pack["aw"] = true; m.pack["awt"] = T; for id in mobs: if mobs[id].pack == m.pack: mobs[id].awake = true
func flowfield(dt: float) -> void:
	flow_t -= dt; var c := Vector2i(me.p)
	if flow_t > 0.0 or (c == flow_c and others.is_empty()): return
	flow_t = 0.24; flow_c = c; flow.fill(9999); var q: Array[int] = []; var w = L.W; var src := [c]
	for id in others: src.append(Vector2i(others[id].p))
	for s in src: var i: int = s.y * w + s.x; if i >= 0 and i < flow.size(): flow[i] = 0; q.append(i)
	var h := 0
	while h < q.size() and h < 1100:
		var i := q[h]; h += 1; var v := flow[i] + 1
		for o in [1, -1, w, -w]: var j: int = i + o; if j >= 0 and j < flow.size() and L.solid[j] == 0 and flow[j] > v: flow[j] = v; q.append(j)
func steer(m: Mob, tp: Vector2) -> Vector2:
	var to := tp - m.p; var i = int(m.p.y) * L.W + int(m.p.x)
	if to.length() < 2.2 or flow[i] > 9000 or sees(m.p, tp): return to.normalized()
	var b := flow[i]; var bv := to.normalized()
	for o in [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]:
		var x := int(m.p.x) + int(o[0]); var y := int(m.p.y) + int(o[1])
		if L.at(x, y) or (o[0] and o[1] and (L.at(x, int(m.p.y)) or L.at(int(m.p.x), y))): continue
		var f := flow[y * L.W + x]; if f < b: b = f; bv = (Vector2(x + 0.5, y + 0.5) - m.p).normalized()
	return bv
func think(m: Mob, dt: float, grid: Dictionary) -> void:
	m.ft += dt * (0.0 if m.frz > 0 else 0.55 if m.slow > 0 else 1.0); m.hit = maxf(0.0, m.hit - dt); m.stg = maxf(0.0, m.stg - dt); m.flin -= dt; m.frz = maxf(0.0, m.frz - dt); m.slow = maxf(0.0, m.slow - dt); m.ward = maxf(0.0, m.ward - dt)
	m.rv += (-m.rx * 560.0 - m.rv * 25.0) * dt; m.rx += m.rv * dt; m.shock = maxf(0.0, m.shock - dt); m.burn = maxf(0.0, m.burn - dt)
	if m.held > 0.0: m.held -= dt; m.z = lerpf(m.z, 26.0, 1.0 - exp(-dt * 26.0)); m.vz = 0.0
	elif m.z > 0.0 or m.vz > 0.0:
		m.z += m.vz * dt; m.vz -= 900.0 * dt
		if m.z <= 0.0:
			m.z = 0.0; dust(m.p, 3); m.rv.y += 90.0
			if m.vz < -230.0: m.vz *= -0.30
			else: m.vz = 0.0
	if not owns(m):
		m.seen += dt; if m.seen > 1.6: mobs.erase(m.id); return
		var o := m.p; m.p = m.p.lerp(m.net, 1.0 - exp(-dt * 11.0)); return
	if m.poi > 0.0:
		m.poi -= dt; m.poit -= dt
		if m.poit <= 0.0:
			m.poit = 0.5; m.hp -= m.poid * 0.5; m.lel = 6
			if m.p.distance_to(me.p) < 14: tally(m, m.poid * 0.5, false, 6); sparks(m.p, 6, 2, 1.0, 20)
			if m.hp <= 0.0: slay(m, 0.1, m.p - Vector2(0.1, 0), 0); return
	if m.lag > 0.0: m.lag -= dt; m.ft -= dt; return
	if m.kb.length_squared() > 0.02: m.p = L.slide(m.p, m.kb * dt, 0.25); m.kb *= exp(-dt * (9.0 if m.z <= 0.0 else 4.0))
	if m.z > 3.0 or m.held > 0.0: return
	if m.frz > 0.0: return
	var tp: Vector2 = me.p; var bd := 1e9 if me.hp <= 0 else m.p.distance_to(me.p); var tid := 0
	for id in others: var o: Dictionary = others[id]; var q: float = m.p.distance_to(o.p); if o.hp > 0 and q < bd: bd = q; tp = o.p; tid = id
	if bd > 1e8: m.awake = false; m.mv = false; return
	if m.boss >= 0: boss_think(m, dt, tp, bd, tid); return
	if m.t == D.RAT: rat(m, dt, tp, bd); return
	if not m.awake:
		if bd < 7.6 and (thick < 24 or bd < 4.2) and sees(m.p, tp): m.awake = true; wake(m); vox(m, "a", -11.0 if m.el == "" else -5.0); if m.el != "" and bd < 9: sfx("growl", -6.0, m.p)
		m.wt2 -= dt
		if bd < 11.5 and m.p.distance_to(m.home) < 3.0:
			if m.wt2 <= 0.0 or not m.has_meta("eye"):
				m.set_meta("eye", 1); m.wt2 = R.randf_range(0.5, 1.5); var tw: Vector2 = (tp - m.p).normalized(); var ro := R.randf()
				m.wan = tw.orthogonal() * (0.85 if m.id % 2 else -0.85) if ro < 0.5 else -tw * 0.5 if ro < 0.66 else Vector2.ZERO
				if ro > 0.93: vox(m, "a", -20.0)
			m.mv = m.wan != Vector2.ZERO; if m.mv: m.p = L.slide(m.p, m.wan * dt, m.rad * 0.6)
			m.dir = dirof(tp - m.p); if m.an != "w": m.an = "w"
			return
		if m.wt2 <= 0.0: m.wt2 = R.randf_range(1.5, 5.0); m.wan = Vector2.from_angle(R.randf() * TAU) * (0.5 if R.randf() < 0.5 else 0.0) if m.p.distance_to(m.home) < 2.5 else (m.home - m.p).normalized() * 0.6
		m.mv = m.wan != Vector2.ZERO; if m.mv: m.p = L.slide(m.p, m.wan * dt, m.rad * 0.6); m.dir = dirof(m.wan)
		if m.an != "w": m.an = "w"
		return
	if bd > 26.0 and m.boss >= 0 and L.deep == 0 and m.hp < m.mhp: m.hp = m.mhp; m.ph = 0; ev("whole", {"b": m.boss}) # nobody wears a king down one death at a time
	if bd > 26.0: m.awake = false; m.pack["aw"] = false; m.home = m.p; return
	var d: Dictionary = D.MOB[m.t]; m.cd -= dt
	if T > m.wt and m.el in ["ward", "ember", "plague", "frost"]:
		match m.el:
			"ward": m.wt = T + (3.5 if L.mods.has("warded") else 7.0); m.ward = 2.0 if m.hp < m.mhp else 0.0
			"ember": m.wt = T + 0.7; tele(m.p, 0.8, 1.1, m.dm * 0.5, 2)
			"plague": m.wt = T + 3.2; tele(tp, 1.5, 1.2, m.dm * 0.8, 6)
			"frost":
				m.wt = T + 3.2
				for k in 6: fire(m.p, Vector2.from_angle(k * TAU / 6 + T) * 4.0, m.dm * 0.6, 3, "orb")
	if m.an == "a":
		if d.st == "m": turn[tid] = int(turn.get(tid, 0)) + 1
		var dur: float = 0.62 if d.st != "h" else 0.95; m.mv = false
		if m.ft > dur * 0.5 and not m.fired:
			m.fired = true
			sfx({"m": "slash", "h": "swing", "a": "bow", "c": "ecast"}.get(d.st, "slash"), -16.0 if d.st == "m" else -12.0, m.p, 0.9 if d.st == "m" else 0.0)
			match d.st:
				"m": melee(m, tid, d.r + 0.35, 1.0)
				"h": tele(m.p + (tp - m.p).limit_length(1.6), 1.7, 0.28, m.dm, 0); add_shake(1.0)
				"a": var v := (tp - m.p).normalized(); fire(m.p + v * 0.4, v * 8.5, m.dm, 0, "arrow")
				"c":
					var v := (tp - m.p).normalized()
					for k in ([0.0] if m.el == "" else [-0.3, 0.0, 0.3]): fire(m.p + v * 0.4, v.rotated(k) * 5.2, m.dm, 2 if m.t == 3 else 5, "orb")
					if m.t == 3 and R.randf() < 0.45: necro(m)
		if m.ft > dur: m.an = "w"; m.ft = 0.0; m.cd = d.rate * R.randf_range(0.8, 1.2) * (0.7 if m.el == "swift" else 1.0)
		return
	if m.sk == 0.0: m.sk = R.randf_range(1.2, 5.0)
	m.sk -= dt
	if m.fl > 0.0: # courage comes in packs
		m.fl -= dt; var av := (m.p - tp).normalized().rotated(sin(T * 3.0 + m.id) * 0.5); m.p = L.slide(m.p, av * m.sp * 1.15 * dt, 0.3); m.dir = dirof(av); m.mv = true; return
	if m.sk <= 0.0 and m.l >= 4 and m.slow <= 0.0 and trick(m, tp, bd): return
	var gap := bd - 0.3; var los: bool = d.st in ["m", "h"] or sees(m.p, tp)
	if d.st == "m" and m.el == "" and m.cd <= 0.0 and gap <= d.r: # they take turns: two at first, and more of them the deeper you go
		if maxi(int(turn.get(tid, 0)), int(turn0.get(tid, 0))) >= (2 if m.l < 9 else 3 if m.l < 18 else 4 if m.l < 34 else 6 if L.deep < 6 else 8): m.cd = R.randf_range(0.24, 0.42)
		else: turn[tid] = int(turn.get(tid, 0)) + 1
	if gap <= d.r and los and m.cd <= 0.0: if R.randf() < 0.45: vox(m, "a", -13.0)
	if gap <= d.r and los and m.cd <= 0.0: m.an = "a"; m.ft = 0.0; m.fired = false; m.dir = dirof(tp - m.p); m.mv = false; return
	var v := Vector2.ZERO; var circ := false
	if gap > d.r * 0.85 or not los: v = steer(m, tp)
	elif d.st in ["a", "c"] and gap < 3.2: v = -(tp - m.p).normalized() * 0.7
	elif m.cd > 0.22 and m.slow <= 0.0: # round you, in a little, out a little, looking for the opening
		var tw := (tp - m.p).normalized(); var side := 1.0 if (int(T * 0.55 + m.id * 0.37) + m.id) % 2 else -1.0; v = tw.orthogonal() * side * 0.32 + tw * (0.28 * sin(T * 3.1 + m.id * 1.7) - (0.42 if gap < d.r * 0.8 else 0.0)); circ = true
	var push := Vector2.ZERO; var c := Vector2i(m.p)
	for y in range(-1, 2): for x in range(-1, 2):
		for o in grid.get(Vector2i(c.x + x, c.y + y), []):
			if o == m: continue
			var q: Vector2 = m.p - o.p; var mn: float = (m.rad + o.rad) * 0.95; var ln := q.length()
			if ln < mn: push += (q / maxf(ln, 0.05)) * (1.0 - ln / mn)
	var sp: float = m.sp * (0.5 if m.slow > 0 else 1.0); var mv := v * sp + push * 3.2; m.mv = v.length() > 0.1
	if mv.length() > 0.05:
		m.p = L.slide(m.p, mv * dt, minf(m.rad * 0.7, 0.42))
		if m.mv:
			m.dir = dirof(tp - m.p) if circ else dirof(v)
	else: m.dir = dirof(tp - m.p)
# The further you go, the wilder it gets. One big thing in the air at a time near you, and more often the deeper you are.
var bigt := 0.0; var packs_off := false
func puddle(p: Vector2, r: float, wait: float, m: Mob, el: int, d := 4.0) -> void: # a warning, a burst, and then the ground itself
	tele(p, r, wait, m.dm * 0.8, el); var v := m.dm * (0.30 if m.boss < 0 else 0.14); later.append([wait, func(): mire(p, r, d, v, el)])
func bossrain(q: Vector2, k: int, rage: bool, m: Mob, el: int) -> void:
	if rage and k % 3 == 0: puddle(q, 1.35, 1.0, m, el, 3.0)
	else: tele(q, 1.55, 1.0, m.dm * 1.2, el)
func burst(p: Vector2, n: int, sp: float, dm: float, el: int, k: String, gap := -9.0, o := {}) -> void:
	for i in n: var a := i * TAU / n; if absf(angle_difference(a, gap)) > 0.42: fire(p, Vector2.from_angle(a) * sp, dm, el, k, o)
func wild(m: Mob, tp: Vector2, bd: float, to: Vector2) -> bool:
	var l := m.l; var id := m.id; var dm := m.dm; var pk := R.randf(); var side := to.orthogonal(); var here := func() -> bool: return mobs.has(id) and mobs[id].hp > 0.0
	match m.t:
		0: # it hits the ground, and the ground carries it to you
			if l < 13 or bd < 2.0 or bd > 7.5: return false
			for j in (1 if l < 24 else 3): lane(m.p, to.rotated((j - (0 if l < 24 else 1)) * 0.46), 7.6, 0.55, 0.85, dm * 1.1, 0)
			vox(m, "a", -6.0)
		1:
			if l < 10 or bd < 3.0: return false
			if l >= 27 and pk < 0.35: # straight up. count to one
				for k in 8: var q := tp + (Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.8, 3.6) if k else Vector2.ZERO); later.append([0.25 + k * 0.10, func(): tele(q, 0.85, 0.85, dm, 0)])
			elif l >= 18 and pk < 0.75: # from one side to the other
				var s := 1.0 if R.randf() < 0.5 else -1.0; for k in 11: later.append([0.34 + k * 0.075, func(): if here.call(): fire(m.p + to * 0.4, to.rotated((k - 5) * 0.15 * s) * 7.6, dm * 0.7, 0, "arrow"); if k % 3 == 0: sfx("bow", -10.0, m.p)])
			else: later.append([0.36, func(): if here.call(): sfx("bow", -7.0, m.p); for k in range(-2, 3): fire(m.p + to * 0.4, to.rotated(k * 0.19) * 7.4, dm * 0.75, 0, "arrow")])
		2: # breath you can see
			if l < 18 or bd < 2.4 or bd > 7.0: return false
			later.append([0.30, func(): if here.call(): sfx("ice", -8.0, m.p); for k in range(-3, 4): fire(m.p + to * 0.5, to.rotated(k * 0.20) * (5.4 + 0.5 * absf(k)), dm * 0.6, 3, "shard")])
			vox(m, "a", -8.0)
		3: # fire in the air, fire on the ground
			if l < 5: return false
			var el := 2 if L.area != 2 else 3
			if l >= 22 and pk < 0.30: # a wall of it, with a way round either end
				for k in range(-2, 3): puddle(tp + side * k * 1.5, 0.95, 0.95 + absf(k) * 0.08, m, el, 4.5)
			elif l >= 13 and pk < 0.65: # it turns, and so should you
				var arms := 3 if l < 26 else 4; var s := 1.0 if R.randf() < 0.5 else -1.0; var n := 8 if l < 30 else 12
				for k in n: later.append([0.35 + k * 0.13, func(): if here.call(): for a in arms: fire(m.p, to.rotated(a * TAU / arms + k * 0.30 * s) * 3.7, dm * 0.6, el, "orb"); if k % 2 == 0: sfx("ecast", -14.0, m.p)])
				m.cd = 0.4 + n * 0.13
			else:
				puddle(tp, 1.45, 0.95, m, el); if l >= 16: puddle(tp + Vector2.from_angle(R.randf() * TAU) * 2.7, 1.2, 1.25, m, el)
			sfx("ecast", -6.0, m.p)
		4: # whatever is lying about, and then what was holding it up
			if bd < 3.0 or bd > 10.0: return false
			if l >= 11 and pk < 0.5: # this one rolls
				var n := 1 if l < 25 else 3; later.append([0.42, func(): if here.call(): sfx("boom", -7.0, m.p); add_shake(2.0); for k in n: fire(m.p + to * 0.7, to.rotated((k - (n - 1) / 2.0) * 0.40) * 5.6, dm * 0.95, 0, "rock", {"big": 0.8, "life": 2.8, "ac": 1.2})])
			else:
				var many := 1 if l < 20 else 2 if l < 32 else 3
				for j in many: var q := tp + (Vector2.ZERO if j == 0 else Vector2.from_angle(R.randf() * TAU) * R.randf_range(1.6, 3.0)); tele(q, 1.5, 0.95 + j * 0.30, dm, 0); later.append([0.36 + j * 0.30, func(): if here.call(): hurl(m.p, q, 0.59)]); later.append([0.95 + j * 0.30, func(): burst(q, 6 if l < 15 else 9, 4.4, dm * 0.45, 0, "stone", R.randf() * TAU, {"life": 1.1})])
			vox(m, "a", -6.0)
		5:
			if l < 9 or bd < 2.2 or bd > 8.0: return false
			if l >= 19 and pk < 0.5: later.append([0.26, func(): if here.call(): sfx("venom", -8.0, m.p); for k in range(-2, 3): fire(m.p + to * 0.4, to.rotated(k * 0.26) * 5.6, dm * 0.5, 6, "web")])
			else: for j in (1 if l < 24 else 3): puddle(tp + (Vector2.ZERO if j == 0 else side * (j * 2 - 3) * 2.3), 1.25, 0.85 + j * 0.12, m, 6, 4.5)
		6: # two blades that go wide and come back together where you were standing
			if l < 10 or bd < 2.5 or bd > 9.0: return false
			if l >= 21 and pk < 0.45: # a ring with one door in it
				var g := (m.p - tp).angle() + PI + R.randf_range(-0.9, 0.9); later.append([0.40, func(): if here.call(): burst(m.p, 18, 3.9, dm * 0.65, 3, "orb", g); sfx("ice", -4.0, m.p)])
				if l >= 32: later.append([0.95, func(): if here.call(): burst(m.p, 18, 3.9, dm * 0.65, 3, "orb", g + 0.9); sfx("ice", -4.0, m.p)])
			else: later.append([0.30, func(): if here.call(): sfx("hghost", -7.0, m.p); for k in ([-1, 1] if l < 20 else [-1.5, -0.8, 0.8, 1.5]): fire(m.p, to.rotated(0.85 * k) * 5.4, dm * 0.8, 3, "scythe", {"cv": -1.75 * signf(k) * (1.0 if absf(k) != 0.8 else 0.75), "life": 2.2})])
		7: # small, and it has found the lamp oil
			if l < 7 or bd < 2.0 or bd > 7.5: return false
			for j in (1 if l < 18 else 2 if l < 30 else 3):
				var q := tp + (Vector2.ZERO if j == 0 else Vector2.from_angle(R.randf() * TAU) * R.randf_range(1.2, 2.6)); tele(q, 1.1, 0.95 + j * 0.22, dm * 1.3, 2); later.append([0.26 + j * 0.22, func(): if here.call(): hurl(m.p, q, 0.69, "bomb")])
				if l >= 14: var v := dm * 0.35; later.append([0.96 + j * 0.22, func(): mire(q, 0.95, 2.6, v, 2)])
		_: return false
	m.an = "a"; m.ft = 0.0; m.fired = true; m.mv = false; m.dir = dirof(to); m.cd = maxf(m.cd, 1.3); return true
func trick(m: Mob, tp: Vector2, bd: float) -> bool: # every kin has one thing the others do not
	m.sk = 0.4; if not sees(m.p, tp): return false
	var to := (tp - m.p).normalized(); var id := m.id
	if T > bigt and R.randf() < clampf(0.40 + m.l * 0.012, 0.0, 0.85) and wild(m, tp, bd, to): bigt = T + lerpf(3.0, 1.0, clampf((m.l - 6) / 32.0, 0.0, 1.0)) * (0.8 if m.el != "" else 1.0); m.sk = R.randf_range(4.5, 8.0); return true
	match m.t:
		0: # the draugr brings it down with both hands
			if bd > 2.7: return false
			m.sk = R.randf_range(6.0, 10.0); tele(m.p + to * 1.25, 1.45, 0.72, m.dm * 1.7, 0); vox(m, "a", -8.0); m.ft = -0.36
		1: # the hunter will not be cornered; later it looses three
			if bd < 3.0: m.sk = R.randf_range(4.0, 7.0); m.kb = -to * 12.0; hop(m, 150.0); dust(m.p, 4); return true
			if bd > 8.0 or m.l < 11: return false
			m.sk = R.randf_range(6.0, 9.0); later.append([0.32, func(): if mobs.has(id): for k in [-0.22, 0.0, 0.22]: fire(m.p + to * 0.4, to.rotated(k) * 8.0, m.dm * 0.8, 0, "arrow"); sfx("bow", -8.0, m.p)])
		2: # the wolf leaves the ground
			if bd < 2.2 or bd > 5.4: return false
			m.sk = R.randf_range(4.5, 8.0); tele(tp, 1.0, 0.52, m.dm * 1.35, 0); m.kb = to * bd * 4.3; hop(m, 230.0); vox(m, "a", -8.0)
		3: # the shaman shields its own
			for id2 in mobs: var o: Mob = mobs[id2]; if o != m and o.awake and o.boss < 0 and o.ward <= 0.0 and o.hp < o.mhp and o.p.distance_to(m.p) < 6.0: o.ward = 1.8; m.sk = R.randf_range(7.0, 11.0); ev("fx", {"k": 4, "el": 7, "x": o.p.x, "y": o.p.y, "w": 50, "h": 110, "d": 0.5}); sfx("ward", -9.0, o.p); break
			if m.sk < 1.0: return false
		4: # the troll throws what is lying about
			if bd < 3.4 or bd > 9.0: return false
			m.sk = R.randf_range(5.0, 8.0); tele(tp, 1.55, 0.95, m.dm, 0); vox(m, "a", -8.0); var at_ := tp; later.append([0.36, func(): if mobs.has(id): hurl(m.p, at_, 0.59)])
		5: # the spider spits, and the ground holds you
			if bd < 2.4 or bd > 7.0: return false
			m.sk = R.randf_range(5.0, 9.0); fire(m.p + to * 0.4, to * 6.4, m.dm * 0.6, 6, "web"); sfx("venom", -10.0, m.p)
		6: # the wight was there; now it is here
			if bd < 3.0 or bd > 9.0: return false
			var q := tp - to.rotated(R.randf_range(1.6, 4.6)) * 1.5; if not L.clear(q, 0.35): return false
			m.sk = R.randf_range(5.5, 9.0); m.cd = 0.45; for w_ in [m.p, q]: ev("fx", {"k": 4, "el": 3, "x": w_.x, "y": w_.y, "w": 44, "h": 120, "d": 0.45})
			sfx("hghost", -5.0, q); m.p = q; m.dir = dirof(tp - q); return true
		_: return false
	m.an = "a"; m.ft = minf(m.ft, 0.0) if m.t == 0 else 0.0; m.fired = true; m.mv = false; m.dir = dirof(to); m.cd = 1.2; return true
func hurl(a: Vector2, b: Vector2, d: float, s := "rock") -> void: ev("hurl", {"x": a.x, "y": a.y, "tx": b.x, "ty": b.y, "d": d, "s": s})
var hurled: Array = []
func necro(m: Mob) -> void:
	for i in corpses.size():
		var c: Dictionary = corpses[i]
		if c.t > 1.0 and not (c.k as String).begins_with("B") and c.mt != 3 and (c.p as Vector2).distance_to(m.p) < 6.0:
			corpses.remove_at(i); var n := spawn(c.mt, c.p, c.ml); n.hp *= 0.5; n.mhp = n.hp; n.orig = false; n.awake = true; n.pack = {}; ev("fx", {"k": 4, "el": 2, "x": n.p.x, "y": n.p.y, "w": 50, "h": 120, "d": 0.6}); sfx("growl", -6); return
func melee(m: Mob, tid: int, reach: float, mult: float) -> void:
	if m.el == "leech": m.hp = minf(m.mhp, m.hp + m.mhp * 0.03)
	if tid == 0:
		if m.p.distance_to(me.p) < reach and me.hp > 0: hurt(m.dm * mult, {"ember": 2, "frost": 3, "storm": 4, "plague": 6}.get(m.el, 0), m.p, m); if m.el == "frost": me.slow = 1.5
	elif net or sh(): out({"k": "sw", "to": tid, "x": m.p.x, "y": m.p.y, "r": reach, "v": m.dm * mult, "e": m.id})
func wide(p: Vector2, v: Vector2) -> Vector2: var q := L.slide(p, v, 0.95); return q if q.distance_squared_to(p) > v.length_squared() * 0.09 else L.slide(p, v, 0.45)
func boss_think(m: Mob, dt: float, tp: Vector2, bd: float, tid: int) -> void:
	var d := m.d()
	if not m.awake:
		if bd < 8.5: m.awake = true; m.pt = 1.6; ev("boss", {"b": m.boss}); 
		m.mv = false; return
	if bd > 24.0 and L.kind == "dun": m.hp = minf(m.mhp, m.hp + m.mhp * 0.05 * dt)
	var rage := m.hp < m.mhp * 0.5
	if rage and not m.rg: m.rg = true; m.pt = 1.5; m.an = "w"; m.chg = 0.0; ev("rage", {"b": m.boss, "x": m.p.x, "y": m.p.y, "el": int(d.el)}); return
	if m.stun > 0.0: m.mv = false; m.an = "w"; return
	m.poise = maxf(0.0, m.poise - m.mhp * 0.006 * dt)
	if m.setp > 0.0: # three times he raises it and three times he brings it down, and the room answers
		var c0 := fposmod(3.4 - m.setp, 1.13); m.setp -= dt; var c1 := fposmod(3.4 - m.setp, 1.13); m.mv = false; m.an = "a"; m.fired = true; m.ft = c1 / 0.56 * 0.41 if c1 < 0.56 else 0.41 + (c1 - 0.56) / 0.57 * 0.53; if c1 < 0.30: m.dir = dirof(tp - m.p)
		if c0 < 0.60 and c1 >= 0.60: var hp9: Vector2 = m.p + (tp - m.p).normalized() * 0.9; ring(hp9, 210, 5.0); dust(hp9, 14); add_shake(4.5); fx(2, int(m.d().el), hp9, 210, 105, 0.45, 0, 0.9, 4); sfx("heavy", -3.0, hp9)
		if m.setp <= 0.0: m.an = "w"; m.ft = 0.0; m.pt = 1.2
		return
	if m.ph < 2 and m.hp < m.mhp * (0.72 if m.ph == 0 else 0.30) and m.chg <= 0.0: m.ph += 1; m.setp = 3.4; m.an = "a"; m.ft = 0.0; m.fired = true; ev("set", {"b": m.boss, "x": m.p.x, "y": m.p.y}); setpiece(m, tp); return
	if m.chg > 0.0:
		m.chg -= dt; m.p = wide(m.p, m.cv * dt); m.mv = true; m.fx -= dt
		var post := L.frail(m.p + m.cv.normalized() * 0.7, 1.5)
		if post >= 0: # he runs into his own furniture, and it costs him
			ev("fell", {"i": post, "x": L.props[post][0], "y": L.props[post][1]}); m.chg = 0.0; m.pt = 1.4; m.poise = 0.0; m.stunok = T + 6.0; ev("stun", {"id": m.id, "d": 2.8, "own": 1}); return
		if m.fx <= 0: m.fx = 0.09; tele(m.p, 1.5, 0.05, m.dm * 0.9, d.el)
		return
	m.cd -= dt; m.pt -= dt
	if m.an == "a":
		m.mv = false
		if m.ft > 0.45 and not m.fired: m.fired = true; vox(m, "a", -9.0); pattern(m, tp, tid, rage)
		if m.ft > 0.95: m.an = "w"; m.ft = 0.0
		return
	if m.pt <= 0.0: m.pt = R.randf_range(2.0, 3.0) * (0.62 if rage else 1.0); m.an = "a"; m.ft = 0.0; m.fired = false; m.dir = dirof(tp - m.p); return
	if bd - 0.3 < 2.4 and m.cd <= 0.0: m.cd = 1.5; m.pat = -1; m.an = "a"; m.ft = 0.0; m.fired = false; m.dir = dirof(tp - m.p); return
	if bd > (1.8 if d.r < 5 else 5.0): var v := steer(m, tp); m.p = wide(m.p, v * d.sp * (1.35 if rage else 1.0) * (0.6 if m.slow > 0 else 1.0) * dt); m.dir = dirof(v); m.mv = true
	else: m.mv = false; m.dir = dirof(tp - m.p)
func setpiece(m: Mob, tp: Vector2) -> void: # each lord owns one trick of the room itself. every one of them can be walked out of
	var c: Vector2 = L.boss_at if L.kind == "dun" and L.boss_at.distance_to(m.p) < 7.0 else m.p; var el: int = m.d().el; var dm := m.dm * 1.15; var a0 := R.randf() * TAU
	var put := func(q: Vector2, r: float, wait: float, d: float) -> void: if L.clear(q, 0.15): later.append([wait, func(): if mobs.has(m.id): tele(q, r, d, dm, el)])
	match m.boss:
		0: # the tide: rows of water across the hall, each with one dry gap, and the gap walks
			var f := Vector2.from_angle(roundf(a0 / (PI / 2)) * PI / 2); var s := f.orthogonal(); var g := R.randi_range(-1, 1)
			for i in 8:
				for j in range(-3, 4): if j != g: put.call(c + f * (i - 3.5) * 2.2 + s * j * 2.3, 1.22, 0.25 + i * 0.36, 1.15)
				if i % 2: g = clampi(g + (1 if R.randf() < 0.5 else -1), -2, 2)
		1: # the brood closes in from the walls, but one lane stays open
			for i in 4:
				var rr := 7.6 - i * 1.9; var n := roundi(rr * 2.5)
				for k in n: var a := k * TAU / n; if absf(angle_difference(a, a0 + i * 0.30)) > 0.50: put.call(c + Vector2.from_angle(a) * rr, 1.05, 0.25 + i * 0.62, 1.15)
		2: # the breath of winter sweeps the hall like a scythe: run with it
			for i in 13:
				var v := Vector2.from_angle((tp - m.p).angle() + 0.75 + i * 0.36)
				for k in 4: put.call(m.p + v * (1.7 + k * 1.75), 0.98, 0.2 + i * 0.22, 1.0)
		3: # every second stone is a grave. then every other
			for w in 2: for x in range(-3, 4): for y in range(-3, 4): if posmod(x + y, 2) == w: put.call(c + Vector2(x, y) * 2.1, 1.02, 0.2 + w * 1.25, 1.25)
		_: # the floor burns, all but three places
			for w in 2:
				var safe: Array = []; for k in 3: safe.append((tp if k == 0 else c) + Vector2.from_angle(a0 + w * 1.4 + k * 2.1) * (2.6 if k == 0 else 4.4))
				for q in safe: later.append([0.15 + w * 1.7, func(): ev("fx", {"k": 25, "el": 7, "x": q.x, "y": q.y, "w": 208, "h": 104, "d": 1.9})])
				for x in range(-4, 5): for y in range(-4, 5): var q := c + Vector2(x, y) * 1.95; if not safe.any(func(z): return z.distance_to(q) < 2.05): put.call(q, 1.12, 0.15 + w * 1.7, 1.6)
func pattern(m: Mob, tp: Vector2, tid: int, rage: bool) -> void:
	var el: int = m.d().el
	if m.pat == -1: melee(m, tid, 3.0, 1.0); m.pat = R.randi() % 6; add_shake(2); return
	var set: Array = [["cleave", "ring", "adds", "charge", "rain", "lanes"], ["charge", "rain", "adds", "lanes", "ring", "cone"], ["cleave", "cone", "lanes", "ring", "charge", "slam"], ["ring", "lanes", "charge", "adds", "cone", "cleave", "rain"], ["charge", "cleave", "rain", "ring", "lanes", "slam"]][m.boss]; m.pat += 1
	match set[m.pat % set.size()]:
		"slam": tele(tp, 2.7, 0.95, m.dm * 1.7, el); if rage: for k in 6: var q := m.p + Vector2.from_angle(k * TAU / 6) * 3.4; later.append([0.5, func(): tele(q, 1.5, 0.8, m.dm, el)])
		"ring":
			var n := 18 if not rage else 26
			for w in (2 if rage else 1): later.append([w * 0.5, func(): for k in n: fire(m.p, Vector2.from_angle((k + w * 0.5) * TAU / n) * 4.4, m.dm * 0.8, el, "soul" if m.boss in [0, 3] else "orb")])
		"cone": for w in 3: later.append([w * 0.26, func(): for k in range(-3, 4): var v := (tp - m.p).normalized().rotated(k * 0.17 + (w - 1) * 0.08); fire(m.p + v, v * (6.0 + w), m.dm * 0.75, el, "soul" if m.boss in [0, 3] else "orb")])
		"rain": for k in (9 if rage else 6): var q := tp + (Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.0, 4.2) if k else Vector2.ZERO); later.append([k * 0.13, func(): bossrain(q, k, rage, m, el)])
		"cleave": # one great slice, and when he is angry a second one where you ran to
			var v := (tp - m.p).normalized(); wedge(m.p, v, 5.6, 0.72, 1.0, m.dm * 1.25, el)
			if rage: later.append([0.55, func(): wedge(m.p, v.rotated(PI * 0.62 * (1.0 if R.randf() < 0.5 else -1.0)), 5.6, 0.72, 1.0, m.dm * 1.1, el)])
		"lanes": # strips of floor, from him outward or straight across you
			var v := (tp - m.p).normalized(); var n := 5 if not rage else 8
			if R.randf() < 0.5: for k in n: lane(m.p, v.rotated(k * TAU / n), 8.5, 0.62, 1.05, m.dm, el)
			else: for k in n: var o := v.orthogonal() * (k - (n - 1) / 2.0) * 1.9; later.append([k * 0.14, func(): lane(tp + o - v * 4.6, v, 9.2, 0.62, 1.0, m.dm, el)])
		"charge":
			var v := (tp - m.p).normalized(); lane(m.p, v, 9.0, 1.15, 0.64, 0.0, el)
			later.append([0.62, func(): m.chg = 0.62; m.cv = v * 15.0; sfx("growl")])
		"adds": for k in (5 if not rage else 7): var q := m.p + Vector2.from_angle(k * 1.3) * 2.6; if L.clear(q, 0.3): var n := spawn({0: 0, 1: 5, 3: 6}.get(m.boss, 7), q, m.l - 1); n.awake = true; n.orig = false; n.hp *= 0.6; n.mhp = n.hp; n.pack = {}; ev("fx", {"k": 4, "el": el, "x": q.x, "y": q.y, "w": 50, "h": 130, "d": 0.6})
	if T - float(voxt.get("roar", -99.0)) > 9.0: voxt["roar"] = T; sfx("roar", -5, m.p) # he saves his breath
	else: sfx("growl", -8, m.p)
# ------------------------------------------------------------ danger, bolts, clouds
func ev(k: String, e: Dictionary) -> void:
	apply(k, e)
	if net or sh(): e["k2"] = k; out({"k": "ev", "e": e})
func tell(k: String, e: Dictionary) -> void: if net or sh(): e["k2"] = k; out({"k": "me", "e": e})
func hear(d: Dictionary, f: int, my: int) -> void: # what the others here did
	match d.k:
		"qt", "qd": if net and f in net.mates: qheard(d, f)
		"e": if sh() or not host(): absorb(d, f)
		"d": if mobs.has(int(d.e)) and owns(mobs[int(d.e)]): var m: Mob = mobs[int(d.e)]; show_hit(m, d.v, false, 0, Vector2(d.x, d.y), 0.3, false); wound_mob(m, clampf(d.v, 0, 1e12), Vector2(d.x, d.y), clampf(d.kb, 0, 4), d.st, f)
		"k":
			var had: bool = mobs.has(int(d.id)); var cr := true
			if sh(): cr = had and mobs[int(d.id)].has_meta("me") or friend(f)
			if had and not sh() and mobs[int(d.id)].pack.size(): var pk: Dictionary = mobs[int(d.id)].pack; pk["kl"] = int(pk.get("kl", 0)) + 1
			mobs.erase(int(d.id)); on_kill(d, int(d.who) == my, cr)
		"ev": apply(d.e.k2, d.e)
		"sw": if int(d.to) == my and me.p.distance_to(Vector2(d.x, d.y)) < d.r + 0.6: hurt(d.v, 0, Vector2(d.x, d.y), mobs.get(int(d.e)))
		"tr": if ui: ui.trade_msg(f, d)
		"me":
			if not others.has(f): return
			var o: Dictionary = others[f]; var e: Dictionary = d.e
			match e.k2:
				"atk": o.an = "f" if e.get("f", false) else "b" if e.get("h", false) and not o.w in ["b", "x"] else "a"; o.ft = 0.0; o.atk = e.t; o.dir = int(e.d) & 7
				"cast": if D.SK.has(e.s): do_skill(e.s, clampi(int(e.rk), 1, 9), Vector2(e.x, e.y), Vector2(e.tx, e.ty), 1.0, int(e.el), false, f, clampi(int(e.get("tw", 0)), 0, 2))
				"ult": ultfx(o.p, int(e.el), false)
				"look": o.w = e.w if D.WPN.has(e.w) else "s"; o["lk"] = P.safe_look(e.get("k"))
func snap() -> Dictionary: # the monsters I keep, for whoever can see them
	var a := PackedFloat32Array(); var nm := {}
	for i in mobs:
		var m: Mob = mobs[i]; if sh() and m.own != 0: continue
		var see := false
		for k in others: if (others[k].p as Vector2).distance_to(m.p) < 24: see = true; break
		if not see: continue
		a.append_array(PackedFloat32Array([m.id, m.t, m.boss, m.p.x, m.p.y, m.hp, m.mhp, m.l, m.dir + (8 if m.an == "a" else 0) + (16 if m.mv else 0) + (32 if m.frz > 0 else 0) + (64 if m.slow > 0 else 0) + (128 if m.poi > 0 else 0) + (256 if m.ward > 0 else 0) + (512 if m.awake else 0), D.ELITE.keys().find(m.el), L.packs.find(m.pack) if m.pack.size() and not sh() else -1]))
		if m.nm != "": nm[m.id] = m.nm
	return {"k": "e", "a": a, "n": nm}
func absorb(d: Dictionary, f: int) -> void:
	var a: PackedFloat32Array = d.a; var i := 0
	while i + 11 <= a.size():
		var k := int(a[i]); var m: Mob; var p := Vector2(a[i + 3], a[i + 4])
		if mobs.has(k): m = mobs[k]
		else: m = Mob.new(); m.id = k; m.t = clampi(int(a[i + 1]), 0, 8); m.boss = clampi(int(a[i + 2]), -1, 4); m.p = p; m.rad = m.d().rad; m.born = T; mobs[k] = m
		if sh() and m.own == 0 and m.pack.size() > 0: i += 11; continue
		m.own = f; m.net = p; m.hp = a[i + 5]; m.mhp = maxf(a[i + 6], 1.0); m.l = int(a[i + 7]); var fl := int(a[i + 8]); m.dir = fl & 7; var an := "a" if fl & 8 else "w"; if an != m.an: m.an = an; m.ft = 0.0
		m.mv = fl & 16 != 0; m.frz = 0.2 if fl & 32 else 0.0; m.slow = 0.2 if fl & 64 else 0.0; m.poi = 0.2 if fl & 128 else 0.0; m.ward = 0.2 if fl & 256 else 0.0; m.awake = fl & 512 != 0; var e := int(a[i + 9]); m.el = D.ELITE.keys()[e] if e >= 0 and e < D.ELITE.size() else ""; m.seen = 0.0; m.nm = str(d.n.get(k, "")).left(32); var pi := int(a[i + 10]); i += 11
		if pi >= 0 and pi < L.packs.size() and m.pack.is_empty() and not sh(): m.pack = L.packs[pi]; m.pack["up"] = true
func farewell(id: int) -> void: # someone left: their monsters go with them, and anyone may wake the pack again
	for k in mobs.keys(): if mobs[k].own == id: mobs.erase(k)
	if ui: ui.trade_gone(id)
func moved_in() -> void: # first breath in a shared copy
	mobs.clear(); nid = shard.id * 100000 + 1
	for i in L.packs.size(): L.packs[i]["i"] = i; L.packs[i]["up"] = false; L.packs[i]["was"] = 0; L.packs[i].t = 0.0
func claimed(d: Dictionary) -> void:
	var i := int(d.i); if L == null or L.kind != "over" or i >= L.packs.size(): return
	var k: Dictionary = L.packs[i]
	if not d.ok: k.t = maxf(2.0, float(d.s)); return
	if k.get("up", false): return
	raise(k, Vector2(k.x, k.y), int(d.n))
func apply(k: String, e: Dictionary) -> void:
	match k:
		"tele": if T - gone_t > 1.5: teles.append({"p": Vector2(e.x, e.y), "r": e.r, "t": 0.0, "dur": e.d, "v": e.v, "el": int(e.el), "sh": clampi(int(e.get("sh", 0)), 0, 2), "a": float(e.get("a", 0.0)), "h": clampf(float(e.get("h", 1.0)), 0.05, 4.0)})
		"fire": shots.append({"p": Vector2(e.x, e.y), "v": Vector2(e.vx, e.vy), "dm": e.v, "el": int(e.el), "k": e.s, "foe": true, "t": 0.0, "life": clampf(float((e.get("o", {}) as Dictionary).get("life", 3.2)), 0.1, 6.0), "tr": 0.0, "cv": clampf(float((e.get("o", {}) as Dictionary).get("cv", 0.0)), -6.0, 6.0), "ac": clampf(float((e.get("o", {}) as Dictionary).get("ac", 0.0)), -8.0, 8.0), "big": clampf(float((e.get("o", {}) as Dictionary).get("big", 0.0)), 0.0, 1.0)}); while shots.size() > 170: shots.pop_front()
		"hurl": hurled.append({"a": Vector2(e.x, e.y), "b": Vector2(e.tx, e.ty), "t": 0.0, "d": clampf(e.d, 0.1, 3.0), "s": "k_bomb" if e.s == "bomb" else "rock2", "z": 0.55 if e.s != "bomb" else 0.8}); sfx("swing", -4.0, Vector2(e.x, e.y), 0.7)
		"mire": if zones.size() < 60: zones.append({"p": Vector2(e.x, e.y), "r": clampf(e.r, 0.3, 3.0), "t": 0.0, "dur": clampf(e.d, 0.3, 8.0), "m": 0.0, "el": int(e.el), "k": {3: "ice", 6: "venom"}.get(int(e.el), "fire"), "mine": false, "foe": float(e.v), "tk": 0.35, "rate": 0.5, "s": R.randf()}); sfx({3: "ice", 6: "venom"}.get(int(e.el), "fire"), -9.0, Vector2(e.x, e.y))
		"fx": fx(int(e.k), int(e.el), Vector2(e.x, e.y), e.w, e.h, e.d, 0, 1.0, 0)
		"rage": # half dead, and only now awake
			var rp := Vector2(e.x, e.y); slowmo = maxf(slowmo, 0.38); sfx("roar", 0.0); sfx("b%da" % int(e.b), 2.0, rp, 0.86); add_shake(10); ring(rp, 380, 9.0); dark(0.7, 0.25); fx(4, int(e.el), rp, 130, 300, 0.9, 0, 1.3, 0); fx(2, int(e.el), rp, 420, 210, 0.7, 0, 1.2, 0); sparks(rp, int(e.el), 40, 6.0, 40); buzz(60)
			if me.p.distance_to(rp) < 3.4 and me.hp > 0 and me.dash.is_empty(): me.p = L.slide(me.p, (me.p - rp).normalized() * 1.6, 0.28)
		"happen": happen(int(e.i))
		"again": if int(e.i) >= 0 and int(e.i) < L.objs.size() and L.objs[int(e.i)].k == "ev": L.objs[int(e.i)].erase("gone")
		"duel": if happ.size(): happ.id = int(e.id)
		"saved": won_at(Vector2(e.x, e.y), 1.2, D.HAPPEN[3][0])
		"hollow": # it is only a hole in the ground now, and you are richer
			var hp_ := Vector2(e.x, e.y); L.set_meta("quiet", 1); hollow_won.emit(); tasks("hollow", {}); banner.emit("%s is quiet" % L.def.n, "Nobody will ever know but you", Color("f0c860")); sfx("quest"); fx(8, 7, hp_, 240, 120, 2.0, 0, 1.1, 0); spill(hp_, 4 + int(L.lvl / 14.0)); drop(owed(L.lvl, prize(0.02, 0.38)), hp_)
			var o_ := L.boss_at + Vector2(-3.0, 3.0); if not L.clear(o_, 0.6): o_ = L.boss_at + Vector2(0, 2.6)
			L.objs.append({"k": "exit", "x": o_.x, "y": o_.y, "n": "gate"}); if P.gain_xp(H, D.need(int(H.l)) * D.HOLLOWXP * clampf(1.0 - 0.25 * (int(H.l) - L.lvl - 1), 0.1, 1.0)) > 0: levelup()
		"rat": banner.emit("Ratatosk", "That is your gold he is running off with", Color("ffb060")); sfx("learn", -2); sfx("quest", -8); buzz(30)
		"spill": spill(Vector2(e.x, e.y), int(e.n))
		"ratgone": var gp := Vector2(e.x, e.y); fx(4, 7, gp, 70, 200, 0.7, 0, 1.1, 0); sparks(gp, 7, 20, 3.0); feed.emit("Ratatosk is away up the tree", Color("f0c860")); sfx("evade", -4)
		"fell":
			var fi := int(e.i); if fi < 0 or fi >= L.props.size() or (L.props[fi][2] as String) == "" or Vector2(L.props[fi][0], L.props[fi][1]).distance_to(Vector2(e.x, e.y)) > 0.1: return
			var fp := Vector2(e.x, e.y); L.fell(fi); H["crashes"] = int(H.get("crashes", 0)) + 1; tasks("pillar", {}); flow_t = 0.0; sfx("smash", 2.0, fp, 0.72); sfx("boom", -2.0, fp, 0.8); add_shake(7); stop = maxf(stop, 0.06); dust(fp, 18); ring(fp, 170, 5.0)
			for kk in 12: gib(fp, Vector2.from_angle(R.randf() * TAU), 3, R.randf_range(8, 54))
			debris(fp, 0, 5); fx(16, 0, fp, 130, 65, 6.0, R.randf(), 1.0, 0)
		"whole": feed.emit("%s has healed" % (D.BOSSES[clampi(int(e.b), 0, 4)].n as String).get_slice(",", 0), Color("ff9a70"))
		"stun":
			if not mobs.has(int(e.id)): return
			var sm: Mob = mobs[int(e.id)]; sm.stun = e.d; sm.stun0 = e.d; sm.an = "w"; sm.ft = 0.0; sm.mv = false; stop = maxf(stop, 0.07); slowmo = maxf(slowmo, 0.22); add_shake(8); sfx("bigkill", -3.0, sm.p); sfx("b%da" % sm.boss, -4.0, sm.p, 1.12); dust(sm.p, 16); ring(sm.p, 240, 5.0); sparks(sm.p, 7, 26, 5.0, sm.d().h * 0.5); buzz(50); say(sm.p, "Stunned himself" if e.has("own") else "Staggered", Color("ffd860"), 1, sm.d().h * 0.55)
		"set": # the ground itself joins in
			set_t = T
			if snd: snd.quiet = 0.46
			banner.emit(D.BSET[int(e.b)][0], D.BSET[int(e.b)][1], D.ECOL[int(D.BOSSES[int(e.b)].el)].lightened(0.35)); later.append([0.42, func(): sfx("roar", 0.0); sfx("b%da" % int(e.b), 1.0, Vector2(e.x, e.y), 0.9); add_shake(7)]); dark(0.45, 0.2); ring(Vector2(e.x, e.y), 300, 6.0); buzz(40)
		"boss": var b: Dictionary = D.BOSSES[int(e.b)]; banner.emit(b.n, b.say, Color("e04a30")); sfx("roar"); add_shake(9); boss_in(int(e.b))
func boss_in(b: int) -> void:
	if snd: snd.music("boss%d" % clampi(b, 0, 4))
	if int(H.get("crashes", 0)) < 2 and L.kind == "dun": later.append([5.0, func(): if bosses_alive.values().any(func(q): return q.awake): feed.emit("When it charges, stand so it runs into something solid", Color("ffd860"))])
func tele(p: Vector2, r: float, d: float, v: float, el: int) -> void: ev("tele", {"x": p.x, "y": p.y, "r": r, "d": d, "v": v, "el": el})
func wedge(p: Vector2, v: Vector2, r: float, half: float, d: float, dm: float, el: int) -> void: ev("tele", {"x": p.x, "y": p.y, "r": r, "d": d, "v": dm, "el": el, "sh": 1, "a": v.angle(), "h": half}) # a slice of the floor
func lane(p: Vector2, v: Vector2, r: float, half: float, d: float, dm: float, el: int) -> void: ev("tele", {"x": p.x, "y": p.y, "r": r, "d": d, "v": dm, "el": el, "sh": 2, "a": v.angle(), "h": half}) # a strip of it
static func in_tele(t: Dictionary, p: Vector2, m := 0.15) -> bool: # are you standing in it
	var q: Vector2 = p - t.p; if t.sh == 0: return q.length() < t.r + m
	var f := Vector2.from_angle(t.a); if t.sh == 2: return q.dot(f) > -m and q.dot(f) < t.r + m and absf(q.cross(f)) < t.h + m
	return q.length() < t.r + m and (q.length() < 0.5 or absf(angle_difference(q.angle(), t.a)) < t.h + m / maxf(q.length(), 0.5))
func fire(p: Vector2, v: Vector2, dm: float, el: int, s: String, o := {}) -> void:
	var e := {"x": p.x, "y": p.y, "vx": v.x, "vy": v.y, "v": dm, "el": el, "s": s}; if o.size(): e["o"] = o
	ev("fire", e)
func mire(p: Vector2, r: float, d: float, v: float, el: int) -> void: ev("mire", {"x": p.x, "y": p.y, "r": r, "d": d, "v": v, "el": el}) # ground you do not want to stand on
var foe_fx := false # what follows is theirs, so it may be red
func telegraphs(dt: float) -> void: foe_fx = true; teles_(dt); foe_fx = false
func teles_(dt: float) -> void:
	for i in range(hurled.size() - 1, -1, -1): hurled[i].t += dt; if hurled[i].t > hurled[i].d: hurled.remove_at(i)
	for i in range(teles.size() - 1, -1, -1):
		var t: Dictionary = teles[i]; t.t += dt
		if t.t < t.dur: continue
		teles.remove_at(i); if t.v <= 0.0: continue
		if t.sh > 0: # it goes off all along itself
			var f := Vector2.from_angle(t.a)
			for k in (5 if t.sh == 1 else maxi(3, int(t.r / 1.5))):
				var c: Vector2 = t.p + (f.rotated((k - 2) * 0.4 * t.h) * t.r * (0.72 if k % 2 else 0.48) if t.sh == 1 else f * (0.7 + k * 1.5)); if not L.clear(c, 0.1): continue
				fx(3, t.el if t.el else 0, c, 105, 105, 0.42, R.randf(), 0.95, 12); debris(c, t.el, 1); dust(c, 3)
			if t.p.distance_to(me.p) < 14: add_shake(4.5); sfx("boom", -5)
			if in_tele(t, me.p): hurt(t.v, t.el, t.p + f * 0.5); if t.el == 3: me.slow = 1.4
			continue
		var s: float = t.r * 84.0; fx(3, t.el if t.el else 0, t.p, s * 0.95, s * 0.95, 0.5, R.randf(), 1.1, 12); fx(2, t.el, t.p, s * 1.2, s * 0.6, 0.4, 0, 1.0, 0); debris(t.p, t.el, 2 if t.r < 1.6 else 4); dust(t.p, 6)
		if t.p.distance_to(me.p) < 14: add_shake(clampf(t.r * 1.4, 0, 6)); sfx("boom" if t.r > 1.2 else "thud", -6)
		if t.p.distance_to(me.p) < t.r + 0.15: hurt(t.v, t.el, t.p); if t.el == 3: me.slow = 1.4
func shoot(p: Vector2, v: Vector2, o: Dictionary) -> void:
	o["p"] = p; o["v"] = v; o["t"] = 0.0; o["hits"] = {}; o["foe"] = false; o["tr"] = 0.0; if not o.has("life"): o["life"] = 1.1; 
	shots.append(o)
func projectiles(dt: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		if i >= shots.size(): continue
		var s: Dictionary = shots[i]; s.t += dt
		if s.get("home", false):
			var b = null; var bd := 6.0
			for id in mobs: if not s.hits.has(id): var q: float = mobs[id].p.distance_to(s.p); if q < bd: bd = q; b = mobs[id]
			if b: s.v = (s.v as Vector2).lerp((b.p - s.p).normalized() * s.v.length(), 1.0 - exp(-dt * 6.0)).normalized() * s.v.length()
		if s.foe:
			if s.cv != 0.0: s.v = (s.v as Vector2).rotated(s.cv * dt)
			if s.ac != 0.0: s.v = (s.v as Vector2).normalized() * maxf(1.2, (s.v as Vector2).length() + s.ac * dt)
		var was_: Vector2 = s.p; s.p += s.v * dt; var end: bool = L.fenced(was_, s.p) or s.t > s.life or (L.at(int(s.p.x), int(s.p.y)) == 1 and not s.has("wave")); s.tr -= dt
		if s.tr <= 0.0:
			s.tr = 0.03; var h := 24.0
			if s.k in ["orb", "bolt", "lance", "soul"]: part(s.p, Vector2(R.randf_range(-0.4, 0.4), R.randf_range(-0.4, 0.4)), h + R.randf_range(-3, 3), 0.0, 0.35, D.ECOL[s.el], 2)
			elif s.k == "rock": part(s.p, Vector2(R.randf_range(-0.8, 0.8), R.randf_range(-0.8, 0.8)), 4.0, 26, 0.5, Color("8a7a64"), 3)
			elif s.k == "scythe": part(s.p, Vector2.ZERO, h, 0.0, 0.30, D.ECOL[s.el], 2)
			elif s.k == "shard": part(s.p, Vector2.ZERO, h, -8, 0.25, D.ECOL[3], 2)
			elif s.has("wave"): part(s.p + Vector2(-s.v.y, s.v.x).normalized() * R.randf_range(-1.2, 1.2), s.v * 0.2, R.randf_range(4, 30), 20, 0.4, D.ECOL[s.el], 2)
		if s.foe:
			if s.p.distance_to(me.p) < 0.42 + s.big * 0.45 and me.hp > 0:
				if me.inv <= 0.0 or me.roll <= 0.0: end = true
				if T - volley > 0.30 or absf(float(s.dm) - vol_dm) > 0.5: volley = T; vol_dm = float(s.dm); hurt(s.dm, s.el, s.p - s.v * 0.1) # one burst bites once, however close you stood
				me.slow = maxf(me.slow, 1.8 if s.k == "web" else 1.2 if s.el == 3 else 0.0)
		else:
			for id in mobs.keys():
				if not mobs.has(id) or s.hits.has(id): continue
				var m: Mob = mobs[id]
				if m.p.distance_to(s.p) < m.rad + s.get("r", 0.34):
					s.hits[id] = 1
					if s.get("mine", false) and not s.get("boom", 0.0):
						var had: float = m.hp; strike(m, s.m, s.el, s.p - s.v * 0.1, s)
						if s.k in ["arrow", "knife"]: sfx("arrowhit", -6.0, s.p)
						if s.has("w"): stop = maxf(stop, 0.018 if had > 0.0 and mobs.has(m.id) else 0.034); add_shake(0.5); buzz(5)
					elif not s.get("mine", false): m.hit = 0.1
					if s.hits.size() > s.get("pierce", 0): end = true; break
		if end:
			shots.remove_at(i)
			if s.foe and s.big > 0.0: debris(s.p, 0, 4); dust(s.p, 8); fx(3, 0, s.p, 90, 90, 0.4, R.randf(), 1.0, 12); sfx("boom", -8.0, s.p); if s.p.distance_to(me.p) < 9.0: add_shake(3.0)
			if s.get("boom", 0.0) > 0.0: blast(s.p, s.boom, s.m, s.el, s.get("mine", false), s)
			elif not s.has("wave"): fx(12, s.el, s.p, 24, 24, 0.12, R.randf() * 6, 1.0, 22); sparks(s.p, s.el, 4, 1.8, 22); if s.k in ["arrow", "knife"] and gibs.size() < 120: gibs.append({"p": s.p, "v": Vector2.ZERO, "z": 0.0, "vz": 0.0, "t": 2.6, "k": "arrow", "r": 0.0, "g": 0})
func blast(p: Vector2, r: float, m: float, el: int, mine: bool, o := {}) -> void:
	var s := r * 74.0; fx(3, el, p, s, s * (0.9 if r < 1.6 else 0.64), 0.42, R.randf(), 1.0, 14 if r < 1.6 else 8); fx(2, el, p, s * 1.35, s * 0.67, 0.36, R.randf(), 0.8, 0); debris(p, el, 1 if r < 1.6 else 3); sparks(p, el, int(8 + r * 6), 3.6, 14); add_shake(clampf(r * 1.1, 0.8, 5)); sfx("boom", -9 if r < 1.7 else -3); if el == 2: scorch(p, r)
	ring(p, r * 58.0, clampf(r * 1.5, 1.0, 5.0)); flare(p, r * 130.0, el, 1.5); if r >= 1.8: dark(0.35)
	for ob in L.objs: if ob.k == "pot" and not ob.has("gone") and Vector2(ob.x, ob.y).distance_to(p) < r + 0.4: smash(ob)
	if mine: boom(p, r, m, el, 0.9, o)
func boom(p: Vector2, r: float, m: float, el: int, kb: float, o: Dictionary) -> void:
	var q := o.duplicate(); q["kb"] = kb
	for id in mobs.keys(): if mobs.has(id): var b: Mob = mobs[id]; if b.p.distance_to(p) < r + b.rad and (L.kind == "over" or sees(p, b.p)): strike(b, m, el, p, q)
func chain(m: Mob, n: int, mult: float, el: int, from := Vector2.INF, mine := true) -> void:
	var used := {}; var cur := m; var last := from if from != Vector2.INF else m.p
	for k in n:
		if cur == null: break
		used[cur.id] = 1; bolt(last, cur.p, el, 0.03 * k); var c := cur; later.append([0.03 * k, func(): c.shock = 0.28; c.lag = maxf(c.lag, 0.12)])
		if mine: later.append([0.03 * k, func(): strike(c, mult, el, c.p - Vector2(0.1, 0), {"proc": 1, "kb": 0.2})])
		last = cur.p; var b = null; var bd := 4.6
		for id in mobs: if not used.has(id): var q: float = mobs[id].p.distance_to(last); if q < bd: bd = q; b = mobs[id]
		cur = b
	sfx("zap", -5)
func bolt(a: Vector2, b: Vector2, el: int, d := 0.0) -> void: fxs.append({"k": -1, "el": el, "a": iso(a) - Vector2(0, 26), "b": iso(b) - Vector2(0, 26), "p": b, "t": -d, "dur": 0.24, "s": R.randi(), "top": 1, "z": 0.0, "w": 60.0})
# ------------------------------------------------------------ abilities
func cast_at(s: String, rk: int, p: Vector2, tp: Vector2, mult: float, el := -1, mine := true, tw := 0) -> void:
	do_skill(s, rk, p, tp, mult, el, mine, 0, tw)
	if mine: tell("cast", {"s": s, "rk": rk, "x": p.x, "y": p.y, "tx": tp.x, "ty": tp.y, "el": el, "tw": tw})
func do_skill(s: String, rk: int, p: Vector2, tp: Vector2, mult: float, elo: int, mine: bool, who: int, tw := 0) -> void:
	var k: Dictionary = P.skt(s, tw); var el: int = k.el if elo < 0 else elo; var up: float = [0.78, 0.88, 1.04, 1.14, 1.38][clampi(rk, 1, 5) - 1]; var ar: float = (S.ar if mine else 1.0) * up; var m: float = k.m * mult * P.rkm(rk); var n: int = P.rkn(k, rk) + (1 if rk >= 3 and k.get("n_", 1) > 1 else 0) + (2 if rk >= 5 and k.get("n_", 1) > 1 else 0); if k.has("fix"): n = k.n_
	var r: float = k.get("r", 1.0) * ar; var to := (tp - p); var v := to.normalized() if to.length() > 0.05 else Vector2(1, 0)
	var o := {"slow": k.get("slow", 0.0), "freeze": k.get("freeze", 0.0), "poison": k.get("poison", 0.0)}
	if mine and k.has("guard"): me["gd"] = k.guard; me["gdt"] = T + k.dur * (1.0 + 0.08 * rk)
	if mine and k.has("then"): var th: Array = k["then"]; later.append([th[3], func(): cast_at(th[0], rk, me.p, tp, mult * th[1], th[2])])
	match k.a:
		"whirl":
			zones.append({"p": p, "r": r, "t": 0.0, "dur": k.dur * (1.0 + 0.1 * rk), "m": m, "el": el, "k": "whirl", "mine": mine, "tk": 0.0, "follow": who, "rate": 0.22, "s": 0.0, "pull": k.has("pull"), "leech": k.get("leech", 0.0)}); sfx("whirl")
		"cleave":
			var one: bool = not k.has("n_"); if one and mine: dark(0.55, 0.12); me.adur = 0.46; me.atk = 0.46 # the arm goes back, the world holds still
			for i in k.get("n_", 1): later.append([0.13 if one else i * 0.085, func():
				var c: Vector2 = me.p if mine else p; var a := v.rotated((i % 2 * 2 - 1) * 0.25 if not one else 0.0); fx(1, 0 if el == 1 else el, c, r * 84, r * 84, 0.26 if one else 0.20, iso(a).angle(), 1.05 if one else 0.85, 20)
				if mine: me.ov += iso(a).normalized() * (330.0 if one else 210.0)
				if one: add_shake(3.5); stop = maxf(stop, 0.075); ring(c + a * r * 0.55, 120, 4.0); fx(16, el, c + a * r * 0.6, 150, 75, 2.6, R.randf(), 1.0, 0); dust(c + a * r * 0.6, 10); sfx("swing", 1); sfx("heavy", -3); punch(a, 8.0 if mine else 0.0)
				elif snd: snd.play("slash", -4, 1.0 + i * 0.09)
				for j in (12 if one else 5): var q := c + a.rotated(R.randf_range(-1.1, 1.1)) * r * R.randf_range(0.6, 1.0); part(q, a.rotated(R.randf_range(-0.6, 0.6)) * 6.0, 22, 40, 0.4, D.ECOL[el], 2)
				if mine: for id in mobs.keys(): if mobs.has(id): var b: Mob = mobs[id]; var q := b.p - c; if q.length() - b.rad < r and (absf(q.angle_to(a)) < k.arc * 0.5 or q.length() < 1.0): strike(b, m, el, c, {"kb": 1.5 if one else 0.25, "exec": 1, "poison": o.poison, "cut": 1})])
		"slam":
			var c := tp if L.clear(tp, 0.3) else p; dust(p, 8); sfx("roll")
			if mine: me["leap"] = {"a": me.p, "b": c, "t": 0.0}; me.atk = 0.4; me.adur = 0.4; me.dir = dirof(c - p)
			else: ghosttrail(p, c, el)
			later.append([0.32, func():
				blast(c, r, m, el, mine, {"pop": 210.0}); fx(16, el, c, r * 112, r * 56, 3.4, R.randf(), 1.3, 0); dark(0.9, 0.06); flare(c, 420, el, 2.4); ring(c, r * 78, 8.0); add_shake(8); sfx("heavy", 3); stop = maxf(stop, 0.09); cracks(c, r, el); dust(c, 26); if mine: punch(Vector2(1, 1), 10.0)
				for j in 9: rock(c + Vector2.from_angle(j * TAU / 9 + 0.2) * r * 0.78, el, 0.04 * (j % 3))])
		"volley":
			var home: bool = k.has("home"); var bird := s == "raven"; var sp: float = k.get("spread", 0.0) if n > 1 else 0.0; var c = v * k.sp
			for i in n:
				var a := (i / float(n) - 0.5) * sp if sp > 6.0 else ((i / maxf(n - 1.0, 1.0)) - 0.5) * sp; var q := {"k": "raven" if bird else "wave" if k.has("wave") else "shard" if el == 3 else "lance" if el == 2 else "arrow" if s in ["split"] else "knife", "el": el, "m": m, "pierce": k.get("pierce", 0), "boom": k.get("boom", 0.0) * ar, "mine": mine, "slow": o.slow, "freeze": o.freeze, "poison": o.poison, "life": 1.3 if not bird else 2.2, "home": home, "kb": 0.7, "big": tw > 0 and n == 1}
				if k.has("wave"): q["cut"] = 1; q["kb"] = 1.3; q["wave"] = k.wave; q["r"] = r * 0.9; q["life"] = 0.95; q["w2"] = r
				shoot(p + v.rotated(a) * 0.5, c.rotated(a) * R.randf_range(0.94, 1.06), q)
			fx(12, el, p + v * 0.7, 40, 40, 0.12, 0, 1.0, 24); add_shake(2 if k.has("wave") or k.has("boom") else 0.8)
			if mine:
				var big_: bool = n == 1; me.ov -= iso(v).normalized() * (260.0 if big_ else 120.0); flare(p + v, 180 if big_ else 110, el, 1.2)
				if big_: punch(-v, 5.0); dark(0.4)
				if k.get("wave", 0) == 2: ring(p + v, 150, 5.0); dark(0.9, 0.08); stop = maxf(stop, 0.05); sfx("heavy", -1)
			sfx({2: "fire", 3: "ice", 7: "holy", 5: "raven"}.get(el, "bow"))
		"orbit":
			for i in n: orbit.append({"a": i * TAU / n, "r": r, "t": 0.0, "dur": k.dur * (1.0 + 0.08 * rk), "m": m, "el": el, "mine": mine, "who": who, "sp": 5.2 if k.has("fast") else 3.1, "hit": {}, "s": s, "p": p})
			sfx("holy" if el == 7 else "whirl")
		"summon":
			for i in n: add_pet(k.kind, el, k.dur * (1.0 + 0.1 * rk), m, mine, p + Vector2.from_angle(i * TAU / n) * 1.2, who); if n == 1: pets[-1]["z"] = 1.45
		"nova":
			var c := p; fx(2, el, c, r * 90, r * 45, 0.55, 0, 1.1, 4); fx(16, el, c, r * 86, r * 43, 2.0, R.randf(), 0.55, 0); ring(c, r * 62, 6.0); flare(c, r * 110, el, 1.8); dark(0.6, 0.08); add_shake(3.5); stop = maxf(stop, 0.045); sfx({3: "ice", 6: "venom", 7: "holy"}.get(el, "boom")); sfx("heavy", -5)
			for m2 in mobs.values(): var md: float = m2.p.distance_to(c); if md < r + 0.6 and el in [3, 6]: later.append([0.05 * md, func(): rock(m2.p + Vector2.from_angle(R.randf() * TAU) * 0.35, el, 0.0); if el == 3: rock(m2.p + Vector2.from_angle(R.randf() * TAU) * 0.5, 3, 0.05)]) # it takes hold where they stand
			for w in (16 if el == 3 else 7): var q := c + Vector2.from_angle(R.randf() * TAU) * r * sqrt(R.randf_range(0.06, 1.0)); later.append([0.05 * q.distance_to(c), func(): rock(q, el, 0.0); if R.randf() < 0.5: rock(q + Vector2(R.randf_range(-0.5, 0.5), R.randf_range(-0.5, 0.5)), el, 0.03)])
			if mine: boom(c, r, m, el, 0.9, o)
		"line":
			var ln: float = k.len * up; var cn := int(ln / 0.8); var fan: int = k.get("fan", 1)
			for fi in fan * cn:
				var i: int = fi / fan + 1; var v2 := v.rotated((fi % fan - (fan - 1) * 0.5) * 0.52); var q := p + v2 * i * 0.8 + v2.orthogonal() * R.randf_range(-0.25, 0.25)
				later.append([i * 0.032, func():
					if L.at(int(q.x), int(q.y)) == 1: return
					rock(q, el if el else 8, 0.0); dust(q, 4); add_shake(1.2); if el: fx(16, el, q, 96, 48, 2.8, R.randf(), 1.1, 0); flare(q, 150, el, 1.2); if i % 3 == 0: ring(q, 60, 2.5); if snd and i % 2 == 0: snd.play("smash", -8, 0.8 + i * 0.04)
					if el == 4 and i % 2 == 0: skybolt(q, 4)
					if mine: boom(q, r, m, el, 0.5, {"pop": 190.0} if el else {"held": 0.55, "cut": 1})])
			sfx("boom", -4); sfx("heavy", -4); if mine: punch(v, 5.0)
		"dash":
			var c := p; var l: Array = []; var used := {}
			for i in n:
				var b = null; var bd := 6.5
				for id in mobs: if not used.has(id): var q: float = mobs[id].p.distance_to(c); if q < bd and sees(c, mobs[id].p): bd = q; b = mobs[id]
				if b == null and i > 0 and used.size(): b = mobs.get(used.keys()[i % used.size()])
				if b == null: break
				used[b.id] = 1; l.append([b.id, b.p, el, r, m]); c = b.p
			if mine: me.dash = l; me["dasht"] = 0.0; me["dl"] = []
			else: var q := p; for e in l: ghosttrail(q, e[1], el); q = e[1]
			sfx("roll")
		"chain":
			var b = null; var bd := 5.0
			for id in mobs: var q: float = mobs[id].p.distance_to(tp); if q < bd: bd = q; b = mobs[id]
			if b: chain(b, n, m, el, p, mine); flare(b.p, 220, el, 1.8); dark(0.45, 0.05); fx(12, el, p, 40, 40, 0.14, 0, 1.0, 26); if mine: me.ov -= iso(v).normalized() * 90.0
		"rain":
			var ts: Array = []
			for id in mobs: if mobs[id].p.distance_to(p) < 9.0: ts.append(mobs[id].p)
			ts.shuffle(); if n == 1: ts = [tp]
			for i in n:
				var q: Vector2 = ts[i % ts.size()] + Vector2.from_angle(R.randf() * TAU) * (0.0 if i < ts.size() else R.randf_range(0.3, 1.6)) if ts.size() else tp + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0, 2.5); var dl := i * 0.11
				match k.kind:
					"bolt": later.append([dl, func(): skybolt(q, el); blast(q, r, m, el, mine, {"kb": 0.4, "pop": 90.0})])
					"meteor": later.append([dl, func(): meteor(q, r, m, el, mine)])
					"mark": fx(8, el, q, r * 56, r * 28, 0.9 + dl, 0, 0.62, 0, 0); later.append([0.8 + dl, func(): blast(q, r, m, el, mine, {"pop": 120.0}); fx(4, el, q, 44, 170, 0.32, 0, 0.9, 0); stop = maxf(stop, 0.03); if snd: snd.play("heavy", -4, 0.95 + i * 0.12)])
					"mine": fx(7, 2, q, r * 50, r * 25, 0.75 + dl, 0, 0.7, 0, 0); later.append([0.75 + dl, func(): blast(q, r, m, el, mine, {"kb": 1.4, "pop": 160.0}); fx(16, 2, q, r * 70, r * 35, 2.2, R.randf(), 0.9, 0)])
					"slash": # every cut is drawn first. they come apart together
						later.append([dl * 0.4, func(): fx(1, el, q, r * 84, r * 84, 0.16, R.randf() * TAU, 0.95, 22); dark(0.5, 0.10); if snd: snd.play("slash", -7, 1.0 + i * 0.05); for m2 in mobs.values(): if m2.p.distance_to(q) < r: m2.lag = maxf(m2.lag, 0.25); m2.rv += Vector2.from_angle(R.randf() * TAU) * 120.0])
						later.append([n * 0.044 + 0.20, func():
							if i == 0: stop = maxf(stop, 0.07); sfx("cut"); sfx("heavy", -3); punch(q - p, 6.0); ring(q, 130, 4.0)
							if mine: boom(q, r, m, el, 0.6, {"cut": 1})])
		"zone":
			var c := tp if not k.has("follow") else p
			for zi in k.get("zn", 1): zones.append({"p": c + v.orthogonal() * r * 1.5 * (zi - (k.get("zn", 1) - 1) * 0.5), "r": r, "t": 0.0, "dur": k.dur * (1.0 + 0.08 * rk), "m": m, "el": el, "k": k.kind, "mine": mine, "tk": 0.0, "follow": who if k.has("follow") else -1, "rate": 0.4, "slow": o.slow, "poison": o.poison, "pull": k.has("pull"), "s": R.randf()})
			sfx({"fire": "fire", "ice": "ice", "void": "void", "venom": "venom", "arrows": "bow"}[k.kind]); add_shake(3)
func smear(ci: Node2D, o: Dictionary, q: Vector2) -> void: # one sheet of moving steel, from the hand to the edge
	var a := fposmod(T * 42.0, 16.0) * TAU / 16.0; var c := q - Vector2(0, 17); var r1: float = o.r * 46.0; var fade := clampf((o.dur - o.t) * 5.0, 0.0, 1.0) * clampf(o.t * 8.0, 0.0, 1.0); var n := 34; var ext := 2.9; var tf := clampf(71.0 / r1, 0.5, 0.94); var rs := [0.26, tf * 0.62, tf * 0.86, tf, lerpf(tf, 1.0, 0.45), 1.0]; var pw := [0.02, 0.20, 0.42, 1.05, 0.20, 0.0]; var tn := Color(1.14, 0.70, 0.66) if int(o.el) == 1 else Color(1, 1, 1) if int(o.el) == 0 else (D.ECOL[o.el] as Color) * 1.15
	for i in n:
		var f0 := i / float(n); var f1 := (i + 1) / float(n); var d0 := Vector2(-cos(a - f0 * ext), sin(a - f0 * ext) * 0.5) * r1; var d1 := Vector2(-cos(a - f1 * ext), sin(a - f1 * ext) * 0.5) * r1; var k0 := pow(1.0 - f0, 1.9) * smoothstep(0.0, 0.10, f0) * fade; var k1 := pow(1.0 - f1, 1.9) * smoothstep(0.0, 0.10, f1) * fade
		for b in 5: # torn a little, as fast things are
			var h := 0.72 + 0.28 * sin(b * 2.1 + i * 0.9 + a * 3.0); ci.draw_polygon(PackedVector2Array([c + d0 * float(rs[b]), c + d0 * float(rs[b + 1]), c + d1 * float(rs[b + 1]), c + d1 * float(rs[b])]), PackedColorArray([lit(float(pw[b]) * k0 * h, tn), lit(float(pw[b + 1]) * k0 * h, tn), lit(float(pw[b + 1]) * k1 * h, tn), lit(float(pw[b]) * k1 * h, tn)]))
static func lit(k: float, c := Color.WHITE) -> Color: var h := k * k * 0.35; return Color(1.02 * k * c.r + h, 1.07 * k * c.g + h, 1.18 * k * c.b + h, 1.0)
func spin_(z: Dictionary) -> void:
	me.an = "s"; me.atk = maxf(me.atk, 0.05); me.adur = 0.4; me.ft = 0.24; var q := int(T * 42.0) % 16; me.dir = q / 2
	if int(z.get("q", -1)) == q / 5: return
	z["q"] = q / 5; var a := q * TAU / 16.0; var e := Vector2.from_angle(a)
	dust(me.p + e * float(z.r) * 0.7, 1); part(me.p + e * float(z.r) * 0.9, e * 2.0, 18, 40, 0.5, Color("7c0f0c"), 0)
func aoe(dt: float) -> void:
	for i in range(zones.size() - 1, -1, -1):
		var z: Dictionary = zones[i]; z.t += dt; z.tk -= dt
		if z.get("follow", -1) == 0: z.p = me.p
		elif z.get("follow", -1) > 0 and others.has(z.follow): z.p = others[z.follow].p
		if z.k == "void" and z.dur - z.t < 0.3: dark(1.0, 0.05)
		if z.k == "whirl" and z.get("follow", -1) == 0: spin_(z)
		if z.t > z.dur:
			if z.k == "void": blast(z.p, z.r * 0.8, z.m * 3.0, z.el, z.mine, {"pop": 240.0}); ring(z.p, 230, 8.0); stop = maxf(stop, 0.08); sfx("heavy", 2)
			if z.k == "whirl": sfx("swing", 0); sfx("heavy", -5); ring(z.p, z.r * 60.0, 4.0); add_shake(3); if z.mine: boom(z.p, z.r * 1.1, z.m * 1.4, z.el, 2.2, {"cut": 1, "pop": 130.0})
		if z.t > z.dur: zones.remove_at(i); continue
		if z.get("pull", false): for id in mobs: var m: Mob = mobs[id]; if owns(m) and m.boss < 0 and m.p.distance_to(z.p) < z.r * 1.5 and m.p.distance_to(z.p) > 0.4: m.p = L.slide(m.p, (z.p - m.p).normalized() * 3.4 * dt, 0.25)
		match z.k: # keep it alive to look at
			"fire": if R.randf() < dt * (15 if z.has("foe") else 24): var q: Vector2 = z.p + Vector2.from_angle(R.randf() * TAU) * z.r * sqrt(R.randf()); var lo_: bool = z.has("foe"); fx(9, 1 if lo_ else z.el, q, R.randf_range(16, 24) if lo_ else R.randf_range(22, 34), R.randf_range(13, 21) if lo_ else R.randf_range(30, 54), 0.6, R.randf(), 0.95 if lo_ else 1.0, 0, 1, 1)
			"ice": if R.randf() < dt * 60: var q: Vector2 = z.p + Vector2.from_angle(R.randf() * TAU) * z.r * sqrt(R.randf()); part(q, Vector2(2.4, -0.5), R.randf_range(50, 90), -190, 0.45, Color("dff2ff"), 2); if R.randf() < 0.10: later.append([0.3, func(): rock(q, 3, 0.0)])
			"venom": if R.randf() < dt * 14: var q: Vector2 = z.p + Vector2.from_angle(R.randf() * TAU) * z.r * sqrt(R.randf()); part(q, Vector2.ZERO, 4, 26, 0.9, D.ECOL[6], 2)
			"void": if R.randf() < dt * 50: var a := R.randf() * TAU; var q: Vector2 = z.p + Vector2.from_angle(a) * z.r; part(q, (z.p - q) * 1.8 + Vector2.from_angle(a + 1.57) * 3.0, R.randf_range(2, 30), 4, 0.5, D.ECOL[5], 2)
			"arrows": if R.randf() < dt * 46: var q: Vector2 = z.p + Vector2.from_angle(R.randf() * TAU) * z.r * sqrt(R.randf()); gibs.append({"p": q - Vector2(1.1, 0.2), "v": Vector2(4.4, 0.8), "z": 200.0, "vz": -760.0, "t": 0.0, "k": "arrow", "r": 0.0, "g": 0})
			"whirl": if R.randf() < dt * 24: sparks(z.p + Vector2.from_angle(R.randf() * TAU) * z.r * 0.8, z.el, 1, 3.0, 20)
		if z.tk <= 0.0:
			z.tk = z.get("rate", 0.4); if z.k == "whirl" and snd: snd.play("swing", -9, 0.85 + 0.55 * z.t / z.dur); add_shake(1.0)
			if z.has("foe") and me.hp > 0.0 and me.p.distance_to(z.p) < z.r + 0.05: hurt(z.foe, z.el, z.p); if z.el == 3: me.slow = maxf(me.slow, 0.8)
			if z.mine and z.get("leech", 0.0) > 0.0 and me.hp > 0.0: for m2 in mobs.values(): if m2.p.distance_to(z.p) < z.r + m2.rad: heal(S.maxhp * z.leech); break
			if z.mine: boom(z.p, z.r, z.m, z.el, 0.5 if z.k == "whirl" else 0.0, {"slow": z.get("slow", 0.0), "poison": z.get("poison", 0.0), "cut": 1} if z.k == "whirl" else {"slow": z.get("slow", 0.0), "poison": z.get("poison", 0.0), "nocrit": 1})
	for i in range(orbit.size() - 1, -1, -1):
		var o: Dictionary = orbit[i]; o.t += dt; o.a += o.sp * dt; var c: Vector2 = me.p if o.mine else (others[o.who].p if others.has(o.who) else o.p); o.p = c + Vector2.from_angle(o.a) * o.r * minf(1.0, o.t * 3.0)
		if o.t > o.dur: orbit.remove_at(i); continue
		if R.randf() < dt * 16: part(o.p, Vector2.ZERO, 22, 8, 0.4, D.ECOL[o.el], 2)
		if o.mine: for id in mobs.keys(): if mobs.has(id): var m: Mob = mobs[id]; if m.p.distance_to(o.p) < m.rad + 0.55 and T - o.hit.get(id, -9.0) > 0.5: o.hit[id] = T; strike(m, o.m, o.el, c, {"kb": 1.3 if o.s == "shieldw" else 0.6, "cut": 1} if o.el in [0, 7] else {"kb": 0.6}); sparks(m.p, o.el, 5, 3.0, 26); if snd and o.s in ["shieldw", "vortex"]: snd.play("clang", -9, R.randf_range(0.8, 1.25))
func add_pet(kind: String, el: int, dur: float, m: float, mine: bool, p := Vector2.INF, who := 0) -> void:
	var q: Vector2 = p if p != Vector2.INF and L.clear(p, 0.3) else me.p; pets.append({"k": kind, "el": el, "t": 0.0, "dur": dur, "m": m, "mine": mine, "p": q, "dir": 0, "an": "w", "ft": 0.0, "cd": R.randf(), "who": who, "mv": false, "sh": "H%s1" % (D.BC[S.w] if mine else "s"), "w": S.w if mine else "s"}); fx(4, el, q, 60, 150, 0.6, R.randf(), 1.1, 0); fx(8, el, q, 76, 38, 0.8, 0, 0.55, 0, 0); sfx("holy" if kind != "wolf" else "growl", -4)
func companions(dt: float) -> void:
	for i in range(pets.size() - 1, -1, -1):
		var c: Dictionary = pets[i]; c.t += dt; c.ft += dt; c.cd -= dt
		if c.t > c.dur:
			fx(3, c.el, c.p, 70, 70, 0.4, 0, 0.8, 20); if c.mine and S.keys.has("hounds"): blast(c.p, 2.2, 4.0, 2, true, {"proc": 1, "pop": 120.0})
			pets.remove_at(i); continue
		var ho: Vector2 = me.p if c.mine else (others[c.who].p if others.has(c.who) else c.p); var b = null; var bd := 7.0
		for id in mobs: var q: float = mobs[id].p.distance_to(c.p) - mobs[id].rad; if q < bd and mobs[id].p.distance_to(ho) < 9.0: bd = q; b = mobs[id]
		if c.an == "a" and c.ft > 0.42: c.an = "w"
		if c.an == "a": continue
		var v := Vector2.ZERO
		if b and bd < 1.0:
			if c.cd <= 0.0: c.cd = 0.75; c.an = "a"; c.ft = 0.0; c.dir = dirof(b.p - c.p); var tm: Mob = b; later.append([0.2, func(): if mobs.has(tm.id): fx(1, c.el, tm.p, 64, 64, 0.2, R.randf() * 6, 1.0, 20); if c.mine: strike(tm, c.m * (1.0 + S.pet / 100.0), c.el, c.p, {"kb": 0.4, "slow": 1.0 if c.el == 3 else 0.0})])
			c.mv = false; continue
		if b: v = (b.p - c.p).normalized() * 6.0
		elif ho.distance_to(c.p) > 2.2: v = (ho - c.p).normalized() * minf(7.0, 2.0 + ho.distance_to(c.p))
		if ho.distance_to(c.p) > 13: c.p = ho
		c.mv = v != Vector2.ZERO; if c.mv: c.p = L.slide(c.p, v * dt, 0.25); c.dir = dirof(v)
# ------------------------------------------------------------ show
func sfx(n: String, db := 0.0, p = null, pitch := 0.0) -> void: if snd: snd.play(n, db, pitch, iso(p) - iso(me.p) if p != null else null)
var gates: Array = []; var home_from := {}; var port_t := -1.0; var bar_id := -1; var bar_t := -9.0; var voxt := {}; var many_t := -9.0; var many_n := 0; var beat := 0.0; var hearth_t := 0.0; var evade_t := -9.0
func vox(m: Mob, k: String, db: float) -> void: throat(m.t, m.boss, m.el, m.p, k, db)
func throat(mt: int, mb: int, me_: String, mp: Vector2, k: String, db: float) -> void: # they are dead, not silent
	var key := k + str(mt if mb < 0 else 100 + mb); if T - float(voxt.get(k, -9.0)) < (0.10 if k == "d" else 0.22) or T - float(voxt.get(key, -9.0)) < (0.16 if k == "d" else 0.7): return
	if mb >= 0 and T - float(voxt.get("boss", -99.0)) < 6.5: return # a giant does not chatter
	if mb >= 0: voxt["boss"] = T
	voxt[k] = T; voxt[key] = T; if mb >= 0: sfx("b%da" % mb, db + 5.0, mp, R.randf_range(0.94, 1.05))
	else: sfx("v%d%s" % [mt, k], db, mp, R.randf_range(0.90, 1.12) * (0.80 if me_ != "" else 1.0))
func underfoot(p: Vector2) -> String: # what is under your boots
	if L.kind != "over": return {1: "sdirt", 2: "sice"}.get(int(L.def.st), "sstone")
	var c: Color = L.img.get_pixel(clampi(int(p.x), 0, L.W - 1), clampi(int(p.y), 0, L.H - 1)); if c.g > 0.5: return "sstone"
	if c.r > 0.5: return "sash" if L.area == 3 else "sdirt"
	return ["sgrass", "sleaf", "ssnow", "sash"][L.area]
const LAND := ["blade", "chop", "arrowhit", "arrowhit", "stab", "stab"]
func hitsnd(m: Mob, cr: bool, el: int, w8: float) -> void: # what it is made of answers
	var g: String = m.d().gore; sfx("hghost" if m.t == 6 and m.boss < 0 else {"b": "hit", "o": "hbone", "v": "hchit"}.get(g, "hit"), -6.0 + 5.0 * w8, m.p, R.randf_range(0.94, 1.08) * (0.86 if m.t == 4 or m.boss >= 0 else 1.0) * ({"a": 0.84, "s": 1.0, "d": 1.26, "c": 1.18, "b": 1.12, "x": 0.92, "t": 0.95, "n": 1.15}.get(S.w, 1.0) if el == D.WPN[S.w].el else 0.92)); if cr: sfx("crit", -8.0, m.p)
func airs(dt: float) -> void: # the place itself
	if not snd: return
	snd.px = get_viewport().get_visible_rect().size; snd.z = snd.px.y / vs.y; var foes := 0; for m in mobs.values(): if m.awake and m.p.distance_to(me.p) < 11.0: foes += 1
	snd.heat = move_toward(snd.heat, clampf(foes / 5.0, 0.0, 1.0) if combat > 0.0 else 0.0, dt * (0.9 if combat > 0.0 else 0.22)); hearth_t -= dt
	if hearth_t <= 0.0:
		hearth_t = 0.35; var bd: float = me.p.distance_to(L.hub) if L.kind == "over" else 99.0; var cx := int(me.p.x / 8.0); var cy := int(me.p.y / 8.0)
		for j in range(-1, 2): for i in range(-1, 2): for q in L.chunk.get((cy + j) * 64 + cx + i, PackedInt32Array()): var pr: Array = L.props[q]; if float(pr[4]) > 0.5: bd = minf(bd, me.p.distance_to(Vector2(pr[0], pr[1])) + 1.5)
		snd.hearth = clampf(1.0 - bd / 9.0, 0.0, 1.0) ** 1.4
		if L.kind == "over":
			snd.ambience(["moor", "wood", "snow", "lava"][L.area], 0.0)
			if not bosses_alive.size(): snd.music("hub" if me.p.distance_to(L.hub) < 14.0 else "a%d" % L.area)
		else: snd.ambience("lava" if L.def.boss == 4 else ["crypt", "cave", "ice"][clampi(int(L.def.st), 0, 2)], 0.17)
	if me.hp > 0.0 and me.hp < S.maxhp * 0.30: beat -= dt; if beat <= 0.0: beat = lerpf(0.62, 1.05, me.hp / (S.maxhp * 0.30)); sfx("heart", -7.0); hurtp = 1.0
	hurtp = move_toward(hurtp, 0.0, dt * 1.4); nope_t = maxf(0.0, nope_t - dt)
var hurtp := 0.0; var nope := ""; var nope_t := 0.0
func add_shake(v: float) -> void: shake = minf(14.0, maxf(shake, v))
func say(p: Vector2, t: String, c: Color, big: int, h := 58.0) -> void:
	if texts.size() > 46: texts.pop_front()
	texts.append({"p": iso(p) - Vector2(R.randf_range(-9, 9), h * 0.9), "s": t, "c": c, "b": big, "t": 0.0, "vx": R.randf_range(-16, 16)})
func fx(k: int, el: int, p: Vector2, w: float, h: float, dur: float, ang := 0.0, pw := 1.0, z := 0.0, top := 1, base := 0) -> void:
	if k in [2, 8, 15, 16, 20] and el == 1 and not foe_fx: el = 7 # red on the ground is theirs. yours is gold
	if k == 3: for f in fxs: if f.k == 3 and f.t < 0.12 and (f.p as Vector2).distance_squared_to(p) < 2.2: pw *= 0.72 # never a heap of light, always the last blast
	if k in [2, 3, 5, 9, 16] and fxs.size() > 34: pw *= maxf(0.42, 1.0 - (fxs.size() - 34) * 0.011)
	if fxs.size() < 190: fxs.append({"k": k, "el": el, "p": p, "w": w, "h": h, "t": 0.0, "dur": dur, "ang": fposmod(ang, TAU) / TAU, "pw": pw, "z": z, "top": top, "base": base or k in [4, 9, 14], "fl": k in [2, 5, 7, 8, 10, 15, 16, 17, 18, 19, 20, 25]})
func part(p: Vector2, v: Vector2, z: float, vz: float, life: float, c: Color, k: int) -> void: # k: 0 blood 1 bone dust 2 spark 3 dust
	if pp.size() > 900: return
	pp.append(p); pv.append(v); pz.append(z); pvz.append(vz); pt.append(0.0); pl.append(life); pc.append(c); pk.append(k)
func sparks(p: Vector2, el: int, n: int, v: float, z := 16.0) -> void: for i in n: part(p, Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.3, 1.0) * v, z, R.randf_range(20, 130), R.randf_range(0.3, 0.75), D.ECOL[el], 2)
func dust(p: Vector2, n: int) -> void: for i in n: part(p, Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.3, 1.8), 2, R.randf_range(8, 40), R.randf_range(0.3, 0.7), Color(0.42, 0.37, 0.30, 0.55), 3)
func blood(p: Vector2, d: Vector2, n: int, g: int, z := 26.0) -> void:
	var c: Color = [Color("7c0f0c"), Color("9a8c70"), Color("5c7a1c")][g]
	for i in n: part(p, d.rotated(R.randfn(0, 0.55)) * R.randf_range(0.6, 5.2) + Vector2.from_angle(R.randf() * TAU) * 0.7, z + R.randf_range(-8, 8), R.randf_range(20, 170), 2.0, c.lerp(c.lightened(0.25), R.randf()), 0 if g != 1 else 1)
func gib(p: Vector2, d: Vector2, g: int, h: float) -> void: if gibs.size() < 130: gibs.append({"p": p, "v": d.rotated(R.randfn(0, 0.8)) * R.randf_range(1.0, 5.5), "z": h * R.randf_range(0.2, 0.8), "vz": R.randf_range(70, 250), "t": 0.0, "k": ["gib%d" % [2, 2, 3, 5, 5, 4, 5, 0][R.randi() % 8], "gib%d" % [0, 1, 1, 4, 1, 4][R.randi() % 6], "gib%d" % [2, 5, 5][R.randi() % 3], "gib1", "gib1", "gib%d" % [1, 4, 0][R.randi() % 3]][g], "r": R.randf() * 4, "g": g})
func decal(p: Vector2, s: float, g := 0) -> void:
	var ip := iso(p); for i in range(maxi(0, decals.size() - 46), decals.size()): if (decals[i][0] as Vector2).distance_squared_to(ip) < (420.0 if s > 0.8 else 700.0): return # it runs together
	if g == 1: return
	if decals.size() > 170: decals.pop_front()
	decals.append([iso(p), "bl%d" % (R.randi() % 6 if s > 0.8 else 6 + R.randi() % 4), (Color(1.12, 0.66, 0.68, 0.80) if L.area == 2 and L.kind == "over" else Color(0.90, 0.86, 0.86, 0.88)) if g == 0 else Color(0.5, 1.9, 0.4, 0.7) if false else Color(0.45, 0.75, 0.3, 0.75) if g == 2 else Color.WHITE, T])
func scorch(p: Vector2, r: float) -> void:
	if decals.size() > 170: decals.pop_front()
	for i in 3: decals.append([iso(p) + Vector2(R.randf_range(-14, 14), R.randf_range(-7, 7)) * minf(r, 1.6) * (0.0 if i == 0 else 1.0), "bl%d" % (R.randi() % 6 if i == 0 else 6 + R.randi() % 4), Color(0.13, 0.10, 0.08, 0.30), T]) # singed grass, not a hole
func cracks(p: Vector2, r: float, _el: int) -> void: for i in 3: scorch(p + Vector2.from_angle(i * 1.25) * r * 0.45, r)
func rock(p: Vector2, el: int, d: float) -> void:
	if L.at(int(p.x), int(p.y)) == 1 or rocks.size() > 110: return
	rocks.append({"p": p, "t": -d, "k": "ice%d" % (R.randi() % 3) if el == 3 else "fspk%d" % (R.randi() % 3) if el in [2] else "root" if el == 6 else "spk%d" % (R.randi() % 3), "el": el}); if el == 3: sparks(p, 3, 2, 1.2, 12)
func debris(p: Vector2, el: int, n: int) -> void:
	for i in n:
		if el == 3: rock(p + Vector2.from_angle(R.randf() * TAU) * R.randf_range(0.2, 0.9), 3, 0.0)
		else: sparks(p, el, 5, 3.0)
func skybolt(p: Vector2, el: int) -> void:
	dark(0.6, 0.05); flare(p, 300, el, 2.2); scorch(p, 1.0); for m in mobs.values(): if m.p.distance_to(p) < 1.4: m.shock = 0.3
	fxs.append({"k": -1, "el": el, "a": iso(p) - Vector2(R.randf_range(-50, 50), 300), "b": iso(p), "p": p, "t": 0.0, "dur": 0.28, "s": R.randi(), "top": 1, "z": 0.0, "w": 130.0}); fx(4, el, p, 54, 230, 0.26, 0, 0.8, 0); sfx("thunder", -7); add_shake(3)
func meteor(p: Vector2, r: float, m: float, el: int, mine: bool) -> void: fx(7, 7 if mine else 1, p, r * 62, r * 31, 0.55, 0, 0.7, 0, 0); gibs.append({"p": p - Vector2(2.2, -0.6), "v": Vector2(4.0, -1.1), "z": 330.0, "vz": -600.0, "t": 0.0, "k": "meteor", "r": 0.0, "g": 9}); later.append([0.55, func(): blast(p, r, m, el, mine, {"kb": 1.2, "pop": 190.0}); fx(16, el, p, r * 84, r * 42, 3.0, R.randf(), 1.2, 0); punch(Vector2(0.6, 0.6), 6.0); if snd: snd.play("heavy", -3, R.randf_range(0.85, 1.1))])
func ghosttrail(a: Vector2, b: Vector2, el: int) -> void:
	for i in 5: corpses.append({"p": a.lerp(b, i / 5.0), "v": Vector2.ZERO, "k": "", "w": S.w, "lk": lk, "d": me.get("dir", 0), "t": 0.0, "ghost": 0.10 + i * 0.05, "el": el})
	var s := iso(b - a); fxs.append({"k": 11, "el": el, "p": a.lerp(b, 0.5), "w": maxf(s.length() * 1.15, 40.0), "h": 40.0, "t": 0.0, "dur": 0.25, "ang": 0.0, "pw": 1.1, "z": 24.0, "top": 1, "base": 0, "fl": false, "rot": s.angle()})
func effects(dt: float) -> void:
	for i in range(fxs.size() - 1, -1, -1): fxs[i].t += dt; if fxs[i].t >= fxs[i].dur: fxs.remove_at(i)
	for i in range(texts.size() - 1, -1, -1): texts[i].t += dt; if texts[i].t > (1.0 if texts[i].b else 0.75): texts.remove_at(i)
	for i in range(rocks.size() - 1, -1, -1): rocks[i].t += dt; if rocks[i].t > 1.0: rocks.remove_at(i)
	for i in range(corpses.size() - 1, -1, -1):
		var c: Dictionary = corpses[i]; c.t += dt; var st: String = c.get("st", ""); var gh: bool = c.has("ghost")
		if not gh and (c.z > 0.0 or c.vz > 0.0):
			c.z += c.vz * dt; c.vz -= 780.0 * dt
			if c.z <= 0.0:
				c.z = 0.0
				if c.vz < -90.0: decal(c.p, 0.7, c.g); dust(c.p, 5); if snd: snd.play("thud", -15, 1.2)
				c.vz = -c.vz * 0.32 if c.vz < -170.0 else 0.0
		if (c.v as Vector2).length_squared() > 0.05:
			var was: Vector2 = c.p; c.p = L.slide(c.p, c.v * dt, 0.2)
			if (c.v as Vector2).length() > 4.0 and was.distance_to(c.p) < (c.v as Vector2).length() * dt * 0.35 and not gh: blood(c.p, -(c.v as Vector2).normalized(), 12, c.g, 26); decal(c.p, 0.9, c.g); c.v *= -0.25; if snd: snd.play("splat", -8)
			c.v *= exp(-dt * (6.0 if gh or c.z <= 0.0 else 1.6))
			if st in ["", "cut"] and not gh and int(c.t * 20) != int((c.t - dt) * 20) and (c.v as Vector2).length() > 1.4: decal(c.p, 0.4, c.g)
		match st:
			"ice":
				if c.t > 0.24:
					for k in 8: gibs.append({"p": c.p, "v": Vector2.from_angle(R.randf() * TAU) * R.randf_range(1.0, 5.0) + c.v, "z": c.h * R.randf_range(0.1, 0.9), "vz": R.randf_range(60, 230), "t": 4.0, "k": "gib6", "r": R.randf() * 4, "g": 5})
					sparks(c.p, 3, 14, 3.2, c.h * 0.5); ring(c.p, 60, 2.0); if snd: snd.play("shatter", -5, R.randf_range(0.9, 1.15) + minf(chn, 10) * 0.03)
					c.t = 99.0
			"ash":
				if c.t < 1.0 and R.randf() < dt * 34.0: var y: float = c.h * (1.0 - clampf((c.t - 0.22) / 0.75, 0, 1)); part(c.p + Vector2(R.randf_range(-0.2, 0.2), R.randf_range(-0.2, 0.2)), Vector2(0.7, -0.5), y, R.randf_range(20, 70), 0.7, D.ECOL[2] if R.randf() < 0.45 else Color(0.16, 0.14, 0.13), 2 if R.randf() < 0.45 else 3)
				if c.t > 0.5 and c.t - dt <= 0.5: scorch(c.p, 0.8); dust(c.p, 4)
			"jolt": if c.t < 1.6 and R.randf() < dt * 12.0: part(c.p, Vector2(0.3, -0.3), c.h * 0.4, 34, 0.9, Color(0.3, 0.3, 0.34, 0.5), 3)
			"soul":
				if R.randf() < dt * 40.0: part(c.p + Vector2(R.randf_range(-0.25, 0.25), 0), Vector2.ZERO, c.h * R.randf(), 110, 0.6, D.ECOL[5], 2)
				if c.t > 0.75: c.t = 99.0; decals.append([iso(c.p), "bl%d" % (6 + R.randi() % 4), Color(0.20, 0.10, 0.26, 0.6), T])
			"light":
				if c.t < 0.6 and R.randf() < dt * 46.0: part(c.p + Vector2(R.randf_range(-0.25, 0.25), 0), Vector2.ZERO, c.h * maxf(0.15, 1.0 - c.t / 0.5), 80, 0.7, D.ECOL[7], 2)
			"melt":
				if R.randf() < dt * 18.0: part(c.p + Vector2(R.randf_range(-0.35, 0.35), R.randf_range(-0.35, 0.35)), Vector2.ZERO, 3, 30, 0.5, D.ECOL[6], 2)
				if c.t > 0.3 and c.t - dt <= 0.3: decal(c.p, 1.2, 2)
				if c.t > 0.85: c.t = 99.0
			"cut": if c.t < 0.5 and c.t > 0.12 and c.g != 1 and R.randf() < dt * 60.0: part(c.p, Vector2(R.randf_range(-0.8, 0.8), R.randf_range(-0.8, 0.8)), c.h * 0.5, R.randf_range(60, 150), 1.6, Color("8c120e") if c.g == 0 else Color("5c7a1c"), 0)
		if c.t > (c.ghost if gh else 26.0): corpses.remove_at(i)
	for i in range(gibs.size() - 1, -1, -1):
		var g: Dictionary = gibs[i]; g.t += dt; g.z += g.vz * dt
		if g.k in ["arrow", "meteor"]:
			g.p += g.v * dt; if g.k == "meteor": part(g.p, Vector2.ZERO, g.z, 20, 0.5, D.ECOL[2], 2)
			if g.z <= 0.0: if g.k == "arrow" and g.t < 5: g.z = 0.0; g.vz = 0.0; g.v = Vector2.ZERO; g.t = maxf(g.t, 4.4); 
			if g.k == "meteor" and g.z <= 0.0 or g.t > 5.0: gibs.remove_at(i)
			continue
		if g.z > 0.0 or g.vz > 0: g.vz -= 620 * dt; g.p = L.slide(g.p, g.v * dt, 0.1); g.r += dt * 14
		if g.z <= 0.0 and g.vz < 0: g.z = 0.0; g.vz = -g.vz * 0.35 if g.vz < -90 else 0.0; g.v *= 0.45; if g.vz > 0 and g.g != 1 and g.g < 3: decal(g.p, 0.5, g.g)
		if g.t > 9.0: gibs.remove_at(i)
	var goal := Vector2(vs.x * 0.5 + 122, vs.y - 40) + cam
	for i in range(wisps.size() - 1, -1, -1):
		var w: Dictionary = wisps[i]; w.t += dt; var to: Vector2 = goal - w.p; w.v = (w.v as Vector2).lerp(to.normalized() * (150 + w.t * 620), 1.0 - exp(-dt * 3.4)); w.p += w.v * dt; if to.length() < 24 or w.t > 1.6: wisps.remove_at(i)
	var n := pp.size(); var i := 0
	while i < n:
		pt[i] += dt; var k := pk[i]; pz[i] += pvz[i] * dt; pp[i] += pv[i] * dt
		if k < 2: pvz[i] -= 560 * dt
		elif k == 2: pvz[i] -= 70 * dt; pv[i] *= 1.0 - 1.6 * dt
		else: pvz[i] *= 1.0 - 3 * dt
		if pt[i] > pl[i] or (pz[i] < 0.0 and k < 2):
			if k == 0 and pz[i] < 0.0 and R.randf() < 0.22: decals.append([iso(pp[i]), "bl%d" % (6 + R.randi() % 4), Color(0.8, 0.8, 0.8, 0.75) if pc[i].r > pc[i].g else Color(0.45, 0.75, 0.3, 0.7), T]); if decals.size() > 170: decals.pop_front()
			n -= 1; pp[i] = pp[n]; pv[i] = pv[n]; pz[i] = pz[n]; pvz[i] = pvz[n]; pt[i] = pt[n]; pl[i] = pl[n]; pc[i] = pc[n]; pk[i] = pk[n]; continue
		i += 1
	if n < pp.size(): for a in [pp, pv, pz, pvz, pt, pl, pc, pk]: a.resize(n)
	pp.resize(n); pv.resize(n); pz.resize(n); pvz.resize(n); pt.resize(n); pl.resize(n); pc.resize(n); pk.resize(n)
var dayk := 1.0
func lights() -> void:
	var l: Array = []; var c: Array = []; var fl := 0.94 + 0.06 * sin(T * 9.0) * sin(T * 5.3); var dun = L.kind == "dun"
	var add := func(p: Vector2, r: float, i: float, col: Color): if l.size() < 40: l.append(Vector4(p.x, p.y, r, i)); c.append(Vector4(col.r, col.g, col.b, 1))
	if not attract: add.call(iso(me.p) - Vector2(0, 10), (190.0 if L.mods.has("dark") else 330.0) if dun else 240.0, (0.98 if dun else 0.14) * fl * (1.0 - dim * 0.15), Color(1.0, 0.84, 0.62))
	for id in others: add.call(iso(others[id].p), 260.0, 0.8, Color(1.0, 0.84, 0.62))
	for q in flares: add.call(q.p, q.r, q.k * minf(1.0, q.t / 0.10), q.c)
	for f in fxs: if f.t >= 0 and f.k < 16 and l.size() < 26: var k: float = 1.0 - f.t / f.dur; add.call(iso(f.p), maxf(f.w, 60.0) * 1.2, 0.95 * k * f.get("pw", 1.0), D.ECOL[f.el] if f.el else Color(0.6, 0.6, 0.65))
	for s in shots: if l.size() < 32 and s.k != "arrow" and s.k != "knife": add.call(iso(s.p), 95.0, 0.7, D.ECOL[s.el])
	for m in mobs.values(): if m.boss >= 0 and l.size() < 30: var hot_: bool = m.hp < m.mhp * 0.5; add.call(iso(m.p) - Vector2(0, 40), 270.0, (0.62 if hot_ else 0.42) * fl, D.ECOL[m.d().el].lerp(Color(1.0, 0.9, 0.78), 0.35 if hot_ else 0.6))
	for z in zones: if l.size() < 34: add.call(iso(z.p), z.r * 80.0, 0.7, D.ECOL[z.el])
	for t in teles: if l.size() < 36: add.call(iso(t.p), t.r * 70.0, 0.7, Color(1, 0.35, 0.25))
	for o in loot: if l.size() < 38 and o.it.size() and int(o.it.r) >= 2: add.call(iso(o.p), 90.0 + 50.0 * (int(o.it.r) - 2), 0.6, D.RCOL[int(o.it.r)])
	var a: Array = lit_list()
	for q in a: if l.size() < 40: add.call(q[0], q[1], q[2] * (0.9 + 0.1 * sin(T * 11.0 + q[0].x)) * (1.0 - dim * 0.7), q[3])
	var L4 := PackedVector4Array(l); var C4 := PackedVector4Array(c); var n := l.size(); L4.resize(40); C4.resize(40)
	lm.set_shader_parameter("n", n); lm.set_shader_parameter("li", L4); lm.set_shader_parameter("co", C4)
	var am := Color(L.def.amb[0], L.def.amb[1], L.def.amb[2]); var sn := Color.BLACK; var md_ := 0
	if L.kind == "over": var sk: Dictionary = D.SKY[L.area]; var z: int = clampi(L.zone_at(me.p), 0, 2); am = sk.z[z]; sn = sk.sun[z]; md_ = sk.m; dayk = lerpf(dayk, sk.day[z], 0.02 if skya.a > 0.0 else 1.0)
	else: dayk = 1.0
	var k := minf(1.0, 0.016 * 0.9) if skya.a > 0.0 else 1.0; skya = skya.lerp(am, k); skya.a = 1.0; skys = skys.lerp(sn, k) # walk into another country and the light follows
	lm.set_shader_parameter("amb", Vector3(skya.r, skya.g, skya.b)); lm.set_shader_parameter("sun", Vector3(skys.r, skys.g, skys.b)); lm.set_shader_parameter("mood", md_); lm.set_shader_parameter("t", T); lm.set_shader_parameter("hush", (0.82 if ultt > 4.6 else 1.0) * (1.0 - dim * 0.34)); gm.set_shader_parameter("day", dayk); mm.set_shader_parameter("day", dayk); gm.set_shader_parameter("sky", Vector3(skya.r + skys.r * 0.25, skya.g + skys.g * 0.25, skya.b + skys.b * 0.25))
func weather(ci: Node2D) -> void: # what the wind carries, worked out from the clock so it costs nothing to remember
	if L.kind != "over": return
	var a: String = D.SKY[L.area].air; var n: int = {"leaf": 30, "snow": 90, "ember": 46, "mote": 26}[a]
	for i in n:
		var h := fposmod(sin(i * 12.9898) * 43758.5453, 1.0); var h2 := fposmod(sin(i * 78.233) * 24634.6345, 1.0); var v := Vector2.ZERO; var par := 0.75 + h2 * 0.6
		match a:
			"leaf": v = Vector2(26.0 + h * 22.0, 20.0 + h2 * 16.0)
			"snow": v = Vector2(-16.0 - h * 14.0, 34.0 + h2 * 30.0)
			"ember": v = Vector2(10.0 + h * 12.0, -22.0 - h2 * 26.0)
			_: v = Vector2(6.0 + h * 5.0, -2.0 + h2 * 4.0)
		var p := Vector2(h * 1900.0, h2 * 1300.0) + v * (T + h * 90.0) - cam * par; p.x += sin(T * (0.8 + h) + i) * (14.0 if a == "leaf" else 7.0); p = Vector2(fposmod(p.x, vs.x + 40.0) - 20.0, fposmod(p.y, vs.y + 40.0) - 20.0).floor()
		match a:
			"leaf": var f := sin(T * (2.0 + h * 2.0) + i * 1.7); ci.draw_rect(Rect2(p, Vector2(3 if absf(f) > 0.4 else 2, 2 if f > 0.0 else 1)), [Color(0.72, 0.33, 0.10), Color(0.80, 0.50, 0.14), Color(0.55, 0.18, 0.09), Color(0.70, 0.58, 0.20)][i % 4])
			"snow": ci.draw_rect(Rect2(p, Vector2(2, 2) if h > 0.6 else Vector2(1, 1)), Color(0.92, 0.96, 1.0, 0.85))
			"ember": ci.draw_rect(Rect2(p, Vector2(2, 2) if h > 0.75 else Vector2(1, 1)), Color(1.3, 0.55 + h2 * 0.3, 0.16, 0.45 + 0.55 * sin(T * (3.0 + h * 4.0) + i)) if i % 3 else Color(0.30, 0.27, 0.26, 0.7))
			_: ci.draw_rect(Rect2(p, Vector2(1, 1)), Color(1.0, 0.95, 0.70, 0.25 + 0.5 * maxf(0.0, sin(T * (0.7 + h) + i))))
var litc: Array = []; var litt := -1.0
func lit_list() -> Array:
	if T - litt < 0.25 and T >= litt: return litc
	litt = T; litc = []; var c := cam + vs / 2; var o: Array = []
	for i in vis(): var p: Array = L.props[i]; if p[4] > 0.0: var q := iso(Vector2(p[0], p[1])); o.append([q - Vector2(0, 14), 250.0 if p[2] != "campfire" else 380.0, 0.85 * p[4], Color(1.0, 0.70, 0.42)])
	if L.kind == "dun": for w in torches(): o.append([w, 200.0, 0.75, Color(1.0, 0.69, 0.40)])
	if L.kind == "dun" and L.theme < 0 and int(L.def.boss) in [2, 4]: var hq := iso(L.boss_at); if absf(hq.x - c.x) < vs.x and absf(hq.y - c.y) < vs.y: o.append([hq, 230.0, 0.62, Color(1.0, 0.45, 0.18) if int(L.def.boss) == 4 else Color(0.55, 0.78, 1.0)])
	for g in gates: var q := iso(g.p); o.append([q - Vector2(0, 34), 190.0 * float(g.o), 0.85, Color(0.45, 0.62, 1.0)])
	for b in L.objs: if b.k in ["rune", "gate", "exit", "deeper"] and not b.has("gone"): var q := iso(Vector2(b.x, b.y)); if absf(q.x - c.x) < vs.x and absf(q.y - c.y) < vs.y: o.append([q - Vector2(0, 14), 120.0, 0.5, Color(0.45, 0.7, 1.0)])
	o.sort_custom(func(x, y): return x[0].distance_squared_to(c) < y[0].distance_squared_to(c)); litc = o.slice(0, 16); return litc
func torches() -> Array:
	var o: Array = []; var a := uniso(cam); var c := uniso(cam + vs / 2)
	for y in range(int(c.y) - 14, int(c.y) + 14): for x in range(int(c.x) - 14, int(c.x) + 14): if x >= 0 and y >= 0 and x < L.W and y < L.H and L.walls[y * L.W + x] == 3 and L.def.st == 0: o.append(iso(Vector2(x + 1.2, y + 1.2)) - Vector2(0, 14))
	return o
func vis() -> Array: # prop indices in the chunks on screen
	var o: Array = []; var c := uniso(cam + vs / 2 + Vector2(0, 30)); var r := (vs.x / 64.0 + vs.y / 32.0) * 0.5 + 3
	for y in range(int((c.y - r) / 8.0), int((c.y + r) / 8.0) + 1): for x in range(int((c.x - r) / 8.0), int((c.x + r) / 8.0) + 1): if L.chunk.has(y * 64 + x) and x >= 0: o.append_array(Array(L.chunk[y * 64 + x]))
	return o
# ------------------------------------------------------------ painting
func spr(ci: CanvasItem, n: String, s: Vector2, m := Color.WHITE) -> void:
	var e = A.get(n); if e == null or e[0] == null: return
	ci.draw_texture_rect_region(e[0], Rect2(s.x - e[2], s.y - e[3], e[1].size.x, e[1].size.y), e[1], m)
func slab_(ci: CanvasItem, n: String, s: Vector2, m: Color, f0: float, f1: float, sx := 1.0, sy := 1.0) -> void: # part of a sprite, from row f0 to row f1, squeezed about its feet
	var e = A.get(n); if e == null: return
	var z: Vector2 = e[1].size; var a := floorf(z.y * f0); var b := floorf(z.y * f1); if b <= a: return
	ci.draw_texture_rect_region(e[0], Rect2(s.x - e[2] * sx, s.y - (e[3] - a) * sy, z.x * sx, (b - a) * sy), Rect2(e[1].position + Vector2(0, a), Vector2(z.x, b - a)), m)
func corpse(ci: CanvasItem, c: Dictionary, q: Vector2) -> void:
	var st: String = c.get("st", ""); var n := "%s_w%d_0" % [c.k, c.d]; var k: float = c.t
	match st:
		"cut":
			var e = A.get(n); if e == null: return
			var w: float = (e[3] - c.h * 0.50) / e[1].size.y; var u: float = maxf(0.0, k - 0.10); var ink := Color(0.86, 0.80, 0.78); ink.a = clampf((26.0 - k) / 4.0, 0, 1)
			if k < 0.10: spr(ci, n, q, md(7, 1.0 if k < 0.05 else 0.4)); return
			var fall := clampf((u - 0.22) / 0.30, 0, 1); fall *= fall; ci.draw_set_transform(q, -c.s * fall * 1.35); slab_(ci, n, Vector2.ZERO, ink * (1.0 - 0.3 * fall) if fall > 0 else ink, w, 1.0, 1.0, 1.0 - fall * 0.35)
			var fly := minf(u, 0.62); var y := maxf(-2.0, c.h * 0.5 + 190.0 * fly - 640.0 * fly * fly); var pos := q + Vector2(c.s * fly * 74.0, -y + 8.0 * c.r); ci.draw_set_transform(pos, c.s * minf(fly * 5.2, 1.75 + c.r * 1.2)); slab_(ci, n, Vector2(0, c.h * 0.68), ink, 0.0, w); ci.draw_set_transform(Vector2.ZERO, 0)
		"ice": spr(ci, n, q + Vector2(R.randi_range(-1, 1) if k > 0.12 else 0, 0), md(3))
		"ash": # it burns off him on the way down, and what is left is black
			var an := "%s_d%d_%d" % [c.k, c.d, mini(7, int(k * 15.0))]; var hk := Color(0.25, 0.20, 0.18); hk.a = clampf((26.0 - k) / 4.0, 0, 1); spr(ci, an, q, hk)
			if k < 0.95: spr(ci, an, q, md(1, clampf((k - 0.15) / 0.80, 0, 1)))
		"jolt":
			if k < 0.30: spr(ci, n, q + Vector2(R.randi_range(-2, 2), 0), md(4, float(int(k * 30) % 2)))
			else: var mc := Color(0.42, 0.40, 0.45); mc.a = clampf((26.0 - k) / 4.0, 0, 1); spr(ci, "%s_d%d_%d" % [c.k, c.d, mini(7, int((k - 0.30) * 18.0))], q, mc)
		"soul": # folds up and is dragged under
			var f := clampf(k / 0.72, 0.0, 1.0); var dn := "%s_d%d_%d" % [c.k, c.d, mini(5, int(k * 16.0))]; slab_(ci, dn, q + Vector2(sin(k * 34.0) * 2.0 * (1.0 - f), 3.0 * f), md(6, 0.55 + 0.45 * f, 1.0 - smoothstep(0.72, 1.0, f)), 0.0, 1.0, 1.0 - 0.30 * f, 1.0 - 0.80 * f * f)
		"light": # the gold goes out of him, the rest stays where it fell
			var an := "%s_d%d_%d" % [c.k, c.d, mini(7, int(k * 15.0))]; var lk := Color(0.90, 0.84, 0.72); lk.a = clampf((26.0 - k) / 4.0, 0, 1); spr(ci, an, q, lk)
			if k < 0.8: spr(ci, an, q, md(5, clampf((k - 0.08) / 0.70, 0, 1)))
		"melt": var f := clampf(k / 0.85, 0, 1); f = f * f * (3 - 2 * f); slab_(ci, n, q + Vector2(0, 2.0 * f), md(2, 1.0, 1.0 - clampf((k - 0.6) / 0.25, 0, 1)), 0.0, 1.0, 1.0 + 0.55 * f, 1.0 - 0.88 * f)
		_: var mc := Color(0.8, 0.95, 1.2) if c.frz else Color(0.82, 0.78, 0.76); mc.a = clampf((26.0 - k) / 4.0, 0, 1); spr(ci, "%s_d%d_%d" % [c.k, c.d, mini(7, int(k * 18.0))], q - Vector2(0, roundf(c.z)), mc)
func md(k: int, v := 1.0, a := 1.0) -> Color: return Color(v, a, 0.0, 1.0 + k * 0.05) # 1 char 2 venom 3 frost 4 bones 5 gold 6 void 7 struck 8 leader 9 alight
const SH := Color(0, 0, 0, 0.42)
func shadow(ci: CanvasItem, n: String, s: Vector2, m := SH) -> void:
	var e = A.get(n); if e == null or e[0] == null: return
	var out = L.kind == "over"; if out and m == SH: m = Color(0.02, 0.03, 0.09, 0.50)
	ci.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-1.02, 0.42) if out else Vector2(-0.72, 0.36), s)); ci.draw_texture_rect_region(e[0], Rect2(-e[2], -e[3], e[1].size.x, e[1].size.y), e[1], m)
func hero_frame(sh: String, w: String, an: String, dir: int, ft: float, adur: float) -> String:
	match an:
		"w": return "%s_w%d_%d" % [sh, dir, int(ft * 17.0) % 12]
		"s": var q := int(T * 42.0) % 16; return "%s_s%d_%d" % [sh, q / 2, q % 2] # low, wide, the blade at the end of the arm
		"b": return "%s_b%d_%d" % [sh, dir, pose(HSB if w in ["t", "n"] else HSA, ft / maxf(adur, 0.05))] # the way back is a blow too
		"a": return "%s_a%d_%d" % [sh, dir, pose(HSB if w in ["b", "x", "t", "n"] else HSA, ft / maxf(adur, 0.05))]
		"f": return "%s_%s%d_%d" % [sh, "b" if w in ["d", "c"] else "a", dir, pose(HFB if w in ["b", "x", "t", "n"] else HFA, ft / maxf(adur, 0.05))] # up, held, and all of it at once
		"d": return "%s_d%d_%d" % [sh, dir, mini(7, int(ft * 11.0))]
	return "%s_i%d_%d" % [sh, dir, int(ft * 5.0) % 6]
func body_(ci: CanvasItem, m: Mob, u: Vector2, c: Color) -> void: # a lord breathes, gives under a heavy blow, sags on his knees and pushes himself up again. the same picture, moved
	var lean := 0.0; var tall := 1.0; var fat := 1.0
	if m.stun > 0.0:
		var into := m.stun0 - m.stun; var low := maxf(0.0, into - 0.34)
		if into < 0.34: lean = -0.10 * sin(PI * into / 0.34)
		else: tall = (0.90 if m.boss == 1 else 0.95) + 0.026 * sin(low * 6.2) - 0.13 * exp(-low * 8.0) * cos(low * 19.0); lean = 0.016 * sin(low * 3.1) + 0.05 * exp(-low * 6.0); fat = 2.0 - tall # breath by breath
		if low > 0.7 and m.stun > 0.6 and fposmod(low, 1.1) < 0.22: lean += 0.010 * sin(T * 60.0); tall += 0.03 * sin(PI * fposmod(low, 1.1) / 0.22) # he tries to get up, and does not
		if m.stun < 0.42: var up := 1.0 - m.stun / 0.42; tall = lerpf(tall, 1.0, up) + 0.06 * sin(up * PI); fat = 2.0 - tall
	else:
		if m.flin > 0.0: var f := sin(PI * pow(1.0 - m.flin / 0.30, 0.55)); lean = 0.17 * f * m.fldir; tall -= 0.050 * f; fat += 0.030 * f
		elif m.setp > 0.0: lean = 0.014 * sin(T * 38.0)
		elif not m.mv and m.an != "a": tall = 1.0 + 0.012 * sin(T * 2.4); fat = 2.0 - tall
	if lean == 0.0 and tall == 1.0: spr(ci, mob_frame(m), u, c); return
	ci.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-lean, 1), u.round())); slab_(ci, mob_frame(m), Vector2.ZERO, c, 0.0, 1.0, fat, tall); ci.draw_set_transform_matrix(Transform2D.IDENTITY)
const HSA := [0.0, 0.05, 0.10, 0.23, 0.265, 0.30, 0.42, 0.60, 0.77, 0.90]
const HSB := [0.0, 0.05, 0.10, 0.15, 0.21, 0.30, 0.42, 0.60, 0.77, 0.90]
const HFA := [0.0, 0.05, 0.11, 0.355, 0.39, 0.42, 0.60, 0.74, 0.86, 0.94]
const HFB := [0.0, 0.05, 0.11, 0.18, 0.27, 0.42, 0.58, 0.72, 0.85, 0.94]
const SWB := [0.0, 0.07, 0.15, 0.24, 0.41, 0.445, 0.48, 0.56, 0.68, 0.79, 0.87, 0.94] # when each picture of a blow begins: slow up, held, down like a door, slow out of it
const SWM := [0.0, 0.09, 0.19, 0.41, 0.445, 0.49, 0.58, 0.70, 0.82, 0.91]
const SWA := [0.0, 0.08, 0.16, 0.25, 0.42, 0.465, 0.55, 0.68, 0.81, 0.91]
const SWR := [0.0, 0.08, 0.16, 0.24, 0.33, 0.50, 0.58, 0.70, 0.82, 0.92]
static func pose(l: Array, x: float) -> int:
	var n := 0; for i in l.size(): if x >= l[i]: n = i
	return n
func mob_frame(m: Mob) -> String:
	if m.stg > 0.0 and m.boss < 0 and (m.an != "a" or m.fired): return "%s_d%d_%d" % [m.key(), m.dir, 1 if m.stg > 0.05 else 0] # it rocks back
	if m.boss >= 0 and m.stun > 0.0: # thrown back, then down over his own weapon, then up off it
		var into := m.stun0 - m.stun; var side := 1 if m.dir in [0, 1, 2, 3] else 7
		if into < 0.24: return "%s_d%d_%d" % [m.key(), side, 0 if into < 0.06 else 1 if into < 0.13 or into > 0.20 else 2]
		return "%s_a%d_%d" % [m.key(), side, 5 if into < 0.29 else 6 if into < 0.34 else 7 if m.stun > 0.42 else 8 if m.stun > 0.30 else 9 if m.stun > 0.20 else 10 if m.stun > 0.10 else 11]
	if m.an == "a": var lk: float = m.ft / (0.95 if m.boss >= 0 or m.t == 4 else 0.62); return "%s_a%d_%d" % [m.key(), m.dir, pose(SWB if m.boss >= 0 else SWM if m.t in [0, 4, 7] else SWR if m.t == 1 else SWA, lk)]
	var sp: float = m.d().sp; return "%s_w%d_%d" % [m.key(), m.dir, int(m.ft * (5.2 + sp * 3.1)) % 10] if m.mv else "%s_i%d_%d" % [m.key(), m.dir, int(m.ft * 5.0 + m.id * 1.7) % 6]
func on(s: Vector2, mx := 130.0, my := 170.0) -> bool: return s.x > -mx and s.y > -40 and s.x < vs.x + mx and s.y < vs.y + my
var vlist: Array = []
func draw_under() -> void:
	if L == null: return
	var ci: Node2D = lay.under; vlist = vis()
	if L.kind == "dun" and L.theme < 0: # his own mark, in the middle of his own floor. it burns before the worst of him, and it stays lit once he is angry
		var hs_ := (iso(L.boss_at) - cam).round(); var hb_ := int(L.def.boss); var bm: Mob = null
		for bq in bosses_alive.values(): bm = bq
		if on(hs_, 230, 130):
			var tl := 0.78 if bm == null or not bm.awake else 1.75 + 0.75 * sin(T * 15.0) if T - set_t < 3.4 else 1.35 + 0.12 * sin(T * 5.0) if bm.ph > 0 or bm.hp < bm.mhp * 0.5 else 0.95
			var hot_: float = tl * (2.3 + 0.35 * sin(T * 1.7) + 0.15 * sin(T * 4.3) if hb_ == 4 else [2.1 + 0.18 * sin(T * 1.1), 2.5, 1.0, 1.9][hb_])
			ci.draw_texture_rect_region(floors, Rect2(hs_ - Vector2(208, 104), Vector2(416, 208)), Rect2(0, hb_ * 208, 416, 208), Color(hot_, hot_, hot_))
	for q in L.marks: var ms_ := (iso(Vector2(q[0], q[1])) - cam).round(); if on(ms_, 130, 80): ci.draw_texture_rect_region(marks_, Rect2(ms_ - Vector2(104, 52), Vector2(208, 104)), Rect2(0, int(q[2]) * 104, 208, 104), Color(1.5, 1.5, 1.5))
	for d in decals: var s: Vector2 = d[0] - cam; if on(s, 60, 40): var c: Color = d[2]; c.a *= clampf(3.0 - (T - d[3]) / 14.0, 0, 1); var e = A[d[1]]; var h := fposmod(d[0].x * 0.137 + d[0].y * 0.311, 1.0); var k := 0.70 + h * 0.62; var z = (e[1].size * Vector2(k, k * (0.8 + fposmod(h * 7.0, 1.0) * 0.4))).round(); ci.draw_texture_rect_region(e[0], Rect2((s - z / 2).round(), Vector2(z.x * (-1.0 if fposmod(h * 13.0, 1.0) > 0.5 else 1.0), z.y)), e[1], c)
	for i in vlist:
		var p: Array = L.props[i]; var s := iso(Vector2(p[0], p[1])) - cam
		if on(s) and not p[2] in ["longhouse", "tent", "barrow", "cavern", "wagon", "forge", "skulls", "skulls1", "skulls2", "palx", "paly", "prow", "kiln"]: shadow(ci, p[2], s)
	for m in mobs.values(): var s := iso(m.p) - cam; if on(s): shadow(ci, mob_frame(m), s)
	for c in pets: shadow(ci, pet_frame(c), iso(c.p) - cam, Color(0, 0, 0, 0.2))
	for id in others: var o: Dictionary = others[id]; wear(ci, o.w, o.get("lk", LK1), hero_frame("", o.w, o.an, o.dir, o.ft, 0.4), iso(o.p) - cam, SH, true)
	for g in guests: wear(ci, g.w, g.get("lk", LK1), hero_frame("", g.w, g.an, g.dir, T + g.p.x, 0.5), iso(g.p) - cam, SH, true)
	if me.hp > 0 and not attract: wear(ci, S.w, lk, hero_frame("", S.w, me.an, me.dir, me.ft, me.adur), iso(me.p) - cam, SH, true)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	for m in mobs.values(): var s := iso(m.p) - cam; if on(s) and m.z < 4.0: foot_pool(ci, s, 9.0 + float(m.rad) * 14.0) # feet that touch the ground
	if me.hp > 0 and not attract and me.z < 4.0: foot_pool(ci, iso(me.p) - cam, 14.0)
	for o in others.values(): if o.et > 0.0: o.et -= 0.016
	for g in gibs: if g.z > 1 and g.k != "arrow": var s := iso(g.p) - cam; oval(ci, s, 3.0, 0.7 * clampf((9.0 - g.t) / 2.0, 0.0, 1.0))
	for o in loot: var s := iso(o.p) - cam; if on(s): oval(ci, s, 6.0 - clampf(o.get("z", 0.0) * 0.06, 0.0, 3.0), 0.8)
var ell_ := PackedVector2Array()
func foot_pool(ci: CanvasItem, c: Vector2, rx: float) -> void: # the dark that gathers under a body
	if ell_.is_empty(): for k in 14: ell_.append(Vector2.from_angle(k * TAU / 14.0))
	for k in 3: var r: float = rx * float([1.0, 0.76, 0.50][k]); ci.draw_set_transform(c, 0.0, Vector2(r, r * 0.44)); ci.draw_colored_polygon(ell_, Color(0.01, 0.01, 0.03, 0.20))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
func oval(ci: CanvasItem, c: Vector2, rx: float, a: float) -> void: # a soft little shadow, never a box
	c = c.round()
	for j in 4: var k: float = [1.0, 0.82, 0.55, 0.0][j]; if j < 3: ci.draw_rect(Rect2(c.x - roundf(rx * k), c.y - 1.0 - j, roundf(rx * k) * 2.0, 1.0 + j * 2.0 if j else 1.0), Color(0, 0, 0, a * 0.42))
func pet_frame(c: Dictionary) -> String:
	if c.k == "wolf": return "M2_a%d_%d" % [c.dir, mini(9, int(c.ft / 0.42 * 10))] if c.an == "a" else "M2_w%d_%d" % [c.dir, int(c.ft * 15) % 10] if c.mv else "M2_i%d_%d" % [c.dir, int(c.ft * 5) % 6]
	fetch("hb_%s1" % D.WC[c.get("w", "s")]); return hero_frame(c.sh, S.w, "a" if c.an == "a" else ("w" if c.mv else "i"), c.dir, c.ft, 0.42)
const FAM := [Color(0.98, 1.00, 1.04), Color(0.98, 0.99, 0.98), Color(1.04, 0.98, 0.90), Color(0.94, 0.92, 0.95), Color(0.92, 1.02, 0.94), Color(1.06, 0.96, 0.88), Color(0.98, 1.13, 1.12), Color(1.06, 1.0, 0.95), Color(1.12, 1.06, 1.0)] # each kin has a colour of its own, so you know what is coming
var armt := 1
func buzz(ms: int) -> void: if OS.has_feature("mobile") and opt("shake") > 0.0: Input.vibrate_handheld(ms)
func draw_main() -> void:
	if L == null: return
	var ci: Node2D = lay.main; var K: Array = []; var hs := iso(me.p); var tint := Color("ffffff") if L.kind == "over" else Color(L.def.tint)
	for i in vlist: var p: Array = L.props[i]; var s := iso(Vector2(p[0], p[1])); var q := s - cam; if on(q, 190, 190): K.append([s.y + (-26.0 if p[2] in ["barrow", "cavern"] else 0.0), 0, p[2], q, s])
	for o in L.objs: if not o.has("gone") and o.n != "": var s := iso(Vector2(o.x, o.y)); var q := s - cam; if on(q): K.append([s.y - (30.0 if o.n == "gate" else 0.0), 1, o, q])
	if L.kind == "dun":
		var c := uniso(cam + Vector2(vs.x / 2, 0)); var rows := int(vs.y / 16.0) + 9; var cols := int(vs.x / 128.0) + 2; var bx := int(floor(c.x)); var by := int(floor(c.y))
		for v in range(-1, rows): for u in range(-cols * 1, cols + 1): 
			var x := bx + u + (v >> 1) + (v & 1); var y := by - u + (v >> 1)
			if x < 0 or y < 0 or x >= L.W or y >= L.H: continue
			var w = L.walls[y * L.W + x]; if w == 0: continue
			var s := iso(Vector2(x + 0.5, y + 0.5)); K.append([s.y, 2, ("W%d_%d" % [L.def.st, w - 1]) if w < 10 else ("L%d_%d" % [L.def.st, w - 11]), s - cam, s])
	for m in mobs.values(): var s := iso(m.p); var q := s - cam; if on(q): K.append([s.y, 3, m, q])
	for c in corpses: var s := iso(c.p); K.append([s.y - 6.0, 4, c, s - cam])
	for g in gibs: var s := iso(g.p); K.append([s.y, 5, g, s - cam])
	for r in rocks: if r.t > 0: var s := iso(r.p); K.append([s.y, 6, r, s - cam])
	for o in loot: var s := iso(o.p); K.append([s.y - 4, 7, o, s - cam])
	for c in pets: var s := iso(c.p); K.append([s.y, 8, c, s - cam])
	for id in others: var s := iso(others[id].p); K.append([s.y, 9, others[id], s - cam])
	stand(K); if not attract: K.append([hs.y, 10, me, hs - cam])
	for g in guests: var s := iso(g.p); K.append([s.y, 28, g, s - cam])
	K.sort_custom(func(a, b): return a[0] < b[0]) # far to near, everything in one pile
	for gk in hides.keys(): # a moment's grace, so a step sideways does not make a tree flicker
		hides[gk] = float(hides[gk]) - get_process_delta_time() * 2.2
		if hides[gk] < -0.6: hides.erase(gk); ghosted.erase(gk)
	var fln := 0; var veil := false; var near := 0; var over_ := 0
	for m in mobs.values(): if m.awake and (m.p as Vector2).distance_squared_to(me.p) < 12.0: near += 1
	press = lerpf(press, clampf((near - 2) / 5.0, 0.0, 1.0), 0.08)
	for e in K:
		var q: Vector2 = (e[3] as Vector2).round()
		if e[1] >= 20: stand_draw(ci, e[1], e[2], q); continue
		match e[1]:
			0, 2:
				var a = A.get(e[2]); if a == null: continue
				var m := Color.WHITE if e[1] == 0 else tint
				if L.area < 2 and (e[2] as String).begins_with("bram"): m = Color(0.62, 0.57, 0.52) # dead briars, not bones
				elif L.area < 2 and (e[2] as String).begins_with("fern"): m = Color(0.60, 0.70, 0.40) if L.area == 0 else Color(0.86, 0.50, 0.26) # bracken, green on the moor and rust in the wood
				if e[4].y > hs.y + 4 and a[1].size.y > 50: var bx := Rect2(e[4].x - a[2], e[4].y - a[3], a[1].size.x, a[1].size.y); if bx.grow(-6).intersects(Rect2(hs.x - 12, hs.y - 52, 24, 50)): hides[int(e[4].x) * 8191 + int(e[4].y)] = 1.0
				if e[1] == 0 and L.kind == "over":
					if (e[2] as String).rstrip("0123456789") in ["wagon", "tent", "boxes", "logs", "hides", "table", "hay", "rack", "longhouse", "palx", "paly", "barrel", "forge"]: m = [Color(0.93, 0.99, 0.90), Color(0.98, 0.88, 0.78), Color(0.92, 1.06, 1.24), Color(0.62, 0.52, 0.49)][L.area]
					var hz := 0.86 + 0.26 * fposmod(e[4].x * 0.0137 + e[4].y * 0.0311, 1.0); m = Color(m.r * hz, m.g * hz * (0.97 + 0.06 * fposmod(e[4].x * 0.071, 1.0)), m.b * hz) # and no two trees alike
				if L.area == 3 and (e[2] as String).begins_with("char"): m = Color(m.r * 0.56, m.g * 0.50, m.b * 0.52, m.a) # burnt wood is black
				if hides.size(): # what stands in front of you thins out, and thickens again. it does not blink
					var gk := int(e[4].x) * 8191 + int(e[4].y)
					if hides.has(gk): var gv: float = ghosted.get(gk, 1.0); ghosted[gk] = move_toward(gv, 0.38 if hides[gk] > 0.4 else 1.0, get_process_delta_time() * 3.2); m.a = ghosted[gk]; veil = veil or hides[gk] > 0.4 and absf(e[4].x - hs.x) < a[1].size.x * 0.28
				spr(ci, e[2], q, m)
			1:
				var o: Dictionary = e[2]; var n: String = o.n
				if n.begins_with("N"): n = "%s_%d" % [n, int(T * 2.4 + o.x) % 4]; shadow(ci, n, q); ci.draw_set_transform_matrix(Transform2D.IDENTITY)
				spr(ci, n, q)
			3:
				var m: Mob = e[2]; var c := Color.WHITE
				if m.shock > 0.0 and m.boss < 0: c = md(4, float(int(T * 30.0 + m.id) % 2))
				elif m.hit > 0.062: c = md(7, 0.40 if m.boss >= 0 else 1.0 if m.id == bar_id or fln == 0 else 0.30); fln += 1
				elif m.frz > 0.0: c = md(3)
				elif m.burn > 0.35 and m.boss < 0: c = md(9)
				elif m.poi > 0.0: c = md(2, 0.9)
				elif m.slow > 0.0: c = md(3, 0.5)
				elif m.el != "": c = md(8, D.ELITE[m.el][1])
				elif m.has_meta("guard"): c = Color(1.06, 1.06, 1.06).lerp(D.ECOL[D.ELITE[m.get_meta("guard")][1]], 0.11); c.a = 1.0
				elif m.boss < 0:
					var hv := float((m.id * 7919) % 97) / 97.0; var hw := float((m.id * 104729) % 89) / 89.0; var sn_ := 0.82 if L.area == 2 and L.kind == "over" else 1.0
					c = Color(L.def.tint).lerp(Color.WHITE, 0.74) * FAM[m.t]
					if Mob.hot: c = Color(1.30, 1.26, 1.24) if m.t in [0, 3, 4, 7] else Color(c.r * 1.10, c.g * 1.20, c.b * 1.42)
					elif L.area == 1 and L.kind == "over": c = Color(c.r * 1.05, c.g * 1.13, c.b * 1.24) # cold bodies on warm leaves
					if m.t == 4 and not Mob.hot: var hid_: Color = [Color(0.72, 0.84, 0.62), Color(0.84, 0.72, 0.62), Color(0.70, 0.76, 0.86)][m.id % 3]; c = Color(c.r * hid_.r, c.g * hid_.g, c.b * hid_.b) # moss, clay and slate: three trolls are three trolls
					c = Color(sn_ * c.r * (0.86 + 0.26 * hv), sn_ * c.g * (0.88 + 0.20 * hv + 0.04 * hw), sn_ * c.b * (0.84 + 0.24 * hw)); c.a = 1.0 # no two alike
				else: var bk: float = 1.36 if L.kind == "dun" else 1.2; c = Color(bk, bk, bk) if m.boss != 1 else Color(1.10, 0.84, 0.86); if m.hp < m.mhp * 0.5: c = c.lerp(D.ECOL[m.d().el] * 1.5, 0.20 + 0.12 * sin(T * 7.0)); c.a = 1.0
				if press > 0.02 and m.boss < 0 and c.a <= 1.04: # in a crowd the one about to hit you stands out, and the ones waiting do not
					var dim: float = 1.10 if m.an == "a" else 0.80 if (m.p as Vector2).distance_squared_to(me.p) > 5.8 else 0.92; dim = lerpf(1.0, dim, press); c = Color(c.r * dim, c.g * dim, c.b * dim, c.a)
					if q.y > hs.y + 2 and absf(q.x - hs.x) < (24.0 if m.t == 4 or m.el != "" else 17.0) and q.y - hs.y < (46.0 if m.t == 4 or m.el != "" else 34.0): over_ += 2 if m.t == 4 or m.el != "" else 1; veil = veil or over_ > 1
				if c.a > 1.04: c.g = minf(1.0, (T - m.born) * 3.0)
				else: c.a = minf(1.0, (T - m.born) * 3.0)
				if m.boss >= 0 and c.a <= 1.04 and q.y > hs.y + 3 and absf(q.x - hs.x) < (92.0 if m.boss == 1 else 40.0) and q.y - hs.y < (86.0 if m.boss == 1 else 60.0): c.a *= 0.72; veil = true # you never lose sight of yourself behind him
				var u := q + m.rx.limit_length(16.0).round() - Vector2(0, roundf(m.z))
				if m.an == "a" and m.t != 1 and m.t != 3: var lk: float = m.ft / (0.95 if m.boss >= 0 or m.t == 4 else 0.62); u += (Vector2(sin(m.dir * PI / 4), cos(m.dir * PI / 4) * 0.5) * (smoothstep(0.38, 0.52, lk) * (1.0 - smoothstep(0.62, 0.95, lk)) * 11.0 - smoothstep(0.0, 0.34, lk) * (1.0 - smoothstep(0.38, 0.46, lk)) * 5.0)).round()
				var sq := 1.0 if m.lag <= 0.0 or m.boss >= 0 else 0.92
				var sz := 1.0 if m.boss >= 0 else 1.14 if m.el != "" else 0.92 + 0.16 * float((m.id * 31) % 23) / 23.0
				if m.boss >= 0: body_(ci, m, u, c)
				elif sq < 1.0 or sz != 1.0: slab_(ci, mob_frame(m), u, c, 0.0, 1.0, (1.07 if sq < 1.0 else 1.0) * sz, sq * sz)
				else: spr(ci, mob_frame(m), u, c)
				if m.burn > 0.0: var fh: float = m.d().h * 0.85; q8(ci, 9, 2, Rect2(u.x - fh * 0.24, u.y - fh * 1.15, fh * 0.48, fh), 0.2, fmod(m.id * 0.37, 1.0), minf(1.0, m.burn * 2.0) * 0.85)
			4:
				var c: Dictionary = e[2]
				if c.has("ghost"): var g: Color = D.ECOL[c.el] * 1.3; g.a = 0.55 * (1.0 - c.t / c.ghost); wear(ci, c.w, c.lk, "_w%d_3" % c.d, q, g)
				else: corpse(ci, c, q)
			5:
				var g: Dictionary = e[2]; var u := q - Vector2(0, g.z)
				if g.k == "arrow": ci.draw_line(u, u - Vector2(9, 26 if g.vz != 0 else 15), Color("b8a88c"), 1.0)
				elif g.k == "meteor": spr(ci, "meteor", u)
				else:
					var gc: Color = Color(0.9, 0.85, 0.85) if g.g != 2 else Color(0.7, 0.95, 0.5); if g.g == 5 and g.k != "gib6": gc = Color(0.34, 0.27, 0.24)
					if g.k == "gib6": gc = Color(0.55, 0.92, 1.45)
					if g.z <= 0.0: gc *= maxf(0.60, 1.0 - g.t * 0.35) # what lies still sinks into the dirt
					gc.a = clampf((9.0 - g.t) / 2.0, 0, 1); spr(ci, "%s_%d" % [g.k, int(g.r) % 4], u - Vector2(0, 3), gc)
			6:
				var r: Dictionary = e[2]; var a = A.get(r.k); if a == null: continue
				var h: float = minf(r.t / 0.07, 1.0) * clampf((1.0 - r.t) / 0.25, 0, 1); var sz: Vector2 = a[1].size; var vh := floorf(minf(a[3], sz.y) * h); ci.draw_texture_rect_region(a[0], Rect2(q.x - a[2], q.y - vh, sz.x, vh + 0.0), Rect2(a[1].position, Vector2(sz.x, vh)), Color(0.80, 1.25, 2.3) if (r.k as String).begins_with("ice") and L.area == 3 else Color(1.0, 1.08, 1.25) if (r.k as String).begins_with("ice") else Color.WHITE)
			7:
				var o: Dictionary = e[2]
				if o.g: spr(ci, "goldpile", q - Vector2(0, o.get("z", 0.0) - 2))
				elif o.c >= 0: var bob: float = o.get("z", 0.0) + (4.0 + sin(T * 4.0 + o.q.x * 9.0) * 3.0 if o.land else 0.0); q8(ci, 0, int(D.GODS[o.c][2]), Rect2(q.x - 24, q.y - 36 - bob, 48, 48), 0, 0, 0.6); spr(ci, "gC%d" % o.c, q - Vector2(0, 6 + bob), Color(1.25, 1.25, 1.25))
				else:
					var a = A["g" + P.icon(o.it).trim_prefix("I")]; var r := int(o.it.r); var z: float = o.get("z", 0.0) + ((13.0 + sin(T * 2.6) * 4.0) * minf(1.0, (o.t - 0.5) * 2.0) if r >= 3 and o.land else 0.0); if r >= 3 and o.land: q8(ci, 0, 7 if r == 3 else 1, Rect2(q.x - 50, q.y - 62 - z, 100, 100), 0, 0, 0.55 + 0.15 * sin(T * 3.0))
					ci.draw_texture_rect_region(a[0], Rect2(floorf(q.x) - 17, floorf(q.y - z) - 22, a[1].size.x, a[1].size.y), a[1], Color(1.5, 1.42, 1.34) if r >= 2 else Color(1.25, 1.2, 1.12))
			8:
				var c: Dictionary = e[2]; var g: Color = md(6, 1.0, 0.88 * minf(1.0, c.t * 3)) if c.k != "wolf" and int(c.el) == 5 else D.ECOL[c.el] * 1.35
				if g.a < 1.04 or not (c.k != "wolf" and int(c.el) == 5): g.a = 0.8 * minf(1.0, c.t * 3)
				if c.t < 0.45: slab_(ci, pet_frame(c), q + Vector2(0, A[pet_frame(c)][3] * (1.0 - c.t / 0.45) * 0.72), g, 0.0, 0.28 + 0.72 * c.t / 0.45) # up out of the ground
				elif c.has("z"): slab_(ci, pet_frame(c), q, g, 0.0, 1.0, c.z, c.z)
				else: spr(ci, pet_frame(c), q, g)
			9: var o: Dictionary = e[2]; wear(ci, o.w, o.get("lk", LK1), hero_frame("", o.w, o.an if o.hp > 0 else "d", o.dir, o.ft, 0.4), q, md(10, 2.0))
			10:
				var c := md(11, 1.0) if me.hit > 0.05 else md(10, float(armt)); if c.a > 1.45 and c.a < 1.52: c.b = 0.25 + 0.75 * press
				if me.inv > 0.4 and me.hp > 0 and int(T * 16) % 2 == 0 and (c.a <= 1.0 or c.a > 1.45 and c.a < 1.52): c = Color(1, 1, 1, 0.55)
				if me.an == "s": for gk in [3, 2, 1]: var gq := posmod(int(T * 42.0) - gk * 2, 16); wear(ci, S.w, lk, "_s%d_%d" % [gq / 2, gq % 2], q, Color(1.10, 0.80, 0.76, 0.14 + 0.13 * (3 - gk))) # too fast to be in one place
				wear(ci, S.w, lk, hero_frame("", S.w, me.an, me.dir, me.ft, me.adur), q + me.o.limit_length(11.0).round() - Vector2(0, roundf(me.z)), c)
	if veil and me.hp > 0.0: wear(ci, S.w, lk, hero_frame("", S.w, me.an, me.dir, me.ft, me.adur), (hs - cam).round() + me.o.limit_length(11.0).round() - Vector2(0, roundf(me.z)), Color(0.0, 0.85, float({"warrior": 7, "sorcerer": 5, "rogue": 6, "archer": 4}.get(H.get("cls", ""), 7)) / 8.0, 1.60)) # and you are there, through him, with your own colour round you
	lost = lerpf(lost, 1.0 if veil else 0.0, 0.12)
	weather(ci)
	for i in pp.size():
		var k := pk[i]; if k == 2 or hid(pp[i], pz[i]): continue
		var s := iso(pp[i]) - cam - Vector2(0, pz[i]); var c := pc[i]
		if k == 3: c.a *= 1.0 - pt[i] / pl[i]
		elif k == 0 and pz[i] > 2.0: # still in the air: a drop with a short tail behind it
			var back := (iso(pv[i]) - Vector2(0, pvz[i])) * -0.016; back = back.limit_length(5.0); var c2 := c; c2.a *= 0.55; ci.draw_rect(Rect2((s + back * 0.5).floor(), Vector2(1, 1)), c); ci.draw_rect(Rect2((s + back).floor(), Vector2(1, 1)), c2)
		ci.draw_rect(Rect2(s.floor(), Vector2(2, 2) if (i % 3 or k == 3) else Vector2(3, 2)), c)
	# bars over the wounded and the named
	for m in mobs.values():
		if m.boss >= 0 or (m.el == "" and (m.id != bar_id or T - bar_t > 3.0)): continue # the one you are fighting, and the ones with names
		var s := (iso(m.p) - cam - Vector2(13, m.d().h + 9)).floor(); if not on(s): continue
		ci.draw_rect(Rect2(s.x - 1, s.y - 1, 28, 4), Color(0.05, 0.03, 0.03)); ci.draw_rect(Rect2(s.x, s.y, 26 * clampf(m.hp / m.mhp, 0, 1), 2), Color("b8241c") if m.el == "" else Color("d8902c"))
func hid(p: Vector2, z: float) -> bool:
	if L.kind != "dun": return false
	for k in range(1, 4):
		var x := int(p.x) + k; var y := int(p.y) + k; if x < L.W and y < L.H: var w = L.walls[y * L.W + x]; if w > 0 and w < 10 and z < 84.0 - k * 26.0: return true
	return L.at(int(p.x), int(p.y)) == 1
func q8(ci: CanvasItem, k: int, el: int, r: Rect2, age: float, ang := 0.0, pw := 1.0) -> void: ci.draw_rect(Rect2(r.position.floor(), r.size.floor()), Color(clampf(age, 0, 1), ang, pw, 2 + k + el * 32))
func glow_(ci: Node2D, k: Array, p: Vector2, hp: float) -> void:
	if k.size() < 11 or int(k[10]) < 1 or hp <= 0.0: return
	var s := iso(p) - cam; if not on(s): return
	var el: int = [7, 4, 5, 6][int(k[10]) - 1]; var b := 1.0 + 0.05 * sin(T * 2.0); q8(ci, 15, el, Rect2(s.x - 37 * b, s.y - 18.5 * b, 74 * b, 37 * b), 0.30, 0.45, 0.80)
func draw_gfx() -> void:
	if L == null: return
	var ci: Node2D = lay.gfx
	var rl := teles.filter(func(t): return t.sh == 0 and on(iso(t.p) - cam, t.r * 46.0, 130.0)); rl.sort_custom(func(a, b): return a.dur - a.t < b.dur - b.t) # the soonest lies on top
	var ra := PackedVector4Array(); ra.resize(24); var rn := mini(24, rl.size())
	for i in rn: var s := iso(rl[i].p) - cam; ra[i] = Vector4(s.x, s.y, rl[i].r * 46.0, rl[i].t / rl[i].dur)
	fm.set_shader_parameter("rings", ra); fm.set_shader_parameter("ringn", rn)
	for i in rl.size(): var t: Dictionary = rl[i]; var s := iso(t.p) - cam; var w: float = t.r * 92.0; q8(ci, 7, 1, Rect2(s.x - w / 2, s.y - w / 4, w, w / 2), t.t / t.dur, 0.0, (i + 1) / 32.0 if i < rn else 1.0)
	for t in teles: if t.sh > 0: var s := iso(t.p) - cam; var w: float = t.r * 92.0; q8(ci, [7, 23, 24][t.sh], 1, Rect2(s.x - w / 2, s.y - w / 4, w, w / 2), t.t / t.dur, fposmod((t.a + PI / 4.0) / TAU, 1.0), t.h if t.sh == 1 else t.h / t.r)
	for m in mobs.values(): if m.el != "": var s := iso(m.p) - cam; if on(s): q8(ci, 15, D.ELITE[m.el][1], Rect2(s.x - 40, s.y - 20, 80, 40), 0.3, 0.3, 0.9)
	for o in L.objs: if o.k == "ev" and not o.has("gone") and int(o.e) != 3: var es := iso(Vector2(o.x, o.y)) - cam; if on(es): q8(ci, 15, D.HAPPEN[int(o.e)][3], Rect2(es.x - 46, es.y - 23, 92, 46), 0.3, 0.4, 0.8 + 0.25 * sin(T * 3.0)); q8(ci, 0, D.HAPPEN[int(o.e)][3], Rect2(es.x - 40, es.y - 66, 80, 80), 0, 0, 0.35 + 0.15 * sin(T * 3.0))
	if happ.size() and happ.e == 0: var hs2 := iso(happ.p) - cam; q8(ci, 8, 4, Rect2(hs2.x - 285, hs2.y - 142, 570, 285), 0.35 + 0.05 * sin(T * 4.0), 0, 0.85)
	if not attract:
		glow_(ci, lk, me.p, me.hp)
		for o in others.values(): glow_(ci, o.get("lk", LK1), o.p, o.hp)
	var seen_ := maxf(lost, press * 0.8); if seen_ > 0.04 and me.hp > 0.0 and not attract: var ms := iso(me.p) - cam; q8(ci, 15, 7, Rect2(ms.x - 34, ms.y - 17, 68, 34), 0.3, 0.6, 0.85 * seen_) # where you stand, when it is hard to tell
	for f in fxs: if f.k >= 0 and f.fl: fxdraw(ci, f)
	for z in zones: var s := iso(z.p) - cam; var w: float = z.r * 96.0; if z.k == "void": q8(ci, 5, z.el, Rect2(s.x - w * 0.6, s.y - w * 0.3, w * 1.2, w * 0.6), z.t / z.dur, 0, 1.0)
	for z in zones: var s := iso(z.p) - cam; var w: float = z.r * 96.0; if z.k in ["venom", "ice", "fire"]: q8(ci, 10, 1 if z.has("foe") and z.el in [0, 1, 2] else z.el, Rect2(s.x - w / 2, s.y - w / 4, w, w / 2), z.t / z.dur, z.get("s", 0.0), 1.15 if z.has("foe") else 0.36 if z.el == 5 else 0.62)
	for z in zones: if z.has("foe"): var s := iso(z.p) - cam; var w: float = z.r * 96.0; q8(ci, 7, 1, Rect2(s.x - w / 2, s.y - w / 4, w, w / 2), 0.03, 0, (0.85 + 0.25 * sin(T * 8.0)) * clampf((z.dur - z.t) * 2.0, 0.0, 1.0) * clampf(z.t * 5.0, 0.0, 1.0))
	for o in L.objs: if o.k in ["gate", "exit", "deeper"]: var s := iso(Vector2(o.x, o.y)) - cam; if on(s): q8(ci, 5, 4 if o.k == "gate" else 5 if o.k == "exit" else 1, Rect2(s.x - 40, s.y - 22, 80, 40), 0.5, 0, 0.55)
	if ultt > 0.0: var s := iso(me.p) - cam; q8(ci, 15, D.ULT[H.cls][1], Rect2(s.x - 60, s.y - 30, 120, 60), 0.3, 0, 1.3)
	elif S.get("heir", -1) >= 0 and me.hp > 0.0: var s := iso(me.p) - cam; q8(ci, 15, int(D.GODS[S.heir][2]), Rect2(s.x - 54, s.y - 27, 108, 54), 0.3, 0, 1.0 + 0.3 * sin(T * 3.0))
	elif kill_as >= 10: var s := iso(me.p) - cam; q8(ci, 15, 7, Rect2(s.x - 48, s.y - 24, 96, 48), 0.3, 0, 1.2)
func fxdraw(ci: CanvasItem, f: Dictionary) -> void:
	var s := iso(f.p) - cam - Vector2(0, 0.0 if f.fl else f.z); var r := Rect2(s.x - f.w / 2, s.y - (f.h if f.base else f.h / 2), f.w, f.h)
	if f.has("rot"): ci.draw_set_transform(s, f.rot); q8(ci, f.k, f.el, Rect2(-f.w / 2, -f.h / 2, f.w, f.h), f.t / f.dur, f.ang, f.pw); ci.draw_set_transform(Vector2.ZERO, 0); return
	q8(ci, f.k, f.el, r, f.t / f.dur, f.ang, f.pw)
func stand(K: Array) -> void: # airborne magic, sorted in with the bodies
	for f in fxs: if f.k >= 0 and not f.fl: var s := iso(f.p); K.append([s.y + (5.0 if f.k in [1, 9, 11, 12] else -7.0), 20, f, s - cam]) # light stands behind whoever it struck
	for i in vlist:
		var p: Array = L.props[i]; if p[2] != "brazier" and p[2] != "campfire": continue
		var s := iso(Vector2(p[0], p[1])); if on(s - cam): K.append([s.y + 0.5, 21, p, s - cam])
	for z in zones: if z.k in ["whirl", "venom", "ice"]: var s := iso(z.p); K.append([s.y - 2.0 if z.k == "whirl" else s.y + z.r * 12.0, 22, z, s - cam]); if z.k == "whirl": K.append([s.y + z.r * 14.0, 27, z, s - cam])
	for g in gates: var s := iso(g.p); K.append([s.y, 29, g, s - cam])
	for o in orbit: var s := iso(o.p); K.append([s.y, 23, o, s - cam])
	for x in shots: var s := iso(x.p); K.append([s.y, 24, x, s - cam])
	for m in mobs.values(): if m.ward > 0.0: var s := iso(m.p); K.append([s.y + 0.5, 25, m, s - cam])
	for o in loot: if o.it.size() and int(o.it.r) >= 2 and o.land: var s := iso(o.p); if on(s - cam): K.append([s.y - 4.5, 26, o, s - cam])
func stand_draw(ci: Node2D, k: int, o, q: Vector2) -> void:
	match k:
		20: fxdraw(ci, o)
		29: q8(ci, 22, 4, Rect2(q.x - 30, q.y - 88, 60, 94), o.o, 0.0, 1.0)
		21:
			if o[2] == "brazier": q8(ci, 9, 2, Rect2(q.x - 11, q.y - 50, 22, 32), 0.2, fmod(o[0] * 0.37, 1.0), 1.15)
			else: q8(ci, 9, 2, Rect2(q.x - 24, q.y - 66, 48, 68), 0.2, 0.3, 1.2); q8(ci, 0, 2, Rect2(q.x - 70, q.y - 90, 140, 140), 0, 0, 0.35)
		22:
			var w: float = o.r * 96.0
			if o.k == "whirl": q8(ci, 13, o.el, Rect2(q.x - w / 2, q.y - w / 4 - 16, w, w / 2), o.t / o.dur, 0.25, 0.34)
			else: q8(ci, 10, o.el, Rect2(q.x - w / 2, q.y - w / 4 - 14, w, w / 2), o.t / o.dur, 0.6, 0.30)
		23:
			var s := q - Vector2(0, 24)
			if o.s == "serpent":
				var c: Vector2 = me.p if o.mine else o.p
				for j in range(15, -1, -1): # a body, not beads
					var z := iso(c + Vector2.from_angle(o.a - j * 0.062) * (o.r + sin(T * 5.0 + j * 0.55) * 0.16) * minf(1, o.t * 3)) - cam - Vector2(0, 20 + sin(T * 6.0 + j * 0.5) * 6); var w := 30.0 - j * 1.5 + (8.0 if j == 0 else 0.0); q8(ci, 0, o.el, Rect2(z.x - w / 2, z.y - w / 2, w, w), 0, 0, 1.15 - j * 0.045)
					if j == 0: ci.draw_rect(Rect2(z.round() - Vector2(3, 2), Vector2(2, 2)), Color(9, 9, 9)); ci.draw_rect(Rect2(z.round() + Vector2(2, -2), Vector2(2, 2)), Color(9, 9, 9))
			elif o.s == "shieldw":
				var ce: Vector2 = me.p if o.mine else o.p
				for j in range(9, 0, -1): var z := iso(ce + Vector2.from_angle(o.a - j * 0.085) * o.r * minf(1, o.t * 3)) - cam - Vector2(0, 17); var tw := 17.0 - j * 1.2; q8(ci, 0, 7, Rect2(z.x - tw / 2, z.y - tw / 2, tw, tw), 0, 0, 0.62 - j * 0.055) # the light it drags round with it
				slab_(ci, "shd%d" % (int(T * 13.0 + o.a) % 4), s + Vector2(0, 7), Color(0.86, 0.74, 0.62) if int(T * 13.0 + o.a) % 4 < 2 else Color(0.50, 0.40, 0.32), 0.0, 1.0, 0.72, 0.72)
			else: q8(ci, 0, o.el, Rect2(s.x - 24, s.y - 24, 48, 48), 0, 0, 0.55)
		24:
			var s := q - Vector2(0, 24)
			if o.has("wave"):
				var a := iso(o.v).angle(); var w: float = o.w2 * 74.0 * (1.0 if o.wave == 1 else 1.25); q8(ci, 1, o.el, Rect2(s.x - w / 2, s.y + 14 - w / 2, w, w), 0.42 + 0.1 * sin(T * 30), fposmod(a, TAU) / TAU, 1.5); q8(ci, 0, o.el, Rect2(s.x - w * 0.4, s.y - w * 0.4, w * 0.8, w * 0.8), 0, 0, 0.55)
				if o.wave == 2: ci.draw_set_transform(s, a); var bl := minf(190.0, o.t * 16.0 * 34.0); q8(ci, 11, o.el, Rect2(-bl, -20, bl + 26, 40), 0.5, 0, 1.1); ci.draw_set_transform(Vector2.ZERO, 0)
			elif o.k == "web":
				var wv := iso(o.v).normalized(); for wi in 5: var wa := wv.rotated((wi - 2) * 0.34); ci.draw_line(s - wv * 13.0, s + wa * 9.0, Color(0.86, 0.88, 0.80, 0.85), 1.0)
				for wi in 3: ci.draw_arc(s - wv * 13.0, 9.0 + wi * 6.0, wv.angle() - 0.68, wv.angle() + 0.68, 6, Color(0.86, 0.88, 0.80, 0.7), 1.0)
			elif o.k == "soul": # the ones who went down with him
				q8(ci, 0, o.el, Rect2(s.x - 15, s.y - 15, 30, 30), 0, 0, 0.8); ci.draw_set_transform(s, iso(o.v).angle()); q8(ci, 11, o.el, Rect2(-34, -7, 36, 14), 0.5, 0, 0.55); ci.draw_set_transform(Vector2.ZERO, 0)
				spr(ci, "soul%d_%d" % [dirof(o.v), int(T * 7.0 + o.p.x) % 2], s + Vector2(0, sin(T * 9.0 + o.p.y * 3.0) * 1.5).round(), Color(1.25, 1.25, 1.25, 0.94))
			elif o.k == "rock": # as tall as your chest, and it does not stop for you
				var rz: float = 0.62 + 0.42 * float(o.big); ci.draw_set_transform(s + Vector2(0, 10), T * 7.0 * (1.0 if iso(o.v).x > 0 else -1.0), Vector2(rz, rz)); spr(ci, "rock2", Vector2(0, 14), Color(1.12, 1.05, 0.98)); ci.draw_set_transform(Vector2.ZERO, 0)
			elif o.k == "stone": ci.draw_set_transform(s, T * 11.0 + o.p.x, Vector2(0.24, 0.24)); spr(ci, "rock2", Vector2(0, 14), Color(1.2, 1.12, 1.02)); ci.draw_set_transform(Vector2.ZERO, 0)
			elif o.k == "scythe":
				var sa: float = T * 15.0; var sc: Color = D.ECOL[o.el]; q8(ci, 0, o.el, Rect2(s.x - 20, s.y - 20, 40, 40), 0, 0, 0.8)
				for z in 2:
					var ps := PackedVector2Array(); for i_ in 9: ps.append(s + Vector2(cos(sa + z * PI + i_ * 0.24), sin(sa + z * PI + i_ * 0.24) * 0.72) * (17.0 - 0.9 * i_))
					ci.draw_polyline(ps, sc, 4.0); ci.draw_polyline(ps, Color(1, 1, 1, 0.95), 1.5)
			elif o.k in ["orb", "bolt", "lance"]:
				if o.foe: # theirs: a black heart in a hard red rim. yours never look like that
					var fe: Color = D.ECOL[1]; q8(ci, 0, 1, Rect2(s.x - 21, s.y - 21, 42, 42), 0, 0, 1.5); ci.draw_circle(s, 8.0, fe.lightened(0.25)); ci.draw_circle(s, 5.4, Color(0.10, 0.02, 0.02)); ci.draw_circle(s + Vector2(-1.0, -1.0), 2.4, (D.ECOL[o.el] as Color).lightened(0.35) if o.el > 2 else Color(1, 0.93, 0.85)); return # whatever it is made of, red means it is coming for you
				var w := 34.0 if o.k == "orb" else 26.0 if o.k == "bolt" else 44.0; q8(ci, 0, o.el, Rect2(s.x - w / 2, s.y - w / 2, w, w), 0, 0, 1.9)
				if o.k != "orb": ci.draw_set_transform(s, iso(o.v).angle()); q8(ci, 11, o.el, Rect2(-46, -10, 58, 20), 0.5, 0, 1.2); ci.draw_set_transform(Vector2.ZERO, 0)
		28: wear(ci, o.w, o.get("lk", LK1), hero_frame("", o.w, o.an, o.dir, T + o.p.x, 0.5), q, Color.WHITE if o.on else Color(0.62, 0.6, 0.62))
		27: var w: float = o.r * 96.0; q8(ci, 13, o.el, Rect2(q.x - w / 2, q.y - w / 4 - 16, w, w / 2), o.t / o.dur, 0.75, 0.34)
		25: var wh: float = o.d().h * (1.0 if o.boss < 0 else 1.1) + 14.0; q8(ci, 6, 7, Rect2(q.x - wh * 0.42, q.y - wh * 0.93, wh * 0.84, wh), 0.3, fmod(o.id * 0.37, 1.0), minf(1.0, o.ward * 4.0))
		26: var r := int(o.it.r); q8(ci, 14, [0, 0, 7, 2, 1][r], Rect2(q.x - 26, q.y - (90 if r == 2 else 210), 52, 90 if r == 2 else 210), 0.5, 0.2, 0.75 if r == 2 else 1.25)
func draw_spark() -> void:
	if L == null: return
	var ci: Node2D = lay.spark
	for z in zones: if z.k == "whirl": smear(ci, z, iso(z.p) - cam)
	for i in pp.size(): if pk[i] == 2 and not hid(pp[i], pz[i]): var s := (iso(pp[i]) - cam - Vector2(0, pz[i])).floor(); var k := 1.0 - pt[i] / pl[i]; ci.draw_rect(Rect2(s, Vector2(2, 2) if k > 0.4 else Vector2(1, 1)), pc[i] * (0.35 + k))
	for w in wisps: var s: Vector2 = (w.p - cam).floor(); var c: Color = D.ECOL[w.el]; var f := clampf(w.t * 5.0, 0.0, 1.0) * 0.75; ci.draw_rect(Rect2(s, Vector2(2, 2)), c * f); for k in 4: var b: Vector2 = (w.p - cam - w.v * (0.010 * (k + 1)) + Vector2(sin(w.t * 14.0 + k * 0.9) * (k + 1) * 0.6, 0)).floor(); ci.draw_rect(Rect2(b, Vector2(1, 1)), c * f * (0.62 - k * 0.14))
	for f in fxs: if f.k == -1 and f.t >= 0: # lightning, walked pixel by pixel
		var rg := RandomNumberGenerator.new(); rg.seed = f.s + int(f.t * 26); var a: Vector2 = f.a - cam; var b: Vector2 = f.b - cam; var n := maxi(3, int(a.distance_to(b) / 13.0)); var last := a; var nr := (b - a).normalized().orthogonal(); var k: float = 1.0 - f.t / f.dur; var c: Color = D.ECOL[f.el]
		for i in range(1, n + 1):
			var q := a.lerp(b, i / float(n)) + nr * (rg.randf_range(-9, 9) if i < n else 0.0); ci.draw_line(last.round(), q.round(), c * 0.75 * k, 4.0); ci.draw_line(last.round(), q.round(), Color(1, 1, 1) * k, 1.5)
			if rg.randf() < 0.22: var z := q + Vector2(rg.randf_range(-24, 24), rg.randf_range(2, 24)); ci.draw_line(q.round(), z.round(), c * 0.6 * k, 1.5)
			last = q
	for s in shots:
		var q := (iso(s.p) - cam - Vector2(0, 24)).round(); var d := iso(s.v).normalized()
		if s.k == "arrow" and not s.foe: ci.draw_line(q - d * 46, q - d * 14, Color(0.30, 0.27, 0.20), 2.0); ci.draw_line(q - d * 18, q, Color(0.95, 0.82, 0.58), 1.0); ci.draw_line(q - d * 3, q + d * 4, Color(1.0, 0.98, 0.9), 2.0)
		elif s.k in ["arrow", "knife"]: ci.draw_line(q - d * (17 if s.k == "arrow" else 8), q, Color(0.62, 0.54, 0.42) if s.k == "arrow" else Color(0.42, 0.46, 0.54), 1.0); ci.draw_line(q - d * 2, q + d * 2, Color(0.95, 0.95, 1.0), 1.0); ci.draw_line(q - d * 40, q - d * 14, Color(0.25, 0.24, 0.22), 1.0)
		elif s.k == "shard": ci.draw_line(q - d * 9, q + d * 5, Color(0.6, 0.85, 1.0), 3.0); ci.draw_line(q - d * 5, q + d * 7, Color(1, 1, 1), 1.0)
		elif s.k == "raven": var e = A["rav%d_%d" % [dirof(s.v), int(s.t * 14) % 4]]; ci.draw_texture_rect_region(e[0], Rect2(q.x - e[2], q.y - e[3] - 8, e[1].size.x, e[1].size.y), e[1], Color(0.50, 0.42, 0.70)); 
	for h_ in hurled:
		var hk: float = clampf(h_.t / h_.d, 0.0, 1.0); var hs := iso((h_.a as Vector2).lerp(h_.b, hk)) - cam - Vector2(0, 46.0 * (1.0 - hk) + sin(hk * PI) * 74.0); ci.draw_set_transform(hs.round(), T * 9.0, Vector2(h_.z, h_.z)); spr(ci, h_.s, Vector2(0, 14 if h_.s == "rock2" else 0), Color(1.1, 1.05, 1.0)); ci.draw_set_transform(Vector2.ZERO, 0)
	for o in orbit:
		if o.s == "serpent": continue
		var s := (iso(o.p) - cam - Vector2(0, 24)).round(); var c: Color = D.ECOL[o.el]
		if o.s == "shieldw": continue
		var a: float = o.a * 2.0 + T * 14; var d := Vector2(cos(a), sin(a) * 0.6); ci.draw_line(s - d * 11, s + d * 11, c, 3.0); ci.draw_line(s - d * 8, s + d * 12, Color.WHITE, 1.0)
func quest_rune(o: Dictionary) -> void: # break a humming stone
	if o.has("gone"): return
	o["gone"] = 1; var p := Vector2(o.x, o.y); boon = clampi(int(str(o.n).get_slice("_", 1)), 0, 3); boon_t = 60.0; feed.emit("%s: %s for a minute" % D.BOON[boon], Color("9fd0ff")); sfx("holy", -4); fx(15, 4, me.p, 110, 55, 1.0, 0, 1.2, 0); fx(3, 4, p, 170, 170, 0.6, 0, 1.3, 30); fx(4, 4, p, 80, 240, 0.7, 0, 1.2, 0); for k in 10: gib(p, Vector2.from_angle(R.randf() * TAU), 3, 40)
	sfx("boom"); sfx("smash"); add_shake(6); tasks("shrine", {}); if host(): raise({"x": p.x, "y": p.y, "l": L.lv_at(p), "mobs": [L.def.mobs[0], L.def.mobs[0], L.def.mobs[1], L.def.mobs[1], L.def.mobs[1]], "elite": R.randf() < 0.3, "zone": L.zone_at(p), "seed": 1, "t": 0.0}, p)
