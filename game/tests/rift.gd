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
		root.get_texture().get_image().save_png("user://rift-"+tag+".png")

func run():
	shots="--shots" in OS.get_cmdline_user_args()
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://rift-qa.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	await process_frame
	assert(press("BATTLES"))
	assert(press("RIFT"))
	await capture("brief")
	assert(press("Plan deployment"))
	key(KEY_ENTER)
	var u=g.allies[0]
	g.selected=[u]
	g.order(Vector2(-15,-6),null)
	g.order(Vector2(-15,-8),null,true)
	assert(u.waypoints.size()==1)
	for i in 130:
		g._physics_process(1.0/60)
	assert(u.goal==null and u.pos==Vector2(-15,-8))
	key(KEY_M)
	assert(not g.radar.visible)
	key(KEY_M)
	g.order(Vector2(-11,-8),null)
	g.order(Vector2(0,0),null,true)
	g.refresh()
	await capture("map")
	var enemy=g.sim.troops[g.rows.size()]
	g.inspect_enemy(g.cam.unproject_position(g.point(enemy.pos)+Vector3.UP))
	assert(g.intel.visible and g.enemy_range.visible)
	g.inspect_enemy(Vector2.ZERO)
	assert(not g.intel.visible)
	key(KEY_H)
	assert(u.waypoints.is_empty())
	u.hp=0
	finish(0)
	assert(g.rift.depth==1 and g.war.stage==0)
	var check=ConfigFile.new()
	assert(check.load(g.SAVE)==OK)
	var saved=g.Rift.new()
	saved.read(check)
	assert(saved.depth==1 and is_equal_approx(saved.fraction(u.veteran),0.4))
	assert(press("Continue or extract"))
	assert(press("Field hospital"))
	await capture("kit")
	assert(press("Plan deployment"))
	u=g.allies[0]
	assert(is_equal_approx(u.hp/u.max_hp,0.75))
	key(KEY_ESCAPE)
	assert(g.rift.depth==1 and not g.rift.active)
	assert(press("BATTLES"))
	assert(press("RIFT"))
	assert(press("Phase drive"))
	assert(press("Plan deployment"))
	key(KEY_ENTER)
	assert(check.load(g.SAVE)==OK and check.get_value("rift","depth")==0)
	finish(0)
	assert(press("Continue or extract"))
	assert(press("Siege rounds"))
	assert(press("Plan deployment"))
	key(KEY_ENTER)
	g.sim.troops[g.rows.size()].hp=40
	g._physics_process(0.016)
	assert(g.rift.enraged and g.sim.hazards.size()==g.rows.size())
	await capture("boss")
	finish(0)
	assert(g.rift.clears==1 and g.report.alloy==15 and g.report.cores>=7)
	assert(press("New expedition"))
	assert(press("Plan deployment"))
	key(KEY_ENTER)
	finish(0)
	assert(press("Continue or extract"))
	var ore=g.ore
	assert(press("Extract"))
	g.cash_out()
	assert(g.ore==ore+3 and g.rift.depth==0)
	g.rift_page()
	g.enter_rift()
	g.start_combat()
	finish(0)
	g.rift_page()
	g.select_kit(2)
	g.enter_rift()
	g.start_combat()
	finish(1)
	assert(g.rift.depth==0 and g.report.cores==0)
	g.forge()
	g.honors_page()
	assert(press("Riftbreaker"))
	assert(g.war.charter==4)
	await capture("honors")
	g.forge()
	g.deploy()
	assert(g.sim.energy==40 and g.allies[0].arm.pierce==g.F.weapon(g.rows[0]).pierce+3)
	g.forge()
	g.rift_page()
	g.enter_rift()
	g.start_combat()
	var click=InputEventMouseButton.new()
	click.pressed=true
	click.button_index=MOUSE_BUTTON_LEFT
	click.position=g.radar.project(Vector2(4,3))
	g.radar._gui_input(click)
	assert(g.cam.size==15 and is_equal_approx(g.cam.position.x,4))
	click.button_index=MOUSE_BUTTON_RIGHT
	click.ctrl_pressed=true
	g.radar._gui_input(click)
	assert(g.allies[0].engage and g.allies[0].goal==Vector2(4,3))
	key(KEY_ESCAPE)
	assert(g.paused and g.page=="withdraw")
	var dialog=g.ui.get_child(-1)
	dialog.canceled.emit()
	assert(not g.paused and g.page=="battle")
	await process_frame
	key(KEY_ESCAPE)
	g.ui.get_child(-1).confirmed.emit()
	assert(g.page=="forge" and not g.rift.active)
	await create_timer(0.4).timeout
	print("Expedition, risk, rewards, routes and map passed")
	quit()

func finish(result):
	g.sim.winner=result
	g.finish_sortie()
	assert(g.page=="report")
