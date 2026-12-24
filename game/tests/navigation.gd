extends SceneTree
var g
func _init():
	run.call_deferred()

func snap(name):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://nav-"+name+".png")

func click(key):
	for n in g.ui.get_children():
		if n is Button and n.visible and not n.disabled and key in n.text:
			n.pressed.emit()
			return
	assert(false,key)

func run():
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://nav-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	await snap("forge")
	click("BATTLES")
	await snap("battles")
	click("PRACTICE")
	assert(g.training and g.staging)
	g.forge()
	click("SETTINGS")
	click("Full mix")
	assert(g.page=="settings" and g.mix.level==1)
	await snap("settings")
	click("FORGE")
	g.open_parts(1,"weapon")
	await snap("compare")
	for n in g.ui.get_children():
		if n is Button and n.text=="":
			n.pressed.emit()
			break
	assert(g.rows[0][1]==0)
	click("Save or load")
	click("Save here")
	g.cycle(1)
	click("Save or load")
	click("Load")
	assert(g.rows[0][1]==0)
	for house in 3:
		for i in 5:
			g.open_parts(i,"equipment")
			g.forge()
		g.switch_house()
	click("BATTLES")
	click("LONG WAR")
	g.start_combat()
	await snap("front")
	g.forge()
	await create_timer(.5).timeout
	print("Navigation passed")
	quit()
