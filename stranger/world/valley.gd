extends Node3D
# The riverbank and slopes outside the village use the same analytic surface as navigation.
const BARK=preload("nature/bark_willow_Diffuse.jpg")
const SOIL=preload("nature/brown_mud_dry_Diffuse.jpg")
const TURF=preload("nature/grass_ground_Diffuse.jpg")
const ROCK=preload("nature/rock_ground_Diffuse.jpg")
const HORIZON=preload("nature/sky.png")
const OAK=preload("nature/oak.png")
const GRASS=preload("nature/grass.png")

var obstacles=[]
var rng=RandomNumberGenerator.new()
var sky:ShaderMaterial
var water:ShaderMaterial

func height(x:float,z:float)->float:
	var town=smoothstep(0.,15.,maxf(maxf(-29.-x,x-26.),maxf(z-26.,-28.-z)))
	var yard=smoothstep(8.,17.,Vector2(x+17.,z-34.).length())
	var rough=sin(z*.125+x*.144)*.48+sin(z*.197-x*.05)*.45+cos(x*.172)*.46
	var south=6.5*smoothstep(26.,73.,z)
	var west=5.8*smoothstep(25.,86.,-x)
	var north=3.*smoothstep(35.,78.,-z)
	var far_hills=smoothstep(84.,158.,maxf(absf(x),absf(z)))*(9.+rough*6.)
	var hill=(rough+south+west+north+far_hills)*town*yard
	var bank=34.+.76*sin(z*.22)
	var other=54.+5.*sin(z*.05)
	var outside=maxf(bank-x,x-other)
	var bottom=lerpf(-1.45,0.,smoothstep(-1.45,5.,outside))
	var level=bottom+hill*smoothstep(1.,16.,outside)
	if x>26. and x<40. and absf(z)<11:
		var dock=maxf(0.,x-29.5)*-.29
		level=lerpf(maxf(-1.45,dock),level,smoothstep(6.,11.,absf(z)))
	var estate=maxf(absf(x+51.)-14.,absf(z+10.)-15.)
	return lerpf(3.,level,smoothstep(0.,9.,estate))

func build():
	rng.seed=241037
	sky=_shader(preload("nature/sky.gdshader"),{"vista":HORIZON})
	var dome=SphereMesh.new()
	dome.radius=390.
	dome.height=780.
	dome.radial_segments=64
	dome.rings=34
	var horizon=_show(dome,sky)
	horizon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	horizon.ignore_occlusion_culling=true
	water=_shader(preload("nature/water.gdshader"),{"ripples":ROCK,"sky":HORIZON})
	var river=PlaneMesh.new()
	river.size=Vector2(37.,382.)
	var surface=_show(river,water)
	surface.position=Vector3(46.,-.86,0.)
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_floor()
	_wood()
	_grasses()
	_stones()
	_poppies()

func daylight(sun:float):
	if sky: sky.set_shader_parameter("day",sun)
	if water: water.set_shader_parameter("day",sun)

func _shader(code,params)->ShaderMaterial:
	var material=ShaderMaterial.new()
	material.shader=code
	for key in params: material.set_shader_parameter(key,params[key])
	return material

func _show(mesh,material)->MeshInstance3D:
	var node=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=material
	add_child(node)
	return node

func _scatter(mesh,material,poses:Array,shadows=true,colors=[]):
	if poses.is_empty(): return
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_colors=not colors.is_empty()
	batch.mesh=mesh
	batch.instance_count=poses.size()
	for i in poses.size():
		batch.set_instance_transform(i,poses[i])
		if batch.use_colors: batch.set_instance_color(i,colors[i])
	var trees=MultiMeshInstance3D.new()
	trees.multimesh=batch
	trees.material_override=material
	if not shadows: trees.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trees)
	return trees

func _path(x:float,z:float)->float:
	var d=maxf(absf(x+.45*sin(.29*z))-(1.68 if z>26 else 2.35),-34.-z)
	d=minf(d,maxf(absf(z)-2.2,absf(x)-26.))
	d=minf(d,maxf(absf(z-1.)-17.,absf(x)-8.))
	d=minf(d,maxf(absf(z-34.)-1.45,absf(x+7.)-7.))
	d=minf(d,Vector2(x+17.,z-34.).length()-6.)
	return d

