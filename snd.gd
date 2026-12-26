class_name Snd extends Node
## Sounds: many takes of each, placed left and right of you and far or near; the air of the place; and music that knows when you fight.
var bank := {}; var flat: Array = []; var near: Array = []; var last := {}; var took := {}; var R := RandomNumberGenerator.new(); var px := Vector2(1912, 880); var z := 2.0
var mus: Array = []; var drm: Array = []; var air: Array = []; var fire: AudioStreamPlayer; var cur := ""; var on := 0; var acur := ""; var aon := 0; var heat := 0.0; var recent: Array = []; var busy_: Array = []; var hearth := 0.0; var verb: AudioEffectReverb; var calm := 0.0
const DRY := ["level", "quest", "ult", "drop3", "drop4", "tick", "page", "close", "flip", "sell", "take", "equip", "dice", "learn", "grow", "wlevel", "anvil", "denied", "heart"]
var clock := 0.0; var duck := 0.0; var crowd := 0.0; var big_t := -999; var quiet := 0.0 # the room holds its breath before the worst of it
const SMALL := ["hit", "hbone", "hchit", "hghost", "swing", "slash", "go_s", "go_a", "go_d", "go_c"]
const GREAT := ["crit", "kill", "heavy", "bigkill", "thunder"]
const BIG := ["heavy", "crit", "chop", "kill", "boom", "thunder", "blade", "hit_a", "hit_s"]
const SAME := ["level", "quest", "ult", "drop3", "drop4", "heart"]
func bus(n: String, to: String, fx: Array) -> void:
	if AudioServer.get_bus_index(n) >= 0: return
	AudioServer.add_bus(); var i := AudioServer.bus_count - 1; AudioServer.set_bus_name(i, n); AudioServer.set_bus_send(i, to); for e in fx: AudioServer.add_bus_effect(i, e)
func comp(th: float, ra: float, at: float, rel: float, side := "") -> AudioEffectCompressor: var c := AudioEffectCompressor.new(); c.threshold = th; c.ratio = ra; c.attack_us = at; c.release_ms = rel; c.sidechain = side; return c
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var lim := AudioEffectHardLimiter.new(); lim.ceiling_db = -0.8; if AudioServer.get_bus_effect_count(0) == 0: AudioServer.add_bus_effect(0, lim)
	verb = AudioEffectReverb.new(); verb.room_size = 0.46; verb.damping = 0.62; verb.wet = 0.0; verb.dry = 1.0; verb.predelay_msec = 28.0; verb.hipass = 0.12
	var seq := AudioEffectEQ6.new(); seq.set_band_gain_db(0, 2.0); seq.set_band_gain_db(1, 3.0); seq.set_band_gain_db(2, -1.5); seq.set_band_gain_db(4, 2.5); seq.set_band_gain_db(5, 7.0) # weight below, an edge on top
	bus("Sfx", "Master", [verb, seq, comp(-9.0, 2.2, 4000.0, 110.0)]); bus("Ui", "Master", []); var eq := AudioEffectEQ6.new(); eq.set_band_gain_db(0, -4.0); eq.set_band_gain_db(1, -9.0); eq.set_band_gain_db(2, -6.5); eq.set_band_gain_db(3, 3.0); eq.set_band_gain_db(4, 5.0); eq.set_band_gain_db(5, 3.0); var eq2 := AudioEffectEQ6.new(); eq2.set_band_gain_db(0, -14.0); eq2.set_band_gain_db(1, -5.0); eq2.set_band_gain_db(3, 3.0); eq2.set_band_gain_db(4, 3.0); bus("Music", "Master", [eq, comp(-26.0, 2.4, 3000.0, 140.0, "Sfx")]); bus("Air", "Master", [eq2, comp(-34.0, 2.0, 9000.0, 500.0, "Sfx")])
	for n in DirAccess.get_files_at("res://snd"):
		var f := n.trim_suffix(".import").trim_suffix(".remap"); if not (f.ends_with(".wav") or f.ends_with(".ogg")): continue
		var k := f.get_basename(); var b := k.get_slice("__", 0); var st = load("res://snd/" + f); if st is AudioStreamOggVorbis: st.loop = true
		if not bank.has(b): bank[b] = []
		if not bank[b].has(st): bank[b].append(st)
	for i in 14: var a := AudioStreamPlayer.new(); a.bus = "Ui"; add_child(a); flat.append(a)
	for i in 34: var a := AudioStreamPlayer2D.new(); a.bus = "Sfx"; a.attenuation = 1.35; a.panning_strength = 0.75; add_child(a); near.append(a)
	for l in [mus, drm]: for i in 2: var a := AudioStreamPlayer.new(); a.bus = "Music"; a.volume_db = -60; add_child(a); l.append(a)
	for i in 2: var a := AudioStreamPlayer.new(); a.bus = "Air"; a.volume_db = -60; add_child(a); air.append(a)
	fire = AudioStreamPlayer.new(); fire.bus = "Air"; fire.volume_db = -60; add_child(fire)
	if bank.has("a_fire"): fire.stream = bank.a_fire[0]
