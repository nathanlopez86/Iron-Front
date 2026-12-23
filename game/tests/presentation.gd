extends SceneTree

func _init():
	run.call_deferred()

func run():
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://presentation.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	await process_frame
	g.free_battle(0)
	g.deploy()
	assert(g.mix.wind.playing)
	for i in 192:
		await process_frame
		g.cam.size=26.-11.*smoothstep(0.,145.,i)
		if i==79:
			g.sim.cast(1,Vector2(1,0),g.selected)
	g.forge()
	assert(not g.mix.wind.playing)
	quit()
