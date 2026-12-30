extends Node3D

const Life=preload("valley_life.gd")
const Place=preload("place.gd")
const Hud=preload("hud.gd")
const TUNES=[preload("sound/dawn.ogg"),preload("sound/night.ogg"),preload("sound/tap.ogg"),preload("sound/tools.ogg"),preload("sound/step0.ogg"),preload("sound/step1.ogg"),preload("sound/step2.ogg")]
var m=Life.new()
var w
var ui=Hud.new()
var frontier
var page="title"
var pin=""
var design="barrow"
var focus=""
var prefs={fullscreen=false,high=true,look=1,volume=0,hints=true}
var problem=""
var save_root="user://"
var message=""
var toast_time=0.
var intro=0.
var help=50.
var since=0.
var spots=0.
var sounds=[]
var step_index=0
var chapter=false
var screen_return="pause"
var prev_interaction=""
var tick_marker=0.

func _ready():
	get_tree().auto_accept_quit=false
	load_settings()
	ui.g=self
	add_child(ui)
	for i in TUNES.size():
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=TUNES[i]
		sounds.append(player)
		if i<2:
			player.stream.loop=true
			player.volume_db=-80
			if DisplayServer.get_name()!="headless": player.play()
	apply_settings()
	open("title")

func load_settings():
	var cfg=ConfigFile.new()
	if cfg.load(save_root+"settings.cfg")==OK:
		for key in prefs:
			var val=cfg.get_value("user",key,prefs[key])
			if typeof(val)==typeof(prefs[key]): prefs[key]=val
		prefs.volume=clampi(prefs.volume,0,2)
		prefs.look=clampi(prefs.look,0,2)

func apply_settings():
	if DisplayServer.get_name()!="headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if prefs.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	get_viewport().msaa_3d=Viewport.MSAA_2X if prefs.high else Viewport.MSAA_DISABLED
	if w: w.sun.shadow_enabled=prefs.high
	AudioServer.set_bus_volume_db(0,[0.,-12.,-80.][prefs.volume])

func setting(i):
	match i:
		0: prefs.fullscreen=not prefs.fullscreen
		1: prefs.high=not prefs.high
		2: prefs.look=(prefs.look+1)%3
		3: prefs.volume=(prefs.volume+1)%3
		4: prefs.hints=not prefs.hints
	apply_settings()
	var config=ConfigFile.new()
	for key in prefs: config.set_value("user",key,prefs[key])
	config.save(save_root+"settings.cfg")
	if page=="settings": ui.settings()

func sound(i,db=-11.,ratio=1.):
	if DisplayServer.get_name()=="headless": return
	sounds[i].volume_db=db
	sounds[i].pitch_scale=ratio
	sounds[i].play()

func notify(line):
	message=line
	toast_time=4.
	if is_instance_valid(ui.status_line): ui.status_line.text=line

func danger():
	return frontier!=null and frontier.active

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: leave()

func leave():
	for p in sounds: p.stop()
	set_process(false)
	if w and not danger() and page not in ["dead","loading"]: save_game("auto")
	await get_tree().create_timer(.4).timeout
	get_tree().quit()

func go_home():
	ui.visible=true
	if w and not danger() and page!="dead": save_game("auto")
	retire()
	open("title")

func retire():
	if frontier:
		frontier.queue_free()
		frontier=null
	if w:
		remove_child(w)
		w.queue_free()
		w=null

func filename(which): return save_root+which+".vale"

func read_game(which):
	for suffix in ["",".prev"]:
		var file=FileAccess.open(filename(which)+suffix,FileAccess.READ)
		if not file or file.get_length()<16: continue
		var data=file.get_var(false)
		if data is Dictionary and data.get("v")==1 and data.get("state") is Dictionary and data.get("pos") is Vector2 and data.has("stamp"):
			if data.state.has_all(Life.new().s.keys()): return data
	return {}

func exists(which): return not read_game(which).is_empty()

func latest():
	var a=read_game("auto")
	var b=read_game("manual")
	if b and (not a or b.stamp>a.stamp): return "manual"
	return "auto" if a else ""

func date_for(which):
	var d=read_game(which)
	return "Day %d"%(1+floori(d.state.time/Life.DAY)) if d else ""

