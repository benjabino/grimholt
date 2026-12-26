class_name UI extends Control
## Every screen and the fight HUD, drawn by hand each frame. All sizes are in game pixels, times u.
var w: World; var m; var u := 3.0; var V := Vector2(956, 440); var A := {}
var ft: Font; var fs: Font; var fb: Font
var scr := "title"; var sel = null; var sel_from := ""; var page := 0; var scroll := 0.0; var sc_v := 0.0; var node := [-1, -1]; var pick := "warrior"; var stock: Array = []; var stock_l := -1; var won = null; var won_t := 9.0; var confirm := ""; var t := 0.0; var opened := 0.0
var touch := {}; var taps: Array = []; var downs: Array = []; var hot: Array = []; var hot2: Array = []; var stick_id := -1; var stick_o := Vector2.ZERO; var stick_p := Vector2.ZERO; var drag := 0.0
var col_y := 60.0; var eqr := Rect2(); var bans: Array = []; var feeds: Array = []; var orbs: Array = []; var mapimg: Image; var maptex: ImageTexture; var mapt := 0.0; var hurtv := 0.0; var pulse := {}; var fade := 1.0; var slosh := [0.0, 0.0]; var sloshv := [0.0, 0.0]; var safe := 0.0; var keys := {}; var streak_f := 0.0; var streak_s := ""; var foe_shown := false; var holdb := 0.0; var rsel := -1; var burst := 0.0; var trade := {}; var ask := {}; var who := -1; var shown_hp := 1.0; var shown_fu := 0.0
const EMO := ["", "Well met!", "Help me!", "Thank you", "Follow me", "Loot here", "Ha ha ha!"]
const INK := Color("d8ccb4"); const DIM := Color("b9af96"); const GOLD := Color("e0b860"); const RED := Color("e04a30")
func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; var dm_ := ShaderMaterial.new(); dm_.shader = load("res://shaders/doll.gdshader"); material = dm_; A = w.A; texture_filter = TEXTURE_FILTER_NEAREST
	ft = load("res://fonts/title.woff2"); fs = load("res://fonts/sc.woff2"); var fv := FontVariation.new(); fv.base_font = load("res://fonts/body.woff2"); fv.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("lnum"): 1}; fb = fv; fs.fallbacks = [fb]
	for i in 2:
		var o := ColorRect.new(); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/horn.gdshader"); sm.set_shader_parameter("flip", 1.0 if i == 0 else -1.0); sm.set_shader_parameter("noise", load("res://art/noise.png")); sm.set_shader_parameter("c1", [Vector3(0.22, 0.01, 0.01), Vector3(0.24, 0.10, 0.02)][i]); sm.set_shader_parameter("c2", [Vector3(0.86, 0.09, 0.06), Vector3(1.0, 0.62, 0.16)][i]); o.material = sm; o.show_behind_parent = true; o.mouse_filter = MOUSE_FILTER_IGNORE; add_child(o); orbs.append(o)
	w.banner.connect(say_big); w.got.connect(found)
	w.chat.connect(func(f, n, s): if not m.hush.has(f) and s != "": said.append([n, s, 0.0, Color("9fd0ff")]); w.sfx("tick", 0); while said.size() > 40: said.pop_front())
	w.feed.connect(func(a, c): feeds.append([a, c, 0.0]); if feeds.size() > 5: feeds.pop_front())
	w.streaked.connect(func(a): streak_s = a; streak_f = 2.0); w.arrived.connect(newmap); w.ui = self; w.task_step.connect(func(i): pulse[i] = 1.0); w.quest_step.connect(func(): qnew = 5.0)
func say_big(a: String, b: String, c: Color) -> void:
	if D.BOSSES.any(func(q): return q.n == a): bans.append([b, "", Color("d8c8a8"), 0.0]) # their name is already on the bar
	else: bans.append([a, b, c, 0.0])
	if bans.size() > 3: bans.pop_front()
const FULL := ["bag", "tree", "tasks", "shop", "gamble", "stash", "map", "party", "menu", "filter", "create", "trade", "carve", "work", "find", "market", "full", "privacy"]
var px0 := Vector2(1912, 880); var z0 := 2.0
func sheet_() -> void: # a page gets the whole height it was laid out for, whatever the phone
	var k: float = minf(z0, px0.y / 440.0) if FULL.has(scr) else z0; if k != u: u = k; V = px0 / k
func fit(px: Vector2, z: float) -> void:
	px0 = px; z0 = z; u = z; V = px / z; var sa := DisplayServer.get_display_safe_area() if OS.has_feature("ios") else Rect2i(0, 0, int(px.x), int(px.y)); safe = clampf(maxf(sa.position.x, px.x - sa.end.x) / z, 0, 64) if OS.has_feature("ios") else 0.0 if m == null else float(m.arg.get("safe", "0"))
func open(s: String) -> void:
	if le: le.queue_free(); le = null; if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD): DisplayServer.virtual_keyboard_hide()
	if s in ["bag", "stash", "shop", "gamble"]: P.settle_all()
	grids.clear(); dr = {}; veil = Rect2(); wear = Rect2(); note_t = 0.0; scr = s; sel = null; sel_from = ""; scroll = 0; confirm = ""; opened = 0.0; page = 0; won = null; w.paused = s != ""; stick_id = -1; w.stick = Vector2.ZERO; w.sfx("page" if s != "" else "close", -8)
	if s != "trade" and trade.size() and trade.st == "on": tsend(trade.id, {"k": "tr", "s": "no"}); trade_end("The trade is off")
	if s == "shop": restock(false)
	if s == "": P.save()
func today() -> int: return int((Time.get_unix_time_from_system() + Time.get_time_zone_from_system().bias * 60) / 86400.0)
func restock(paid: bool) -> void:
	if not w.H.has("shops"): w.H["shops"] = {}
	var sk := "%d_%d" % [w.L.area, int(w.H.tier)]; var sv: Dictionary = w.H.shops.get(sk, {})
	if not paid and int(sv.get("d", -1)) == today(): stock = sv.s; return
	stock = []; var used := {}; w.H.shops[sk] = {"d": today(), "s": stock}
	for i in 12:
		var it: Dictionary = {}
		for tr in 12: # no two of a kind side by side on the table
			it = P.roll(clampi(int(w.H.l) + P.rng.randi_range(-1, 2), int(w.L.def.lv[0]) + int(w.H.tier) * 38, w.L.lvl_hi() + 2), (2 if P.rng.randf() < 0.5 else 1) if i < 2 else 1 if P.rng.randf() < 0.85 else 0, w.H.cls)
			var ic := P.icon(it); var kd := str(it.k) + str(it.get("w", "")); if not used.has(ic) and int(used.get(kd, 0)) < 2: used[ic] = 1; used[kd] = int(used.get(kd, 0)) + 1; break
		stock.append(it)
# ------------------------------------------------------------ fingers
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position / u
		if e.pressed:
			touch[e.index] = [p, p]; downs.append(p); var on := false
			for r in hot2: if (r as Rect2).has_point(p): on = true
			if scr == "" and not on and p.x < V.x * 0.62 and stick_id < 0: stick_id = e.index; stick_o = p; stick_p = p
		else:
			if touch.has(e.index) and (touch[e.index][0] as Vector2).distance_to(p) < 12 and e.index != stick_id: taps.append(p)
			elif touch.has(e.index) and e.index == stick_id and (touch[e.index][0] as Vector2).distance_to(p) < 5: taps.append(p)
			touch.erase(e.index)
			if e.index == stick_id: stick_id = -1; w.stick = Vector2.ZERO
	elif e is InputEventScreenDrag:
		var p: Vector2 = e.position / u; if touch.has(e.index): touch[e.index][1] = p
		if e.index == stick_id:
			stick_p = p
			var d := stick_p - stick_o
			if d.length() > 46:
				stick_o = stick_p - d.limit_length(46)
		elif scr != "": drag += e.relative.y / u
	elif e is InputEventKey:
		if le and le.has_focus(): return
		keys[e.keycode] = e.pressed
		if e.pressed and not e.echo and scr != "title" and scr != "create":
			match e.keycode:
				KEY_SPACE: w.roll()
				KEY_1, KEY_2, KEY_3, KEY_4, KEY_5: if e.keycode - KEY_1 < w.H.bar.size(): w.cast(w.H.bar[e.keycode - KEY_1])
				KEY_Q: w.drink()
				KEY_R: w.unleash()
				KEY_E: use()
				KEY_I: open("bag" if scr == "" else "")
				KEY_T: open("tree" if scr == "" else "")
				KEY_ESCAPE: open("" if scr != "" else "menu")
var was := {}; var rdy := {}; var pressed := {}
func pressing(r: Rect2) -> bool: return touch.values().any(func(q): return r.has_point(q[0])) or keys.get(KEY_F, false)
func tap(r: Rect2) -> bool:
	hot.append(r)
	for i in taps.size(): if r.has_point(taps[i]): taps.remove_at(i); return true
	return false
func down(r: Rect2) -> bool:
	hot.append(r)
	for i in downs.size(): if r.has_point(downs[i]): downs.remove_at(i); return true
	return false
func held(r: Rect2) -> bool:
	for k in touch: if r.has_point(touch[k][1]) and r.has_point(touch[k][0]): return true
	return false
# ------------------------------------------------------------ pens
func R4(r: Rect2) -> Rect2: return Rect2((r.position * u).round(), (r.size * u).round())
var dusk: ImageTexture
func soft(r: Rect2, a: float) -> void: # shade with no edge
	if dusk == null:
		var i := Image.create(128, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 128: var u_ := Vector2(x / 63.5 - 1.0, y / 31.5 - 1.0); var k := (1.0 - smoothstep(0.30, 1.0, absf(u_.x))) * (1.0 - smoothstep(0.15, 1.0, absf(u_.y))); i.set_pixel(x, y, Color(0.03, 0.026, 0.024, k))
		dusk = ImageTexture.create_from_image(i)
	draw_texture_rect(dusk, R4(r), false, Color(1, 1, 1, a))
func box(r: Rect2, c: Color) -> void: draw_rect(R4(r), c)
func tx(p: Vector2, s: String, z: float, c := INK, al := 0, f: Font = null, mw := -1.0) -> float:
	if f == null: f = fb
	z = maxf(z * (1.10 if z < 15.0 else 1.0), 13.0 if f == fb else 13.6)
	var z2 := int(z * u); var ww := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z2).x
	if mw > 0 and ww > mw * u: z2 = int(z2 * mw * u / ww); ww = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z2).x
	var q := (p * u - Vector2([0.0, ww * 0.5, ww][al], 0)).round(); draw_string_outline(f, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z2, int(maxf(3, u * 1.3)), Color(0.02, 0.015, 0.01, c.a)); draw_string(f, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z2, c); return ww / u
func para(p: Vector2, s: String, z: float, c: Color, mw: float, lh := 1.22, al := 0) -> float:
	var y := p.y; var l := ""; var zr := int(maxf(z * (1.10 if z < 15.0 else 1.0), 13.0) * u); lh = maxf(lh, 14.6 / z)
	for q in s.split(" "):
		var n := (l + " " + q) if l != "" else q
		if fb.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, zr).x > mw * u: tx(Vector2(p.x, y), l, z, c, al); y += z * lh; l = q
		else: l = n
	if l != "": tx(Vector2(p.x, y), l, z, c, al); y += z * lh
	return y
var slab: Texture2D = load("res://art/slab.png")
func im(n: String, c: Vector2, s := 1.0, col := Color.WHITE) -> void: # centred
	var e = A.get(n); if e == null: return
	var z: Vector2 = e[1].size * s; draw_texture_rect_region(e[0], R4(Rect2(c - z / 2, z)), e[1], col)
func bust(n: String, q: Rect2, col := Color.WHITE) -> void: # head and shoulders in a frame
	var e = A.get(n); if e == null: return
	var hd: float = maxf(0.0, e[3] - 152.0); var rg := Rect2(e[1].position + Vector2(maxf(0.0, e[2] - q.size.x / 2 + 4), hd), Vector2(minf(q.size.x - 8, e[1].size.x), minf(q.size.y - 8, e[1].size.y))); nine("slot", q, 6); for i in 5: draw_circle((q.get_center() + Vector2(0, 8)) * u, minf(q.size.x, q.size.y) * (0.46 - i * 0.07) * u, Color(0.6, 0.4, 0.2, 0.05))
	draw_texture_rect_region(e[0], R4(Rect2(Vector2(q.get_center().x - rg.size.x / 2, q.end.y - 4 - rg.size.y), rg.size)), rg, col)
func foot(n: String, c: Vector2, s := 1.0, col := Color.WHITE) -> void:
	var e = A.get(n); if e == null: return
	draw_texture_rect_region(e[0], R4(Rect2(c - Vector2(e[2], e[3]) * s, e[1].size * s)), e[1], col)
func dyed(c: Color, k: Array, i: int) -> Color: return Color(100.0 + int(k[i * 2 + 1]) + 12 * (int(k[6 + i]) + 1), c.g, 0.0, c.a) # the portrait shader reads it as a number
func doll(wp: String, k: Array, fr: int, c: Vector2, s := 1.0, col := Color.WHITE) -> void: # you, as you are dressed
	var n := ["DH%s%d_%d" % [D.BC[wp], int(k[0]), fr], "DY%s%d_%d" % [D.BC[wp], int(k[2]), fr], "DZ%s%d_%d" % [wp, int(k[4]), fr]]
	if int(k[9]) >= 0: var hc: Color = D.GODS[int(k[9])][1]; for i in 5: draw_circle((c - Vector2(0, 66)) * u, (76.0 - i * 13.0 + 3.0 * sin(t * 2.0 + i)) * s * u, Color(hc, 0.07))
	for i in 3: foot(n[i], c, s, dyed(col, k, i))
	if int(k[8]) >= 0: var gc: Color = (D.GODS[int(k[8])][1] as Color) * 1.7; gc.a = 0.30 + 0.14 * sin(t * 5.0); foot(n[2], c, s, gc)
func bust3(wp: String, k: Array, q: Rect2) -> void:
	nine("slot", q, 6); for i in 5: draw_circle((q.get_center() + Vector2(0, 8)) * u, minf(q.size.x, q.size.y) * (0.46 - i * 0.07) * u, Color(0.6, 0.4, 0.2, 0.05))
	var win := Rect2(-(q.size.x - 8) / 2.0, -156.0, q.size.x - 8, q.size.y - 8); var n := ["DH%s%d_0" % [D.BC[wp], int(k[0])], "DY%s%d_0" % [D.BC[wp], int(k[2])], "DZ%s%d_0" % [wp, int(k[4])]]
	for i in 3:
		var e = A.get(n[i]); if e == null: continue
		var lr := Rect2(-e[2], -e[3], e[1].size.x, e[1].size.y); var h := lr.intersection(win); if h.size.x <= 0.0 or h.size.y <= 0.0: continue
		draw_texture_rect_region(e[0], R4(Rect2(q.position + Vector2(4, 4) + h.position - win.position, h.size)), Rect2(e[1].position + h.position - lr.position, h.size), dyed(Color(1.1, 1.06, 1.0), k, i))
func nine(n: String, r: Rect2, b: float, col := Color.WHITE) -> void:
	var e: Array = A.get(n, A.slot); var s: Rect2 = e[1]; var xs := [r.position.x, r.position.x + b, r.end.x - b, r.end.x]; var ys := [r.position.y, r.position.y + b, r.end.y - b, r.end.y]; var sx := [s.position.x, s.position.x + b, s.end.x - b, s.end.x]; var sy := [s.position.y, s.position.y + b, s.end.y - b, s.end.y]
	var big := r.size.x > 70 or r.size.y > 70 or n.begins_with("btn")
	if big and n != "mframe": # one cut of stone behind it all
		var dk := n.begins_with("slot"); var k: Color = {"panel": Color(1, 1, 1), "btn": Color(1.18, 1.14, 1.08), "btng": Color(1.62, 1.16, 0.60), "btnr": Color(1.55, 0.50, 0.42)}.get(n, Color(0.42, 0.38, 0.36)); var z := r.size.min(Vector2(958, 446)); var at := ((r.position * Vector2(1.0, 0.9)).posmodv(Vector2(960, 448) - z + Vector2.ONE)).floor(); draw_texture_rect_region(slab, R4(r.grow(-2)), Rect2(at, z), k * col)
		if not dk and n != "panel": for g in 5: box(Rect2(r.position + Vector2(4, 4 + g * 2), Vector2(r.size.x - 8, 2)), Color(1, 0.94, 0.8, 0.055 - g * 0.011)); box(Rect2(r.position + Vector2(4, r.size.y - 6 - g * 2), Vector2(r.size.x - 8, 2)), Color(0, 0, 0, 0.30 - g * 0.06))
		elif dk: for g in 6: box(Rect2(r.position + Vector2(5, 5 + g * 3), Vector2(r.size.x - 10, 3)), Color(0, 0, 0, 0.42 - g * 0.07))
	if big and n.begins_with("btn"): # a clean bevel, cut once
		var ed: Color = {"btn": Color("8a7650"), "btng": Color("d8a84c"), "btnr": Color("c08a44")}[n] * col
		draw_rect(R4(r), Color(0.04, 0.03, 0.025, col.a), false, 2.0 * u); draw_rect(R4(r.grow(-1.6)), ed, false, 1.4 * u); draw_rect(R4(r.grow(-3.2)), Color(0.05, 0.04, 0.03, 0.8 * col.a), false, 1.0 * u)
		box(Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8, 1.2)), Color(1, 0.95, 0.82, 0.30 * col.a)); box(Rect2(r.position + Vector2(4, r.size.y - 5.2), Vector2(r.size.x - 8, 1.2)), Color(0, 0, 0, 0.5 * col.a))
		for q in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]: var c = (q as Vector2) + (r.get_center() - q).sign() * 1.6; draw_colored_polygon(PackedVector2Array([(c + Vector2(0, -3.2)) * u, (c + Vector2(3.2, 0)) * u, (c + Vector2(0, 3.2)) * u, (c + Vector2(-3.2, 0)) * u]), ed.lightened(0.25))
		return
	for j in 3: for i in 3: # the frame round it repeats, never stretches
		if i == 1 and j == 1 and big: continue
		var sw: float = sx[i + 1] - sx[i]; var sh: float = sy[j + 1] - sy[j]; var y: float = ys[j]
		while y < ys[j + 1] - 0.01:
			var hh: float = minf(sh, ys[j + 1] - y); var x: float = xs[i]
			while x < xs[i + 1] - 0.01:
				var hw: float = minf(sw, xs[i + 1] - x); var p0 := (Vector2(x, y) * u).round(); draw_texture_rect_region(e[0], Rect2(p0, (Vector2(x + hw, y + hh) * u).round() - p0), Rect2(sx[i], sy[j], hw, hh), col); x += sw
			y += sh
func btn(r: Rect2, s: String, on := true, st := "btn", z := 13.0) -> bool:
	var h := held(r) and on; nine(st, r, 9, Color(0.75, 0.75, 0.75) if h else Color.WHITE if on else Color(0.5, 0.5, 0.5, 0.8)); tx(r.get_center() + Vector2(0, z * 0.36 + (1 if h else 0)), s, z, (GOLD if h else INK) if on else DIM, 1, fs, r.size.x - 14)
	if tap(r): if on: w.sfx("tick", -6); return true
	return false
func panel(r: Rect2, title := "") -> void:
	nine("panel", r, 22); if title != "": tx(Vector2(r.get_center().x, r.position.y + 35), title, 19, GOLD, 1, ft)
func close_btn(r: Rect2) -> bool: var q := Rect2(r.end.x - 47, r.position.y + 3, 44, 44); nine("btnr", Rect2(q.position + Vector2(8, 8), Vector2(28, 28)), 9); tx(q.get_center() + Vector2(0, 5), "X", 14, INK, 1, fs); return tap(q)
func cell(r: Rect2, it, on := false) -> bool:
	nine("slotg" if on else "slot", r, 6)
	if it is Dictionary and not it.is_empty():
		var c: Color = D.RCOL[int(it.r)]; box(r.grow(-5), Color(c.r, c.g, c.b, 0.0 if it.r == 0 else 0.16 + (0.10 * sin(t * 3.0) if it.r >= 3 else 0.0))); im(P.icon(it), r.get_center(), maxf(1.0, r.size.x / 43.0), Color(1.42, 1.38, 1.30)); if it.r >= 1: box(Rect2(r.position + Vector2(5, r.size.y - 7), Vector2(r.size.x - 10, 2)), c)
		if P.gwake(it) > 0: var gc: Color = D.GODS[int(it.gb.g)][1]; draw_rect(R4(r.grow(-4)), Color(gc, 0.65 + 0.3 * sin(t * 4.0)), false, 1.6 * u)
		badge(it, r)
		if it.has("new"): im("i_gold", r.position + Vector2(r.size.x - 9, 10), 0.01); draw_circle((r.position + Vector2(r.size.x - 9, 9)) * u, 3 * u, RED)
	return tap(r)
# ------------------------------------------------------------ frame
func _process(dt: float) -> void:
	t += dt; opened += dt; won_t += dt; fade = maxf(0.0, fade - dt * 1.6); hurtv = maxf(0.0, hurtv - dt * 2.0); sc_v = lerpf(sc_v, 0.0, 1.0 - exp(-dt * 8.0)); if drag != 0.0: sc_v = drag; 
	scroll += drag if drag != 0.0 else sc_v; drag = 0.0
	for c in said: c[2] += dt
	if trade.size() and trade.st != "on":
		trade.t += dt; if trade.t > 25.0: tsend(trade.id, {"k": "tr", "s": "no"}); trade_end("No answer from %s" % trade.n)
	for a in [bans, feeds]: for i in range(a.size() - 1, -1, -1): a[i][-1] += dt; if a[i][-1] > (3.0 if a == bans else 4.0): a.remove_at(i)
	for k in pulse: pulse[k] = maxf(0.0, pulse[k] - dt)
	if said_ash > 0.0 and scr == "": said_ash -= dt; if said_ash <= 0.0: say_big("The old stone is carved anew", "Every class shares one web of abilities now. Your points are back.", Color("ffe2a0"))
	if scr == "" and w.L:
		if stick_id >= 0: w.stick = ((stick_p - stick_o) / 40.0).limit_length(1.0)
		else:
			var k := Vector2(int(keys.get(KEY_D, false) or keys.get(KEY_RIGHT, false)) - int(keys.get(KEY_A, false) or keys.get(KEY_LEFT, false)), int(keys.get(KEY_S, false) or keys.get(KEY_DOWN, false)) - int(keys.get(KEY_W, false) or keys.get(KEY_UP, false))); if not m.bot: w.stick = k.normalized()
		mapt -= dt; if mapt <= 0.0: mapt = 0.3; chart()
	queue_redraw()
func _draw() -> void:
	sheet_(); hot = []; var play = w.L != null and not w.attract and not scr in ["title", "create"]; orbs[0].visible = play and scr == ""; orbs[1].visible = orbs[0].visible
	match scr:
		"title": title()
		"create": create()
		_:
			if play:
				if scr == "": world_text(); hud()
				else: box(Rect2(Vector2.ZERO, V), Color(0.01, 0.008, 0.006, 0.62)); call("s_" + scr)
				if scr == "": feedlist()
	if fade > 0.0: box(Rect2(Vector2.ZERO, V), Color(0, 0, 0, fade))
	hand()
	hot2 = hot; taps.clear(); downs.clear()
