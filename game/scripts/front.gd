extends Node3D
const Career=preload("career.gd")
var war=Career.new()
var mission=0
var page="forge"
var report={}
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
var relay=false
var mode=0
var ore=0
var paid=0
var ranks={}
var veins=[]
var reserve={}
var save_error=false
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
const ROLES=["KESTREL    /    +50% opening hit after moving","BASTION    /    22% less damage on hold","BRIAR    /    Leech fangs restore hull","BLOOM    /    Regenerates in combat","HALO    /    Repairs allies within 4.5 m"]
const CHASSIS=[0,1,4]
var spread=2
var sound=AudioStreamPlayer.new()
const CRUNCH=preload("../assets/explosionCrunch_000.ogg")
const SLIME=preload("../assets/slime_000.ogg")
const LANCE=preload("../assets/laserLarge_000.ogg")
const IMPACT=preload("../assets/impactMetal_000.ogg")
const SHIELD=preload("../assets/forceField_000.ogg")
const CACHE=preload("../assets/computerNoise_000.ogg")
var pulse
var effect=AudioStreamPlayer.new()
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
	light.light_color=Color("ffe1ba")
	light.light_energy=1.22
	var rim=DirectionalLight3D.new()
	add_child(rim)
	rim.rotation_degrees=Vector3(-26,141,0)
	rim.light_color=Color("94bfff")
	rim.light_energy=1.08
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("08090a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b7c4d4")
	env.ambient_light_energy=0.51
	cam.environment=env
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=22050
	var data=PackedByteArray()
	data.resize(6400)
	for i in 3200:
		data.encode_s16(i*2,int(9000*exp(-i/650.0)*(sin(i*0.15-i*i*0.000021)+randf_range(-0.4,0.4))))
	clip.data=data
	pulse=clip
	sound.stream=clip
	add_child(effect)
	effect.volume_db=-13
	add_child(stomp)
	stomp.stream=IMPACT
	stomp.volume_db=-21
	sound.volume_db=-11
	config.load(SAVE)
	war.read_data(config)
	mission=war.stage%6
	mode=Career.MISSIONS[mission][1]
	relay=mode==1
	var previous=config.get_value("war","wing",[])
	if F.valid(previous):
		rows=previous.duplicate(true)
	ore=config.get_value("career","ore",2)
	ranks=config.get_value("career","ranks",{})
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
		style.bg_color=Color("51402d") if active else Color("1c2024")
		if state in ["hover","pressed"]:
			style.bg_color=Color("4f514a")
		style.border_width_left=3
		style.border_color=Art.GOLD if active else Art.STEEL
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(action)
	ui.add_child(b)
	return b

