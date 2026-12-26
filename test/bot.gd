extends Node
## Test robot. --test=shots|play|perf|net  ; never shipped.
var m; var w; var ui; var t := 0.0; var step := 0; var out := "/tmp/shots/"; var mode := ""; var log_t := 0.0; var path: Array = []; var stuck := 0.0; var lp := Vector2.ZERO; var f0 := 0; var tt := 0.0; var worst := 0.0; var goal := Vector2.ZERO; var ev: Array = []; var lastl := 0; var dun := false; var deaths := 0; var sim := 0.0; var avoid := {}; var prof := [0, 0, 0, 0]
func _ready() -> void:
	w_robot.call_deferred()
	m = get_parent(); w = m.w; ui = m.ui; mode = m.arg.test; P.persist = false; m.bot = true; out = str(m.arg.get("out", out)); DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	P.d = P.fresh(); seed(7); w.R.seed = 7; P.rng.seed = 7
	w.died.connect(func(): deaths += 1)
	if mode == "play": w.quest_step.connect(func(): var qn: Array = w.step_of(w.own_q()); print("%5.1f min  next: %s  (level %d, %d deaths)" % [sim / 60.0, qn[2] if qn.size() else "-", w.H.l, deaths]))
	if mode == "play": m.w.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
func shot(n: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + n + ".png"); print("shot ", n)
func grow(h: Dictionary) -> void: # spend every point the way a person with a plan would: one limb, two, or all three
	var mode8: String = m.arg.get("build", "two"); var b0 := int(m.arg.get("br", "0")); var tw := int(m.arg.get("tw", "0")); var l: Array = []; var o: Array = {"pure": [b0], "far": [b0], "two": [b0, (b0 + 1) % 3 if b0 != 1 else 2], "wide": [b0, (b0 + 1) % 3, (b0 + 2) % 3]}[mode8]
	if mode8 == "far": # out along the right arm and into the next hero's side
		for e in [[2, 0, 3], [2, 1, 1], [2, 6, 1], [2, 7, 3], [2, 8, 1], [2, 14, 1], [18, 0, 1], [18, 1, 1], [18, 3, 1], [30, 3, 1], [30, 1, 1], [30, 0, 1], [24, 4, 1], [24, 3, 3], [24, 12, 1], [24, 5, 1], [24, 2, 1], [24, 1, 1], [24, 0, 3], [24, 10, 1]]: l.append(e)
		o = [b0]; mode8 = "pure"
	var steps := [[0, 3], [10 + tw, 1], [1, 2], [2, 1], [3, 3], [12 + tw, 1], [4, 1], [5, 1], [6, 1], [7, 3], [14 + tw, 1], [8, 1], [9, 1], [1, 3], [2, 3], [0, 5], [3, 5], [4, 3], [6, 3], [7, 5], [8, 3]]
	if mode8 == "pure": for e in steps: l.append([b0, e[0], e[1]])
	else: for e in steps: for b in o: l.append([b, e[0], e[1]])
	var ws: Array = []; for q in 18: if int(D.WAT[q][0]) in o: ws.append(q)
	for e in l.duplicate(): # a wheel now and then, whichever is in reach
		if l.find(e) % 3 == 2 and ws.size(): var q: int = ws.pop_front(); var k := l.find(e); for z in [3, 1, 0]: l.insert(k + 1, [4 + q, z, 1])
	for q in 6: if m.arg.get("pact", "") == D.PACTS[q]: l.push_front([22, q, 1])
	l.append([3, 0, 1]); l.append([3, 1, 1]); for b in 3: for e in steps: l.append([(b0 + b) % 3, e[0], e[1]])
	while h.sp > 0:
		var ok := false; for e in l: if P.rank(h, e[0], e[1]) < e[2] and P.learn(h, e[0], e[1]): ok = true; break
		if not ok: for q in 18: for z in [0, 1, 3, 2]: if not ok and P.rank(h, 4 + q, z) < 1 and P.learn(h, 4 + q, z): ok = true
		if not ok: ok = P.learn(h, 23, 0)
		if not ok: break
func tips_test() -> void: # every power at the tips: alone against the same crowd, then all at once
	set_process(false); await get_tree().create_timer(0.3).timeout; var bad := 0
	for cls in D.CLS:
		P.d.heroes.clear(); P.create(cls, "Tip"); m.start_game(); m.arg["br"] = "0"; w.set_process(false); gear(30); w.H.l = 30; w.robot = true; w.auto_on = true; w.H.open = 4; var ks: Array = [""]
		for b in 3: ks.append(D.TREE[cls][b].x[5][1]); ks.append(D.TREE[cls][b].x[9][1])
		ks.append_array(D.MEET[cls]); ks.append("all"); if m.arg.has("wheels"): ks = [""]; for q in D.WHEELS[cls]: ks.append("n_" + q)
		if m.arg.has("wheels"): for q in D.PACTS: ks.append("o_" + q)
		if m.arg.has("only") and cls != m.arg.only: continue
		var line := ""; var base := 0.0
		for k in ks:
			var tot := 0.0; var took := 0.0
			for rep in 3:
				w.R.seed = 77 + rep; w.H.area = 2; m.go_area(2); for q in 6: w.H.tree.erase("22_%d" % q)
				if k.begins_with("o_"): w.H.tree["22_%d" % D.PACTS.find(k.substr(2))] = 1
				w.refresh(); w.troph = 0; w.shl = 0.0; var at: Vector2 = w.L.hub; for tr in 400: at = Vector2(w.R.randf_range(20, 108), w.R.randf_range(20, 108)); if at.distance_to(w.L.hub) > 24 and w.L.clear(at, 2.0): break
				w.mobs.clear(); w.pets.clear(); w.zones.clear(); w.orbit.clear(); for q in w.L.packs: q.t = 9999.0
				w.me.p = at; w.me.hp = w.S.maxhp; for q in D.KEY: w.S.keys.erase(q)
				for q in D.WHEEL: w.S.keys.erase("n_" + q)
				if k == "all": for q in ks: if q != "" and q != "all": w.S.keys[q] = 1
				elif k != "": w.S.keys[k] = 1
				w.fury = 0.0
				if w.S.keys.has("pack"): w.add_pet("wolf", 3, 1e9, 0.7, true)
				var made := 0; var sum := 0.0; w.R.seed = 991 + rep
				for f in 900:
					if w.mobs.size() < 14 and made < 400: var mb: Object = w.spawn([0, 1, 2, 5][made % 4], at + Vector2.from_angle(made * 2.4) * 5.0, int(m.arg.get("ml", "52"))); if mb: mb.awake = true; mb.set_meta("h0", mb.mhp); made += 1; sum += mb.mhp
					if f % 45 == 20: w.stick = Vector2.from_angle(f * 0.4) * float(f % 90 < 45); if f % 90 == 20: w.roll()
					var h0: float = w.me.hp; if w.fury >= 1.0: w.unleash()
					w.sim(1.0 / 30.0); w.T += 1.0 / 30.0; if f % 6 == 0: w.effects(0.2)
					took += maxf(0.0, h0 - w.me.hp); w.me.hp = maxf(w.me.hp, w.S.maxhp * 0.7) if k != "phoenix" or f != 450 else 1.0
				for q in w.mobs.values(): sum -= maxf(0.0, q.hp)
				tot += sum
			if k == "": base = tot
			line += " %s %d%%%s" % [k if k != "" else "bare", int(100.0 * tot / maxf(base, 1.0)), "/%d" % int(took / w.S.maxhp * 100.0) if k in ["", "holdfast", "rot"] else ""]
		print("TIPS ", cls, line); await get_tree().process_frame
	print("TIPS OK" if bad == 0 else "TIPS BAD"); get_tree().quit()
func climb_test() -> void: # the tree, worked by fingers alone
	set_process(false); await get_tree().create_timer(0.4).timeout; P.create("sorcerer", "Climber"); m.start_game(); w.H.l = 12; w.H.sp = 8; P.d.gold = 9000; w.packs_off = true; await get_tree().create_timer(0.5).timeout; var bad := 0
	var poke := func(p: Vector2) -> void: touch(1, p, true); await get_tree().create_timer(0.06).timeout; touch(1, p, false); await get_tree().create_timer(0.9).timeout
	var say8 := func(n: String, ok: bool) -> void: print("CLIMB ", n, " ", "ok" if ok else "BAD"); set_meta("bad8", int(get_meta("bad8", 0)) + int(not ok))
	ui.open("tree"); await get_tree().create_timer(1.0).timeout; var z0: float = ui.tz
	say8.call("a new hero stands at the foot of the tree", ui.gz > 0.8 and P.why_not(w.H, 23, 0) != "")
	await poke.call(ui.ts(ui.ta(0, 0))); say8.call("a tap picks a place", ui.node == [0, 0])
	var cr := Rect2(ui.V.x - 250 - maxf(8.0, ui.safe), 52, 250, ui.V.y - 60); var learn := Vector2(cr.get_center().x, cr.end.y - 38)
	for k in 3: await poke.call(learn)
	say8.call("learn three ranks", P.rank(w.H, 0, 0) == 3 and w.H.bar.has("lances"))
	await poke.call(ui.ts(ui.ta(0, 10))); await poke.call(learn); say8.call("take a road", P.twist(w.H, "lances") == 1)
	await poke.call(ui.ts(ui.ta(0, 11))); await poke.call(learn); say8.call("the other road is shut", P.rank(w.H, 0, 11) == 0 and P.twist(w.H, "lances") == 1)
	await poke.call(ui.ts(ui.ta(0, 0))); await poke.call(learn - Vector2(0, 45)); say8.call("cannot pull out what holds a road up", P.rank(w.H, 0, 0) == 3)
	await poke.call(ui.ts(ui.ta(0, 10))); var g0: int = P.d.gold; await poke.call(learn - Vector2(0, 45)); say8.call("take a point back", P.rank(w.H, 0, 10) == 0 and P.d.gold < g0)
	var c0: Vector2 = ui.tc; touch(2, Vector2(200, 300), true); await get_tree().process_frame; await get_tree().process_frame
	for i in 12: var e := InputEventScreenDrag.new(); e.index = 2; e.position = Vector2(200 + i * 14, 300 - i * 6) * ui.u; e.relative = Vector2(14, -6) * ui.u; Input.parse_input_event(e); await get_tree().process_frame; await get_tree().process_frame
	touch(2, Vector2(354, 234), false); await get_tree().create_timer(0.5).timeout; say8.call("drag moves the tree", ui.tc.distance_to(c0) > 60.0)
	var zz: float = ui.gz; touch(3, Vector2(200, 200), true); touch(4, Vector2(500, 200), true); await get_tree().process_frame; await get_tree().process_frame
	for i in 12:
		for q in 2: var e := InputEventScreenDrag.new(); e.index = 3 + q; e.position = Vector2(200 + i * 9 if q == 0 else 500 - i * 9, 200) * ui.u; Input.parse_input_event(e)
		await get_tree().process_frame; await get_tree().process_frame
	touch(3, Vector2(299, 200), false); touch(4, Vector2(401, 200), false); await get_tree().create_timer(0.4).timeout; say8.call("two fingers squeeze it smaller", ui.gz < zz * 0.8)
	ui.node = [1, 0]; ui.gz = 1.0; await get_tree().create_timer(0.6).timeout; await poke.call(Vector2(maxf(14.0, ui.safe) + 58, ui.V.y - 28)); say8.call("back to your start", ui.gz < 0.3 and ui.node[0] < 0)
	z0 = ui.tz; await poke.call(ui.ts(ui.ta(1, 3))); say8.call("from far off a tap comes closer first", ui.node[0] < 0 and ui.tz > z0 * 1.5)
	await poke.call(Vector2(ui.V.x - 28 - maxf(0.0, ui.safe - 6.0), 27)); say8.call("close", ui.scr == "")
	w.H.tv = 2; w.H.sp = 0; w.H.tree = {"0_0": 5, "1_3": 2}; w.H.bar = ["lances", "nova"]; P.fix(w.H); say8.call("an old hero gets every point back", int(w.H.sp) == 7 and w.H.tree.is_empty() and w.H.bar.is_empty() and w.H.has("ash"))
	w.H.sp = 40; w.H.tree = {}; w.H.bar = []; for q in [[0, 0], [0, 1], [4, 0], [4, 1], [4, 3]]: P.learn(w.H, q[0], q[1])
	w.refresh(); say8.call("a wheel grows and its heart works", w.S.keys.has("n_" + D.WHEELS.sorcerer[0]) and P.stuck(w.H, 4, 1) != "" and P.stuck(w.H, 0, 1) != "" and P.stuck(w.H, 4, 3) == "")
	var d0: float = w.S.wd; for q in 5: P.learn(w.H, 23, 0)
	w.refresh(); say8.call("the heartwood has no end", P.rank(w.H, 23, 0) == 5 and w.S.wd > d0 and P.why_not(w.H, 23, 0) == "")
	w.H.l = 60; w.H.sp = 0; P.gain_xp(w.H, P.need_of(w.H) + 1.0); say8.call("past sixty every level is a point", int(w.H.sp) == 1 and int(w.H.par) == 1)
	w.H.par = 0; w.H.l = 12; w.H.tree = {}; w.H.bar = []; w.H.sp = 60; m.arg["build"] = "far"; grow(w.H); w.refresh(); var nb: String = P.cls_at(w.H, 24)
	say8.call("grows across into the %s and learns there" % nb, P.rank(w.H, 24, 3) == 3 and P.skill_rank(w.H, D.TREE[nb][0].x[3][1]) == 3 and P.twist(w.H, D.TREE[nb][0].x[3][1]) == 1)
	var h0: Dictionary = w.H.duplicate(true); w.H.tree = {}; w.H.bar = []; w.H.sp = 40; for q in [[0, 0], [0, 0], [0, 0], [0, 1], [0, 1], [0, 1]]: P.learn(w.H, q[0], q[1])
	for q in [[96, 0], [96, 4], [96, 8], [96, 28], [96, 10], [96, 6], [96, 2], [49, 0]]: P.learn(w.H, q[0], q[1])
	w.refresh(); say8.call("straight through the middle to the %s" % P.cls_at(w.H, 48), P.rank(w.H, 49, 0) == 1 and P.stuck(w.H, 96, 28) != "" and P.stuck(w.H, 49, 0) == "" and w.S.keys.has("n_m4"))
	say8.call("the middle has more than one way round", P.learn(w.H, 96, 5) and P.learn(w.H, 96, 9) and P.stuck(w.H, 96, 28) == "")
	say8.call("a ring between two heroes joins both", P.learn(w.H, 96, 12) and P.learn(w.H, 96, 13) and P.learn(w.H, 96, 29) and P.why_not(w.H, 2, 6).begins_with("Opens after") == false and P.beside(2, 6).has([96, 29]) and P.beside(24, 2).has([96, 30]))
	var foe8: World.Mob = w.spawn(0, w.me.p + Vector2(2, 0), 14); var plain8: float = w.tips(foe8, 0, {}); w.S.keys["n_g0"] = 1; var a0: float = w.tips(foe8, 0, {}); foe8.hp = foe8.mhp * 0.5; var a1: float = w.tips(foe8, 0, {}); w.S.keys["n_g3"] = 1; var a2: float = w.tips(foe8, 0, {}); w.S.keys["n_g2"] = 1; w.both_t = w.T + 1.0; var a3: float = w.tips(foe8, 0, {"w": 1})
	say8.call("the rings between heroes do what they say", a0 == plain8 + 40.0 and a1 == plain8 and a2 == plain8 + 25.0 and a3 == plain8 + 65.0); w.mobs.clear()
	w.H.wl = {"t": [11, 0.0], "s": [5, 0.0]}; w.H.tree["96_10"] = 1; w.refresh(); var m2a: float = P.stats(w.H).dmg; w.H.tree.erase("96_10"); w.H.tree["96_10"] = 0; var m2k := ""; for q in 4: if P.leaf(w.H, 96, 8 + q)[1] == "m2": m2k = "96_%d" % (8 + q)
	w.H.tree[m2k] = 0; var d2: float = P.stats(w.H).dmg; w.H.tree[m2k] = 1; say8.call("three milestones, three percent", is_equal_approx(P.stats(w.H).dmg - d2, 3.0)); w.H.wl = {}
	w.H.tree = h0.tree; w.H.bar = h0.bar; w.refresh()
	w.H["trk"] = "main"; w.H.tasks[str(w.L.area)] = {"5": 0}; w.track("main"); say8.call("tracking off, no arrow", w.tat() == Vector2.INF and w.tracked() == ""); w.track("5"); say8.call("a task can be followed", w.tat() != Vector2.INF); w.track("main"); say8.call("and the main quest again", w.tracked() == "main")
	say8.call("the bridge holds up what is beyond it", P.stuck(w.H, 18, 3) != "" and P.stuck(w.H, 24, 5) == "")
	w.packs_off = false; w.H.bar = [D.TREE[nb][0].x[3][1]]; w.me.cds.clear(); w.paused = false; for q in 6: w.spawn(0, w.me.p + Vector2(2, 0.2 * q), 12)
	w.cast(w.H.bar[0]); say8.call("and uses it", w.me.cds.has(w.H.bar[0]))
	print("CLIMB ", "OK" if int(get_meta("bad8", 0)) == 0 else "FAILED"); get_tree().quit()