func sp(p: Vector2) -> Vector2: return p - w.camf
func world_text() -> void:
	var used: Array = [Rect2(V.x / 2 - 150, 0, 300, 58)]; var names: Array = []; var dull: Array = []; var busy: bool = w.combat > 1.0; var hs_: Vector2 = World.iso(w.me.p) - w.camf; var me_ := Rect2(hs_.x - 19, hs_.y - 64, 38, 66); var dt := get_process_delta_time()
	for o in w.loot:
		o.erase("lb")
		if o.land and not o.get("want", false) and o.it.size() and (o.p as Vector2).distance_to(w.me.p) < 18.0:
			if o.it.is_empty() or int(o.it.r) > 0 or bool(o.up) and P.can(o.it, w.H.cls) or (o.p as Vector2).distance_to(w.me.p) < 2.4: names.append(o)
			else: dull.append(o)
	names.sort_custom(func(a, b): # best first, and the same order every frame, or they jump about
		var ra: int = int(a.it.get("r", 2)) if a.it.size() else 2; var rb: int = int(b.it.get("r", 2)) if b.it.size() else 2
		return ra > rb if ra != rb else a.has("sl") if a.has("sl") != b.has("sl") else a.t > b.t if a.t != b.t else a.q.x > b.q.x)
	used.append(Rect2(0, 0, (254 if peek != null else 214) + safe, col_y + 8)); used.append(Rect2(V.x - 236 - safe, 0, 236 + safe, 146)); used.append(Rect2(mid() - 178, V.y - 104, 356, 104)); used.append(Rect2(V.x - 244 - safe, V.y - 232, 244 + safe, 232)) # what the screen needs for itself
	if bans.size(): used.append(Rect2(V.x / 2 - 190, 54, 380, 60)) # a great name is being read out up there
	var shown := 0; var most := 5 if busy else 12; var marks: Array = []
	for o in dull: var s: Vector2 = World.iso(o.p) - w.camf; marks.append([s - Vector2(0, 21), D.RCOL[0].darkened(0.25)]) # plain things only get a mark until you are standing by them
	for o in names: # flat, solid, every one of them. a fight keeps only the better ones, the rest keep a mark
		var it_: bool = o.it.size() > 0; var r := int(o.it.r); var nm: String = o.it.n; var col: Color = D.RCOL[r]
		var s: Vector2 = World.iso(o.p) - w.camf; if s.x < -20 or s.y < 0 or s.x > V.x + 20 or s.y > V.y: o.erase("sl"); continue
		var b := Rect2(); var ok := false; var z_ := 13.0 if r > 0 else 11.0
		if shown < most and not (busy and r == 0):
			var gs: Array = gist(o.it) if it_ and not busy else []; var gw := 0.0
			for e in gs: gw += fb.get_string_size(e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(13.0 * u)).x / u + 24.0
			var gh := 15.0 if gs.size() else 0.0; var sz := Vector2(fb.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z_ * u)).x / u * (1.0 if r > 0 else 1.10) + 15.0, 19.0 if r > 0 else 16.5); sz.x = maxf(sz.x, gw + 8.0); sz.y += gh; var at := [Vector2(-sz.x / 2, 9), Vector2(-sz.x / 2, -46 - gh), Vector2(18, -16), Vector2(-sz.x - 18, -16), Vector2(-sz.x / 2, 30 + gh), Vector2(-sz.x / 2, -67 - gh * 2), Vector2(-sz.x / 2, 51 + gh * 2), Vector2(-sz.x / 2, -88 - gh * 3), Vector2(-sz.x / 2, 72 + gh * 3)]; var was_: int = o.get("sl", -1)
			for k in ([was_] if was_ >= 0 else []) + range(9): # where it was, else under it, over it, beside it
				b = Rect2(s + at[k], sz); if b.position.x < 4 or b.end.x > V.x - 4 or b.position.y < 2: continue
				ok = true
				for q in used: if (q as Rect2).intersects(b.grow(1.0)): ok = false; break
				if ok and me_.intersects(b): # you may walk over a name. stand on it and it moves aside
					if k == was_: o["ov"] = o.get("ov", 0.0) + dt; ok = o.ov < 0.6
					else: ok = false
				if ok: if k != was_: o["ov"] = 0.0
				if ok: o["sl"] = k; break
		if not ok:
			o.erase("sl"); if it_: marks.append([s - Vector2(0, 21), col])
			continue
		o["lb"] = b; shown += 1; used.append(b)
		if it_:
			for q in taps.size(): # a quick tap on the name and it is yours
				if b.grow(9).has_point(taps[q]) and not hot2.any(func(h): return (h as Rect2).has_point(taps[q])): taps.remove_at(q); o["want"] = true; w.sfx("tick", -6); break
			if int(w.H.found) < 3 and shown == 1 and not busy: tx(Vector2(b.get_center().x, b.end.y + 14), "Tap to pick up", 13, Color("ffe8b0"), 1, fs)
		slate(b, col); var gs_: Array = gist(o.it) if it_ and not busy else []; tx(Vector2(b.position.x + 8, b.end.y - 5 - (15.0 if gs_.size() else 0.0)), nm, z_ / 1.10, col); var gx := b.position.x + 8
		for e in gs_: # what it would do for you, without picking it up
			var gc: Color = UPC if e[1] > 0 else DNC if e[1] < 0 else DIM; if e[1] != 0: arrow(Vector2(gx + 4, b.end.y - 9), 3.6, gc, e[1] < 0); gx += 11.0
			tx(Vector2(gx, b.end.y - 5), e[0], 10.0, gc); gx += fb.get_string_size(e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(13.0 * u)).x / u + 13.0
	for e in marks: # a small stone in its colour over anything that has no name just now
		var mk: Vector2 = e[0]; if used.any(func(z): return (z as Rect2).grow(5.0).has_point(mk)): continue
		draw_colored_polygon(PackedVector2Array([(mk + Vector2(0, -5)) * u, (mk + Vector2(4.5, 0)) * u, (mk + Vector2(0, 5)) * u, (mk + Vector2(-4.5, 0)) * u]), Color(0, 0, 0, 0.85)); draw_colored_polygon(PackedVector2Array([(mk + Vector2(0, -3.4)) * u, (mk + Vector2(3, 0)) * u, (mk + Vector2(0, 3.4)) * u, (mk + Vector2(-3, 0)) * u]), e[1])
	for q in range(taps.size() - 1, -1, -1): # or tap the thing where it lies: whichever is nearest your finger
		if hot2.any(func(h): return (h as Rect2).has_point(taps[q])): continue
		var hit = null; var hd := 27.0
		for o in w.loot:
			if not o.land or o.it.is_empty() or o.get("want", false): continue
			var td: float = (World.iso(o.p) - w.camf - Vector2(0, 8)).distance_to(taps[q]); if td < hd: hd = td; hit = o
		if hit != null: taps.remove_at(q); hit["want"] = true; w.sfx("tick", -6)
	var lab: Array = [Rect2(0, 0, 196 + safe, 112)] # where a place has its name written, and where your own road is written: no number flies through it
	if w.streak >= 5: lab.append(Rect2(V.x - 300 - safe, 48, 184, 86))
	for o in w.L.objs:
		if o.has("gone"): continue
		var nm: String = {"elder": w.L.def.get("who", ""), "smith": "Merchant", "gamb": "Gambler", "stash": "Stash", "flag": "Party", "gate": "Waygate", "exit": "Way Out", "deeper": "Way Down", "back": "Portal", "ev": D.HAPPEN[int(o.get("e", 0))][0]}.get(o.k, ""); if nm == "" and o.k == "door": nm = o.hn if o.has("hn") else w.L.def["dun" if o.to == 1 else "dun2"].n
		if nm == "": continue
		var s: Vector2 = World.iso(Vector2(o.x, o.y)) - w.camf - Vector2(0, {"flag": 92, "stash": 36, "gate": 44, "exit": 44, "deeper": 44, "door": 78, "back": 96}.get(o.k, 64)); if s.x > -40 and s.x < V.x + 40 and s.y > 0 and Vector2(o.x, o.y).distance_to(w.me.p) < 9 and not (s.x > V.x - 214 and s.y < 158) and not (s.x < 190 and s.y < 90) and not (foe_shown and s.y < 74 and absf(s.x - V.x / 2) < 200):
			var hw := fs.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, int(12.5 * u)).x / u / 2 + 8.0; var lr := Rect2(s.x - hw, s.y - 15, hw * 2, 22)
			if not lab.any(func(z): return (z as Rect2).intersects(lr)): lab.append(lr); plate(s, nm, 12.5); tx(s, nm, 12.5, GOLD, 1, fs)
		if o.k == "elder" and w.L.area == w.qarea() and w.quest().size() and w.quest()[0] == "talk": tx(s - Vector2(0, 15 + sin(t * 4) * 2), "!", 24, Color("ffd040"), 1, ft)
	for x in w.texts:
		var xp_: Vector2 = x.p - w.camf + Vector2(x.vx * x.t, 0); var up_ := -34.0 * (1.0 - pow(1.0 - minf(x.t * 1.5, 1.0), 2.0)); var top_ := 14.0
		if xp_.x > V.x - 180 - safe: top_ = 156.0
		elif w.streak >= 5 and xp_.x > V.x - 268 - safe: top_ = 134.0
		elif xp_.x > V.x - 250 - safe: top_ = 60.0
		elif (foe_shown or w.happ.size()) and absf(xp_.x - V.x / 2) < 176.0: top_ = 92.0 if foe_shown and (w.happ.size() or bans.size()) else 60.0
		if lab.any(func(z): return (z as Rect2).has_point(xp_ + Vector2(0, up_))): continue
		if xp_.y < top_ or xp_.y > V.y - 92 and absf(xp_.x - mid()) < 176.0: continue # numbers stay out of the frames
		xp_.y = maxf(xp_.y + up_, top_)
		var k: float = x.t; var z := 12.5; var c: Color = x.c
		if x.b == 2: z = 19.0 * (1.0 + 0.9 * maxf(0.0, 0.14 - k) / 0.14)
		elif x.b == 1: z = 16.0
		c.a = clampf((1.0 if x.b else 0.75) * 3.0 - k * 3.0, 0, 1); tx(xp_, x.s, z, c, 1)
	for id in w.others:
		var o: Dictionary = w.others[id]; var s: Vector2 = World.iso(o.p) - w.camf - Vector2(0, 66); if s.x < -60 or s.y < -20 or s.x > V.x + 60 or s.y > V.y + 60: continue
		tx(s, o.n, 11, Color("8fd0ff") if w.friend(id) else Color("d8ccb4"), 1, fs); tx(s + Vector2(0, 9), "Level %d" % int(o.l), 8.5, DIM, 1)
		if o.et > 0.0: var ww := fb.get_string_size(EMO[o.e], HORIZONTAL_ALIGNMENT_LEFT, -1, int(11 * u)).x / u; nine("btn", Rect2(s.x - ww / 2 - 10, s.y - 34, ww + 20, 20), 9); tx(s - Vector2(0, 20), EMO[o.e], 11, INK, 1)
func slate(r: Rect2, c: Color, a := 1.0) -> void: # one flat dark piece and a thin edge of colour. nothing shows through it
	box(r, Color(0.047, 0.043, 0.040, a)); box(Rect2(r.position, Vector2(2.5, r.size.y)), Color(c.r, c.g, c.b, a))
func plate(s: Vector2, nm: String, z: float) -> void: # a little dark behind a name, so it reads on snow and on fire
	var ww := fs.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * u)).x / u + 44.0; soft(Rect2(s.x - ww / 2, s.y - z - 10, ww, z + 24), 0.72)
func glyph(n: String, c: Vector2, s: float, col := Color.WHITE) -> void: im(n, c, s, col)
func skill_icon(s: String, r: Rect2, dark := 0.0) -> void:
	nine("slot", r, 6); im("k_" + s, r.get_center(), (r.size.x - 8) / 44.0); if dark > 0.0: box(Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8, (r.size.y - 8) * dark)), Color(0, 0, 0, 0.72))
func thumb() -> Vector2: return Vector2(V.x - 62 - safe * 0.35, V.y - 58) # the corner is clear of the camera: only the middle of that edge is not
func mid() -> float: return minf(V.x / 2, thumb().x - 148.0 - 30.0 - 178.0) # the globes give way to the potion
func hud() -> void:
	var H: Dictionary = w.H; var cx := mid(); var by := V.y - 50.0; var dt := get_process_delta_time(); var hp: float = clampf(w.me.hp / w.S.maxhp, 0, 1); shown_hp = lerpf(shown_hp, hp, 1.0 - exp(-dt * 9.0)); shown_fu = lerpf(shown_fu, w.fury, 1.0 - exp(-dt * 7.0))
	# level and progress, between the globes
	nine("panel", Rect2(cx - 88, V.y - 46, 176, 50), 20); var xp: float = H.xp / float(P.need_of(H)); tx(Vector2(cx, V.y - 21), "Level %d" % int(H.l) + ("  +%d" % int(H.par) if int(H.get("par", 0)) > 0 else ""), 15, GOLD, 1, fs); box(Rect2(cx - 62, V.y - 14, 124, 6), Color("0c0908")); box(Rect2(cx - 62, V.y - 14, 124 * xp, 6), Color("c8963e")); for i in range(1, 5): box(Rect2(cx - 62 + 24.8 * i, V.y - 14, 1, 6), Color(0, 0, 0, 0.7))
	for i in range(w.took_.size() - 1, -1, -1):
		var ge: Dictionary = w.took_[i]; ge.t += dt; if ge.t > 1.1: w.took_.remove_at(i); continue
		var hp_: Vector2 = World.iso(w.me.p) - w.camf; var gk: float = ge.t / 1.1; var at_ := hp_ + Vector2(((i % 5) - 2) * 9.0, -66.0 - 46.0 * (1.0 - pow(1.0 - gk, 2.5))); im("gC%d" % ge.c, at_, 1.25 + 0.5 * maxf(0.0, 0.2 - ge.t) / 0.2, Color(1.4, 1.36, 1.3, clampf((1.0 - gk) * 3.0, 0, 1)))
	if w.hoard_t > 0.0:
		w.hoard_t -= dt; var ha := clampf(w.hoard_t * 2.0, 0, 1); var hb := Rect2(cx - 74, V.y - 55, 148, 5); box(hb.grow(1.5), Color(0.02, 0.015, 0.01, 0.85 * ha)); box(Rect2(hb.position, Vector2(hb.size.x * clampf(int(P.d.get("horn", 0)) / float(P.horn_need()), 0, 1), 5)), Color(0.88, 0.16, 0.12, ha))
	var gs: Array = w.S.get("grant", []); var gx0 := cx - (gs.size() - 1) * 16.0
	for i in gs.size():
		var g: Array = gs[i]; var key: String = "g_" + g[0] + g[2]; var full_ := P.grant_wait(w.S, g[0]); var left: float = clampf(w.me.cds.get(key, 0.0), 0.0, full_); var gc := Vector2(gx0 + i * 32.0, V.y - 72); var ec: Color = D.ECOL[D.SK[g[0]].el]; var pop: float = w.fired_.get(key, 0.0); if pop > 0.0: w.fired_[key] = pop - dt
		disc("k_" + g[0], gc, 11.5 + 4.0 * maxf(pop, 0.0), Color(1.15, 1.12, 1.06, 0.95) if left <= 0.0 or pop > 0.0 else Color(0.52, 0.52, 0.56, 0.92)); draw_arc(gc * u, 12.8 * u, 0, TAU, 32, Color(0, 0, 0, 0.6), 2.2 * u); draw_arc(gc * u, 12.8 * u, -PI / 2, -PI / 2 + TAU * (1.0 - left / full_), 32, ec, 2.0 * u)
		if left >= 0.5: tx(gc + Vector2(0, 5), str(int(ceilf(left))), 13, Color.WHITE, 1, fb)
		if tap(Rect2(gc - Vector2(15, 15), Vector2(30, 30))): gtip = [g, 5.0]; w.sfx("tick", -8)
	if gtip.size():
		gtip[1] -= dt; var g: Array = gtip[0]; var nm_: String = (H.eq.get(g[2], {}) as Dictionary).get("n", ""); var t_ := "%s casts %s by itself every %.1f seconds" % [nm_.get_slice(",", 0), D.SK[g[0]].n, P.grant_wait(w.S, g[0])]; var ww := fb.get_string_size(t_, HORIZONTAL_ALIGNMENT_LEFT, -1, int(12 * u)).x / u * 1.08 + 26.0; var tr_ := Rect2(cx - ww / 2, V.y - 118, ww, 20); slate(tr_, D.ECOL[D.SK[g[0]].el]); tx(tr_.get_center() + Vector2(0, 4.4), t_, 11, INK, 1); if gtip[1] <= 0.0: gtip = []
	for i in 2:
		var c := Vector2(cx + (-131 if i == 0 else 131), by - 3); var o: ColorRect = orbs[i]; var z := Vector2(51, 44); o.position = ((c - z) * u).round(); o.size = z * 2 * u; var sm: ShaderMaterial = o.material; sm.set_shader_parameter("lv", shown_hp if i == 0 else shown_fu); sm.set_shader_parameter("t", t * (1.0 if i == 0 else 1.0 + w.fury * 2.0)); sm.set_shader_parameter("px", z * 2); sm.set_shader_parameter("hit", clampf(w.me.hit * 6.0, 0, 1) if i == 0 else (0.5 + 0.5 * sin(t * 8.0) if w.fury >= 1.0 else 0.0))
		sloshv[i] += ((clampf((w.me.mv.x - w.me.mv.y) * 0.05, -0.24, 0.24) - slosh[i]) * 70.0 - sloshv[i] * 4.5) * dt; slosh[i] += sloshv[i] * dt; sm.set_shader_parameter("tilt", slosh[i] * (1.0 if i == 0 else -1.0)) # it is only drink. it goes where you go
		hot.append(Rect2(c - Vector2(46, 42), Vector2(92, 84)))
	tx(Vector2(cx - 146, by - 11), D.num(ceilf(w.me.hp)), 13, INK, 1, fs); if w.shl >= 1.0: tx(Vector2(cx - 146, by - 25), "+" + D.num(ceilf(w.shl)), 12.5, Color("a8d0ff"), 1, fs)
	if w.boon_t > 0.0: tx(Vector2(cx, V.y - 92), "%s  %d" % [D.BOON[w.boon][0], int(ceilf(w.boon_t))], 13, Color("9fd0ff"), 1, fs)
	if w.fury >= 1.0: soft(Rect2(cx + 92, by - 34, 108, 36), 0.95); soft(Rect2(cx + 104, by - 30, 84, 28), 0.9); tx(Vector2(cx + 146, by - 11), "Unleash", 15.5, Color("ffffff").lerp(Color("ffe39a"), 0.5 + 0.5 * sin(t * 8)), 1, fs)
	if down(Rect2(cx + 82, by - 42, 92, 86)): w.unleash()
	# right thumb
	var A0 := thumb(); var arc := func(rad: float, deg: float) -> Vector2: return A0 + Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg))) * rad
	var ar := Rect2(A0 - Vector2(48, 48), Vector2(96, 96)); w.hold = pressing(ar.grow(4)) and w.me.hp > 0.0; hot.append(ar.grow(4)); var ac := A0 + (Vector2(0, 1.5) if w.hold else Vector2.ZERO)
	hot_a = move_toward(hot_a, 0.94 if w.combat > 0.0 or w.hold else 0.46, dt * 3.0); var ha := hot_a # quiet until there is a fight
	ringy(ac, 41.0, 1.0, INK, ha * (1.0 if w.hold else 0.75)); im("I%s%d" % [w.S.w, int((H.eq.get("weapon", {}) as Dictionary).get("t", 1))], ac, 1.22, Color(1.7, 1.6, 1.45, ha) if w.hold else Color(1.4, 1.35, 1.25, ha))
	if int(H.kills) < 4 and int(H.l) < 2: tx(A0 + Vector2(-4, -54 - absf(sin(t * 4.0)) * 4.0), "Hold to attack", 14, Color("ffe8b0"), 1, fs)
	var kd: float = clampf(w.me.rollcd / (1.1 * w.S.cd), 0, 1); var dc: Vector2 = arc.call(90.0, 180.0); ringy(dc, 24.0, 1.0 - kd, INK, ha); im("i_dash", dc, 0.66, Color(1.2, 1.2, 1.2, ha * (1.0 if kd <= 0.0 else 0.4))); if down(Rect2(dc - Vector2(30, 30), Vector2(60, 60))): w.roll()
	var fc: Vector2 = arc.call(148.0, 184.0); var fa := ha * (1.0 if w.flask >= 1.0 else 0.4); ringy(fc, 22.0, fposmod(w.flask, 1.0) if w.flask < 3.0 else 1.0, Color("e06048"), ha); im("i_flask", fc, 0.62, Color(1.15, 1.1, 1.1, fa)); tx(fc + Vector2(15, 18), str(int(w.flask)), 14, Color(INK.r, INK.g, INK.b, ha), 1, fb); if down(Rect2(fc - Vector2(28, 28), Vector2(56, 56))): w.drink()
	for i in 5: # the hotbar, fanned round the thumb
		var c: Vector2 = arc.call([90.0, 90.0, 148.0, 148.0, 148.0][i], [225.0, 270.0, 209.0, 234.0, 259.0][i]); var rr := Rect2(c - Vector2(30, 30), Vector2(60, 60))
		if i >= H.bar.size(): break
		var s: String = H.bar[i]; var sk_ := P.sk(H, s); var full: float = maxf(sk_.cd * w.S.cd, 0.1); var cd: float = w.me.cds.get(s, 0.0); var col: Color = D.ECOL[sk_.el]; var on: bool = cd <= 0.0
		if on and was.get(s, 0.0) > 0.0: rdy[s] = 0.45; w.sfx("tick", -10)
		if w.nope == s and w.nope_t > 0.0: c.x += sin(w.nope_t * 70.0) * w.nope_t * 14.0
		was[s] = cd; var pr: float = pressed.get(s, 0.0); pressed[s] = maxf(0.0, pr - dt * 6.0); var sc := 1.0 - 0.12 * pr
		disc("k_" + s, c, 25.0 * sc, Color(1.12, 1.10, 1.06, ha) if on else Color(0.34, 0.34, 0.38, ha))
		if on: draw_arc(c * u, 26.0 * u * sc, 0, TAU, 48, Color(col.r, col.g, col.b, ha * 0.8), 1.6 * u)
		if on and w.can_weave(s): # another path than the last one: two threads run round it
			for q in 2: var a8 := t * 3.2 + q * PI; draw_arc(c * u, 28.5 * u * sc, a8, a8 + 1.5, 16, Color(1.0, 0.90, 0.58, ha), 2.4 * u, true)
		elif not on:
			var f := cd / full; draw_arc(c * u, 26.0 * u, 0, TAU, 48, Color(0, 0, 0, 0.45 * ha), 2.0 * u); draw_arc(c * u, 26.0 * u, -PI / 2, -PI / 2 + TAU * (1.0 - f), 48, Color(col.r, col.g, col.b, ha), 2.2 * u); tx(c + Vector2(0, 7), str(int(ceilf(cd))) if cd >= 1.0 else "%.1f" % maxf(cd, 0.1), 19, Color(1, 1, 1, ha), 1, fb)
		if rdy.get(s, 0.0) > 0.0: rdy[s] -= dt; var z: float = 1.0 - rdy[s] / 0.45; draw_arc(c * u, (26.0 + 10.0 * z) * u, 0, TAU, 48, Color(col.r, col.g, col.b, 1.0 - z), 2.0 * u)
		if i == 0 and int(H.get("cast", 0)) < 2 and on and H.bar.size() < 3: tx(c + Vector2(0, -34 - absf(sin(t * 4.0)) * 3.0), "Tap", 14, Color("ffe8b0"), 1, fs)
		if down(rr): pressed[s] = 1.0; w.cast(s); if OS.has_feature("mobile"): Input.vibrate_handheld(14)
	var use_r := Rect2(V.x - 158 - safe, 144, 148, 31) # beside the map, off the field
	if w.near and w.near.k != "chest":
		var s: String = {"elder": "Speak", "smith": "Trade", "gamb": "Gamble", "stash": "Stash", "flag": "Party", "gate": "Travel", "door": "Enter", "exit": "Leave", "deeper": "Go deeper", "back": "Go back", "ev": D.HAPPEN[int(w.near.get("e", 0))][2]}.get(w.near.k, "Use"); nine("btng", use_r, 9, Color.WHITE.lerp(Color(1.3, 1.2, 1.0), 0.5 + 0.5 * sin(t * 5))); tx(use_r.get_center() + Vector2(0, 6), s, 17, INK, 1, fs); if down(use_r.grow(4)): use(); return
	# runestones want a hand laid on them
	for o in w.L.objs: if o.k == "rune" and not o.has("gone") and Vector2(o.x, o.y).distance_to(w.me.p) < 1.7: var r := use_r; nine("btng", r, 9); tx(r.get_center() + Vector2(0, 5.5), "Break", 17, INK, 1, fs); var bn_: Array = D.BOON[clampi(int(str(o.n).get_slice("_", 1)), 0, 3)]; slate(Rect2(r.end.x - 236, r.end.y + 4, 236, 21), D.ECOL[4]); tx(Vector2(r.end.x - 118, r.end.y + 19.5), "Guarded.  %s: %s" % bn_, 12.5, INK, 1, null, 226); if down(r.grow(4)): w.quest_rune(o); break
	# menu row
	var x := V.x - 46 - safe; var bn := 0
	for e in [["i_bag", "bag"], ["i_tree", "tree"], ["i_quest", "log"], ["i_map", "menu"], ["i_portal", "port"]]:
		var r := Rect2(x - 46 * bn, 6, 42, 42); nine("slot", r, 6); glyph(e[0], r.get_center(), 0.62); bn += 1
		if e[1] == "tree" and H.sp > 0: tx(r.position + Vector2(33, 15), str(int(H.sp)), 14, Color("ffd040"), 1, fs)
		if e[1] == "bag": for it in H.bag: if it.has("new"): draw_circle((r.position + Vector2(35, 8)) * u, 3.5 * u, RED); break
		if e[1] == "port": # home, once every five minutes
			var pl: int = w.port_left(); var home: bool = w.in_camp()
			if pl > 0 or home: box(r.grow(-3), Color(0.03, 0.028, 0.025, 0.78))
			if pl > 0: tx(r.get_center() + Vector2(0, 5), "%d:%02d" % [pl / 60, pl % 60], 13, INK, 1, fb)
			if tap(r): if w.L.kind == "over" or pl > 0 or m.can_lead(): w.portal()
			continue
		if tap(r): open(e[1]); return
	if H.sp > 0 and H.bar.is_empty(): tx(Vector2(V.x - 242 - safe, 32), "Learn your first ability", 15, Color("ffe8b0").lerp(GOLD, 0.5 + 0.5 * sin(t * 5.0)), 2, fs)
	way(); people(); fightv = move_toward(fightv, 1.0 if w.combat > 0.6 else 0.0, dt * 3.0); var mm_ := Vector2(146, 84).lerp(Vector2(112, 64), fightv).round(); minimap(Rect2(V.x - 10 - safe - mm_.x, 56, mm_.x, mm_.y)); tracker(Vector2(10 + safe, 18)); boss_bar(); happ_bar(); banners()
	var y := 0.0; var my := col_y + 16.0
	if w.net and w.net.mates.size():
		var ldr: int = w.net.leader()
		for id in w.net.mates:
			var o: Dictionary = w.net.mates[id]; var q := Vector2(12 + safe, my + y); col_y = q.y + 9.0; var nw := tx(q, "%s  %d" % [o.n, int(o.l)], 11, GOLD if id == ldr else INK); box(Rect2(q + Vector2(0, 3), Vector2(96, 5)), Color("120c0a")); box(Rect2(q + Vector2(0, 3), Vector2(96 * clampf(o.hp / maxf(o.mhp, 1), 0, 1), 5)), Color("a8241c"))
			if m.vox.talk.has(id): for z in 3: draw_arc((q + Vector2(nw + 5, -4)) * u, (3.0 + z * 3.2) * u, -0.8, 0.8, 8, Color(0.6, 0.9, 0.5, 0.95 if z == 0 or fmod(t * 4.0, 3.0) > z else 0.25), 1.5 * u)
			y += 26
		var cb := Rect2(10 + safe, my + y - 10, 58, 32); if btn(cb, "Chat", true, "btn", 13.0): open("chat"); return
		if m.gc_ok(): # talk to them. the button says what is true, not what was asked for
			var vb := Rect2(cb.end.x + 4, cb.position.y, 78, 32); var tk_: bool = m.vox.talk.size() > 0
			if m.vox.mode == 2 and m.vox.is != 2: btn(vb, "Starting", false, "btn", 12.0)
			elif m.vox.mode == 2:
				if btn(vb, "Mic on" if m.vox.mic else "Mic off", true, "btng" if m.vox.mic else "btnr", 13.0): m.voice(2, not m.vox.mic)
				if m.vox.mic: for z in 5: box(Rect2(vb.position.x + 12 + z * 11, vb.end.y - 7, 9, 2.5), Color("9be070") if z < int(m.vox.lv) else Color(0, 0, 0, 0.45))
			elif btn(vb, "Talk", true, "btng" if tk_ and fmod(t, 1.0) < 0.6 else "btn", 13.0): m.voice(2)
		col_y = cb.end.y + 6.0; var ly := cb.end.y + 16.0; var n := 0
		for k in range(maxi(0, said.size() - 4), said.size()):
			var c: Array = said[k]; if c[2] > 10.0: continue
			var a := clampf((10.0 - c[2]) * 2.0, 0.0, 1.0); var nx := tx(Vector2(12 + safe, ly), c[0] + ":", 12, Color(c[3], a), 0, fs); tx(Vector2(12 + safe + nx + 5, ly), c[1], 12, Color(INK, a), 0, null, 230); ly += 15; n += 1
	offer()
	streak_f = maxf(0.0, streak_f - dt); if streak_f > 0.0: soft(Rect2(V.x - 300 - safe, 114, 180, 34), 0.55 * minf(streak_f, 1.0)); tx(Vector2(V.x - 206 - safe, 135), streak_s, 14.5 + 6 * maxf(0.0, streak_f - 1.7), Color(1.0, 0.50, 0.30, minf(streak_f, 1.0)), 1, ft, 84)
	if w.streak >= 5: soft(Rect2(V.x - 262 - safe, 50, 112, 72 if w.streak >= 10 else 56), 0.62 if w.L.area == 2 and w.L.kind == "over" else 0.34); var z := 22.0 + minf(w.streak, 100) * 0.10 + 5.0 * maxf(0, w.streak_t - 3.0) * 5.0; tx(Vector2(V.x - 206 - safe, 78), str(w.streak), z, Color("ffd890").lerp(RED, minf(w.streak / 60.0, 1.0)), 1, fb); tx(Vector2(V.x - 206 - safe, 92), "kills", 15, DIM, 1, fs); box(Rect2(V.x - 236 - safe, 97, 60 * clampf(w.streak_t / 3.2, 0, 1), 2), RED); if w.streak >= 10: tx(Vector2(V.x - 206 - safe, 113), "+%d%% speed" % int(round(D.rush(w.streak) * 100)), 13, GOLD, 1, fs)
	if stick_id >= 0: draw_arc(stick_o * u, 40 * u, 0, TAU, 40, Color(0.85, 0.75, 0.55, 0.22), 2 * u); draw_circle((stick_o + (stick_p - stick_o).limit_length(40)) * u, 17 * u, Color(0.85, 0.75, 0.55, 0.28))
	if w.me.hp < w.S.maxhp * 0.3 or w.me.hit > 0: var a: float = 0.30 * (0.6 + 0.4 * sin(t * 7)) if w.me.hp < w.S.maxhp * 0.3 else 0.22; for i in 5: draw_rect(R4(Rect2(i * 3, i * 3, V.x - i * 6, V.y - i * 6)), Color(0.6, 0.02, 0.0, a * (1.0 - i / 5.0)), false, 3 * u)
	if w.me.hp <= 0.0: tx(Vector2(cx, V.y * 0.36), "You have fallen", 32, RED, 1, ft); tx(Vector2(cx, V.y * 0.36 + 24), "The hearth calls you back", 14, DIM, 1)
var hot_a := 0.5
func ringy(c: Vector2, rad: float, f: float, col: Color, a: float) -> void: # a quiet button: dark glass and one thin line
	draw_circle(c * u, rad * u, Color(0.03, 0.025, 0.02, 0.62 * a)); draw_arc(c * u, rad * u, -PI / 2, -PI / 2 + TAU * clampf(f, 0.0, 1.0), 56, Color(col.r, col.g, col.b, 0.72 * a), 1.6 * u)
func disc(n: String, c: Vector2, rad: float, col: Color) -> void: # an icon cut to a circle
	var e = A.get(n); if e == null: return
	var tz: Vector2 = (e[0] as Texture2D).get_size(); var m: Vector2 = e[1].get_center(); var h: Vector2 = e[1].size * 0.45; var pts := PackedVector2Array(); var uv := PackedVector2Array()
	for i in 36: var d := Vector2.from_angle(i * TAU / 36.0); pts.append((c + d * rad) * u); uv.append((m + d * h) / tz)
	draw_polygon(pts, PackedColorArray([col]), uv, e[0])
func round_btn(r: Rect2, ic: String, a: float, s: String) -> void:
	var c := r.get_center(); var big: bool = r.size.x > 60; im("ringb" if big else "rings", c, r.size.x / (70.0 if big else 50.0)); var z := r.size.x / 2; if a < 1.0: draw_arc(c * u, (z - 9) * u, -PI / 2, -PI / 2 + TAU * clampf(a, 0, 1), 40, Color(0.80, 0.62, 0.32, 0.75), 2.4 * u)
	im(ic, c - Vector2(0, 2 if s != "" else 0), z / 38.0, Color(1, 1, 1, 0.40 + 0.60 * a)); if s != "": tx(c + Vector2(0, z - 9), s, 10.5, INK, 1, fs)
