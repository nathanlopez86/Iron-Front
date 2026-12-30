extends Node

# Voluntary north-trail duels. Call step only during free movement, so the
# challenge, guard window and camera weapon pause along with the game.
signal notice(text)
signal started
signal died

const TINT=Color("f1c57f")
const INK=Color("0a1115ec")
const SAGE=Color("b4e4c4")
const RUST=Color("f39879")
const FONT=preload("res://art/sans.ttf")
const OUTLAW=preload("res://world/trail/outlaw.png")
const BARK=preload("res://world/nature/bark_willow_Diffuse.jpg")
const RANGE=2.8
var active=false
var training=false
var world
var life
var layers
var panel
var text
var tips
var player_bar
var foe_bar
var foe
var kit
var axe
var swinger
var tap
var red
var fx
var rival=Vector2.ZERO
var cooldown=0.
var guard=0.
var swing=0.
var timing=0.
var opening=0.
var fallback=0.
var attack=0
var resolve=100
var wounds=100
var winding_up=false
var last=""
var last_time=0.
var impact=0.

func label(y,size,parent):
	var l=Label.new()
	l.position=Vector2(8,y)
	l.size=Vector2(590,0)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font",FONT)
	l.add_theme_font_size_override("font_size",size)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func rect(p,s,col,parent):
	var r=ColorRect.new()
	r.position=p
	r.size=s
	r.color=col
	r.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

func setup(place,model):
	world=place
	life=model
	layers=CanvasLayer.new()
	layers.layer=0
	add_child(layers)
	red=rect(Vector2.ZERO,Vector2(1440,810),Color(1,.15,.1,0),layers)
	panel=rect(Vector2(417,104),Vector2(606,98),INK,layers)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	text=label(10,23,panel)
	tips=label(48,19,panel)
	tips.modulate=SAGE
	rect(Vector2(18,82),Vector2(268,5),Color("454544"),panel)
	rect(Vector2(320,82),Vector2(268,5),Color("454544"),panel)
	player_bar=rect(Vector2(18,82),Vector2(268,5),SAGE,panel)
	foe_bar=rect(Vector2(320,82),Vector2(268,5),RUST,panel)
	fx=Label.new()
	fx.size=Vector2(596,48)
	fx.position=Vector2(422,548)
	fx.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	fx.add_theme_font_override("font",FONT)
	fx.add_theme_font_size_override("font_size",26)
	fx.add_theme_constant_override("outline_size",8)
	fx.add_theme_color_override("font_outline_color",Color("091213da"))
	layers.add_child(fx)
	panel.hide()
	tap=AudioStreamPlayer.new()
	tap.stream=preload("res://sound/tap.ogg")
	tap.volume_db=-1
	add_child(tap)
	foe=world.crowd.place("local",world.at(Vector2(0,-45)),0)
	var mesh=foe.get_node("Villager")
	mesh.mesh.size=Vector2(1.32,1.98)
	mesh.mesh.center_offset=Vector3.UP*.99
	var mat=mesh.material_override
	mat.set_shader_parameter("atlas",OUTLAW)
	mat.set_shader_parameter("start",Vector2.ZERO)
	mat.set_shader_parameter("extent",Vector2.ONE)
	foe.hide()
	kit=Node3D.new()
	world.eye.add_child(kit)
	weapon()
	kit.hide()

func _exit_tree():
	if is_instance_valid(foe): foe.queue_free()
	if is_instance_valid(kit): kit.queue_free()

func length_piece(parent,top,bottom,y,h,color,wood=false):
	var piece=MeshInstance3D.new()
	var cylinder=CylinderMesh.new()
	cylinder.radial_segments=14
	cylinder.top_radius=top
	cylinder.bottom_radius=bottom
	cylinder.height=h
	piece.mesh=cylinder
	piece.position.y=y
	var mat=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=.68
	if wood:
		mat.albedo_texture=BARK
		mat.uv1_scale=Vector3(.2,.72,1)
	piece.material_override=mat
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(piece)
	return piece

