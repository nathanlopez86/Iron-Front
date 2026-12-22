extends SceneTree
func _init():
	run.call_deferred()

func run():
	var game=load("res://front.tscn").instantiate()
	game.SAVE="user://qa-wings.cfg"
	root.add_child(game)
	await process_frame
	game.wave=0
	game.bank=99
	game.save_army()
	game.cycle(1)
	assert(game.rows[0][1]==0)
	game.config.load(game.SAVE)
	game.load_army()
	assert(game.rows[0][1]==2)
	game.config.erase_section_key("files","99")
	game.config.save(game.SAVE)
	game.deploy()
	game.pause()
	game._physics_process(0.1)
	assert(game.sim.elapsed==0)
	game.order(Vector2(-10,0),null)
	game.pause()
	for i in 230:
		game._physics_process(1.0/60)
	assert(game.selected[0].pos==Vector2(-10,0))
	game.order(Vector2.ZERO,game.sim.troops.back())
	for i in 4000:
		game._physics_process(1.0/60)
		if i%60==0:
			await process_frame
		if game.sim.winner>=0:
			break
	print("result ",game.sim.winner)
	assert(game.sim.winner>=0)
	game.forge()
	await process_frame
	assert(game.preview!=null)
	await create_timer(0.3).timeout
	quit()
