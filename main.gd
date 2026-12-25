extends Node
## Puts the pieces together: window, travel, saves, the party, and the test robot.
var w: World; var ui: UI; var snd: Snd; var view: TextureRect; var net: Net; var party_say := ""; var bot := false; var gc: GC; var cloud: Cloud; var store: Store; var last_party := 0; var save_t := 0.0; var arg := {}; var shard: Shard; var zone := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var p := a.trim_prefix("--").split("="); arg[p[0]] = p[1] if p.size() > 1 else "1"
	P.boot(); w = World.new(); add_child(w); snd = Snd.new(); add_child(snd); w.snd = snd; shard = Shard.new(); shard.w = w; w.shard = shard; add_child(shard); shard.url = arg.get("server", FileAccess.get_file_as_string("res://server.txt").strip_edges() if FileAccess.file_exists("res://server.txt") else "")
	shard.joined.connect(func(): w.moved_in(); placed()); shard.lost.connect(placed); shard.asked.connect(asked)
	view = TextureRect.new(); view.texture = w.vp.get_texture(); view.stretch_mode = TextureRect.STRETCH_SCALE; view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; view.mouse_filter = Control.MOUSE_FILTER_IGNORE; w.vm = ShaderMaterial.new(); w.vm.shader = load("res://shaders/view.gdshader"); view.material = w.vm; add_child(view)
	ui = UI.new(); ui.w = w; ui.m = self; add_child(ui); gc = GC.new(); add_child(gc); cloud = Cloud.new(); cloud.m = self; cloud.w = w; add_child(cloud); store = Store.new(); add_child(store); Store.mock = int(arg.get("store", "-1")); Cloud.mock = str(arg.get("cloud", "")); get_viewport().size_changed.connect(fit); fit(); w.leveled.connect(P.save); w.hollow_won.connect(func(): hdone[int(w.L.get_meta("which", 0))] = 1)
	if snd: snd.music("hub")
	gc.check(); seat(); if arg.has("test"): add_child(load("res://test/bot.gd").new())
func asked(d: Dictionary) -> void:
	if net == null and ui.ask.is_empty(): ui.ask = {"n": str(d.n).left(12), "l": int(d.l), "code": str(d.code)}; w.sfx("page")
func fit() -> void:
	var px := Vector2(get_viewport().get_visible_rect().size); var z := maxi(1, int(round(px.y / 415.0))); w.resize(px, z); view.size = w.vs * z; ui.fit(px, z)
var fps_a := 60.0; var fps_l := 60.0; var fps_t := 0.0 # how this phone is coping, for the menu
func _process(dt: float) -> void:
	if dt > 0.0 and not w.paused: fps_a = lerpf(fps_a, 1.0 / dt, 0.02); fps_t += dt; fps_l = minf(fps_l, fps_a); if fps_t > 60.0: fps_t = 0.0; fps_l = fps_a
	view.position = -((w.camf - w.camf.floor()) * w.Z).round() if w.L else Vector2.ZERO; view.visible = w.L != null
	save_t += dt; if save_t > 25.0 and w.L and w.H.size(): save_t = 0.0; P.save()
	var sy := OS.get_environment("GH_GC_SAY")
	if sy != "":
		var js = JSON.parse_string(sy); if js is Dictionary and int(js.get("n", 0)) != last_say: last_say = int(js.n); heard(js)
	var vs_ := OS.get_environment("GH_GC_VOX")
	if vs_ != vox.raw:
		vox.raw = vs_; var jv = JSON.parse_string(vs_)
		if jv is Dictionary:
			vox.on = bool(jv.get("on", false)); vox.talk = {}; for k in jv.get("talk", []): vox.talk[int(k)] = 1
			var why := str(jv.get("why", "")); if why != "" and why != vox.why: vox.want = false; w.feed.emit(why, UI.GOLD); party_say = why
			vox.why = why
	var s := OS.get_environment("GH_GC_PARTY")
	if s != "":
		var j = JSON.parse_string(s); if j is Dictionary and int(j.get("n", 0)) != last_party: last_party = int(j.n); meeting = false; join("127.0.0.1", int(j.port), int(j.get("players", 2)))
