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
var demo=0
var demo_time=0.0
var beacon
var command
var warning
var markers={}
const ROLES=["KESTREL    /    +50% opening hit after moving","BASTION    /    22% less damage on hold","","","HALO    /    Repairs allies within 4.5 m"]
const CHASSIS=[0,1,4]
var spread=2
var sound=AudioStreamPlayer.new()
var stomp=AudioStreamPlayer.new()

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
	add_child(stomp)
	stomp.stream=clip
	stomp.volume_db=-21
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
	stomp.stop()
	markers.clear()
	sim=null
	clear(ui)
	clear(world)
	selected.clear()
	cam.size=6.35
	cam.position=Vector3(0,4.9,8)
	cam.look_at(Vector3.UP)
	art.part(world,Vector3(0,-0.17,0),Vector3(3.9,0.32,3.9),Art.STEEL,1)
	for r in [1.55,1.88]:
		art.part(world,Vector3.ZERO,Vector3(r,0.5,r),Art.ICE,3)
	var row=rows[slot]
	preview=art.model(world,row)
	preview.contact.connect(footfall)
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
	label_at(1072,467,"Hull   %d       Block   %d       Speed   %.1f\nRange   %.1f     Pierce   %d    DPS   %.1f"%[u.hp,u.block,u.speed,u.arm.reach,u.arm.pierce,0.25*u.arm.hit/u.delay],17)
	label_at(472,43,ROLES[row[0]],18,Art.GOLD)
	button(470,654,145,"Idle",func(): demo=0; forge(),demo==0)
	button(625,654,145,"Stride",func(): demo=1; forge(),demo==1)
	button(780,654,145,"Fire",func(): demo=2; forge(),demo==2)
	label_at(485,716,"DRAG TO ROTATE     /     WHEEL TO ZOOM",16,Art.ICE)
	button(1072,560,320,"Relay   /   Hold for 30 s" if relay else "Arena   /   Eliminate all",func(): relay=not relay; forge())
	button(1072,616,320,"Shadows    "+("ON" if light.shadow_enabled else "OFF"),func(): light.shadow_enabled=not light.shadow_enabled; forge())
	button(1072,700,320,"DEPLOY WING    →" if total<=600 else "OVER BUDGET",deploy,true).disabled=total>600