func weapon():
	# The first-person tool swings about an offscreen wrist.
	length_piece(kit,.027,.017,.19,.68,Color("de9865"),true)
	for i in 13:
		var band=length_piece(kit,.023,.023,.11+.009*i,.008,Color("7c5039"))
		band.rotation.z=.13
	swinger=Node3D.new()
	kit.add_child(swinger)
	length_piece(swinger,.046,.028,.45,.17,Color("e7b477"),true)
	length_piece(swinger,.043,.044,.507,.018,Color("9c683f"))
	axe=Node3D.new()
	kit.add_child(axe)
	for i in 5:
		var band=length_piece(axe,.033,.033,.398+i*.008,.007,Color("8b6241"))
		band.rotation.z=-.13
	var blade=MeshInstance3D.new()
	var mesh=PrismMesh.new()
	mesh.size=Vector3(.12,.15,.054)
	mesh.left_to_right=.66
	blade.mesh=mesh
	blade.rotation_degrees=Vector3(90,0,90)
	blade.position=Vector3(-.047,.469,0)
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("da8751")
	mat.roughness=.41
	mat.metallic=.38
	blade.material_override=mat
	blade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	axe.add_child(blade)

func in_zone():
	return absf(world.location.x)<14. and world.location.y< -28. and world.location.y> -64.

func input_event(event):
	if not event.is_pressed(): return false
	if event is InputEventKey:
		if event.echo: return false
		if not active:
			if in_zone() and event.keycode in [KEY_F,KEY_T]:
				challenge(event.keycode==KEY_T)
				return true
			return false
		match event.keycode:
			KEY_SPACE: strike()
			KEY_Q: parry()
			KEY_R: finish("retreat")
			_: return false
		return true
	if active and event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT: strike()
		elif event.button_index==MOUSE_BUTTON_RIGHT: parry()
		else: return false
		return true
	return false

func challenge(safe):
	if active or not in_zone(): return
	started.emit()
	active=true
	training=safe
	wounds=100
	resolve=100
	swing=0.
	guard=0.
	cooldown=0.
	opening=0.
	impact=0.
	last_time=0.
	attack=0
	timing=1.1
	winding_up=false
	fallback=0.
	rival=world.location+Vector2(0,-6.)
	for i in 11:
		if world.can_walk(rival,.45): break
		rival.y+=.36
	foe.position=world.at(rival)
	foe.show()
	kit.show()
	axe.visible=life.has("axe")
	swinger.visible=not axe.visible
	world.yaw=0.
	world.pitch=-.13
	world.update_eye(0.)
	life.s.glow=false
	life.s.push=false
	world.lantern.hide()
	brief("Wait for the guard signal",SAGE,.8)
	pose(0.)
	display()

func brief(line,color,duration=.55):
	last=line
	fx.modulate=color
	last_time=duration

func parry():
	if cooldown>0: return
	guard=.47 if life.has("shoes") else .39
	cooldown=.77
	brief("Guard up",SAGE,.29)

func faced():
	return (rival-world.location).normalized().dot(Vector2.UP.rotated(-world.yaw))>.57

func strike():
	if cooldown>0: return
	swing=.43
	cooldown=.58
	if rival.distance_to(world.location)>RANGE or not faced():
		brief("Missed",RUST)
		return
	if opening>0:
		var force=38 if life.has("axe") else 24
		resolve=maxi(0,resolve-force)
		tap.pitch_scale=.82
		tap.play()
		brief("Counter    −%d"%force,SAGE)
		fallback=.28
		if resolve==0: finish("win")
	else:
		tap.pitch_scale=1.35
		tap.play()
		brief("Shielded    /    Parry first",TINT)

func punish():
	var reach=world.location.distance_to(rival)
	if reach>RANGE:
		brief("Dodged",SAGE)
		opening=.72
	elif guard>0. and faced():
		tap.pitch_scale=1.16
		tap.play()
		guard=0.
		cooldown=0.
		opening=1.12
		brief("Parried   /   Strike!",SAGE)
	else:
		var damage=22 if life.s.get("duels",0)>0 else 34
		wounds=maxi(0,wounds-damage)
		tap.pitch_scale=.52
		tap.play()
		impact=.28
		brief("Hit   −%d"%damage,RUST)
		if wounds==0:
			finish("lost")
			return
	attack+=1
	timing=[1.46,1.12,1.33,1.7][attack%4]
	winding_up=false