func _notification(n: int) -> void: if n in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT] and w and w.L: P.save()
func seat() -> void: # everyone you have made, sat round one fire
	w.attract = true; w.H = P.blank("warrior", ""); w.H.eq["weapon"] = P.plain("weapon", "s", 1); w.refresh(); var l := Level.new().overworld(0); w.enter(l); w.guests.clear(); w.me.p = l.hub + Vector2(1.4, 1.4); w.camf = World.iso(w.me.p) - w.vs / 2 - Vector2(0, 26); var hs: Array = P.d.heroes; var n := mini(hs.size(), 6)
	for i in n: var a := PI * 0.25 + (i - (n - 1) / 2.0) * -0.52; var p := l.hub + Vector2(cos(a), sin(a)) * 3.1; w.guests.append({"p": p, "w": hs[i].eq.weapon.w if hs[i].eq.has("weapon") and (hs[i].eq.weapon as Dictionary).size() else D.CLS[hs[i].cls].w[0], "dir": 0, "an": "i", "on": false, "lk": P.look(hs[i])})
	for i in l.props.size(): # clear a space round the fire
		var q := Vector2(l.props[i][0], l.props[i][1]); if q.distance_to(l.hub) > 0.6 and w.guests.any(func(g): return absf((q.x - q.y) - (g.p.x - g.p.y)) < 2.2 and (q.x + q.y) - (g.p.x + g.p.y) > -1.0 and (q.x + q.y) - (g.p.x + g.p.y) < 4.5): l.props[i][0] = -90.0
	for o in l.objs: if Vector2(o.x, o.y).distance_to(l.hub) < 5.0 and o.k == "flag": o.x = -90.0
	var logo := func(q: Vector2) -> bool: var d := World.iso(q) - World.iso(w.me.p); return absf(d.x) < 290.0 and d.y < -84.0 # nothing stands behind the name
	for i in l.props.size(): if logo.call(Vector2(l.props[i][0], l.props[i][1])) and l.props[i][2] != "campfire": l.props[i][0] = -90.0
	for o in l.objs: if logo.call(Vector2(o.x, o.y)): o.x = -90.0
	ui.fade = 1.0; ui.bans.clear(); snd.music("hub")
func start_game() -> void:
	if Cloud.here(): cloud.collect() # did anything sell while you were away
	P.settle_all()
	w.attract = false; w.guests.clear(); w.H = P.cur(); w.kills = 0; w.fury = 0.0; w.flask = 3.0; w.streak = 0; w.refresh(); go_area(int(w.H.area)); ui.open("")
func to_title() -> void: party_leave(); shard.leave(); ui.scr = "title"; ui.confirm = ""; w.paused = true; seat()
func can_lead() -> bool:
	if net and not net.is_host(): w.feed.emit("Only the party leader can choose the road", UI.RED); return false
	return true
var hs := 0; var hdone := {}
func go_area(i: int, from_dun := false) -> void: # come back out where you went in; arrive anew and the ground has changed
	if not can_lead(): return
	if not from_dun or hs == 0: hs = randi() % 999983 + 1; hdone = {}
	load_zone({"hs": hs, "hd": hdone.keys(), "k": "z", "kind": "over", "area": i, "tier": int(w.H.tier), "back": from_dun, "which": w.L.get_meta("which", 1) if from_dun and w.L else 1})
func go_dungeon(which: int) -> void:
	if not can_lead(): return
	var a: int = w.L.area
	if which >= 3: # one of the places nobody told you about
		for o in w.L.objs: if o.k == "door" and int(o.to) == which: load_zone({"k": "z", "kind": "dun", "area": a, "which": which, "seed": randi() % 1000000, "tier": int(w.H.tier), "th": o.th, "hl": o.lv}); return
		return
	if which == 1 and not ui.door_open(a): var qs: Array = w.quest(); w.feed.emit("Sealed. First: %s" % qs[2], UI.RED); w.banner.emit("The door will not move", "First: %s" % qs[2], UI.RED); return
	load_zone({"k": "z", "kind": "dun", "area": a, "which": which, "seed": randi() % 1000000, "tier": int(w.H.tier)})
func go_deep(d: int) -> void: # down, and down again
	if not can_lead(): return
	load_zone({"k": "z", "kind": "dun", "area": int(w.H.area), "which": 1, "seed": randi() % 1000000, "tier": 0, "deep": d, "ds": int(w.H.get("dseed", 1))})
	w.banner.emit(Level.under(d), "%s's blood runs here" % D.GODS[D.god_of(d)][0], D.GODS[D.god_of(d)][1])
func port_home(f: Dictionary) -> void: f["z"] = zone.duplicate(true); load_zone({"k": "z", "kind": "over", "area": w.L.area, "tier": int(w.H.tier), "back": false, "which": 1, "hs": hs, "hd": hdone.keys()}); w.home_from = f
func port_back(f: Dictionary) -> void: load_zone(f.z, f.lv, f.p)
func load_zone(z: Dictionary, was: Level = null, at := Vector2.INF) -> void:
	var l := was if was else Level.new(); var p := at; w.home_from = {}
	if was: pass
	elif z.kind == "over":
		l.overworld(clampi(int(z.area), 0, 3), int(z.tier)); var dn := {}; for q in z.get("hd", []): dn[int(q)] = 1
		if int(z.get("hs", 0)) > 0: l.hollows(int(z.hs), dn)
		if z.get("back", false):
			var o: Vector2 = l.door_at if int(z.get("which", 1)) == 1 else l.door2_at if int(z.which) == 2 else l.holes[clampi(int(z.which) - 3, 0, l.holes.size() - 1)] if l.holes.size() else l.door_at
			p = near_open(l, o + Vector2(3.0, 3.0))
	else: l.theme = clampi(int(z.get("th", -1)), -1, D.HOLLOW.size() - 1); l.hlv = clampi(int(z.get("hl", 1)), 1, 200); l.dungeon(clampi(int(z.area), 0, 3), int(z.which), int(z.seed), int(z.tier), int(z.get("deep", 0)), int(z.get("ds", 0))); l.set_meta("which", int(z.which))
	if net: for k in net.mates: net.mates[k].net = Vector2(-50, -50); net.mates[k].p = Vector2(-50, -50)
	zone = z; shard.leave(); w.enter(l, p); P.save()
	if z.kind == "over" and shard.has(): shard.go(int(z.area), int(z.tier), int(z.get("room", -1)))
	else: placed()