func cycle(i):
	if i==0:
		rows[slot][0]=CHASSIS[(CHASSIS.find(rows[slot][0])+1)%3]
	else:
		rows[slot][i]=(rows[slot][i]+1)%F.SLOTS[i].size()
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
	targeting=false
	sim=A.new(rows,relay,wave)
	cam.size=27
	cam.position=Vector3(0,32,22)
	cam.look_at(Vector3.ZERO)
	art.field(world)
	if relay:
		beacon=art.part(world,Vector3.UP*0.05,Vector3(3.5,1,3.5),Art.GOLD,3)
	for u in sim.troops:
		u.node=Node3D.new()
		world.add_child(u.node)
		u.node.position=point(u.pos)
		u.body=art.model(u.node,u.row)
		u.body.contact.connect(footfall)
		u.body.rotation.y=PI/2 if u.team else -PI/2
		u.ring=art.part(u.node,Vector3.UP*0.07,Vector3.ONE,Art.ICE,3)
		u.aura=art.part(u.node,Vector3.UP*0.45,Vector3.ONE*1.18,Art.GOLD,3)
		u.bar=art.part(u.node,Vector3.UP*2.5,Vector3(1.6,0.09,0.09),Art.FIRE if u.team else Art.ICE)
	select_all()
	status=label_at(42,21,"",23,Art.ICE)
	button(985,17,128,"Formation",formation)
	button(1124,17,128,"Pause   [P]",pause)
	button(1262,17,138,"Forge   [Esc]",forge)
	command=label_at(46,693,"",18,Art.ICE)
	warning=label_at(480,77,"",21,Art.GOLD)
	button(346,687,196,"Q    Barrier    35",func(): ability(0))
	button(552,687,238,"E    Strike cursor    45",func(): targeting=true; refresh())
	button(800,687,210,"R    Surge    30",func(): ability(2))
	label_at(44,753,"LMB   Select       Shift   Add       A   All       RMB   Move / Focus fire       H   Hold       Space   Advance       F   Relay       P   Pause",18)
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
		u.aura.visible=u.guard>0 or u.boost>0
		u.aura.material_override=art.materials[Art.ICE if u.guard>0 else Art.GOLD]
		u.bar.scale.x=max(0.001,1.6*u.hp/u.max_hp)
		u.bar.material_override=art.materials[Art.GOLD] if u.cover else null
	command.text="CHARGE     %03d / 100"%sim.energy
	warning.text=""
	if relay:
		beacon.position=point(sim.center)+Vector3.UP*0.05
		warning.text="RELAY    /    F TO CAPTURE    •    MOVES IN   %02d s"%ceil(sim.next_shift-sim.elapsed)
	for h in sim.hazards:
		if h.team:
			warning.text="INCOMING    /    LEAVE THE RED ZONE    %.1f"%h.time
	if targeting:
		warning.text="STRIKE    /    LEFT CLICK TARGET    •    RMB CANCEL"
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
				cam.size=clamp(cam.size+(0.35 if e.button_index==5 else -0.35),4.8,7.2)
		return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		pan(-e.relative*cam.size/810.0)
	if e is InputEventMouseButton and e.pressed and e.button_index in [4,5]:
		var old=cam.size
		cam.size=clampf(old+(2 if e.button_index==5 else -2),9,27)
		pan((e.position-Vector2(720,405))*(old-cam.size)/810.0)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_ESCAPE:
				forge()
				return
			KEY_P: pause()
			KEY_F:
				if relay:
					order(sim.center,null)
			KEY_Q: ability(0)
			KEY_E: ability(1)
			KEY_R: ability(2)
			KEY_A: select_all()
			KEY_H,KEY_SPACE:
				for u in selected:
					u.goal=null
					u.focus=null
					u.hold=e.keycode==KEY_H
		refresh()
	if e is InputEventMouseButton and e.pressed:
		if targeting:
			if e.button_index==1:
				ability(1)
			targeting=false
			refresh()
			return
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
	for h in sim.hazards:
		if not markers.has(h.pos):
			var tint=Art.FIRE if h.team else Art.ICE
			var ring=art.part(world,point(h.pos)+Vector3.UP*0.13,Vector3.ONE*h.radius,tint,3)
			ring.mesh.inner_radius=0.89
			for i in 12:
				var ang=i*TAU/12
				art.part(ring,Vector3(sin(ang),0.12,cos(ang)),Vector3(0.04,0.24,0.04),tint,2)
			markers[h.pos]=ring
	for h in sim.events:
		if markers.has(h.pos):
			markers[h.pos].queue_free()
			markers.erase(h.pos)
		var tint=Art.FIRE if h.team else Art.ICE
		var beam=art.part(world,point(h.pos)+Vector3.UP*5,Vector3(h.radius,10,h.radius),tint,1)
		var fade=beam.create_tween()
		fade.tween_property(beam,"scale",Vector3(0.03,10,0.03),0.36)
		fade.tween_callback(beam.queue_free)
		impact(point(h.pos),tint,h.radius)
		sound.pitch_scale=0.34
		sound.play()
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
			impact(dest,Art.GOLD,1.7)
			continue
		var travel=dest-u.node.position
		if travel.length()>0.0001:
			u.node.position=dest
		if travel.length()>dt*1.55:
			u.body.rotation.y=lerp_angle(u.body.rotation.y,atan2(-travel.x,-travel.z),dt*12)
		u.body.animate(dt,travel.length())
	for pair in sim.shots:
		var a=pair[0]
		var b=pair[1]
		var dir=b.pos-a.pos
		if dir.length()>0.01:
			a.body.rotation.y=atan2(-dir.x,-dir.y)
		var start=a.body.fire()
		var end=point(b.pos)+Vector3.UP
		var tint=Art.FIRE if a.team else Art.ICE
		if a.row[1]!=2:
			var length=start.distance_to(end)
			if length>0.01:
				var bolt=art.part(world,(start+end)*0.5,Vector3(0.09,0.09,length),tint)
				bolt.look_at(end)
				var t=bolt.create_tween()
				t.tween_property(bolt,"scale",Vector3(0.001,0.001,length),0.18 if a.row[1]==1 else 0.08)
				t.tween_callback(bolt.queue_free)
		impact(end,tint,0.4 if a.row[1]==0 else 0.85)
		if not sound.playing or a.row[1]==1:
			sound.pitch_scale=[1.25,0.51,0.8][a.row[1]]/sqrt(a.body.mass)
			sound.play()
	refresh()
	if sim.winner>=0:
		if sim.winner==0:
			wave+=1
			config.set_value("career","wins",wave)
			config.save(SAVE)
		button(550,375,340,["VICTORY","DEFEAT","DRAW"][sim.winner]+"    /    Return to forge",forge,true)

var targeting=false

func pan(delta):
	var limit=27-cam.size
	cam.position.x=clampf(cam.position.x+delta.x,-limit*0.85,limit*0.85)
	cam.position.z=22+clampf(cam.position.z-22+delta.y*1.21,-limit*0.54,limit*0.54)

func footfall(pos,weight):
	if not stomp.playing:
		stomp.pitch_scale=0.54/weight
		stomp.play()
	if weight<1 and sim!=null:
		return
	pos.y=0.04
	var dust=art.part(world,pos,Vector3.ONE*0.12,Art.STEEL,3)
	dust.mesh.inner_radius=0.84
	var t=dust.create_tween()
	t.tween_property(dust,"scale",Vector3.ONE*weight*0.55,0.23)
	t.parallel().tween_property(dust,"transparency",1.0,0.23)
	t.tween_callback(dust.queue_free)

func ability(id):
	var mouse=get_viewport().get_mouse_position()
	var p=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(mouse),cam.project_ray_normal(mouse))
	sim.cast(id,Vector2(clampf(p.x,-17,17),clampf(p.z,-10,10)),selected)
	refresh()

func impact(pos,tint,size):
	for i in 6:
		var dir=Vector3(sin(i*2.4),randf_range(0.3,1.5),cos(i*2.4))
		var chip=art.part(world,pos,Vector3(0.08,0.21,0.08)*size,tint,2)
		chip.rotation=Quaternion(Vector3.UP,dir.normalized()).get_euler()
		var tween=chip.create_tween()
		tween.tween_property(chip,"position",pos+dir*size,0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(chip,"scale",Vector3.ONE*0.001,0.27)
		tween.tween_callback(chip.queue_free)

func _process(dt):
	if sim!=null or not is_instance_valid(preview):
		return
	demo_time+=dt
	preview.animate(dt,F.FRAMES[rows[slot][0]].speed*dt*0.66 if demo==1 else 0.0)
	if demo==2 and demo_time>F.ARMS[rows[slot][1]].delay:
		demo_time=0
		var muzzle=preview.fire()
		impact(muzzle,Art.ICE,0.44)
		sound.pitch_scale=[1.25,0.51,0.8][rows[slot][1]]/sqrt(preview.mass)
		sound.play()
