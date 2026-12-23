extends "rig.gd"

const BRASS=Color("946333")
const EDGE=Color("d9b477")
const IRON=Color("302d34")
const WINE=Color("781a2a")
var cloak
var arms=[]

# Cross sections run from sole to crown. Each defines elevation, width,
# depth and forward offset. Use shared geometry for matching pieces.
func shell(parent,pos,rings,tint,count=28):
	var key=str(rings,count)
	if not art.meshes.has(key):
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points=[]
		for ring in rings:
			for i in count:
				var a=TAU*i/count
				points.append(Vector3(sin(a)*ring[1],ring[0],cos(a)*ring[2]+ring[3]))
		for j in rings.size()-1:
			for i in count:
				var a=j*count+i
				var b=j*count+(i+1)%count
				for k in [a,a+count,b,b,a+count,b+count]:
					st.add_vertex(points[k])
		st.generate_normals()
		st.index()
		art.meshes[key]=st.commit()
	var n=art.part(parent,pos,Vector3.ONE,tint)
	n.mesh=art.meshes[key]
	return n

func joint(parent,p):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n

func assemble(factory,row):
	art=factory
	frame=row[0]
	weapon=row[1]
	var heavy=frame==6
	mass=1.24 if heavy else 0.91
	stride=2.12 if heavy else 2.48
	paint=BRASS if heavy else IRON
	height=1.42
	scale=Vector3.ONE*F.FRAMES[frame].scale
	add_child(hull)
	var torso=joint(hull,Vector3.ZERO)
	shell(torso,Vector3.ZERO,[[-.21,.08,.1,0],[-.09,.33,.22,0],[.25,.26,.18,0],[.61,.44,.27,0],[.87,.46,.21,0],[.99,.16,.15,0]],IRON)
	for j in 4:
		shell(torso,Vector3(0,.04+j*.1,0),[[0,.29,.21,0],[.045,.32,.235,0],[.13,.3,.21,0]],BRASS if j==0 else paint)
	shell(torso,Vector3.ZERO,[[.36,.26,.23,0],[.5,.39,.28,0],[.69,.5,.34,0],[.86,.47,.26,0],[.97,.2,.18,0]],paint)
	shell(torso,Vector3.ZERO,[[.87,.29,.24,0],[.99,.32,.25,0],[1,.18,.14,0]],BRASS)
	# Articulated skirt and overlapping faulds.
	for i in range(-3,4):
		var panel=joint(torso,Vector3.ZERO)
		panel.rotation.y=i*.52
		var drop=.46 if i%2==0 else .38
		shell(panel,Vector3(0,0,-.31),[[-drop,.022,.02,-.1],[-drop+.09,.094,.029,-.086],[.03,.079,.032,0],[.08,.052,.02,0]],WINE if i==0 else paint,10)
		shell(panel,Vector3(0,0,-.31),[[-drop+.05,.07,.031,-.097],[-drop+.082,.098,.034,-.088]],EDGE,10)
	var head=Vector3(0,1.17,-.045)
	shell(torso,head,[[-.22,.1,.12,-.07],[-.12,.175,.19,-.04],[.02,.2,.235,0],[.16,.18,.2,.02],[.23,.085,.13,.03],[.25,0,0,.03]],BRASS)
	shell(torso,head,[[ -.05,.197,.243,0],[.042,.21,.249,0]],IRON)
	piece(head+Vector3(0,0,-.24),Vector3(.29,.034,.035),art.FIRE,0,Vector3.ZERO,torso)
	piece(head+Vector3(0,-.06,-.255),Vector3(.062,.31,.07),EDGE,0,Vector3.ZERO,torso)
	shell(torso,head,[[-.25,.057,.061,-.168],[-.16,.146,.109,-.135],[-.07,.174,.13,-.114]],IRON,12)
	for j in 3:
		shell(torso,head,[[-.197+j*.042,.12+j*.016,.113,-.147],[-.18+j*.042,.124+j*.016,.122,-.147]],BRASS,12)
	cloak=joint(torso,Vector3(0,.86,.2))
	shell(cloak,Vector3.ZERO,[[-1.76,.54,.045,.29],[-1.32,.52,.09,.21],[-.42,.45,.15,.1],[0,.41,.13,0],[.05,.01,.01,0]],WINE,12)
	if heavy:
		var crown=piece(Vector3(0,1.16,.26),Vector3.ONE*.46,BRASS,3,Vector3(PI/2,0,0),torso)
		crown.mesh.inner_radius=.895
		for i in range(-3,4):
			var a=i*.41
			piece(Vector3(sin(a)*.49,1.16+cos(a)*.49,.26),Vector3(.069,.23,.063),BRASS,2,Vector3(0,0,-a),torso)
	else:
		shell(torso,head,[[.16,.065,.16,.03],[.41,.055,.21,.17],[.52,0,0,.45]],WINE)
	for s in [-1,1]:
		for j in 3:
			piece(Vector3(s*(.15+j*.025),.52+j*.098,-.308),Vector3(.37,.049,.06),EDGE if j==2 else BRASS,0,Vector3(0,-s*.33,s*.49),torso)
		piece(Vector3(s*.137,1.066,-.186),Vector3(.094,.22,.095),EDGE,0,Vector3(0,0,-s*.29),torso)
		if row[3]:
			piece(Vector3(s*.32,.98,.19),Vector3(.09,.6,.1),art.FIRE,2,Vector3(.37,0,-s*.3),torso)
		if row.size()>4 and row[4]:
			for j in (row[4]-1)%3+1:
				piece(Vector3(s*(.41+j*.09),1.04,.09),Vector3(.09,.54,.11),EDGE if row[4]<4 else WINE,2,Vector3(.38,0,-s*.43),torso)
		var arm=joint(hull,Vector3(s*.53,.73,0))
		arms.append(arm)
		shell(arm,Vector3.ZERO,[[-.58,.13,.13,0],[-.25,.18,.17,0],[.14,.13,.12,0]],IRON)
		for j in 1+row[2]+int(heavy):
			var cap=shell(arm,Vector3(s*.04,.07-j*.12,0),[[-.13,.26,.27,0],[-.09,.29,.28,0],[.09,.24,.235,0],[.19,.13,.14,0],[.21,0,0,0]],BRASS if j%2==0 else IRON)
			cap.rotation.z=s*.28
		var mantle=joint(arm,Vector3(s*.07,.05,0))
		mantle.rotation.z=s*.36
		shell(mantle,Vector3.ZERO,[[-.14,.322,.32,0],[-.09,.325,.32,0],[.08,.265,.28,0],[.23,.11,.2,.04],[.26,0,0,.04]],paint,12)
		shell(mantle,Vector3.ZERO,[[-.15,.33,.326,0],[-.115,.334,.327,0]],EDGE,12)
		if heavy:
			for j in 3:
				var spur=shell(mantle,Vector3(s*.19,.12,(j-1)*.145),[[0,.075,.08,0],[.07,.061,.065,.02],[.34-abs(j-1)*.08,0,0,.14]],BRASS,7)
				spur.rotation.z=-s*.84
		var hand=joint(arm,Vector3(0,-.49,0))
		hand.rotation.x=1.2
		shell(hand,Vector3.ZERO,[[-.56,.09,.09,0],[-.4,.15,.14,0],[-.12,.17,.17,0],[.02,.1,.1,0]],paint)
		var grip=joint(hand,Vector3(0,-.5,0))
		grip.rotation.x=-1.2
		guns.append(grip)
		shell(grip,Vector3.ZERO,[[-.13,.06,.08,0],[-.08,.117,.138,0],[.09,.126,.14,0],[.15,.08,.1,0]],IRON,10)
		for j in 4:
			shell(grip,Vector3(0,-.078+j*.051,-.07),[[0,.087,.086,0],[.033,.099,.09,0],[.046,.079,.075,0]],BRASS,8)
		if weapon==2:
			piece(Vector3(0,0,-.1),Vector3(.49,.07,.09),BRASS,0,Vector3.ZERO,grip)
			var blade=shell(grip,Vector3(0,0,-.12),[[0,.12,.04,0],[.18,.16,.048,0],[1.16,.08,.03,0],[1.57,0,0,.12]],EDGE,4)
			blade.rotation.x=-PI/2+.44
		else:
			piece(Vector3(0,.1,-.29),Vector3(.22,.28,.86),IRON,0,Vector3.ZERO,grip)
			piece(Vector3(0,.23,-.35),Vector3(.098,.08,.87),BRASS,0,Vector3.ZERO,grip)
			piece(Vector3(0,.095,-.78),Vector3(.14,.41,.14),art.GOLD,1,Vector3(PI/2,0,0),grip)
			if weapon==1:
				for d in [-1,1]:
					piece(Vector3(0,.1+d*.32,-.52),Vector3(.095,.74,.14),BRASS,5,Vector3(-.66*d,0,0),grip)
		var foot=Vector3(s*.237,.1,0)
		var boot=shell(self,foot,[[-.1,.175,.295,-.082],[-.045,.176,.294,-.082],[.053,.16,.277,-.088],[.13,.14,.17,-.015],[.18,.12,.12,0]],IRON)
		shell(boot,Vector3.ZERO,[[-.04,.171,.293,-.081],[.027,.17,.29,-.081],[.08,.155,.25,-.072]],BRASS)
		var thigh=shell(self,Vector3.ZERO,[[-.5,.135,.14,0],[-.28,.19,.19,0],[.32,.205,.21,0],[.5,.13,.13,0]],IRON)
		var shin=shell(self,Vector3.ZERO,[[-.5,.13,.14,0],[-.3,.135,.145,0],[.18,.18,.2,0],[.46,.16,.18,0],[.59,.08,.11,0]],paint)
		shell(shin,Vector3(0,.41,-.13),[[-.28,.025,.04,0],[-.07,.17,.126,0],[.07,.174,.119,0],[.24,.028,.03,-.046]],BRASS,8)
		for j in 3:
			shell(shin,Vector3(0,-.31+j*.091,0),[[0,.156,.163,0],[.028,.16,.17,0]],EDGE,12)
		legs.append([foot,thigh,shin,boot,PI if s>0 else 0.0])
	animate(0,0)

