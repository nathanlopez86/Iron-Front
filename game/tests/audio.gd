extends SceneTree

func _init():
	run.call_deferred()

func run():
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://mix-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	await process_frame
	var mix=g.mix
	for key in mix.BANK:
		assert(mix.clips[key] is AudioStreamOggVorbis)
		assert(mix.clips[key].get_length()>.05)
		assert(mix.clips[key].loop==(key=="wind"))
	mix.stop_all()
	var left=Vector3.LEFT*2
	mix.play("burst",left)
	mix.play("burst",left)
	mix.play("hit",Vector3.RIGHT*2)
	var live=mix.voices.filter(func(v):return v.playing)
	assert(live.size()==2)
	assert(live[0].position.x!=live[1].position.x)
	g.cycle_sound()
	g.cycle_sound()
	assert(mix.level==2)
	g.deploy()
	mix.play("blade")
	assert(not mix.wind.playing)
	assert(mix.voices.all(func(v):return not v.playing))
	var cfg=ConfigFile.new()
	assert(cfg.load(g.SAVE)==OK and cfg.get_value("settings","sound")==2)
	g.free()
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://mix-test.cfg"
	root.add_child(g)
	await process_frame
	mix=g.mix
	assert(mix.level==2)
	g.cycle_sound()
	g.deploy()
	assert(mix.wind.playing)
	g.forge()
	assert(not mix.wind.playing)
	await create_timer(.5).timeout
	print("Audio routing, overlap, mute and persistence passed")
	quit()