func forge(note=""):
	page="forge"
	sound.stop()
	stomp.stop()
	effect.stop()
	markers.clear()
	sim=null
	clear(ui)
	clear(world)
	selected.clear()
	cam.size=7.32
	cam.position=Vector3(0,4.9,8)
	cam.look_at(Vector3.UP*0.64)
	art.hangar(world)
	shade(0,0,395,810)
	shade(1043,0,397,810)
	shade(395,568,648,242)
	shade(395,0,648,87)
	art.part(world,Vector3(0,-0.17,0),Vector3(3.9,0.32,3.9),Art.STEEL,1)
	for r in [1.55,1.88]:
		art.part(world,Vector3.ZERO,Vector3(r,0.5,r),Art.ICE,3)
	var row=rows[slot]
	preview=art.model(world,row)
	preview.contact.connect(footfall)
	preview.rotation.y=angle+PI
	label_at(45,20,"IRON FRONT",36)
	var bio=F.organic(row)
	button(46,82,320,("THORN COMMUNION" if bio else "VESPER FOUNDRY")+"    ⇄",switch_house,true)
	var total=F.total(rows)
	label_at(46,135,"WING     %d / 600 PT"%total,24,Art.FIRE if total>600 else Art.BONE)
	for i in rows.size():
		var unit=rows[i]
		var id=pilot(i)
		button(46,184+49*i,320,"%s  %d   /   %s • %s  %d"%[Career.NAMES[id],war.level(id),F.FRAMES[unit[0]].name,F.weapon(unit).name.split(" ")[0],F.cost(unit)],func(): slot=i; forge(),i==slot)
	button(46,582,155,"+  Recruit",recruit).disabled=rows.size()>=8
	button(211,582,155,"Remove",remove_unit).disabled=rows.size()==1
	button(46,641,98,"File  %d"%bank,func(): bank=bank%3+1; forge())
	button(154,641,100,"Save",save_army).disabled=total>600
	button(264,641,102,"Load",load_army)
	label_at(46,709,"SAVE FAILED" if save_error else note,16,Art.GOLD)
	button(46,747,320,"Shadows   "+("ON" if light.shadow_enabled else "OFF")+"     /     Wins  %d"%wave,toggle_light)
	label_at(1072,34,("GENOME" if bio else "ASSEMBLY")+"    /    %02d"%(slot+1),23)
	var module=row[4] if row.size()>4 else 0
	var labels=["STRAIN","ORGAN","CARAPACE","METABOLISM","MUTATION"] if bio else ["CHASSIS","WEAPON","PLATING","REACTOR","SPECIALIZATION"]
	var items=[F.FRAMES[row[0]].name,F.weapon(row).name,["Hide","Osteoderm"][row[2]] if bio else F.SHELLS[row[2]].name,["Dormant","Frenzy"][row[3]] if bio else F.CORES[row[3]].name,(F.MUTATIONS if bio else F.MODULES)[module]]
	for i in 5:
		label_at(1072,83+i*70,labels[i],13,Art.GOLD)
		var cost=F.SLOTS[i][row[i]].cost if i<4 else (12 if module else 0)
		var part_button=button(1072,103+i*70,320,"%s     ·     %d PT      ›"%[items[i],cost],func(): cycle(i))
		part_button.tooltip_text=comparison(row,i)
		part_button.gui_input.connect(reverse_cycle.bind(i))
	label_at(1072,437,["No specialization","+25% movement speed","+25 hull   /   −12% speed","+45% damage below 45% enemy hull","Heal 18% of hit damage" if bio else "Hit damage recharges command","−18% speed   /   +1.4 reach" if bio else "−18% speed   /   +2 reach","Heal one nearby ally   /   2.1 per s" if bio else "Repair one nearby ally   /   1.6 per s"][module],15,Art.ICE)
	var rank=ranks.get(row[0],[0,0,0])
	var u=F.build(row,0,Vector2.ZERO,rank)
	war.apply_to(u,pilot(slot))
	insignia(preview,u)
	label_at(1072,469,"Hull   %d       Block   %d       Speed   %.1f\nRange   %.1f     Pierce   %d    DPS   %.1f"%[u.hp,u.block,u.speed,u.arm.reach,u.arm.pierce,0.25*u.arm.hit/u.delay],17)
	label_at(438,574,"PERMANENT    /    %s      •      %d ALLOY"%[F.FRAMES[row[0]].name.to_upper(),ore],16,Art.GOLD)
	for j in 3:
		var level=rank[j]
		var price="MAX" if level==3 else "%d alloy"%(level+2)
		var buy=button(438+189*j,601,182,"%s %d   /   %s"%[["Hull","Power","Speed"][j],level,price],func(): upgrade(j))
		buy.tooltip_text=["All of this chassis gain 10 hull","All of this chassis gain 5% base damage","All of this chassis gain 6% speed"][j]
		buy.disabled=level>=3 or ore<level+2
	label_at(433,16,"ALLOY    %02d       /       CORES    %02d       /       OPERATION    %02d"%[ore,war.shards,war.stage+1],20,Art.GOLD)
	label_at(433,50,"%s    •    %s"%[mission_name(),Career.GOALS[mode]],17,Art.ICE)
	button(432,654,99,"Idle",func(): demo=0; forge(),demo==0)
	button(539,654,99,"Stride",func(): demo=1; forge(),demo==1)
	button(646,654,99,"Fire",func(): demo=2; forge(),demo==2)
	button(753,654,257,"Orders   /   "+Career.TACTICS[u.stance],change_stance,true).tooltip_text=Career.HINTS[u.stance]
	var traits=["Poison   /   1.8 damage per second for 2.5 s","Splash   /   55% damage within 3.2 m","Drain   /   Heal 12% of damage"] if bio else ["Rapid fire   /   Best against light armor","Piercing shot   /   Ignores 6 armor","Melee   /   Bypasses ranged cover"]
	label_at(441,712,traits[row[1]],16,Art.ICE)
	label_at(441,743,ROLES[row[0]],16,Art.BONE)
	var pending=war.points(pilot(slot))
	button(1072,538,320,"VETERANS    /    Points   %d"%pending,workshop,true)
	button(1072,593,320,"WAR MAP    /    Change mission",map_page,true)
	label_at(1072,651,"Win    Alloy +%d    Cores +%d    XP +30"%payout(),16,Art.GOLD)
	button(1072,691,320,"DEPLOY WING    →" if total<=600 else "OVER BUDGET",deploy,true).disabled=total>600
	label_at(1072,750,"Hover parts to compare  •  RMB goes back",15,Art.ICE)