func use() -> void:
	if w.near == null: return
	match w.near.k:
		"elder": open("tasks"); w.qdone("talk")
		"smith": open("shop")
		"gamb": open("gamble")
		"stash": open("stash")
		"flag": open("party")
		"gate": open("map")
		"door": m.go_dungeon(w.near.to)
		"ev": w.ev("happen", {"i": w.L.objs.find(w.near)}); w.near = null
		"exit": m.go_area(w.L.area, w.L.deep == 0)
		"deeper": m.go_deep(w.L.deep + 1)
		"back": w.go_back()
func happ_bar() -> void: # what you are in the middle of
	var h: Dictionary = w.happ; if h.is_empty() or int(h.e) == 2: return
	var cx := V.x / 2; var y0 := 58.0 if foe_shown else 14.0; var k: float = clampf(h.c / h.len, 0, 1) if h.e == 0 else clampf(h.k / float(h.need), 0, 1); var c: Color = D.ECOL[D.HAPPEN[int(h.e)][3]].lightened(0.25); var warn: bool = h.e == 0 and h.out > 0.3
	for i in 5: box(Rect2(cx - 120 + i * 8, y0 - 12, 240 - i * 16, 36), Color(0.02, 0.015, 0.01, 0.14))
	tx(Vector2(cx, y0 + 4), "Get back in the ring!  %d" % ceili(5.0 - h.out) if warn else "Hold the ring   %d" % ceili(h.len - h.c) if h.e == 0 else "%d of %d   %ds left" % [h.k, h.need, ceili(h.len - h.c)], 15, RED if warn else INK, 1, fs); box(Rect2(cx - 90, y0 + 11, 180, 6), Color("100806")); box(Rect2(cx - 90, y0 + 11, 180 * k, 6), c)
func boss_bar() -> void: # what you are facing: the boss, or the nearest champion
	var b = null; var bd := 9.0
	for q in w.mobs.values():
		if q.boss >= 0 and q.awake: b = q; break
		if q.nm != "" and q.p.distance_to(w.me.p) < bd: bd = q.p.distance_to(w.me.p); b = q
	foe_shown = b != null
	if b == null: return
	var hw := minf(150.0, V.x / 2.0 - 240.0 - safe) if b.boss >= 0 else 96.0; var cx := V.x / 2; for i in 6: box(Rect2(cx - hw * (1.0 - i * 0.09), 2, hw * 2.0 * (1.0 - i * 0.09), 24), Color(0.02, 0.015, 0.01, 0.20 if w.L.area == 2 else 0.13))
	tx(Vector2(cx, 20 if b.boss >= 0 else 17), b.d().n if b.boss >= 0 else b.nm, 16 if b.boss >= 0 else 14, Color("e8c890") if b.boss >= 0 else Color("e8b04a"), 1, fs); nine("slotg", Rect2(cx - hw - 5, 26, hw * 2 + 10, 17), 6); var k: float = clampf(b.hp / b.mhp, 0, 1); box(Rect2(cx - hw, 31, hw * 2, 7), Color("100806")); box(Rect2(cx - hw, 31, hw * 2 * k, 7), Color("9a1a12")); box(Rect2(cx - hw, 31, hw * 2 * k, 2), Color("d84a38"))
	if b.boss >= 0: # how close he is to his knees
		var pk: float = clampf(b.stun / 2.3 if b.stun > 0.0 else b.poise / (b.mhp * 0.15), 0.0, 1.0); box(Rect2(cx - hw, 39.5, hw * 2 * pk, 2), Color("ffe8a0") if b.stun > 0.0 and int(t * 10) % 2 else Color("d8a848"))
		if b.hp < b.mhp: for q in [0.72, 0.30]: box(Rect2(cx - hw + hw * 2 * q, 30, 1, 9), Color(0.05, 0.03, 0.02))
	if b.boss < 0 and b.el != "": plate(Vector2(cx, 55), "Emberblood Dire Wolf", 11.0); tx(Vector2(cx, 55), "%s %s" % [D.ELITE[b.el][0], D.FIRE.get(int(b.t), D.MOB[b.t].n) if w.L.area == 3 else D.MOB[b.t].n], 10.5, D.ECOL[D.ELITE[b.el][1]].lightened(0.3), 1)
func banners() -> void:
	if bans.is_empty(): return
	if w.combat > 1.0 and bans[0].size() > 3 and bans[0][3] < 0.06 and (bans[0][1] as String).begins_with("Level") and holdb < 9.0: holdb += get_process_delta_time(); bans[0][3] = 0.0; return # names can wait until the killing stops
	if foe_shown and not D.BOSSES.any(func(q): return q.say == bans[0][0]) and holdb < 6.0: holdb += get_process_delta_time(); bans[0][3] = minf(bans[0][3], 0.05); return # one name at a time up there
	if w.combat > 1.0 and (bans[0][1] as String).begins_with("Level") and bans[0][3] < 2.6: bans[0][3] = maxf(2.6, bans[0][3]) # the place can introduce itself another time
	holdb = 0.0; var b: Array = bans[0]; if b[3] > 1.3 and bans.size() > 1: bans.pop_front(); return
	var a: float = minf(b[3] * 6.0, 1.0) * clampf((3.0 - b[3]) * 2.0, 0, 1); var c: Color = b[2]; c.a = a; var y := 82.0 if w.L.kind == "dun" or w.me.p.distance_to(w.L.hub) > 13.0 else V.y * 0.665; var z := 23.0 * (1.0 + 0.35 * maxf(0, 0.18 - b[3]) / 0.18)
	if D.BOSSES.any(func(q): return q.say == b[0]) or (foe_shown and b[1] != "" and D.BOSSES.any(func(q): return q.say == b[1])): z *= 0.66; y = 66.0; c = Color(INK.r, INK.g, INK.b, a) # he speaks from under his own name
	var bw := minf(V.x * 0.62, (b[0] as String).length() * z * 0.60 + 170.0); soft(Rect2(V.x / 2 - bw / 2, y - 40, bw, 74 if b[1] != "" else 56), a * (0.80 if w.L and w.L.area == 2 else 0.50)) # gold does not read on snow
	tx(Vector2(V.x / 2, y), b[0], z, c, 1, ft, V.x * 0.62); if b[1] != "": tx(Vector2(V.x / 2, y + 17), b[1], 13, Color(INK.r, INK.g, INK.b, a), 1, null, V.x * 0.7)
func feedlist() -> void: # the last few things worth telling you, in the same place, just as plain
	for i in range(feeds.size() - 1, maxi(-1, feeds.size() - 4), -1):
		var f: Array = feeds[i]; if f[2] > 2.8 or eqr.size.x > 0.0 and toast.size() and f[0] == toast.it.n: continue # the card already says it
		var ww := fb.get_string_size(f[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(13.0 * u)).x / u + 16.0; var b := Rect2(10 + safe, col_y + 5, minf(ww, V.x * 0.5), 20); col_y = b.end.y; slate(b, f[1]); tx(Vector2(b.position.x + 8, b.end.y - 5.5), f[0], 13.0 / 1.10, f[1], 0, null, b.size.x - 12)
var trk_h := 60.0
func tracker(p: Vector2) -> void:
	col_y = p.y + 17.0
	soft(Rect2(-260, -80, 560 + p.x, 150 + trk_h), 0.95 if w.L.area == 2 and w.L.kind == "over" else 0.62) # a little dusk behind the words, for the bright countries
	var H: Dictionary = w.H; var L: Level = w.L; tx(p, L.def.n if L.kind == "dun" else L.def.zones[L.zone_at(w.me.p)], 14, GOLD, 0, fs); tx(p + Vector2(0, 13), "Level %d" % L.lv_at(w.me.p) + ("" if L.kind == "dun" else ",  " + L.def.n), 11.5, INK); var y := p.y + 30; var tk: Dictionary = H.tasks.get(str(L.area), {}); var n := 0
	if L.deep > 0: for q in L.mods: tx(Vector2(p.x, y), D.DEEP[q][0], 12, Color("ff9a70")); col_y = y + 4.0; y += 14
	if L.deep > 0: return
	var q: Array = w.quest(); var gold := Color("ffd860")
	if int(H.get("taste", 0)) == 1 and int(P.d.cur_[D.TASTE.get(H.cls, 0)]) > 0 and w.combat <= 0.0: # the one lesson there is
		tx(Vector2(p.x, y + 2), "Open your bag and pour the blood", 13.2, (D.GODS[D.TASTE.get(H.cls, 0)][1] as Color).lightened(0.25), 0, null, 240); y += 18
	if w.net and w.net.mates.size():
		var same: bool = w.own_q() == w.party_q(); tx(Vector2(p.x, y), "Party quest" if same else "%s's quest" % w.net.mates[w.net.leader()].n if w.net.mates.has(w.net.leader()) else "Party quest", 11, Color("9fd0ff"), 0, fs); y += 14
		if w.capl > 0: tx(Vector2(p.x, y), "Fighting at level %d to help" % w.capl, 11, Color("9fd0ff")); y += 14
	if q.size() and w.tracked() == "main": # the one thing to do next, before anything else
		var here: bool = L.area == w.qarea() or q[0] in ["go", "end"]; var s: String = q[2] if here else "Travel to %s" % D.AREAS[w.qarea()].n; var lv: int = w.qlv() if here else 0
		if qnew > 0.0: qnew -= get_process_delta_time()
		tx(Vector2(p.x, y + 2), s, 13.2, gold.lerp(Color.WHITE, 0.6 * clampf(qnew, 0, 1) * (0.5 + 0.5 * sin(t * 9.0))), 0, null, 240); y += 16
		var at_: Vector2 = w.qat(); var sub := ""
		if lv > int(H.l) + 1 and w.bosses_alive.values().all(func(b): return not b.awake): sub = "You need level %d. Clear hidden dungeons first" % (lv - 1)
		elif at_ != Vector2.INF: sub = "%d steps away" % int(at_.distance_to(w.me.p) * 1.4) if at_.distance_to(w.me.p) > 7.0 else "Right here"
		elif L.kind == "dun" and q[0] in ["boss", "boss2"] and w.bosses_alive.values().all(func(b): return not b.awake): sub = "Somewhere at the far end"
		if sub != "": tx(Vector2(p.x, y), sub, 12.5, INK if lv <= int(H.l) + 1 else Color("ff9a70"), 0, null, 240); y += 14
		col_y = y - 8.0; y += 3
	trk_h = lerpf(trk_h, y, 0.2); if fightv > 0.5 and w.bosses_alive.size(): return # one thing at a time
	for k in tk: # what you took on for the money
		var i := int(k); var d: Array = D.TASKS[L.area][i]; if tk[k] < 0 or tk[k] >= d[2]: continue
		var c := (gold if w.tracked() == str(k) else Color(INK, 0.86)).lerp(Color("ffd040"), pulse.get(i, 0.0)); tx(Vector2(p.x, y), "%s  %d/%d" % [P.task_text(d), int(tk[k]), d[2]] if int(d[2]) > 1 else P.task_text(d), 11, c, 0, null, 214); col_y = y + 4.0; y += 14; n += 1
var qnew := 0.0; var fightv := 0.0
func way() -> void: # a small gold arrow at your shoulder, when the road is not in sight
	var at_: Vector2 = w.tat(); if at_ == Vector2.INF or w.me.hp <= 0.0 or w.happ.size(): return
	var d: float = at_.distance_to(w.me.p); var c: Vector2 = World.iso(w.me.p) - w.camf - Vector2(0, 22); var dv: Vector2 = World.iso(at_ - w.me.p).normalized(); var a := clampf((d - 6.0) / 3.0, 0.0, 1.0) * (0.35 if w.combat > 1.0 else 0.95)
	if a > 0.02:
		var q := c + Vector2(dv.x, dv.y * 0.62) * (58.0 + 4.0 * sin(t * 4.0)); var n := Vector2(-dv.y, dv.x)
		for z in 2: var k := 1.35 if z == 0 else 1.0; draw_colored_polygon(PackedVector2Array([(q + dv * 11.0 * k) * u, (q - dv * 6.0 * k + n * 8.0 * k) * u, (q - dv * 2.0 * k) * u, (q - dv * 6.0 * k - n * 8.0 * k) * u]), Color(0.05, 0.03, 0.01, 0.8 * a) if z == 0 else Color(1.0, 0.84, 0.34, a))
	var s: Vector2 = World.iso(at_) - w.camf; if d < 18.0 and s.x > 0 and s.x < V.x and s.y > 40 and s.y < V.y: # and a mark over the thing itself
		var m := s - Vector2(0, 74 + 5.0 * sin(t * 3.0)); if w.tracked() == "main" and w.quest().size() and w.quest()[0] in ["reach", "slay"]: m.y -= 34.0
		for z in 2: var k := 9.0 if z == 0 else 6.5; draw_colored_polygon(PackedVector2Array([(m + Vector2(0, -k)) * u, (m + Vector2(k * 0.8, 0)) * u, (m + Vector2(0, k)) * u, (m + Vector2(-k * 0.8, 0)) * u]), Color(0.05, 0.03, 0.01, 0.85) if z == 0 else Color(1.0, 0.84, 0.34, 0.95))
# ------------------------------------------------------------ map
func newmap() -> void:
	if w.H.has("ash"): w.H.erase("ash"); said_ash = 1.6
	mapimg = Image.create(w.L.W, w.L.H, false, Image.FORMAT_RGBA8); maptex = ImageTexture.create_from_image(mapimg); mapt = 0.0; fade = 1.0; bans.clear(); bans.append([w.L.def.n, ("Level %d" % (w.L.lvl)) if w.L.kind == "dun" else "Levels %d to %d" % [w.L.def.lv[0] + w.L.tier * 38, w.L.def.lv[1] + w.L.tier * 38], GOLD, 0.0])
func chart() -> void:
	var L: Level = w.L; var c := Vector2i(w.me.p); var ch := false
	for y in range(c.y - 10, c.y + 11): for x in range(c.x - 10, c.x + 11):
		if x < 1 or y < 1 or x >= L.W - 1 or y >= L.H - 1 or (x - c.x) * (x - c.x) + (y - c.y) * (y - c.y) > 104: continue
		if mapimg.get_pixel(x, y).a > 0: continue
		ch = true; var s = L.at(x, y)
		if s == 0: mapimg.set_pixel(x, y, Color(0.55, 0.47, 0.34, 0.34))
		elif L.at(x + 1, y) == 0 or L.at(x - 1, y) == 0 or L.at(x, y + 1) == 0 or L.at(x, y - 1) == 0: mapimg.set_pixel(x, y, Color(0.86, 0.74, 0.52, 0.8) if s == 1 else Color(0.3, 0.45, 0.5, 0.7))
		else: mapimg.set_pixel(x, y, Color(0, 0, 0, 0.004))
	if ch: maptex.update(mapimg)
func minimap(r: Rect2) -> void:
	box(r, Color(0.03, 0.024, 0.02, 0.90)); var k := 1.5; var c := r.get_center(); var mp: Vector2 = w.me.p; var to := func(p: Vector2) -> Vector2: var d := p - mp; return c + Vector2(d.x - d.y, (d.x + d.y) * 0.5) * k
	# the chart, turned to match the ground, cut to the frame by hand
	var tr := Transform2D(Vector2(k, k * 0.5) * u, Vector2(-k, k * 0.5) * u, c * u); var inv := tr.affine_inverse(); var pts := PackedVector2Array([r.position * u, Vector2(r.end.x, r.position.y) * u, r.end * u, Vector2(r.position.x, r.end.y) * u]); var uv := PackedVector2Array(); for q in pts: uv.append(((inv * q) + mp) / Vector2(w.L.W, w.L.H)); 
	draw_polygon(pts, PackedColorArray([Color.WHITE]), uv, maptex)
	var dot := func(p: Vector2, col: Color, z: float): var q: Vector2 = to.call(p); q = q.clamp(r.position + Vector2(3, 3), r.end - Vector2(3, 3)); draw_rect(R4(Rect2(q - Vector2(z, z) / 2, Vector2(z, z))), col)
	for b in w.mobs.values(): if r.has_point(to.call(b.p)): dot.call(b.p, Color("d03a28") if b.el == "" and b.boss < 0 else Color("ffb030"), 2.0 if b.el == "" and b.boss < 0 else 4.0)
	for o in w.L.objs: if not o.has("gone") and o.k in ["elder", "gate", "exit", "deeper", "door", "ev"] : if r.has_point(to.call(Vector2(o.x, o.y))) or o.k == "door" and o.to == 1: dot.call(Vector2(o.x, o.y), Color("f09a40") if o.has("hn") else Color("ff6a90") if o.k == "ev" else {"elder": Color("ffd040"), "door": Color("c080ff")}.get(o.k, Color("60b8ff")), 4.0)
	if w.L.kind == "dun": dot.call(w.L.boss_at, Color("ff5030"), 4.0)
	for o in w.loot: if o.it.size() and int(o.it.r) >= 3 and r.has_point(to.call(o.p)): dot.call(o.p, D.RCOL[int(o.it.r)], 4.0)
	for id in w.others: dot.call(w.others[id].p, Color("70b0ff"), 4.0)
	var qp: Vector2 = w.tat()
	if qp != Vector2.INF: var qd: Vector2 = to.call(qp); qd = qd.clamp(r.position + Vector2(6, 6), r.end - Vector2(6, 6)); for z in 2: var k2 := (6.0 if z == 0 else 4.4) + 0.8 * sin(t * 5.0); draw_colored_polygon(PackedVector2Array([(qd + Vector2(0, -k2)) * u, (qd + Vector2(k2, 0)) * u, (qd + Vector2(0, k2)) * u, (qd + Vector2(-k2, 0)) * u]), Color(0.05, 0.03, 0.01) if z == 0 else Color(1.0, 0.84, 0.34))
	dot.call(mp, Color.WHITE, 4.0); nine("mframe", r.grow(5), 10); if w.sh(): tx(Vector2(r.end.x, r.end.y + 17), "%d travelers here" % (w.others.size() + 1), 10, DIM, 2)
# ------------------------------------------------------------ item card
func aline(a: Array) -> String: var s: String = P.aff_line(a[0], w.H.cls); return s % (str(snappedf(a[1], 0.1)) if a[1] < 10 and not a[0] in D.WHOLE and a[1] != floorf(a[1]) else D.num(a[1]))
const UPC := Color("7fe060"); const DNC := Color("f0604a"); var vsc := {}; var vsv := -1; var toast := {}
func vs(it: Dictionary) -> Dictionary: # against what you are wearing, worked out once
	if vsv != w.eqv: vsc.clear(); vsv = w.eqv
	if not vsc.has(it.id): vsc[it.id] = P.compare(w.H, it)
	return vsc[it.id]
func arrow(c: Vector2, s: float, col: Color, dn := false) -> void: # drawn, so no font can lose it
	var k := -1.0 if dn else 1.0; for z in 2: var q := s + (1.6 if z == 0 else 0.0); draw_colored_polygon(PackedVector2Array([(c + Vector2(0, -q) * k) * u, (c + Vector2(q, q * 0.75) * k) * u, (c + Vector2(-q, q * 0.75) * k) * u]), Color(0, 0, 0, 0.8 * col.a) if z == 0 else col)
func badge(it: Dictionary, q: Rect2) -> void:
	if it.get("k", "") == "" or not P.can(it, w.H.cls) or (w.H.eq.get(it.k, {}) as Dictionary).get("id", 0) == it.id: return
	if (w.H.eq.get(it.k, {}) as Dictionary).is_empty(): var b := Rect2(q.end.x - 31, q.end.y - 16, 30, 15); box(b, Color(0.03, 0.10, 0.02, 0.92)); tx(b.get_center() + Vector2(0, 4.2), "new", 11, UPC, 1)
func found(it: Dictionary) -> void: # something for an empty slot: offer it, once. the rest is your choice
	if not P.can(it, w.H.cls): return
	var c := vs(it); var mt: bool = (c.cur as Dictionary).is_empty(); if not mt: return
	if toast.size() and toast.t > 0.0 and toast.pct > c.pct: return
	toast = {"it": it, "t": 7.0, "pct": c.pct if not mt else 999.0}; w.sfx("learn", -8)
func short(c: Dictionary) -> String:
	var l: Array = []; for e in [["damage", c.dmg], ["life", c.life], ["armor", c.arm]]: if absf(e[1]) >= 1.0: l.append("%s%d%% %s" % ["+" if e[1] > 0 else "", roundi(e[1]), e[0]])
	return ",  ".join(PackedStringArray(l)) if l.size() else str(c.rows[0][0]) if c.rows.size() else ""
func gist(it: Dictionary) -> Array: # the two things about it that matter to you: [words, 1 better, -1 worse, 0 neither]
	if not P.can(it, w.H.cls): return [["For a %s" % (D.CLS[D.WPN[it.w].c].n as String).to_lower(), 0]]
	var rows: Array = vs(it).rows; if rows.is_empty(): return [["Same as yours", 0]]
	var o: Array = []
	for e in rows:
		if o.size() >= 2: break
		o.append([brief(e), signi(int(signf(e[3])))])
	return o
func brief(e: Array) -> String:
	var k: String = e[6]; var v := absf(e[5]); var sg := "+" if e[5] > 0 else "-"
	match k:
		"": return "%s%s %s" % [sg, D.num(maxf(1.0, v)), (e[0] as String).to_lower()]
		"weak": return "weaker abilities"
		"strong": return "stronger abilities"
		"gain", "lose": return e[0]
	var n := str(int(roundf(v))) if v >= 10.0 or absf(v - roundf(v)) < 0.05 else str(snappedf(v, 0.1))
	return sg + (D.SHORT[k] % n if D.SHORT.has(k) else "%s %s" % [n, D.TREE[w.H.cls][int(k[1])].n])
var peek = null; var peek_t := 0.0
func look_at_it() -> void: # stand by a thing and it tells you everything: take it, wear it, or walk on
	var best_ = null; var bd := 1.9
	if w.combat <= 1.0 and w.me.hp > 0.0:
		for o in w.loot:
			if not o.land or o.it.is_empty() or o.get("want", false): continue
			var d: float = (o.p as Vector2).distance_to(w.me.p) - (0.35 if o == peek else 0.0); if d < bd: bd = d; best_ = o
	if best_ != peek: peek = best_; peek_t = 0.0
	if peek == null: return
	peek_t += get_process_delta_time(); if peek_t < 0.12: return
	var it: Dictionary = peek.it; var rc: Color = D.RCOL[int(it.r)]; var own: bool = P.can(it, w.H.cls); var cur: Dictionary = w.H.eq.get(it.k, {}); var rows: Array = (vs(it).rows as Array).slice(0, 5) if own else []; toast = {}
	var hh := 40.0 + (15.0 if own else 0.0) + maxf(1.0, rows.size()) * 15.0 + 40.0; var r := Rect2(10 + safe, col_y + 6, 236, hh); if r.end.y > V.y - 78.0: r.position.y = maxf(4.0, V.y - 78.0 - hh)
	col_y = r.end.y; box(r, Color(0.03, 0.024, 0.02, 0.90)); draw_rect(R4(r), rc.darkened(0.35), false, u); box(Rect2(r.position, Vector2(3, r.size.y)), rc)
	var e = A.get(P.icon(it)); if e: im(P.icon(it), r.position + Vector2(23, 21), minf(1.0, 32.0 / maxf(e[1].size.x, e[1].size.y)), Color(1.2, 1.15, 1.1))
	tx(r.position + Vector2(44, 17), it.n, 13, rc, 0, null, 184); tx(r.position + Vector2(44, 32), "%s,  level %d" % [D.WPN[it.w].n if it.k == "weapon" else (it.k as String).capitalize(), int(it.l)], 11, DIM); var y := r.position.y + 50.0
	if own: tx(Vector2(r.position.x + 12, y), "If you wear it" if cur.is_empty() else "Instead of %s" % cur.n, 11, DIM, 0, null, 216); y += 15
	if not own: tx(Vector2(r.position.x + 12, y), "Only a %s can use this" % (D.CLS[D.WPN[it.w].c].n as String).to_lower(), 12, RED); y += 15
	elif rows.is_empty(): tx(Vector2(r.position.x + 12, y), "The same as what you wear", 12, INK); y += 15
	for q in rows:
		var gc := UPC if q[3] > 0 else DNC; arrow(Vector2(r.position.x + 16, y - 4), 3.8, gc, q[3] < 0)
		if q[1] != "" and q[1] != q[2]: tx(Vector2(r.position.x + 26, y), q[0], 12, INK); tx(Vector2(r.end.x - 9, y), "%s to %s" % [q[1], q[2]], 12, gc, 2)
		else: var bs := brief(q); tx(Vector2(r.position.x + 26, y), bs.left(1).to_upper() + bs.substr(1), 12, gc, 0, null, 200)
		y += 15
	var bw := (r.size.x - 15.0) / 2.0 if own else r.size.x - 12.0; var b1 := Rect2(r.position.x + 6, r.end.y - 36, bw, 32); var b2 := Rect2(b1.end.x + 4, b1.position.y, bw, 32); eqr = b1
	var worse_: bool = own and not cur.is_empty() and rows.size() > 0 and rows.all(func(q): return q[3] < 0) # nothing about it is better: do not push it on anyone
	if own and btn(b1, "Wear", true, "btn" if worse_ else "btng", 15.0):
		var o = peek; if w.take(it): w.loot.erase(o); toast = {}; equip(it); peek = null; w.buzz(18)
		return
	if btn(b2 if own else b1, "Take", true, "btn", 15.0): peek["want"] = true; w.sfx("tick", -6)
func offer() -> void: # under the tasks, off the field, and never in the middle of a fight
	eqr = Rect2(); look_at_it(); if peek != null and peek_t >= 0.12 or toast.is_empty(): return
	var it: Dictionary = toast.it
	if not w.H.bag.any(func(q): return q.id == it.id): toast = {}; return
	if w.combat > 1.0: return # it waits. the bag is marked meanwhile
	toast.t -= get_process_delta_time(); if toast.t <= 0.0: toast = {}; return
	var c := vs(it); var mt: bool = (c.cur as Dictionary).is_empty(); var rc: Color = D.RCOL[int(it.r)]; var r := Rect2(10 + safe, col_y + 6, 232, 42); col_y = r.end.y
	slate(r, rc); var e = A.get(P.icon(it)); if e: im(P.icon(it), r.position + Vector2(23, 21), minf(1.0, 32.0 / maxf(e[1].size.x, e[1].size.y)), Color(1.2, 1.15, 1.1))
	tx(r.position + Vector2(44, 18), it.n, 12.4, rc, 0, null, 124); arrow(r.position + Vector2(49, 30), 4.5, UPC); tx(r.position + Vector2(58, 35), "Empty slot", 12.4, UPC, 0, null, 112)
	var b := Rect2(r.end.x - 62, r.position.y, 62, r.size.y); eqr = b; box(b, Color("8a5a22") if not held(b) else Color("6a4418")); tx(b.get_center() + Vector2(0, 5), "Equip", 15, Color("fff0d0"), 1, fs); if tap(b.grow(5)): w.sfx("tick", -6); toast = {}; equip(it); w.buzz(18)
func card(r: Rect2, it: Dictionary, cmp := true) -> float:
	var c: Color = D.RCOL[int(it.r)]; box(r, Color(0.02, 0.016, 0.014, 0.72)); draw_rect(R4(r), c.darkened(0.45), false, u); var x := r.get_center().x; var y := r.position.y + 18; var mw := r.size.x - 14
	var use_: bool = P.can(it, w.H.cls); var show: bool = cmp and use_ and sel_from != "eq" and (w.H.eq.get(it.k, {}) as Dictionary).get("id", 0) != it.id; var v: Dictionary = vs(it) if show else {}; var rows: Array = (v.rows as Array).slice(0, 8) if show else []
	var n0: int = 1 + it.a.size() + (1 if it.has("g") else 0) + (1 if it.has("hel") else 0) + (1 if it.has("gb") and int(it.gb.v) > 0 else 0) + (rows.size() + 1 if show else 0) + (1 if cmp and not use_ else 0); var room := r.size.y - 46.0; var B := clampf((room - 58.0) / (n0 * 14.6), 0.98, 1.22 if r.size.x > 200.0 else 1.06); var T1 := 11.5 * B; var lh := 14.4 * B; var ih := clampf(room - n0 * lh - 4.0, 0.0, 84.0); var talk: bool = it.has("say") and room - n0 * lh - ih > 30.0
	tx(Vector2(x, y), it.n, 15 * B, c, 1, fs, mw); y += 15 * B
	var ty: String = D.WPN[it.w].n if it.k == "weapon" else (it.k as String).capitalize(); tx(Vector2(x, y), "%s %s,  level %d" % [D.RAR[int(it.r)], ty, int(it.l)], 10.5 * B, DIM, 1, null, mw); y += 7
	if ih > 26.0: var ze: Array = A.get(P.big(it), A.slot); var zs: Vector2 = ze[1].size; var flat := zs.y > zs.x * 1.7; zs = Vector2(zs.y, zs.x) if flat else zs; bigim(it, Vector2(x, y + ih * 0.5), minf(minf((ih - 4.0) / zs.y, 170.0 / zs.x), 1.5), flat); y += ih
	y += 12 * B
	if it.k == "weapon": tx(Vector2(x, y), "%s damage,  %.2f strikes a second" % [D.num(it.b * D.WPN[it.w].m), D.WPN[it.w].rate], T1, INK, 1, null, mw); y += lh
	elif it.b > 0: tx(Vector2(x, y), "%s armor" % D.num(it.b), T1, INK, 1); y += lh
	for a in it.a: tx(Vector2(x, y), aline(a), T1, Color("8fa4ff"), 1, null, mw); y += lh
	if it.has("g"): tx(Vector2(x, y), "Casts %s by itself every %.1fs" % [D.SK[it.g].n, P.grant_wait(w.S, it.g)], T1, D.ECOL[D.SK[it.g].el].lightened(0.2), 1, null, mw); y += lh
	if it.has("hel"): tx(Vector2(x, y), "Touched by Hel", T1, D.ECOL[5], 1); y += lh
	if it.has("gb") and int(it.gb.v) > 0: tx(Vector2(x, y), "%s's blood, level %d%s" % [D.GODS[int(it.gb.g)][0], int(it.gb.v), ", awake" if int(it.gb.v) >= 5 else ""], T1, (D.GODS[int(it.gb.g)][1] as Color).lightened(0.15), 1, null, mw); y += lh
	if talk: y = para(Vector2(x, y), it.say, 10.5, DIM, mw, 1.2, 1)
	if burst > 0.0: burst = maxf(0.0, burst - get_process_delta_time() * 1.6); for i in 4: draw_rect(R4(r.grow(i * 2 + 8 * (1.0 - burst))), Color(1.0, 0.8, 0.4, burst * (0.5 - i * 0.1)), false, u)
	if cmp and not use_: tx(Vector2(x, y), "%s only" % D.CLS[D.WPN[it.w].c].n, T1, RED, 1); y += lh
	if show:
		box(Rect2(r.position.x + 12, y - 9 * B, r.size.x - 24, 1), Color(0.5, 0.42, 0.3, 0.6)); y += 4; tx(Vector2(x, y), "If you wear it" if (v.cur as Dictionary).is_empty() else "Instead of %s" % v.cur.n, 11 * B, DIM, 1, null, mw); y += lh
		for e in rows:
			var gc := UPC if e[3] > 0 else DNC; arrow(Vector2(r.position.x + 13, y - 4), 3.6, gc, e[3] < 0)
			if e[1] != "": tx(Vector2(r.position.x + 23, y), e[0], T1, INK); tx(Vector2(r.end.x - 8, y), ("%s to %s  (%s%d%%)" % [e[1], e[2], "+" if e[3] > 0 else "", roundi(e[3])]) if e[1] != e[2] else "%s%.1f%%" % ["+" if e[3] > 0 else "", e[3]], T1, gc, 2, null, r.size.x - 84)
			else: var q: String = e[0]; q = (q.replace("+", "-") if q.contains("+") else q if q.begins_with("Loses") or q.begins_with("Weakens") else "Loses: " + q.left(1).to_lower() + q.substr(1)) if e[3] < 0 else q; tx(Vector2(r.position.x + 23, y), q, T1, gc, 0, null, r.size.x - 32)
			y += lh
		if (v.rows as Array).size() > rows.size(): tx(Vector2(x, y), "and %d smaller change%s" % [(v.rows as Array).size() - rows.size(), "" if (v.rows as Array).size() - rows.size() == 1 else "s"], 11 * B, DIM, 1); y += lh
	return y
func bigim(it: Dictionary, c: Vector2, s: float, turned := false, col := Color.WHITE) -> void:
	var e = A.get(P.big(it)); if e == null: im(P.icon(it), c, s * 1.6, col); return
	var z: Vector2 = e[1].size * s * u
	if turned: draw_set_transform((c * u).round(), PI / 2, Vector2.ONE); draw_texture_rect_region(e[0], Rect2(-z / 2, z), e[1], col); draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else: draw_texture_rect_region(e[0], Rect2((c * u - z / 2).round(), z.round()), e[1], col)
var grids := {}; var dr := {}; var note := ""; var note_t := 0.0; var veil := Rect2(); var wear := Rect2()
func say(s: String) -> void: note = s; note_t = 1.8; w.sfx("thud", -6)
func bagcell(x0: float, x1: float, room := 200.0) -> float: return clampf(floorf((x1 - x0 - room - 14.0) / P.GW), 32.0, 41.0)
func rich(q: Rect2, c: Color, r: int) -> void: # you should know what you have before you read it
	if r < 2: return
	var n := 7; for i in n: var k := i / float(n); box(q.grow(-q.size.x * 0.5 * k * 0.9), Color(c.r, c.g, c.b, 0.055 if r == 2 else 0.085)) # light pooling under it
	for s in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]: var p: Vector2 = q.position + q.size * s; var d := Vector2(1 - 2 * s.x, 1 - 2 * s.y); var g := 9.0 if r == 2 else 13.0; draw_line(p * u, (p + Vector2(d.x * g, 0)) * u, c.lightened(0.25), 2.4 * u); draw_line(p * u, (p + Vector2(0, d.y * g)) * u, c.lightened(0.25), 2.4 * u)
	if r >= 3: # a slow light goes over it, now and then
		var k := fposmod(t * 0.42 + q.position.x * 0.003, 1.9); if k < 1.0: var x := q.position.x + q.size.x * k; for i in 5: var xx := x - 6.0 + i * 3.0; if xx > q.position.x + 1 and xx < q.end.x - 2: box(Rect2(xx, q.position.y + 1, 3, q.size.y - 2), Color(1.0, 0.92, 0.72, [0.05, 0.12, 0.20, 0.12, 0.05][i]))
