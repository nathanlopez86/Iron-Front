extends SceneTree
var g
func _init(): run.call_deferred()
func snap(file):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("/tmp/stranger-"+file+".jpg",.94)

func find(text):
	var matches=g.ui.find_children("*","Button",true,false)
	for n in matches:
		if n.text.begins_with(text) and n.visible and not n.disabled:
			n.pressed.emit()
			return
	assert(false,text)

func look(x,z,rotation,pitch=-.1):
	g.w.location=Vector2(x,z)
	g.w.yaw=rotation
	g.w.pitch=pitch
	g.w.update_eye(0.)
	g.refresh()

func run():
	g=load("res://play.tscn").instantiate()
	g.save_root="user://screen"+str(Time.get_ticks_usec())
	root.add_child(g)
	g.set_process(false)
	assert(g.page=="title")
	await snap("title")
	find("New journey")
	assert(g.page=="intro")
	await g.resume_game()
	assert(g.page=="play")
	await snap("hill")
	g.open("research")
	await snap("phone")
	find("Track project")
	assert(g.m.s.read==["barrow"])
	look(0,57,-.12)
	assert(g.focus!="")
	g.interact()
	assert(g.m.amount("wood")==3)
	g.open("map")
	await snap("map")
	g.back()
	look(3.8,17.6,-.68)
	assert(g.focus=="farmer")
	g.interact()
	await snap("trade")
	g.choose("farmer","rack")
	assert(g.m.amount("grain")==4)
	g.back()
	look(-3.4,15.7,.73)
	await snap("artisan")
	g.interact()
	assert(g.page=="talk" and g.focus=="carpenter")
	g.back()
	g.save_click()
	assert(g.exists("manual"))
	g.open("pack")
	await snap("pack")
	g.back()
	look(.3,29,0)
	await snap("village")
	g.m.s.made=g.m.ROUTE.duplicate()
	g.m.s.track=""
	g.m.s.glow=true
	g.m.s.time=850
	g.m.s.site=3
	g.m.s.estate=2
	g.m.s.seal="seat"
	g.toast_time=0.
	g.w.sync(g.m)
	g._process(.02)
	look(0,28,0)
	await snap("night")
	g.m.s.glow=false
	g.m.s.time=300
	g.w.sync(g.m)
	look(27.4,6.4,-1.04)
	await snap("mill")
	look(-34,-10,1.57,.16)
	await snap("court")
	look(-56.9,-10,1.57,.02)
	await snap("throne")
	g.m.s.push=true
	look(0,16,0)
	await snap("barrow")
	await g.resume_game("manual")
	assert(g.m.amount("grain")==4 and g.m.s.made.is_empty())
	print("Screens, controls and manual restoration passed")
	g.retire()
	await process_frame
	for p in g.sounds: p.stop()
	await create_timer(.5).timeout
	quit()
