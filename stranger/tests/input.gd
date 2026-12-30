extends SceneTree
var g
func _init(): run.call_deferred()

func key(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	Input.parse_input_event(e)
	await process_frame
	e=e.duplicate()
	e.pressed=false
	Input.parse_input_event(e)
	await process_frame

func run():
	g=load("res://play.tscn").instantiate()
	g.save_root="user://keys"+str(Time.get_ticks_usec())
	root.add_child(g)
	await process_frame
	await key(KEY_ENTER)
	assert(g.page=="intro")
	await key(KEY_SPACE)
	await process_frame
	await process_frame
	assert(g.page=="play")
	await key(KEY_TAB)
	assert(g.page=="research")
	g.track("barrow")
	g.set_process(false)
	g.w.location=Vector2(-.2,57.1)
	g.w.yaw=.53
	g.refresh()
	await key(KEY_E)
	assert(g.m.amount("wood")==3)
	await key(KEY_I)
	assert(g.page=="pack")
	await key(KEY_M)
	assert(g.page=="map")
	await key(KEY_ESCAPE)
	assert(g.page=="play")
	g.focus="local25"
	g.interact()
	g.choose(g.focus,"assist.clay")
	assert(g.m.amount("clay")==0)
	await key(KEY_E)
	g.w.location=Vector2(3.6,17.6)
	g.w.yaw=-.64
	g.refresh()
	await key(KEY_E)
	assert(g.page=="talk" and g.focus=="farmer")
	g.choose(g.focus,"rack")
	assert(g.m.amount("grain")==4)
	await key(KEY_E)
	g.focus="local25"
	g.interact()
	g.choose(g.focus,"assist.clay")
	assert(g.m.amount("clay")==4)
	await key(KEY_E)
	await key(KEY_F5)
	assert(g.exists("manual"))
	g.w.location=Vector2(0,-33)
	g.w.yaw=0
	g.refresh()
	await key(KEY_T)
	assert(g.danger())
	await key(KEY_ESCAPE)
	assert(g.page=="pause")
	await key(KEY_ESCAPE)
	await key(KEY_R)
	assert(not g.danger())
	await key(KEY_F)
	for i in 2000:
		g._process(1./30)
		if g.page=="dead": break
	assert(g.page=="dead" and g.ui.visible)
	await g.resume_game("auto")
	assert(g.page=="play" and not g.danger() and g.m.amount("clay")==4)
	print("Keyboard, context actions, saves, duel death and recovery passed")
	g.leave()
