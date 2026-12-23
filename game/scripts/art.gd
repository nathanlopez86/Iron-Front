extends RefCounted
const F = preload("forge.gd")
const ICE = Color("78c4c3")
const FIRE = Color("d84b33")
const STEEL = Color("354655")
const DARK = Color("14202c")
const BONE = Color("bcb09a")
const GOLD = Color("d9a454")
var materials={}
var meshes={}
const KIT=[preload("../assets/plate.glb"),preload("../assets/fang.glb"),preload("../assets/metalStructure.glb"),preload("../assets/portal.glb"),preload("../assets/pipeStraightLiner.glb"),preload("../assets/rocksOre.glb")]
const ROCK=preload("../assets/moon.gltf")
const FLASH=preload("../assets/flare_01.png")
const SMOKE=preload("../assets/smoke_04.png")
const SPARK=preload("../assets/spark_03.png")

func texture(mat,ground=false):
	mat.albedo_texture=preload("../assets/rocky_terrain_02Diffuse.jpg") if ground else preload("../assets/metal_plateDiffuse.jpg")
	mat.normal_enabled=true
	mat.normal_texture=preload("../assets/rocky_terrain_02nor_gl.jpg") if ground else preload("../assets/metal_platenor_gl.jpg")
	mat.uv1_triplanar=true
	mat.uv1_world_triplanar=ground
	mat.uv1_scale=Vector3.ONE*(0.12 if ground else 0.6)
	mat.normal_scale=0.72

func plume(parent,pos,color,size,tex,life):
	var sprite=Sprite3D.new()
	sprite.texture=tex
	var additive=StandardMaterial3D.new()
	additive.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	additive.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	additive.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	additive.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	additive.vertex_color_use_as_albedo=true
	additive.albedo_texture=tex
	sprite.material_override=additive
	sprite.position=pos
	sprite.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	sprite.modulate=color
	sprite.pixel_size=size/tex.get_width()
	parent.add_child(sprite)
	var t=sprite.create_tween()
	t.tween_property(sprite,"scale",Vector3.ONE*1.8,life)
	t.parallel().tween_property(sprite,"modulate:a",0.0,life)
	if tex==SMOKE:
		t.parallel().tween_property(sprite,"position",pos+Vector3.UP*1.1,life)
	t.tween_callback(sprite.queue_free)


func part(parent,p,size,color,kind=0):
	var n=MeshInstance3D.new()
	var m
	if kind>=4:
		if not meshes.has(kind):
			var scene=KIT[kind-4].instantiate()
			meshes[kind]=scene.find_children("*","MeshInstance3D",true,false)[0].mesh
			scene.free()
		m=meshes[kind]
	elif kind==0:
		m=BoxMesh.new()
	elif kind==3:
		m=TorusMesh.new()
		m.inner_radius=0.96
		m.outer_radius=1.0
		m.rings=48
		m.ring_segments=6
	else:
		m=CylinderMesh.new()
		m.radial_segments=6 if kind==2 else 24
		m.top_radius=0.04 if kind==2 else 0.5
		m.height=1
	if not materials.has(color):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=color
		mat.roughness=0.44
		mat.metallic=0.32
		if color in [ICE,FIRE,GOLD]:
			mat.emission_enabled=true
			mat.emission=color*0.28
		elif color!=DARK:
			mat=ShaderMaterial.new()
			mat.shader=preload("patina.gdshader")
			mat.set_shader_parameter("finish",color)
			mat.set_shader_parameter("wear",preload("../assets/metal_plateDiffuse.jpg"))
			mat.set_shader_parameter("relief",preload("../assets/metal_platenor_gl.jpg"))
		materials[color]=mat
	n.material_override=materials[color]
	n.mesh=m
	n.position=p
	n.scale=size
	parent.add_child(n)
	return n

