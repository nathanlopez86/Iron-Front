extends Node3D

const F=preload("forge.gd")
const Art=preload("art.gd")
const SCAR=preload("scar.gdshader")
const MAX_MARKS=52
const MAX_BURSTS=24
const MAX_BODIES=14
var art
var gore=true
var marks=[]
var bursts=[]
var bodies=[]
var clouds=[]
var flashes=[]
var flights=[]
var rng=RandomNumberGenerator.new()
var age=0.0
var serial=0
var red=Color("9f0a13")
var soot=Color("211e20")
var sparks=Color("ff9733")
var material_cache={}

func setup(factory,enabled):
	art=factory
	gore=enabled
	rng.randomize()

func matte(tint):
	if not material_cache.has(tint):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=tint
		mat.roughness=0.28 if tint==red else 0.76
		if tint==sparks:
			mat.emission_enabled=true
			mat.emission=Color(2.6,0.54,0.06)
		material_cache[tint]=mat
	return material_cache[tint]

func mark(pos,size,bloody,axis=Vector3.ZERO):
	if bloody and not gore:
		return
	serial+=1
	var stamp=MeshInstance3D.new()
	var plane=PlaneMesh.new()
	plane.size=Vector2(size,size*(0.6 if axis.length()>0.1 else 0.92))
	stamp.mesh=plane
	stamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ink=ShaderMaterial.new()
	ink.shader=SCAR
	ink.set_shader_parameter("blood",bloody)
	ink.set_shader_parameter("seed_value",rng.randf_range(0,500))
	ink.set_shader_parameter("heat",0.0 if bloody else 1.0)
	ink.set_shader_parameter("spread",0.35 if bloody else 1.0)
	stamp.material_override=ink
	stamp.position=Vector3(pos.x,0.021+(serial%53)*0.00087,pos.z)
	stamp.rotation.y=-atan2(axis.z,axis.x) if axis.length()>0.1 else rng.randf_range(-PI,PI)
	add_child(stamp)
	marks.append([stamp,age,bloody])
	if marks.size()>MAX_MARKS:
		marks.pop_front()[0].queue_free()

func puff(pos,size,tint,duration):
	var cloud=Sprite3D.new()
	cloud.position=pos
	cloud.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	cloud.texture=Art.SMOKE
	cloud.pixel_size=size/512.0
	var mat=ShaderMaterial.new()
	mat.shader=preload("smoke.gdshader")
	mat.set_shader_parameter("cloud",Art.SMOKE)
	mat.set_shader_parameter("shade",tint)
	mat.set_shader_parameter("opacity",0.8)
	cloud.material_override=mat
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud)
	clouds.append([cloud,age,duration,pos,rng.randf_range(-0.45,0.45)])
	if clouds.size()>32:
		clouds.pop_front()[0].queue_free()

func blast(pos,size):
	mark(pos,size*2.25,false)
	for j in 4:
		var offset=Vector3(sin(j*2.4),0.6,cos(j*2.4))*size*0.32
		puff(pos+offset,size*1.6,soot,2.4+j*0.26)
		art.plume(self,pos+offset,Color("ff7925"),size*1.55,Art.FLASH,0.35+j*0.06)
	var lamp=OmniLight3D.new()
	lamp.light_color=Color("ff8431")
	lamp.omni_range=size*2.7
	lamp.position=pos+Vector3.UP*1.55
	add_child(lamp)
	var wave=art.part(self,pos+Vector3.UP*0.13,Vector3.ONE*0.1,Art.GOLD,3)
	wave.mesh.inner_radius=0.91
	flashes.append([lamp,wave,age,size])
	if flashes.size()>5:
		var first=flashes.pop_front()
		first[0].queue_free()
		first[1].queue_free()
	burst(pos+Vector3.UP*0.7,Vector3.ZERO,sparks,48,8.5,0.048)
	burst(pos+Vector3.UP*0.2,Vector3.ZERO,soot,20,5,0.17)

func burst(origin,axis,tint,count,speed,width):
	var n=MultiMeshInstance3D.new()
	var multi=MultiMesh.new()
	multi.transform_format=MultiMesh.TRANSFORM_3D
	multi.use_colors=true
	var pellet=BoxMesh.new()
	pellet.material=matte(tint)
	multi.mesh=pellet
	multi.instance_count=count
	n.multimesh=multi
	n.position=origin
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	var velocities=[]
	for i in count:
		var theta=rng.randf_range(0,TAU)
		var v=Vector3(cos(theta),rng.randf_range(0.14,1.47),sin(theta))
		velocities.append((v*0.67+axis)*rng.randf_range(0.38,1.1)*speed)
		multi.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*width),Vector3.ZERO))
	bursts.append([n,age,velocities,width])
	if bursts.size()>MAX_BURSTS:
		bursts.pop_front()[0].queue_free()

func hit(u,direction,heavy):
	var pos=u.node.position
	if F.living(u.row) and gore:
		burst(pos+Vector3.UP*0.95,direction,red,24 if heavy else 10,5.4,0.073 if heavy else 0.046)
		mark(pos+direction*rng.randf_range(0.4,1.55),rng.randf_range(1.8,3.2) if heavy else 1.36,true,direction)
		if heavy:
			puff(pos+Vector3.UP,1.7,red,0.46)
	else:
		burst(pos+Vector3.UP,direction,sparks,12 if heavy else 6,4.8,0.034)
		if heavy:
			puff(pos+Vector3.UP,1.45,soot,0.84)

var next_leak={}

