class_name GC extends Node
## Game Center, reached through two notes passed with the native piece in ios/plugins/gc.
static var signed_in := false
static var who := ""
var _busy := false
static func here() -> bool: return OS.get_environment("GH_GC_HERE") == "1"
func ask(op: String, more := {}, wait := 12.0) -> Dictionary:
	if not here(): return {"error": "off"}
	while _busy: await get_tree().process_frame
	_busy = true; var n := int(Time.get_ticks_usec() % 1000000000) + 1; var q: Dictionary = more.duplicate(); q["op"] = op; q["n"] = n; OS.set_environment("GH_GC_CMD", JSON.stringify(q)); var got := {"error": "offline"}; var end := Time.get_ticks_msec() + int(wait * 1000.0)
	while Time.get_ticks_msec() < end:
		await get_tree().process_frame
		var d = JSON.parse_string(OS.get_environment("GH_GC_OUT")) if OS.get_environment("GH_GC_OUT") != "" else null
		if d is Dictionary and int(d.get("n", 0)) == n: got = d; break
	_busy = false; return got
func check() -> bool:
	for k in 12:
		var d := await ask("state", {}, 4.0); signed_in = bool(d.get("in", false)); who = str(d.get("name", ""))
		if signed_in or bool(d.get("settled", false)) or d.has("error"): break
		await get_tree().create_timer(0.4, true, false, true).timeout
	return signed_in
