extends RefCounted
const F = preload("forge.gd")
const ICE = Color("48f6e1")
const FIRE = Color("ff644d")
const STEEL = Color("354655")
const DARK = Color("14202c")
const BONE = Color("dee2cf")
const GOLD = Color("efae51")
var materials={}

func part(parent,p,size,color,kind=0):
	var n=MeshInstance3D.new()
	var m
	if kind==0:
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
			mat.emission=color
		materials[color]=mat
	m.material=materials[color]
	n.mesh=m
	n.position=p
	n.scale=size
	parent.add_child(n)
	return n

func field(parent):
	part(parent,Vector3(0,-0.34,0),Vector3(38,0.6,24),DARK)
	for x in range(-9,10):
		for z in range(-5,6):
			var tint=Color("192b36").lightened(0.004*posmod(x*17+z*13,5))
			part(parent,Vector3(2*x,-0.06,2*z),Vector3(1.97,0.12,1.97),tint)
	for s in [-1,1]:
		for j in range(-9,10):
			part(parent,Vector3(j*2,0.014,s*10.81),Vector3(1.83,0.03,0.055),STEEL)
		for j in range(-5,6):
			part(parent,Vector3(17.3*s,0.014,j*2),Vector3(0.06,0.03,1.3),ICE if s<0 else FIRE)
		for j in 14:
			part(parent,Vector3(s*(j+2.5),0.012,0),Vector3(0.51,0.024,0.068),STEEL)
		for j in 9:
			var p=Vector3(s*(19.3+sin(j)*0.64),-1.1,2.44*(j-4))
			part(parent,p,Vector3(2.67,3.3+cos(j*1.3)*1.6,2.83),DARK,1)
	for rock in preload("arena.gd").ROCKS:
		var p=Vector3(rock.x,0,rock.y)
		part(parent,p+Vector3.UP*0.43,Vector3(2.9,0.88,2.9),STEEL)
		for i in 5:
			var h=1.6+sin(i*3.73)*0.57
			part(parent,p+Vector3(cos(i*2.5),h/2,sin(i*2.5)),Vector3(0.97,h,0.97),DARK,1)
			part(parent,p+Vector3(cos(i*2.5),h,sin(i*2.5)),Vector3(0.43,0.18,0.43),GOLD,3)
			part(parent,p+Vector3(cos(i*2.5),h+0.29,sin(i*2.5)),Vector3(0.83,0.61,0.83),STEEL,2)

func model(parent,row):
	var rig=preload("rig.gd").new()
	parent.add_child(rig)
	rig.assemble(self,row)
	return rig
