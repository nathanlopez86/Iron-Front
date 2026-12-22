extends Node3D

const F=preload("forge.gd")
var art
var frame
var weapon
var hull=Node3D.new()
var legs=[]
var guns=[]
var wings=[]
var phase=0.0
var clock=0.0
var kick=2.0
var side=0
var height
var glow
var paint
var mass
var stride
var moving=0.0
var landing=1.0
signal contact(pos,weight)

func piece(p,size,color,shape=0,rot=Vector3.ZERO,parent=hull):
	var mesh=art.part(parent,p,size,color,shape)
	mesh.rotation=rot
	return mesh

func assemble(factory,row):
	art=factory
	frame=row[0]
	weapon=row[1]
	scale=Vector3.ONE*F.FRAMES[frame].scale
	add_child(hull)
	height=[1.62,1.02,0.79,1.58,1.39][frame]
	mass=[0.8,1.5,0.63,1.2,0.98][frame]
	stride=[2.5,1.78,2.1,1.48,3.0][frame]
	glow=art.FIRE if frame in [2,3] else art.ICE
	paint=[art.BONE,Color("c7883b"),Color("bd2944"),Color("794078"),Color("80a8f4")][frame]
	var width=[0.53,0.79,0.45,0.69,0.71][frame]
	piece(Vector3.ZERO,Vector3(width*1.75,0.58,1.08),art.DARK,1)
	match frame:
		0:
			piece(Vector3(0,0.18,-0.16),Vector3(0.75,0.49,1.12),paint,0,Vector3(-0.31,0,0))
			piece(Vector3(0,0.5,-0.42),Vector3(0.46,0.33,0.61),art.STEEL)
			piece(Vector3(0,0.52,-0.74),Vector3(0.43,0.095,0.05),glow)
		1:
			piece(Vector3(0,0.22,0),Vector3(1.64,0.68,1.68),art.STEEL)
			piece(Vector3(0,0.64,0),Vector3(1.24,0.32,1.24),paint,1)
			piece(Vector3(0,0.81,0),Vector3(0.43,0.44,0.43),glow,3)
			piece(Vector3(0,0.28,-0.86),Vector3(1.26,0.12,0.08),glow)
		2:
			piece(Vector3(0,0.12,0.51),Vector3(0.93,1.89,0.78),paint,2,Vector3(1.02,0,0))
			for i in 4:
				piece(Vector3(0,0.31+i*0.12,i*0.27),Vector3(0.29,0.74,0.29),art.BONE,2,Vector3(0.64,0,0))
		3:
			piece(Vector3.ZERO,Vector3(0.85,1.78,0.85),glow,2,Vector3(PI,0,0))
			for i in 9:
				var a=i*TAU/9
				var petal=piece(Vector3(sin(a),0.48,cos(a))*0.71,Vector3(0.65,1.86,0.55),paint,2)
				petal.rotation=Vector3(0.69,a,0)
				wings.append(petal)
		4:
			for i in 2:
				var ring=piece(Vector3(0,0.28,0.28),Vector3.ONE*(1.05-i*0.24),paint if i==0 else glow,3,Vector3(1.15,0,0))
				wings.append(ring)
			piece(Vector3(0,-0.31,0),Vector3(0.68,1.42,0.68),paint,2,Vector3(PI,0,0))
	piece(Vector3(0,0,-0.55),Vector3(0.34,0.14,0.34),glow,1,Vector3(PI/2,0,0))
	for s in [-1,1]:
		if frame==0:
			for j in 2:
				piece(Vector3(s*(0.82-j*0.25),0.4,0.53),Vector3(0.29,1.83-j*0.32,0.53),paint,2,Vector3(0.87,0,-0.88*s))
		if frame==1:
			for j in 3:
				piece(Vector3(s*0.59,0.67,0.28*j),Vector3(0.21,0.54,0.22),art.DARK,1)
		if frame==4:
			piece(Vector3(s*1.04,0,0),Vector3(0.62,1.53,0.41),paint,2,Vector3(0,0,-s*1.41))
		if frame==1:
			for i in 4:
				piece(Vector3(s*(0.29+i*0.12),0.05,-0.86),Vector3(0.06,0.21,0.06),art.DARK)
			piece(Vector3(s*0.96,0.26,0.3),Vector3(0.17,0.49,0.96),art.STEEL)
			piece(Vector3(s*0.96,0.52,0.3),Vector3(0.09,0.03,0.78),glow)
		if frame==0:
			piece(Vector3(s*0.5,0.4,0.21),Vector3(0.28,0.21,0.91),art.STEEL,0,Vector3(0.3,0,0))
			piece(Vector3(s*0.35,0.66,-0.19),Vector3(0.1,0.61,0.13),art.GOLD,2,Vector3(0.54,0,-s*0.26))
		if frame==4:
			for i in 3:
				piece(Vector3(s*(0.99+i*0.23),-0.2,0.13),Vector3(0.23,1.35-i*0.27,0.23),paint,2,Vector3(2.43,0,-0.33*s))
		if row[2]:
			piece(Vector3(s*width,0.33,-0.13),Vector3(0.51,0.61,1.26),paint,0,Vector3(-0.18,0,-s*0.19))
			piece(Vector3(s*width,0.64,-0.16),Vector3(0.12,0.055,1.05),art.BONE,0,Vector3(-0.18,0,-s*0.19))
		if row[3]:
			piece(Vector3(s*0.34,0.55,0.56),Vector3(0.21,1.5,0.22),art.GOLD,2,Vector3(0.32,0,-s*0.28))
		var pivot=Node3D.new()
		hull.add_child(pivot)
		pivot.position=Vector3(s*width,-0.03,-0.37)
		guns.append(pivot)
		piece(Vector3.ZERO,Vector3(0.42,0.42,0.64),paint,1,Vector3(PI/2,0,0),pivot)
		match weapon:
			0:
				for j in [-1,1]:
					piece(Vector3(0,j*0.11,-0.55),Vector3(0.17,0.87,0.17),art.STEEL,1,Vector3(PI/2,0,0),pivot)
					piece(Vector3(0,j*0.11,-0.98),Vector3(0.13,0.08,0.13),glow,1,Vector3(PI/2,0,0),pivot)
			1:
				for j in [-1,1]:
					piece(Vector3(j*0.105,0,-0.87),Vector3(0.11,0.21,1.72),art.STEEL,0,Vector3.ZERO,pivot)
				piece(Vector3(0,0,-0.91),Vector3(0.07,0.13,1.53),glow,0,Vector3.ZERO,pivot)
				for j in 4:
					piece(Vector3(0,0,-0.39-j*0.19),Vector3(0.4,0.31,0.08),paint,0,Vector3.ZERO,pivot)
			2:
				piece(Vector3(s*0.21,0.26,-0.48),Vector3(0.46,1.44,0.53),paint,2,Vector3(-1.05,0,-s*0.41),pivot)
				piece(Vector3(s*0.44,0.07,-1.18),Vector3(0.23,1.55,0.55),glow,2,Vector3(-2.38,0,s*0.25),pivot)
		var count=[1,2,3,0,0][frame]
		for j in count:
			var z=(j-(count-1)*0.5)*[0,1.48,0.73][frame]
			var foot=Vector3(s*[0.39,1.01,1.24][frame],0.11,z)
			var girth=[0.29,0.44,0.16][frame]
			var upper=piece(Vector3.ZERO,Vector3(girth,1,girth),art.STEEL,1,Vector3.ZERO,self)
			var lower=piece(Vector3.ZERO,Vector3(girth*1.21,1,girth*1.21),paint,2 if frame==2 else 0,Vector3.ZERO,self)
			var pad=piece(foot,Vector3(girth*1.34,0.22,girth*1.94),art.DARK,1,Vector3.ZERO,self)
			legs.append([foot,upper,lower,pad,PI*((j+int(s>0))%2)])
	animate(0,0)