func fire():
	kick=0
	side=1-side
	return guns[side].to_global(Vector3(0,.1,-1))

func animate(dt,distance):
	clock+=dt
	kick+=dt
	var prev=floori(phase/PI)
	phase+=TAU*distance/stride
	moving=move_toward(moving,float(distance>0),dt*7)
	var t=minf(1,kick/(.49 if weapon==2 else .29))
	var hit=sin(sqrt(t)*PI)*(1-t)
	var slash=hit if weapon==2 else 0.0
	hull.position=Vector3(0,height+.018*sin(clock*2.2)-.105*abs(sin(phase))*moving-.13*hit,-.28*slash if weapon==2 else .14*hit)
	hull.rotation=Vector3(-.16*moving-.23*slash,(side*2-1)*slash*.71+.13*sin(phase)*moving,0)
	cloak.rotation.x=-.47*moving-.08*sin(clock*3)-.28*hit
	for i in 2:
		var leg=legs[i]
		var a=phase+leg[4]
		var foot=leg[0]+Vector3(0,.32*maxf(0,-sin(a)),cos(a)*.49)*moving
		if prev!=floori(phase/PI) and cos(a)<0:
			contact.emit(leg[3].global_position,mass)
		leg[3].position=foot
		var hip=hull.position+Vector3(foot.x*.82,0,0)
		var knee=(hip+foot)*.5+Vector3.FORWARD.slide((hip-foot).normalized()).normalized()*sqrt(maxf(.01,.49-hip.distance_squared_to(foot)*.25))
		segment(leg[1],hip,knee)
		segment(leg[2],foot,knee)
		var active=hit if i==side else 0.0
		arms[i].rotation=Vector3(.23+.39*cos(a)*moving+active*1.16 if weapon==2 else .31-active*.47,(2*i-1)*active*1.5,(2*i-1)*.19)