func inv(nm: String, l: Array, o: Vector2, z: float, pg := 0) -> void: # a grid you can put your hands in
	var full := Vector2(P.GW, P.GH) * z; grids[nm] = [o, z, pg, l]; box(Rect2(o - Vector2(3, 3), full + Vector2(6, 6)), Color(0.10, 0.085, 0.07)); box(Rect2(o, full), Color(0.058, 0.050, 0.044))
	for i in range(1, P.GW): box(Rect2(o.x + i * z - 0.5, o.y, 1, full.y), Color(0.46, 0.40, 0.31, 0.55))
	for i in range(1, P.GH): box(Rect2(o.x, o.y + i * z - 0.5, full.x, 1), Color(0.46, 0.40, 0.31, 0.55))
	draw_rect(R4(Rect2(o - Vector2(3, 3), full + Vector2(6, 6))), Color("7a6a4c"), false, 1.6 * u)
	for it in l:
		if int(it.get("pg", 0)) != pg or int(it.get("gx", -1)) < 0: continue
		var q := Rect2(o + Vector2(int(it.gx), int(it.gy)) * z, Vector2(P.dim(it)) * z).grow(-1.5); var c: Color = D.RCOL[int(it.r)]; var mine: bool = dr.size() > 0 and dr.it.id == it.id; var on: bool = sel is Dictionary and sel.get("id", 0) == it.id
		box(q, Color(c.r, c.g, c.b, 0.10 if it.r == 0 else 0.22 + (0.07 * sin(t * 3.0) if it.r >= 3 else 0.0))); draw_rect(R4(q), Color(c.r, c.g, c.b, 1.0 if on else 0.55), false, (2.4 if on else 1.2) * u)
		rich(q, c, int(it.r))
		bigim(it, q.get_center(), z / 44.0, int(it.get("ro", 0)) == 1, Color(1.18, 1.14, 1.06, 0.25 if mine else 1.0))
		if it.has("new"): draw_circle((q.position + Vector2(q.size.x - 6, 7)) * u, 3.6 * u, RED)
		if not P.can(it, w.H.cls): box(q, Color(0.30, 0.02, 0.02, 0.26))
		badge(it, q)
		if veil.has_point(q.get_center()) and veil.size.x > 1: pass
		elif dr.is_empty() and tap(q): sel = it if not on else null; sel_from = nm; confirm = ""; it.erase("new"); w.sfx("tick", -8)
	if dr.is_empty():
		for id in touch:
			var a: Vector2 = touch[id][0]; if not Rect2(o, full).has_point(a) or a.distance_to(touch[id][1]) < 12 or (veil.size.x > 1 and veil.has_point(a)): continue
			for it in l:
				if int(it.get("pg", 0)) != pg: continue
				var q := Rect2(o + Vector2(int(it.gx), int(it.gy)) * z, Vector2(P.dim(it)) * z)
				if q.has_point(a): dr = {"it": it, "l": l, "id": id, "ro": int(it.get("ro", 0)), "p": touch[id][1], "nm": nm, "z": z}; sel = null; it.erase("new"); w.sfx("flip", -8); break
	elif dr.nm == nm: dr.z = z
	if dr.is_empty() and Rect2(o, full).has_point(taps[0] if taps.size() else Vector2(-9, -9)) and not (veil.size.x > 1 and veil.has_point(taps[0])): taps.remove_at(0); sel = null # a tap on bare cloth puts it down
func hand() -> void: # whatever is between your fingers
	note_t = maxf(0.0, note_t - get_process_delta_time()); if note_t > 0.0: var ww := fb.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * u)).x / u; box(Rect2(V.x / 2 - ww / 2 - 14, V.y / 2 - 24, ww + 28, 36), Color(0.03, 0.02, 0.02, 0.92 * minf(1.0, note_t * 3))); tx(Vector2(V.x / 2, V.y / 2), note, 16, Color(1.0, 0.72, 0.5, minf(1.0, note_t * 3)), 1)
	if dr.is_empty(): return
	var it: Dictionary = dr.it; var alive: bool = touch.has(dr.id); if alive: dr.p = touch[dr.id][1]
	for i in downs.size(): dr.ro = 1 - int(dr.ro); w.sfx("flip", -6) # a second finger turns it
	downs.clear(); var z: float = dr.z; var d := P.dim(it, int(dr.ro)); var c: Vector2 = dr.p - Vector2(0, 30); var ok := false; var g = null; var cell_ := Vector2i.ZERO; var hot_: bool = wear.size.x > 1 and wear.has_point(c)
	for nm in grids:
		var q: Array = grids[nm]; if not Rect2(q[0], Vector2(P.GW, P.GH) * q[1]).grow(8).has_point(c): continue
		g = nm; z = q[1]; dr.z = z; var f: Vector2 = (c - (q[0] as Vector2)) / z - Vector2(d) * 0.5; cell_ = Vector2i(clampi(roundi(f.x), 0, P.GW - d.x), clampi(roundi(f.y), 0, P.GH - d.y)); ok = P.open_(P.occ(q[3], q[2], it), cell_.x, cell_.y, d)
		var rr := Rect2(q[0] + Vector2(cell_) * z, Vector2(d) * z); box(rr, Color(0.25, 0.8, 0.3, 0.34) if ok else Color(0.9, 0.15, 0.1, 0.34)); draw_rect(R4(rr), Color("80e070") if ok else RED, false, 2.0 * u)
	if hot_: draw_rect(R4(wear), Color("80e070") if P.can(it, w.H.cls) else RED, false, 2.4 * u)
	bigim(it, c, z / 44.0 * 1.12, int(dr.ro) == 1, Color(1.25, 1.2, 1.1, 0.94)); tx(Vector2(V.x / 2, V.y - 12), "Tap with another finger to turn it", 14, Color("ffe8b0"), 1)
	if alive: return
	if hot_ and P.can(it, w.H.cls) and dr.nm == "bag": dr = {}; equip(it); return
	if g != null and ok:
		var q: Array = grids[g]; if not is_same(q[3], dr.l): (dr.l as Array).erase(it); (q[3] as Array).append(it)
		it["gx"] = cell_.x; it["gy"] = cell_.y; it["pg"] = q[2]; it["ro"] = int(dr.ro); w.sfx("equip", -6)
	elif g != null: say("Something is in the way")
	dr = {}
func turn(it: Dictionary, l: Array) -> void: # a quarter turn, sliding over a little if it must
	var ro := 1 - int(it.get("ro", 0)); var z := P.dim(it, ro); var o := P.occ(l, int(it.get("pg", 0)), it); var best_ := Vector2i(-1, -1); var bd := 1e9
	for y in P.GH: for x in P.GW: if P.open_(o, x, y, z): var e := absf(x - int(it.gx)) + absf(y - int(it.gy)); if e < bd: bd = e; best_ = Vector2i(x, y)
	if best_.x < 0: say("No room to turn it"); return
	it["ro"] = ro; it["gx"] = best_.x; it["gy"] = best_.y; w.sfx("flip", -4)
func give(it: Dictionary) -> bool: # into the bag, or not at all
	if P.put(w.H.bag, it): return true
	say("No room in the bag"); return false
func equip(it: Dictionary) -> void:
	var H: Dictionary = w.H; if not P.can(it, H.cls): return
	var old: Dictionary = H.eq.get(it.k, {}); H.bag.erase(it); it.erase("new")
	if not old.is_empty() and not P.put(H.bag, old): P.settle(H.bag); H.bag.append(it); P.settle(H.bag); say("No room for what you are wearing"); return
	H.eq[it.k] = it
	w.refresh(); sel = null; w.sfx("equip"); w.tell("look", {"w": w.S.w})
func grid(r: Rect2, items: Array, cols: int, rows: int, z: float, from: String, off := 0, cap := 999) -> void:
	for i in mini(cols * rows, cap):
		var it = items[i + off] if i + off < items.size() else null; var q := Rect2(r.position + Vector2(i % cols, i / cols) * z, Vector2(z - 2, z - 2))
		if cell(q, it, sel != null and it is Dictionary and sel is Dictionary and it.get("id", 0) == sel.get("id", 1)) and it is Dictionary: sel = it; sel_from = from; it.erase("new"); w.sfx("tick", -8)
func purse(p: Vector2) -> void: im("i_gold", p + Vector2(0, -4), 0.42); tx(p + Vector2(16, 0), D.num(P.d.gold), 13, GOLD, 0, fs)
func frame_(s: String) -> Rect2: var r := Rect2(maxf(6, safe - 4), 4, V.x - 2 * maxf(6, safe - 4), V.y - 8); panel(r, s); return r
func s_bag() -> void:
	var H: Dictionary = w.H; var r := frame_("%s, level %d %s" % [H.n, int(H.l), D.CLS[H.cls].n]); if close_btn(r): open(""); return
	var o := r.position + Vector2(28, 50); box(Rect2(o + Vector2(52, 0), Vector2(130, 196)), Color(0.02, 0.016, 0.014, 0.55)); draw_rect(R4(Rect2(o + Vector2(52, 0), Vector2(130, 196))), Color("4a4236"), false, u)
	for i in 5: draw_circle((o + Vector2(117, 178)) * u, (52 - i * 8) * u, Color(0.5, 0.34, 0.16, 0.05))
	doll(w.S.w, w.lk, [0, 1, 2, 3, 2, 1][int(t * 3.0) % 6], o + Vector2(117, 184), 1.0); var z := 46.0
	for e in [["helm", 0, 0], ["armor", 0, 1], ["gloves", 0, 2], ["boots", 0, 3], ["weapon", 4.05, 0], ["amulet", 4.05, 1], ["ring", 4.05, 2], ["relic", 4.05, 3]]:
		var it: Dictionary = H.eq.get(e[0], {}); var q := Rect2(o + Vector2(e[1] * z, e[2] * (z + 4)), Vector2(z, z)); if cell(q, it if not it.is_empty() else null, sel is Dictionary and it.get("id", 0) == sel.get("id", 1)) and not it.is_empty(): sel = it; sel_from = "eq"
		if it.is_empty(): tx(q.get_center() + Vector2(0, 4), (e[0] as String).capitalize(), 9.5, Color("5a5244"), 1)
	var y := o.y + 214; var s: Dictionary = w.S; var ln := [["Damage a second", D.num(P.dps(H))], ["Life", D.num(s.maxhp)], ["Armor", "%s  (%d%%)" % [D.num(s.armor), int(s.mit * 100)]], ["Critical", "%d%%  x%.1f" % [int(s.critc * 100), s.critm]], ["Magic find", "%d%%" % int(w.mf_total())], ["Resistances", "%d%%" % int(minf(s.res, 70))]]
	for i in ln.size(): var q := Vector2(o.x + (i % 2) * 122, y + (i / 2) * 15); tx(q, ln[i][0], 10.5, DIM); tx(q + Vector2(112, 0), ln[i][1], 11, INK, 2)
	y += 52; tx(Vector2(o.x, y), "Weapon mastery", 13, GOLD, 0, fs); y += 15
	for k in D.CLS[H.cls].w: var e: Array = H.wl.get(k, [1, 0]); tx(Vector2(o.x, y), "%s %d" % [D.WPN[k].n, int(e[0])], 11.5, INK); box(Rect2(o.x + 84, y - 7, 148, 6), Color("0c0908")); box(Rect2(o.x + 84, y - 7, 148 * clampf(e[1] / float(D.wneed(int(e[0]))), 0, 1), 6), Color("7a5a9a")); y += 14
	var mk := D.step_at(int(s.ml)); if mk < 4: tx(Vector2(o.x, y + 2), "At %d:  %s" % [D.STEP[mk], (D.FEAT[s.w][mk] as String).to_lower()], 10.5, Color("b8a0d8"), 0, null, 236)
	wear = Rect2(o - Vector2(4, 4), Vector2(240, 204)); var gx := o.x + 250; var gz := bagcell(gx, r.end.x - 24); var gw := gz * P.GW; inv("bag", H.bag, Vector2(gx, o.y), gz); var by := o.y + gz * P.GH + 8; purse(Vector2(r.end.x - 150, r.position.y + 34))
	var bh := minf(46.0, r.end.y - by - 14); var many := 0
	for n in P.d.cur_: many += int(n)
	if many > 0 or w.H.has("taste") or w.H.has("ab") or w.H.has("bd3_0"): if btn(Rect2(gx, by, gw - 82, bh), "Pour godblood  (%s)" % D.num(many), true, "btng" if many else "btn", 16.0): citem = sel if sel is Dictionary else null; rsel = D.TASTE.get(w.H.cls, 0) if int(w.H.get("taste", 0)) == 1 else rsel; open("carve"); return
	if btn(Rect2(gx + gw - 74, by, 74, bh), "Tidy", true, "btn", 15.0): P.tidy(H.bag); sel = null
	tx(Vector2(o.x, o.y + 330), "%s kills    best streak %d    %s played" % [D.num(H.kills), int(H.best), hm(H.time)], 10, DIM, 0, null, 240)
	if sel is Dictionary:
		var cx := gx + gw + 14; var cr := Rect2(cx, o.y - 3, r.end.x - cx - 22, by - o.y - 40); card(cr, sel); var q := Rect2(cr.position.x, cr.end.y + 7, cr.size.x, 40)
		if sel_from == "eq":
			if btn(q, "Take off", sel.k != "weapon", "btn", 16.0) and give(sel):
				H.eq[sel.k] = {}
				w.refresh()
				sel = null
		elif sel_from == "bag":
			var hw := q.size.x * 0.5 - 2
			if btn(q, "Equip", P.can(sel, H.cls), "btng", 16.0): equip(sel)
			elif sel != null and btn(Rect2(q.position + Vector2(0, 44), Vector2(hw, 38)), "Rotate", true, "btn", 15.0): turn(sel, H.bag)
			elif sel != null and btn(Rect2(q.position + Vector2(hw + 4, 44), Vector2(hw, 38)), "Destroy" if confirm != "x" else "Sure?", true, "btnr"):
				if confirm == "x":
					H.bag.erase(sel)
					sel = null
					confirm = ""
				else:
					confirm = "x"
	else: para(Vector2(gx + gw + 20, o.y + 20), "Tap an item to see it. Drag it to move it, or drop it on your hero to wear it.", 14, INK, r.end.x - gx - gw - 50)
var citem = null; var cline := -1; var cpage := 0; var ct := 9.0; var cseen := 0; var fusing := 0.0
var pour_t := 0.0; var pour_n := 0; var pouring := 0.0; var woke := 0.0; var bondpage := false
func s_carve() -> void: # what is left of the gods, a thing you own, and your thumb
	var r := frame_("Godblood"); if close_btn(r): bondpage = false; open("bag"); return
	if bondpage: s_bonds(r); return
	var dt := get_process_delta_time(); ct += dt; pouring = maxf(0.0, pouring - dt * 3.0); woke = maxf(0.0, woke - dt * 0.7); var o := r.position + Vector2(24, 50); var H: Dictionary = w.H
	var cz := 48.0; var lw := 4 * (cz + 4) - 4
	for i in 12:
		var c := Rect2(o + Vector2((i % 4) * (cz + 4), (i / 4) * (cz + 4)), Vector2(cz, cz)); var have := int(P.d.cur_[i]); var gc: Color = D.GODS[i][1]; nine("slotg" if rsel == i else "slot", c, 6); if rsel == i: draw_rect(R4(c.grow(-3)), Color(gc, 0.20))
		im("C%d" % i, c.get_center() - Vector2(2, 3), 0.98 + (0.10 * sin(t * 5.0) if rsel == i else 0.0), Color.WHITE if have else Color(0.30, 0.30, 0.32)); tx(c.end - Vector2(4, 5), D.num(have), 14, INK if have else DIM, 2, fb)
		if tap(c): rsel = i; confirm = ""; w.sfx("tick", -8)
	rsel = clampi(rsel, 0, 11); var g: Array = D.GODS[rsel]; var gcol: Color = (g[1] as Color).lightened(0.12); var y := o.y + 3 * (cz + 4) + 14
	tx(Vector2(o.x, y), "%s's blood" % g[0], 17, gcol, 0, fs); y = para(Vector2(o.x, y + 17), "%s for every level you pour." % (("+%s" % (D.SHORT[g[3]] % str(g[4])) if D.SHORT.has(g[3]) else {"dmg": "+4% damage", "arm": "More armor", "as": "+2.5% attack speed", "critd": "+8% critical damage", "crit": "+1.5% critical chance", "life": "+3% life"}[g[3]])), 12, INK, lw, 1.18); y = para(Vector2(o.x, y + 2), "At level 5 it wakes. " + g[5] + " At 10, stronger.", 12, Color("e8d8b0"), lw, 1.18)
	# the horn, and who knows whom
	var hn := P.horn_need(); var hv := int(P.d.get("horn", 0)); var hb := Rect2(o.x, r.end.y - 80, lw, 9); tx(Vector2(o.x, hb.position.y - 4), "The horn", 11, GOLD); tx(Vector2(o.x + lw, hb.position.y - 4), "%d of %d" % [hv, hn], 11, DIM, 2); box(hb, Color("0c0908")); box(Rect2(hb.position, Vector2(lw * clampf(hv / float(hn), 0, 1), 9)), Color("d03028"))
	if btn(Rect2(o.x, r.end.y - 62, lw, 40), "Bonds,  %d of %d" % [(P.d.get("bonds", {}) as Dictionary).size(), D.BONDS.size()], true, "btn", 15.0): bondpage = true; return
	# what lies under the horn
	var mx := o.x + lw + 18; var bx := r.end.x - 24 - 4 * 47; var mw := bx - mx - 16; var mr := Rect2(mx, o.y - 4, mw, r.end.y - o.y - 62)
	if citem is Dictionary and not (H.bag.any(func(q): return q.id == citem.id) or H.eq.values().any(func(q): return q.get("id", 0) == citem.id)): citem = null
	if not citem is Dictionary and not (H.eq.get("weapon", {}) as Dictionary).is_empty(): citem = H.eq.weapon
	if citem is Dictionary:
		var it: Dictionary = citem; var rc: Color = D.RCOL[int(it.r)]; var gb: Dictionary = it.get("gb", {}); var own: Color = D.GODS[int(gb.g)][1] if gb.size() else gcol; var lv := int(gb.get("v", 0)); var cost: int = int(D.GCOST[lv]) if lv < 10 else 1; var fill: float = clampf(int(gb.get("p", 0)) / float(cost), 0.0, 1.0) if lv < 10 else 1.0
		box(mr, Color(0.02, 0.016, 0.014, 0.80)); draw_rect(R4(mr), rc.darkened(0.4), false, u); var cx := mr.get_center().x; var iy := mr.position.y + 112.0
		tx(Vector2(cx, mr.position.y + 20), it.n, 15, rc, 1, fs, mw - 16)
		# the stream
		if pouring > 0.0:
			for k in 26: var sx := cx + sin(t * 17.0 + k * 0.5) * 2.2; var sw := 6.0 + 1.8 * sin(k * 0.9 - t * 34.0) - k * 0.08; var sy := mr.position.y + 28 + k * 2.6; box(Rect2(sx - sw / 2, sy, sw, 3.0), Color(gcol.darkened(0.25), 0.95 * pouring)); box(Rect2(sx - sw / 2 + 1.0, sy, sw * 0.35, 3.0), Color(gcol.lightened(0.45), 0.9 * pouring))
			for k in 13: var a := fmod(t * 2.6 + k * 0.41, 1.0); draw_circle(Vector2(cx + (k - 6) * 10.0 * a * (1.0 + 0.3 * sin(k * 9.0)), iy - 6 - 46.0 * a * (1.0 - a) * 2.6 + 30.0 * a) * u, (3.2 * (1.0 - a) + 0.7) * u, Color(gcol, 0.9 * pouring * (1.0 - a)))
		var glow := (0.10 + 0.05 * lv) * (1.0 if lv >= 5 else 0.5) + 0.35 * pouring + woke
		for k in 6: draw_circle(Vector2(cx, iy) * u, (88.0 - k * 13.0) * (1.0 + 0.04 * sin(t * 4.0) + 0.4 * minf(woke, 0.7)) * u, Color(own.r, own.g, own.b, 0.07 * minf(glow * 3.0, 2.2)))
		var e = A.get(P.big(it)); if e: var zs: Vector2 = e[1].size; var fl := zs.y > zs.x * 1.7; var zz := Vector2(zs.y, zs.x) if fl else zs; bigim(it, Vector2(cx, iy) + Vector2(sin(t * 60.0), cos(t * 53.0)) * 0.8 * pouring, minf(118.0 / zz.y, 214.0 / zz.x), fl, Color.WHITE.lerp(own * 1.7, clampf(0.055 * lv + 0.30 * pouring, 0.0, 0.70)))
		# ten levels, two of them worth shouting about
		var ly := iy + 78.0; var pw := (mw - 28.0) / 10.0
		for k in 10:
			var pr := Rect2(mr.position.x + 14 + k * pw, ly + (0.0 if k in [4, 9] else 3.0), pw - 3.0, 15.0 if k in [4, 9] else 9.0); box(pr, Color(0.10, 0.08, 0.075)); draw_rect(R4(pr), own.darkened(0.3) if k in [4, 9] else Color(0.3, 0.26, 0.2), false, u); var fk: float = 1.0 if k < lv else fill if k == lv else 0.0; if fk > 0.0: box(Rect2(pr.position + Vector2(1, 1), Vector2((pr.size.x - 2) * fk, pr.size.y - 2)), own if k < lv else own.lightened(0.15))
		ly += 31.0
		if gb.size() and (lv > 0 or int(gb.p) > 0): tx(Vector2(cx, ly), ("%s has woken" % D.GODS[int(gb.g)][0]) if woke > 0.45 else "%s, level %d%s" % [D.GODS[int(gb.g)][0], lv, "  and awake" if lv >= 5 else ""], 14.5 + 9.0 * clampf(woke - 0.45, 0.0, 0.8), own.lightened(0.15), 1, fs); ly += 17; tx(Vector2(cx, ly), "%d more to level %d" % [cost - int(gb.p), lv + 1] if lv < 10 else "There is no more room in it", 12.5, INK, 1); ly += 16; tx(Vector2(cx, ly), D.GODS[int(gb.g)][5] if lv >= 5 else "It wakes at level 5", 12, DIM, 1, null, mw - 16)
		else: tx(Vector2(cx, ly + 8), "Nothing divine in it yet", 14, DIM, 1)
		var no := P.pour_no(it, rsel); var cb := Rect2(mr.position.x, mr.end.y + 8, mw, 44)
		if gb.size() and int(gb.g) != rsel and P.held_in(it) > 0:
			if btn(cb, "Sure?  Half of it is lost" if confirm == "wash" else "Wash out %s" % D.GODS[int(gb.g)][0], true, "btnr", 15.0):
				if confirm == "wash": var back := P.wash(it); confirm = ""; w.sfx("melt"); say("%d drops came back" % back); poured()
				else: confirm = "wash"
		else:
			var hold := held(cb) and no == ""; nine("btng" if no == "" else "btn", cb, 9, Color(0.78, 0.78, 0.78) if hold else Color.WHITE if no == "" else Color(0.5, 0.5, 0.5, 0.8)); if lv < 10 and no == "": box(Rect2(cb.position + Vector2(4, cb.size.y - 8), Vector2((cb.size.x - 8) * fill, 4)), own)
			tx(cb.get_center() + Vector2(0, 5), "Hold to pour" if no == "" else no, 16, (GOLD if hold else INK) if no == "" else DIM, 1, fs, cb.size.x - 14); hot.append(cb)
			if hold: flow(it, dt)
			else: pour_t = 0.0; pour_n = 0
	else: box(mr, Color(0.02, 0.016, 0.014, 0.6)); para(Vector2(mr.get_center().x, mr.get_center().y - 20), "Choose something to pour it on", 15, DIM, mw - 40, 1.2, 1)
	# what you could give it to
	var all: Array = H.eq.values().filter(func(q): return q.size() > 0) + H.bag; var worn: int = H.eq.values().filter(func(q): return q.size() > 0).size(); var rows: int = int((r.end.y - o.y - 62) / 47.0); var per: int = rows * 4; cpage = clampi(cpage, 0, maxi(0, (all.size() - 1) / per))
	for i in mini(per, all.size() - cpage * per):
		var it: Dictionary = all[cpage * per + i]; var c := Rect2(bx + (i % 4) * 47, o.y - 4 + (i / 4) * 47, 44, 44)
		if cell(c, it, citem is Dictionary and citem.id == it.id): citem = it; confirm = ""; if it.has("gb") and P.held_in(it) > 0: rsel = int(it.gb.g)
		if cpage * per + i < worn: (func() -> void: box(Rect2(c.position + Vector2(3, 3), Vector2(29, 12)), Color(0.03, 0.02, 0.02, 0.82)); tx(c.position + Vector2(5, 13), "worn", 9, Color("e8d8b0"), 0, null, 25)).call()
	if all.size() > per and btn(Rect2(bx, mr.end.y + 8, 185, 44), "More items", true, "btn", 14.0): cpage = (cpage + 1) % ((all.size() - 1) / per + 1)
