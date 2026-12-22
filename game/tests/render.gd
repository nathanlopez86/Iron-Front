extends SceneTree
func _init():
	run.call_deferred()
func capture(tag):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+tag+".png")
func run():
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://render.cfg"
	root.add_child(g)
	await process_frame
	for i in [0,1,4]:
		g.slot=i
		g.forge()
		await capture(str(i))
	g.switch_house()
	for i in [0,1]:
		g.slot=i
		g.forge()
		await capture("thorn"+str(i))
	g.switch_house()
	g.deploy()
	g.set_physics_process(false)
	for i in 450:
		g._physics_process(1.0/60)
	await capture("battle")
	g.forge()
	await create_timer(0.5).timeout
	quit()