func _floor():
	# Use one metre triangles near the settlement with a coarser apron beyond play bounds.
	var xz=[]
	for x in range(-190,-90,5): xz.append(float(x))
	for x in range(-90,90): xz.append(float(x))
	for x in range(90,191,5): xz.append(float(x))
	var n=xz.size()
	var xyz=PackedVector3Array()
	var normal=PackedVector3Array()
	var uv=PackedVector2Array()
	var color=PackedColorArray()
	var idx=PackedInt32Array()
	for j in n:
		var z:float=xz[j]
		for i in n:
			var x:float=xz[i]
			xyz.append(Vector3(x,height(x,z),z))
			uv.append(Vector2(x,z))
			var v=sin(x*.78+sin(z*.5))+cos(x*.45-z*.82)
			var l=sin(x*.27+z*.06)+sin(z*.51)
			var path=_path(x,z)
			var wear=1.-smoothstep(-.7,1.1,path+v*.34)
			var town=smoothstep(0.,5.,minf(27.-absf(x),24.-absf(z)))
			var fade=clampf(.12+.12*v+.16*l+town*.4,0.,1.)
			var shore=smoothstep(26.,34.,x+l)*(1.-smoothstep(55.,67.,x))
			color.append(Color(maxf(fade,wear),.61+.1*v+.1*l,shore))
			if i>0 and j>0:
				var k=j*n+i
				idx.append_array(PackedInt32Array([k-n-1,k-n,k,k,k-1,k-n-1]))
	for j in n:
		for i in n:
			var k=j*n+i
			var east=xyz[k+1 if i<n-1 else k]-xyz[k-1 if i>0 else k]
			var south=xyz[k+n if j<n-1 else k]-xyz[k-n if j>0 else k]
			normal.append(south.cross(east).normalized())
	var arr=[]
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX]=xyz
	arr[Mesh.ARRAY_NORMAL]=normal
	arr[Mesh.ARRAY_TEX_UV]=uv
	arr[Mesh.ARRAY_COLOR]=color
	arr[Mesh.ARRAY_INDEX]=idx
	var earth=ArrayMesh.new()
	earth.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var surface=_show(earth,_shader(preload("nature/earth.gdshader"),{"meadow":TURF,"soil":SOIL,"rock":ROCK}))
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _r(lo,hi)->float:
	return rng.randf_range(lo,hi)

func _branch(st:SurfaceTool,a:Vector3,b:Vector3,r0:float,r1:float,sides:int,base:float):
	var y=(b-a).normalized()
	var x=y.cross(Vector3.FORWARD if absf(y.z)<.9 else Vector3.RIGHT).normalized()
	var z=x.cross(y)
	for i in sides:
		for k in [0,2,1,1,2,3]:
			var t=float(i+k%2)/sides
			var angle=t*TAU
			var n=x*cos(angle)+z*sin(angle)
			st.set_normal(n)
			st.set_uv(Vector2(t*(1. if r0>.14 else .5),base+(a.distance_to(b)*.55 if k>1 else 0.)))
			st.add_vertex((b+n*r1) if k>1 else (a+n*r0))

func _card(st:SurfaceTool,p:Vector3,y:Vector3,x:Vector3,slope:Vector3):
	for i in [0,1,2,2,1,3]:
		var side=float(i%2)
		var t=1. if i>=2 else 0.
		st.set_normal(slope)
		st.set_uv(Vector2(side,1.-t))
		st.add_vertex(p+x*(side-.5)+y*t)