func flow(it: Dictionary, dt: float) -> void: # the longer you hold, the faster it runs
	pouring = 1.0; pour_t -= dt; var guard := 0
	while pour_t <= 0.0 and guard < 9 and P.pour_no(it, rsel) == "":
		guard += 1; pour_n += 1; pour_t += maxf(0.012, 0.13 * pow(0.955, pour_n)); var e := P.pour(it, rsel); var lv := int(it.gb.v)
		if e == 0:
			if w.snd and guard == 1: w.snd.play("tick", -7, 0.7 + 1.1 * float(it.gb.p) / float(D.GCOST[lv]) + 0.04 * lv)
			if guard == 1: w.buzz(4)
			continue
		w.sfx("learn" if e == 1 else "drop4", 0); w.sfx("anvil", -6); w.buzz(35 if e == 1 else 120); burst = 1.0; woke = 0.45 if e == 1 else 1.3; pour_n = 0; pour_t = 0.32 if e == 1 else 1.0
		if e == 2: w.sfx("level", -2); w.banner.emit("%s wakes" % D.GODS[rsel][0] if lv == 5 else "%s is all there is" % D.GODS[rsel][0], "%s.  %s" % [it.n, D.GODS[rsel][5]], D.GODS[rsel][1])
		poured()
func poured() -> void:
	if int(w.H.get("taste", 0)) == 1 and w.H.eq.values().any(func(q): return P.gwake(q) > 0): w.H["taste"] = 2
	vsc.clear(); w.refresh(); P.save()
func s_bonds(r: Rect2) -> void: # who knew whom
	var o := r.position + Vector2(26, 50); var got_: Dictionary = P.d.get("bonds", {}); var cw := (r.size.x - 60.0) / 4.0; var ch := (r.end.y - o.y - 84.0) / 4.0; var g: Array = w.S.get("gods", []); var live: Dictionary = w.S.get("bond", {})
	for i in D.BONDS.size():
		var b: Array = D.BONDS[i]; var q := Rect2(o + Vector2((i % 4) * (cw + 3), (i / 4) * (ch + 3)), Vector2(cw, ch)); var kn: bool = got_.has(str(i)); nine("slotg" if live.has(i) else "slot", q, 6, Color.WHITE if kn else Color(0.7, 0.7, 0.72))
		for k in 2: var here: bool = kn or g.size() > 0 and int(g[int(b[k])]) > 0; im("C%d" % int(b[k]), q.position + Vector2(17 + k * 19, 21), 0.55, Color(1.15, 1.12, 1.08) if here else Color(0.03, 0.03, 0.04))
		tx(q.position + Vector2(49, 24), b[2] if kn else "?  ?  ?", 13, (D.GODS[int(b[0])][1] as Color).lerp(D.GODS[int(b[1])][1], 0.5).lightened(0.25) if kn else DIM, 0, fs, cw - 54); if kn: para(q.position + Vector2(9, 43), b[3], 10.6, INK if live.has(i) else DIM, cw - 14, 1.10)
	para(Vector2(o.x, r.end.y - 50), "Wake two gods in the gear you wear, and some of them turn out to know each other. Wake one god fully in your weapon, helmet and armor, and you become his heir.", 12, DIM, r.size.x - 236, 1.2)
	if btn(Rect2(r.end.x - 176, r.end.y - 66, 150, 42), "Back", true, "btn", 16.0): bondpage = false
func hm(s: float) -> String: return "%dh %02dm" % [int(s / 3600), int(s / 60) % 60]
func s_stash() -> void:
	var r := frame_("Shared stash"); if close_btn(r): open(""); return
	var S: Array = P.d.stash; var z := floorf(minf((r.size.x - 44 - 16) / (P.GW * 2), (r.size.y - 60 - 62) / P.GH)); var gw := z * P.GW; var o := Vector2(r.get_center().x - gw - 8, r.position.y + 58); var gx := o.x + gw + 16; var by := o.y + z * P.GH + 9; var bh := minf(44.0, r.end.y - by - 13)
	var pn := P.PAGES; for it in S: pn = maxi(pn, int(it.get("pg", 0)) + 1)
	var ok_ := pn if Store.full() else Store.pages(); var shut: bool = page >= ok_ # what is already in there can always be taken out
	var pw := gw - 110.0; veil = Rect2(); var cw := 262.0; if sel is Dictionary: veil = Rect2((gx + gw - cw) if sel_from == "stash" else o.x, o.y - 26, cw, by + bh - o.y + 28)
	tx(o + Vector2(2, -9), "Stash %d" % (page + 1), 16, GOLD, 0, fs); tx(Vector2(gx + 2, o.y - 9), "Bag", 16, GOLD, 0, fs); purse(Vector2(gx + 62, o.y - 9)); inv("stash", S, o, z, page); inv("bag", w.H.bag, Vector2(gx, o.y), z)
	for i in pn:
		var q := Rect2(o.x + i * pw / pn, by, pw / pn - 3, bh); if btn(q, str(i + 1) if i < ok_ or i == page else "+", true, "btng" if i == page else "btn", 17.0) and not veil.intersects(q): page = i; sel = null
		if dr.size() and q.grow(4).has_point(dr.p) and page != i: page = i; w.sfx("tick") # carry it over a tab to turn the page
	if btn(Rect2(o.x + pw + 4, by, 106, bh), "Tidy up", true, "btn", 15.0) and not veil.size.x > 1: P.tidy(S, pn)
	if btn(Rect2(gx, by, 106, bh), "Tidy up", true, "btn", 15.0) and not veil.size.x > 1: P.tidy(w.H.bag)
	if btn(Rect2(gx + 110, by, gw - 110, bh), "Store what I can't use", true, "btn", 15.0) and not veil.size.x > 1:
		for it in w.H.bag.duplicate():
			if P.can(it, w.H.cls): continue
			w.H.bag.erase(it)
			if shut or not P.put(S, it, ok_, page): P.put(w.H.bag, it); say("The stash is full"); break
	if not sel is Dictionary: return
	box(veil.grow(2), Color(0.03, 0.025, 0.022, 0.985)); draw_rect(R4(veil.grow(2)), Color("8a7650"), false, 2.0 * u); var cr := Rect2(veil.position + Vector2(8, 8), Vector2(cw - 16, veil.size.y - 70)); card(cr, sel); var hw := (cw - 20) / 2; var qy := cr.end.y + 8
	if btn(Rect2(cr.position.x, qy, hw, 46), "Store" if sel_from == "bag" else "Take", true, "btng", 17.0):
		if sel_from == "bag":
			w.H.bag.erase(sel)
			if shut: P.put(w.H.bag, sel); open("full"); return
			if P.put(S, sel, ok_, page): w.sfx("take"); sel = null
			else: P.put(w.H.bag, sel); say("The stash is full")
		elif give(sel): S.erase(sel); w.sfx("take"); sel = null
	elif btn(Rect2(cr.position.x + hw + 4, qy, hw, 46), "Rotate", true, "btn", 17.0): turn(sel, w.H.bag if sel_from == "bag" else S)
func s_shop() -> void:
	var r := frame_("The merchant"); if close_btn(r): open(""); return
	var o := r.position + Vector2(26, 62); tx(o + Vector2(0, -8), "For sale", 13, GOLD, 0, fs); grid(Rect2(o.x, o.y, 0, 0), stock, 4, 3, 50, "shop"); if btn(Rect2(o.x, o.y + 160, 198, 36), "New stock,  %s gold" % D.num(30 + 18 * int(w.H.l)), P.d.gold >= 30 + 18 * int(w.H.l)): P.d.gold -= 30 + 18 * int(w.H.l); restock(true); sel = null
	purse(Vector2(o.x + 8, o.y + 224)); if btn(Rect2(o.x, o.y + 238, 198, 42), "Workshop" if work_open() else "Workshop opens in Hrafnwood", work_open(), "btng", 16.0 if work_open() else 12.5): cline = -1; open("work"); return
	if Cloud.here():
		if btn(Rect2(o.x, o.y + 284, 198, 38), "Market", true, "btng", 16.0): open("market"); m.cloud.browse(mk_k, mk_c); return
	else: para(Vector2(o.x, o.y + 296), "New goods every day, and every town has its own.", 11.5, DIM, 196)
	var gx := o.x + 218; tx(Vector2(gx, o.y - 8), "Bag", 13, GOLD, 0, fs); var gz := bagcell(gx, r.end.x - 24); var gw := gz * P.GW; var by := o.y + gz * P.GH + 8; inv("bag", w.H.bag, Vector2(gx, o.y), gz); var junk := 0; var worth := 0; for it in w.H.bag: if it.r <= 1: junk += 1; worth += P.price(it)
	if btn(Rect2(gx, by, gw, minf(42.0, r.end.y - by - 14)), "Sell %d worn and magic,  +%s gold" % [junk, D.num(worth)], junk > 0): for it in w.H.bag.duplicate(): if it.r <= 1: w.H.bag.erase(it)
	if junk > 0 and w.H.bag.filter(func(i): return i.r <= 1).is_empty(): P.d.gold += worth; sel = null; w.sfx("sell")
	if sel is Dictionary:
		var cx := gx + gw + 14; var cr := Rect2(cx, o.y - 14, r.end.x - cx - 22, by - o.y - 32); card(cr, sel); var q := Rect2(cr.position.x, cr.end.y + 6, cr.size.x, 40); var pr := P.price(sel)
		if sel_from == "shop":
			if btn(q, "Buy,  %s" % D.num(pr * 5), P.d.gold >= pr * 5, "btng") and give(sel):
				P.d.gold -= pr * 5
				stock.erase(sel)
				sel = null
				w.sfx("sell")
		elif sel_from == "bag":
			if btn(q, "Sell,  +%s" % D.num(pr)): P.d.gold += pr; w.H.bag.erase(sel); sel = null; w.sfx("sell"); return
			if work_open() and int(sel.r) > 0 and sel.k != "relic" and btn(Rect2(q.position + Vector2(0, 42), q.size), "Take it to the workshop", true, "btng", 14.0): citem = sel; cline = -1; open("work"); return
# ------------------------------------------------------------ strangers: a party to join, a market to trade in
func s_find() -> void:
	var r := frame_("Find a party"); if close_btn(r): open("party"); return
	var c: Cloud = m.cloud; var o := r.position + Vector2(30, 52); var wd := r.size.x - 60
	if btn(Rect2(o.x, o.y, 236, 42), "Mine is open to anyone" if c.open else "Let anyone join mine", c.can_open(), "btng" if c.open else "btn", 14.5): c.open_party(not c.open)
	if btn(Rect2(r.end.x - 30 - 130, o.y, 130, 42), "Look again", c.state != "Looking...", "btn", 14.5): c.look()
	if c.state != "": tx(Vector2(o.x + 252, o.y + 26), c.state, 13.5, GOLD, 0, null, wd - 400)
	elif c.folk.is_empty(): para(Vector2(r.get_center().x, o.y + 130), "Nobody has a party open right now. Open yours, and the next one to look will find you.", 15, DIM, 420, 1.25, 1)
	else: tx(Vector2(o.x + 252, o.y + 26), "%d open" % c.folk.size(), 13.5, DIM)
	var y := o.y + 54.0; var per := int((r.end.y - y - 18) / 50.0); var most := maxi(0, (c.folk.size() - 1) / per); page = clampi(page, 0, most)
	for i in range(page * per, mini(c.folk.size(), (page + 1) * per)):
		var q: Dictionary = c.folk[i]; var b := Rect2(o.x, y, wd, 46); nine("slot", b, 6); var lv := int(q.get("level", 1))
		tx(b.position + Vector2(18, 29), P.soft(Net.clean(str(q.get("name", "")))).left(16), 16, INK, 0, fs, 190); tx(b.position + Vector2(220, 29), "Level %d" % lv, 14, Color("90c060") if absi(lv - int(w.H.l)) < 6 else DIM); tx(b.position + Vector2(316, 29), D.AREAS[clampi(int(q.get("area", 0)), 0, 3)].n, 14, DIM); tx(b.position + Vector2(466, 29), "%d of 4 players" % int(q.get("num", 1)), 14, DIM)
		if btn(Rect2(b.end.x - 116, y + 3, 112, 40), "Join", c.joining <= 0.0, "btng", 15.0): c.join(q); return
		y += 50
	if most > 0 and btn(Rect2(r.get_center().x + 60, o.y, 120, 42), "More", true, "btn", 14.5): page = (page + 1) % (most + 1)
var mk_t := "buy"; var mk_k := ""; var mk_c := true; var mk_u := true; var mk_p := 0; var mk_id := 0
const KINDS := [["", "Everything"], ["weapon", "Weapons"], ["helm", "Helmets"], ["armor", "Armor"], ["gloves", "Gloves"], ["boots", "Boots"], ["ring", "Rings"], ["amulet", "Amulets"], ["relic", "Relics"]]
func s_market() -> void:
	var r := frame_("Market"); if close_btn(r): open("shop"); return
	var c: Cloud = m.cloud; var o := r.position + Vector2(24, 48); var tb := 0
	for e in [["buy", "Buy"], ["sell", "Sell"], ["mine", "My sales"]]:
		if btn(Rect2(o.x + tb * 124, o.y, 120, 38), e[1], true, "btng" if mk_t == e[0] else "btn", 15.0) and mk_t != e[0]:
			mk_t = e[0]; sel = null; page = 0
			if mk_t == "mine": c.collect()
			elif mk_t == "buy": c.browse(mk_k, mk_c)
		tb += 1
	purse(Vector2(r.end.x - 200, o.y + 24)); if c.mstate != "": tx(Vector2(o.x + 386, o.y + 24), c.mstate, 13, GOLD, 0, null, 240)
	var y0 := o.y + 48.0; var cx := r.end.x - 22 - 236.0; var cr := Rect2(cx, y0, 236, r.end.y - y0 - 62); var lw := cx - o.x - 12
	match mk_t:
		"buy":
			var names := KINDS.map(func(z): return z[0]); var ki := names.find(mk_k)
			if btn(Rect2(o.x, y0, 150, 36), KINDS[ki][1], true, "btn", 14.0): mk_k = KINDS[(ki + 1) % KINDS.size()][0]; page = 0; sel = null; c.browse(mk_k, mk_c)
			if btn(Rect2(o.x + 154, y0, 130, 36), "Cheapest" if mk_c else "Newest", true, "btn", 14.0): mk_c = not mk_c; page = 0; sel = null; c.browse(mk_k, mk_c)
			if btn(Rect2(o.x + 288, y0, minf(156, lw - 288), 36), "For my class" if mk_u else "Every class", true, "btng" if mk_u else "btn", 14.0): mk_u = not mk_u; page = 0; sel = null
			var L_: Array = c.rows.filter(func(z): return not mk_u or P.can(z.it, w.H.cls)); if L_.is_empty() and c.mstate == "": tx(Vector2(o.x + lw / 2, y0 + 130), "Nothing for sale here yet", 15, DIM, 1)
			shelf(L_, Rect2(o.x, y0 + 42, lw, r.end.y - y0 - 56))
			var q = L_.filter(func(z): return sel is Dictionary and z.it.id == sel.id); if q.is_empty(): return
			card(cr, sel); var pr := int(q[0].price)
			if btn(Rect2(cx, cr.end.y + 6, 236, 42), "Buy,  %s gold" % D.num(pr), P.d.gold >= pr and c.mstate == "", "btng", 15.0): c.buy(q[0]); sel = null
		"sell":
			var gz := minf(44.0, (r.end.y - y0 - 30) / 7.0); tx(Vector2(o.x, y0 + 12), "Tap something in your bag", 13, DIM); grid(Rect2(o.x, y0 + 20, 0, 0), w.H.bag, 7, 6, gz, "bag"); var px := o.x + 7 * gz + 14
			if not sel is Dictionary or not w.H.bag.any(func(z): return z.id == sel.id): return
			if mk_id != int(sel.id): mk_id = int(sel.id); mk_p = nice(P.price(sel) * [2, 3, 5, 8, 10][int(sel.r)])
			card(cr, sel, false); tx(Vector2(px, y0 + 36), "Your price", 13, GOLD, 0, fs); tx(Vector2(px, y0 + 62), "%s gold" % D.num(mk_p), 19, INK, 0, fb); tx(Vector2(px, y0 + 80), "You get %s" % D.num(int(mk_p * (1.0 - Cloud.CUT))), 12, DIM)
			var bw := (cx - px - 16) / 2.0; var k := 0
			for e in [["Less", 0.8], ["More", 1.25], ["Half", 0.5], ["Double", 2.0]]:
				if btn(Rect2(px + (k % 2) * (bw + 4), y0 + 92 + (k / 2) * 44, bw, 40), e[0], true, "btn", 14.0): mk_p = nice(clampi(int(mk_p * float(e[1])), 10, 900000000))
				k += 1
			if btn(Rect2(cx, cr.end.y + 6, 236, 42), "Put up for sale", c.mstate == "", "btng", 15.0): var it: Dictionary = sel; sel = null; c.sell(it, mk_p)
		"mine":
			if c.mine.is_empty() and c.mstate == "": tx(Vector2(o.x + lw / 2, y0 + 110), "You have nothing up for sale", 15, DIM, 1)
			for z in c.mine: if not z.has("it"): z["it"] = P.clean(JSON.parse_string(str(z.get("item", ""))))
			shelf(c.mine.filter(func(z): return (z.it as Dictionary).size() > 0), Rect2(o.x, y0, lw, r.end.y - y0 - 14)); var q = c.mine.filter(func(z): return sel is Dictionary and z.it.get("id", 0) == sel.id); if q.is_empty(): return
			card(cr, sel, false); if btn(Rect2(cx, cr.end.y + 6, 236, 42), "Take it back", c.mstate == "", "btnr", 15.0): c.back(q[0]); sel = null
static func nice(v: int) -> int: # a price a person would name
	if v < 100: return maxi(10, int(round(v / 5.0)) * 5)
	var g := int(pow(10.0, floorf(log(float(v)) / log(10.0)) - 1.0)); return int(round(v / float(g))) * g
func shelf(L_: Array, r: Rect2) -> void: # a list of things with their prices
	var per := int(r.size.y / 48.0); var most := maxi(0, (L_.size() - 1) / maxi(per, 1)); if most > 0: per -= 1; most = (L_.size() - 1) / per
	page = clampi(page, 0, most)
	for i in range(page * per, mini(L_.size(), (page + 1) * per)):
		var q: Dictionary = L_[i]; var it: Dictionary = q.it; var b := Rect2(r.position.x, r.position.y + (i - page * per) * 48, r.size.x, 44); var on: bool = sel is Dictionary and sel.id == it.id; nine("slotg" if on else "slot", b, 6)
		im(P.icon(it), b.position + Vector2(26, 22), 0.95, Color(1.42, 1.38, 1.30)); tx(b.position + Vector2(52, 20), it.n, 14, D.RCOL[int(it.r)], 0, fs, b.size.x - 170); tx(b.position + Vector2(52, 36), "Level %d %s" % [int(it.l), D.WPN[it.w].n if it.k == "weapon" else (it.k as String).capitalize()], 12, DIM)
		im("i_gold", b.position + Vector2(b.size.x - 100, 22), 0.36); tx(b.position + Vector2(b.size.x - 86, 27), D.num(int(q.price)), 14.5, GOLD if P.d.gold >= int(q.price) or mk_t == "mine" else Color("d07050"), 0, fb); if tap(b): sel = it; sel_from = "shop"; w.sfx("tick", -8)
	if most > 0 and btn(Rect2(r.position.x, r.position.y + per * 48, r.size.x, 40), "More,  page %d of %d" % [page + 1, most + 1], true, "btn", 13.5): page = (page + 1) % (most + 1); sel = null