func ash_test() -> void: # the tree: empty, half grown, whole, and up close
	set_process(false); var c: String = m.arg.get("cls", "sorcerer"); P.create(c, "Brand"); m.start_game(); w.H.found = 9; w.H.cast = 9; w.packs_off = true; gear(int(m.arg.get("lv", "26"))); await get_tree().create_timer(0.6).timeout
	var look := func(n: String, nd: Array, z: float, s: float) -> void: ui.node = nd; if nd[0] >= 0: ui.gz = z; ui.gc_ = ui.ta(nd[0], nd[1]) + Vector2(0, 8)
	var h: Dictionary = w.H; var keep: Dictionary = h.tree.duplicate(); h.tree = {}; h.sp = 1; h.bar = []; ui.open("tree"); await get_tree().create_timer(1.2).timeout; await shot("ash_0")
	h.tree = keep; h.sp = 3; for s in ["harvest"]: pass
	await get_tree().create_timer(0.6).timeout; await shot("ash_1")
	h.sp = 90; for q in [[96, 0], [96, 4], [96, 8], [96, 28], [96, 10], [96, 6], [96, 2], [49, 0], [96, 12], [96, 13], [96, 14], [96, 15], [96, 31]]: P.learn(h, q[0], q[1])
	h.sp = 3; ui.node = [-1, -1]; ui.gz = 0.5; ui.gc_ = ui.FOOT; await get_tree().create_timer(1.6).timeout; await shot("ash_mid")
	for q in [[[96, 8], "m0"], [[96, 28], "m4"], [[96, 15], "g0"], [[96, 13], "gs"], [[0, 0], "s"], [[0, 12], "t"], [[1, 3], "s2"], [[0, 5], "k"], [[3, 0], "m"], [[4, 3], "n"], [[4, 1], "c"], [[22, 0], "o"], [[23, 0], "h"]]: look.call(q[1], q[0], 1.0, 0.8); await get_tree().create_timer(1.1).timeout; await shot("ash_" + q[1])
	h.sp = 60; h.l = 60; m.arg["build"] = "two"; h.tree = {}; h.bar = []; grow(h); w.refresh(); ui.node = [-1, -1]; ui.gz = 0.0; ui.tz = 0.0; await get_tree().create_timer(1.2).timeout; await shot("ash_2")
	h.tree = {}; h.bar = []; h.sp = 70; m.arg["build"] = "far"; grow(h); w.refresh(); ui.node = [-1, -1]; ui.gz = 0.118; ui.gc_ = ui.FOOT; await get_tree().create_timer(1.4).timeout; await shot("ash_far")
	ui.gz = 0.62; ui.gc_ = (ui.ta(18, 3) + ui.ta(30, 3)) * 0.5; await get_tree().create_timer(1.4).timeout; await shot("ash_cross"); print("ASH END"); get_tree().quit()
func gear(l: int) -> void:
	var h := P.cur(); h.l = l; h.sp = l + 1; h.xp = D.need(l) * 0.6
	for k in D.SLOTS: h.eq[k] = P.relic(l) if k == "relic" else P.roll(l, 2 if k != "weapon" else 3, h.cls, k, D.CLS[h.cls].w[int(m.arg.get("wi", "0"))] if k == "weapon" else "")
	grow(h)
	for i in 14: h.bag.append(P.roll(l, [0, 1, 1, 2, 3, 4][i % 6], h.cls if i % 5 else ""))
	P.d.gold = 48210; h.wl = {D.CLS[h.cls].w[0]: [7, 40.0], D.CLS[h.cls].w[1]: [3, 12.0]}; w.refresh(); w.me.hp = w.S.maxhp
func _process(dt: float) -> void:
	t += dt
	match mode:
		"shots": shots()
		"play": play(dt)
		"perf": perf(dt)
		"net": netrun()
		"mmo": mmo()
		"moves": moves()
		"ci": ci()
		"hubs": hubs()
		"zones": zones()
		"clip": clip()
		"pv": preview()
		"nx": next_()
		"dress": dress()
		"ny": nextb_()
		"pk": peek_()
		"wild": wild_test()
		"old": old_test()
		"pq": party_test()
		"deal": deal_test()
		"lord": lord_test()
		"sale": sale_test()
		"taste": taste_test()
		"shelf": shelf_test()
		"work": work_test()
		"rune": rune_test()
		"hole": hole_test()
		"happ": happ_test()
		"hall": hall_test()
		"war": war()
		"reset": reset_test()
		"pages": pages()
		"ash": ash_test()
		"tips": tips_test()
		"climb": climb_test()
		"deep": deep()
		"reach": reach_()
		"duns": duns()
		"col": col()
		"hands": hands()
		"portal": portal_test()
		"loot": loot_test()
func nearest(r: float):
	var b = null; var bd := r
	for id in w.mobs:
		var q: float = w.mobs[id].p.distance_to(w.me.p)
		if q < bd: bd = q; b = w.mobs[id]
	return b
func shots() -> void:
	set_process(false); await get_tree().create_timer(0.5).timeout
	var c: String = m.arg.get("cls", "warrior"); var ar := int(m.arg.get("area", "0"))
	for q in [["Sigrun", "archer", 14], ["Hallvard", "sorcerer", 22], ["Ragna", "rogue", 9], ["Torvald", "warrior", 31]]: P.create(q[1], q[0]); P.cur().l = q[2]
	P.d.cur = 3; m.seat(); await get_tree().create_timer(0.6).timeout; await shot("title0"); P.d.heroes.clear(); P.d.cur = -1; ui.scr = "create"; ui.pick = c; await get_tree().create_timer(0.3).timeout; await shot("create")
	P.create(c, "Torvald"); m.start_game(); w.H.open = 4; gear([6, 14, 24, 34][ar]); if ar: w.H.area = ar; m.go_area(ar)
	await get_tree().create_timer(1.6).timeout; await shot("hub%d" % ar)
	for s in ["bag", "tree", "tasks", "shop", "gamble", "stash", "map", "party", "menu", "filter"]:
		if m.arg.has("noui"): break
		ui.open(s); if s in ["bag", "shop"]: ui.sel = w.H.bag[4]; ui.sel_from = "bag"
		if s == "gamble": ui.won = w.H.bag[3]; ui.won_t = 2.0
		await get_tree().create_timer(0.25).timeout; await shot("ui_" + s)
	ui.open(""); for i in 3: w.H.tasks[str(ar)] = {"0": 7, "1": 12, "3": 1}
	var pk: Array = w.L.packs.filter(func(p): return Vector2(p.x, p.y).distance_to(w.L.hub) > 25); pk.sort_custom(func(a, b): return a.mobs.size() > b.mobs.size()); w.me.p = Vector2(pk[0].x, pk[0].y) + Vector2(-2, 2)
	for i in 14: await get_tree().create_timer(0.22).timeout; await shot("fight%d_%02d" % [ar, i])
	w.fury = 1.0; w.unleash(); await get_tree().create_timer(0.8).timeout; await shot("ult%d" % ar)
	for st in D.QUEST[ar].size(): if D.QUEST[ar][st][0] == "boss": w.H["q"] = st
	w.H["bd"] = 1; w.H.tasks[str(ar)] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999, "5": 9999}; m.go_dungeon(1); await get_tree().create_timer(1.2).timeout; await shot("dun%d_a" % ar)
	var q: Dictionary = w.L.packs[1]; w.me.p = Vector2(q.x - 2, q.y + 1); for i in 5: await get_tree().create_timer(0.25).timeout; await shot("dun%d_b%d" % [ar, i])
	w.me.dash = []; w.zones.clear(); w.me.erase("leap"); w.me.p = w.L.boss_at + Vector2(-3, 3); w.me.hp = w.S.maxhp; w.me.cds.clear(); for i in 9: w.me.hp = w.S.maxhp; await get_tree().create_timer(0.35).timeout; await shot("boss%d_%d" % [ar, i])
	print("DONE"); get_tree().quit()
func netrun() -> void:
	set_process(false); var who: String = m.arg.role; P.create("warrior" if who == "host" else "archer", who.capitalize()); m.start_game(); gear(8); m.start_net()
	if who == "host": m.net.listen(7787, int(m.arg.get("n", "2")))
	else: await get_tree().create_timer(1.0).timeout; m.net.dial("127.0.0.1", 7787, int(m.arg.get("n", "2")))
	var q := 0.0
	while not (m.net and m.net.settled) and q < 20: await get_tree().create_timer(0.2).timeout; q += 0.2
	print("NET ", who, " settled ", m.net != null, " host=", m.net.is_host() if m.net else "?", " party ", w.party())
	await get_tree().create_timer(2.0).timeout; var pk: Dictionary = w.L.packs[8]; w.me.p = Vector2(pk.x, pk.y) + Vector2(-2, 2); w.L.start = w.me.p
	for i in 12:
		await get_tree().create_timer(1.0).timeout; w.me.hp = w.S.maxhp; if i == 3: await shot("net_" + who)
		if i % 4 == 3: var o = w.others.values()[0] if w.others.size() else {}; print("NET %s t%d zone %s mobs %d kills %d loot %d other hp %s at %s an %s tasks %s bytes %d" % [who, i, w.L.def.n, w.mobs.size(), w.kills, w.loot.size(), o.get("hp"), o.get("p"), o.get("an"), w.H.xp, m.net.bytes if m.net else -1])
	if who == "host": w.H.tasks["0"] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}; m.go_dungeon(1)
	await get_tree().create_timer(3.0).timeout; print("NET ", who, " now in ", w.L.def.n, " walls hash ", hash(w.L.walls), " party ", w.party())
	if m.arg.has("handover"): # the leader walks out of the dungeon in the middle of a fight
		var q8: Dictionary = w.L.packs[1]; w.me.p = Vector2(q8.x, q8.y) + Vector2(-1.5, 1.5); w.L.start = w.me.p
		for i in 5: await get_tree().create_timer(0.6).timeout; w.me.hp = w.S.maxhp
		print("NET ", who, " fighting beside ", w.party(), " mobs ", w.mobs.size(), " kills ", w.kills, " leader ", m.net.is_host() if m.net else "-")
		if who == "host": m.party_leave(); print("NET host left")
		else:
			var k0: int = w.kills
			for i in 9: await get_tree().create_timer(0.6).timeout; w.me.hp = w.S.maxhp
			print("NET ", who, " after the leader left: in ", w.L.def.n, " party ", w.party(), " leader ", m.net.is_host() if m.net else "alone", " mobs ", w.mobs.size(), " still mine to fight ", w.mobs.values().filter(func(x): return w.owns(x)).size(), " new kills ", w.kills - k0, " packs left ", w.L.packs.filter(func(x): return x.t <= 0).size())
		get_tree().quit(); return
	if who == "guest": m.party_leave(); print("NET guest left, party ", w.party(), " playing on ", w.L != null)
	await get_tree().create_timer(2.5).timeout; print("NET ", who, " end party ", w.party(), " net ", m.net != null); get_tree().quit()
func mmo() -> void: # --role=0..3 : strangers on one moor
	set_process(false); var r := int(m.arg.role); P.create(["warrior", "archer", "sorcerer", "rogue"][r % 4], ["Alf", "Brand", "Cilla", "Dag"][r % 4]); m.start_game(); gear(6); P.d.gold = 1000 * (r + 1); await get_tree().create_timer(3.0).timeout
	var say := func(x: String): print("MMO ", r, " ", x)
	say.call("in copy %d as %d, sees %d others: %s" % [m.shard.room, m.shard.id, w.others.size(), w.others.values().map(func(o): return o.n)])
	var pk: Dictionary = w.L.packs[8]; w.L.start = Vector2(pk.x, pk.y) + Vector2(-2, 2); w.me.p = w.L.start
	for i in 10: await get_tree().create_timer(1.0).timeout; w.me.hp = w.S.maxhp; if i % 3 == 0: say.call("t%d mobs %d mine %d kills %d ids %s" % [i, w.mobs.size(), w.mobs.values().filter(func(q): return q.own == 0).size(), w.kills, str(w.mobs.keys().slice(0, 3))])
	w.paused = true; w.me.p = w.L.hub + Vector2(1.5 + r * 0.5, 2.0); await get_tree().create_timer(1.5).timeout
	if r == 0:
		var k: int = -1; for id in w.others: if w.others[id].n == "Brand": k = id
		m.invite_player(k); await get_tree().create_timer(4.0).timeout; say.call("party %d friend %s" % [w.party(), w.friend(k)])
		ui.trade = {"id": k, "n": "Brand", "st": "wait", "t": 0.0}; m.shard.to(k, {"k": "tr", "s": "ask", "n": "Alf"}); await get_tree().create_timer(1.5).timeout; var it: Dictionary = w.H.bag[0]; say.call("trade screen %s, gives %s and 300 gold" % [ui.scr, it.n]); w.H.bag.erase(it); ui.trade.mine.append(it); ui.trade.gold = 300; ui.put_out(); await get_tree().create_timer(1.0).timeout
		ui.trade.l1 = true; m.shard.to(k, {"k": "tr", "s": "lock", "v": true}); await get_tree().create_timer(1.5).timeout; ui.trade.o1 = true; m.shard.to(k, {"k": "tr", "s": "ok"}); ui.trade_try(); await get_tree().create_timer(1.5).timeout; say.call("after: gold %d bag %d trade open %s" % [P.d.gold, w.H.bag.size(), ui.trade.size() > 0])
		w.H.tasks["0"] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}; m.go_dungeon(1); await get_tree().create_timer(3.0).timeout; say.call("dungeon %s party %d sees %d" % [w.L.def.n, w.party(), w.others.size()]); m.go_area(0); await get_tree().create_timer(4.0).timeout; say.call("back on %s copy %d, sees %d" % [w.L.def.n, m.shard.room, w.others.size()])
	elif r == 1:
		await get_tree().create_timer(1.0).timeout; say.call("asked: %s" % str(ui.ask)); if ui.ask.size(): m.join_code(ui.ask.code); ui.ask = {}
		await get_tree().create_timer(3.4).timeout; say.call("trade wish: %s" % str(ui.trade.get("st"))); if ui.trade.size(): ui.trade.st = "on"; m.shard.to(ui.trade.id, {"k": "tr", "s": "yes", "n": "Brand"}); ui.open("trade")
		await get_tree().create_timer(2.0).timeout; if ui.trade.size(): say.call("offered %d items, %d gold" % [ui.trade.their.size(), ui.trade.tgold]); ui.trade.l1 = true; m.shard.to(ui.trade.id, {"k": "tr", "s": "lock", "v": true})
		await get_tree().create_timer(1.6).timeout; if ui.trade.size(): ui.trade.o1 = true; m.shard.to(ui.trade.id, {"k": "tr", "s": "ok"}); ui.trade_try()
		await get_tree().create_timer(1.0).timeout; say.call("after: gold %d bag %d" % [P.d.gold, w.H.bag.size()]); await get_tree().create_timer(3.0).timeout; say.call("followed into %s, party %d" % [w.L.def.n, w.party()]); await get_tree().create_timer(5.0).timeout; say.call("and back on %s copy %d sees %d" % [w.L.def.n, m.shard.room, w.others.size()])
	else: await get_tree().create_timer(12.0).timeout; say.call("still here with %d others, sent %d KB" % [w.others.size(), m.shard.bytes / 1024])
	get_tree().quit()
func zones() -> void:
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; ui.visible = false; w.auto_on = false
	for a in 4:
		w.H.area = a; m.go_area(a); await get_tree().create_timer(0.2).timeout; for k in w.L.packs: k.t = 999.0
		for z in 3:
			var best := Vector2.ZERO; var bs := -1.0
			for tr in 900: var q := Vector2(w.R.randf_range(16, 112), w.R.randf_range(16, 112)); if w.L.zone_at(q) == z and w.L.clear(q, 0.6) and q.distance_to(w.L.hub) > 20:
				var sc := 0.0
				for p in w.L.props: var dd: float = Vector2(p[0], p[1]).distance_to(q); if dd < 9 and dd > 1.5: sc += 1.0
				for o in w.L.objs: if Vector2(o.x, o.y).distance_to(q) < 6: sc += 3.0
				if sc > bs and sc < 26: bs = sc; best = q
			w.mobs.clear(); w.me.p = best; w.camf = World.iso(best) - w.vs / 2; w.skya.a = 0.0; await get_tree().create_timer(0.5).timeout; await shot("z%d%d" % [a, z])
	get_tree().quit()
func hubs() -> void:
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; ui.visible = m.arg.has("ui")
	for a in 4: w.H.area = a; m.go_area(a); await get_tree().create_timer(1.0).timeout; ui.bans.clear(); await shot("camp%d" % a)
	get_tree().quit()
func ci() -> void: # every class, every screen, every ability, a dungeon and its boss. Prints CI OK at the end
	set_process(false); await get_tree().create_timer(0.3).timeout; var n := 0
	for cls in D.CLS:
		P.create(cls, "Check"); m.start_game(); gear(12); w.H.open = 4; await get_tree().create_timer(0.2).timeout
		for s in ["bag", "tree", "tasks", "shop", "gamble", "stash", "map", "party", "menu", "filter", "carve", ""]:
			ui.open(s)
			if s in ["bag", "shop", "stash"]: ui.sel = w.H.bag[2]; ui.sel_from = "bag"
			ui.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame
		w.H.tasks["0"] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}; m.go_dungeon(1); await get_tree().create_timer(0.2).timeout; w.me.p = w.L.boss_at + Vector2(-2, 2)
		for br in 3:
			for x in D.TREE[cls][br].x:
				if x[0] == "s": for tw in 3: w.me.hp = w.S.maxhp; w.cast_at(x[1], [5, 3, 5][tw], w.me.p, w.me.p + Vector2(1.5, -1), 0.4, -1, true, tw); n += 1; await get_tree().create_timer(0.10).timeout
		w.fury = 1.0; w.unleash()
		for k in 90:
			w.me.hp = w.S.maxhp; w.sim(1.0 / 30.0); w.effects(1.0 / 30.0)
			if k % 10 == 0: await get_tree().process_frame
		for a in 4: # every country, every barrow, and the thing at the bottom of it
			w.H.area = a; w.H.open = 4; m.go_area(a); await get_tree().process_frame; w.H.tasks[str(a)] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}
			for which in ([1, 2] if D.AREAS[a].has("dun2") else [1]):
				w.H["bd%d_0" % a] = 1; w.H.l = 40; w.refresh(); m.go_dungeon(which); await get_tree().process_frame; var nm: String = w.L.def.n; w.me.p = w.L.boss_at + Vector2(-1.5, 1.5); w.me.dash = []; w.me.erase("leap")
				for k in 60: w.me.hp = w.S.maxhp; w.sim(1.0 / 30.0); w.effects(1.0 / 30.0)
				await get_tree().process_frame; if cls == "warrior": print("CI boss in ", nm, ": ", w.bosses_alive.size(), " alive, reachable ", w.L.clear(w.L.boss_at, 0.4))
				if w.L.kind != "dun" or (w.bosses_alive.is_empty() and int(w.H.get("bk", 0)) == 0 and w.loot.is_empty()): print("CI BAD no boss in ", nm)
				m.go_area(a); await get_tree().process_frame
		m.go_area(0); await get_tree().create_timer(0.1).timeout; m.to_title(); await get_tree().process_frame
	print("CI OK ", n, " abilities"); get_tree().quit()
