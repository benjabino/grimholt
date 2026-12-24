extends SceneTree
func _init():
	for i in 4:
		var t := Time.get_ticks_msec(); var l := Level.new().overworld(i); var t1 := Time.get_ticks_msec(); var d := Level.new().dungeon(i, 1, 5); print("area ", i, " ", t1 - t, " ms, dungeon ", Time.get_ticks_msec() - t1, " ms, props ", l.props.size(), " packs ", l.packs.size(), " rooms ", d.rooms.size(), " dpacks ", d.packs.size())
	quit()