func work_open() -> bool: return int(w.H.open) >= 2 or int(w.H.tier) > 0
const WTXT := ["Adds one new modifier", "Rolls every unlocked modifier again", "Makes the one you tapped stronger", "The one you tapped can never be lost"]
var wdone := 9.0
func s_work() -> void: # an anvil, and a man who counts
	var r := frame_("The workshop"); if close_btn(r): open("shop"); return
	var dt := get_process_delta_time(); ct += dt; wdone += dt; var o := r.position + Vector2(24, 50); var H: Dictionary = w.H
	var all: Array = (H.eq.values().filter(func(q): return q.size() > 0) + H.bag).filter(func(q): return int(q.r) in [1, 2, 3] and q.k != "relic"); var worn: int = H.eq.values().filter(func(q): return q.size() > 0 and int(q.r) in [1, 2, 3] and q.k != "relic").size(); var rows := int((r.end.y - o.y - 64) / 47.0); var per := rows * 4; cpage = clampi(cpage, 0, maxi(0, (all.size() - 1) / per))
	if citem is Dictionary and not all.any(func(q): return q.id == citem.id): citem = null
	if not citem is Dictionary and all.size(): citem = all[0]
	for i in mini(per, all.size() - cpage * per):
		var it: Dictionary = all[cpage * per + i]; var c := Rect2(o.x + (i % 4) * 47, o.y - 4 + (i / 4) * 47, 44, 44)
		if cell(c, it, citem is Dictionary and citem.id == it.id): citem = it; cline = -1; ct = 9.0
		if cpage * per + i < worn: (func() -> void: box(Rect2(c.position + Vector2(3, 3), Vector2(29, 12)), Color(0.03, 0.02, 0.02, 0.82)); tx(c.position + Vector2(5, 13), "worn", 9, Color("e8d8b0"), 0, null, 25)).call()
	if all.size() > per and btn(Rect2(o.x, r.end.y - 58, 185, 42), "More items", true, "btn", 14.0): cpage = (cpage + 1) % ((all.size() - 1) / per + 1)
	purse(Vector2(r.end.x - 170, r.position.y + 34))
	var bw := 214.0; var mx := o.x + 4 * 47 + 14; var mw := r.end.x - 24 - bw - 14 - mx; var mr := Rect2(mx, o.y - 4, mw, r.end.y - o.y - 14)
	if not citem is Dictionary: box(mr, Color(0.02, 0.016, 0.014, 0.6)); para(Vector2(mr.get_center().x, mr.get_center().y - 20), "Bring a magic, rare or legendary item", 15, DIM, mw - 40, 1.2, 1); return
	var it: Dictionary = citem; var rc: Color = D.RCOL[int(it.r)]; box(mr, Color(0.02, 0.016, 0.014, 0.80)); draw_rect(R4(mr), rc.darkened(0.4), false, u); if wdone < 0.35: draw_rect(R4(mr), Color(1.0, 0.8, 0.4, 0.30 * (1.0 - wdone / 0.35)))
	var e = A.get(P.big(it)); if e: var zs: Vector2 = e[1].size; var fl := zs.y > zs.x * 1.7; var zz := Vector2(zs.y, zs.x) if fl else zs; bigim(it, mr.position + Vector2(56, 44) + Vector2(sin(t * 90.0), cos(t * 77.0)) * 2.4 * maxf(0.0, 0.3 - wdone), minf(70.0 / zz.y, 96.0 / zz.x), fl)
	tx(mr.position + Vector2(116, 26), it.n, 15.5, rc, 0, fs, mw - 124); tx(mr.position + Vector2(116, 43), "%s damage" % D.num(it.b * D.WPN[it.w].m) if it.k == "weapon" else "%s armor" % D.num(it.b) if it.b > 0 else "%s,  level %d" % [D.RAR[int(it.r)], int(it.l)], 12, INK)
	var left := P.work_left(it); var mxw := P.work_max(it); tx(mr.position + Vector2(116, 62), "Can be worked %d more times" % left if left != 1 else "Can be worked once more", 12, Color("ffd870") if left > 2 else Color("ff9a70")); for k in mxw: box(Rect2(mr.position.x + 116 + k * 15, mr.position.y + 69, 12, 5), Color("ffd870") if k < left else Color(0.18, 0.15, 0.12))
	var ly := mr.position.y + 90.0; var lh := minf(34.0, (mr.end.y - ly - 8.0) / maxf(5.0, it.a.size())); var lk := P.locks(it)
	for i in it.a.size():
		var a: Array = it.a[i]; var lr := Rect2(mr.position.x + 8, ly + i * lh, mw - 16, lh - 4); var k: float = ct - i * 0.13; var gd: float = P.grade(it, a); var lo: bool = a[0] in lk
		if ct < 3.0 and cseen <= i and k >= 0.0: cseen = i + 1; w.sfx("learn" if gd > 0.82 else "wlevel", -8); if w.snd: w.snd.play("tick", -6, 0.9 + i * 0.12)
		box(lr, Color(0.35, 0.28, 0.16, 0.50 if cline == i else 0.16)); if cline == i: draw_rect(R4(lr), Color("f0c860"), false, 1.4 * u)
		if k < 0.0: tx(lr.get_center() + Vector2(0, 5), ".  .  .", 13, DIM, 1); continue
		if k < 0.4: box(lr, Color(1.0, 0.85, 0.5, 0.55 * (1.0 - k / 0.4)))
		var cy := lr.get_center().y + 5.0; tx(Vector2(lr.position.x + 10, cy), aline(a), 13, Color("ffd870") if gd > 0.82 else Color("9fb0ff"), 0, null, lr.size.x - 116)
		if lo: tx(Vector2(lr.end.x - 62, cy), "Locked", 12, Color("8fe06a"), 2, fs)
		if not a[0] in D.WHOLE: for z in 5: var on_: bool = gd > z * 0.2 + 0.02; box(Rect2(lr.end.x - 54 + z * 9.4, cy - 9, 7.4, 8), (Color("ffd870") if gd > 0.82 else Color("7f94e8")) if on_ else Color(0.27, 0.24, 0.21))
		if tap(lr): cline = i; w.sfx("tick", -8)
	if it.a.is_empty(): tx(Vector2(mr.get_center().x, ly + 20), "Nothing on it yet", 13, DIM, 1)
	var bx := r.end.x - 24 - bw; var bh := (r.end.y - o.y - 12.0) / 4.0
	for op in 4:
		var no := P.work_no(it, op, cline); var c := P.work_cost(it, op); var q := Rect2(bx, o.y - 4 + op * bh, bw, bh - 7); var on2 := no == ""
		nine("btng" if on2 else "btn", q, 9, Color(0.78, 0.78, 0.78) if held(q) and on2 else Color.WHITE if on2 else Color(0.55, 0.55, 0.55, 0.85)); tx(q.position + Vector2(14, 22), P.WORK[op], 16.5, INK if on2 else DIM, 0, fs)
		if left > 0: tx(Vector2(q.end.x - 13, q.position.y + 22), D.num(c), 14, GOLD if P.d.gold >= c else RED, 2, fb); im("i_gold", Vector2(q.end.x - 22 - fb.get_string_size(D.num(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(15.4 * u)).x / u, q.position.y + 17), 0.34)
		para(q.position + Vector2(14, 40), WTXT[op] if on2 or no == "Not enough gold" else no, 11.6, Color("d8ccb4") if on2 else DIM, bw - 24, 1.1)
		if tap(q):
			if not on2: say(no); continue
			var n0: int = it.a.size(); if P.work(it, op, cline): wdone = 0.0; w.sfx("anvil"); w.buzz(24); burst = 1.0; vsc.clear()
			if op == 1: ct = 0.0; cseen = 0; cline = -1
			elif op == 0: ct = maxf(0.0, n0 * 0.13 - 0.1); cseen = n0; w.sfx("learn", -3)
			else: w.sfx("drop2" if op == 2 else "learn", -3)
			w.refresh(); P.save()
func s_gamble() -> void:
	var r := frame_("Old Mother Odds"); if close_btn(r): open(""); return
	var o := r.position + Vector2(28, 62); var l: int = maxi(int(w.H.l), 1); para(o + Vector2(0, -6), "\"Nobody knows what is in the wrapping, love. That is what you are paying for.\"", 12.5, DIM, 420); var ks: Array = []; for k in D.CLS[w.H.cls].w: ks.append(["weapon", k]); 
	for k in ["helm", "armor", "gloves", "boots", "ring", "amulet"]: ks.append([k, ""])
	var mf: float = w.mf_total() / 100.0; var pu := 0.005 * (1.0 + mf * 0.5); var pr := 0.07 * (1.0 + mf * 0.35)
	for i in ks.size():
		var k: Array = ks[i]; var c := int((60 + l * 26) * pow(1.055, l) * {"weapon": 1.6, "ring": 1.9, "amulet": 2.2}.get(k[0], 1.0)); var q := Rect2(o + Vector2((i % 4) * 106, 32 + (i / 4) * 112), Vector2(100, 104)); var on: bool = P.d.gold >= c; nine("slotg" if held(q) and on else "slot", q, 6); var a = A["I%s%d" % [k[1] if k[1] != "" else k[0], P.tier(l)]]; im("I%s%d" % [k[1] if k[1] != "" else k[0], P.tier(l)], q.position + Vector2(50, 38), 1.0, Color(0.16, 0.14, 0.2) if a else Color.WHITE); tx(q.position + Vector2(50, 46), "?", 26, Color("c890f0"), 1, ft); tx(q.position + Vector2(50, 78), D.WPN[k[1]].n if k[1] != "" else (k[0] as String).capitalize(), 11.5, INK, 1); tx(q.position + Vector2(50, 93), D.num(c), 12.5, GOLD if on else RED, 1, fs)
		if tap(q) and on: var x := P.rng.randf(); var it := P.roll(l + P.rng.randi_range(0, 2), 3 if x < pu else 2 if x < pu + pr else 1, w.H.cls, k[0], k[1]); if give(it): P.d.gold -= c; won = it; won_t = 0.0; w.sfx("dice")
	purse(o + Vector2(10, 280)); tx(o + Vector2(0, 306), "Odds with your magic find:  legendary %.1f%%,  rare %.1f%%,  the rest magic" % [pu * 100, pr * 100], 11.5, DIM)
	var cr := Rect2(o.x + 446, o.y - 10, r.end.x - o.x - 474, 316)
	if won and won_t > 0.9:
		card(cr, won)
		if won_t - get_process_delta_time() <= 0.9:
			w.sfx("drop%d" % int(won.r))
	elif won: box(cr, Color(0.02, 0.016, 0.014, 0.72)); var k := won_t / 0.9; im("i_dice", cr.get_center() + Vector2(sin(won_t * 60) * 5 * k, cos(won_t * 47) * 4 * k), 1.6 + k); tx(cr.get_center() + Vector2(0, 70), "Unwrapping", 14, DIM, 1, fs)
	else: im("i_dice", cr.get_center(), 1.6, Color(1, 1, 1, 0.4))
# ------------------------------------------------------------ tasks
func done_n(a: int) -> int:
	var tk: Dictionary = w.H.tasks.get(str(a), {}); var n := 0
	for k in tk: if tk[k] >= D.TASKS[a][int(k)][2]: n += 1
	return n
func door_open(a: int) -> bool: # may you go in yet
	if a != int(w.H.area) or w.H.has("bd%d_%d" % [a, int(w.H.tier)]): return a <= int(w.H.area) or w.H.has("bd%d_%d" % [a, int(w.H.tier)]) or a < int(w.H.open)
	for i in D.QUEST[a].size(): if D.QUEST[a][i][0] == "boss": return int(w.H.get("q", 0)) >= i
	return true
func s_log() -> void: s_tasks()
func s_tasks() -> void: # the road first, and then the odd jobs
	var a: int = w.L.area; var df: Dictionary = D.AREAS[a]; var r := frame_("%s of %s" % [df.who, df.hub]); if close_btn(r): open(""); return
	if not w.H.tasks.has(str(a)): w.H.tasks[str(a)] = {}
	var tk: Dictionary = w.H.tasks[str(a)]; var o := r.position + Vector2(30, 52); var act := 0; for k in tk: if tk[k] >= 0 and tk[k] < D.TASKS[a][int(k)][2]: act += 1
	bust("Q%s" % df.elder, Rect2(o + Vector2(0, -2), Vector2(92, 84))); var x := o.x + 106; var sa := int(w.H.area); var q0: Array = w.quest(); var st: Array = D.QUEST[a]; var at_ := int(w.H.get("q", 0)) if a == sa else st.size() if a < sa else 0
	tx(Vector2(x, o.y + 10), "Main quest", 12, GOLD, 0, fs); var head: String = q0[2] if a == sa and q0.size() else "All done here" if a < sa or q0.is_empty() else "Travel to %s first" % D.AREAS[sa].n
	tx(Vector2(x, o.y + 31), head, 18, Color("ffe08a"), 0, fs, r.size.x - 330); var pw := (r.size.x - 166.0) / st.size()
	for i in st.size(): # every step of it, so you can see how far there is to go
		var c := Vector2(x + 18 + i * pw, o.y + 52)
		if i > 0: box(Rect2(c.x - pw + 7, c.y - 1, pw - 14, 2), Color("ffd860") if i <= at_ else Color(0.36, 0.31, 0.24))
		draw_circle(c * u, 6.5 * u, Color("ffd860") if i < at_ else Color(0.10, 0.08, 0.07)); draw_arc(c * u, 6.5 * u, 0, TAU, 24, Color("ffd860") if i <= at_ else Color(0.42, 0.36, 0.28), (2.2 if i == at_ else 1.4) * u)
		tx(c + Vector2(0, 22), {"talk": "Speak", "reach": "Find", "slay": "Kill", "hollow": "Clear", "event": "Win", "boss": "The boss", "boss2": "Regent", "go": "Travel", "end": "Below"}[st[i][0]], 11, INK if i == at_ else DIM, 1)
	if a == sa and q0.size() and q0[0] in ["go", "end"]:
		if btn(Rect2(r.end.x - 212, o.y + 2, 178, 40), "Travel to %s" % D.AREAS[int(q0[1])].n if q0[0] == "go" else "Open the waygate", true, "btng", 14.0): if q0[0] == "go": open(""); m.go_area(int(q0[1])); return
		else: open("map"); return
	if a == sa and q0.size(): # not in the mood for it today
		var on_: bool = w.tracked() == "main"; if btn(Rect2(r.end.x - 212 - (184 if q0[0] in ["go", "end"] else 0), o.y + 2, 178, 40), "Tracking on" if on_ else "Tracking off", true, "btng" if on_ else "btn", 14.0): w.track("main"); w.sfx("tick")
	box(Rect2(o.x, o.y + 90, r.size.x - 60, 1), Color(0.5, 0.42, 0.3, 0.6)); tx(Vector2(o.x, o.y + 108), "Tasks, for extra gold and loot", 14, GOLD, 0, fs); tx(Vector2(r.end.x - 32, o.y + 108), "%d of 3 taken" % mini(act, 3), 12, DIM, 2)
	var cw := (r.size.x - 68) / 2; var rh := minf(45.0, (r.end.y - o.y - 130.0) / 4.0)
	for i in D.TASKS[a].size():
		var d: Array = D.TASKS[a][i]; var q := Rect2(o + Vector2((i % 2) * (cw + 8), 116 + (i / 2) * rh), Vector2(cw, rh - 4)); var v: int = int(tk.get(str(i), -1)); var fin: bool = v >= d[2]; var cy := q.get_center().y + 5.0
		nine("btn" if v < 0 else "btng" if fin else "slotg", q, 9 if v < 0 or fin else 6, Color.WHITE if not fin else Color(0.7, 0.7, 0.7)); tx(Vector2(q.position.x + 14, cy), P.task_text(d), 15, INK if not fin else DIM, 0, fs, cw - 104)
		if fin: tx(Vector2(q.end.x - 14, cy), "Done", 14, Color("90c060"), 2, fs)
		elif v >= 0: tx(Vector2(q.end.x - 14, cy), "%d / %d" % [v, d[2]], 14, GOLD, 2, fs)
		else: tx(Vector2(q.end.x - 14, cy), "Take" if act < 3 else "", 14, GOLD, 2, fs)
		if v >= 0 and not fin and w.tracked() == str(i): arrow(Vector2(q.end.x - 74, cy - 5), 6.0, Color("ffd860"), false)
		if v < 0 and act < 3 and tap(q): tk[str(i)] = 0; w.sfx("quest", -6)
		elif v >= 0 and not fin and tap(q): w.track(str(i)); w.sfx("tick")
	if act > 0: tx(Vector2(r.get_center().x, r.end.y - 26), "Touch a task you have taken, and the arrow leads you there. Touch it again to stop.", 13, DIM, 1, null, r.size.x - 80)
func s_map() -> void:
	var r := frame_("The waygate"); if close_btn(r): open(""); return
	for i in D.AREAS.size():
		var d: Dictionary = D.AREAS[i]; var cw := (r.size.x - 70) / 4; var q := Rect2(r.position + Vector2(29 + i * (cw + 4), 62), Vector2(cw, r.size.y - 172)); var on: bool = i < int(w.H.open); nine("slotg" if w.L.area == i else "slot", q, 6, Color.WHITE if on else Color(0.5, 0.5, 0.5)); var c := q.get_center().x
		var gc: Color = [Color("5c6a3c"), Color("8a4a24"), Color("a8bcd4"), Color("e8581c")][i]
		for k in 6: draw_set_transform(Vector2(c, q.position.y + 104) * u, 0.0, Vector2(1.0, 0.30)); draw_circle(Vector2.ZERO, (cw * 0.47 - k * 9.0) * u, Color(gc.r, gc.g, gc.b, (0.10 if i != 3 else 0.07 + k * 0.03) * (1.0 if on else 0.25)))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		foot([d.trees[0], d.trees[0], d.trees[0], "idol"][i], Vector2(c - 34, q.position.y + 98), 0.9, Color.WHITE if on else Color(0.1, 0.1, 0.1)); foot(d.trees[1], Vector2(c + 30, q.position.y + 103), 0.9, Color.WHITE if on else Color(0.1, 0.1, 0.1)); foot(d.rune + "_0", Vector2(c, q.position.y + 108), 0.9, Color.WHITE if on else Color(0.1, 0.1, 0.1))
		tx(Vector2(c, q.position.y + 132), d.n, 16, GOLD if on else DIM, 1, fs, cw - 10); tx(Vector2(c, q.position.y + 147), "Levels %d to %d" % [d.lv[0] + int(w.H.tier) * 38, d.lv[1] + int(w.H.tier) * 38], 11.5, INK if on else DIM, 1); var y := q.position.y + 166
		for k in ["dun", "dun2"]: if d.has(k): tx(Vector2(c, y), "%s,  %d" % [d[k].n, d[k].lv + int(w.H.tier) * 38], 11, DIM, 1, null, cw - 10); y += 14
		if btn(Rect2(q.position.x + 10, q.end.y - 48, cw - 20, 40), "You are here" if w.L.area == i and w.L.kind == "over" else "Travel" if on else "Locked", on and not (w.L.area == i and w.L.kind == "over"), "btng"): open(""); m.go_area(i); return
	var b := Rect2(r.position + Vector2(29, r.size.y - 104), Vector2(r.size.x - 58, 70)); var open_: bool = w.H.has("bd3_0") or int(w.H.tier) > 0 or w.H.has("ab"); nine("slotg" if w.L.deep > 0 else "slot", b, 6, Color.WHITE if open_ else Color(0.55, 0.55, 0.55))
	if not open_: tx(b.position + Vector2(16, 30), "Under the world", 18, DIM, 0, fs); tx(b.position + Vector2(16, 50), "Endless dungeons, where Godblood runs deep. Opens when you beat the Cinder Throne.", 12, DIM, 0, null, b.size.x - 32); return
	var top: int = int(w.H.get("ab", 0)) + 1; if dpick <= 0 or dpick > top: dpick = top
	var g1 := D.god_of(dpick); var g2 := D.god_of(dpick, true); var ms: Array = D.deep_mods(dpick, int(w.H.get("dseed", 1))); im("C%d" % g1, b.position + Vector2(34, 36), 1.15 + 0.05 * sin(t * 3.0), Color(1.2, 1.17, 1.12)); im("C%d" % g2, b.position + Vector2(60, 45), 0.66, Color(1.1, 1.08, 1.02))
	tx(b.position + Vector2(82, 24), Level.HALLS()[(dpick - 1) % 5].n, 17, (D.GODS[g1][1] as Color).lightened(0.15), 0, fs); tx(b.position + Vector2(82, 42), "%s's blood runs here, and a little of %s's" % [D.GODS[g1][0], D.GODS[g2][0]], 12.5, INK, 0, null, b.size.x - 430)
	tx(b.position + Vector2(82, 59), "    ".join(ms.map(func(q): return D.DEEP[q][0])) if ms.size() else "Harder than you remember it", 12.5, Color("ff9a70") if ms.size() else DIM, 0, fs, b.size.x - 430)
	var cx := b.end.x - 334; if btn(Rect2(cx, b.position.y + 13, 44, 44), "-", dpick > 1): dpick -= 1
	tx(Vector2(cx + 107, b.position.y + 33), "Depth %d" % dpick, 16, GOLD, 1, fs); tx(Vector2(cx + 107, b.position.y + 51), "level %d,  %d a drop" % [D.deep_lv(dpick), 1 + int(dpick / 3.0)], 11.5, DIM, 1)
	if btn(Rect2(cx + 170, b.position.y + 13, 44, 44), "+", dpick < top): dpick += 1
	if btn(Rect2(cx + 220, b.position.y + 11, 104, 48), "Descend", true, "btng", 17): open(""); m.go_deep(dpick)
var dpick := 0
func s_party() -> void:
	if mate > 0 and w.net and w.net.mates.has(mate): s_mate(); return
	mate = -1; if blocks: s_blocks(); return
	var r := frame_("Party"); if close_btn(r): open(""); return
	var o := r.position + Vector2(34, 50); var n: int = w.party(); tx(o + Vector2(0, 8), "Up to four players. Tougher enemies, 35% more magic find for each friend, and everyone gets their own loot.", 12.5, DIM, 0, null, r.size.x - 100)
	var ldr: int = w.net.leader() if w.net else 0; var lq: Array = w.party_q(); var cw := (r.size.x - 84) / 4
	for i in 4:
		var tall := 62.0 if n == 1 else 0.0; var q := Rect2(o + Vector2(i * (cw + 4), 20), Vector2(cw, 134 + tall)); nine("slotg" if i < n else "slot", q, 6); var cc := q.get_center().x
		if i >= n: # an empty seat. the leader may leave the door open
			tx(q.get_center() - Vector2(0, 14 if i == n and Cloud.here() else 0), "Empty", 13, DIM, 1, fs)
			if i == n and Cloud.here() and btn(Rect2(q.position + Vector2(8, 84 + tall), Vector2(cw - 16, 42)), "Open to anyone" if m.cloud.open else "Let anyone join", m.cloud.can_open() and (m.cloud.open or m.gc_ok() or Cloud.mock != ""), "btng" if m.cloud.open else "btn", 13.0): m.cloud.open_party(not m.cloud.open)
			continue
		var id: int = 0 if i == 0 else w.net.mates.keys()[i - 1]; var c: Dictionary = {"n": w.H.n, "l": w.H.l, "w": w.S.w, "lk": w.lk, "q": w.own_q()} if i == 0 else w.net.mates[id]; var is_l: bool = n > 1 and (id == ldr or i == 0 and ldr == w.net.id)
		bust3(c.w, c.get("lk", World.LK1), Rect2(Vector2(cc - 52 - tall * 0.4, q.position.y + 8), Vector2(104 + tall * 0.8, 88 + tall * 0.85))); tx(Vector2(cc, q.position.y + 108 + tall * 0.95), "%s,  level %d" % [c.n, int(c.l)], 13, INK, 1, fs, cw - 10)
		var cq: Array = c.get("q", lq); tx(Vector2(cc, q.position.y + 124), "Party leader" if is_l else "" if n == 1 else "Same quest as leader" if cq == lq else "Behind the leader" if cq[2] * 100 + cq[0] * 10 + cq[1] < lq[2] * 100 + lq[0] * 10 + lq[1] else "Ahead of the leader", 11.5, GOLD if is_l else DIM, 1, null, cw - 8)
		if i > 0:
			var by := q.end.y + 5; if btn(Rect2(q.position.x, by, cw * 0.55 - 2, 36), "Trade", trade.is_empty(), "btng", 14.0): ask_trade(id, c.n); open(""); return
			if btn(Rect2(q.position.x + cw * 0.55 + 2, by, cw * 0.45 - 2, 36), "Muted" if m.hush.has(id) else "More", true, "btnr" if m.hush.has(id) else "btn", 14.0): mate = id; confirm = ""; return
	if n == 1:
		var y1 := o.y + 228; if Cloud.here() and btn(Rect2(r.end.x - 34 - 236, y1, 236, 42), "Find a party", true, "btng", 16.0): open("find"); m.cloud.look(); return
		if btn(Rect2(o.x, y1, 236, 38), "Hide bad words:  %s" % ("no" if int(P.d.opt.get("raw", 0)) else "yes"), true, "btn", 13.5): P.d.opt["raw"] = 1 - int(P.d.opt.get("raw", 0))
		var bn := (P.d.get("block", {}) as Dictionary).size(); if bn > 0 and btn(Rect2(o.x + 246, y1, 200, 38), "Blocked players:  %d" % bn, true, "btn", 13.5): blocks = true; return
	if n > 1:
		var vy := o.y + 159; if btn(Rect2(o.x, vy, cw, 36), "Turn off voice chat" if m.vox.mode == 2 else "Turn on voice chat", m.gc_ok(), "btnr" if m.vox.mode == 2 else "btng", 12.5): m.voice(0 if m.vox.mode == 2 else 2)
		if m.gc_ok(): para(o + Vector2(0, 333), m.voice_line(), 12.5, Color("a8d890"), r.size.x - 90)
		var qn: String = w.quest()[2] if w.quest().size() else "The story is finished"; tx(o + Vector2(0, 217), "Party quest:  " + qn, 14, Color("ffd860"), 0, fs, r.size.x - 90); tx(o + Vector2(0, 234), "Everyone on the same step moves forward together. To do a friend's quest, make them the leader." + ("  You are fighting at level %d to help." % w.capl if w.capl > 0 else ""), 12, DIM, 0, null, r.size.x - 80)
	o.y += 10 if n > 1 else 32
	para(o + Vector2(0, 306), m.party_say, 12.5, GOLD, r.size.x - 90)
	if n == 1: if btn(Rect2(o + Vector2(0, 246), Vector2(236, 42)), "Invite friends", m.gc_ok(), "btng"): m.party_invite()
	if n > 1: if btn(Rect2(o + Vector2(0, 246), Vector2(236, 42)), "Leave party", true, "btnr"): m.party_leave(); m.meeting = false
	o.y -= 10 if n > 1 else 10
	if n > 3: return
	var kx := o.x + 256; tx(Vector2(kx, o.y + 270), "Or use a code." if n == 1 else "Add a friend.", 11, DIM); tx(Vector2(kx, o.y + 284), "Same 4 numbers", 11, DIM)
	for i in 4: # four wheels, one tap each
		var k := Rect2(kx + 92 + i * 46, o.y + 254, 42, 42); nine("slotg", k, 6); tx(Vector2(k.get_center().x, k.get_center().y + 8), str(pcode[i]), 22, INK, 1, fb)
		if tap(k) and not m.meeting: pcode[i] = (pcode[i] + 1) % 10; w.sfx("tick", -6)
	if btn(Rect2(kx + 286, o.y + 256, minf(150.0, r.end.x - 34 - kx - 286), 38), "Stop" if m.meeting else "Meet", m.gc_ok(), "btnr" if m.meeting else "btng"):
		if m.meeting: m.party_unmeet()
		else: m.party_meet(pcode[0] * 1000 + pcode[1] * 100 + pcode[2] * 10 + pcode[3])
var pcode := [0, 0, 0, 0]; var mate := -1; var blocks := false
func s_mate() -> void: # one friend, and what you can do about them
	var c: Dictionary = w.net.mates[mate]; var r := frame_(c.n); if close_btn(r): mate = -1; confirm = ""; return
	var o := r.position + Vector2(34, 56); var q := Rect2(o, Vector2(196, 268)); nine("slotg", q, 6); bust3(c.w, c.get("lk", World.LK1), Rect2(o + Vector2(8, 10), Vector2(180, 214))); tx(Vector2(q.get_center().x, q.end.y - 22), "Level %d %s" % [int(c.l), D.CLS[c.c].n], 14, INK, 1, fs, 180)
	var x := q.end.x + 24; var wd := 176.0; var tw := r.end.x - 40 - x - wd - 16; var y := o.y; var hushed: bool = m.hush.has(mate); var L_ := [["trade", "Trade", "Swap items and gold. Nothing moves until you both agree.", "btng"]]
	if w.net.is_host(): L_.append(["lead", "Make leader", "The party follows their quest, and they choose the road.", "btn"])
	L_.append(["mute", "Unmute" if hushed else "Mute", "You hear and read them again." if hushed else "You stop hearing them and reading what they write.", "btnr" if hushed else "btn"])
	L_.append(["block", "Tap again to block" if confirm == "block" else "Block", "You leave this party, and the two of you never share one again.", "btnr"])
	if Cloud.here(): L_.append(["report", "Report", "Tell us about cheating, threats or hateful words.", "btnr"])
	if confirm == "report":
		tx(Vector2(x, y + 6), "What did %s do?" % c.n, 15, GOLD, 0, fs); y += 22
		for e in ["Threats or hate", "Bad language", "Cheating", "Something else"]:
			if btn(Rect2(x, y, 240, 42), e, true, "btn", 15.0): m.cloud.report(c, e, said.filter(func(z): return z[0] == c.n).map(func(z): return z[1]).slice(-6)); confirm = ""; return
			y += 48
		if btn(Rect2(x, y, 240, 42), "Never mind", true, "btnr", 15.0): confirm = ""
		return
	for e in L_:
		if btn(Rect2(x, y, wd, 42), e[1], e[0] != "trade" or trade.is_empty(), e[3], 15.0):
			match e[0]:
				"trade": var k := mate; mate = -1; ask_trade(k, c.n); open("")
				"lead": w.net.give_lead(mate); w.sfx("quest", -4); mate = -1
				"mute": m.mute(mate)
				"block":
					if confirm != "block": confirm = "block"
					else: P.block(str(c.get("u", "")), str(c.n)); confirm = ""; mate = -1; m.party_leave(); m.party_say = "%s is blocked. You left the party." % c.n
				"report": confirm = "report"
			return
		para(Vector2(x + wd + 16, y + 18), e[2], 13, DIM, tw); y += 54
func s_blocks() -> void:
	var r := frame_("Blocked players"); if close_btn(r): blocks = false; return
	var o := r.position + Vector2(34, 56); var b: Dictionary = P.d.get("block", {}); var k := 0; var cw := (r.size.x - 80) / 2
	if b.is_empty(): tx(o + Vector2(0, 12), "Nobody.", 14, DIM); return
	for u_ in b.keys().slice(-12):
		var q := Rect2(o + Vector2((k % 2) * (cw + 12), (k / 2) * 48), Vector2(cw, 42)); nine("slot", q, 6); tx(q.position + Vector2(16, 27), str(b[u_]), 15, INK, 0, fs, cw - 140)
		if btn(Rect2(q.end.x - 112, q.position.y + 3, 108, 36), "Unblock", true, "btn", 13.5): P.unblock(u_); return
		k += 1
# ------------------------------------------------------------ talk
var said: Array = []; var le: LineEdit
const QUICK := ["Help!", "Wait for me", "Ready", "On my way", "Go home?", "Nice!"]
func speak(s: String) -> void:
	s = Net.clean(s); if s == "" or w.net == null: return
	if m.cloud.open: s = P.soft(s) # what strangers hear is kept clean at the source
	w.net.send({"k": "chat", "s": s}); said.append([w.H.n, s, 0.0, GOLD])
func s_chat() -> void: # up top, so the keyboard has the bottom half to itself
	var r := Rect2(maxf(6, safe - 4), 2, V.x - 2 * maxf(6, safe - 4), 188); nine("panel", r, 20); if close_btn(r) or w.net == null: open(""); return
	var o := r.position + Vector2(24, 30); var rows := 6; var from := maxi(0, said.size() - rows)
	if said.is_empty(): tx(o + Vector2(0, 12), "Say something to your party.", 13, DIM)
	for k in range(from, said.size()): var c: Array = said[k]; var nx := tx(o + Vector2(0, (k - from) * 17), c[0] + ":", 13, c[3], 0, fs); tx(o + Vector2(nx + 6, (k - from) * 17), c[1], 13, INK, 0, null, r.size.x - 110 - nx)
	var f := Rect2(r.position.x + 20, r.end.y - 58, r.size.x - 142, 40); nine("slotg", f, 6)
	if le == null:
		le = LineEdit.new(); le.max_length = 120; le.placeholder_text = "Tap here to type"; le.add_theme_font_override("font", fb); le.add_theme_font_size_override("font_size", int(16 * u)); le.add_theme_color_override("font_color", INK); le.add_theme_color_override("font_placeholder_color", DIM); le.caret_blink = true; le.context_menu_enabled = false
		for z in ["normal", "focus", "read_only"]: le.add_theme_stylebox_override(z, StyleBoxEmpty.new())
		le.position = (f.position + Vector2(12, 3)) * u; le.size = (f.size - Vector2(24, 6)) * u; add_child(le); le.text_submitted.connect(func(s): speak(s); open(""))
	if btn(Rect2(f.end.x + 6, f.position.y, 96, 40), "Send", le.text.strip_edges() != "", "btng", 15.0): speak(le.text); open(""); return
	if tap(f) and not le.is_editing(): le.grab_focus(); le.edit()
	if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) and DisplayServer.virtual_keyboard_get_height() > 0: return
	var qw := (r.size.x - 20) / 3
	for i in QUICK.size(): if btn(Rect2(r.position.x + (i % 3) * (qw + 10), r.end.y + 12 + (i / 3) * 52, qw, 44), QUICK[i], true, "btn", 16.0): speak(QUICK[i]); open(""); return
var gtip: Array = []
# ------------------------------------------------------------ the web
var web: Texture2D = load("res://art/web.png")
var FOOT := Vector2(D.FOOT[0], D.FOOT[1]); var ASHZ := Vector2(D.ASHZ[0], D.ASHZ[1]); var HOME := FOOT + Vector2(0, -815); const ZMIN := 0.118 # all of it at once
var said_ash := 0.0; var tz := 0.0; var tc := Vector2.ZERO; var tcx := 0.0; var gz := 0.0; var gc_ := Vector2.ZERO; var tprev := {}; var grew := {}; var ways := {}; var fell := {}
var spots := {}
func ta(b: int, i: int) -> Vector2: # where it is in the picture. each hero's side is the first one, turned
	var k := b * 64 + i; if spots.has(k): return spots[k]
	var p := Vector2(D.MID[i][0], -D.MID[i][1]) if b == 96 else Vector2(D.ASH[b % 24][i][0], -D.ASH[b % 24][i][1]); if b < 96: for q in b / 24: p = Vector2(-p.y, p.x)
	spots[k] = FOOT + p; return spots[k]