func save_game(which):
	if not w: return false
	var path=filename(which)
	var data={"v":1,"state":m.s,"pos":w.location,"yaw":w.yaw,"pitch":w.pitch,"pin":pin,"stamp":Time.get_unix_time_from_system()}
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if f:
		f.store_var(data)
		f.flush()
		var ok=f.get_error()==OK
		f.close()
		if ok:
			if FileAccess.file_exists(path):
				if DirAccess.rename_absolute(path,path+".prev")!=OK:
					notify("Could not update the save. Check available disk space.")
					return false
			if DirAccess.rename_absolute(path+".tmp",path)==OK:
				since=0.
				return true
	notify("Could not write the save file.")
	return false

func save_click():
	if not danger() and save_game("manual"): notify("Journey saved    /    "+m.time_string())

func confirm_load(which):
	if not exists(which):
		notify("No manual save yet. Press F5 to save.")
		return
	page="confirm"
	unlock()
	ui.prompt_box("Return to "+date_for(which)+"?","Loading this save replaces your current unsaved progress.","Load journey",resume_game.bind(which))

func begin():
	if exists("auto"):
		page="confirm"
		ui.prompt_box("Begin again?","A new journey will replace the autosave. Your manual save will stay available.","Start new journey",opening)
	else: opening()

func opening():
	intro=0.
	page="intro"
	ui.intro()

func resume_game(which=""):
	if page=="loading": return
	var data=read_game(which) if which else {}
	if which and data.is_empty():
		notify("That save could not be read.")
		return
	page="loading"
	unlock()
	ui.transition()
	await get_tree().process_frame
	await get_tree().process_frame
	retire()
	m=Life.new()
	w=Place.new()
	add_child(w)
	pin=""
	if data:
		m.s=data.state
		w.location=data.pos
		w.yaw=data.yaw
		w.pitch=data.pitch
		pin=data.get("pin","")
	design=m.s.track if m.s.track else "barrow"
	w.build()
	w.sync(m)
	w.sun.shadow_enabled=prefs.high
	w.update_eye(0.)
	frontier=preload("frontier.gd").new()
	add_child(frontier)
	frontier.setup(w,m)
	frontier.started.connect(before_fight)
	frontier.died.connect(death)
	frontier.notice.connect(notify)
	focus=""
	help=54.
	since=0.
	open("play")
	if not data: save_game("auto")
	notify("Your phone still works. Press Tab to research a wheelbarrow." if not data else "Back at the ford   /   Day %d"%m.day())

func before_fight():
	save_game("auto")

func death():
	ui.visible=true
	page="dead"
	unlock()
	ui.prompt_box("The trail falls silent","Immortality spares you the years, but a blow can still end your life. Return to the moment before the fight.","Reload before duel",resume_game.bind("auto"))

func unlock():
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func open(next):
	ui.visible=true
	if frontier: frontier.layers.visible=next=="play"
	page=next
	unlock()
	match next:
		"title": ui.title()
		"play":
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
			ui.hud()
			refresh()
		"pause": ui.pause_page()
		"research":
			var goal=m.guide()
			if goal.size()==3: design=goal[2]
			ui.research()
		"map": ui.map_page()
		"pack": ui.pack()
		"settings": ui.settings()
		"legacy": ui.legacy()

func back():
	match page:
		"dead": go_home()
		"settings","confirm": open("pause" if w else "title")
		"title": return
		"play": open("pause")
		_: open("play")

func navigate(k):
	pin=k if pin!=k else ""
	open("play")

func inspect(id):
	design=id
	ui.research()

func track(id):
	if m.has(id):
		open("pack")
		return
	m.design(id)
	pin=""
	open("play")
	notify("Tracking   /   "+Life.PLANS[id][0])

func skill(kind):
	if m.s.skill or m.s.moves<4: return
	m.s.skill=kind
	ui.pack()
	notify("Expertise chosen   /   "+kind.capitalize())

func transfer(id,take,storage):
	if storage and (not m.has("shop") or w.location.distance_to(Life.SITES.plot)>=4.): return
	if take:
		if m.room()<=0 or m.s.stock.get(id,0)<1: return
		m.s.stock[id]-=1
		m.change({id:1})
	elif m.amount(id)>0:
		m.change({id:1},-1)
		if storage: m.s.stock[id]=m.s.stock.get(id,0)+1
	ui.pack()

