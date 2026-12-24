class_name Snd extends Node
## Sounds: a small pool of voices, a little random pitch, and music that fades between moods.
var bank := {}; var pool: Array = []; var last := {}; var mus: Array = []; var cur := ""; var on := 0; var R := RandomNumberGenerator.new()
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for n in DirAccess.get_files_at("res://snd"):
		var f := n.trim_suffix(".import").trim_suffix(".remap"); if f.ends_with(".wav") or f.ends_with(".ogg"): var k := f.get_basename(); if not bank.has(k): bank[k] = load("res://snd/" + f); if bank[k] is AudioStreamOggVorbis: bank[k].loop = true
	for i in 22: var a := AudioStreamPlayer.new(); add_child(a); pool.append(a)
	for i in 2: var a := AudioStreamPlayer.new(); a.volume_db = -60; add_child(a); mus.append(a)
func play(n: String, db := 0.0, pitch := 0.0) -> void:
	var s = bank.get(n); var v: float = P.d.opt.snd; if s == null or v <= 0.01: return
	var t := Time.get_ticks_msec(); if t - int(last.get(n, -999)) < 45: return
	last[n] = t; var b: AudioStreamPlayer = pool[0]
	for a in pool: if not a.playing: b = a; break
	pool.erase(b); pool.append(b); b.stream = s; b.volume_db = db + linear_to_db(v); b.pitch_scale = R.randf_range(0.91, 1.09) if not n in ["level", "quest", "ult", "drop3", "drop4"] else 1.0; if pitch > 0.0: b.pitch_scale = pitch
	b.play()
func music(n: String) -> void:
	if n == cur or not bank.has("m_" + n): return
	cur = n; on = 1 - on; mus[on].stream = bank["m_" + n]; mus[on].play()
func levels() -> void: pass
func _process(dt: float) -> void: for i in 2: var g: float = linear_to_db(maxf(0.0005, float(P.d.opt.mus))) - 7.0 if i == on and cur != "" else -60.0; mus[i].volume_db = move_toward(mus[i].volume_db, g, dt * (40.0 if i == on else 22.0))