func ts(p: Vector2) -> Vector2: return (p - tc) * tz + Vector2(tcx, V.y * 0.5) # and where that is on the glass
func bend(b: int, i: int, side := 0) -> PackedVector2Array: # the line that was cut for it
	var k := b * 200 + i * 4 + side; if ways.has(k): return ways[k]
	var z := ta(b, i); var a: Vector2; var o := PackedVector2Array(); var k0 := b / 24 * 24; var lb := b % 24
	if lb == 3: a = ta(k0 + i + side, 8 if side == 0 else 4)
	elif lb == 22: a = ta(k0 + D.OAT[i][0], D.OAT[i][1])
	elif lb > 3 and i == 0: a = ta(k0 + D.WAT[lb - 4][0], D.WAT[lb - 4][1])
	elif lb > 3: # the rings are the only thing that bends
		a = ta(b, 0) if i < 3 else ta(b, 1 + side); var c9 := (ta(b, 1) + ta(b, 2)) * 0.5; var u9 := (z - a).normalized(); var ou := ((a + z) * 0.5 - c9).normalized(); var l := a.distance_to(z); var c1 := a + (u9 + ou * 0.55).normalized() * l * 0.38; var c2 := z - (u9 - ou * 0.55).normalized() * l * 0.38
		for q in 9: var f := q / 8.0; var g := 1.0 - f; o.append(a * g * g * g + c1 * 3.0 * f * g * g + c2 * 3.0 * f * f * g + z * f * f * f)
	else: a = ta(k0 + 23, 0) if i == 0 else ta(b, D.PAR[i])
	if o.is_empty(): o = PackedVector2Array([a, z])
	ways[k] = o; return o
func span_(a: Vector2, z: Vector2, round_: bool) -> PackedVector2Array: # a line of the middle, from here to there
	if not round_: return PackedVector2Array([a, z])
	var r := a.distance_to(FOOT); var p := (a - FOOT).angle(); var d := wrapf((z - FOOT).angle() - p, -PI, PI); var o := PackedVector2Array(); for q in 9: o.append(FOOT + Vector2.from_angle(p + d * q / 8.0) * r)
	return o
func sap(b: int, i: int, el: int, rk: float, side := 0) -> void: run(bend(b, i, side), "%d_%d" % [b, i], el, rk, (1.0 if b % 24 < 3 and i < 10 else 0.66), i * 1.7 + b)
func run(c: PackedVector2Array, key: String, el: int, rk: float, w0: float, ph: float, back := false) -> void: # what you spend runs down the cut and fills it with light
	var ag: float = t - float(grew.get(key, -99.0)); var f := clampf(ag / 0.45, 0.0, 1.0); f = 1.0 - pow(1.0 - f, 2.0); var ps := PackedVector2Array(); var n := c.size() - 1; var upto := f * n
	if back: c = c.duplicate(); c.reverse()
	for q in n + 1: if q <= upto: ps.append(ts(c[q]) * u)
	if ps.size() <= n: var q := int(upto); ps.append(ts(c[q].lerp(c[q + 1], upto - q)) * u)
	if ps.size() < 2: return
	var ec: Color = (D.ECOL[el] as Color).lerp(Color.WHITE, 0.10 if el else 0.0); var br := 0.88 + 0.12 * sin(t * 2.0 + ph); var w8 := w0 * maxf(tz, 0.30) * (0.8 + 0.2 * rk)
	for q in 4: draw_polyline(ps, Color(ec.r, ec.g, ec.b, [0.10, 0.22, 0.62, 0.95][q] * br) if q < 3 else ec.lerp(Color.WHITE, 0.55), maxf([22.0, 13.0, 6.0, 2.0][q] * w8, 1.0) * u, true)
func ic_of(e: Array) -> String: return "k_p_" + e[2] if e[0] in ["p", "c"] else "k_n_" + e[1] if e[0] == "n" else "k_o_" + e[1] if e[0] == "o" else "k_heart" if e[0] == "h" else "k_t_" + D.TW[e[1]][e[2]][1] if e[0] == "t" else "k_" + e[1]
func el_of(H: Dictionary, b: int, i: int) -> int:
	if b == 96: var e := P.leaf(H, b, i); return 7 if i < 8 or i > 28 else D.WHEEL[e[1]][4] if e[0] == "n" else D.WHEEL[P.leaf(H, b, 15 + (i - 12) / 4 * 4)[1]][4]
	var c := P.cls_at(H, b); b %= 24; return D.TREE[c][b].el if b < 3 else D.TREE[c][i + 1].el if b == 3 else D.WHEEL[D.WHEELS[c][b - 4]][4] if b < 22 else 1 if b == 22 else 7
func s_tree() -> void:
	var H: Dictionary = w.H; var dt := get_process_delta_time(); scroll = 0.0; var zf := V.y / 1650.0; var none: bool = node[0] < 0; var cw := 250.0; var cr := Rect2(V.x - cw - maxf(8.0, safe), 52, cw, V.y - 60)
	var fresh_: bool = tz <= 0.0 or opened < 0.02
	if fresh_: tz = zf * 1.16; gz = zf; gc_ = HOME; tc = HOME + Vector2(0, 60); tcx = V.x * 0.5; tprev = {}; node = [-1, -1]; none = true
	if fresh_ and H.tree.is_empty(): gz = 0.90; tz = 0.66; gc_ = ta(23, 0) + Vector2(0, -150); tc = gc_ # the very first time, stand at the start of it
	# fingers: one drags, two stretch
	var now := {}; for k in touch: now[k] = touch[k][1]
	var ks := now.keys().filter(func(k): return tprev.has(k) and not (not none and cr.has_point(touch[k][0])))
	if ks.size() == 1:
		var mv: Vector2 = now[ks[0]] - tprev[ks[0]]
		if (touch[ks[0]][0] as Vector2).distance_to(now[ks[0]]) > 7.0: tc -= mv / tz; gc_ = tc
	elif ks.size() >= 2: var d1: float = (now[ks[0]] as Vector2).distance_to(now[ks[1]]); var d0: float = (tprev[ks[0]] as Vector2).distance_to(tprev[ks[1]]); if d0 > 10.0: gz = clampf(gz * d1 / d0, ZMIN, 1.5); tz = clampf(tz * d1 / d0, ZMIN, 1.5); tc -= ((now[ks[0]] + now[ks[1]]) - (tprev[ks[0]] + tprev[ks[1]])) * 0.5 / tz; gc_ = tc
	tprev = now; gc_ = FOOT + (gc_ - FOOT).limit_length(maxf(0.0, 1700.0 - minf(V.y * 0.42 / gz, 1700.0))) # the stone never leaves the glass
	var e8 := 1.0 - exp(-dt * 9.0); tz = lerpf(tz, gz, e8); tc = tc.lerp(gc_, e8); tcx = lerpf(tcx, V.x * 0.5 if none else (V.x - cw) * 0.5, e8)
	# the stone it is all cut into
	box(Rect2(Vector2.ZERO, V), Color(0.024, 0.022, 0.020)); var p8 := (ts(Vector2.ZERO) * u).round(); draw_texture_rect(web, Rect2(p8, (ts(ASHZ) * u).round() - p8), false)
	var in_ := func(k: int) -> bool: return P.rank(H, 96, k) > 0 # you came in by the road from the middle
	var lit_: Array = []; for tk in H.tree: if int(H.tree[tk]) > 0: lit_.append(P.at_key(tk))
	for e in lit_: # only what is alive has to be drawn twice
		var b: int = e[0]; var i: int = e[1]; var lb := b % 24
		if b == 96: continue
		if lb > 3 and lb < 23:
			if lb < 22 and i == 3: for q in 2: if P.rank(H, b, 1 + q) > 0: sap(b, 3, el_of(H, b, i), 1.0, q)
			if lb == 22 or i == 0 and P.rank(H, b - lb + int(D.WAT[lb - 4][0]), D.WAT[lb - 4][1]) > 0 or i in [1, 2] and P.rank(H, b, 0) > 0: sap(b, i, el_of(H, b, i), 1.0)
			if [lb, i] == D.CROSS[1] and P.rank(H, (b + 24) / 24 * 24 % 96 + D.CROSS[0][0], 3) > 0: # hand in hand with the next one
				var p0 := ts(ta(b, i)); var p2 := ts(ta((b + 24) / 24 * 24 % 96 + D.CROSS[0][0], 3)); for q in 3: draw_line(p0 * u, p2 * u, Color(1.0, 0.88, 0.58, [0.14, 0.34, 0.95][q]), [11.0, 5.0, 1.7][q] * tz * u, true)
		elif lb < 3 and ((b < 24 or in_.call(b / 24)) if i == 0 else i > 9 or P.rank(H, b, D.PAR[i]) > 0): sap(b, i, el_of(H, b, i), int(H.tree["%d_%d" % [b, i]]) / float(D.RMAX[P.leaf(H, b, i)[0]]))
		elif lb == 3: sap(b, i, D.TREE[P.cls_at(H, b)][i].el, 1.0, 0); sap(b, i, D.TREE[P.cls_at(H, b)][i + 1].el, 1.0, 1)
	for e in P.mids(): if P.rank(H, 96, e[0]) > 0 and P.rank(H, 96, e[1]) > 0: # and the middle, whichever way you came through it
		var g0: float = grew.get("96_%d" % e[0], -99.0); var bk: bool = g0 > float(grew.get("96_%d" % e[1], -99.0)); var k8: int = e[0] if bk else e[1]; run(span_(ta(96, e[0]), ta(96, e[1]), e[2] == 1), "96_%d" % k8, el_of(H, 96, k8), 1.0, 0.9 if e[0] < 12 and e[1] < 12 else 0.7, e[0], bk)
	for k in 4:
		if P.rank(H, 96, k) > 0 and (k == 0 or [0, 1, 2].any(func(q): return P.rank(H, k * 24 + q, 0) > 0)): run(PackedVector2Array([ta(k * 24 + 23, 0), ta(96, k)]), "96_%d" % k, 7, 1.0, 0.9, k)
		if P.rank(H, 96, 29 + 2 * k) > 0 and P.rank(H, k * 24 + 2, 6) > 0: run(PackedVector2Array([ta(k * 24 + 2, 6), ta(96, 29 + 2 * k)]), "96_%d" % (29 + 2 * k), 7, 1.0, 0.7, k)
		if P.rank(H, 96, 30 + 2 * k) > 0 and P.rank(H, (k + 1) % 4 * 24, 2) > 0: run(PackedVector2Array([ta((k + 1) % 4 * 24, 2), ta(96, 30 + 2 * k)]), "96_%d" % (30 + 2 * k), 7, 1.0, 0.7, k)
	var near_ := clampf((tz - 0.72) / 0.16, 0.0, 1.0); var pickd := [-1, -1]; var pd := 30.0; var tp := Vector2(-999, -999)
	var sg8 := hash([H.tree.hash(), int(H.sp), H.cls]); if sg8 != asked_s: asked_s = sg8; asked.clear()
	names.clear(); for b in 97: for i in P.bough(b): node_(H, b, i, near_)
	for q in names: tx(q[0], q[1], q[2], q[3], q[4], null, 140.0) # names last, so nothing lies on top of them
	if near_ < 1.0: # from far off you see the paths, not the places
		for k in 4: for b in 3: var tr: Dictionary = D.TREE[P.cls_at(H, k * 24)][b]; var lp := ts(FOOT + ([Vector2(-640, -1130), Vector2(0, -1490), Vector2(640, -1130)][b] as Vector2).rotated(k * PI * 0.5)); var a8 := (1.0 - near_) * clampf((tz - 0.17) / 0.06, 0.0, 1.0); tx(lp, tr.n, 18.0 if b != 1 else 13.5, Color((D.ECOL[tr.el] as Color).lightened(0.3), a8), 1, ft if b != 1 else fs, 130.0 if b != 1 else 84.0); if b != 1 and tz > 0.3: tx(lp + Vector2(0, 17), wpn(tr) + (",  %d in it" % P.spent(H, k * 24 + b) if P.spent(H, k * 24 + b) else ""), 12.0, Color(INK, 0.8 * a8), 1)
		var far_ := 1.0 - clampf((tz - 0.15) / 0.05, 0.0, 1.0); for k in 4: # and from further still, whose side is whose
			var cn: String = D.CLS[P.cls_at(H, k * 24)].n; var hp9 := ts(ta(k * 24 + 23, 0)) + Vector2(0, 14.0 + 30.0 * tz); if far_ < 1.0: tx(hp9, "You begin here" if k == 0 else "The %s begins here" % cn, 13.0, Color(GOLD if k == 0 else INK, (1.0 - near_) * (1.0 - far_)), 1, fs)
			if far_ > 0.0: var hp8 := ts(FOOT + Vector2(0, -1120).rotated(k * PI * 0.5)); soft(Rect2(hp8 - Vector2(80, 26), Vector2(160, 44)), 0.8 * far_); tx(hp8, cn, 21.0, Color(GOLD if k == 0 else INK, far_), 1, ft)
	# the head of the page
	if near_ > 0.0: for q in 14: box(Rect2(0, q * 5.0, V.x, 5.0), Color(0.02, 0.025, 0.04, 0.86 * near_ * pow(1.0 - q / 14.0, 1.3)))
	var x0 := maxf(14.0, safe); if near_ < 1.0 and tz > 0.32: soft(Rect2(-40, -30, x0 + 220, 104), 0.95 * (1.0 - near_))
	if near_ < 1.0: tx(Vector2(x0, 31), "Abilities", 21, Color(GOLD, 1.0 - near_), 0, ft)
	if near_ > 0.0: soft(Rect2(-30, -20, x0 + 190, 84), 0.9 * near_)
	var n8: int = int(H.sp); tx(Vector2(x0, 51), "%d point%s to spend" % [n8, "" if n8 == 1 else "s"] if n8 else "Next point at level %d" % (int(H.l) + 1) if int(H.l) < 60 else "%d points spent" % P.fed(H), 14, Color("ffd040") if n8 else DIM, 0, fs)
	if none and (H.tree.is_empty() or gz <= zf * 1.05 and gz > zf * 0.95): tx(Vector2(V.x * 0.5, V.y - 9), "Three paths, three ways to fight. Tap one that glows." if H.tree.is_empty() else "Use an ability from another path than your last one and it hits 25% harder.", 13.0, INK, 1)
	if btn_x(Rect2(V.x - 52 - maxf(0.0, safe - 6.0), 4, 48, 46)): open(""); return
	if (gz > zf * 1.05 or gz < zf * 0.95 or gc_.distance_to(HOME) > 420.0) and btn(Rect2(x0, V.y - 48, 116, 40), "Your start"): gz = zf; gc_ = HOME; node = [-1, -1]; return
	if gz > ZMIN * 1.1 and btn(Rect2(x0, V.y - 92, 116, 40), "See it all"): gz = ZMIN; gc_ = FOOT; node = [-1, -1]; return
	if not none: leafcard(H, cr); if scr != "tree": return
	for q in taps: if none or not cr.has_point(q): tp = q
	if tp.x > -900.0:
		taps.clear()
		if none and gz < 0.2: gz = zf; gc_ = (tp - Vector2(tcx, V.y * 0.5)) / tz + tc; gc_ = FOOT + (gc_ - FOOT).normalized() * 815.0 if gc_.distance_to(FOOT) > 330.0 else FOOT; w.sfx("tick", -8); return
		if none and gz < 0.6: gz = 0.92; gc_ = (tp - Vector2(tcx, V.y * 0.5)) / tz + tc; w.sfx("tick", -8); return # first come closer, then choose
		for b in 97: for i in P.bough(b): var d := ts(ta(b, i)).distance_to(tp); if d < pd: pd = d; pickd = [b, i]
		if pickd[0] < 0: node = [-1, -1]
		elif pickd == node and P.why_not(H, node[0], node[1]) == "": buy()
		else: node = pickd; gz = maxf(gz, 1.0); gc_ = ta(node[0], node[1]) + Vector2(0, 8); w.sfx("tick", -8)
func btn_x(q: Rect2) -> bool: nine("btnr", q.grow(-8), 9); tx(q.get_center() + Vector2(0, 5), "X", 14, INK, 1, fs); return tap(q)
func wpn(tr: Dictionary) -> String: return " or ".join(PackedStringArray(Array((tr.w as String).split("")).filter(func(z): return z != "").map(func(z): return (D.WPN[z].n as String).to_lower())))
var asked := {}; var asked_s := 0
func why(H: Dictionary, b: int, i: int) -> String: # asked once for each change, not sixty times a second
	var k := b * 100 + i; if not asked.has(k): asked[k] = P.why_not(H, b, i)
	return asked[k]
func gem(n: String, c: Vector2, rad: float, col: Color) -> void: # an icon cut to a diamond
	var e = A.get(n); if e == null: return
	var tz8: Vector2 = (e[0] as Texture2D).get_size(); var m8: Vector2 = e[1].get_center(); var h: Vector2 = e[1].size * 0.5; var pts := PackedVector2Array(); var uv := PackedVector2Array()
	for d in [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]: pts.append((c + d * rad) * u); uv.append((m8 + d * h) / tz8)
	draw_polygon(pts, PackedColorArray([col]), uv, e[0])
func edge_(c: Vector2, rad: float, kind: String, col: Color, wd: float) -> void: # the line round a place, in the shape of its socket
	if kind == "o": draw_arc(c * u, rad * u, 0, TAU, 44, col, wd * u, true); return
	var l: Array = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)] if kind == "s" else [Vector2(0, -1.4142), Vector2(1.4142, 0), Vector2(0, 1.4142), Vector2(-1.4142, 0)]; var ps := PackedVector2Array(); for q in 6: ps.append((c + (l[q % 4] as Vector2) * rad) * u)
	draw_polyline(ps, col, wd * u, true)
func node_(H: Dictionary, b: int, i: int, near_: float) -> void:
	var c := ts(ta(b, i)); if c.x < -60.0 or c.x > V.x + 60.0 or c.y < -60.0 or c.y > V.y + 60.0: return
	var rk := P.rank(H, b, i); var wn := why(H, b, i); var can := wn == ""; if rk == 0 and not can and tz < 0.19: return # from there it is only a hole in the stone
	var e := P.leaf(H, b, i); var lb := b % 24; var tw: bool = e[0] == "t"; var gone_: bool = tw and P.rank(H, b, i ^ 1) > 0; var ec: Color = D.ECOL[el_of(H, b, i)]; var small: bool = e[0] == "c"
	var kind: String = "s" if e[0] in ["s", "t"] else "d" if e[0] in ["k", "o"] else "o"; var rad := (14.0 if tw else 21.5 if kind == "s" else 19.5 if kind == "d" else 26.5 if lb == 23 or b == 96 and i == 28 else 12.2 if small else 20.0 if e[0] == "n" else 21.0) * tz
	var ag: float = t - float(grew.get("%d_%d" % [b, i], -99.0)); var pop := 1.0 + 0.24 * maxf(0.0, 1.0 - absf(ag - 0.52) * 5.0); var lit8 := Color(1.14, 1.12, 1.08) if rk > 0 else Color(0.92, 0.90, 0.86) if can else Color(0.22, 0.21, 0.22) if gone_ else Color(0.50, 0.48, 0.47)
	if rk > 0: for q in 3: draw_circle(c * u, rad * (1.35 + q * 0.35) * u, Color(ec.r, ec.g, ec.b, 0.10 - q * 0.028))
	if kind == "s": im(ic_of(e), c, rad * 2.0 * pop / 44.0, lit8)
	elif kind == "d": gem(ic_of(e), c, rad * 1.4142 * pop, lit8)
	else: disc(ic_of(e), c, rad * pop, lit8)
	if rk > 0: edge_(c, rad * pop, kind, ec.lerp(Color("ffe2a0"), 0.45), 2.2 * maxf(tz, 0.5))
	elif can: edge_(c, rad, kind, Color("a08c62"), 1.4 * maxf(tz, 0.5))
	if can and H.sp > 0: var pu := 0.5 + 0.5 * sin(t * 4.0 + i); edge_(c, rad + (3.5 + 2.0 * pu) * tz, kind, Color(1.0, 0.84, 0.38, 0.35 + 0.55 * pu), 1.9 * maxf(tz, 0.6))
	if node[0] == b and node[1] == i: edge_(c, rad + 7.0 * tz, kind, Color("fff0c8"), 2.2 * tz)
	if ag > 0.42 and ag < 1.1: # it takes
		var f := (ag - 0.42) / 0.68; for q in 2: edge_(c, rad + (26.0 + 16.0 * q) * f * tz, kind, Color(ec.lightened(0.4), 0.9 * (1.0 - f)), 3.0 - 2.0 * f)
		for q in 10: var d := Vector2.from_angle(q * TAU / 10.0 + i); draw_line((c + d * (rad + 34.0 * f * tz)) * u, (c + d * (rad + (34.0 * f + 9.0 * (1.0 - f)) * tz)) * u, Color(1.0, 0.92, 0.72, 1.0 - f), 1.6 * u, true)
	if gone_: var d := Vector2(1, -1).normalized() * rad * 0.9; draw_line((c - d) * u, (c + d) * u, Color("0b0908"), 4.0 * tz * u); draw_line((c - d) * u, (c + d) * u, Color("7a4a3a"), 2.0 * tz * u)
	if e[0] in ["s", "p"] and tz > 0.3: var mx: int = D.RMAX[e[0]]; for q in mx: var p := c + Vector2((q - (mx - 1) * 0.5) * 8.0, 0) * tz + Vector2(0, rad + 9.5 * tz); draw_circle(p * u, 3.7 * tz * u, Color("0b0908")); draw_circle(p * u, 2.5 * tz * u, ec.lerp(Color.WHITE, 0.45) if q < rk else Color("4a4238"))
	if near_ > 0.02 and not gone_ and not small:
		var nc := Color("ffe2a8") if rk > 0 else INK if can else Color("a89e88"); nc.a = near_; var sd := side_(H, b, i, e); var r8 := rad * (1.41 if kind == "d" else 1.0); var low := 27.0 if e[0] in ["s", "p"] else 16.0
		names.append([c + [Vector2(0, r8 + low), Vector2(0, -r8 - 8.0), Vector2(r8 + 8.0, 4.0), Vector2(-r8 - 8.0, 4.0)][sd], P.leaf_n(e) + ("  %d" % rk if lb == 23 and rk > 0 else ""), 12.5 if not tw else 11.0, nc, [1, 1, 0, 2][sd]])
var names: Array = []; var sides := {}; var taken: Array = []; var sides_c := ""
const RADS := {"s": 25.0, "p": 23.0, "k": 29.0, "o": 29.0, "t": 17.0, "c": 14.0, "n": 23.0, "h": 31.0}
func side_(H: Dictionary, b: int, i: int, e: Array) -> int: # under it, over it, or beside it: wherever its name lies on nobody. worked out once
	if sides_c != H.cls: sides_c = H.cls; sides.clear(); taken.clear()
	var k := b * 64 + i; if sides.has(k): return sides[k]
	var c := ta(b, i); var z := 12.5 if e[0] != "t" else 11.0; var wd: float = fb.get_string_size(P.leaf_n(e), HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * 1.1 * u)).x / u + 6.0; var r8: float = RADS[e[0]]; var low := 27.0 if e[0] in ["s", "p"] else 16.0
	var rs := [Rect2(c.x - wd * 0.5, c.y + r8 + low - 13.0, wd, 16), Rect2(c.x - wd * 0.5, c.y - r8 - 20.0, wd, 16), Rect2(c.x + r8 + 5.0, c.y - 8.0, wd, 16), Rect2(c.x - r8 - 5.0 - wd, c.y - 8.0, wd, 16)]; var best := 0; var bc := 1e9
	for q in 4:
		var r: Rect2 = rs[q]; var cost: float = [0.0, 0.7, 0.8, 0.8][q]
		for b2 in (range(b / 24 * 24, b / 24 * 24 + 24) if b < 96 else range(97)):
			for i2 in P.bough(b2): if b2 != b or i2 != i: var p := ta(b2, i2); if absf(p.x - c.x) < 170.0 and absf(p.y - c.y) < 90.0: var rr: float = RADS[P.leaf(H, b2, i2)[0]]; var g := r.grow(rr - 3.0); if g.has_point(p): cost += 2.0
		for o in taken: if r.intersects(o): cost += 1.5
		if cost < bc: bc = cost; best = q
	taken.append(rs[best]); sides[k] = best; return best