func moves() -> void: # film every blow: --only=harvest,skull  or all
	set_process(false); await get_tree().create_timer(0.3).timeout; var only: Array = str(m.arg.get("only", "")).split(",", false); ui.visible = false
	var l: Array = []; for cls in D.CLS: for br in 3: for x in D.TREE[cls][br].x: if x[0] == "s": l.append([cls, x[1], D.TREE[cls][br].w.left(1), D.TREE[cls][br].el])
	for cls in D.CLS: for wk in D.CLS[cls].w: l.append([cls, "w_" + wk, wk, 0])
	for cls in D.CLS: l.append([cls, "ult_" + cls, D.CLS[cls].w[0], 0])
	for q in l:
		if only.size() and not only.has(q[1]): continue
		P.d.heroes.clear(); P.create(q[0], "Film"); m.start_game(); var h := P.cur(); h.l = 12; h.eq["weapon"] = P.roll(12, 2, q[0], "weapon", q[2]); h.bar = []; w.refresh(); w.H.area = 0
		for k in w.L.packs: k.t = 9999.0
		w.mobs.clear(); w.streak = 0; var at: Vector2 = w.L.hub + Vector2(0, 0)
		for tr in 400: at = Vector2(w.R.randf_range(20, 108), w.R.randf_range(20, 108)); if at.distance_to(w.L.hub) > 24 and range(24).all(func(i): return w.L.clear(at + Vector2.from_angle(i * 0.262) * (1.0 + (i % 4) * 1.4), 0.5)): break
		w.me.p = at; w.camf = World.iso(at) - w.vs / 2; w.me.dir = 1; w.stick = Vector2.ZERO; w.auto_on = false; w.paused = false; await get_tree().create_timer(0.15).timeout
		var far: float = 3.2 if q[2] in ["s", "a", "d", "c"] else 4.4
		for i in 14: var p: Vector2 = at + Vector2(far * 0.62, -far * 0.30) + Vector2.from_angle(i * 2.4) * 0.52 * sqrt(i); var mb: Object = w.spawn([0, 0, 1, 2, 0, 1][i % 6], p, 12); mb.awake = true; mb.mhp *= 0.62; mb.hp = mb.mhp; mb.cd = 99.0; mb.born = -9.0
		await get_tree().create_timer(0.1).timeout; w.me.hp = w.S.maxhp * 5; w.me.inv = 99.0; var tg: Vector2 = at + Vector2(far * 0.62, -far * 0.30); var tw := Time.get_ticks_msec(); w.me.cd = 99.0
		if q[1].begins_with("w_"): w.swing(tg, 0.4); w.later.append([0.17, func(): var t2 = w.target(9.0); w.basic(t2)])
		elif q[1].begins_with("ult_"): w.fury = 1.0; w.unleash()
		else: w.swing(tg, 0.34); w.cast_at(q[1], 3, w.me.p, tg, 1.0, -1, true, int(m.arg.get("tw", "0")))
		var im: Array = []; var n := 8 if not q[1].begins_with("ult_") else 10; var step_: float = {"w": 0.06, "z": 0.3}.get("w" if q[1].begins_with("w_") else "z" if D.SK.has(q[1]) and D.SK[q[1]].a in ["zone", "whirl", "orbit", "summon"] else "", 0.11 if n == 8 else 0.24)
		for i in n:
			var goal_t: float = (i + 1) * step_; var acc := 0.0
			while acc < step_: await get_tree().process_frame; acc += minf(get_process_delta_time(), 0.05)
			await RenderingServer.frame_post_draw; var g := get_viewport().get_texture().get_image(); var c := Vector2i(g.get_width() / 2, g.get_height() / 2); im.append(g.get_region(Rect2i(c.x - 340, c.y - 330, 900, 580)))
		var o := Image.create(900 * (n / 2), 1160, false, im[0].get_format()); for i in n: o.blit_rect(im[i], Rect2i(0, 0, 900, 580), Vector2i((i % (n / 2)) * 900, (i / (n / 2)) * 580))
		o.save_png(out + "mv_" + q[1] + ("_" + m.arg.tw if m.arg.has("tw") else "") + ".png"); print("MOVE ", q[1], " left ", w.mobs.size(), " kills ", w.kills)
	get_tree().quit()
func perf(dt: float) -> void:
	if step == 0: step = 1; P.create(m.arg.get("cls", "sorcerer"), "Bot"); m.start_game(); gear(20); w.H.eq.weapon.l = 20; t = 0.0
	if step == 1 and t > 1.0: step = 2; w.me.p = w.L.spot(); var o: Vector2 = w.me.p; w.L.packs.clear(); for i in 70: var q := o + Vector2.from_angle(i) * (2.0 + i * 0.1); if w.L.clear(q, 0.4): var b = w.spawn(i % 8, q, 30); b.awake = true; b.mhp *= 30; b.hp = b.mhp
	if step == 2 and t > 2.0:
		w.me.hp = w.S.maxhp; f0 += 1; var a := Time.get_ticks_usec(); w.sim(0.016); tt += Time.get_ticks_usec() - a; worst = maxf(worst, Time.get_ticks_usec() - a)
		if t > 8.0: print("PERF sim avg %.2f ms worst %.2f, frame %.1f ms, mobs %d fx %d parts %d" % [tt / f0 / 1000.0, worst / 1000.0, 6000.0 / f0, w.mobs.size(), w.fxs.size(), w.pp.size()]); get_tree().quit()
# ------------------------------------------------ plays the real rules, many times faster
func play(_dt: float) -> void:
	if step == 0:
		step = 1; P.create(m.arg.get("cls", "warrior"), "Bot"); m.start_game(); w.set_process(false); w.auto_on = true; w.tell_ = true
		if m.arg.has("twink"): # a stash of the best there is, saved up for this hero
			for k in D.SLOTS: w.H.eq[k] = P.relic(int(m.arg.twink)) if k == "relic" else P.roll(int(m.arg.twink), 3, w.H.cls, k, D.CLS[w.H.cls].w[0] if k == "weapon" else "")
			w.refresh()
	for k in 40: tick(1.0 / 30.0); if step == 9: return
func tick(dt: float) -> void:
	sim += dt; w.T += dt; w.stop = 0.0; w.slowmo = 0.0; w.fxs.clear(); var a0 := Time.get_ticks_usec(); w.sim(dt); prof[0] += Time.get_ticks_usec() - a0; prof[3] += 1; if prof[3] == 3000: print("PROF sim %.2f eff %.2f brain %.2f per tick; mobs %d" % [prof[0] / 3e6, prof[1] / 3e6, prof[2] / 3e6, w.mobs.size()])
	if int(sim * 4) != int((sim - dt) * 4): var a1 := Time.get_ticks_usec(); w.effects(0.25); var a2 := Time.get_ticks_usec(); brain(); stall(); prof[1] += a2 - a1; prof[2] += Time.get_ticks_usec() - a2
	if int(w.H.l) != lastl: lastl = int(w.H.l); print("%5.1f min  level %d  area %d%s  gold %d  dps %d  hp %d  deaths %d  %s  hits/draugr %.1f  drops %s runes %d" % [sim / 60.0, lastl, w.L.area, " dungeon" if w.L.kind == "dun" else "", P.d.gold, P.dps(w.H), w.S.maxhp, deaths, w.S.w + str(w.S.ml), D.hp_at(w.H.l) * 1.25 / (w.S.wd * D.WPN[w.S.w].m), w.fell_, P.d.cur_.reduce(func(a_, b_): return a_ + b_, 0)])
	if sim > float(m.arg.get("min", "240")) * 60.0: fin("time up")
	if int(sim / 300.0) != int((sim - dt) / 300.0): var fo = nearest(12.0); print("   q %s short %d" % [str(w.quest()).left(60), w.short()]); print("   at %.0f  %s %s  goal %s  kills %d  mobs %d  bosses %d  foe %s  tasks %d  hugs %d" % [sim / 60.0, w.L.def.n, str(w.me.p.round()), str(goal.round()), int(w.H.kills), w.mobs.size(), w.bosses_alive.size(), "none" if fo == null else "%d %s hp %.0f/%.0f ward %.1f d %.1f sees %s" % [fo.t, fo.nm, fo.hp, fo.mhp, fo.ward, fo.p.distance_to(w.me.p), str(w.sees(w.me.p, fo.p))], ui.done_n(w.L.area), hugs])
var holl := 0; var seen_a := -1; var dressed := 0.0; var lk := 0; var ls := 0.0; var hugs := 0
func stall() -> void:
	if w.kills != lk: lk = w.kills; ls = sim; return
	if sim - ls > 25.0:
		ls = sim; avoid[goal] = 60.0; var g: Vector2 = goal if goal != Vector2.ZERO and goal.distance_to(w.me.p) < 30 else w.me.p # the robot is hugging a wall: lift it over
		for k in 60: var q: Vector2 = g + Vector2.from_angle(w.R.randf() * TAU) * w.R.randf_range(0.5, 5.0); if w.L.clear(q, 0.4): w.me.p = q; break
		goal = Vector2.ZERO; path = []; hugs += 1
func fin(s: String) -> void: print("HUGS ", hugs); print("END %s at %.0f min, level %d, area %d, kills %d, deaths %d, gold %d" % [s, sim / 60.0, w.H.l, w.H.area, w.H.kills, deaths, P.d.gold]); step = 9; get_tree().quit()
func brain() -> void:
	var H: Dictionary = w.H; var a := int(H.area)
	grow(H)
	if sim - dressed > 25.0:
		dressed = sim; if fmod(sim, 180.0) < 25.0: # a person with gold in his pocket visits the old woman
			for t_ in 6:
				var l_: int = maxi(int(H.l), 1); var c_ := int((60 + l_ * 26) * pow(1.055, l_) * 1.7); if P.d.gold < c_ * 1.3: break
				P.d.gold -= c_; var g_: Dictionary = w.owed(l_ + w.R.randi_range(0, 2), 1); P.put(H.bag, g_)
		best()
	if H.bag.size() > 12:
		best(); for it in H.bag.duplicate(): if it.r <= 2: P.d.gold += P.price(it); H.bag.erase(it)
		if H.bag.size() > 12: H.bag = H.bag.slice(0, 4)
	w.refresh(); if w.me.hp <= 0: w.stick = Vector2.ZERO; return
	if w.me.hp < w.S.maxhp * 0.45: w.drink()
	if w.fury >= 1.0 and w.mobs.size() > 3: w.unleash()
	for z in w.zones: if z.has("foe") and z.p.distance_to(w.me.p) < z.r + 0.15: w.stick = World.iso((w.me.p - z.p).normalized() + Vector2(0.01, 0)).normalized(); break # nobody stands in a fire
	for e in w.teles: if w.in_tele(e, w.me.p, 0.3) and e.dur - e.t < 0.35 and e.v > 0: var out_: Vector2 = (w.me.p - e.p).normalized() if e.sh == 0 else Vector2.from_angle(e.a).orthogonal() * (-1.0 if (w.me.p - e.p).cross(Vector2.from_angle(e.a)) < 0.0 else 1.0); w.stick = World.iso(out_ + Vector2(0.01, 0)).normalized(); w.roll(); break
	if not H.tasks.has(str(a)): H.tasks[str(a)] = {}
	var tk: Dictionary = H.tasks[str(a)]; var act := 0; for k in tk: if tk[k] < D.TASKS[a][int(k)][2]: act += 1
	for i in (8 if not m.arg.has("notasks") else 0): if act < 3 and not tk.has(str(i)): tk[str(i)] = 0; act += 1
	var bd: bool = H.has("bd%d_%d" % [a, int(H.tier)])
	if w.L.kind == "dun":
		if w.L.objs.any(func(o): return o.k == "exit") and w.bosses_alive.is_empty() and (w.L.has_meta("quiet") or w.L.theme >= 0 and w.L.packs.all(func(c): return not c.has("keeper") or c.has("paid"))): dun = false; m.go_area(w.L.area, true); return
		goal = w.L.boss_at
	else:
		var qs: Array = w.quest()
		if qs.is_empty() or qs[0] == "end": fin("beat the game"); return
		if a != seen_a: seen_a = a; print("%5.1f min  on to %s at level %d" % [sim / 60.0, D.AREAS[a].n, H.l])
		if qs[0] == "talk": holl = 0; w.qdone("talk"); return
		if qs[0] == "go": m.go_area(int(qs[1])); return
		if w.L.area != a: m.go_area(a); return
		if qs[0] == "boss" and H.l >= D.AREAS[a].dun.lv - 1: print("%5.1f min  to the boss of %s at level %d after %d hidden dungeons" % [sim / 60.0, D.AREAS[a].n, H.l, holl]); holl = 0; m.go_dungeon(1); return
		if m.arg.has("rush") and qs[0] == "boss" and holl < 900: holl = 900; print("%5.1f min  straight to the boss of %s at level %d of %d" % [sim / 60.0, D.AREAS[a].n, H.l, D.AREAS[a].dun.lv])
		if m.arg.has("rush") and qs[0] in ["boss", "boss2"]: holl = 0 if qs[0] == "boss2" else holl; m.go_dungeon(1 if qs[0] == "boss" else 2); return
		if qs[0] == "boss2" and w.short() == 0: m.go_dungeon(2); return
		var qa: Vector2 = w.tat() if w.short() > 0 else w.qat()
		if (qs[0] != "boss" or w.short() > 0) and qa != Vector2.INF:
			if qa.distance_to(w.me.p) < 2.2 and w.happ.is_empty():
				for o in w.L.objs:
					if o.has("gone") or Vector2(o.x, o.y).distance_to(w.me.p) > 2.4: continue
					if o.k == "ev" and qs[0] == "event" and int(o.e) == int(qs[1]): w.ev("happen", {"i": w.L.objs.find(o)}); break
					if o.k == "door" and (qs[0] == "hollow" or w.short() > 0) and o.has("hn"): holl += 1; m.go_dungeon(int(o.to)); return
			if w.happ.size(): goal = w.happ.p
			elif not avoid.has(qa): goal = qa
	var foe = nearest(8.0)
	if foe and (w.sees(w.me.p, foe.p) or foe.p.distance_to(w.me.p) < 2):
		var d: float = foe.p.distance_to(w.me.p); var r: float = D.WPN[w.S.w].r
		for o in w.L.objs: if o.k == "rune" and not o.has("gone") and Vector2(o.x, o.y).distance_to(w.me.p) < 1.7: w.quest_rune(o)
		if r > 3 and d < 3.2: w.stick = World.iso((w.me.p - foe.p).normalized()).normalized()
		elif d > r * 0.8: w.stick = World.iso((foe.p - w.me.p).normalized()).normalized()
		else: w.stick = Vector2.ZERO
		return
	if w.L.kind == "over" and (goal == Vector2.ZERO or avoid.has(goal) or goal.distance_to(w.me.p) < 1.2): pick()
	walk()
func pick() -> void:
	if goal != Vector2.ZERO and goal.distance_to(w.me.p) > 2.0 and not avoid.has(goal): return
	var want: float = clampf((w.H.l - w.L.def.lv[0]) / float(w.L.def.lv[1] - w.L.def.lv[0]), 0.0, 1.0); var b := 1e9
	for p in w.L.packs: if p.t <= 0.0: var q := Vector2(p.x, p.y); var c: float = q.distance_to(w.me.p) + absf(w.L.prog(q) - want) * 90.0 + avoid.get(q, 0.0); if c < b and q.distance_to(w.me.p) > 2: b = c; goal = q
	for o in w.L.objs:
		if o.k in ["rune", "chest"] and not o.has("gone") and not o.has("open"):
			var q := Vector2(o.x, o.y)
			if q.distance_to(w.me.p) < 1.7 and o.k == "rune":
				w.quest_rune(o)
			elif q.distance_to(w.me.p) < 14 and avoid.get(q, 0) < 1:
				goal = q
	path = []
func walk() -> void:
	if path.is_empty() or w.me.p.distance_to(path[-1]) > 60 or (path[-1] as Vector2).distance_to(goal) > 2.5: path = route(w.me.p, goal)
	if path.is_empty(): avoid[goal] = 500.0; goal = Vector2.ZERO; return
	while path.size() > 1 and w.me.p.distance_to(path[0]) < 0.9: path.pop_front()
	w.stick = World.iso((path[0] - w.me.p).normalized()).normalized()
	if w.me.p.distance_to(lp) < 0.15:
		stuck += 0.25
		if stuck > 1.5:
			w.roll()
			path = []
			stuck = 0
			if randf() < 0.3:
				avoid[goal] = 500.0
				goal = Vector2.ZERO
	else:
		stuck = 0
	lp = w.me.p
func route(a: Vector2, b: Vector2) -> Array:
	var W: int = w.L.W; var from := {}; var q := [int(b.y) * W + int(b.x)]; from[q[0]] = -1; var g := int(a.y) * W + int(a.x); var h := 0
	while h < q.size():
		var i: int = q[h]; h += 1; if i == g: break
		for o in [1, -1, W, -W]: var j: int = i + o; if j >= 0 and j < w.L.solid.size() and not from.has(j) and (w.L.solid[j] == 0 or j == g) and not w.L.fenced(Vector2(i % W + 0.5, i / W + 0.5), Vector2(j % W + 0.5, j / W + 0.5)): from[j] = i; q.append(j)
	if not from.has(g): return []
	var r: Array = []; var c := g; while c != -1: r.append(Vector2(c % W + 0.5, c / W + 0.5)); c = from[c]
	return r

func w_robot() -> void: w.robot = true