func placed() -> void: # now we know which copy we are in; tell the party
	if zone.is_empty(): return
	if w.sh(): zone["room"] = shard.room
	if net and net.is_host(): net.cur_zone = zone; net.send(zone)
func near_open(l: Level, p: Vector2) -> Vector2:
	for r in 12: for a in 12: var q := p + Vector2.from_angle(a * TAU / 12) * r * 0.5; if l.clear(q, 0.35): return q
	return l.start
# ------------------------------------------------------------ friends
func gc_ok() -> bool: return GC.here()
var meeting := false; var last_say := 0
func party_meet(code: int, say := "") -> void: # the same number on both phones, and no invitation in between
	party_say = "Asking Game Center..."
	if not await gc.check(): await gc.ask("login"); party_say = "Sign in to Game Center, then try again."; return
	var r := await gc.ask("meet", {"code": code}); meeting = r.has("shown"); party_say = (say if say != "" else "Looking for whoever typed %04d. Keep this open on both phones." % code) if meeting else "Game Center did not answer. Try again."
# voices: off until you turn them on, and only ever between the people in the party
var vox := {"raw": "", "want": false, "mic": true, "on": false, "talk": {}, "why": ""}; var hush := {}
func voice(on: bool, mic: bool) -> void: vox.want = on; vox.mic = mic; vox.why = ""; tune()
func tune() -> void:
	if net: gc.ask("voice", {"on": vox.want, "mic": vox.mic, "id": net.id, "hush": hush.keys()})
func mute(id: int) -> void:
	if hush.has(id): hush.erase(id)
	else: hush[id] = 1
	if vox.want: tune()
func party_unmeet() -> void: meeting = false; party_say = ""; gc.ask("unmeet")
func heard(d: Dictionary) -> void: # Game Center said something worth passing on
	meeting = false; if cloud.open or cloud.joining > 0.0: return # it asks again by itself
	if str(d.get("say", "")) == "cancelled": party_say = "No one was invited."
	else: party_say = "Game Center: %s" % str(d.get("why", "it could not be done.")).left(150)
func party_invite() -> void:
	party_say = "Asking Game Center..."
	if not await gc.check(): await gc.ask("login"); party_say = "Sign in to Game Center, then invite again."; return
	var r := await gc.ask("party"); party_say = "Pick up to three friends." if r.has("shown") else "Game Center did not answer. Try again."
func join(addr: String, port: int, n: int) -> void: party_leave(); start_net(); net.dial(addr, port, n); party_say = "Friends are on their way..."
func follow(z: Dictionary) -> void: # the leader has chosen a road
	if z.kind == "over" and w.L and w.L.kind == "over" and w.L.area == int(z.area) and w.L.tier == int(z.tier) and (not w.sh() or int(z.get("room", -1)) == shard.room): zone = z; return
	ui.open(""); load_zone(z)
func start_net() -> void:
	net = Net.new(); net.w = w; w.net = net
	net.zone.connect(follow)
	net.changed.connect(func(): meeting = false; party_say = "%d players in the party." % w.party(); if net and net.settled and net.is_host() and net.cur_zone.is_empty() and w.L: placed())
	net.lead.connect(func(k): w.quest_step.emit(); w.feed.emit("You lead the party now" if k == net.id else "%s leads the party now" % net.mates[k].n if net.mates.has(k) else "The party has a new leader", UI.GOLD))
	net.lost.connect(func(why): party_say = why; w.feed.emit(why, UI.GOLD); w.net = null; net = null; if vox.want: vox.want = false; vox.on = false; gc.ask("voice", {"on": false, "mic": false, "id": 0, "hush": []}))
func invite_player(id: int) -> void: # someone you met out there
	if net == null: start_net(); net.dial_ws(shard.url, code(), true)
	if net.code == "": w.feed.emit("This party came through Game Center. Invite from there.", UI.RED); return
	shard.to(id, {"k": "ask", "code": net.code, "n": w.H.n, "l": int(w.H.l)}); w.feed.emit("You wave them over", UI.GOLD); party_say = "Waiting for an answer..."
func code() -> String:
	var c := ""; for i in 10: c += "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"[randi() % 32]
	return c
func join_code(c: String) -> void: party_leave(); start_net(); net.dial_ws(shard.url, c, false)
func party_leave() -> void: if net: net.shut("You left the party.")
