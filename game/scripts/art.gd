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
		mat.roughness=0.54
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

func model(parent,row):
	var root=Node3D.new()
	parent.add_child(root)
	var foe=row[0]>=2
	var light=FIRE if foe else ICE
	var plate=Color("963052") if foe else BONE
	var shell=2 if foe else 0
	root.scale=Vector3.ONE*F.FRAMES[row[0]].scale
	part(root,Vector3(0,1,0),Vector3(0.85,0.55,0.76),DARK,1)
	part(root,Vector3(0,1.37,0),Vector3(1.07,0.58,0.92),plate,shell).rotation.x=-0.19
	part(root,Vector3(0,1.69,-0.15),Vector3(0.49,0.42,0.55),STEEL,shell)
	part(root,Vector3(0,1.7,-0.44),Vector3(0.39,0.08,0.08),light)
	part(root,Vector3(0,1.32,-0.49),Vector3(0.23,0.23,0.09),light,1).rotation.x=PI/2
	for s in [-1,1]:
		for z in [-1,1]:
			var leg=part(root,Vector3(s*0.48,0.56,z*0.41),Vector3(0.24,0.86,0.25),STEEL,shell)
			leg.rotation=Vector3(-z*0.45,0,s*0.39)
			part(root,Vector3(s*0.64,0.17,z*0.59),Vector3(0.35,0.3,0.49),plate,shell)
		part(root,Vector3(s*0.68,1.33,0),Vector3(0.36,0.52,0.65),STEEL,1)
		if row[2]:
			part(root,Vector3(s*0.74,1.56,0),Vector3(0.54,0.53,1.06),plate,shell).rotation.z=-s*0.3
			part(root,Vector3(s*0.74,1.83,0),Vector3(0.1,0.04,0.84),GOLD)
		if row[3] or foe:
			part(root,Vector3(s*0.42,1.87,0.43),Vector3(0.19,1.13,0.22),light,2).rotation.z=-s*0.41
		match row[1]:
			0:
				for h in [1.08,1.32]:
					part(root,Vector3(s*0.71,h,-0.59),Vector3(0.19,0.92,0.19),DARK,1).rotation.x=PI/2
					part(root,Vector3(s*0.71,h,-1.06),Vector3(0.14,0.03,0.14),light,1).rotation.x=PI/2
			1:
				part(root,Vector3(s*0.74,1.16,-0.89),Vector3(0.24,0.28,1.88),STEEL)
				part(root,Vector3(s*0.74,1.31,-1.11),Vector3(0.07,0.05,1.46),light)
			2:
				part(root,Vector3(s*0.85,1,-0.83),Vector3(0.36,1.64,0.48),light,2).rotation.x=-1.97
	return root

func field(parent):
	part(parent,Vector3(0,-0.34,0),Vector3(38,0.6,24),DARK)
	for x in range(-9,10):
		for z in range(-5,6):
			var tint=Color("293c49").lightened(0.011*posmod(x*17+z*13,5))
			part(parent,Vector3(2*x,-0.06,2*z),Vector3(1.97,0.12,1.97),tint)
	for rock in preload("arena.gd").ROCKS:
		var p=Vector3(rock.x,0,rock.y)
		part(parent,p+Vector3.UP*0.43,Vector3(2.9,0.88,2.9),STEEL)
		for i in 5:
			var h=1.4+sin(i*3.73)*0.67
			part(parent,p+Vector3(cos(i*2.5),h/2,sin(i*2.5)),Vector3(0.97,h,0.97),DARK,1)
			part(parent,p+Vector3(cos(i*2.5),h,sin(i*2.5)),Vector3(0.93,0.04,0.93),GOLD,1)