# ------------------------------------------------ real fingers on the real buttons
func touch(i: int, p: Vector2, on: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = p * ui.u; e.pressed = on; Input.parse_input_event(e)
func loot_test() -> void: # what lies on the ground, in peace and in a fight
	set_process(false); await get_tree().create_timer(0.4).timeout; P.create("rogue", "Picker"); m.start_game(); w.H.open = 4; gear(14); w.H.found = 9; var bad := 0
	for a in [1, 2, 3]:
		w.H.area = a; m.go_area(a); await get_tree().create_timer(0.5).timeout; w.robot = false; ui.open(""); var pk: Dictionary = w.L.packs.filter(func(q): return Vector2(q.x, q.y).distance_to(w.L.hub) > 25)[2]; w.jump_to(m.near_open(w.L, Vector2(pk.x, pk.y) + Vector2(3, 3))); w.me.inv = 99.0
		for i in 13: var it: Dictionary = P.roll(14 + a * 6, [0, 1, 2, 3, 1, 2, 0, 4, 2, 1, 2, 1, 3][i], "rogue"); w.drop(it, w.me.p + Vector2.from_angle(i * 2.4) * (0.6 + i * 0.32))
		var t0: float = w.T; while w.T - t0 < 1.6: await get_tree().process_frame
		for q in 2:
			for o in w.loot: o.erase("lb")
			w.combat = 5.0 if q == 0 else 0.0
			if q == 1: w.mobs.clear(); for k in w.L.packs: k.t = 1e9
			w.me.inv = 0.4; await get_tree().process_frame; await get_tree().process_frame; w.combat = 5.0 if q == 0 else 0.0; for o in w.loot: o.erase("lb")
			await get_tree().process_frame; await get_tree().process_frame; var l: Array = w.loot.filter(func(o): return o.has("lb")).map(func(o): return o.lb); var cross := 0; for i in l.size(): for j in i: if (l[i] as Rect2).intersects(l[j]): cross += 1
			var hud_ := 0; for b in l: for h in [Rect2(ui.mid() - 170, ui.V.y - 100, 340, 100), Rect2(ui.V.x - 236 - ui.safe, ui.V.y - 225, 236, 225), Rect2(ui.V.x - 230 - ui.safe, 0, 230, 140)]: if (b as Rect2).intersects(h): hud_ += 1
			print("LOOT land %d %s: %d names for %d things, crossing %d, over the controls %d" % [a, "fight" if q == 0 else "peace", l.size(), w.loot.size(), cross, hud_]); if cross + hud_ > 0 or l.size() > (6 if q == 0 else 14): bad += 1
			await shot("loot%d_%d" % [a, q])
		if a == 1: # the thing itself can be tapped, name or no name
			var plain: Array = w.loot.filter(func(o): return o.it.size() and not o.has("lb") and (World.iso(o.p) - w.camf).distance_to(ui.V / 2) < 150.0); w.H.bag.clear(); var un: Dictionary = plain[0] if plain.size() else w.loot[0]; var tp: Vector2 = World.iso(un.p) - w.camf - Vector2(0, 8); touch(6, tp, true); await get_tree().process_frame; await get_tree().process_frame; touch(6, tp, false); await get_tree().create_timer(1.6).timeout
			var got: bool = w.H.bag.size() == 1; # the thing, or the one whose name lay over it if not got: print("  why: want ", un.get("want"), " fly ", un.get("fly"), " still there ", w.loot.has(un), " hp ", w.me.hp, " scr ", ui.scr, " bag ", w.H.bag.size(), " at ", tp, " hot ", ui.hot2, " land ", un.get("land"), " near ", w.near, " others asked ", w.loot.filter(func(o): return o.get("want", false)).size(), " moved ", (World.iso(un.p) - w.camf - Vector2(0, 8)).distance_to(tp))
			print("LOOT tapping the thing itself picks it up: ", got, "  (had a name: ", un.has("lb"), ")"); if not got: bad += 1
	print("LOOT ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()
func portal_test() -> void:
	var bad := 0; var ok := func(n: String, v: bool) -> void: print("PORTAL ", "ok  " if v else "BAD ", n); if not v: set_meta("bad", int(get_meta("bad", 0)) + 1)
	var wait := func(s: float) -> void: var t0: float = w.T; while w.T - t0 < s: await get_tree().process_frame
	set_process(false); await get_tree().create_timer(0.4).timeout; P.create("warrior", "Walker"); m.start_game(); w.H.open = 4; gear(9); m.go_area(0); await get_tree().create_timer(0.6).timeout; w.robot = false; ui.open("")
	w.portal(); await wait.call(0.2); ok.call("does nothing inside the camp", w.port_t < 0.0 and w.port_left() == 0)
	var far: Vector2 = w.L.door_at + Vector2(3, 3); w.jump_to(far); w.me.inv = 99.0; await wait.call(0.5); w.portal(); await wait.call(0.5); await shot("portal_open")
	while w.port_t >= 0.0: await get_tree().process_frame
	await wait.call(0.2); ok.call("country: home in the camp", w.in_camp()); ok.call("country: five minutes to wait", w.port_left() == 0); ok.call("country: a way back stands there", w.L.objs.any(func(o): return o.k == "back")); await wait.call(0.5); await shot("portal_camp")
	w.portal(); await wait.call(0.2); ok.call("not again before its time", w.port_t < 0.0)
	w.go_back(); await wait.call(0.3); ok.call("country: back where you stood", w.me.p.distance_to(far) < 0.6 and not w.L.objs.any(func(o): return o.k == "back")); await shot("portal_back")
	P.save(); w.H["pt"] = int(Time.get_unix_time_from_system()) + 99999; ok.call("a wrong clock never means more than five minutes", w.port_left() == 0)
	w.H.erase("pt"); m.load_zone({"k": "z", "kind": "dun", "area": 0, "which": 1, "seed": 77, "tier": 0}); await wait.call(0.4); w.me.inv = 99.0
	var lv = w.L; var k: Dictionary = lv.packs[0]; w.jump_to(m.near_open(lv, Vector2(k.x, k.y))); w.me.inv = 99.0; await wait.call(0.6); var here: Vector2 = w.me.p
	var mine: Array = w.mobs.values().filter(func(q): return q.pack == k); var n0: int = mine.size(); if n0 > 1: w.strike(mine[0], 99999.0, 0, w.me.p, {})
	await wait.call(0.2); var left: int = w.mobs.values().filter(func(q): return q.pack == k).size(); w.drop(P.roll(9, 3, "warrior"), here); await wait.call(0.6); var lay: int = w.loot.size()
	w.portal()
	while w.port_t >= 0.0: left = w.mobs.values().filter(func(q): return q.pack == k).size(); await get_tree().process_frame
	await wait.call(0.3); ok.call("dungeon: home in the camp", w.L.kind == "over" and w.in_camp()); ok.call("dungeon: a way back stands there", w.L.objs.any(func(o): return o.k == "back"))
	for i in 3: await get_tree().process_frame
	w.go_back(); await wait.call(0.5); ok.call("dungeon: the same dungeon", w.L == lv); ok.call("dungeon: the same spot", w.me.p.distance_to(here) < 0.6); ok.call("dungeon: what lay on the floor still lies there", w.loot.size() >= mini(1, lay))
	ok.call("dungeon: the dead stay dead (%d of %d left, %d now)" % [left, n0, w.mobs.values().filter(func(q): return q.pack == k).size()], w.mobs.values().filter(func(q): return q.pack == k).size() == left); ok.call("dungeon: the boss is there once", w.bosses_alive.size() == 1)
	w.H.erase("pt"); w.me.inv = 0.0; w.portal(); await wait.call(0.2); w.me.hp = 0.0; await wait.call(1.2); ok.call("dying shuts it, and costs nothing", w.L == lv and w.port_left() == 0)
	print("PORTAL ", "OK" if int(get_meta("bad", 0)) == 0 else "FAILED %d" % int(get_meta("bad", 0))); get_tree().quit()
func hands() -> void:
	set_process(false); await get_tree().create_timer(0.5).timeout; var bad := 0
	P.create("sorcerer", "Hand"); m.start_game(); w.H.open = 4; gear(24); w.H.area = 2; m.go_area(2); await get_tree().create_timer(1.0).timeout; w.robot = false; ui.open("")
	var pk: Array = w.L.packs.filter(func(p): return p.mobs.size() > 3 and Vector2(p.x, p.y).distance_to(w.L.hub) > 25); w.me.p = Vector2(pk[0].x, pk[0].y) + Vector2(-3, 3); w.me.inv = 99.0
	var A0: Vector2 = ui.thumb()
	await get_tree().create_timer(2.5).timeout; var k0: int = w.kills; var idle: bool = w.me.cds.keys().all(func(k): return str(k).begins_with("g_") or w.me.cds[k] <= 0.0) and w.shotn == 0
	print("HANDS untouched: no skill or attack fired by itself: ", idle); if not idle: bad += 1
	touch(1, A0, true); var t0: float = w.T; while w.T - t0 < 3.0: await get_tree().process_frame
	print("HANDS holding Attack: shots ", w.shotn, " kills ", w.kills - k0); if w.shotn < 2: bad += 1
	var held: int = w.shotn; await shot("hands_attack"); touch(1, A0, false); await get_tree().create_timer(0.8).timeout; var s0: int = w.shotn; await get_tree().create_timer(1.0).timeout; print("HANDS let go: still firing ", w.shotn != s0, " bar ", w.H.bar); if w.shotn != s0: bad += 1
	for i in w.H.bar.size():
		var c: Vector2 = A0 + Vector2.from_angle(deg_to_rad([225.0, 270.0, 209.0, 234.0, 259.0][i])) * [90.0, 90.0, 148.0, 148.0, 148.0][i]; var s: String = w.H.bar[i]; w.me.inv = 99.0
		touch(2, c, true); await get_tree().create_timer(0.12).timeout; touch(2, c, false); await get_tree().create_timer(0.45).timeout; var cd: float = w.me.cds.get(s, 0.0); print("HANDS tap ", s, " cooldown ", snappedf(cd, 0.1)); if cd <= 0.0: bad += 1
		if i == w.H.bar.size() - 1: await shot("hands_bar")
	ui.open("stash"); for i in 26: P.put(P.d.stash, P.roll(w.R.randi_range(8, 34), w.R.randi_range(0, 3), ["warrior", "sorcerer", "rogue", "archer"][i % 4]), 6)
	await get_tree().create_timer(0.3).timeout; await shot("inv_stash"); P.d.stash.resize(9); await get_tree().process_frame
	var it: Dictionary = w.H.bag.filter(func(q): return P.dim(q) != Vector2i(1, 1) and P.dim(q).x != P.dim(q).y)[0]; var g: Array = ui.grids.bag; var s1: Vector2 = g[0] + (Vector2(int(it.gx), int(it.gy)) + Vector2(P.dim(it)) * 0.5) * g[1]; var g2: Array = ui.grids.stash; var ro0 := int(it.get("ro", 0)); var n0: int = P.d.stash.size()
	var goal2: Vector2 = g2[0] + Vector2(9.0, 5.6) * g2[1] + Vector2(-10, 20)
	touch(3, s1, true); await get_tree().process_frame; await get_tree().process_frame
	for i in 8: var e := InputEventScreenDrag.new(); e.index = 3; e.position = s1.lerp(goal2, (i + 1) / 8.0) * ui.u; Input.parse_input_event(e); await get_tree().process_frame
	await get_tree().process_frame; touch(4, Vector2(400, 60), true); await get_tree().process_frame; await get_tree().process_frame; touch(4, Vector2(400, 60), false); await get_tree().process_frame; await get_tree().process_frame; await shot("inv_drag")
	touch(3, goal2, false); await get_tree().create_timer(0.2).timeout; var moved: bool = P.d.stash.size() == n0 + 1 and P.d.stash.any(func(q): return q.id == it.id); print("HANDS drag to stash: moved ", moved, " turned ", int(it.get("ro", 0)) != ro0, " at ", it.get("gx"), ",", it.get("gy")); if not moved or int(it.get("ro", 0)) == ro0: bad += 1
	var over := func(l: Array) -> int: return l.filter(func(q): return not P.open_(P.occ(l, int(q.get("pg", 0)), q), int(q.gx), int(q.gy), P.dim(q))).size()
	print("HANDS overlaps: stash ", over.call(P.d.stash), " bag ", over.call(w.H.bag)); if over.call(P.d.stash) + over.call(w.H.bag) > 0: bad += 1
	ui.sel = w.H.bag[2]; ui.sel_from = "bag"; await get_tree().create_timer(0.2).timeout; await shot("inv_card"); P.tidy(P.d.stash, 6); P.tidy(w.H.bag); ui.sel = null; await get_tree().create_timer(0.2).timeout; await shot("inv_tidy"); print("HANDS after tidy overlaps ", over.call(P.d.stash) + over.call(w.H.bag), " count ", P.d.stash.size() == n0 + 1)
	ui.open(""); w.me.inv = 99.0; w.loot.clear(); var bet: Dictionary = {}; var wor: Dictionary = {}
	for i in 200:
		var q: Dictionary = P.roll(27, w.R.randi_range(1, 3), "sorcerer", ["helm", "gloves", "boots", "armor"][i % 4]); var pc: float = P.compare(w.H, q).pct
		if pc > 8.0 and bet.is_empty(): bet = q
		elif pc < -6.0 and wor.is_empty(): wor = q
	print("HANDS better item ", snappedf(P.compare(w.H, bet).pct, 0.1), " worse item ", snappedf(P.compare(w.H, wor).pct, 0.1)); w.H.bag.clear(); w.me.p += Vector2(4, -4)
	w.drop(bet, w.me.p + Vector2(2.6, -2.6)); w.drop(wor, w.me.p + Vector2(-2.6, 0.5)); var t1: float = w.T; while w.T - t1 < 0.75: w.me.p = w.me.p; await get_tree().process_frame
	for o in w.loot: print("LOOT ", o.it.get("n", ""), " land ", o.land, " t ", snappedf(o.t, 0.01), " up ", o.up, " pct ", snappedf(o.get("pct", 0.0), 0.1), " dist ", snappedf((o.p as Vector2).distance_to(w.me.p), 0.1), " at ", World.iso(o.p) - w.camf)
	await shot("cmp_ground")
	w.me.p = w.loot[0].p; var bn: int = w.H.bag.size(); var t2: float = w.T; while w.T - t2 < 1.0: await get_tree().process_frame
	var auto_: bool = w.H.bag.size() != bn; var it2: Dictionary = w.loot[0].it; w.me.p += Vector2(3, -3); await get_tree().create_timer(0.3).timeout; var lp: Vector2 = (w.loot[0].get("lb", Rect2()) as Rect2).get_center(); touch(6, lp, true); await get_tree().process_frame; await get_tree().process_frame; touch(6, lp, false); t2 = w.T; while w.T - t2 < 1.4: await get_tree().process_frame
	var got_: bool = w.H.bag.any(func(q): return q.id == it2.id); print("HANDS standing on it picks it up: ", auto_, "  tapping its name picks it up: ", got_); if auto_ or not got_: bad += 1
	w.H.bag.clear()
	w.take(bet); w.take(wor); w.loot.clear(); await get_tree().create_timer(0.25).timeout; await shot("cmp_offer")
	for i in 9: P.put(w.H.bag, P.roll(26, w.R.randi_range(0, 3), "sorcerer"))
	ui.open("bag"); ui.sel = bet; ui.sel_from = "bag"; await get_tree().create_timer(0.25).timeout; await shot("cmp_better"); ui.sel = wor; await get_tree().create_timer(0.25).timeout; await shot("cmp_worse"); ui.open("")
	w.H.eq[bet.k] = {}; w.refresh(); w.combat = 5.0; ui.found(bet); await get_tree().process_frame; await get_tree().process_frame; var hush: bool = ui.eqr.size.x == 0.0; print("HANDS no pickup card in the middle of a fight: ", hush); if not hush: bad += 1
	w.mobs.clear(); for k in w.L.packs: k.t = 1e9
	w.combat = 0.0; await get_tree().create_timer(0.2).timeout; await shot("cmp_offer2"); var eb: Vector2 = ui.eqr.get_center(); touch(5, eb, true); await get_tree().create_timer(0.1).timeout; touch(5, eb, false); await get_tree().create_timer(0.3).timeout; var worn: bool = w.H.eq[bet.k].id == bet.id; print("HANDS one tap equip: ", worn); if not worn: bad += 1
	best(); var left: bool = w.H.bag.any(func(q): return P.can(q, w.H.cls) and (q.k != "weapon" or q.w == w.H.eq.weapon.w) and P.compare(w.H, q).pct > 3.0); print("HANDS Best left an upgrade behind: ", left)
	ui.open("bag"); ui.sel = w.H.bag[1]; ui.sel_from = "bag"; await get_tree().create_timer(0.2).timeout; await shot("inv_bag"); ui.open("shop"); ui.sel = w.H.bag[0]; ui.sel_from = "bag"; await get_tree().create_timer(0.2).timeout; await shot("inv_shop")
	print("HANDS ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()

func col() -> void: # what stops you, drawn over what you see
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; ui.visible = false; var o := Node2D.new(); w.lay.main.get_parent().add_child(o); var pts: Array = []
	o.draw.connect(func(): for q in pts: o.draw_rect(Rect2(q[0] - w.cam - Vector2(1, 1), Vector2(3, 2)), q[1]))
	for a in 4:
		w.H.area = a; m.go_area(a); await get_tree().create_timer(0.3).timeout; for k in w.L.packs: k.t = 999.0
		w.mobs.clear(); var best := Vector2.ZERO; var bs := -1
		for tr in 500:
			var q := Vector2(w.R.randf_range(16, 112), w.R.randf_range(16, 112)); if not w.L.clear(q, 0.5) or q.distance_to(w.L.hub) < 18: continue
			var n := 0; for e in 60: if not w.L.clear(q + Vector2(w.R.randf_range(-7, 7), w.R.randf_range(-7, 7)), 0.05): n += 1
			if n > bs and n < 34: bs = n; best = q
		w.me.p = best; w.camf = World.iso(best) - w.vs / 2; pts.clear(); w.skya.a = 0.0
		for i in 9000: var q := best + Vector2(w.R.randf_range(-13, 13), w.R.randf_range(-13, 13)); if not w.L.clear(q, 0.02): pts.append([World.iso(q), Color(1, 0.1, 0.9, 0.9) if w.L.tclear(q, 0.02) else Color(1, 1, 0, 0.75)])
		o.queue_redraw(); await get_tree().create_timer(0.5).timeout; o.queue_redraw(); await get_tree().process_frame; await shot("col%d" % a)
	get_tree().quit()

func walkable(l: Level, a: Vector2, b: Vector2) -> bool:
	var seen := {}; var q: Array = [Vector2i(a)]; seen[Vector2i(a)] = 1; var goal_ := Vector2i(b); var h := 0
	while h < q.size():
		var c: Vector2i = q[h]; h += 1
		if (c - goal_).length() < 1.6: return true
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var n: Vector2i = c + d; if not seen.has(n) and l.at(n.x, n.y) == 0 and l.clear(Vector2(n) + Vector2(0.5, 0.5), 0.2): seen[n] = 1; q.append(n)
	return false
func happ_test() -> void: # every kind of trouble can be found, started, won, and pays
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; w.H.found = 9; var bad := 0; var far := 0; var n := 0
	for a in 4:
		for sd in [5, 81, 4321]:
			var l := Level.new().overworld(a); l.hollows(sd, {}); var es: Array = l.objs.filter(func(o): return o.k == "ev"); if es.size() < 7: bad += 1; print("HAPP BAD only ", es.size(), " in land ", a)
			if sd == 5: for q in l.props: if q[2] in ["weeper", "larder", "fallen", "kiln"]: print("HAPP giant ", q[2], " ", Vector2(q[0], q[1]).round(), " land ", a, "  hub ", l.hub)
			for d in es: n += 1; if not walkable(l, l.start, Vector2(d.x, d.y)): far += 1; print("HAPP BAD cannot walk to ", D.HAPPEN[int(d.e)][0], " in land ", a, " seed ", sd)
	print("HAPP ", n, " places, out of reach ", far); bad += far
	for a in 4:
		if m.arg.has("la") and int(m.arg.la) != a: continue
		w.H.l = [6, 14, 24, 34][a]; gear(int(w.H.l)); w.H.area = a; m.go_area(a); await get_tree().create_timer(0.4).timeout; ui.open(""); w.H.tasks[str(a)] = {}; for i in 8: if D.TASKS[a][i][0] == "event": w.H.tasks[str(a)][str(i)] = 0
		for kd in 4:
			if m.arg.has("kd") and int(m.arg.kd) != kd: continue
			var os: Array = w.L.objs.filter(func(o): return o.k == "ev" and int(o.e) == kd and not o.has("gone")); if os.is_empty(): bad += 1; print("HAPP BAD none of kind ", kd); continue
			var o: Dictionary = os[0]; var p := Vector2(o.x, o.y); w.jump_to(m.near_open(w.L, p + Vector2(0.9, 0.9))); w.robot = false; w.stick = Vector2.ZERO; var s0 := 0; for q in P.d.cur_: s0 += int(q)
			var paid := [false]; var why_ := [""]; var hear_ := func(x, y_, _z) -> void: if x in ["You held", "It is done"]: paid[0] = true; why_[0] = y_
			w.banner.connect(hear_); await get_tree().create_timer(0.35).timeout
			if kd != 3 and (w.near == null or w.near.k != "ev"): bad += 1; print("HAPP BAD no button for ", D.HAPPEN[kd][0], " near ", w.near, " me ", w.me.p, " it ", p, " paused ", w.paused, " hp ", w.me.hp, " scr ", ui.scr, " happ ", w.happ, " quest ", w.quest())
			if kd != 3: ui.use()
			w.robot = true; w.auto_on = true
			if kd == 3: for c in w.L.packs: if c.has("siege"): print("HAPP siege at ", Vector2(c.x, c.y).round(), " me ", w.me.p.round(), " n ", c.get("n", -1), " up ", c.get("up", false), " paid ", c.has("paid"))
			var t0: float = w.T; var snap_ := false; var kk_ := 0
			paid[0] = false
			while w.T - t0 < 46.0 and not paid[0]:
				if kd == 3 and w.L.packs.any(func(c): return c.has("siege") and c.has("paid")): paid[0] = true; break
				w.me.hp = w.S.maxhp; if w.happ.size(): kk_ = int(w.happ.k)
				Engine.time_scale = 3.0; var foe = nearest(9.0); w.stick = Vector2.ZERO
				if foe: var gd: float = foe.p.distance_to(w.me.p); if gd > 1.6 and foe.p.distance_to(p) < 5.6: w.me.p = w.L.slide(w.me.p, (foe.p - w.me.p).normalized() * 0.09, 0.28)
				if not foe and w.me.p.distance_to(p) > 2.0: w.me.p = w.L.slide(w.me.p, (p - w.me.p).normalized() * 0.09, 0.28)
				if not snap_ and w.T - t0 > (9.0 if kd == 0 else 1.6): snap_ = true; Engine.time_scale = 1.0; await get_tree().create_timer(0.1).timeout; if a == [0, 1, 2, 3][kd]: await shot("happ%d" % kd)
				await get_tree().process_frame
			Engine.time_scale = 1.0; w.banner.disconnect(hear_); var took: float = w.T - t0; await get_tree().create_timer(1.6).timeout; w.robot = false; var s1 := 0; for q in P.d.cur_: s1 += int(q)
			if not paid[0]: print("HAPP stuck: happ ", w.happ, " me ", w.me.p, " it ", p, " near ", w.mobs.values().filter(func(q): return q.p.distance_to(w.me.p) < 14.0).map(func(q): return [q.nm, q.t, q.p.round(), int(q.hp), int(q.mhp), q.awake, q.el, w.L.clear(q.p, 0.3)]).slice(0, 6), " hold ", w.hold, " auto ", w.auto_on, " robot ", w.robot, " me hp ", int(w.me.hp))
			print("HAPP land ", a, " ", D.HAPPEN[kd][0], "  paid ", paid[0], " in ", int(took), "s  runes ", s1 - s0, "  task ", w.H.tasks[str(a)].values(), "  \"", why_[0], "\"  kills ", kk_); if not paid[0]: bad += 1
	print("HAPP ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()
func best() -> void:
	var n := 0
	for k in D.SLOTS:
		var cur: Dictionary = w.H.eq.get(k, {}); var bi = null; var bs := 0.5 if not cur.is_empty() else -99.0
		for it in w.H.bag:
			if it.k != k or not P.can(it, w.H.cls) or (k == "weapon" and not cur.is_empty() and it.w != cur.w): continue
			var s: float = ui.vs(it).pct; if s > bs: bs = s; bi = it
		if bi: ui.equip(bi); n += 1
func hole_test() -> void: # every hidden place can be found, entered, walked to its end, won, and left
	set_process(false); P.create("archer", "Torvald"); m.start_game(); w.H.open = 4; w.H.found = 9; gear(14); var bad := 0; var n := 0; var far := 0
	for a in 4:
		for sd in [3, 77, 1234]:
			var l := Level.new().overworld(a); l.hollows(sd, {}); var ds: Array = l.objs.filter(func(o): return o.k == "door" and int(o.to) >= 3); if ds.size() < 7: bad += 1; print("HOLE BAD only ", ds.size(), " in land ", a)
			for d in ds: n += 1; if not walkable(l, l.start, Vector2(d.x, d.y)): far += 1; print("HOLE BAD cannot walk to ", d.hn, " in land ", a, " seed ", sd)
	print("HOLE ", n, " doors, out of reach ", far); bad += far; var small := 0
	for th in D.HOLLOW.size():
		for sd in 14:
			var l := Level.new(); l.theme = th; l.hlv = 12; l.dungeon(0, 3, sd * 977 + th, 0); small += l.rooms.size(); if not walkable(l, l.start, l.boss_at) or not l.packs.any(func(k): return k.has("keeper")): bad += 1; print("HOLE BAD inside ", D.HOLLOW[th][0], " seed ", sd)
	print("HOLE rooms on average ", small / float(D.HOLLOW.size() * 14))
	for a in [0, 1, 2, 3]:
		w.H.l = [5, 14, 24, 34][a]; gear(int(w.H.l)); m.go_area(a); await get_tree().create_timer(0.5).timeout; ui.open(""); var ds: Array = w.L.objs.filter(func(o): return o.k == "door" and int(o.to) >= 3); var d: Dictionary = ds[a]; w.jump_to(m.near_open(w.L, Vector2(d.x, d.y) + Vector2(0.8, 0.8))); w.me.inv = 99.0; await get_tree().create_timer(0.5).timeout; await shot("hole_door%d" % a)
		var had := int(d.to); m.go_dungeon(had); await get_tree().create_timer(0.5).timeout; w.me.inv = 99.0; if w.L.def.n != d.hn or w.L.kind != "dun": bad += 1; print("HOLE BAD went to ", w.L.def.n)
		await shot("hole_in%d" % a); w.jump_to(m.near_open(w.L, w.L.boss_at + Vector2(-2, 2))); w.me.inv = 99.0; await get_tree().create_timer(0.9).timeout; await shot("hole_keeper%d" % a)
		for r in 4: for id in w.mobs.keys(): if w.mobs.has(id) and w.mobs[id].pack.has("keeper"): w.mobs[id].ward = 0.0; w.strike(w.mobs[id], 99999.0, 0, w.me.p, {"nocrit": 1})
		await get_tree().create_timer(0.7).timeout; if a == 1: await shot("hole_won")
		var out_: bool = w.L.objs.filter(func(o): return o.k == "exit").size() == 2; m.go_area(a, true); await get_tree().create_timer(0.4).timeout; var there: float = w.me.p.distance_to(w.L.holes[had - 3]); var shut: bool = not w.L.objs.any(func(o): return o.k == "door" and int(o.to) == had)
		print("HOLE land ", a, " ", d.hn, "  way out ", out_, "  back beside it ", there < 6.0, "  closed behind you ", shut); if not out_ or there >= 6.0 or not shut: bad += 1
	print("HOLE ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()
func rune_test() -> void: # what is left of the gods does what it says
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; w.H.found = 9; w.H["bd3_0"] = 1; w.H["ab"] = 4; gear(42); m.go_area(3); await get_tree().create_timer(0.5).timeout; ui.open(""); var bad := 0
	var ok := func(n: String, v: bool) -> void: if not v: print("RUNE BAD ", n)
	# pouring, washing, waking
	for g in 12:
		var it: Dictionary = P.roll(40, 2, "warrior", "ring"); P.d.cur_[g] = 1000; var ups := 0; var wakes := 0; var used := 0
		while P.pour_no(it, g) == "" and used < 2000: used += 1; var e := P.pour(it, g); if e > 0: ups += 1; if e == 2: wakes += 1
		if ups != 10 or wakes != 2 or used != 328 or P.held_in(it) != 328 or P.pour_no(it, g) == "" or P.pour_no(it, (g + 1) % 12) == "": bad += 1; print("RUNE BAD pour ", D.GODS[g][0], " ", ups, " ", wakes, " ", used)
		var h0: int = P.d.cur_[g]; if P.wash(it) != 164 or it.has("gb") or int(P.d.cur_[g]) != h0 + 164: bad += 1; print("RUNE BAD wash")
	var it9: Dictionary = P.roll(40, 2, "warrior", "ring"); it9["gb"] = {"g": 99, "v": 77, "p": -4}; var cl := P.clean(it9); if int(cl.gb.g) != 11 or int(cl.gb.v) != 10: bad += 1; print("RUNE BAD clean ", cl)
	# every god and every bond, in a real fight, one after another
	P.d["bonds"] = {}; var slots := ["weapon", "helm", "armor", "gloves", "boots", "ring", "amulet", "relic"]; P.d.opt["pa"] = 0
	for b in D.BONDS.size() + 12:
		for k in slots: (w.H.eq[k] as Dictionary).erase("gb")
		if b < 12: for k in ["weapon", "helm", "armor"]: w.H.eq[k]["gb"] = {"g": b, "v": 10, "p": 0}
		else: w.H.eq.weapon["gb"] = {"g": D.BONDS[b - 12][0], "v": 10, "p": 0}; w.H.eq.helm["gb"] = {"g": D.BONDS[b - 12][1], "v": 10, "p": 0}
		w.refresh(); w.me.hp = w.S.maxhp; w.mobs.clear(); w.zones.clear(); w.pets.clear(); for k in w.L.packs: k.t = 1e9
		if b < 12 and w.S.heir != b: bad += 1; print("RUNE BAD heir ", b, " ", w.S.heir)
		if b >= 12 and not w.S.bond.has(b - 12): bad += 1; print("RUNE BAD bond ", b)
		var p0: Vector2 = m.near_open(w.L, w.L.hub + Vector2(26, 6)); w.jump_to(p0); w.robot = true; w.auto_on = true
		for q in 14: var qp: Vector2 = p0 + Vector2.from_angle(q * 0.9) * (1.5 + q * 0.14); if w.L.clear(qp, 0.35): var mb = w.spawn([0, 1, 2][q % 3], qp, 34); mb.awake = true; mb.pack = {}; mb.orig = false
		var k0: int = w.kills; var t0 := 0.0; var died := 0
		while t0 < 14.0 and w.mobs.size(): w.sim(1.0 / 30.0); w.effects(1.0 / 30.0); w.T += 1.0 / 30.0; t0 += 1.0 / 30.0; if w.me.hp <= 0.0: died += 1; w.revive(); w.paused = false; w.jump_to(p0)
		print("RUNE %s  kills %d in %.1fs  fires %d  pets %d  wolf %d  died %d" % [D.GODS[b][0] if b < 12 else D.BONDS[b - 12][2], w.kills - k0, t0, w.zones.size(), w.pets.size(), w.fren, died]); if w.kills - k0 < 6: bad += 1; print("RUNE BAD nothing died")
		if b in [3, 1, 4, 12, 13]: for q in 9: var mb = w.spawn(0, m.near_open(w.L, p0 + Vector2.from_angle(q * 0.7) * 2.0), 40); mb.awake = true; mb.pack = {}; mb.orig = false
		if b in [3, 1, 4, 12, 13]: await get_tree().create_timer(0.8).timeout; await shot("god%d" % b)
	if (P.d.bonds as Dictionary).size() != D.BONDS.size(): bad += 1; print("RUNE BAD bonds found ", (P.d.bonds as Dictionary).size())
	w.robot = false; P.d.cur_ = [31, 120, 8, 214, 66, 0, 12, 40, 9, 0, 77, 3]; P.d.bonds.erase("6"); P.d.bonds.erase("11"); P.d.bonds.erase("14"); P.d["horn"] = 41; for k in slots: (w.H.eq[k] as Dictionary).erase("gb")
	w.H.eq.weapon["gb"] = {"g": 3, "v": 4, "p": 9}; w.H.eq.helm["gb"] = {"g": 1, "v": 6, "p": 3}; w.refresh(); w.mobs.clear(); ui.bans.clear(); ui.open("carve"); ui.citem = w.H.eq.weapon; ui.rsel = 3; await get_tree().create_timer(0.5).timeout; await shot("gb_table")
	var cb := Vector2(ui.V.x * 0.5, ui.V.y - 60.0)
	for q in ui.hot2: if (q as Rect2).size.y == 44.0 and (q as Rect2).size.x > 150.0: cb = (q as Rect2).get_center()
	touch(5, cb, true); await get_tree().create_timer(0.35).timeout; await shot("gb_pour"); await get_tree().create_timer(1.2).timeout; await shot("gb_woke"); await get_tree().create_timer(1.5).timeout; touch(5, cb, false); await get_tree().create_timer(0.2).timeout; await shot("gb_after")
	print("RUNE poured by thumb, level ", w.H.eq.weapon.gb, " left ", P.d.cur_[3]); if int(w.H.eq.weapon.gb.v) < 5: bad += 1; print("RUNE BAD the thumb did not pour")
	ui.bondpage = true; await get_tree().create_timer(0.3).timeout; await shot("gb_bonds"); ui.bondpage = false; ui.open("bag"); await get_tree().create_timer(0.3).timeout; await shot("gb_bag"); ui.open("map"); await get_tree().create_timer(0.3).timeout; await shot("gb_map"); ui.open("")
	# the shops keep their own stock, all day
	ui.open("shop"); var a1: Array = ui.stock.map(func(q): return q.id); ui.open(""); m.go_area(0); await get_tree().create_timer(0.3).timeout; ui.open("shop"); var a2: Array = ui.stock.map(func(q): return q.id); ui.open(""); m.go_area(3); await get_tree().create_timer(0.3).timeout; ui.open("shop"); var a3: Array = ui.stock.map(func(q): return q.id); await shot("gb_shop"); ui.open("")
	if a1 != a3 or a1 == a2: bad += 1; print("RUNE BAD shops ", a1 == a3, " ", a1 == a2)
	# and it falls where it should
	m.go_deep(4); await get_tree().create_timer(0.5).timeout; var s0 := 0; for q in P.d.cur_: s0 += int(q)
	w.robot = true; w.auto_on = true; w.me.p = w.L.boss_at + Vector2(-2, 2); if not w.L.clear(w.me.p, 0.3): w.me.p = w.L.boss_at + Vector2(1.5, 1.5)
	gear(52); w.H.l = 50; w.refresh(); w.me.hp = w.S.maxhp; var t1 := 0.0; while t1 < 200.0 and int(w.H.get("ab", 0)) < 4 or t1 < 6.0 or t1 < 200.0 and w.bosses_alive.size(): w.sim(1.0 / 30.0); w.effects(1.0 / 30.0); w.T += 1.0 / 30.0; t1 += 1.0 / 30.0; if w.me.hp < w.S.maxhp * 0.4: w.me.hp = w.S.maxhp
	for q in 90: w.sim(1.0 / 30.0); w.effects(1.0 / 30.0); w.T += 1.0 / 30.0
	var s1 := 0; for q in P.d.cur_: s1 += int(q)
	print("RUNE %s, blood %d in %.0fs, still lying %d" % [w.L.def.n, s1 - s0, t1, w.loot.filter(func(q): return q.c >= 0).size()]); if s1 + w.loot.filter(func(q): return q.c >= 0).size() - s0 < 10: bad += 1; print("RUNE BAD no blood")
	print("RUNE ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()
func peek_() -> void: # can you tell what is worth picking up, from where you stand
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; w.H.found = 9; w.H.l = 14; gear(13); w.H.area = 1; m.go_area(1); await get_tree().create_timer(0.4).timeout; ui.open(""); w.L.packs.clear(); w.mobs.clear()
	P.d.opt["pa"] = 0; w.robot = false; w.jump_to(w.L.spot()); var l := [[2, "armor"], [1, "weapon"], [1, "ring"], [0, "helm"], [3, "boots"], [1, "gloves"], [0, "armor"]]
	for i in l.size(): w.drop(P.roll(15, l[i][0], "warrior", l[i][1]), w.me.p + Vector2.from_angle(i * 0.9) * (3.2 + (i % 3) * 1.3))
	w.drop(P.roll(15, 1, "sorcerer", "weapon"), w.me.p + Vector2(-4.5, 3.0)); while w.loot.any(func(q): return not q.land): await get_tree().process_frame
	ui.bans.clear(); await get_tree().create_timer(0.3).timeout; await shot("pk_ground")
	for i in 3:
		var o: Dictionary = w.loot.filter(func(q): return q.it.size() and int(q.it.r) == [2, 1, 2][i])[0]; w.jump_to(o.p + Vector2(0.5, 0.5)); await get_tree().create_timer(0.5).timeout; await shot("pk_card%d" % i)
	var o1: Dictionary = ui.peek; var id_ = o1.it.id; var b: Vector2 = ui.eqr.get_center(); touch(5, b, true); await get_tree().create_timer(0.1).timeout; touch(5, b, false); await get_tree().create_timer(0.3).timeout
	print("PEEK worn ", w.H.eq[o1.it.k].id == id_, "  off the ground ", not w.loot.has(o1), "  old one in the bag ", w.H.bag.size()); await shot("pk_worn"); get_tree().quit()
func nextb_() -> void:
	set_process(false); P.create("archer", "Runa"); m.start_game(); w.H.open = 4; w.H.found = 9; w.H.l = 20; gear(22); w.H.area = 1; m.go_area(1); await get_tree().create_timer(0.3).timeout; w.H.tasks["1"] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}; m.go_dungeon(1); await get_tree().create_timer(0.3).timeout; ui.open(""); w.robot = false; w.auto_on = false
	w.jump_to(w.L.boss_at + Vector2(2.6, 2.6)); for i in 8: w.me.hp = w.S.maxhp; await get_tree().create_timer(0.45).timeout; await shot("ny_queen%d" % i)
	m.go_area(1); await get_tree().create_timer(0.4).timeout; ui.open("bag"); ui.sel = w.H.bag[3]; ui.sel_from = "bag"; await get_tree().create_timer(0.3).timeout; await shot("ny_bag"); ui.open(""); ui.sel = null
	for kd in [1, 2]:
		var o: Dictionary = w.L.objs.filter(func(q): return q.k == "ev" and int(q.e) == kd)[0]; w.robot = true; w.auto_on = true; w.jump_to(m.near_open(w.L, Vector2(o.x, o.y) + Vector2(0.9, 0.9))); await get_tree().create_timer(0.3).timeout; await shot("ny_ev%d_a" % kd); ui.use()
		for i in 5: w.me.hp = w.S.maxhp; await get_tree().create_timer(0.8).timeout; await shot("ny_ev%d_%d" % [kd, i])
	get_tree().quit()
func dress() -> void: # everyone, in everything
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; w.H.found = 9; w.robot = false; w.auto_on = false; gear(20); w.H.area = 2; m.go_area(2); await get_tree().create_timer(0.4).timeout; ui.open(""); w.L.packs.clear(); w.mobs.clear()
	var c: Vector2 = w.L.hub + Vector2(22, -4); c = m.near_open(w.L, c); w.jump_to(c); for i in w.L.props.size(): if Vector2(w.L.props[i][0], w.L.props[i][1]).distance_to(c) < 9.0: w.L.props[i][0] = -90.0
	var ws := [["s", "a"], ["t", "n"], ["d", "c"], ["b", "x"]]
	for pg in 3:
		w.guests.clear()
		for r in 4: for t in 4:
			var q := c + Vector2(t - r, t + r) * 0.5 * 1.35 + Vector2(-1.4, -1.4) - Vector2(1.0, 1.0) * 0.4 + Vector2(0, 0); var pp := c + Vector2((t - 1.5) * 2.0 / 2.0 + (r - 1.5) * 1.5, -(t - 1.5) * 2.0 / 2.0 + (r - 1.5) * 1.5)
			w.guests.append({"p": pp, "w": ws[r][pg % 2], "dir": [1, 5, 7][pg], "an": ["i", "a", "w"][pg], "on": true, "lk": [t, 0, t, 0, t, 0, -1, -1, -1, -1]})
		w.me.p = c + Vector2(-60, 0) if false else w.me.p; await get_tree().create_timer(0.35).timeout; ui.bans.clear(); ui.queue_redraw(); await get_tree().process_frame; await shot("dress%d" % pg)
	w.guests.clear()
	for t in 12: w.guests.append({"p": c + Vector2(((t % 6) - 2.5) * 1.5 + (t / 6) * 2.4 - 1.2, -((t % 6) - 2.5) * 1.5 + (t / 6) * 2.4 - 1.2), "w": ["s", "t", "d", "b", "a", "x"][t % 6], "dir": 1, "an": "i", "on": true, "lk": [3 - (t / 6), (t * 5) % 12, 3 - (t / 6), (t * 5) % 12, 3, 0, t, t, t, -1]})
	await get_tree().create_timer(0.35).timeout; ui.bans.clear(); ui.queue_redraw(); await get_tree().process_frame; await shot("dress_gods"); w.guests.clear()
	for k in ["weapon", "helm", "armor"]: w.H.eq[k] = P.roll(40, 3, "warrior", k, "s" if k == "weapon" else ""); w.H.eq[k]["gb"] = {"g": 3, "v": 10, "p": 0}
	w.refresh(); await get_tree().create_timer(2.2).timeout; ui.bans.clear(); ui.queue_redraw(); await get_tree().process_frame; await shot("dress_heir"); ui.open("bag"); await get_tree().create_timer(0.3).timeout; await shot("dress_bag"); get_tree().quit()
func next_() -> void: # the giants, the spider queen, and hands that mean it
	set_process(false); P.create("sorcerer", "Ylva"); m.start_game(); w.H.open = 4; w.H.found = 9; w.robot = true
	for a in 4:
		w.H.l = [6, 14, 24, 34][a]; gear(int(w.H.l) + 6); w.H.area = a; m.go_area(a); await get_tree().create_timer(0.4).timeout; ui.open(""); var c := Vector2.ZERO
		for q in w.L.props: if q[2] in ["weeper", "larder", "fallen", "kiln"] and q[0] > 0.0: c = Vector2(q[0], q[1])
		w.jump_to(c + Vector2(2.3, 2.6)); w.L.packs.append({"x": c.x + 3.6, "y": c.y - 2.0, "l": int(w.H.l), "mobs": [w.L.def.mobs[0], w.L.def.mobs[1], w.L.def.mobs[2], w.L.def.mobs[0]], "elite": false, "zone": 0, "seed": 5, "t": 0.0}); w.auto_on = true
		for i in 3: w.me.hp = w.S.maxhp; await get_tree().create_timer(0.7).timeout; await shot("nx_big%d_%d" % [a, i])
	w.H.l = 20; gear(24); w.H.area = 1; m.go_area(1); await get_tree().create_timer(0.3).timeout; w.H.tasks["1"] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}; m.go_dungeon(1); await get_tree().create_timer(0.3).timeout; ui.open("")
	w.jump_to(w.L.boss_at + Vector2(2.4, 2.4))
	for i in 9: w.me.hp = w.S.maxhp; await get_tree().create_timer(0.55).timeout; await shot("nx_brood%d" % i)
	get_tree().quit()
func preview() -> void: # what fires by itself, and an item you have to think about
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; w.H.area = 1; w.H.found = 9; gear(14); m.go_area(1); await get_tree().create_timer(0.4).timeout; ui.open("")
	var sw := P.roll(16, 3, "warrior", "weapon", "s"); var tr := 0
	while not sw.has("g") and tr < 60: sw = P.roll(16, 3, "warrior", "weapon", "s"); tr += 1
	w.H.eq["weapon"] = sw; w.H.eq["relic"] = P.relic(16); w.eqv += 1; w.refresh(); w.me.hp = w.S.maxhp
	var pk: Array = w.L.packs.filter(func(q): return Vector2(q.x, q.y).distance_to(w.L.hub) > 25); w.jump_to(m.near_open(w.L, Vector2(pk[1].x, pk[1].y) + Vector2(-2, 2))); w.robot = true; w.auto_on = true
	for i in 7: w.me.hp = w.S.maxhp; await get_tree().create_timer(0.7).timeout; await shot("pv_fight%d" % i)
	ui.gtip = [w.S.grant[0], 5.0]; await get_tree().create_timer(0.15).timeout; await shot("pv_tip")
	w.robot = false; var it: Dictionary = P.roll(16, 2, "warrior", "ring"); tr = 0
	while tr < 900 and not (it.a.any(func(a): return a[0] in ["low", "full", "crowd", "bossd"]) and it.a.size() >= 4): it = P.roll(16, 2, "warrior", "ring"); tr += 1
	w.H.bag.clear(); P.put(w.H.bag, it)
	for i in 12: P.put(w.H.bag, P.roll(16, w.R.randi_range(0, 3), "warrior"))
	ui.open("bag"); ui.sel = it; ui.sel_from = "bag"; await get_tree().create_timer(0.3).timeout; await shot("pv_bag")
	for q in w.H.bag: if q.k == "helm" or q.k == "amulet": ui.sel = q
	await get_tree().create_timer(0.3).timeout; await shot("pv_bag2"); print("PV ", w.S.grant); get_tree().quit()
func clip() -> void: # a real minute of play, at real speed, for the eye and the ear
	set_process(false); var c := "warrior"; var a := 0; var lv := 6; var dn := false; var secs := 22.0
	for q in OS.get_cmdline_user_args():
		if q.begins_with("--cls="): c = q.get_slice("=", 1)
		if q.begins_with("--area="): a = int(q.get_slice("=", 1))
		if q.begins_with("--lv="): lv = int(q.get_slice("=", 1))
		if q.begins_with("--secs="): secs = float(q.get_slice("=", 1))
		if q == "--dun": dn = true
	P.create(c, "Torvald"); m.start_game(); w.H.open = 4; w.H.area = a; gear(lv); m.go_area(a)
	if dn: w.H["q"] = 0; for st in D.QUEST[a].size(): if D.QUEST[a][st][0] == "boss": w.H["q"] = st
	if dn: w.H.tasks[str(a)] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}; m.go_dungeon(1)
	if m.arg.has("nobar"): w.H.bar = []
	if m.arg.has("wi"): var wk: String = D.CLS[c].w[int(m.arg.wi)]; w.H.eq["weapon"] = P.roll(lv, 2, c, "weapon", wk); w.refresh()
	if m.arg.has("deep"): # the endgame: an old hand, fed on godblood, a long way down
		var dp_ := int(m.arg.deep); w.H.wl = {D.CLS[c].w[int(m.arg.get("wi", "0"))]: [int(m.arg.get("ml", "20")), 0.0]}; w.H.ab = dp_ - 1; w.H.q = 9; var gi := 0
		for k in ["weapon", "helm", "armor"]: w.H.eq[k]["gb"] = {"g": [4, 7, 5][gi], "v": 8, "p": 0}; gi += 1
		w.refresh(); m.go_deep(dp_); dn = false; w.streak = int(m.arg.get("streak", "0")); w.streak_t = 6.0
	w.robot = true; w.auto_on = true; ui.open(""); var t0: float = w.T; var g: Vector2 = w.L.start; var bd := 1e9
	for k in w.L.packs: var d: float = Vector2(k.x, k.y).distance_to(w.L.hub); if d > 17.0 and d < bd: bd = d; g = Vector2(k.x, k.y)
	if not dn and w.L.kind == "over": w.me.p = w.L.hub.lerp(g, 0.72); if not w.L.clear(w.me.p, 0.3): w.me.p = w.L.start
	if dn: w.me.p = w.L.boss_at + Vector2(0, 5.5); if not w.L.clear(w.me.p, 0.3): w.me.p = w.L.boss_at + Vector2(-3.5, 2)
	while w.T - t0 < secs:
		w.me.hp = maxf(w.me.hp, w.S.maxhp * 0.45); var foe = nearest(9.0); var dv := Vector2.ZERO; var rg: float = D.WPN[w.S.w].r
		if foe and (w.sees(w.me.p, foe.p) or foe.p.distance_to(w.me.p) < 2.0):
			bd = foe.p.distance_to(w.me.p); dv = World.iso(foe.p - w.me.p).normalized() if bd > rg * 0.8 else (World.iso(w.me.p - foe.p).normalized() if rg > 3.0 and bd < 2.6 else Vector2.ZERO); path = []
		else:
			if goal == Vector2.ZERO or goal.distance_to(w.me.p) < 2.0:
				goal = Vector2.ZERO; bd = 1e9
				for k in w.L.packs: var q := Vector2(k.x, k.y); var d: float = q.distance_to(w.me.p); if d < bd and d > 3.0 and q.distance_to(w.L.hub) > 15.0 and avoid.get(q, 0.0) < 1.0 and k.t <= 0.0: bd = d; goal = q
				path = []; avoid[goal] = 500.0
			walk(); dv = w.stick
		ui.stick_id = 99; ui.stick_o = Vector2(120, ui.V.y - 110); ui.stick_p = ui.stick_o + 40.0 * dv
		if w.me.hit > 0.1 and w.R.randf() < 0.05: w.roll()
		await get_tree().process_frame
	get_tree().quit()

func deep() -> void: # Helgrind, ten times down
	set_process(false); P.create(m.arg.get("cls", "warrior"), "Bot"); m.start_game(); w.H.open = 4; w.H["bd3_0"] = 1; gear(int(m.arg.get("lv", "40"))); m.go_area(0); await get_tree().create_timer(0.4).timeout
	ui.open("map"); await get_tree().create_timer(0.4).timeout; await shot("deep_map"); ui.open("")
	for d in [1, 3, 8, 15, 24, 30]:
		w.H.l = mini(60, 38 + d); gear(38 + 2 * d + 2); w.H.l = mini(60, 38 + d); w.refresh(); w.me.hp = w.S.maxhp; m.go_deep(d); await get_tree().create_timer(0.5).timeout
		w.robot = true; w.auto_on = true; w.me.p = w.L.boss_at + Vector2(-2, 2); if not w.L.clear(w.me.p, 0.3): w.me.p = w.L.boss_at + Vector2(1.5, 1.5)
		var pk: Array = w.L.packs; var mx := 0; for k in pk: mx = maxi(mx, k.mobs.size())
		var t0 := 0.0; var hurt_ := 0
		while t0 < 120.0 and int(w.H.get("ab", 0)) < d: w.sim(1.0 / 30.0); w.effects(1.0 / 30.0); t0 += 1.0 / 30.0; if w.me.hp < w.S.maxhp * 0.4: w.me.hp = w.S.maxhp; hurt_ += 1
		if d == 8: await get_tree().create_timer(0.3).timeout; await shot("deep_in")
		print("DEEP %d  %s  boss %s  lvl %d  mods %s  packs %d biggest %d  boss time %.0fs  saves %d  way down %s  find +%d" % [d, w.L.def.n, D.BOSSES[w.L.def.boss].n, w.L.lvl, str(w.L.mods), pk.size(), mx, t0, hurt_, str(w.L.objs.any(func(o): return o.k == "deeper")), int(w.mf_total())])
	print("DEEP OK"); get_tree().quit()

func nigh(seen: Dictionary, p: Vector2) -> bool:
	var pq := Vector2i((p * 2.0).round())
	for j in range(-3, 4): for i in range(-3, 4): if seen.has(pq + Vector2i(i, j)): return true
	return false
func lands() -> void: # and every country
	for a in 4:
		var l := Level.new(); l.overworld(a, 0); var seen := {}; var q: Array = [Vector2i((l.start * 2.0).round())]; seen[q[0]] = 1; var h := 0
		while h < q.size():
			var c: Vector2i = q[h]; h += 1
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var z: Vector2i = c + o; if not seen.has(z) and l.clear(Vector2(z) * 0.5, 0.28): seen[z] = 1; q.append(z)
		var cut := 0; for pk in l.packs: if not nigh(seen, Vector2(pk.x, pk.y)): cut += 1
		var ob := []; for o in l.objs: if not nigh(seen, Vector2(o.x, o.y)): ob.append(o.k)
		print("REACH land %d  walkable %d  door %s  bounty %s  packs cut %d of %d  things cut %s" % [a, seen.size(), str(nigh(seen, l.door_at)), str(nigh(seen, l.bounty)), cut, l.packs.size(), str(ob)])
func reach_() -> void: # can every hall ever built be walked to its end?
	var slow := 0; lands(); set_process(false); var bad := 0; var tot := 0; var kinds := [[0, 1, 0], [1, 1, 0], [3, 2, 0], [2, 1, 0], [3, 1, 0]]; for i in 8: kinds.append([0, 1, 1 + i * 4])
	for k in kinds:
		var b := 0; var why := {}
		for s in int(m.arg.get("n", "60")):
			var us := Time.get_ticks_usec(); var l := Level.dig(k[0], k[1], s * 7717 + 13, 0, k[2], s); slow = maxi(slow, Time.get_ticks_usec() - us); tot += 1; var st: Vector2 = l.start; var seen := {}; var q: Array = [Vector2i((st * 2.0).round())]; seen[q[0]] = 1; var h := 0; var want: Vector2 = l.boss_at; var ok := false
			while h < q.size():
				var c: Vector2i = q[h]; h += 1; if (Vector2(c) * 0.5).distance_to(want) < 1.2: ok = true
				for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var z: Vector2i = c + o; if not seen.has(z) and l.clear(Vector2(z) * 0.5, 0.28): seen[z] = 1; q.append(z)
			var cut := 0; for pk in l.packs: var pq := Vector2i((Vector2(pk.x, pk.y) * 2.0).round()); var f := false; for j in range(-2, 3): for i in range(-2, 3): if seen.has(pq + Vector2i(i, j)): f = true; if not f: cut += 1
			if not ok or cut > 0: b += 1; why["boss" if not ok else "pack"] = int(why.get("boss" if not ok else "pack", 0)) + 1; if b < 3: print("   REACH bad seed %d kind %s  start clear %s boss clear %s seen %d def %s boss %d" % [s, str(k), str(l.clear(l.start, 0.28)), str(l.clear(l.boss_at, 0.28)), seen.size(), l.def.n, int(l.def.boss)])
		bad += b; print("REACH kind %s  bad %d %s" % [str(k), b, str(why)])
	print("REACH total %d bad %d  slowest %d ms" % [tot, bad, slow / 1000]); get_tree().quit()

func duns() -> void: # the same barrow again and again, played to the end
	set_process(false); var cls: String = m.arg.get("cls", "archer"); P.create(cls, "Bot"); m.start_game(); w.set_process(false); w.auto_on = true; w.robot = true; step = 1; var bad := 0
	for n in int(m.arg.get("n", "24")):
		var a: int = [1, 1, 0, 2, 3][n % 5]; w.H.open = 4; w.H.area = a; w.H.tier = 0; for k in 4: w.H.erase("bd%d_0" % k)
		w.H.tasks = {str(a): {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999}}; m.go_area(a); w.H.l = [18, 18, 8, 28, 37][n % 5]; lastl = w.H.l; gear(int(w.H.l)); w.refresh(); w.me.hp = w.S.maxhp; m.go_dungeon(1); goal = Vector2.ZERO; path = []; avoid.clear(); var t0 := sim; var h0 := hugs; lk = w.kills; ls = sim
		while sim - t0 < 900.0 and not w.H.has("bd%d_0" % a) and w.L.kind == "dun": tick(1.0 / 30.0)
		if not w.H.has("bd%d_0" % a):
			bad += 1; var bs := ""; for x in w.bosses_alive.values(): bs += "boss at %s hp %.0f/%.0f awake %s an %s z %.1f held %.1f clear %s chg %.1f pt %.1f; " % [str(x.p), x.hp, x.mhp, str(x.awake), x.an, x.z, x.held, str(w.L.clear(x.p, 0.2)), x.chg, x.pt]
			print("DUN STUCK n %d %s seed %s me %s clear %s hp %.0f goal %s boss_at %s  %s mobs %d hugs %d stick %s cds %s" % [n, w.L.def.n, str(m.zone.get("seed")), str(w.me.p), str(w.L.clear(w.me.p, 0.28)), w.me.hp, str(goal), str(w.L.boss_at), bs, w.mobs.size(), hugs - h0, str(w.stick), str(w.me.cd)])
		else: print("DUN ok %d %s in %.0fs deaths %d" % [n, w.L.def.n, sim - t0, deaths])
	print("DUN bad %d" % bad); get_tree().quit()

func wild_test() -> void: # everything they can throw at you
	set_process(false); P.create(m.arg.get("cls", "warrior"), "Torvald"); m.start_game(); w.H.open = 4; var n := 0
	for st in ([[0, 14, 0], [1, 19, 1], [2, 20, 2], [3, 6, 1], [3, 14, 1], [3, 23, 3], [4, 7, 1], [4, 26, 2], [5, 10, 1], [5, 24, 1], [6, 12, 2], [6, 22, 2], [7, 15, 3]] if not m.arg.has("only") else [[int(m.arg.only), int(m.arg.lv), int(m.arg.a)]]):
		w.H.l = st[1]; gear(st[1]); w.H.area = st[2]; m.go_area(st[2]); await get_tree().create_timer(0.3).timeout; ui.open(""); ui.bans.clear(); w.robot = false
		var c := Vector2.ZERO # a wide place to stand
		for k in 4000:
			var q := Vector2(R_.randf_range(12, w.L.W - 12), R_.randf_range(12, w.L.H - 12)); var ok := true
			for a in 16: for rr in [2.0, 4.0, 5.5]: if not w.L.clear(q + Vector2.from_angle(a * TAU / 16) * rr, 0.4): ok = false
			if ok: c = q; break
		w.jump_to(c); w.mobs.clear(); w.packs_off = true; await get_tree().create_timer(0.3).timeout
		var b = w.spawn(st[0], c + Vector2(3.6, -3.6) * 0.95, st[1]); b.pack = {}; b.orig = false; b.awake = true; b.hp = 1e9; b.mhp = 1e9; b.cd = 99.0; b.sk = 99.0; var seen := {}
		for tr in 3:
			w.me.hp = w.S.maxhp; w.shots.clear(); w.teles.clear(); w.zones.clear(); w.hurled.clear(); b.p = c + Vector2(3.6, -3.6) * 0.95; b.an = "w"; w.me.p = c
			var to: Vector2 = (w.me.p - b.p).normalized(); var ok: bool = w.wild(b, w.me.p, b.p.distance_to(w.me.p), to); if not ok: print("WILD none for ", st)
			for f in 5:
				await get_tree().create_timer(0.36).timeout; b.sk = 99.0; b.cd = 99.0; w.me.hp = w.S.maxhp
				var ks := {}; for s in w.shots: if s.foe: ks[s.k] = ks.get(s.k, 0) + 1
				var key := str(ks.keys()) + str(mini(w.teles.size(), 1)) + str(mini(w.zones.size(), 1))
				if not seen.has(key) and (w.shots.size() + w.teles.size() + w.zones.size()) > 0 and seen.size() < 5: seen[key] = 1; n += 1; await shot("w%d_%d_%s" % [st[0], st[1], n])
			await get_tree().create_timer(0.3).timeout
		print("WILD ", D.MOB[st[0]].n, " level ", st[1], "  ", seen.keys())
	print("WILD END"); get_tree().quit()
var R_ := RandomNumberGenerator.new()
func work_test() -> void: # the workshop keeps its promises
	set_process(false); P.create("warrior", "Torvald"); m.start_game(); w.H.open = 4; w.H.l = 14; gear(14); var bad := 0; ui.open(""); await get_tree().create_timer(0.4).timeout
	for rr in [1, 2, 3]:
		for tr in 60:
			P.d.gold = 1 << 40; var it := P.roll(14, rr, "warrior", "helm"); var used := 0; var keep := ""; var keepv := 0.0
			for k in 30:
				var op: int = R_.randi() % 4; var i: int = R_.randi() % maxi(1, it.a.size()); var no := P.work_no(it, op, i); var a0: int = it.a.size(); var v0: float = it.a[i][1] if it.a.size() else 0.0; var g0 := int(P.d.gold); var c := P.work_cost(it, op)
				var ok := P.work(it, op, i); if ok != (no == ""): bad += 1; print("WORK BAD says one thing, does another ", no)
				if not ok: continue
				used += 1; if g0 - int(P.d.gold) != c: bad += 1; print("WORK BAD price")
				if op == 0 and it.a.size() != a0 + 1: bad += 1; print("WORK BAD add")
				if op == 1 and it.a.size() != a0: bad += 1; print("WORK BAD reroll size ", a0, " ", it.a.size())
				if op == 2 and it.a[i][1] <= v0: bad += 1; print("WORK BAD upgrade ", v0, " ", it.a[i])
				if op == 3 and keep == "": keep = it.a[i][0]; keepv = it.a[i][1]
				if keep != "": var f: Array = it.a.filter(func(a): return a[0] == keep); if f.is_empty() or f[0][1] < keepv: bad += 1; print("WORK BAD lost a locked line")
				var ks := {}; for a in it.a: ks[a[0]] = 1
				if ks.size() != it.a.size(): bad += 1; print("WORK BAD twice the same")
			if used > P.work_max(it): bad += 1; print("WORK BAD worked too often ", used)
			var cl = P.clean(it); if cl.is_empty() or int(cl.get("wk", 0)) != used or cl.get("lks", []) != it.get("lks", []): bad += 1; print("WORK BAD does not survive a save ", cl)
	P.d.gold = 48210; w.H.bag = []; for k in 9: w.H.bag.append(P.roll(14, [1, 1, 2, 2, 3, 1, 2, 1, 2][k], "warrior")); P.settle_all()
	ui.open("shop"); await get_tree().create_timer(0.4).timeout; await shot("shop")
	ui.open("work"); ui.citem = w.H.bag[3]; ui.cline = 1; P.work(ui.citem, 3, 0); await get_tree().create_timer(0.8).timeout; await shot("work"); P.work(ui.citem, 1, -1); ui.ct = 0.0; ui.cseen = 0; ui.wdone = 0.0; await get_tree().create_timer(0.35).timeout; await shot("work_roll"); await get_tree().create_timer(1.0).timeout; await shot("work_after")
	ui.open("tasks"); await get_tree().create_timer(0.4).timeout; await shot("tasks"); ui.open("map"); await get_tree().create_timer(0.4).timeout; await shot("map"); ui.open(""); await get_tree().create_timer(0.5).timeout; await shot("hud")
	print("WORK END bad ", bad); get_tree().quit()

func party_test() -> void: # one road for all of you, and whoever leads chooses it
	set_process(false); var who: String = m.arg.role; var ho: bool = who == "host"; P.create("warrior" if ho else "archer", "Brand" if ho else "Signy"); m.start_game(); w.packs_off = true; gear(6 if ho else 24); w.H.open = 1 if ho else 3; m.start_net(); var wait := func(t_: float) -> void: await get_tree().create_timer(t_).timeout
	if ho: m.net.listen(7791, 2)
	else: await get_tree().create_timer(float(m.arg.get("late", "1"))).timeout; m.net.dial("127.0.0.1", 7791, 2)
	var q := 0.0; while not (m.net and m.net.settled and m.net.mates.size()) and q < 25: await get_tree().create_timer(0.2).timeout; q += 0.2
	var tell := func(x: String) -> void: print("PQ ", who, " ", x, "   mine ", w.own_q(), " party ", w.party_q(), " leads ", not w.led(), " cap ", w.capl, " lvl ", w.H.l, " in ", w.L.def.n, "  says ", m.party_say)
	w.chat.connect(func(_f, n, s_): print("PQ ", who, " hears ", n, ": ", s_))
	await wait.call(2.5); tell.call("together"); var hp0: float = P.stats(w.H).maxhp; print("PQ ", who, " life ", int(w.S.maxhp), " of ", int(hp0), " weapon ", int(w.S.wd), " of ", int(P.stats(w.H).wd))
	if not ho: ui.speak("hi there"); w.qdone("talk")
	else: ui.speak("hello")
	await wait.call(2.0); tell.call("after the guest spoke to the elder")
	if ho: w.jump_to(m.near_open(w.L, w.L.qgiant + Vector2(3, 3)))
	await wait.call(2.0); tell.call("after the host found the giant")
	if ho: # what voice looks like, in each of its states
		OS.set_environment("GH_GC_HERE", "1"); var mk: int = m.net.mates.keys()[0]; var vx := func(is_: int, lv: int, tk: Array) -> void: OS.set_environment("GH_GC_VOX", JSON.stringify({"is": is_, "want": is_, "lv": lv, "talk": tk, "sent": 0, "got": 0, "try": 0, "why": ""}))
		m.voices(0.1); vx.call(1, 0, []); await wait.call(0.6); print("PQ voice: a friend can be heard before you talk ", m.vox.mode == 1, "  ", m.voice_line()); m.net.mates[mk]["vc"] = 2; vx.call(1, 0, [mk]); await wait.call(1.3); await shot("pq_talk0")
		m.voice(2); vx.call(2, 3, [mk]); await wait.call(0.6); await shot("pq_talk1"); print("PQ voice: ", m.voice_line()); ui.open("party"); await wait.call(0.5); await shot("pq_voice"); ui.open(""); m.voice(2, false); await wait.call(0.3); print("PQ voice: ", m.voice_line()); m.voice(0); vx.call(0, 0, []); await wait.call(0.3); print("PQ voice: ", m.voice_line(), "  kept for next time ", P.d.opt.vc); OS.set_environment("GH_GC_HERE", "0")
	if ho: await shot("pq_hud"); ui.open("party"); await wait.call(0.5); await shot("pq_party"); ui.open("chat"); await wait.call(0.5); await shot("pq_chat"); ui.open("tasks"); await wait.call(0.5); await shot("pq_tasks"); ui.open("")
	else: w.H.area = 1; w.H["q"] = 0; m.net.hi_t = 0.0; await wait.call(1.6)
	await wait.call(1.5); var g0 := int(P.d.gold); if ho: w.qdone("slay")
	await wait.call(2.0); tell.call("after the host won, gold +%d" % (int(P.d.gold) - g0))
	if ho: m.net.give_lead(m.net.mates.keys()[0])
	await wait.call(2.0); tell.call("after the lead was handed over, net host %s" % m.net.is_host())
	if ho: print("PQ host tries to travel: ", m.can_lead())
	else: m.go_area(1)
	await wait.call(3.0); tell.call("after the guest chose the road")
	if ho: await shot("pq_hud2")
	else: w.packs_off = false; var pk: Dictionary = w.L.packs[4]; w.jump_to(Vector2(pk.x, pk.y) + Vector2(-2, 2)); w.L.start = w.me.p
	await wait.call(1.5); if ho: w.jump_to(w.others.values()[0].p + Vector2(0.5, 0.5))
	for i in 5: await wait.call(1.0); w.me.hp = w.S.maxhp
	tell.call("fighting, mobs %d kills %d" % [w.mobs.size(), w.kills]); await wait.call(1.0); print("PQ END ", who); get_tree().quit()

func shelf_test() -> void: # the market, the party list and reports, against a folder that plays iCloud
	set_process(false); var c: Cloud = m.cloud; var bad := 0; var wait := func(t_: float) -> void: await get_tree().create_timer(t_).timeout
	for f in DirAccess.get_files_at(Cloud.mock): DirAccess.remove_absolute(Cloud.mock + "/" + f)
	var u0 := P.uid(); var classes := ["warrior", "sorcerer", "rogue", "archer"]
	P.create("warrior", "Brand"); m.start_game(); gear(20); w.packs_off = true; P.d.gold = 250000
	for k in 14: P.d["uid"] = "othersmarket%04d" % (k % 5); var it: Dictionary = P.roll(8 + k * 2, [1, 2, 2, 3][k % 4], classes[k % 4], ["weapon", "helm", "armor", "gloves", "boots", "ring", "amulet"][k % 7]); w.H.bag = [it]; await c.sell(it, 200 * (k + 1))
	for k in 6: await c.ask("put", {"type": "Party", "id": "p_x%d" % k, "f": {"name": ["Hilda", "Orm", "Sigrun", "Ketil", "Astrid", "Leif"][k], "level": [18, 22, 7, 31, 20, 44][k], "area": k % 4, "num": 1 + k % 4, "code": 50000 + k, "uid": "someone%d" % k, "ver": Net.VER if k != 5 else 1}})
	P.d["uid"] = u0; c.mine = []; w.H.bag = []; for k in 9: w.H.bag.append(P.roll(20, [1, 2, 3][k % 3], "warrior"))
	P.settle_all(); ui.open("shop"); await wait.call(0.3); await shot("ck_shop"); ui.mk_u = false; ui.open("market"); c.browse("", true); await wait.call(0.8); print("SHELF for sale ", c.rows.size(), " cheapest ", c.rows[0].price); bad += int(c.rows.size() != 14 or int(c.rows[0].price) != 200)
	ui.sel = c.rows[2].it; ui.sel_from = "shop"; await wait.call(0.3); await shot("ck_buy"); var g0 := int(P.d.gold); var n0: int = w.H.bag.size(); var q: Dictionary = c.rows[2]; await c.buy(q); print("SHELF bought for ", q.price, " gold went ", g0 - int(P.d.gold), " bag ", n0, " to ", w.H.bag.size()); bad += int(g0 - int(P.d.gold) != int(q.price) or w.H.bag.size() != n0 + 1)
	await c.buy(q); bad += int(w.H.bag.size() != n0 + 1); print("SHELF bought twice? bag ", w.H.bag.size(), " gold ", g0 - int(P.d.gold))
	ui.mk_t = "sell"; ui.sel = w.H.bag[2]; ui.sel_from = "bag"; await wait.call(0.3); await shot("ck_sell"); var it2: Dictionary = w.H.bag[2]; var nm: String = it2.n; await c.sell(it2, 5000); await c.sell(w.H.bag[0], 700); await wait.call(0.4); print("SHELF mine ", c.mine.size(), " bag ", w.H.bag.size(), " away ", c.away().size()); bad += int(c.mine.size() != 2 or c.away().size() != 0)
	ui.mk_t = "mine"; ui.sel = null; await wait.call(0.3); await shot("ck_mine")
	var id_: String = c.mine.filter(func(z): return int(z.price) == 5000)[0].id; await c.ask("swap", {"id": id_, "field": "sold", "from": 0, "f": {"sold": 1, "buyer": "x"}}); g0 = int(P.d.gold); await c.collect(); print("SHELF ", nm, " sold, I got ", int(P.d.gold) - g0, " left ", c.mine.size()); bad += int(int(P.d.gold) - g0 != 4750 or c.mine.size() != 1)
	n0 = w.H.bag.size(); await c.back(c.mine[0]); print("SHELF took it back, bag ", n0, " to ", w.H.bag.size(), " left ", c.mine.size()); bad += int(w.H.bag.size() != n0 + 1 or c.mine.size() != 0)
	ui.open("party"); await wait.call(0.3); await shot("ck_party"); ui.open("find"); c.look(); await wait.call(0.8); await shot("ck_find"); print("SHELF parties ", c.folk.map(func(z): return z.name)); bad += int(c.folk.size() != 4)
	P.block("someone4", "Astrid"); c.look(); await wait.call(0.5); print("SHELF after a block ", c.folk.map(func(z): return z.name)); bad += int(c.folk.size() != 3)
	c.open_party(true); await wait.call(0.8); print("SHELF mine is out: ", FileAccess.file_exists(Cloud.mock + "/p_%s.json" % P.uid())); bad += int(not FileAccess.file_exists(Cloud.mock + "/p_%s.json" % P.uid())); await shot("ck_open"); c.open_party(false); await wait.call(0.6); bad += int(FileAccess.file_exists(Cloud.mock + "/p_%s.json" % P.uid()))
	await c.report({"u": "someone1", "n": "Orm"}, "Cheating", ["ha", "ha"]); bad += int(DirAccess.get_files_at(Cloud.mock).count("x") > 0 or Array(DirAccess.get_files_at(Cloud.mock)).filter(func(z): return z.begins_with("r_")).size() != 1)
	print("SHELF ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()

func taste_test() -> void: # the first jarl's secret, and the board that asks for more than corpses
	set_process(false); var bad := 0; var wait := func(t_: float) -> void: await get_tree().create_timer(t_).timeout
	for cls in ["warrior", "archer"]:
		P.d.heroes = []; P.d.cur_ = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]; P.create(cls, "Brand"); m.start_game(); w.packs_off = true; gear(8); w.H.l = 8; w.refresh(); for st in D.QUEST[0].size(): if D.QUEST[0][st][0] == "boss": w.H["q"] = st
		m.go_dungeon(1); await wait.call(0.5); w.jump_to(m.near_open(w.L, w.L.boss_at + Vector2(2, 2))); await wait.call(0.5); if w.bosses_alive.is_empty(): w.spawn_boss()
		var b: World.Mob = w.bosses_alive.values()[0]; b.awake = true; w.me.inv = 99.0; b.hp = 1.0; b.p = m.near_open(w.L, w.me.p + Vector2(1, 1)); w.robot = true; w.strike(b, 50.0, 0, w.me.p, {}); await wait.call(0.4)
		var g: int = D.TASTE[cls]; await wait.call(1.5); if cls == "warrior": await shot("taste_fall")
		await wait.call(7.5); if cls == "warrior": await shot("taste_hud")
		print("TASTE ", cls, " has ", P.d.cur_[g], " of ", D.GODS[g][0], " quest ", w.quest().slice(0, 3)); bad += int(int(P.d.cur_[g]) < 40)
		ui.open("bag"); await wait.call(0.3); if cls == "warrior": await shot("taste_bag")
		ui.rsel = g; ui.citem = w.H.eq.weapon; ui.open("carve"); await wait.call(0.3); while P.pour_no(w.H.eq.weapon, g) == "": P.pour(w.H.eq.weapon, g)
		ui.poured(); await wait.call(0.3); if cls == "warrior": await shot("taste_pour")
		print("TASTE weapon ", w.H.eq.weapon.gb, " awake ", P.gwake(w.H.eq.weapon), " lesson ", w.H.get("taste"), " gods ", w.S.get("gods")); bad += int(P.gwake(w.H.eq.weapon) != 1 or int(w.H.get("taste", 0)) != 2); ui.open("")
	# the board
	m.go_area(0); await wait.call(0.5)
	for a in 4:
		w.H.area = a; w.H.open = 4; m.go_area(a); await wait.call(0.3); w.H.tasks[str(a)] = {}; for i in 8: w.H.tasks[str(a)][str(i)] = 0
		for i in 8:
			var t: Array = D.TASKS[a][i]; var e := {"k": t[0]}
			for n in int(t[2]):
				match t[0]:
					"kill": w.tasks("kill", {"b": -1, "t": t[1], "el": "", "bo": false})
					"elite", "sober": w.tasks("kill", {"b": -1, "t": 99, "el": "ember", "bo": false})
					"bounty": w.tasks("kill", {"b": -1, "t": 99, "el": "", "bo": true})
					"ev": w.tasks("event", {"e": t[1]})
					"burst", "streak": w.tasks(t[0], {"n": t[1]})
					_: w.tasks(t[0], {})
			if int(w.H.tasks[str(a)][str(i)]) < int(t[2]): bad += 1; print("TASTE BAD task ", a, " ", i, " ", P.task_text(t), " ", w.H.tasks[str(a)][str(i)])
		w.H.tasks[str(a)] = {"0": 7, "1": 1, "2": 2, "6": 0}; ui.bans.clear(); ui.open("tasks"); await wait.call(0.3); await shot("board%d" % a); ui.open("")
	print("TASTE ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()

func sale_test() -> void: # nothing is locked until it is on sale; then one page is free, and buying opens the rest
	set_process(false); var bad := 0; var wait := func(t_: float) -> void: await get_tree().create_timer(t_).timeout
	Store.mock = -1; P.create("warrior", "Brand"); m.start_game(); gear(20); w.packs_off = true; bad += int(Store.pages() != P.PAGES or w.lk.size() != 10)
	ui.open("menu"); await wait.call(0.3); await shot("sale_menu"); ui.open("privacy"); await wait.call(0.3); await shot("sale_privacy")
	for k in 60: P.put(P.d.stash, P.roll(20, 1, "warrior"), P.PAGES); w.H.bag = [P.roll(20, 2, "warrior")]
	P.settle_all(); Store.mock = 0; bad += int(Store.pages() != 1); w.refresh(); ui.open("menu"); await wait.call(0.3); await shot("sale_menu2"); ui.open("stash"); ui.page = 1; await wait.call(0.3); await shot("sale_stash"); var n: int = P.d.stash.size(); print("SALE stash holds ", n)
	ui.open("full"); await wait.call(0.3); await shot("sale_full"); await ui.sale("buy"); await wait.call(0.3); await shot("sale_bought"); bad += int(Store.pages() != P.PAGES or w.lk.size() != 11 or P.d.stash.size() != n)
	ui.open(""); m.go_area(0); await wait.call(1.0); await shot("sale_glow"); print("SALE ", "OK" if bad == 0 else "BAD %d" % bad); get_tree().quit()

func lord_test() -> void: # every lord is made to run into his own furniture, takes a heavy blow, kneels and gets up
	set_process(false); P.create("warrior", "Brand"); m.start_game(); gear(24); w.packs_off = true; var wait := func(t_: float) -> void: await get_tree().create_timer(t_).timeout
	for a in 5:
		if a < 4: m.load_zone({"k": "z", "kind": "dun", "area": a, "which": 1, "seed": 77 + a, "tier": 0})
		else: m.go_deep(5)
		await wait.call(0.6); var b: World.Mob = null
		w.jump_to(m.near_open(w.L, w.L.boss_at + Vector2(3, 3))); await wait.call(0.4); if w.bosses_alive.is_empty(): w.spawn_boss()
		b = w.bosses_alive.values()[0]; b.awake = true; b.mhp *= 900.0; b.hp = b.mhp; w.me.inv = 99.0; await wait.call(0.3); var i: int = -1; var n0 := 0
		for q in w.L.props: if q[2] in ["pillar"] or w.L.FRAIL.has((q[2] as String).rstrip("0123456789")) and int(q[3]) == 1: n0 += 1
		i = w.L.frail(w.L.boss_at + Vector2(-3, -3), 9.0); if i < 0: print("LORD BAD ", a, " nothing stands here"); continue
		var pp_ := Vector2(w.L.props[i][0], w.L.props[i][1]); var nm: String = w.L.props[i][2]; var dv: Vector2 = (pp_ - w.L.boss_at).normalized(); b.p = m.near_open(w.L, pp_ - dv * 5.0); dv = (pp_ - b.p).normalized(); w.H.eq = {}; w.refresh(); w.jump_to(m.near_open(w.L, b.p - dv.orthogonal() * 3.4)); b.poise = 0.0; b.stun = 0.0; b.stunok = w.T + 99.0; b.pt = 9.0; b.cd = 9.0; b.an = "w"; b.cv = dv * 13.0; b.chg = 0.9; w.me.inv = 99.0
		var t0: float = w.T; while b.stun <= 0.0 and w.T - t0 < 2.0: await get_tree().process_frame
		await wait.call(0.10); await shot("lord%d_hit" % a); await wait.call(1.1); await shot("lord%d_knee" % a); print("LORD ", "OK " if b.stun > 0.0 and w.L.props[i][2] == "" and w.L.clear(pp_, 0.3) else "BAD ", b.nm, " into ", nm, " stunned ", snappedf(b.stun, 0.1), " open ", w.L.clear(pp_, 0.3))
		while b.stun > 0.0: await get_tree().process_frame
		await wait.call(0.5); b.pt = 9.0; b.cd = 9.0; b.flin = 0.30; await wait.call(0.06); await shot("lord%d_blow" % a)
	print("LORD END"); get_tree().quit()

func pages() -> void: # a few screens, still
	set_process(false); P.create("warrior", "Brand"); m.start_game(); w.H.found = 9; w.H.cast = 9; gear(24); w.packs_off = true; w.H.area = 2; m.go_area(2); await get_tree().create_timer(1.0).timeout
	for q in ["party", "filter", "bag", "tasks", "tree"]:
		ui.open(q); P.d.opt["fi"] = 1 if q == "filter" else 0
		if q == "tasks": w.H.area = 2; w.H["q"] = 6; w.H.tasks["2"] = {"4": 2, "0": 5}; w.track("4")
		ui.queue_redraw(); await get_tree().create_timer(0.5).timeout; await shot("page_" + q)
	ui.open(""); w.fury = 1.0; w.me.hp = w.S.maxhp * 0.55; w.streak = 120; w.streak_t = 3.2; w.streaked.emit("Widowmaker"); await get_tree().create_timer(0.3).timeout; await shot("page_streak")
	P.d.heroes = []; P.d.cur = -1; P.d["again"] = 1; m.to_title(); await get_tree().create_timer(1.0).timeout; await shot("page_title"); print("PAGES END"); get_tree().quit()
func reset_test() -> void: # everyone starts again, once, and nothing is thrown away
	set_process(false); P.persist = true; for q in ["grimholt.json", "grimholt.json.bak", "grimholt_before_%d.json" % P.GEN]: DirAccess.open("user://").remove(q)
	var old_ := {"v": 1, "gold": 777, "stash": [], "heroes": [P.blank("warrior", "Old"), P.blank("rogue", "Older")], "cur": 1, "opt": {"snd": 0.4, "mus": 0.2, "shake": 0.0}, "uid": "abcdefghjkmnpqrs", "block": {"zz": "Rude"}, "cur_": [9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "gbv_": 1}
	var f := FileAccess.open(P.FILE, FileAccess.WRITE); f.store_string(JSON.stringify(old_)); f.close(); P.boot()
	var kept = JSON.parse_string(FileAccess.get_file_as_string("user://grimholt_before_%d.json" % P.GEN)); var a: bool = P.d.heroes.is_empty() and int(P.d.gold) == 0 and P.d.cur_.all(func(v): return int(v) == 0) and P.d.has("again")
	var b: bool = kept is Dictionary and kept.heroes.size() == 2 and int(kept.gold) == 777; var c: bool = is_equal_approx(P.d.opt.snd, 0.4) and P.d.uid == "abcdefghjkmnpqrs" and P.is_blocked("zz")
	P.boot(); var d: bool = P.d.heroes.is_empty(); P.create("archer", "New"); P.d.gold = 55; P.save(); P.boot(); var e: bool = P.d.heroes.size() == 1 and int(P.d.gold) == 55 and P.d.heroes[0].n == "New"
	print("RESET ", "OK" if a and b and c and d and e else "BAD", " wiped ", a, " kept aside ", b, " settings and blocks ", c, " only once ", d and e); get_tree().quit()
func war() -> void: # how fast does a strong hero go through the endless dungeons
	set_process(false); var cls: String = m.arg.get("cls", "warrior"); P.create(cls, "Bot"); m.start_game(); w.set_process(false); w.auto_on = true; w.robot = true; step = 1; w.H.open = 4; w.H["bd3_0"] = 1; w.H.area = 3; w.H.q = 9
	for ds in str(m.arg.get("d", "1,5,10")).split(","):
		var d := int(ds); var l := 38 + 2 * d; w.H.l = mini(60, 38 + d); gear(l + int(m.arg.get("gl", "0"))); w.H.l = mini(60, 38 + d); w.H.sp = 0; w.H.wl = {D.CLS[cls].w[0]: [mini(25, 12 + d), 0.0]}; var gi := 0
		for k in ["weapon", "helm", "armor"]: w.H.eq[k]["gb"] = {"g": [4, 7, 5][gi], "v": mini(10, 3 + d), "p": 0}; gi += 1
		w.refresh(); w.me.hp = w.S.maxhp; w.H.ab = d - 1; m.go_deep(d); goal = Vector2.ZERO; path = []; avoid.clear(); var k0: int = w.kills; var dd := deaths; var t0 := sim; lk = w.kills; ls = sim; var win: Array = []; var peak := 0; var many := 0; var nmob := 0; var lost_ := 0.0; var low := 1.0
		for k in w.L.packs: nmob += k.mobs.size()
		var w0: float = sim
		while sim - t0 < 420.0 and int(w.H.get("ab", 0)) < d and w.L.kind == "dun":
			var hp0: float = w.me.hp; tick(1.0 / 30.0); lastl = int(w.H.l); many = maxi(many, w.mobs.size()); lost_ += maxf(0.0, hp0 - w.me.hp) / w.S.maxhp; low = minf(low, w.me.hp / w.S.maxhp)
			if sim - w0 >= 5.0: w0 = sim; win.append(w.kills); if win.size() > 2: peak = maxi(peak, w.kills - int(win[win.size() - 3]))
		var mn := (sim - t0) / 60.0; var plain: float = D.hp_at(w.L.lvl) * D.MOB[0].hp / (w.S.wd * D.WPN[w.S.w].m * (1.0 + w.S.critc * (w.S.critm - 1.0)))
		print("WAR %s depth %d  level %d  dps %d  mobs in it %d  killed %d in %.1f min = %d a minute, best 10 s %d, most at once %d, hits for a draugr %.1f, deaths %d, life %d, lost %.1f lives, lowest %d%%" % [cls, d, int(w.H.l), P.dps(w.H), nmob, w.kills - k0, mn, int((w.kills - k0) / maxf(mn, 0.01)), peak, many, plain, deaths - dd, int(w.S.maxhp), lost_, int(low * 100)])
	print("WAR END"); get_tree().quit()
func hall_test() -> void: # a look at every lord's hall
	set_process(false); P.create("warrior", "Brand"); m.start_game(); w.H.found = 9; w.H.cast = 9; gear(24); w.packs_off = true
	for q in [[0, 1], [1, 1], [2, 1], [3, 2], [3, 1]]:
		w.H.area = q[0]; m.load_zone({"k": "z", "kind": "dun", "area": q[0], "which": q[1], "seed": 77 + q[0], "tier": 0}); w.me.inv = 99.0; w.jump_to(m.near_open(w.L, w.L.boss_at + Vector2(2.2, 2.6))); await get_tree().create_timer(1.6).timeout; await shot("hall%d%d" % q)
		if not w.bosses_alive.is_empty(): print("HALL ", w.bosses_alive.values()[0].nm)
	print("HALL END"); get_tree().quit()
func deal_test() -> void: # two friends trade, then one blocks the other
	set_process(false); var who: String = m.arg.role; var ho: bool = who == "host"; P.create("warrior" if ho else "archer", "Brand" if ho else "Signy"); m.start_game(); w.packs_off = true; gear(12); P.d.gold = 5000 if ho else 300; w.H.bag = []; for k in 5: w.H.bag.append(P.roll(12, [1, 2, 3, 1, 2][k], "archer" if ho else "warrior"))
	P.settle_all(); var wait := func(t_: float) -> void: await get_tree().create_timer(t_).timeout
	if ho: await wait.call(0.3); ui.open("party"); await wait.call(0.5); await shot("deal_alone"); ui.open("")
	m.start_net()
	if ho: m.net.listen(7793, 2)
	else: await wait.call(float(m.arg.get("late", "1"))); m.net.dial("127.0.0.1", 7793, 2)
	var q := 0.0; while not (m.net and m.net.settled and m.net.mates.size()) and q < 25: await wait.call(0.2); q += 0.2
	await wait.call(2.5); var k: int = m.net.mates.keys()[0]; var mine: Dictionary = w.H.bag[2]; var nm: String = mine.n; print("DEAL ", who, " with ", m.net.mates[k].n, " gives ", nm, " bag ", w.H.bag.size(), " gold ", P.d.gold)
	if ho: ui.open("party"); await wait.call(0.4); await shot("deal_party"); ui.mate = k; await wait.call(0.3); await shot("deal_mate"); ui.mate = -1; ui.open(""); await wait.call(4.0)
	else: await wait.call(3.0); ui.ask_trade(k, "Brand")
	if ho:
		print("DEAL host sees ", ui.trade.get("st")); await shot("deal_asked"); ui.trade.st = "on"; P.d["held"] = ui.trade.mine; ui.tsend(k, {"k": "tr", "s": "yes", "n": w.H.n}); ui.open("trade")
	else: await wait.call(3.0)
	await wait.call(1.5); print("DEAL ", who, " screen ", ui.scr, " state ", ui.trade.get("st")); if ui.scr != "trade": print("DEAL BAD no screen"); get_tree().quit(); return
	w.H.bag.erase(mine); ui.trade.mine.append(mine); if ho: ui.trade.gold = 1000
	ui.put_out(); await wait.call(2.0); print("DEAL ", who, " offered ", ui.trade.their.map(func(z): return z.n), " gold ", ui.trade.tgold, " held ", (P.d.held as Array).size()); if ho: ui.sel = ui.trade.their[0]; ui.sel_from = "their"; await wait.call(0.3); await shot("deal_table")
	else: await wait.call(1.0)
	ui.trade.l1 = true; ui.tsend(k, {"k": "tr", "s": "lock", "v": true}); await wait.call(2.0); ui.trade.o1 = true; ui.tsend(k, {"k": "tr", "s": "ok"}); ui.trade_try(); await wait.call(2.5)
	var got: Array = w.H.bag.map(func(z): return z.n); var okd: bool = got.size() == 5 and not got.has(nm) and P.d.gold == (4000 if ho else 1300) and ui.trade.is_empty() and (P.d.held as Array).is_empty(); print("DEAL ", "OK " if okd else "BAD ", who, " bag ", got.size(), " gold ", P.d.gold, " still has it ", got.has(nm))
	if ho: await shot("deal_done")
	# a trade called off gives everything back
	if ho: await wait.call(1.5); ui.ask_trade(k, "Signy"); await wait.call(3.0)
	else: await wait.call(3.5); if ui.trade.size(): ui.trade.st = "on"; P.d["held"] = ui.trade.mine; ui.tsend(k, {"k": "tr", "s": "yes", "n": w.H.n}); ui.open("trade"); await wait.call(1.5)
	if ui.trade.size(): var it: Dictionary = w.H.bag[0]; w.H.bag.erase(it); ui.trade.mine.append(it); ui.put_out()
	await wait.call(1.5); if not ho: ui.open("bag")
	await wait.call(1.5); print("DEAL ", "OK " if w.H.bag.size() == 5 and ui.trade.is_empty() else "BAD ", who, " after calling it off, bag ", w.H.bag.size()); ui.open("")
	ui.speak("nice trade you fucker" if not ho else "hello"); await wait.call(1.5); print("DEAL ", who, " read ", ui.said.map(func(z): return z[1]))
	if ho: await wait.call(1.0); P.block(str(m.net.mates[k].u), "Signy"); m.party_leave(); await wait.call(0.5); ui.open("party"); await wait.call(0.3); await shot("deal_blocked"); ui.blocks = true; await wait.call(0.3); await shot("deal_blocks"); ui.blocks = false; ui.open(""); m.start_net(); m.net.listen(7794, 2)
	else: await wait.call(5.0); print("DEAL guest was left: ", m.net == null, " ", m.party_say); if m.net: m.party_leave()
	if not ho: m.start_net(); m.net.dial("127.0.0.1", 7794, 2)
	await wait.call(5.0); print("DEAL ", "OK " if m.net == null or m.net.mates.is_empty() else "BAD ", who, " meets again: ", m.party_say); print("DEAL END ", who); get_tree().quit()

func old_test() -> void: # the people already playing keep everything
	set_process(false); var of := FileAccess.open("user://grimholt.json", FileAccess.WRITE); of.store_string(FileAccess.get_file_as_string("/tmp/oldsave.json")); of.close(); P.boot(); print("OLD heroes ", P.d.heroes.size(), " gold ", P.d.gold, " blood ", P.d.cur_)
	for i in P.d.heroes.size():
		P.d.cur = i; m.start_game(); await get_tree().create_timer(1.0).timeout; var H: Dictionary = w.H
		print("OLD ", H.n, " level ", H.l, " in ", w.L.def.n, " quest ", w.quest().slice(0, 3), " at ", w.qat().round() if w.qat() != Vector2.INF else "elsewhere", " open ", H.open, " life ", int(w.S.maxhp), " worn ", H.eq.values().filter(func(q): return q.size() > 0).size(), " bag ", H.bag.size())
		for s in ["bag", "tree", "tasks", "shop", "gamble", "stash", "map", "party", "menu", "filter", "carve", "work"]:
			if s == "carve" and not ui.has_method("s_carve"): continue
			ui.open(s); if s == "bag" and H.bag.size(): ui.sel = H.bag[0]; ui.sel_from = "bag"
			ui.queue_redraw(); await get_tree().process_frame; await get_tree().process_frame
		ui.open(""); w.robot = true; await get_tree().create_timer(1.5).timeout
	print("OLD END"); get_tree().quit()
