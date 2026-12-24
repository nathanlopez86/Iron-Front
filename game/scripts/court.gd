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
	torso.add_child(preload("../assets/cuirass.glb").instantiate())
	# Articulated skirt and overlapping faulds.
	for i in range(-3,4):
		var panel=joint(torso,Vector3.ZERO)
		panel.rotation.y=i*.52
		var drop=.46 if i%2==0 else .38
		shell(panel,Vector3(0,0,-.31),[[-drop,.022,.02,-.1],[-drop+.09,.094,.029,-.086],[.03,.079,.032,0],[.08,.052,.02,0]],WINE if i==0 else paint,10)
		shell(panel,Vector3(0,0,-.31),[[-drop+.05,.07,.031,-.097],[-drop+.082,.098,.034,-.088]],EDGE,10)
	var head=Vector3(0,1.17,-.045)
	var helm=(preload("../assets/diadem.glb") if heavy else preload("../assets/sallet.glb")).instantiate()
	torso.add_child(helm)
	helm.position=head
	cloak=joint(torso,Vector3(0,.86,.2))
	cloak.add_child(preload("../assets/damask.glb").instantiate())
	if heavy:
		var crown=piece(Vector3(0,1.16,.26),Vector3.ONE*.46,BRASS,3,Vector3(PI/2,0,0),torso)
		crown.mesh.inner_radius=.895
		for i in range(-3,4):
			var a=i*.41
			piece(Vector3(sin(a)*.49,1.16+cos(a)*.49,.26),Vector3(.069,.23,.063),BRASS,2,Vector3(0,0,-a),torso)
	for s in [-1,1]:
		if row[3]:
			piece(Vector3(s*.32,.98,.19),Vector3(.09,.6,.1),art.FIRE,2,Vector3(.37,0,-s*.3),torso)
		if row.size()>4 and row[4]:
			for j in (row[4]-1)%3+1:
				piece(Vector3(s*(.41+j*.09),1.04,.09),Vector3(.09,.54,.11),EDGE if row[4]<4 else WINE,2,Vector3(.38,0,-s*.43),torso)
		var arm=joint(hull,Vector3(s*.53,.73,0))
		arms.append(arm)
		shell(arm,Vector3.ZERO,[[-.58,.13,.13,0],[-.25,.18,.17,0],[.14,.13,.12,0]],IRON)
		var mantle=preload("../assets/aegis.glb").instantiate()
		arm.add_child(mantle)
		mantle.position=Vector3(s*.058,.05,0)
		mantle.rotation.z=s*.26
		mantle.scale=Vector3.ONE*(.82+.16*row[2]+.09*int(heavy))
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
		var armament=[preload("../assets/nailcaster.glb"),preload("../assets/judgment.glb"),preload("../assets/goreblade.glb")]
		var tool=armament[weapon].instantiate()
		grip.add_child(tool)
		tool.rotation.z=s*1.02 if weapon==2 else 0.
		tool.rotation.x=.28 if weapon==2 else 0.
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