func cycle(i,direction=1):
	if i==0:
		var options=[2,3] if F.organic(rows[slot]) else CHASSIS
		rows[slot][0]=options[posmod(options.find(rows[slot][0])+direction,options.size())]
	elif i==4:
		if rows[slot].size()==4:
			rows[slot].append(0)
		rows[slot][4]=posmod(rows[slot][4]+direction,F.MODULES.size())
	else:
		rows[slot][i]=posmod(rows[slot][i]+direction,F.SLOTS[i].size())
	forge()

func recruit():
	rows.append([2 if F.organic(rows[0]) else 0,2,0,0])
	slot=rows.size()-1
	forge()

func remove_unit():
	var crew=war.assignments[int(F.organic(rows[0]))]
	crew.append(crew.pop_at(slot))
	rows.remove_at(slot)
	slot=max(0,slot-1)
	forge()

func save_army():
	if F.valid(rows):
		config.set_value("files",str(bank),rows.duplicate(true))
		config.set_value("crew",str(bank),war.assignments[int(F.organic(rows[0]))].duplicate())
		persist()
		forge("Wing saved" if config.save(SAVE)==OK else "Save failed")

func load_army():
	var saved=config.get_value("files",str(bank),[])
	if F.valid(saved):
		rows=saved.duplicate(true)
		var family=int(F.organic(rows[0]))
		war.assignments[family]=config.get_value("crew",str(bank),war.assignments[family]).duplicate()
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
	paid=0
	veins.clear()
	page="battle"
	persist()
	sim=A.new(rows,relay,wave,mode==0,ranks,mission,int(war.stage/6.0))
	for i in rows.size():
		war.apply_to(sim.troops[i],pilot(i))
	for d in sim.deposits:
		var node=Node3D.new()
		world.add_child(node)
		node.position=point(d.pos)
		art.part(node,Vector3.UP*0.08,Vector3.ONE*2.6,Art.GOLD,3)
		art.part(node,Vector3.UP*0.42,Vector3(1.6,0.94,1.6),Color("db9a4c"),9)
		var bar=art.part(node,Vector3.UP*1.3,Vector3(0.01,0.16,0.14),Art.ICE)
		veins.append([node,bar])
	cam.size=27
	cam.position=Vector3(0,32,22)
	cam.look_at(Vector3.ZERO)
	art.field(world,sim.obstacles)
	shade(0,0,1440,70)
	shade(0,678,1440,132)
	shade(453,72,580,40)
	if relay:
		beacon=art.part(world,Vector3.UP*0.05,Vector3(3.5,1,3.5),Art.GOLD,3)
	for u in sim.troops:
		u.node=Node3D.new()
		world.add_child(u.node)
		u.node.position=point(u.pos)
		u.body=art.model(u.node,u.row)
		u.body.contact.connect(footfall)
		insignia(u.body,u)
		if u.get("warden",false):
			u.body.scale*=1.38
		if u.team and (u.relic==4 or u.get("warden",false)):
			var tag=Label3D.new()
			tag.text="WARDEN" if u.relic!=4 else "HEALER"
			tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			tag.position.y=3.2
			tag.pixel_size=0.018
			u.node.add_child(tag)
		u.body.rotation.y=PI/2 if u.team else -PI/2
		u.ring=art.part(u.node,Vector3.UP*0.07,Vector3.ONE,Art.ICE,3)
		u.aura=art.part(u.node,Vector3.UP*0.45,Vector3.ONE*1.18,Art.GOLD,3)
		u.bar=art.part(u.node,Vector3.UP*2.5,Vector3(1.6,0.09,0.09),Art.FIRE if u.team else Art.ICE)
	select_all()
	label_at(1030,697,"Win    Alloy +%d    Cores +%d"%payout(),16,Art.GOLD)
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
	if sim.salvage:
		warning.text="SECURE GOLD CACHES    /    HOLD UNCONTESTED FOR 2s"
		for i in veins.size():
			veins[i][0].visible=not sim.deposits[i].done
			veins[i][1].scale.x=maxf(0.01,sim.deposits[i].progress)
	for h in sim.hazards:
		if h.team:
			warning.text="INCOMING    /    LEAVE THE RED ZONE    %.1f"%h.time
	if targeting:
		warning.text="STRIKE    /    LEFT CLICK TARGET    •    RMB CANCEL"
	if save_error:
		warning.text="SAVE FAILED    /    CHECK DISK ACCESS"
	status.text="%03ds    "%ceil(180-sim.elapsed)+("PAUSED    " if paused else "")+("RELAY   %.1f   /   %.1f"%sim.score if relay else ("SALVAGE   %d / 3    +%d ALLOY"%[sim.collected,paid] if sim.salvage else "ELIMINATION"))+"      %d SELECTED     %s"%[selected.size(),"OPEN" if spread==3 else "CLOSE"]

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
	if page not in ["forge","battle"]:
		if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
			forge()
		return
	if sim==null:
		if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			angle+=e.relative.x*0.012
			preview.rotation.y=PI+angle
		if e is InputEventMouseButton and e.pressed:
			if e.button_index in [4,5]:
				cam.size=clamp(cam.size+(0.35 if e.button_index==5 else -0.35),4.8,8.4)
		return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		pan(-e.relative*cam.size/810.0)
	if e is InputEventMouseButton and e.pressed and e.button_index in [4,5]:
		var old=cam.size
		cam.size=clampf(old+(2 if e.button_index==5 else -2),9,27)
		pan((e.position-Vector2(720,405))*(old-cam.size)/810.0)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode>=KEY_1 and e.keycode<=KEY_8:
			var index=e.keycode-KEY_1
			if index<rows.size() and sim.troops[index].hp>0:
				selected=[sim.troops[index]]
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
	if sim.collected>paid:
		ore+=sim.collected-paid
		paid=sim.collected
		cue(CACHE)
		persist()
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
		cue(CRUNCH)
	for u in sim.troops:
		if not u.node.visible:
			continue
		var dest=point(u.pos)
		if u.hp<=0:
			u.node.hide()
			wreck(u,dest)
			cue(CRUNCH)
			selected.erase(u)
			var blast=art.part(world,dest+Vector3.UP,Vector3.ONE*0.1,Color("660e11") if F.organic(u.row) else Art.FIRE,5)
			var burst=blast.create_tween()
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
		if F.organic(a.row):
			tint=Color("bed764")
			if a.row[1]!=2:
				art.plume(world,end,tint,1.65,Art.SMOKE,0.49)
		elif a.row[1]!=2:
			art.plume(world,start,Art.GOLD,1.62,Art.FLASH,0.13)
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
			discharge(a.row,a.body.mass)
	refresh()
	if sim.winner>=0:
		finish_sortie()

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
	if sim.cast(id,Vector2(clampf(p.x,-17,17),clampf(p.z,-10,10)),selected):
		cue(SHIELD)
	refresh()

