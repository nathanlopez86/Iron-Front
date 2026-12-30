extends Node3D

const Life=preload("valley_life.gd")
const VEGETATION=preload("art/harvest.png")
const SPECIAL=["carpenter","leather","potter","elder","worker","trader","farmer"]
const PATCHES={
	"wood":[[-1.1,56],[2.0,48],[-3.5,39],[2.8,28],[-7,23],[-10,30],[-24,28],[-31,12],[-29,-12],[11,-29],[17,25],[21,13],[-14,-30],[-40,48],[5,-36]],
	"flax":[[1.7,52],[-2.8,47],[3,36],[-3,28],[2.9,21],[12,25],[-13,24],[-19,26],[22,5],[24,-25],[25,22],[-34,5],[-22,-30]],
	"clay":[[28,28],[29,23],[29,16],[28,10],[26,0],[28,-6],[29,-17],[28,-23],[22,32],[15,30],[-7,35],[-8,28],[-29,16]]}
var land=preload("world/valley.gd").new()
var town=preload("world/village.gd").new()
var crowd=preload("world/people.gd").new()
var eye=Camera3D.new()
var sun=DirectionalLight3D.new()
var env=Environment.new()
var lantern=OmniLight3D.new()
var fixed=[]
var solid=[]
var patches={}
var lights=[]
var poles=[]
const FOLK=["Sen","Nila","Sera","Haru","Tor","Ira","Alda","Miro","Jaro","Leda","Kira","Venn","Jor","Heda","Dala","Ern","Rann","Tela","Mara","Boro","Anu","Niva","Linn","Enor","Kos","Vara","Ara","Bran","Kor","Tala","Una","Marn","Atu","Sula","Hana","Odren","Rok","Nessa","Alva","Del","Aric","Mali","Dena"]
var walks=[]
var location=Vector2(0,62)
var yaw=0.
var pitch=-.101
var bob=0.
var step=0.
var stride=0.
var feet=0.
var mill
var estate_stage=-1
var manor
var mill_stage=-1
var lot_stage=-1
var time=0.
var last_light=-1.
var head=1.62
var balance=0.
var seen={}
var outside=false
var basic=false

func at(p):
	return Vector3(p.x,land.height(p.x,p.y),p.y)

