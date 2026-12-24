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
var finishes={}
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
		m.radial_segments=18 if kind==2 else 32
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

var shadow_mat
func contact(parent,radius):
	if not shadow_mat:
		shadow_mat=ShaderMaterial.new()
		shadow_mat.shader=preload("occlusion.gdshader")
	var n=MeshInstance3D.new()
	n.mesh=PlaneMesh.new()
	n.mesh.size=Vector2.ONE*radius
	n.material_override=shadow_mat
	n.position.y=.018
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

const RUINS=[preload("../assets/abbey.glb"),preload("../assets/buttress.glb")]
func field(parent,rocks=preload("arena.gd").ROCKS):
	var ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(44,28)
	parent.add_child(ground)
	var terrain=ShaderMaterial.new()
	terrain.shader=preload("basin.gdshader")
	terrain.set_shader_parameter("aerial",preload("../assets/causeway.png"))
	terrain.set_shader_parameter("grit",preload("../assets/rocky_terrain_02Diffuse.jpg"))
	terrain.set_shader_parameter("bumps",preload("../assets/rocky_terrain_02nor_gl.jpg"))
	ground.material_override=terrain
	var stone=ShaderMaterial.new()
	stone.shader=preload("masonry.gdshader")
	stone.set_shader_parameter("rock",preload("../assets/textures/moon_rock_03_diff_1k.jpg"))
	stone.set_shader_parameter("grit",preload("../assets/rocky_terrain_02Diffuse.jpg"))
	for i in 2:
		if not meshes.has(20+i):
			var scene=RUINS[i].instantiate()
			meshes[20+i]=scene.find_children("*","MeshInstance3D",true,false)[0].mesh
			scene.free()
	var rng=RandomNumberGenerator.new()
	rng.seed=7734
	for side in [-1,1]:
		for j in 21:
			var p=Vector3(side*rng.randf_range(18.6,20.7),-.25,rng.randf_range(-11,11))
			var rock=ROCK.instantiate()
			parent.add_child(rock)
			for surface in rock.find_children("*","MeshInstance3D",true,false):
				surface.material_override=stone
			rock.position=p
			rock.scale=Vector3.ONE*rng.randf_range(8,35)
			rock.rotation.y=j*2.11
			contact(parent,3.2).position=p+Vector3.UP*.27
		for j in 5:
			ruin(parent,Vector3(side*19.8,0,j*5-10),PI/2+side*.27,1.6,0,stone)
	var towers={}
	for rock in rocks:
		var tower=Node3D.new()
		parent.add_child(tower)
		tower.position=Vector3(rock.x,0,rock.y)
		towers[rock]=tower
		tower.rotation.y=rng.randf_range(-.7,.7)
		contact(tower,4.9)
		ruin(tower,Vector3(0,0,-.45),0,1.04,0,stone)
		ruin(tower,Vector3(.91,0,.48),1.5,.91,1,stone)
		ruin(tower,Vector3(-.75,0,.81),.1,.84,1,stone)
		for i in 3:
			ruin(tower,Vector3(rng.randf_range(-1,1),0,rng.randf_range(-1,1)),rng.randf_range(0,6),.43,1,stone)
		for side in [-1,1]:
			part(tower,Vector3(.97*side,1.04,-.03),Vector3(.08,.82,.09),GOLD,4)
	return towers

func ruin(parent,p,angle,factor,kind,mat):
	var n=MeshInstance3D.new()
	n.mesh=meshes[20+kind]
	n.material_override=mat
	n.position=p
	n.rotation.y=angle
	n.scale=Vector3.ONE*factor
	parent.add_child(n)

func model(parent,row):
	var rig=preload("court.gd").new() if row[0]>=5 else preload("rig.gd").new()
	parent.add_child(rig)
	rig.assemble(self,row)
	# Only imported surfaces use these materials. Dynamic parts have their own override.
	for n in rig.find_children("*","MeshInstance3D",true,false):
		if n.material_override or not n.mesh:
			continue
		for i in n.mesh.get_surface_count():
			var source=n.mesh.surface_get_material(i)
			if not source is StandardMaterial3D or source.emission_enabled:
				continue
			if not finishes.has(source):
				var mat=ShaderMaterial.new()
				mat.shader=preload("worked.gdshader")
				mat.set_shader_parameter("tint",source.albedo_color)
				mat.set_shader_parameter("metal",source.metallic)
				mat.set_shader_parameter("rough",source.roughness)
				mat.set_shader_parameter("grain",preload("../assets/metal_plateDiffuse.jpg"))
				mat.set_shader_parameter("pores",preload("../assets/rocky_terrain_02Diffuse.jpg"))
				finishes[source]=mat
			n.set_surface_override_material(i,finishes[source])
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