func _oak(sparse:bool)->Array:
	var wood=SurfaceTool.new()
	var canopy=SurfaceTool.new()
	wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	canopy.begin(Mesh.PRIMITIVE_TRIANGLES)
	var foot=Vector3.DOWN*.44
	var mid=Vector3(_r(-.23,.23),.68,_r(-.18,.18))
	var top=Vector3(_r(-.45,.45),_r(2.4,3.9),_r(-.4,.4))
	var sides=7 if sparse else 11
	_branch(wood,foot,mid,.69,.39,sides,0.)
	_branch(wood,mid,top,.39,.31,sides,.6)
	if not sparse:
		for i in 7:
			var v=Vector3(cos(i*2.4),-.54,sin(i*2.4))
			_branch(wood,mid*.84,v*_r(1.,1.94),.25,.04,6,0.)
	for i in (6 if sparse else 10):
		var yaw=2.399*i
		var v=Vector3(cos(yaw),0,sin(yaw))
		var rise=_r(1.7,3.5) if i>=4 else _r(.5,1.3)
		var split=top+v*_r(.9,2.1)+Vector3.UP*rise
		_branch(wood,top,split,.23,.12,6,.4)
		for j in (2 if sparse else 4):
			var axis=v.rotated(Vector3.UP,_r(-1.05,1.05))
			var tip=split+axis*_r(.86,2.3)+Vector3.UP*_r(.36,2.3)
			_branch(wood,split,tip,.1,.018,4,.3)
			var off=(tip-top).normalized()
			for k in (4 if sparse else 7):
				var a=axis.rotated(Vector3.UP,2.39*k)
				var span=_r(2.1,2.84) if sparse else _r(1.42,2.22)
				var start=tip.lerp(split,_r(.02,.42))
				var dir=(a+Vector3.UP*_r(-.43,2.15)).normalized()
				_card(canopy,start,dir*span,Vector3(-a.z,0,a.x)*span*1.42,(off+Vector3.UP*.69).normalized())
	return [wood.commit(),canopy.commit()]

func _wood():
	var bark=StandardMaterial3D.new()
	bark.albedo_texture=BARK
	bark.cull_mode=BaseMaterial3D.CULL_DISABLED
	bark.roughness=.94
	bark.albedo_color=Color(1.18,1.19,1.18)
	var leaves=_shader(preload("nature/foliage.gdshader"),{"plant":OAK,"breeze":.042})
	var positions=[[Vector2(-3.8,59.5),Vector2(-7.,-16.)],[Vector2(5.8,58.),Vector2(21.,24.)],[Vector2(-23.,20.),Vector2(17.,-24.)],[]]
	for i in 495:
		var p=Vector2(_r(-145.,144.),_r(-149.,146.))
		if absf(p.x+51.)<18. and absf(p.y+10.)<18.: continue
		if p.x>26 and p.x<62: continue
		if absf(p.x)<29 and absf(p.y)<27: continue
		if p.distance_to(Vector2(-17,34))<9.4: continue
		if p.y>25. and absf(p.x)<7.: continue
		if _path(p.x,p.y)<1.:continue
		var lod=p.x>32 or p.x< -75 or absf(p.y)>80
		if not lod and p.x> -31 and rng.randf()<.49: continue
		positions[3 if lod else rng.randi_range(0,2)].append(p)
	for i in 4:
		var meshes=_oak(i==3)
		var places=[]
		var tints=[]
		for p in positions[i]:
			var s=_r(.55,1.46) if i<3 else _r(.87,1.81)
			if p.x==-3.8: s=1.52
			var v=Vector3(p.x,height(p.x,p.y),p.y)
			places.append(Transform3D(Basis(Vector3.UP,_r(0,TAU)).scaled(Vector3(s,s*_r(.87,1.19),s)),v))
			tints.append(Color(_r(.71,.94),_r(.68,.85),_r(.91,1.24)))
			if i<3: obstacles.append(Vector3(p.x,p.y,.57*s))
		_scatter(meshes[0],bark,places,i!=3)
		_scatter(meshes[1],leaves,places,i!=3,tints)

