extends Node3D
const F=preload("forge.gd")
const A=preload("arena.gd")
const Art=preload("art.gd")
var SAVE="user://wings.cfg"
var art=Art.new()
var cam=Camera3D.new()
var world=Node3D.new()
var ui=CanvasLayer.new()
var rows=F.DEFAULT.duplicate(true)
var slot=0
var bank=1
var config=ConfigFile.new()
var relay=true
var wave=0
var sim
var selected=[]
var preview
var status
var paused=false
var light=DirectionalLight3D.new()
var angle=0.65
var spread=2
var sound=AudioStreamPlayer.new()

func _ready():
	add_child(world)
	add_child(cam)
	add_child(ui)
	add_child(light)
	add_child(sound)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	light.rotation_degrees=Vector3(-55,-35,0)
	light.shadow_enabled=true
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("09111c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("acc8e6")
	env.ambient_light_energy=0.64
	cam.environment=env
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=22050
	var data=PackedByteArray()
	data.resize(6400)
	for i in 3200:
		data.encode_s16(i*2,int(9000*exp(-i/650.0)*(sin(i*0.15-i*i*0.000021)+randf_range(-0.4,0.4))))
	clip.data=data
	sound.stream=clip
	sound.volume_db=-11
	config.load(SAVE)
	wave=config.get_value("career","wins",0)
	forge()

func clear(node):
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func label_at(x,y,content,size=18,color=Art.BONE):
	var l=Label.new()
	l.position=Vector2(x,y)
	l.text=content
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	ui.add_child(l)
	return l

func button(x,y,w,title,action,active=false):
	var b=Button.new()
	b.position=Vector2(x,y)
	b.size=Vector2(w,44)
	b.text=title
	b.focus_mode=Control.FOCUS_NONE
	for state in ["normal","hover","pressed","disabled"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("245058") if active else Color("182837")
		if state in ["hover","pressed"]:
			style.bg_color=Color("33626a")
		style.border_width_left=3
		style.border_color=Art.ICE if active else Art.STEEL
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(action)
	ui.add_child(b)
	return b

func forge(note=""):
	sound.stop()
	sim=null
	clear(ui)
	clear(world)
	selected.clear()
	cam.size=5.1
	cam.position=Vector3(0,4.9,8)
	cam.look_at(Vector3.UP)
	art.part(world,Vector3(0,-0.17,0),Vector3(3.9,0.32,3.9),Art.STEEL,1)
	for r in [1.55,1.88]:
		art.part(world,Vector3.ZERO,Vector3(r,0.5,r),Art.ICE,3)
	var row=rows[slot]
	preview=art.model(world,row)
	preview.rotation.y=angle+PI
	label_at(45,29,"IRON FRONT",36)
	label_at(46,84,"01    /    VESPER FOUNDRY     +     WINS  %02d"%wave,16,Art.ICE)
	var total=F.total(rows)
	label_at(46,135,"WING     %d / 600 PT"%total,24,Art.FIRE if total>600 else Art.BONE)
	for i in rows.size():
		var unit=rows[i]
		button(46,184+49*i,320,"%02d    %s   /   %s    ·    %d"%[i+1,F.FRAMES[unit[0]].name,F.ARMS[unit[1]].name,F.cost(unit)],func(): slot=i; forge(),i==slot)
	button(46,582,155,"+  Recruit",recruit).disabled=rows.size()>=8
	button(211,582,155,"Remove",remove_unit).disabled=rows.size()==1
	button(46,641,98,"File  %d"%bank,func(): bank=bank%3+1; forge())
	button(154,641,100,"Save",save_army).disabled=total>600
	button(264,641,102,"Load",load_army)
	label_at(46,714,note,16,Art.GOLD)
	label_at(1072,44,"ASSEMBLY    /    %02d"%(slot+1),23)
	for i in 4:
		label_at(1072,116+i*85,["CHASSIS","WEAPON","PLATING","REACTOR"][i],14,Art.ICE)
		var item=F.SLOTS[i][row[i]]
		button(1072,142+i*85,320,"%s     ·     %d PT      ›"%[item.name,item.cost],func(): cycle(i))
	var u=F.build(row,0,Vector2.ZERO)
	label_at(1072,467,"Hull   %d       Block   %d       Speed   %.1f\nRange   %.1f     Pierce   %d    DPS   %.1f"%[u.hp,u.block,u.speed,u.arm.reach,u.arm.pierce,0.42*u.arm.hit/u.delay],17)
	label_at(510,632,"DRAG TO ROTATE     /     WHEEL TO ZOOM",16,Art.ICE)
	label_at(510,675,"Thorn Communion   ·   Talons drain hull\nAmber ruins reduce ranged damage by 35%.",17)
	button(1072,560,320,"Relay   /   Hold for 20 s" if relay else "Arena   /   Eliminate all",func(): relay=not relay; forge())
	button(1072,616,320,"Shadows    "+("ON" if light.shadow_enabled else "OFF"),func(): light.shadow_enabled=not light.shadow_enabled; forge())
	button(1072,700,320,"DEPLOY WING    →" if total<=600 else "OVER BUDGET",deploy,true).disabled=total>600

func cycle(i):
	rows[slot][i]=(rows[slot][i]+1)%[2,3,2,2][i]
	forge()

func recruit():
	rows.append([0,2,0,0])
	slot=rows.size()-1
	forge()

func remove_unit():
	rows.remove_at(slot)
	slot=max(0,slot-1)
	forge()

func save_army():
	if F.valid(rows):
		config.set_value("files",str(bank),rows.duplicate(true))
		forge("Wing saved" if config.save(SAVE)==OK else "Save failed")

func load_army():
	var saved=config.get_value("files",str(bank),[])
	if F.valid(saved):
		rows=saved.duplicate(true)
		slot=0
		forge("Wing loaded")
	else:
		forge("No valid wing in this file")

func point(p):
	return Vector3(p.x,0,p.y)

func deploy():
	if not F.valid(rows):
		return
	clear(ui)
	clear(world)
	preview=null
	paused=false
	sim=A.new(rows,relay,wave)
	cam.size=26
	cam.position=Vector3(0,32,22)
	cam.look_at(Vector3.ZERO)
	art.field(world)
	if relay:
		art.part(world,Vector3.UP*0.05,Vector3(3.5,1,3.5),Art.GOLD,3)
	for u in sim.troops:
		u.node=Node3D.new()
		world.add_child(u.node)
		u.node.position=point(u.pos)
		u.body=art.model(u.node,u.row)
		u.body.rotation.y=PI/2 if u.team else -PI/2
		u.ring=art.part(u.node,Vector3.UP*0.07,Vector3.ONE,Art.ICE,3)
		u.bar=art.part(u.node,Vector3.UP*2.5,Vector3(1.6,0.09,0.09),Art.FIRE if u.team else Art.ICE)
	select_all()
	status=label_at(42,21,"",23,Art.ICE)
	button(985,17,128,"Formation",formation)
	button(1124,17,128,"Pause   [P]",pause)
	button(1262,17,138,"Forge   [Esc]",forge)
	label_at(44,753,"LMB   Select       Shift   Add       A   All       RMB   Move / Focus fire       H   Hold       Space   Advance       P   Pause",18)
	refresh()

func formation():
	spread=3 if spread==2 else 2
	refresh()

func pause():
	paused=not paused
	refresh()

func select_all():
	selected=sim.troops.filter(func(u): return u.team==0 and u.hp>0)

func refresh():
	for u in sim.troops:
		u.ring.visible=u in selected
		u.bar.scale.x=max(0.001,1.6*u.hp/u.max_hp)
		u.bar.material_override=art.materials[Art.GOLD] if u.cover else null
	status.text="%03ds    "%ceil(180-sim.elapsed)+("PAUSED    " if paused else "")+("RELAY   %.1f   /   %.1f"%sim.score if relay else "ELIMINATION")+"      %d SELECTED     %s"%[selected.size(),"OPEN" if spread==3 else "CLOSE"]

func order(p,enemy):
	for i in selected.size():
		var u=selected[i]
		u.focus=enemy
		u.hold=false
		u.goal=null
		if enemy==null:
			var offsets=[Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1)]
			var dest=sim.free_cell(p+offsets[i]*spread)
			if dest==null:
				dest=sim.free_cell(p)
			if dest!=null:
				u.goal=Vector2(dest)
				u.hold=true

func _unhandled_input(e):
	if sim==null:
		if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			angle+=e.relative.x*0.012
			preview.rotation.y=PI+angle
		if e is InputEventMouseButton and e.pressed:
			if e.button_index in [4,5]:
				cam.size=clamp(cam.size+(0.35 if e.button_index==5 else -0.35),3.8,6.5)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				forge()
				return
			KEY_P: pause()
			KEY_A: select_all()
			KEY_H,KEY_SPACE:
				for u in selected:
					u.goal=null
					u.focus=null
					u.hold=e.keycode==KEY_H
		refresh()
	if e is InputEventMouseButton and e.pressed:
		var under=null
		var radius=39.0
		for u in sim.troops:
			if u.hp<=0 or u.team!=(1 if e.button_index==2 else 0):
				continue
			var d=cam.unproject_position(point(u.pos)+Vector3.UP).distance_to(e.position)
			if d<radius:
				under=u
				radius=d
		if e.button_index==1:
			if not e.shift_pressed:
				selected.clear()
			if under!=null and under not in selected:
				selected.append(under)
		elif e.button_index==2:
			var p=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(e.position),cam.project_ray_normal(e.position))
			order(Vector2(p.x,p.z),under)
		refresh()

