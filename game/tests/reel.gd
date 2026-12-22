extends SceneTree
func _init():
	run.call_deferred()

func run():
	var game=load("res://front.tscn").instantiate()
	game.SAVE="user://reel.cfg"
	root.add_child(game)
	await process_frame
	var frame=0
	for slot in [1,0,4]:
		game.slot=slot
		game.angle=0.88
		game.demo=1
		game.forge()
		for i in 96:
			game.demo=1 if i<48 else 2
			if i==48:
				game.forge()
				game.demo_time=2
			game.preview.rotation.y=PI+0.88-i*0.009
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://shot%04d.png"%frame)
			frame+=1
	game.demo=0
	game.forge()
	await create_timer(0.5).timeout
	quit()