func wounded(u,travel):
	if age<next_leak.get(u.node,0.0):
		return
	var pos=u.node.position
	if F.living(u.row):
		if not gore or travel.length_squared()<0.000001:
			return
		mark(pos,0.94,true,-travel.normalized())
	else:
		puff(pos+Vector3.UP*1.2,1.65,soot,1.4)
		burst(pos+Vector3.UP,Vector3.ZERO,sparks,5,2.4,0.032)
	next_leak[u.node]=age+rng.randf_range(0.43,0.72)

func remains(u,pos):
	var bloody=F.living(u.row) and gore
	var group=Node3D.new()
	add_child(group)
	bodies.append(group)
	if bodies.size()>MAX_BODIES:
		bodies.pop_front().queue_free()
	if bloody:
		mark(pos,5,true)
		burst(pos+Vector3.UP,Vector3.ZERO,red,68,7.4,0.094)
		for i in 5:
			var a=i*TAU/5
			var axis=Vector3(cos(a),0,sin(a))
			mark(pos+axis*rng.randf_range(1.2,2.25),rng.randf_range(2.0,3.65),true,axis)
		puff(pos+Vector3.UP,3.3,red,0.74)
	else:
		blast(pos,1.8)
	var core=u.body.hull.get_child(0).duplicate()
	group.add_child(core)
	core.global_transform=u.body.hull.get_child(0).global_transform
	core.scale*=0.74
	for part in core.find_children("*","MeshInstance3D",true,false):
		part.material_override=matte(Color("4b1517") if bloody else Color("343032"))
	throw_piece(core,Vector3(rng.randf_range(-1,1),2.3,rng.randf_range(-1,1)),0.32)
	if bloody or not F.living(u.row):
		for leg in u.body.legs.slice(0,2):
			var limb=leg[2].duplicate()
			group.add_child(limb)
			limb.global_transform=leg[2].global_transform
			throw_piece(limb,Vector3(rng.randf_range(-3,3),3,rng.randf_range(-3,3)),0.15)
	for i in 8:
		var axis=Vector3(sin(i*2.4),0,cos(i*2.4))
		var fragment=art.part(group,pos+Vector3.UP,Vector3(rng.randf_range(0.14,0.3),rng.randf_range(0.39,0.97),0.21),Art.STEEL,5 if bloody else 4)
		fragment.material_override=matte([red,Color("64171c"),Color("a29274")][i%3] if bloody else [soot,u.body.paint,Art.STEEL][i%3])
		throw_piece(fragment,axis*rng.randf_range(1.3,5.5)+Vector3.UP*rng.randf_range(1.5,5.1),0.11)

func throw_piece(mesh,velocity,floor_height):
	flights.append([mesh,velocity,Vector3(rng.randf_range(-6,6),rng.randf_range(-7,7),rng.randf_range(3,9)),floor_height,0])

func demolish(tower):
	var pos=tower.position
	for part in tower.get_children():
		if part.mesh is PlaneMesh:
			continue
		part.reparent(self)
		part.material_override=matte(soot)
		var offset=part.position-pos
		part.scale*=0.64
		throw_piece(part,Vector3(offset.x,1.65,offset.z)*rng.randf_range(0.6,1.8),0.07)
	tower.queue_free()
	blast(pos,2.4)

func step(dt):
	age+=dt
	for record in marks:
		var t=age-record[1]
		if record[2] and t<1.6:
			record[0].material_override.set_shader_parameter("spread",minf(1,0.35+t*0.55))
		elif not record[2] and t<8:
			record[0].material_override.set_shader_parameter("heat",maxf(0,1-t/7))
	for entry in flashes.duplicate():
		var f=(age-entry[2])/0.39
		if f>=1:
			entry[0].queue_free()
			entry[1].queue_free()
			flashes.erase(entry)
			continue
		entry[0].light_energy=6.0*pow(1-f,3)
		entry[1].scale=Vector3.ONE*entry[3]*(0.1+1.12*sqrt(f))
		entry[1].transparency=f
	for entry in clouds.duplicate():
		var t=(age-entry[1])/entry[2]
		var n=entry[0]
		if t>=1:
			n.queue_free()
			clouds.erase(entry)
			continue
		n.position=entry[3]+Vector3(entry[4],1.25,-0.25)*t
		n.scale=Vector3.ONE*(0.5+1.45*t)
		n.material_override.set_shader_parameter("opacity",0.86*(1-t))
	for entry in bursts.duplicate():
		var n=entry[0]
		var t=age-entry[1]
		if t>=1.35:
			n.queue_free()
			bursts.erase(entry)
			continue
		var live=0
		for v in entry[2]:
			var p=v*t+Vector3.DOWN*9*t*t
			if p.y+n.position.y<0:
				continue
			var dir=v+Vector3.DOWN*18*t
			var width=entry[3]*(1-t*0.44)
			var basis=Basis(Quaternion(Vector3.UP,dir.normalized())).scaled_local(Vector3(width,width+dir.length()*0.029,width))
			n.multimesh.set_instance_transform(live,Transform3D(basis,p))
			live+=1
		n.multimesh.visible_instance_count=live
	for entry in flights.duplicate():
		var n=entry[0]
		if not is_instance_valid(n):
			flights.erase(entry)
			continue
		entry[1].y-=17*dt
		n.position+=entry[1]*dt
		n.rotation+=entry[2]*dt
		if n.position.y<=entry[3]:
			n.position.y=entry[3]
			if entry[4]==0:
				entry[4]=1
				entry[1]=entry[1].bounce(Vector3.UP)*0.28
				entry[2]*=0.44
			else:
				n.rotation.z=PI/2
				flights.erase(entry)
