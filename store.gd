class_name Store extends Node
## The full game, bought once. Asleep until ios/store.txt names the product: until then everything is open to everyone.
## Free: the whole game and one page of stash. Full: every page of stash, and a glow at your feet.
const FREE_PAGES := 1
static var mock := -1 # tests: 0 on sale and not bought, 1 bought
var busy := false
static func here() -> bool: return mock >= 0 or OS.get_environment("GH_SK_HERE") == "1"
static func full() -> bool: return not here() or mock == 1 or OS.get_environment("GH_SK_OWN") == "1"
static func price() -> String: return "$4.99" if mock >= 0 else OS.get_environment("GH_SK_PRICE")
static func pages() -> int: return P.PAGES if full() else FREE_PAGES
func ask(op: String) -> String:
	if busy: return "busy"
	if mock >= 0: mock = 1; return "owned"
	busy = true; var n := int(Time.get_ticks_usec() % 1000000000) + 1; OS.set_environment("GH_SK_CMD", JSON.stringify({"n": n, "op": op})); var end := Time.get_ticks_msec() + 180000; var got := "failed"
	while Time.get_ticks_msec() < end: # the payment sheet is Apple's, and people take their time
		await get_tree().process_frame
		var d = JSON.parse_string(OS.get_environment("GH_SK_OUT")) if OS.get_environment("GH_SK_OUT") != "" else null
		if d is Dictionary and int(d.get("n", 0)) == n: got = str(d.say); break
	busy = false; return got
static func words(s: String) -> String:
	return {"owned": "The full game is yours. Thank you.", "cancelled": "", "none": "Nothing to restore on this Apple Account.", "soon": "The App Store is not ready yet. Try again in a moment.", "barred": "Purchases are turned off on this iPhone.", "asked": "Waiting for permission.", "busy": ""}.get(s, "The App Store did not answer. Nothing was charged.")
