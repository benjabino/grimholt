extends SceneTree
func _init() -> void:
	P.persist = false; P.boot(); P.d.heroes = []
	var ls := [6, 14, 24, 38]; var cs := ["warrior", "sorcerer", "rogue", "archer"]
	for i in 4:
		var h: Dictionary = P.create(cs[i], "Old%d" % i); h.l = ls[i]; h.sp = 3; h.area = i; h.open = mini(i + 2, 4); h.xp = 1000 * i
		for k in ["weapon", "helm", "armor", "gloves", "boots", "ring", "ring2", "amulet"]:
			var it: Dictionary = P.roll(ls[i], [1, 2, 3, 2][i], cs[i], "ring" if k == "ring2" else k); h.eq[k] = it
			if it.has("st") or true: it["st"] = 1
		for k in 14: P.put(h.bag, P.roll(ls[i], k % 4, cs[i]))
		for a in i: h["bd%d_0" % a] = 1; h.tasks[str(a)] = {"0": 9999, "1": 9999, "2": 9999, "3": 9999, "4": 9999, "5": 9999}
		h.tasks[str(i)] = {"0": 5, "2": 1}
	P.d.gold = 5432
	print("KEYS ", P.d.keys())
	for k in ["runes", "rune", "rs"]: if P.d.has(k): print(k, " ", P.d[k])
	var f := FileAccess.open("/tmp/oldsave.json", FileAccess.WRITE); f.store_string(JSON.stringify(P.d)); f.close(); print("made"); quit()