func impact(pos,tint,size):
	art.plume(world,pos,tint,size*2.4,Art.SPARK,0.19)
	if size>1:
		art.plume(world,pos,Color("67554e"),size*1.7,Art.SMOKE,0.93)
		art.plume(world,pos,Art.GOLD,size*2.3,Art.FLASH,0.23)
	for i in 6:
		var dir=Vector3(sin(i*2.4),randf_range(0.3,1.5),cos(i*2.4))
		var chip=art.part(world,pos,Vector3(0.08,0.21,0.08)*size,tint,2)
		chip.rotation=Quaternion(Vector3.UP,dir.normalized()).get_euler()
		var tween=chip.create_tween()
		tween.tween_property(chip,"position",pos+dir*size,0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(chip,"scale",Vector3.ONE*0.001,0.27)
		tween.tween_callback(chip.queue_free)

func _process(dt):
	if page!="forge" or sim!=null or not is_instance_valid(preview):
		return
	demo_time+=dt
	preview.animate(dt,F.FRAMES[rows[slot][0]].speed*dt*0.66 if demo==1 else 0.0)
	if demo==2 and demo_time>F.weapon(rows[slot]).delay:
		demo_time=0
		var muzzle=preview.fire()
		impact(muzzle,Art.ICE,0.44)
		discharge(rows[slot],preview.mass)

func cycle_mode():
	mission=-1
	mode=(mode+1)%3
	relay=mode==1
	forge()

func switch_house():
	var bio=F.organic(rows[0])
	reserve[bio]=rows
	rows=reserve.get(not bio,(F.DEFAULT if bio else F.BROOD).duplicate(true))
	slot=0
	forge()

func persist():
	war.write_data(config)
	if F.valid(rows):
		config.set_value("war","wing",rows.duplicate(true))
	config.set_value("career","ore",ore)
	config.set_value("career","ranks",ranks)
	save_error=config.save(SAVE)!=OK

func upgrade(track):
	var frame=rows[slot][0]
	var rank=ranks.get(frame,[0,0,0])
	var price=rank[track]+2
	if rank[track]>=3 or ore<price:
		return
	ore-=price
	rank[track]+=1
	ranks[frame]=rank
	persist()
	forge("Save failed" if save_error else ["+10 hull","+5% base damage","+6% movement"][track])

func shade(x,y,w,h):
	var panel=ColorRect.new()
	panel.position=Vector2(x,y)
	panel.size=Vector2(w,h)
	panel.color=Color(0.027,0.032,0.04,0.94)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(panel)

func cue(clip):
	effect.stream=clip
	effect.play()

func discharge(row,mass):
	sound.stream=SLIME if F.organic(row) else [pulse,LANCE,IMPACT][row[1]]
	sound.pitch_scale=[1.25,0.76,0.87][row[1]]/sqrt(mass)
	sound.play()

func reverse_cycle(event,index):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
		get_viewport().set_input_as_handled()
		cycle(index,-1)

func comparison(row,index):
	var bio=F.organic(row)
	var options=[2,3] if bio else CHASSIS
	var count=options.size() if index==0 else (F.MODULES.size() if index==4 else F.SLOTS[index].size())
	var lines=["Left click next    /    Right click previous"]
	for i in count:
		var candidate=row.duplicate()
		if candidate.size()==4:
			candidate.append(0)
		candidate[index]=options[i] if index==0 else i
		var u=F.build(candidate,0,Vector2.ZERO,ranks.get(candidate[0],[0,0,0]))
		war.apply_to(u,pilot(slot))
		var names=[F.FRAMES[candidate[0]].name,u.arm.name,["Hide","Osteoderm"][candidate[2]] if bio else F.SHELLS[candidate[2]].name,["Dormant","Frenzy"][candidate[3]] if bio else F.CORES[candidate[3]].name,(F.MUTATIONS if bio else F.MODULES)[candidate[4]]]
		lines.append("%s   ·   %d pt   /   %d HP   /   %.1f speed   /   %.1f range   /   %.1f DPS"%[names[index],F.cost(candidate),u.max_hp,u.speed,u.arm.reach,0.25*u.arm.hit/u.delay])
	return "\n".join(lines)

func pilot(i):
	return war.assignments[int(F.organic(rows[0]))][i]

func toggle_light():
	light.shadow_enabled=not light.shadow_enabled
	forge()

func mission_name():
	return Career.MISSIONS[mission][0] if mission>=0 else "Free battle"

func payout():
	return [Career.MISSIONS[mission][3],Career.MISSIONS[mission][4]] if mission>=0 else [2,1]

func insignia(body,u):
	if u.relic<0:
		return
	var tint=[Art.FIRE,Art.BONE,Art.ICE,Art.GOLD,Color("92ab82"),Art.FIRE][u.relic]
	for s in [-1,1]:
		var mount=Vector3(s*0.58,0.56,0.16)
		art.part(body.hull,mount,Vector3(0.26,0.54,0.26),Art.STEEL,8)
		for i in 1+u.relic%3:
			art.part(body.hull,mount+Vector3(0,0.18+i*0.09,0),Vector3.ONE*0.18,tint,3)

func overlay(title,section):
	if sim==null and F.valid(rows):
		persist()
	page=section
	clear(ui)
	shade(0,0,1440,810)
	label_at(54,29,title,34)
	label_at(748,39,"ALLOY   %d      /      CORES   %d"%[ore,war.shards],21,Art.GOLD)
	button(1160,30,222,"Back to forge   [Esc]",forge)
	if save_error:
		label_at(56,777,"Saving failed. Check disk access.",16,Art.FIRE)

func workshop():
	overlay("VETERANS    /    ARMORY","workshop")
	var id=pilot(slot)
	var level=war.level(id)
	var xp=war.xp.get(id,0)
	label_at(54,112,"ACTIVE WING",16,Art.GOLD)
	for i in rows.size():
		var member=pilot(i)
		button(54,149+i*53,273,"%s    /    Lv. %d      +%d pts"%[Career.NAMES[member],war.level(member),war.points(member)],func(): slot=i; workshop(),i==slot)
	label_at(363,112,"%s    /    %s    /    LEVEL %d"%[Career.NAMES[id].to_upper(),F.FRAMES[rows[slot][0]].name.to_upper(),level],24,Art.ICE)
	var next=str(Career.THRESHOLDS[level]) if level<7 else "MAX"
	label_at(363,159,"%d / %s XP     •     Available points   %d     •     1 per level"%[xp,next,war.points(id)],18)
	label_at(363,217,"TRAINING    /    Pick 3 skills, 2 ranks each",17,Art.GOLD)
	label_at(876,217,"RELICS    /    One bearer per relic",17,Art.GOLD)
	for i in 6:
		var y=254+i*78
		var talent=Career.TALENTS[i]
		var learned=war.talents.get(id,[])
		var rank=learned.count(i)
		var known=rank>0
		button(363,y,479,talent[0]+"     /     %d of 2"%rank,train.bind(i),known).disabled=rank==2 or war.points(id)<1 or (not known and war.distinct(learned)>=3)
		label_at(363,y+46,talent[1],15)
		var relic=Career.RELICS[i]
		var current=war.equipped.get(id,-1)==i
		var owner=war.equipped.find_key(i)
		var action="Craft   1 core" if relic[2]==1 else "Craft   %d cores"%relic[2]
		if i in war.owned:
			action="Unequip" if current else ("Equip" if owner==null else "Take from "+Career.NAMES[owner])
		button(876,y,506,relic[0]+"     /     "+action,arm.bind(i),current).disabled=i not in war.owned and war.shards<relic[2]
		label_at(876,y+46,relic[1],15)
	button(54,591,273,"Rotate reserve" if rows.size()<8 else "Swap with next veteran",swap_crew)
	button(54,648,273,"Reset skills   /   Free",reset_skills)
	var behavior=war.stance.get(id,0)
	button(54,705,273,"Orders    /    "+Career.TACTICS[behavior],change_stance,true)
	label_at(54,754,Career.HINTS[behavior],14,Art.ICE)
	var kit=F.build(rows[slot],0,Vector2.ZERO,ranks.get(rows[slot][0],[0,0,0]))
	war.apply_to(kit,id)
	label_at(363,739,"HULL   %d      ARMOR   %d      SPEED   %.1f      REACH   %.1f      BASE DPS    %.1f"%[kit.max_hp,kit.block,kit.speed,kit.arm.reach,kit.arm.hit*0.25/kit.delay],18,Art.ICE)

func swap_crew():
	var team=war.assignments[int(F.organic(rows[0]))]
	var old=team[slot]
	if rows.size()<8:
		team[slot]=team.pop_at(rows.size())
		team.append(old)
	else:
		var other=(slot+1)%8
		team[slot]=team[other]
		team[other]=old
	persist()
	workshop()

func train(index):
	if war.learn(pilot(slot),index):
		persist()
	workshop()

func arm(index):
	if war.use_relic(pilot(slot),index):
		persist()
	workshop()

func reset_skills():
	war.talents.erase(pilot(slot))
	persist()
	workshop()

func map_page():
	overlay("WAR MAP    /    ASHEN REACH","map")
	var stage=war.stage%6
	label_at(55,109,"CAMPAIGN    %02d     /     %d OF 6 STRONGHOLDS TAKEN"%[1+int(war.stage/6.0),stage],20,Art.GOLD)
	for i in 6:
		var m=Career.MISSIONS[i]
		var y=164+i*84
		var state=["CLEARED","FRONT","LOCKED"][int(sign(i-stage))+1]
		button(55,y,350,"%02d    %s    /    %s"%[i+1,m[0],state],contract.bind(i),mission==i).disabled=i>stage
		label_at(428,y+1,"%s     Alloy +%d     Cores +%d"%[Career.GOALS[m[1]],m[3],m[4]],17,Art.ICE)
		label_at(428,y+29,m[2],16)
	label_at(1035,113,"WING DOCTRINE",18,Art.GOLD)
	for d in 3:
		button(1035,164+d*84,345,["Balanced","Forced march","Iron line"][d],choose_doctrine.bind(d),war.doctrine==d)
		label_at(1035,212+d*84,["Standard issue","+18% movement, −10% hull","+20 hull, −14% movement"][d],16)
	label_at(1035,443,"FREE BATTLES    /    Replay anytime",16,Art.GOLD)
	for i in 3:
		button(1035,486+i*54,345,["Salvage","Relay","Elimination"][i],free_battle.bind(i),mission<0 and mode==i)
	label_at(55,696,"Win the front mission to advance. Clear the Black Gate to start a harder campaign.",18)
	label_at(55,736,"Each secured cache banks 1 alloy immediately. Finish a defeat for 1 more alloy and veteran XP.",16,Art.ICE)
	button(1035,699,345,"Return to assembly",forge,true)

func choose_doctrine(d):
	war.doctrine=d
	persist()
	map_page()

func free_battle(index):
	mission=-1
	mode=index
	relay=mode==1
	forge()

func contract(i):
	if i>war.stage%6:
		return
	mission=i
	mode=Career.MISSIONS[i][1]
	relay=mode==1
	forge()

func finish_sortie():
	if page!="battle" or sim.winner<0:
		return
	var win=sim.winner==0
	var result=war.resolve(sim.troops,win,mission,paid)
	if win:
		wave+=1
		config.set_value("career","wins",wave)
	ore+=result.alloy
	report=result
	persist()
	overlay(["VICTORY","DEFEAT","DRAW"][sim.winner]+"    /    "+mission_name().to_upper(),"report")
	label_at(55,111,"ALLOY   +%d      /      CORES   +%d      /      CACHES BANKED   %d"%[result.alloy+paid,result.cores,paid],24,Art.GOLD)
	label_at(55,163,"VETERAN                         DIRECT KILLS              EXPERIENCE                   PROMOTION",16,Art.ICE)
	for i in result.records.size():
		var rec=result.records[i]
		var y=205+54*i
		label_at(55,y,Career.NAMES[rec[0]],21)
		label_at(290,y,str(rec[3]),21)
		label_at(509,y,"+%d XP"%rec[1],21)
		label_at(755,y,"Lv. %d   %s"%[war.level(rec[0]),"  +1 SKILL POINT" if rec[2] else ""],19,Art.GOLD if rec[2] else Art.BONE)
	if result.advance:
		mission=war.stage%6
		mode=Career.MISSIONS[mission][1]
		relay=mode==1
		label_at(55,653,"Unlocked    /    "+mission_name(),21,Art.GOLD)
	else:
		label_at(55,653,"Your veterans keep their XP. Refit and try another approach.",19)
	button(55,710,300,"Spend XP and cores",workshop,true)
	button(376,710,300,"Review war map",map_page)
	button(697,710,300,"Upgrade chassis",forge)

func wreck(u,pos):
	var bio=F.organic(u.row)
	var stain=Color("4a0d0e") if bio else Color("141419")
	for i in 9:
		var angle_i=randf()*TAU
		var direction=Vector3(cos(angle_i),0,sin(angle_i))
		var stop=pos+direction*randf_range(0.35,1.7)
		var ink=art.part(world,pos.lerp(stop,0.6)+Vector3.UP*0.025,Vector3(randf_range(0.45,1.35),0.022,randf_range(0.3,0.95)),stain,1)
		ink.rotation.y=angle_i
		var shard=art.part(world,pos+Vector3.UP,Vector3(0.16,randf_range(0.22,0.54),0.15),u.body.paint,5 if bio else 4)
		var flight=shard.create_tween()
		flight.tween_property(shard,"position",pos.lerp(stop,0.45)+Vector3.UP*randf_range(1.3,2.0),0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		flight.parallel().tween_property(shard,"rotation",Vector3(angle_i,angle_i*2,1.4),0.18)
		flight.tween_property(shard,"position",stop+Vector3.UP*0.09,0.31).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

func change_stance():
	var id=pilot(slot)
	war.stance[id]=(war.stance.get(id,0)+1)%Career.TACTICS.size()
	persist()
	if page=="workshop":
		workshop()
	else:
		forge()