func rescue():
	if danger(): return
	w.location=Vector2(0,43)
	w.yaw=0.
	w.pitch=-.13
	w.update_eye(0.)
	open("play")

func interact():
	if not focus: return
	if focus in w.patches:
		var k=w.patches[focus].id
		notify(m.gather(k,focus))
		w.sync(m)
		sound(5,-1.,.78)
		refresh()
	else:
		page="talk"
		if frontier: frontier.layers.hide()
		unlock()
		if pin==focus: pin=""
		toast_time=0.
		ui.interact(focus)

func choose(who,id):
	if page!="talk": return
	if id.begins_with("read."):
		open("research")
		inspect(id.get_slice(".",1))
		return
	var result=m.act(who,id)
	w.sync(m)
	var worked=id.begins_with("part.") or id.begins_with("build.") or id.begins_with("estate")
	sound(3 if worked else 2)
	if id.begins_with("build.") or id in ["seat","timber","claim","enthrone","marry","family","light","freight","wick"] or id.begins_with("estate"):
		open("play")
		save_game("auto")
		if id=="enthrone":
			open("legacy")
			return
		design=m.s.track if m.s.track else "lights"
	else:
		ui.interact(who)
	notify(result)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.keycode
		if key==KEY_F11:
			setting(0)
			return
		if page in ["title","intro","loading"]:
			if page=="intro" and key in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE]: resume_game()
			elif page=="title" and key==KEY_ENTER:
				if latest(): resume_game(latest())
				else: begin()
			return
		if key==KEY_ESCAPE:
			back()
			return
		if page in ["confirm","dead","settings","legacy"]: return
		if key==KEY_F5 and not danger(): save_click()
		if key==KEY_F9 and not danger(): confirm_load("manual")
		if page=="pause": return
		if not danger():
			match key:
				KEY_TAB: open("play" if page=="research" else "research")
				KEY_I: open("play" if page=="pack" else "pack")
				KEY_M: open("play" if page=="map" else "map")
				KEY_E:
					if page=="play": interact()
					elif page=="talk": back()
				KEY_L,KEY_B:
					if page!="play": return
					if key==KEY_L and m.has("lamp"):
						m.s.glow=not m.s.glow
						m.s.push=false
					elif key==KEY_B and m.has("barrow"):
						m.s.push=not m.s.push
						m.s.glow=false
					else: notify("You need to make that first. Open research with Tab.")
					w.sync(m)
	if page!="play": return
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		var rate=[.00135,.00225,.0035][prefs.look]
		w.yaw=wrapf(w.yaw-event.relative.x*rate,-PI,PI)
		w.pitch=clampf(w.pitch-event.relative.y*rate,-1.5,1.28)
	if frontier: frontier.input_event(event)

func refresh():
	if not w or page!="play": return
	var aim=w.aim(pin if pin else m.guide()[0])
	focus=w.focus(aim)
	ui.update_hud()
	ui.target.visible=ui.target.visible and prefs.hints
	ui.spot.visible=prefs.hints
	ui.visible=not danger()

func _process(delta):
	var dt=minf(delta,.12)
	if page=="intro":
		intro+=dt
		ui.title_card.text="A moment ago, this was home." if intro<3. else "Then the lights went out."
		ui.backdrop.modulate=Color.WHITE*clampf((6.-intro)*.64,0.,1.)
		ui.backdrop.scale=Vector2.ONE*(1.+.005*intro)
		if intro>=6.4: resume_game()
		return
	var t=m.light() if w else 1.
	sounds[0].volume_db=linear_to_db(maxf(.0001,t*.32))
	sounds[1].volume_db=linear_to_db(maxf(.0001,(1.-t)*.34))
	if page!="play": return
	since+=dt
	help-=dt
	toast_time-=dt
	m.tick(dt)
	if w.move(dt,m):
		sound(4+step_index%3,-4.,randf_range(.89,1.09))
		step_index+=1
	if frontier:
		frontier.step(dt)
		if page!="play": return
	spots+=dt
	if spots>.3:
		spots=0.
		w.sync(m)
	if since>90 and not danger(): save_game("auto")
	refresh()

func _exit_tree():
	for p in sounds:
		if is_instance_valid(p): p.stop()