func play(n: String, db := 0.0, pitch := 0.0, off = null) -> void: # off: how far from you, in pixels of the world
	var l: Array = bank.get(n, []); var v: float = P.d.opt.snd; if l.is_empty() or v <= 0.01: return
	var t := int(clock); var ago: int = t - int(last.get(n, -9999)); if ago < 26: return
	while busy_.size() and t - int(busy_[0]) > 600: busy_.pop_front()
	var thick := busy_.size() # how much has been said in the last half second
	if thick > 7 and (n in SMALL or n in ["kill", "crit", "boom", "heavy", "thunder", "blade", "fire", "ice"] and ago < 420): db -= minf(11.0, (thick - 7) * 1.3); if thick > 13 and R.randf() < 0.5: return
	var dry0: bool = DRY.has(n); if not dry0: # four blows at once is a fight; ten is mud
		while recent.size() and t - int(recent[0]) > 70: recent.pop_front()
		if recent.size() >= 4: return
		if recent.size() >= 2: db -= 3.5
		var busy := 0; for a in near: if a.playing: busy += 1
		if busy > (7 if cur.begins_with("boss") else 11) and n in SMALL: return # there is only so much a small speaker can say at once
		if busy > 7: db -= 2.0
		recent.append(t); busy_.append(t)
	if ago < 110: db -= 3.0 # a crowd is a texture, not a machine gun
	if n in SMALL:
		if t - big_t < 110: return # the little ones hold their breath
		db -= 4.0
	elif n in GREAT: db += 3.0 + (3.5 * crowd if ago > 380 else 0.0) # the ear should know which blow mattered
	last[n] = t; var i := R.randi() % l.size(); if l.size() > 1 and i == int(took.get(n, -1)): i = (i + 1) % l.size()
	took[n] = i; var dry: bool = DRY.has(n); var pool: Array = flat if dry else near; var b = pool[0]
	for a in pool: if not a.playing: b = a; break
	pool.erase(b); pool.append(b); b.stream = l[i]; b.volume_db = db + (-4.0 if SAME.has(n) else 2.0 if dry else 4.0) + linear_to_db(v); b.pitch_scale = pitch if pitch > 0.0 else 1.0 if SAME.has(n) else R.randf_range(0.95, 1.05)
	if not dry: b.max_distance = px.x * 1.15; b.position = px * 0.5 + ((off as Vector2) * z if off != null else Vector2(R.randf_range(-6, 6), 0))
	b.play()
	if n in GREAT: big_t = t; duck = 0.16
	elif n == "boom" and db > -6.0: duck = 0.12
	if BIG.has(n) and db > -6.0: # a heavy blow clears the room for itself
		for a in near: if a != b and a.playing and a.get_playback_position() > 0.05: a.volume_db -= 6.0
func music(n: String) -> void:
	if n == cur or not bank.has("m_" + n): return
	cur = n; on = 1 - on; mus[on].stream = bank["m_" + n][0]; var d: Array = bank.get("m_" + n + "_d", []); drm[on].stream = d[0] if d.size() else null; mus[on].play(); if d.size(): drm[on].play()
func ambience(n: String, wet: float) -> void:
	verb.wet = wet * 0.72; if n == acur or not bank.has("a_" + n): return
	acur = n; aon = 1 - aon; air[aon].stream = bank["a_" + n][0]; air[aon].play(R.randf() * 20.0)
func levels() -> void: pass
var talking := false; var friend := 0.0 # while a friend speaks, the game speaks lower
func _process(dt: float) -> void:
	clock += dt * 1000.0
	quiet = maxf(0.0, quiet - dt); duck = maxf(0.0, duck - dt)
	while busy_.size() and int(clock) - int(busy_[0]) > 600: busy_.pop_front()
	crowd = move_toward(crowd, clampf((busy_.size() - 5) / 9.0, 0.0, 1.0), dt * 2.5); var sb := AudioServer.get_bus_index("Sfx"); friend = move_toward(friend, 1.0 if talking else 0.0, dt * (6.0 if talking else 1.2)); AudioServer.set_bus_volume_db(sb, -5.0 * crowd - 5.0 * friend) # in a crowd everything steps back, so that one thing can step forward
	for n in ["Music", "Air"]: var bi := AudioServer.get_bus_index(n); AudioServer.set_bus_volume_db(bi, move_toward(AudioServer.get_bus_volume_db(bi), -24.0 if quiet > 0.0 else minf(-5.0 if duck > 0.0 else 0.0, -8.0 * friend), dt * (320.0 if quiet > 0.0 else 160.0 if duck > 0.0 else 60.0 if AudioServer.get_bus_volume_db(bi) < -6.0 else 14.0)))
	var mv := linear_to_db(maxf(0.0005, float(P.d.opt.mus))); var sv := linear_to_db(maxf(0.0005, float(P.d.opt.snd)))
	for i in 2:
		var o: bool = i == on and cur != ""; mus[i].volume_db = move_toward(mus[i].volume_db, mv + (1.0 if cur.begins_with("boss") else -1.5 + 1.0 * heat) if o else -60.0, dt * (40.0 if o else 16.0)); if not o and mus[i].playing and mus[i].volume_db <= -59.0: mus[i].stop()
		var g: float = mv - 7.5 - 28.0 * (1.0 - heat) if o and heat > 0.02 else -60.0; drm[i].volume_db = move_toward(drm[i].volume_db, g, dt * (60.0 if o else 24.0)); if not o and drm[i].playing and drm[i].volume_db <= -59.0: drm[i].stop()
		var q: bool = i == aon and acur != ""; air[i].volume_db = move_toward(air[i].volume_db, sv - 6.0 if q else -60.0, dt * (34.0 if q else 18.0)); if not q and air[i].playing and air[i].volume_db <= -59.0: air[i].stop()
	fire.volume_db = move_toward(fire.volume_db, sv - 8.0 - 34.0 * (1.0 - hearth) if hearth > 0.01 else -60.0, dt * 45.0)
	if hearth > 0.01 and not fire.playing and fire.stream: fire.play()