func pose(_dt):
	var recoil=(sin(PI*swing/.43) if swing>0 else 0.)
	var defense=clampf(guard*13.,0.,1.)
	var drift=sin(world.step)*world.bob*.77
	kit.position=Vector3(.33-.29*recoil+.03*defense,-.43+.09*recoil+.22*defense+drift,-.49-.13*recoil)
	kit.rotation=Vector3(-.19-1.*recoil,-.52,.36+.77*recoil+.86*defense)
	var towards=(world.location-rival).normalized()
	var lean=clampf((.15-timing)*4.2,0.,1.) if winding_up else 0.
	var stagger=sin(fallback/.28*PI)*.4
	foe.position=world.at(rival+towards*(lean-stagger))
	foe.position.y+=.025*sin(world.time*13.)-.12*lean

func display():
	panel.show()
	player_bar.visible=active
	foe_bar.visible=active
	panel.size.y=98 if active else 78
	if not active:
		text.text="North trail     /     F   Challenge outlaw       T   Practice"
		text.modulate=TINT
		tips.text="Live combat can kill you. Practice is safe. Walk away to decline."
		return
	foe_bar.size.x=resolve*2.68
	player_bar.size.x=wounds*2.68
	tips.text="You  %d     /     LMB   Strike      RMB   Guard      R   Flee     /     Rival  %d"%[wounds,resolve]
	fx.text=last if last_time>0 else ""
	text.modulate=TINT
	if not faced():
		var side=Vector2.UP.rotated(-world.yaw).cross(rival-world.location)
		text.text="Turn right   →" if side>0 else "←   Turn left"
	elif opening>0:
		text.text="STRIKE NOW    /    %.1fs"%opening
		text.modulate=SAGE
	elif winding_up and timing<=.39:
		text.text="GUARD NOW    /    Right click"
		text.modulate=RUST
	elif winding_up: text.text="Incoming swing    /    %.1fs"%timing
	else:
		var mode="Practice" if training else "Live duel"
		var tool="Copper axe" if life.has("axe") else "Oak staff"
		text.text=mode+"   /   "+tool+"   /   Wait for the swing"

func step(dt):
	if not active:
		panel.visible=in_zone()
		if panel.visible: display()
		return
	if world.location.y> -26. or world.location.distance_to(rival)>14.:
		finish("retreat")
		return
	dt=minf(dt,.066)
	guard=maxf(0.,guard-dt)
	swing=maxf(0.,swing-dt)
	cooldown=maxf(0.,cooldown-dt)
	impact=maxf(0.,impact-dt)
	fallback=maxf(0.,fallback-dt)
	last_time=maxf(0.,last_time-dt)
	red.color.a=impact*.74
	var gap=world.location.distance_to(rival)
	var heading=(world.location-rival).normalized()
	if gap<1.6: rival=world.location-heading*1.6 if gap>.01 else world.location+Vector2.UP*1.6
	if opening>0.:
		opening=maxf(0.,opening-dt)
	elif gap>2.15 and not winding_up:
		var next=rival+heading*dt*3.55
		if world.can_walk(next,.1):
			rival=next
		else:
			var side=heading.orthogonal()
			for dir in [1.,-1.]:
				next=rival+side*dir*dt*3.55
				if world.can_walk(next,.1):
					rival=next
					break
	else:
		winding_up=true
		timing=maxf(0.,timing-dt)
		if timing<=0.: punish()
	if active:
		pose(dt)
		display()

func finish(reason):
	active=false
	panel.hide()
	fx.text=""
	red.color.a=0.
	kit.hide()
	foe.hide()
	if reason=="retreat":
		notice.emit("Left the duel. The north trail is still open.")
	elif training:
		notice.emit("Practice won. F for a live challenge." if reason=="win" else "Practice over. Guard just before the blow.")
	elif reason=="win":
		life.s.duels=life.s.get("duels",0)+1
		life.change({"grain":7})
		life.bond("elder")
		var reward="Outlaw defeated. +7 barley"
		if life.s.duels==1: reward+=" and a hide guard for future duels."
		notice.emit(life.note(reward))
	else:
		died.emit()