func leafcard(H: Dictionary, cr: Rect2) -> void:
	var b: int = node[0]; var i: int = node[1]; var lb := b % 24; var own := P.cls_at(H, b); var e := P.leaf(H, b, i); var rk := P.rank(H, b, i); var ec: Color = D.ECOL[el_of(H, b, i)]; nine("panel", cr, 22); var x := cr.position.x + 16; var mw := cr.size.x - 32; var y := cr.position.y + 34; var bot := cr.end.y - 14
	disc(ic_of(e), Vector2(cr.end.x - 40, y + 6), 21.0, Color(1.12, 1.1, 1.06)); draw_arc(Vector2(cr.end.x - 40, y + 6) * u, 21.0 * u, 0, TAU, 44, ec.lerp(Color("ffe2a0"), 0.4), 1.8 * u, true)
	tx(Vector2(x, y), P.leaf_n(e), 17, GOLD, 0, fs, mw - 50); y += 18; tx(Vector2(x, y), {"s": "Ability,  rank %d of 5" % rk, "p": "Always on,  rank %d of 3" % rk, "k": "Keystone", "t": "Changes %s" % (D.SK[e[1]].n if e[0] == "t" else ""), "c": "Always on", "n": ("The very middle" if b == 96 and i == 28 else "On the inner ring" if b == 96 and i < 12 else "The heart of %s" % D.WHEEL[e[1]][0]) if e[0] == "n" else "", "o": "A bargain. It cuts both ways", "h": "Rank %d,  no limit" % rk}[e[0]] if lb != 3 else "Where two paths meet", 12.5, Color(ec.lightened(0.35)), 0, null, mw - 50); y += 28
	if e[0] == "s":
		var tw := P.twist(H, e[1]); var k: Dictionary = P.skt(e[1], tw); var tr: Dictionary = P.branch(H, b); y = para(Vector2(x, y), k.d if tw == 0 else D.TW[e[1]][tw - 1][2], 13.5, INK, mw) + 6
		var f := func(q: int) -> String: return "%d%% %s damage" % [int(k.m * P.rkm(q) * 100), D.EL[k.el]]
		tx(Vector2(x, y), f.call(maxi(rk, 1)), 13.5, (D.ECOL[k.el] as Color).lightened(0.3)); y += 17; if rk > 0 and rk < 5: tx(Vector2(x, y), "Next rank: %d%%" % int(k.m * P.rkm(rk + 1) * 100), 13, DIM); y += 17
		tx(Vector2(x, y), "Ready again in %.1f seconds" % (k.cd * w.S.cd), 13, INK); y += 17; tx(Vector2(x, y), "12%% stronger with %s %s" % ["an" if wpn(tr).left(1) == "a" else "a", wpn(tr)], 13, Color("90c060") if (tr.w as String).contains(w.S.w) else DIM, 0, null, mw); y += 24
		if tw == 0: y = para(Vector2(x, y), "At rank 3 it splits two ways: %s, or %s." % [D.TW[e[1]][0][0], D.TW[e[1]][1][0]], 13, Color("ffe2a8") if rk >= 3 else DIM, mw)
		else: tx(Vector2(x, y), "You chose %s" % D.TW[e[1]][tw - 1][0], 13, Color("ffe2a8"), 0, null, mw)
	elif e[0] == "p":
		var f := func(q: int) -> String: return (D.AFF[e[2]][0] as String) % str(snappedf(e[3] * q, 0.1)).trim_suffix(".0")
		tx(Vector2(x, y), f.call(maxi(rk, 1)), 14.5, INK, 0, null, mw); y += 19; if rk > 0 and rk < 3: tx(Vector2(x, y), "Next rank: " + f.call(rk + 1), 13, DIM, 0, null, mw)
	elif e[0] == "t":
		var o: Array = D.TW[e[1]][e[2]]; y = para(Vector2(x, y), o[2], 14.5, INK, mw) + 4; var k0: Dictionary = D.SK[e[1]]; var k1: Dictionary = P.skt(e[1], int(e[2]) + 1); var r8 := maxi(3, P.skill_rank(H, e[1])); var rows := [["Damage", "%d%%" % int(k0.m * P.rkm(r8) * 100), "%d%%" % int(k1.m * P.rkm(r8) * 100)], ["Wait", "%.1fs" % (k0.cd * w.S.cd), "%.1fs" % (k1.cd * w.S.cd)]]
		if k0.has("dur"): rows.append(["Lasts", "%.1fs" % k0.dur, "%.1fs" % k1.dur])
		if k0.has("n_") and k0.get("n_", 1) != k1.get("n_", 1): rows.append(["How many", str(P.rkn(k0, r8) + (0 if k0.n_ < 2 else 3 if r8 >= 5 else 1)), str(k1.n_ + (0 if k1.has("fix") or k1.n_ < 2 else 3 if r8 >= 5 else 1))])
		for q in rows: if q[1] != q[2]: tx(Vector2(x, y), q[0], 13, DIM); tx(Vector2(x + mw * 0.60, y), q[1], 13, DIM, 2); arrow_(Vector2(x + mw * 0.70, y - 4.5)); tx(Vector2(x + mw, y), q[2], 13.5, Color("ffe2a8"), 2); y += 18
		y += 6; if rk == 0: para(Vector2(x, y), "The other road is %s. You can only take one." % D.TW[e[1]][1 - int(e[2])][0], 13, DIM, mw)
	elif e[0] == "c":
		tx(Vector2(x, y), (D.AFF[e[2]][0] as String) % str(e[3]).trim_suffix(".0"), 14.5, INK, 0, null, mw); y += 30
		if b == 96 and (i < 12 or i > 28): para(Vector2(x, y), "The middle belongs to nobody. Go through it and you can come out at any hero's start, and learn what they learn." if i < 8 else "A long way round, between the middle and the outer paths.", 13, DIM, mw)
		var wd: String = D.WHEELS[own][lb - 4] if b < 96 else str(P.leaf(H, b, 15 + (i - 12) / 4 * 4)[1]) if i > 11 and i < 28 else ""; if wd != "":
			var wh: Array = D.WHEEL[wd]; tx(Vector2(x, y), "Leads to", 12.5, DIM); y += 19; disc("k_n_" + wd, Vector2(x + 13, y + 1), 13.0, Color(1.1, 1.08, 1.04)); tx(Vector2(x + 32, y + 5), wh[2], 14.5, Color("ffe2a8"), 0, fs, mw - 34); y += 27; para(Vector2(x, y), wh[3], 13, INK, mw)
	elif e[0] == "n":
		y = para(Vector2(x, y), D.WHEEL[e[1]][3], 14.5, INK, mw) + 8
		var twin: bool = H.tree.keys().any(func(q): var a: Array = P.at_key(q); return a[1] == 3 and a[0] % 24 > 3 and a[0] % 24 < 22 and not (a[0] == b) and P.leaf(H, a[0], a[1])[1] == e[1]); if twin: para(Vector2(x, y), "You have one of these. A second gives 8% damage and 4% life.", 13, DIM, mw)
	elif e[0] == "o": para(Vector2(x, y), D.PACT[e[1]][1], 14.5, INK, mw)
	elif e[0] == "h": para(Vector2(x, y), D.HEART[1], 14.5, INK, mw)
	else: y = para(Vector2(x, y), D.KEY[e[1]][1], 14.5, INK, mw) + 6; if lb == 3 and rk == 0: para(Vector2(x, y), "Opens once %s and %s have both reached it." % [D.TREE[own][i].n, D.TREE[own][i + 1].n], 13, DIM, mw)
	var wn := P.why_not(H, b, i); var y2 := bot - 46.0
	if wn != "Mastered":
		if btn(Rect2(x - 4, y2, mw + 8, 44), "Learn" if wn == "" else wn, wn == "", "btng", 16.0 if wn == "" else 13.0): buy(); return
	else: tx(Vector2(x + mw * 0.5, y2 + 27), "Mastered", 14.5, Color("90c060"), 1, fs)
	if rk > 0:
		var st := P.stuck(H, b, i); var c8 := P.back_cost(H); var ok: bool = st == "" and P.d.gold >= c8; y2 -= 38.0
		if btn(Rect2(x - 4, y2, mw + 8, 34), "Take a point back,  %s gold" % D.num(c8) if st == "" else "%s hangs on this" % st, ok, "btn", 13.0): if P.unlearn(H, b, i): P.d.gold -= c8; w.refresh(); w.sfx("sleaf", 4); grew.erase("%d_%d" % [b, i]); if e[1] == "pack": w.pets = w.pets.filter(func(q): return not (q.k == "wolf" and q.mine))
		if e[0] == "s":
			var on: bool = H.bar.has(e[1]); y2 -= 38.0
			if btn(Rect2(x - 4, y2, mw + 8, 34), "Take off the hotbar" if on else "Put on the hotbar" if H.bar.size() < 5 else "All five slots are full", on or H.bar.size() < 5, "btn", 13.0):
				if on: H.bar.erase(e[1])
				else: H.bar.append(e[1])
func arrow_(c: Vector2) -> void: draw_line((c - Vector2(8, 0)) * u, (c + Vector2(5, 0)) * u, DIM, 1.4 * u); draw_colored_polygon(PackedVector2Array([(c + Vector2(9, 0)) * u, (c + Vector2(3, -4)) * u, (c + Vector2(3, 4)) * u]), DIM)
func buy() -> void:
	var b: int = node[0]; var i: int = node[1]; var fresh: bool = P.rank(w.H, b, i) == 0
	if not P.learn(w.H, b, i): return
	w.refresh(); w.sfx("grow" if fresh else "learn", 0 if fresh else -4); var e := P.leaf(w.H, b, i); if e[1] == "pack": w.add_pet("wolf", 3, 1e9, 0.7, true)
	grew["%d_%d" % [b, i]] = t if fresh else t - 0.70
	if OS.has_feature("mobile") and w.opt("shake") > 0.0: Input.vibrate_handheld(24 if fresh else 12)
func s_menu() -> void:
	var r := Rect2(V.x / 2 - 210, 4, 420, V.y - 8); panel(r, "Grimholt"); if close_btn(r): open(""); return
	tx(Vector2(r.get_center().x, r.position.y + 50), "%d frames a second,  lowest %d" % [int(round(m.fps_a)), int(round(m.fps_l))], 12, DIM, 1)
	var y := r.position.y + 62; var x := r.position.x + 34; var o: Dictionary = P.d.opt
	for e in [["Sound", "snd"], ["Music", "mus"], ["Screen shake", "shake"]]:
		tx(Vector2(x, y + 18), e[0], 14, INK, 0, fs); for i in 5: var q := Rect2(x + 150 + i * 40, y, 36, 28); nine("btng" if o[e[1]] >= (i + 1) * 0.2 - 0.01 else "btn", q, 9); if tap(q.grow(2)): o[e[1]] = (i + 1) * 0.2 if absf(o[e[1]] - (i + 1) * 0.2) > 0.01 else i * 0.2; if w.snd: w.snd.levels()
		y += 40
	if btn(Rect2(x, y, 352, 38), "Step in close while attacking:  %s" % ("yes" if w.auto_on else "no")): w.auto_on = not w.auto_on
	y += 40; if btn(Rect2(x, y, 174 if not Store.here() else 114, 36), "Loot filter"): open("filter"); return
	if btn(Rect2(x + (178 if not Store.here() else 118), y, 174 if not Store.here() else 100, 36), "Privacy"): open("privacy"); return
	if Store.here() and btn(Rect2(x + 222, y, 130, 36), "Full game", true, "btng"): open("full"); return
	y += 40; var c := P.respec_cost(w.H); if btn(Rect2(x, y, 352, 38), "Unlearn everything,  %s gold" % D.num(c), P.d.gold >= c and w.H.tree.size() > 0): P.d.gold -= c; P.respec(w.H); w.refresh(); grew.clear(); w.pets.clear(); w.sfx("learn")
	y += 40; if btn(Rect2(x, y, 352, 36), "Return to the hearth", w.L.kind == "dun" or w.me.p.distance_to(w.L.start) > 12): open(""); m.go_area(w.L.area)
	y += 40; if btn(Rect2(x, y, 352, 36), "Save and change hero", true, "btnr"): P.save(); m.to_title()
func choice(y: float, x: float, title_: String, key: String, names: Array, cols: Array = []) -> void:
	tx(Vector2(x, y), title_, 15, GOLD, 0, fs); var cw := (V.x - 2 * x) / names.size()
	for i in names.size():
		var q := Rect2(x + i * cw, y + 8, cw - 6, 42); var on: bool = int(P.d.opt.get(key, 0)) == i; nine("btng" if on else "btn", q, 9, Color.WHITE if on else Color(0.7, 0.7, 0.7)); tx(q.get_center() + Vector2(0, 5), names[i], 13, cols[i] if cols.size() else (INK if on else DIM), 1, fs, cw - 20); if tap(q): P.d.opt[key] = i; w.sfx("tick", -6)
func s_full() -> void: # said once, plainly, and never in the middle of a fight
	var r := frame_("The full game"); if close_btn(r): open("menu"); return
	var c := r.get_center().x; var y := r.position.y + 78.0
	if Store.full() and Store.here():
		tx(Vector2(c, y + 60), "You own the full game. Thank you.", 20, GOLD, 1, fs)
		if btn(Rect2(c - 130, y + 90, 260, 44), "Glow at your feet:  %s" % ("on" if int(P.d.opt.get("glow", 1)) else "off"), true, "btn", 15.0): P.d.opt["glow"] = 1 - int(P.d.opt.get("glow", 1)); w.refresh()
		return
	tx(Vector2(c, y), "Buy it once and keep it", 20, GOLD, 1, fs); y += 40
	for s in ["All six pages of the shared stash, for every hero", "A glow at your feet that your friends can see", "No ads, now or later"]: tx(Vector2(c, y), s, 16, INK, 1); y += 27
	tx(Vector2(c, y + 6), "Everything else is free: every land, every class, every dungeon.", 13.5, DIM, 1); y += 34
	if btn(Rect2(c - 130, y, 260, 52), ("Buy,  %s" % Store.price()) if Store.price() != "" else "Buy", not m.store.busy, "btng", 19.0): sale("buy")
	if btn(Rect2(c - 130, y + 62, 260, 42), "I already bought it", not m.store.busy, "btn", 15.0): sale("restore")
	if m.store.busy: tx(Vector2(c, y + 126), "Asking the App Store...", 13, GOLD, 1)
func sale(op: String) -> void: var s: String = await m.store.ask(op); var t_ := Store.words(s); w.refresh(); if t_ != "": say(t_); w.feed.emit(t_, GOLD)
const PRIVATE := ["Your heroes, items and settings are saved on this iPhone. We never see them.", "Playing with friends goes through Apple's Game Center, straight from phone to phone. They see your hero, its name and level, and what you write or say. Chat and voice are not recorded.", "If you open your party to anyone, use the market or report someone, your hero's name, level, the item for sale or the report is kept in the game's shared iCloud space. A random word stands for you, not your name or your Apple Account.", "There are no ads, no tracking and no analytics.", "You can mute or block anyone from the party screen. Blocked players can never join you again."]
func s_privacy() -> void:
	var r := frame_("Privacy"); if close_btn(r): open("menu"); return
	var y := r.position.y + 62.0; for s in PRIVATE: y = para(Vector2(r.position.x + 40, y), s, 14.5, INK, r.size.x - 84, 1.25) + 13.0
func s_filter() -> void:
	var r := frame_("Loot filter"); if close_btn(r): open(""); return
	var x := r.position.x + 32; var y := r.position.y + 58; choice(y, x, "Items on the ground", "fi", ["Everything", "Magic and better", "Rare and better", "Legendary only"], [D.RCOL[0], D.RCOL[1], D.RCOL[2], D.RCOL[3]]); tx(Vector2(x, y + 66), "Anything you hide is sold on the spot for a little gold.", 11.5, DIM)
	y += 84; choice(y, x, "Gold", "fg", ["Show every pile", "Sweep up the small ones", "Sweep up all of it"]); tx(Vector2(x, y + 66), "Swept gold goes straight in the purse without a sound.", 11.5, DIM)
	y += 84; choice(y, x, "Pick up without tapping", "pa", ["Nothing", "Legendary", "Rare and better", "Everything"]); tx(Vector2(x, y + 66), "Gold and godblood always come to you. Tap an item's name to take it.", 11.5, DIM)
	y += 92; tx(Vector2(x, y), "What you will see", 15, GOLD, 0, fs); var cw_ := (V.x - 2 * x) / 4.0
	for i in 4: # one of each, treated the way you just asked
		var hid: bool = i < int(P.d.opt.get("fi", 0)); var q := Rect2(x + i * cw_, y + 10, cw_ - 6, 26); slate(q, D.RCOL[i], 0.35 if hid else 1.0); tx(q.get_center() + Vector2(0, 5), ["Hide Coat", "Cruel Skull Axe", "Ravenbane", "Gramr"][i] + (",  sold" if hid else ""), 13, Color(D.RCOL[i].r, D.RCOL[i].g, D.RCOL[i].b, 0.45 if hid else 1.0), 1, null, cw_ - 20)
# ------------------------------------------------------------ other people
func people() -> void:
	if ask.size(): # someone wants company
		var q := Rect2(V.x / 2 - 170, 96, 340, 84); nine("panel", q, 20); tx(Vector2(V.x / 2, 128), "%s, level %d, wants you in their party" % [ask.n, int(ask.l)], 13.5, INK, 1, null, 290)
		if btn(Rect2(q.position + Vector2(40, 40), Vector2(126, 34)), "Join", true, "btng"): m.join_code(ask.code); ask = {}; return
		if btn(Rect2(q.position + Vector2(174, 40), Vector2(126, 34)), "Not now"): ask = {}; return
	if trade.size() and trade.st == "asked":
		var q := Rect2(V.x / 2 - 170, 96, 340, 84); nine("panel", q, 20); tx(Vector2(V.x / 2, 128), "%s wants to trade" % trade.n, 13.5, INK, 1)
		if btn(Rect2(q.position + Vector2(40, 40), Vector2(126, 34)), "Trade", true, "btng"): trade.st = "on"; P.d["held"] = trade.mine; tsend(trade.id, {"k": "tr", "s": "yes", "n": w.H.n}); open("trade"); return
		if btn(Rect2(q.position + Vector2(174, 40), Vector2(126, 34)), "Not now"): tsend(trade.id, {"k": "tr", "s": "no"}); trade = {}; return
	if who >= 0 and (not w.others.has(who) or (w.others[who].p as Vector2).distance_to(w.me.p) > 13): who = -1
	if who >= 0 and not w.sh():
		var o: Dictionary = w.others[who]; var s = (World.iso(o.p) - w.camf).clamp(Vector2(120, 120), V - Vector2(260, 160)); var q := Rect2(s + Vector2(34, -96), Vector2(164, 150)); nine("panel", q, 20); tx(Vector2(q.get_center().x, q.position.y + 36), "%s,  level %d" % [o.n, int(o.l)], 14, GOLD, 1, fs, 130)
		if btn(Rect2(q.position + Vector2(22, 48), Vector2(120, 38)), "Trade", trade.is_empty(), "btng", 15.0): ask_trade(who, o.n); who = -1; return
		if btn(Rect2(q.position + Vector2(22, 90), Vector2(120, 38)), "More", true, "btn", 15.0): mate = who; who = -1; open("party"); return
	elif who >= 0:
		var o: Dictionary = w.others[who]; var s = (World.iso(o.p) - w.camf).clamp(Vector2(120, 120), V - Vector2(260, 200)); var q := Rect2(s + Vector2(34, -96), Vector2(172, 196)); nine("panel", q, 20); tx(Vector2(q.get_center().x, q.position.y + 34), o.n, 15, GOLD, 1, fs); tx(Vector2(q.get_center().x, q.position.y + 47), ("Level %d %s" % [int(o.l), D.CLS[o.c].n]) + ("" if str(o.get("g", "")) == "" else "   " + str(o.g)), 10.5, DIM, 1, null, 140); var near_: bool = (o.p as Vector2).distance_to(w.me.p) < 6.0; var x := q.position.x + 24
		if btn(Rect2(x, q.position.y + 54, 124, 36), "Invite", w.sh() and not w.friend(who), "btng"): m.invite_player(who); who = -1; return
		if btn(Rect2(x, q.position.y + 92, 124, 36), "Trade" if near_ else "Too far to trade", w.sh() and near_): ask_trade(who, o.n); who = -1; return
		for i in 6: var b := Rect2(x + (i % 3) * 42, q.position.y + 131 + (i / 3) * 24, 40, 22); nine("btn", b, 9); tx(b.get_center() + Vector2(0, 3.5), EMO[i + 1], 8, INK, 1, null, 36); if tap(b): w.shard.say({"k": "emote", "e": i + 1}); who = -1; return
	if w.combat > 0.0 and not w.sh(): return
	for p in taps: # touch someone to deal with them
		for id in w.others: var o: Dictionary = w.others[id]; if (World.iso(o.p) - w.camf - Vector2(0, 28)).distance_to(p) < 34: who = id; w.sfx("tick", -6); return
	if taps.size(): who = -1
func tsend(k: int, d: Dictionary) -> void: # a friend in the party, or someone met out in the shared world
	if w.sh(): w.shard.to(k, d)
	elif w.net: d["to"] = k; w.net.send(d)
func ask_trade(k: int, n: String) -> void:
	if trade.size() or not w.others.has(k): w.feed.emit("You are already trading", RED); return
	trade = {"id": k, "n": n, "st": "wait", "t": 0.0}; tsend(k, {"k": "tr", "s": "ask", "n": w.H.n}); w.feed.emit("You hold out your open hands to %s" % n, INK)
func trade_msg(f: int, d: Dictionary) -> void:
	match str(d.get("s", "")):
		"ask":
			if trade.is_empty() and w.others.has(f) and not m.hush.has(f):
				trade = {"id": f, "n": w.others[f].n, "st": "asked", "t": 0.0, "mine": [], "gold": 0, "their": [], "tgold": 0, "l1": false, "l2": false, "o1": false, "o2": false}
				w.sfx("page"); if scr != "": w.feed.emit("%s wants to trade" % trade.n, GOLD)
			else: tsend(f, {"k": "tr", "s": "no"})
		"yes": if trade.size() and trade.id == f and trade.st == "wait": trade = {"id": f, "n": trade.n, "st": "on", "t": 0.0, "mine": [], "gold": 0, "their": [], "tgold": 0, "l1": false, "l2": false, "o1": false, "o2": false}; P.d["held"] = trade.mine; open("trade")
		"no": if trade.size() and trade.id == f: trade_end("%s stepped back" % trade.n if trade.st == "on" else "%s would rather not" % trade.n)
		"put": if trade.size() and trade.id == f and trade.st == "on" and not trade.o1:
			trade.their = []; for x in (d.get("i", []) as Array).slice(0, 8): var it := P.clean(x); if it.size(): trade.their.append(it)
			trade.tgold = clampi(int(d.get("g", 0)), 0, 2000000000); trade.l1 = false; trade.l2 = false; w.sfx("take", -6)
		"lock": if trade.size() and trade.id == f: trade.l2 = bool(d.get("v", false)); w.sfx("tick")
		"ok": if trade.size() and trade.id == f and trade.l1 and trade.l2: trade.o2 = true; trade_try()
func trade_gone(id: int) -> void: if trade.size() and trade.id == id: trade_end("%s has left" % trade.n)
func trade_end(why: String) -> void:
	if trade.has("mine"): for it in trade.mine: if not P.put(w.H.bag, it): P.d.stash.append(it)
	trade = {}; P.d["held"] = []; if scr == "trade": open("")
	w.feed.emit(why, GOLD)
func trade_try() -> void: # both hands open: swap
	if not (trade.o1 and trade.o2): return
	P.d.gold += int(trade.tgold) - int(trade.gold); for it in trade.their: it["new"] = 1; if not P.put(w.H.bag, it): P.d.stash.append(it)
	var n: String = trade.n; trade = {}; P.d["held"] = []; P.save(); open(""); w.banner.emit("A fair trade", "with %s" % n, GOLD); w.sfx("sell"); w.sfx("quest", -4)
func put_out() -> void: trade.l1 = false; trade.l2 = false; tsend(trade.id, {"k": "tr", "s": "put", "i": trade.mine, "g": trade.gold})
func s_trade() -> void:
	if trade.is_empty(): open(""); return
	var r := frame_("Trade with %s" % trade.n); if close_btn(r): tsend(trade.id, {"k": "tr", "s": "no"}); trade_end("You step back"); return
	var o := r.position + Vector2(28, 62); tx(o + Vector2(0, -6), "You give", 14, GOLD, 0, fs); grid(Rect2(o.x, o.y, 0, 0), trade.mine, 4, 2, 48, "mine"); tx(o + Vector2(210, -6), "They give", 14, GOLD, 0, fs); grid(Rect2(o.x + 210, o.y, 0, 0), trade.their, 4, 2, 48, "their"); var free: bool = not trade.l1 and not trade.o1
	purse(Vector2(o.x + 8, o.y + 116)); tx(o + Vector2(96, 116), "You add %s" % D.num(trade.gold), 12.5, INK); tx(o + Vector2(210, 116), "They add %s gold" % D.num(trade.tgold), 12.5, INK); var k := 0
	for v in [100, 1000, 10000, 0]:
		if btn(Rect2(o.x + k * 48, o.y + 126, 46, 30), "None" if v == 0 else "+100" if v == 100 else "+%dk" % (v / 1000), free, "btn", 11):
			trade.gold = mini(int(trade.gold) + v, int(P.d.gold)) if v else 0; put_out()
		k += 1
	if btn(Rect2(o.x, o.y + 166, 194, 40), "Locked in" if trade.l1 else "Lock in", not trade.o1, "btng" if trade.l1 else "btn"): trade.l1 = not trade.l1; tsend(trade.id, {"k": "tr", "s": "lock", "v": trade.l1})
	tx(o + Vector2(210, 191), "%s has locked in" % trade.n if trade.l2 else "%s is still deciding" % trade.n, 12.5, Color("90c060") if trade.l2 else DIM, 0, null, 190); var room: bool = w.H.bag.size() + trade.their.size() <= 32
	if btn(Rect2(o.x, o.y + 214, 404, 44), "Waiting for %s" % trade.n if trade.o1 else "Your bag has no room" if not room else "Shake on it", trade.l1 and trade.l2 and not trade.o1 and room, "btng", 16): trade.o1 = true; tsend(trade.id, {"k": "tr", "s": "ok"}); trade_try(); return
	para(o + Vector2(0, 282), "Look twice. Once both of you shake, it is done.", 11.5, DIM, 400)
	var gx := o.x + 424; tx(Vector2(gx, o.y - 6), "Bag", 14, GOLD, 0, fs); grid(Rect2(gx, o.y, 0, 0), w.H.bag, 5, 7, 41, "bag"); if sel is Dictionary:
		var cr := Rect2(gx + 216, o.y - 12, r.end.x - gx - 240, 270); card(cr, sel); var q := Rect2(cr.position.x, cr.end.y + 6, cr.size.x, 38)
		if sel_from == "bag" and btn(q, "Offer", free and trade.mine.size() < 8, "btng"): w.H.bag.erase(sel); trade.mine.append(sel); sel = null; put_out()
		elif sel_from == "mine" and btn(q, "Take back", free): if give(sel): trade.mine.erase(sel); sel = null; put_out()
# ------------------------------------------------------------ front door
func backdrop() -> void:
	for i in 10: box(Rect2(0, i * 11, V.x, 11), Color(0.01, 0.008, 0.006, 0.80 * (1.0 - i / 10.0))); box(Rect2(0, V.y - 110 + i * 11, V.x, 11), Color(0.01, 0.008, 0.006, 0.85 * (i / 10.0)))
func title() -> void:
	backdrop(); var cx := V.x / 2; im("logo", Vector2(cx, 62), minf(1.0, V.x * 0.55 / 420.0)); soft(Rect2(cx - 170, 94, 340, 42), 0.85); tx(Vector2(cx, 118), "The dead do not keep their oaths", 14, Color("b8a888"), 1); var hs: Array = P.d.heroes; var n := hs.size(); var y := V.y - 60
	for i in mini(w.guests.size(), hs.size()):
		var g: Dictionary = w.guests[i]; var c: Vector2 = World.iso(g.p) - w.camf; g.on = int(P.d.cur) == i; g.an = "a" if g.on and fmod(t, 3.2) < 0.5 else "i"; var h: Dictionary = hs[i]; var nr := Rect2(c.x - 34, c.y + 4, 68, 18); var free: bool = g.on or not w.guests.any(func(o): var oc: Vector2 = World.iso(o.p) - w.camf; return o != g and Rect2(oc.x - 17, oc.y - 58, 34, 62).intersects(nr)); if free: tx(c + Vector2(0, 17), h.n, 13.5, GOLD if g.on else Color("a89c84"), 1, fs)
		if g.on: tx(c + Vector2(0, 30), "Level %d %s" % [int(h.l), D.CLS[h.cls].n], 11.5, INK, 1, null, 88.0)
		if tap(Rect2(c - Vector2(46, 74), Vector2(92, 108))): P.d.cur = i; confirm = ""; w.sfx("tick")
	if n == 0 and P.d.has("again"): slate(Rect2(cx - 214, y - 44, 428, 26), GOLD); tx(Vector2(cx, y - 26), "The road was rebuilt, so everyone starts again. Your old heroes are kept on this phone.", 12.5, INK, 1, null, 412)
	if n > 0 and int(P.d.cur) >= 0: if btn(Rect2(cx - 100, y, 200, 50), "Play", true, "btng", 21): m.start_game(); return
	if n < 6 and btn(Rect2(cx + (116 if n else -110), y + 3, 220 if n == 0 else 170, 44), "New hero", true, "btn" if n else "btng", 17): scr = "create"; opened = 0.0; return
	if n > 0 and int(P.d.cur) >= 0 and btn(Rect2(cx - 286, y + 3, 170, 44), "Bury hero" if confirm != "bury" else "Bury %s forever?" % P.cur().n, true, "btnr", 15):
		if confirm == "bury": P.d.stash.append_array((P.cur().bag as Array).filter(func(i): return i.r >= 2)); hs.remove_at(int(P.d.cur)); P.d.cur = hs.size() - 1; confirm = ""; P.settle_all(); P.save(); m.seat()
		else: confirm = "bury"
func create() -> void:
	box(Rect2(Vector2.ZERO, V), Color(0.01, 0.008, 0.006, 0.55)); backdrop(); var cx := V.x / 2; tx(Vector2(cx, 44), "Who comes to the fire?", 26, Color("d8b070"), 1, ft); var i := 0
	for c in D.CLS:
		var on: bool = pick == c; var x := cx + (i - 1.5) * 176; var q := Rect2(x - 82, 62, 164, 236); nine("slotg" if on else "slot", q, 6, Color(1, 1, 1, 0.92) if on else Color(0.72, 0.72, 0.74, 0.88)); var d: Dictionary = D.CLS[c]; var wk: String = d.w[int(t / 3.0) % 2]; var f := fmod(t + i * 0.7, 3.0); var tr_: int = [1, 2, 3][int(t / 1.6) % 3] if on else 2; doll(wk, [tr_, 0, tr_, 0, tr_, 0, -1, -1, -1, -1], [0, 1, 2, 3, 2, 1][int(t * 3.0 + i) % 6], Vector2(x, 226), 1.0, Color(1.12, 1.08, 1.02) if on else Color(0.80, 0.80, 0.86)); tx(Vector2(x, 246), d.n, 18, GOLD if on else DIM, 1, ft); tx(Vector2(x, 262), "%s and %s" % [D.WPN[d.w[0]].n, D.WPN[d.w[1]].n], 11.5, INK if on else DIM, 1); tx(Vector2(x, 280), ", ".join(PackedStringArray(D.TREE[c].map(func(b): return b.n))), 10, DIM, 1, null, 152); i += 1
		if tap(q): pick = c; w.sfx("tick")
	tx(Vector2(cx, 326), D.CLS[pick].d, 14, INK, 1, null, V.x - 60)
	if btn(Rect2(cx - 110, V.y - 78, 220, 50), "Begin", true, "btng", 21): var ns: Array = {"warrior": ["Torvald", "Ingrid", "Bjarke"], "sorcerer": ["Aldis", "Vebjorn", "Runa"], "rogue": ["Skadi", "Loft", "Ketill"], "archer": ["Yrsa", "Halfdan", "Embla"]}[pick]; P.create(pick, ns[P.rng.randi() % 3]); P.save(); m.start_game(); return
	if P.d.heroes.size() > 0 and btn(Rect2(cx - 300, V.y - 74, 160, 42), "Back"): scr = "title"