func field(parent,rocks=preload("arena.gd").ROCKS):
	part(parent,Vector3(0,-0.34,0),Vector3(38,0.6,24),DARK)
	var ground=part(parent,Vector3(0,-0.06,0),Vector3(39,0.12,24),STEEL)
	var terrain=StandardMaterial3D.new()
	texture(terrain,true)
	terrain.albedo_color=Color("41516a")
	ground.material_override=terrain
	var rock_mat=StandardMaterial3D.new()
	rock_mat.albedo_color=Color("393e49")
	rock_mat.albedo_texture=preload("../assets/textures/moon_rock_03_diff_1k.jpg")
	rock_mat.normal_enabled=true
	rock_mat.normal_texture=preload("../assets/textures/moon_rock_03_nor_gl_1k.jpg")
	for i in 26:
		var stone=ROCK.instantiate()
		parent.add_child(stone)
		stone.find_children("*","MeshInstance3D",true,false)[0].material_override=rock_mat
		stone.position=Vector3((i%13-6)*3.3,-0.44,(-12 if i<13 else 12)+sin(i)*0.43)
		stone.scale=Vector3.ONE*(37+cos(i*8)*11)
		stone.rotation.y=i*2.3
	for s in [-1,1]:
		for j in range(-9,10):
			part(parent,Vector3(j*2,0.014,s*10.81),Vector3(1.83,0.03,0.055),STEEL)
		for j in range(-5,6):
			part(parent,Vector3(17.3*s,0.014,j*2),Vector3(0.06,0.03,1.3),ICE if s<0 else FIRE)
		for j in 14:
			part(parent,Vector3(s*(j+2.5),0.012,0),Vector3(0.51,0.024,0.068),STEEL)
		for j in 9:
			var p=Vector3(s*(19.3+sin(j)*0.64),-1.1,2.44*(j-4))
			part(parent,p,Vector3(2.67,4.3+cos(j*1.3)*1.6,2.83),STEEL,6)
			part(parent,p+Vector3.UP*1.85,Vector3(1.8,1.64,1.8),STEEL,5)
		part(parent,Vector3(s*19,1.6,0),Vector3(5,5,1.8),BONE,7).rotation.y=PI/2
	var towers={}
	for rock in rocks:
		var tower=Node3D.new()
		parent.add_child(tower)
		tower.position=Vector3(rock.x,0,rock.y)
		towers[rock]=tower
		var p=Vector3.ZERO
		part(tower,p+Vector3.UP*0.54,Vector3(2.9,1.08,2.9),STEEL,4)
		part(tower,p+Vector3.UP*1.12,Vector3(2.88,1.77,2.88),BONE,6)
		for j in [-1,1]:
			part(tower,p+Vector3(j,1.57,0),Vector3(0.65,2.96,0.65),STEEL,8)
			part(tower,p+Vector3(0,1.17,j),Vector3(2.8,1.23,0.31),Color("61584e"),4)
			for i in 3:
				part(tower,p+Vector3(i-1,1.36,j*1.2),Vector3(0.24,2.61,0.25),STEEL,4)
				part(tower,p+Vector3(i-1,2.94,j*1.2),Vector3(0.24,0.74,0.25),Color("907250"),2)
			part(tower,p+Vector3(j,3.06,0),Vector3(0.44,0.19,0.44),GOLD,1)
			part(tower,p+Vector3(j,3.64,0),Vector3(0.63,1.1,0.63),STEEL,2)

	return towers

func model(parent,row):
	var rig=preload("court.gd").new() if row[0]>=5 else preload("rig.gd").new()
	parent.add_child(rig)
	rig.assemble(self,row)
	return rig

func hangar(parent):
	for side in [-1,1]:
		for j in 4:
			var pos=Vector3(side*(3.0+j*0.37),0.4,-2-j*1.4)
			part(parent,pos,Vector3(1.3,7,1.1),DARK,6)
			part(parent,pos,Vector3(0.41,6.8,0.46),STEEL,8)
			part(parent,pos+Vector3(0,0,0.35),Vector3(0.035,4,0.035),GOLD)
	for i in 36:
		var a=i*TAU/36
		part(parent,Vector3(cos(a)*1.74,0,sin(a)*1.74),Vector3(0.13,0.02,0.04),GOLD if i%3==0 else BONE).rotation.y=-a
	part(parent,Vector3(0,-1.54,0),Vector3(3.55,2.7,3.55),STEEL,6)