func _grasses():
	var grass=_shader(preload("nature/foliage.gdshader"),{"plant":GRASS,"cutoff":.29,"breeze":.068,"grass":1.})
	var clump=SurfaceTool.new()
	clump.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var v=Vector3(cos(i*2.09),0.,sin(i*2.09))
		_card(clump,Vector3.DOWN*.123+v*.28,Vector3.UP*.61+v*.14,v.cross(Vector3.UP)*.72,Vector3.UP)
	var mesh=clump.commit()
	for r in range(-5,5):
		for c in range(-5,5):
			var places=[]
			var tints=[]
			for n in 616:
				var x=_r(0.,20.)+20.*c
				var z=_r(0.,20.)+20.*r
				if x>33. and x<61.: continue
				if absf(x+51.)<14. and absf(z+10.)<15.: continue
				if x>4. and x<19. and z>18. and z<26.:continue
				if x>25. and absf(z)<6.:continue
				var town=absf(x)<26 and absf(z)<25
				if town and rng.randf()<.72: continue
				var distance=_path(x,z)
				if distance<.32: continue
				var size=_r(.72,1.28)*(.81+.15*sin(z*.31)+.17*sin(x*.84+z*.25))
				if town or distance<1.6: size*=.44
				places.append(Transform3D(Basis(Vector3.UP,_r(0.,TAU)).scaled(Vector3(.47+size*.57,size,.47+size*.57)),Vector3(x,height(x,z),z)))
				tints.append(Color(_r(.53,.83),_r(.67,.88),.81))
			if places:
				var cluster=_scatter(mesh,grass,places,false,tints)
				cluster.visibility_range_end=59.

func _stones():
	var stone=SphereMesh.new()
	stone.radial_segments=7
	stone.rings=3
	stone.height=1.55
	stone.radius=1.
	var material=StandardMaterial3D.new()
	material.albedo_texture=ROCK
	material.roughness=1.
	var placements=[]
	for i in 860:
		var x=_r(-71,32) if i>218 else _r(30.,35.)
		var z=_r(-82,76)
		if x>25. and absf(z)<6.: continue
		if _path(x,z)<.1:continue
		if absf(x)<27 and absf(z)<26:continue
		if absf(x+51)<15 and absf(z+10)<15: continue
		var s=_r(.06,.30) if i>218 else _r(.14,.93)
		var here=Vector3(x,height(x,z)-.23*s,z)
		placements.append(Transform3D(Basis(Vector3.UP,_r(0.,TAU)).scaled(Vector3(s,s*_r(.64,1.44),s*_r(.8,1.38))),here))
	_scatter(stone,material,placements)

# Small runs of field poppies where the hillside meets the worn track.
func _poppies():
	var flowers=SurfaceTool.new()
	flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var p=Vector3(_r(-.19,.19),-.03,_r(-.19,.19))
		var head=p+Vector3(_r(-.14,.14),_r(.38,.71),_r(-.14,.14))
		flowers.set_color(Color("526526"))
		_branch(flowers,p,head,.004,.002,3,0.)
		var axis=Vector3(_r(-.64,.64),1.,_r(-.63,.63)).normalized()
		var x=axis.cross(Vector3.RIGHT).normalized()
		var y=x.cross(axis).normalized()
		for j in 5:
			var a=float(j)*TAU/5.
			var petal=x*cos(a)+y*sin(a)
			var root=head+petal*.017+axis*.004
			var tint=Color("e94223") if j%2==0 else Color("bf3319")
			for k in [0,1,2,2,3,0]:
				var side=1. if k>=2 else -1.
				var tip=k in [1,2]
				var far=petal*.028+axis*.026 if tip else Vector3.ZERO
				flowers.set_normal(axis)
				flowers.set_color(tint if tip else Color("581d10"))
				flowers.add_vertex(root+far+petal.cross(axis)*(.022 if tip else .016)*side)
		flowers.set_color(Color("2f2a14"))
		_branch(flowers,head,head+axis*.014,.014,.009,4,0.)
	var mat=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.vertex_color_is_srgb=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	var petals=flowers.commit()
	var poses=[]
	for cluster in 46:
		var center=Vector2(_r(2.8,7.)*(1 if cluster%2 else -1),_r(25.5,68.)) if cluster<16 else Vector2(_r(-64,24),_r(-68,60))
		for tuft in 10:
			var p=center+Vector2(_r(-2.,2.),_r(-2.,2.))
			if _path(p.x,p.y)<.7 or (absf(p.x)<27 and absf(p.y)<25): continue
			poses.append(Transform3D(Basis(Vector3.UP,_r(0.,TAU)).scaled(Vector3.ONE*_r(.64,1.08)),Vector3(p.x,height(p.x,p.y),p.y)))
	_scatter(petals,mat,poses,false)