func segment(n,a,b):
	n.position=(a+b)*0.5
	n.rotation=Quaternion(Vector3.UP,(b-a).normalized()).get_euler()
	n.scale.y=a.distance_to(b)

func fire():
	kick=0
	side=1-side
	return guns[side].to_global(Vector3(0,0,-[1.0,1.76,1.1][weapon]))

func animate(dt,distance):
	clock+=dt
	kick+=dt
	var before=floori(phase/PI)
	phase+=TAU*distance/stride
	landing+=dt
	if not legs.is_empty() and before!=floori(phase/PI):
		landing=0
		for limb in legs:
			if cos(phase+limb[4])<0:
				contact.emit(limb[3].global_position,mass)
	moving=move_toward(moving,float(distance>0),dt*7)
	var step=abs(sin(phase))
	var hover=frame>=3
	var bounce=sin(clock*2.3)*0.105 if hover else moving*(step-0.56)*0.19/mass
	var t=minf(1,kick/([0.24,0.64,0.39][weapon]*mass))
	var recoil=sin(pow(t,0.55)*PI)*pow(1-t,1.4)
	var thrust=[0.12,0.39,-0.58][weapon]*recoil
	hull.position=Vector3(0,height+bounce-0.063*mass*sin(minf(1,landing/0.14)*PI)-absf(thrust)*0.31,thrust/mass)
	hull.rotation=Vector3(thrust*0.42-moving*0.09,0,cos(phase)*moving*0.074/mass)
	for i in guns.size():
		var gun=guns[i]
		gun.position.z=-0.37+(thrust if side==i else 0.0)
		gun.rotation.y=(1 if i else -1)*recoil*1.37 if weapon==2 and i==side else 0
	for w in wings:
		if frame==3:
			w.rotation.x=0.69+sin(clock*2)*0.14+recoil*0.53
		else:
			w.rotation.y=sin(clock+w.scale.x*9)*0.53
	for leg in legs:
		var a=fposmod(phase+leg[4],TAU)/TAU
		var foot=leg[0]+Vector3(0,maxf(0,sin(a*TAU))*0.41,(absf(a-0.5)-0.25)*stride/scale.x)*moving
		leg[3].position=foot
		var hip=hull.position+Vector3(foot.x*0.48,-0.14,leg[0].z*0.61)
		var mid=(hip+foot)*0.5
		var bend=Vector3(0,0,-1) if frame==0 else Vector3(sign(foot.x),0.9,0)
		var axis=(hip-foot).normalized()
		var knee=mid+bend.slide(axis).normalized()*sqrt(maxf(0.05,pow([0.84,0.76,0.8][frame],2)-hip.distance_squared_to(foot)*0.25))
		segment(leg[1],hip,knee)
		segment(leg[2],foot,knee)
