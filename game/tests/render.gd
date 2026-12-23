extends SceneTree
func _init():
	run.call_deferred()
func capture(tag):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+tag+".png")
func run():
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://render.cfg"
	ConfigFile.new().save(g.SAVE)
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
	for i in [0,1,2,3]:
		g.slot=i
		g.forge()
		await capture("aurum"+str(i))
	g.switch_house()
	g.map_page()
	await capture("map")
	g.workshop()
	await capture("workshop")
	g.forge()
	g.deploy()
	g.set_physics_process(false)
	for i in 450:
		g._physics_process(1.0/60)
	await capture("battle")
	for i in 6000:
		if i%300==0:
			var enemies=g.sim.troops.filter(func(u):return u.team and u.hp>0)
			if enemies:
				g.sim.cast(1,enemies[0].pos,g.selected)
		g._physics_process(1.0/60)
		if g.sim.winner>=0:
			break
	await capture("debrief")
	g.workshop()
	await capture("training")
	g.forge()
	await create_timer(0.5).timeout
	quit()
