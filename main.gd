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
			vox.talk = {}; for k in jv.get("talk", []): vox.talk[int(k)] = 1
			vox.is = int(jv.get("is", 0)); vox.lv = int(jv.get("lv", 0)); vox.sent = int(jv.get("sent", 0)); vox.got = int(jv.get("got", 0)); if vox.lv > 0: vox.heard = Time.get_ticks_msec() * 0.001
			var why := str(jv.get("why", "")); var tr_ := int(jv.get("try", 0)); if why != "" and (why != vox.why or tr_ != vox.try): vox.mode = int(jv.get("want", 0)); w.feed.emit(why, UI.GOLD); party_say = why
			vox.why = why; vox.try = tr_
	voices(dt)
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
	else: l = Level.dig(clampi(int(z.area), 0, 3), int(z.which), int(z.seed), int(z.tier), int(z.get("deep", 0)), int(z.get("ds", 0)), clampi(int(z.get("th", -1)), -1, D.HOLLOW.size() - 1), clampi(int(z.get("hl", 1)), 1, 200)); l.set_meta("which", int(z.which))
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
# voices: you hear your party from the start. your own microphone stays shut until you open it, and it is only ever for the people in the party
var vox := {"raw": "", "mode": 0, "mic": true, "is": 0, "lv": 0, "heard": -99.0, "talk": {}, "why": "", "try": 0, "sent": 0, "got": 0, "sure": false, "at": 0.0, "s0": 0, "g0": {}, "seen": {}, "begun": false, "tick": 0.0}; var hush := {}
func voice(mode: int, mic := true) -> void: # 0 off, 1 only listen, 2 talk
	if mode != vox.mode and mode != 1: P.d.opt["vc"] = 1 if mode == 2 else -1 # and it is like that the next time too
	vox.mode = mode; vox.mic = mic; vox.s0 = vox.sent; vox.at = 0.0; tune(); if net: net.hi_t = 0.0
func voices(dt: float) -> void:
	if w and w.snd: w.snd.talking = net != null and vox.talk.size() > 0
	if net == null or w == null: return
	if not vox.begun and net.settled and net.mates.size():
		vox.begun = true; vox.seen = {}; vox.sure = false; vox.mic = true; var o := int(P.d.opt.get("vc", 0)); vox.mode = 2 if o > 0 else 0 if o < 0 else 1; tune()
		if o > 0 and gc_ok(): w.feed.emit("Your microphone is on. Your party can hear you", Color("a8d890"))
	if net.vc != vox.is: net.vc = vox.is; net.hi_t = 0.0
	net.vg = vox.got; vox.tick -= dt; if vox.tick > 0.0: return
	vox.tick = 1.0
	for k in net.mates: # say it when a friend starts talking
		var c := int(net.mates[k].get("vc", 0)); if c == 2 and int(vox.seen.get(k, 0)) != 2 and not hush.has(k): w.feed.emit("%s turned on voice chat" % net.mates[k].n + (". Tap Talk to answer" if vox.is != 2 and gc_ok() else ""), Color("a8d890")); w.sfx("tick", -4)
		vox.seen[k] = c
	if vox.is != 2 or vox.sure: return
	if vox.at <= 0.0: vox.at = 1.0; vox.s0 = vox.sent; vox.g0 = {}; for k in net.mates: vox.g0[k] = int(net.mates[k].get("vg", 0))
	else: # I have talked for a while: did any of it get there? if not, send it the slow and certain way
		vox.at += 1.0; if vox.at < 9.0: return
		vox.at = 0.0; if vox.sent - vox.s0 < 4: return
		var who := net.mates.keys().filter(func(k): return int(net.mates[k].get("vc", 0)) > 0 and vox.g0.has(k)); if who.size() and who.all(func(k): return int(net.mates[k].get("vg", 0)) <= int(vox.g0[k])): vox.sure = true; tune()
func voice_line() -> String: # how it stands, in plain words
	var o := ""
	match int(vox.mode):
		2: o = "Voice chat is starting..." if vox.is != 2 else "Your microphone is muted." if not vox.mic else "Your microphone hears you." if Time.get_ticks_msec() * 0.001 - vox.heard < 4.0 else "Say something. Your microphone has not heard you yet."
		1: o = "You can hear your party. Turn on voice chat to talk."
		_: o = "Voice chat is off."
	if net: for k in net.mates: if net.mates[k].has("vc"): o += "  %s %s." % [net.mates[k].n, "is muted" if hush.has(k) else ["has voice chat off", "can hear you, but can't talk yet", "can talk and hear"][clampi(int(net.mates[k].vc), 0, 2)]]
	return o
func tune() -> void:
	if net: gc.ask("voice", {"mode": vox.mode, "mic": vox.mic, "id": net.id, "hush": hush.keys(), "sure": vox.sure})
func mute(id: int) -> void:
	if hush.has(id): hush.erase(id)
	else: hush[id] = 1
	if vox.mode > 0: tune()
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
	net.lost.connect(func(why): party_say = why; w.feed.emit(why, UI.GOLD); w.net = null; net = null; if vox.begun: vox.begun = false; vox.mode = 0; vox.is = 0; vox.talk = {}; gc.ask("voice", {"mode": 0, "mic": false, "id": 0, "hush": []}))
func invite_player(id: int) -> void: # someone you met out there
	if net == null: start_net(); net.dial_ws(shard.url, code(), true)
	if net.code == "": w.feed.emit("This party came through Game Center. Invite from there.", UI.RED); return
	shard.to(id, {"k": "ask", "code": net.code, "n": w.H.n, "l": int(w.H.l)}); w.feed.emit("You wave them over", UI.GOLD); party_say = "Waiting for an answer..."
func code() -> String:
	var c := ""; for i in 10: c += "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"[randi() % 32]
	return c
func join_code(c: String) -> void: party_leave(); start_net(); net.dial_ws(shard.url, c, false)
func party_leave() -> void: if net: net.shut("You left the party.")
