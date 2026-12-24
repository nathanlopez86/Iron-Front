extends SceneTree
var g
var shots=false
func _init():
	run.call_deferred()

func press(fragment):
	for node in g.ui.get_children():
		if node is Button and node.visible and fragment in node.text and not node.disabled:
			node.pressed.emit()
			return true
	return false

func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g._unhandled_input(e)

func capture(tag):
	if shots:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://field-"+tag+".png")

func run():
	shots="--shots" in OS.get_cmdline_user_args()
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://field-qa.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	assert(press("BATTLES"))
	assert(press("WAR MAP"))
	assert(press("Dominion"))
	assert(press("DEPLOY WING"))
	await capture("plan")
	assert(press("START BATTLE"))
	key(KEY_TAB)
	assert(g.pace==0.5)
	key(KEY_TAB)
	assert(g.pace==1.0)
	for i in g.allies.size():
		key(KEY_1+i)
		var mouse=InputEventMouseButton.new()
		mouse.button_index=MOUSE_BUTTON_RIGHT
		mouse.pressed=true
		mouse.position=g.cam.unproject_position(g.point(g.sim.command.sites[i%3].pos))
		g._unhandled_input(mouse)
		assert(g.selected.size()==1 and g.selected[0].goal!=null)
	key(KEY_P)
	g._physics_process(1)
	assert(g.sim.elapsed==0)
	key(KEY_P)
	var seen=false
	for i in 10810:
		if i%60==0:
			for j in g.allies.size():
				var u=g.allies[j]
				if u.hp<=0:
					continue
				key(KEY_1+j)
				if u.reuse<=0:
					key(KEY_X)
				if u.hp<0.35*u.max_hp:
					key(KEY_T)
			if g.sim.command.momentum==100 and not seen:
				seen=true
				await capture("reserves")
				key(KEY_B)
			if i>=240 and g.sim.energy>=45:
				var foes=g.sim.troops.filter(func(u):return u.team==1 and u.hp>0)
				if foes.size()>0:
					g.sim.cast(1,foes[0].pos,g.selected)
		g._physics_process(1.0/60)
		if i==400:
			await capture("battle")
		if g.sim.winner>=0:
			break
		if i%180==0:
			await process_frame
	assert(g.page=="report")
	print("Dominion result ",g.sim.winner," score ",g.sim.score," elapsed ",g.sim.elapsed," skills ",g.sim.command.casts," reserve ",g.sim.command.reserve)
	await capture("report")
	assert(press("Honors"))
	await capture("honors")
	assert(press("Back to war map"))
	assert(press("Back to forge"))
	await create_timer(0.45).timeout
	print("Field UI checks passed")
	quit()