func build():
	add_child(eye)
	eye.current=true
	eye.fov=68
	eye.far=850
	eye.near=.048
	eye.environment=env
	env.background_mode=Environment.BG_COLOR
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled=true
	env.fog_density=.0022
	env.fog_sky_affect=0.
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.04
	env.adjustment_enabled=true
	env.adjustment_saturation=1.1
	add_child(sun)
	sun.rotation_degrees=Vector3(-34,151,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=57
	sun.shadow_bias=.025
	sun.shadow_normal_bias=.67
	sun.shadow_blur=1.35
	add_child(land)
	land.build()
	add_child(town)
	town.build()
	add_child(crowd)
	eye.add_child(lantern)
	lantern.position=Vector3(.36,-.44,-.54)
	lantern.light_color=Color("ffb460")
	lantern.omni_range=10.
	lantern.light_energy=4.
	lantern.omni_attenuation=1.52
	lantern.visible=false
	for id in SPECIAL:
		crowd.place(id,at(Life.SITES[id]))
		fixed.append(Vector3(Life.SITES[id].x,Life.SITES[id].y,.33))
	for z in [-14.,-6.,2.,10.,18.,24.]:
		for x in [-2.4,2.4]: post(Vector2(x,z))
	for x in [-3.,-8.,-13.]: post(Vector2(x,31))
	solid=land.obstacles+town.obstacles+fixed
	var rng=RandomNumberGenerator.new()
	rng.seed=2500
	for i in 43:
		var p=Vector2.ZERO
		for trial in 80:
			p=Vector2(rng.randf_range(-25.,24.),rng.randf_range(-25.,20.))
			if absf(p.x)<2.8 or p.distance_to(Life.SITES.bench)<2.: continue
			if can_walk(p,.75) and walks.all(func(w): return w.p.distance_to(p)>2.): break
		var npc=crowd.place("local",at(p),i)
		walks.append({"node":npc,"p":p,"phase":rng.randf_range(0,TAU),"angle":rng.randf_range(0,TAU)})
	for k in PATCHES:
		for v in PATCHES[k]:
			patch(k,Vector2(v[0],v[1]))
	last_light=-1.
	feet=at(location).y
	update_eye(0.)

func patch(k,p):
	var i=Life.RAW.find(k)
	var bounds=[Rect2(8,296,548,382),Rect2(557,116,588,634),Rect2(1146,197,625,553)]
	var n=Sprite3D.new()
	add_child(n)
	n.texture=VEGETATION
	n.region_enabled=true
	n.region_rect=bounds[i]
	n.pixel_size=[.00255,.00132,.002][i]
	n.billboard=BaseMaterial3D.BILLBOARD_FIXED_Y
	n.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	n.alpha_scissor_threshold=.45
	n.position=at(p)+Vector3.UP*(n.pixel_size*bounds[i].size.y*.48)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	patches[k+str(patches.size())]={"id":k,"p":p,"node":n}

func post(p):
	var base=Node3D.new()
	add_child(base)
	base.position=at(p)
	for b in [[0,1.32,.12,2.64,"644731"],[.21,2.5,.72,.09,"6e4831"],[.45,2.27,.026,.44,"38302b"],[.45,2.01,.25,.07,"462f20"],[.45,2.16,.16,.26,"ffd985"],[.45,2.31,.27,.07,"462f20"]]:
		var part=MeshInstance3D.new()
		part.mesh=BoxMesh.new()
		part.mesh.size=Vector3(b[2],b[3],minf(b[2],.22))
		part.position=Vector3(b[0]*-signf(p.x),b[1],0)
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(b[4])
		if b[4]=="ffd985": mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		part.material_override=mat
		base.add_child(part)
	if p.x>0 or p.y==31:
		var l=OmniLight3D.new()
		base.add_child(l)
		l.position=Vector3(.45*-signf(p.x),2.,0)
		l.light_color=Color("ffb55c")
		l.omni_range=7.5
		lights.append(l)
	poles.append(base)

func sync(m):
	var stage=int(m.has("mill"))+int(m.has("works"))
	if mill_stage!=stage or lot_stage!=m.s.site or estate_stage!=m.s.estate:
		if estate_stage!=m.s.estate:
			if manor: manor.queue_free()
			manor=null
			estate_stage=m.s.estate
			if estate_stage:
				manor=preload("world/manor.gd").new()
				add_child(manor)
				manor.build(estate_stage)
				manor.daylight(m.light())
		if mill_stage!=stage:
			if mill: mill.queue_free()
			mill=null
			if stage:
				mill=preload("world/mill.gd").new()
				add_child(mill)
				mill.build(stage)
			mill_stage=stage
		town.workshop(m.s.site)
		lot_stage=m.s.site
		solid=land.obstacles+town.obstacles+fixed
		if mill: solid+=mill.obstacles
		if manor: solid+=manor.obstacles
		if not can_walk(location,.24): unstick()
	for pole in poles: pole.visible=m.has("lights") or pole.position.z==24 and pole.position.x>0
	lantern.visible=m.s.glow and m.has("lamp")
	lantern.omni_range=16. if m.s.wick else 10.
	for k in patches: patches[k].node.visible=m.s.picked.get(k,0)<=m.s.time
	light(m.light(),m)

func unstick():
	for i in 30:
		for j in 16:
			var p=location+Vector2.RIGHT.rotated(TAU*j/16.)*.25*i
			if can_walk(p,.4):
				location=p
				return
	location=Vector2(0,25)

func light(t,m):
	if absf(t-last_light)<.003: return
	last_light=t
	land.daylight(t)
	if manor: manor.daylight(t)
	crowd.daylight(t)
	for p in patches.values(): p.node.modulate=Color("566183").lerp(Color.WHITE,t)
	sun.light_energy=lerpf(.21,1.16,t)
	sun.light_color=Color("8faadd").lerp(Color("ffe0b1"),t)
	env.ambient_light_color=Color("6980b0").lerp(Color("cdd6e6"),t)
	env.ambient_light_energy=lerpf(.16,.53,t)
	env.fog_light_color=Color("1d283e").lerp(Color("dcc6a2"),t)
	for l in lights: l.light_energy=(1.-t)*2.4

func can_walk(p,r=.26):
	if p.x< -70 or p.x>31.3 or p.y< -80 or p.y>75: return false
	for b in solid:
		if b is Vector4:
			if absf(p.x-b.x)<b.z+r and absf(p.y-b.y)<b.w+r: return false
		elif absf(p.x-b.x)<b.z+r and p.distance_squared_to(Vector2(b.x,b.y))<(r+b.z)*(r+b.z): return false
	return true

func update_eye(dt):
	var h=at(location).y
	feet=lerpf(feet,h,1.-exp(-dt*20.)) if dt else h
	eye.position=Vector3(location.x,feet+head+sin(step)*bob,location.y)
	eye.rotation=Vector3(pitch,yaw,0)

func move(dt,m):
	var dir=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	var speed=6.45 if Input.is_key_pressed(KEY_SHIFT) else 3.65
	if m.has("shoes"): speed*=1.25
	if m.s.push and m.s.chassis=="light": speed*=1.15
	var delta=dir.rotated(-yaw)*speed*minf(dt,.07)
	var start=location
	if can_walk(location+Vector2(delta.x,0)): location.x+=delta.x
	if can_walk(location+Vector2(0,delta.y)): location.y+=delta.y
	outside=location.x< -69.6 or location.x>30.95 or location.y< -79.6 or location.y>74.6
	var dist=location.distance_to(start)
	step+=dist*(4.05 if speed<6. else 2.75)
	bob=move_toward(bob,.022 if dist>0 else 0.,dt*.12)
	update_eye(dt)
	stride+=dist
	time+=dt
	lantern.light_energy=4.+.13*sin(18*time)+.07*cos(23*time)
	for i in walks.size():
		var w=walks[i]
		var t=time*.43+w.phase
		if sin(t)<.35: continue
		var next=w.p+Vector2.from_angle(w.angle)*dt*.67
		if can_walk(next,.57) and absf(next.x)<27 and absf(next.y)<25 and absf(next.x)>2.7:
			w.p=next
			w.node.position=at(next)+Vector3.UP*.015*absf(sin(6.*time+w.phase))
		else: w.angle+=2.2
	if stride>(1.47 if speed<6 else 2.18):
		stride=0.
		return true
	return false

func poi(key):
	if key in Life.SITES: return Life.SITES[key]
	if key in patches: return patches[key].p
	return location

func aim(k):
	if k in Life.RAW:
		var best=""
		var low=INF
		for id in patches:
			var a=patches[id]
			if a.id!=k or not a.node.visible: continue
			if a.p.distance_squared_to(location)<low:
				low=a.p.distance_squared_to(location)
				best=id
		return best
	return k

func focus(prefer=""):
	var best=""
	var low=INF
	for k in Life.SITES.keys()+patches.keys():
		if k=="hall" and not manor: continue
		if k in patches and not patches[k].node.visible: continue
		var d=poi(k)-location
		if d.length()> (2.85 if k in patches else 3.35): continue
		var align=d.normalized().dot(Vector2.UP.rotated(-yaw))
		if align<.4 and d.length()>1.4: continue
		var cost=d.length()+(1.-align)*3.4-(.22 if prefer==k else 0.)
		if cost<low:
			low=cost
			best=k
	if not best:
		for i in walks.size():
			var d=walks[i].p-location
			if d.length()>2.35 or d.length()<.45: continue
			var facing=Vector2.UP.rotated(-yaw).dot(d.normalized())
			if facing>.86 and d.length()<low:
				best="local"+str(i)
				low=d.length()
	return best