func _physics_process(dt):
	if sim==null or paused or sim.winner>=0:
		return
	sim.tick(dt)
	for u in sim.troops:
		if not u.node.visible:
			continue
		var dest=point(u.pos)
		if u.hp<=0:
			u.node.hide()
			selected.erase(u)
			var blast=art.part(world,dest+Vector3.UP,Vector3.ONE*0.1,Art.FIRE,2)
			var burst=create_tween()
			burst.tween_property(blast,"scale",Vector3.ONE*2.4,0.12)
			burst.tween_property(blast,"scale",Vector3.ONE*0.01,0.22)
			burst.tween_callback(blast.queue_free)
		elif dest!=u.node.position:
			u.body.look_at(dest+Vector3.UP*u.body.position.y)
			u.node.position=dest
			u.body.position.y=0.07*abs(sin(sim.elapsed*12))
	for pair in sim.shots:
		var a=pair[0]
		var b=pair[1]
		var start=point(a.pos)+Vector3.UP*1.25
		var end=point(b.pos)+Vector3.UP
		if a.pos!=b.pos:
			a.body.look_at(point(b.pos)+Vector3.UP*a.body.position.y)
		var bolt=art.part(world,start,Vector3(0.14,0.14,0.59),Art.FIRE if a.team else Art.ICE)
		if a.pos!=b.pos:
			bolt.look_at(end)
		var t=create_tween()
		t.tween_property(bolt,"position",end,0.1)
		t.tween_callback(bolt.queue_free)
		a.body.position=(end-start).normalized()*(0.42 if a.row[1]==2 else -0.15)
		create_tween().tween_property(a.body,"position",Vector3.ZERO,0.17)
		if not sound.playing:
			sound.pitch_scale=0.65+a.row[1]*0.23
			sound.play()
	refresh()
	if sim.winner>=0:
		if sim.winner==0:
			wave+=1
			config.set_value("career","wins",wave)
			config.save(SAVE)
		button(550,375,340,["VICTORY","DEFEAT","DRAW"][sim.winner]+"    /    Return to forge",forge,true)
