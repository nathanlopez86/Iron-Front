extends "houses/timber.gd"
var _lot_obstacles=[]
var _lot:Node3D
var _stage=-1
var _flames=[]
var _time=0.

func _hut(origin:Vector3,front:Vector3,w:float,d:float,rise:float,stage=3,shop=false):
	var right=front.cross(UP)
	var base=origin+front*d
	var peak=2.3+rise
	var tint=Color(_r(.87,1.),_r(.79,.89),_r(.68,.81))
	if shop:
		_lot_obstacles.append(Vector4(origin.x,origin.z,w,d) if abs(front.z)>.1 else Vector4(origin.x,origin.z,d,w))
	else:
		obstacles.append(Vector4(origin.x,origin.z,w,d) if abs(front.z)>.1 else Vector4(origin.x,origin.z,d,w))
	for k in [0,1,2,3]:
		var outward=[front,right,-front,-right][k]
		var along=outward.cross(UP)
		var half_x=w if k%2==0 else d
		var half_z=d if k%2==0 else w
		var a=origin+outward*half_z-along*half_x
		var b=origin+outward*half_z+along*half_x
		_beam(a+UP*.13,b+UP*.13,.155,TIMBER*.66)
		if stage<2: continue
		var n=ceili(half_x*1.45)
		for j in n:
			var p=a.lerp(b,j/float(n)) + outward*.015
			_beam(p,p+UP*2.41+along*_r(-.08,.08),_r(.075,.12),TIMBER*_r(.7,1.))
		_beam(a+UP*2.25,b+UP*2.25,.105,TIMBER*.8)
		if stage<3: continue
		_quad(DAUB,a+UP*2.28,b+UP*2.28,b-UP*.03,a-UP*.03,tint,.47,.74)
		if k%2==0:
			_quad(DAUB,a+UP*2.25,b+UP*2.25,(a+b)*.5+UP*peak,(a+b)*.5+UP*peak,tint*.84,.6)
			_beam((a+b)*.5+UP*2.27,(a+b)*.5+UP*peak,.11)
		if k!=0:
			var p=(a+b)*.5+outward*.13+UP*1.31
			_plank(p,along*.79,outward*.09,UP*.69,TIMBER*.46)
			_beam(p-UP*.34-along*.52,p-UP*.34+along*.52,.067)
			for i in 4:
				var m=p+along*(i-1.5)*.19+outward*.055
				_plank(m,along*.176,outward*.05,UP*.67,TIMBER*_r(.75,1.))
			_beam(p+UP*.29-along*.36+outward*.078,p-UP*.31+along*.36+outward*.078,.048)
	if stage<2: return
	_beam(origin+front*(d+.81)+UP*peak,origin-front*(d+.81)+UP*peak,.15,TIMBER*.8)
	for s in [-1,1]:
		var r=right*s
		var span=ceili(d*1.48)
		var edge=r*(w+.76)+UP*(2.3-.76*rise/w)
		for i in span+1:
			var z=lerpf(-d-.26,d+.26,i/float(span))
			_beam(origin+front*z+edge,origin+front*z+UP*peak,.077,TIMBER*.87)
		if stage<3: continue
		var roof=origin+UP*(peak+.3)
		var slope=edge-UP*peak
		var tint_roof=Color(1.,_r(.88,1.),_r(.81,.95))
		var grid=ceili((2*d+1.25)*3)
		var old=Vector3.ZERO
		var variation=Vector3.ZERO
		for i in grid+1:
			var z=lerpf(-d-.57,d+.57,i/float(grid))
			var part=roof+front*z+UP*(.037*sin(z*2.)+.06*abs(z/d))
			var rnd=UP*_r(-.05,.06)+r*_r(-.05,.06)
			if i>0:
				var lo=old+slope+variation
				var hi=part+slope+rnd
				var uv=Vector2(z*.64,0.)
				_quad(STRAW,old,part,hi,lo,tint_roof,.64,.88,uv)
				_quad(STRAW,lo,hi,hi-UP*.32,lo-UP*.32,tint_roof*.84,1.5,.57)
				_quad(STRAW,lo-UP*.32,hi-UP*.32,part-UP*.32,old-UP*.32,tint_roof*.54,.64,.8,uv)
				for j in 5:
					var tip=lo.lerp(hi,j*.2)
					var wave=tip+r*_r(.015,.086)-UP*_r(.23,.48)
					_quad(STRAW,tip+UP*.02,tip+front*.087+UP*.02,wave+front*.023,wave,tint_roof*_r(.67,1.03),1.3,.79,Vector2(_random.randf(),0.))
			if i==0 or i==grid:
				_quad(STRAW,part,part-UP*.32,part+slope+rnd-UP*.32,part+slope+rnd,tint_roof*.92,.76)
			old=part
			variation=rnd
		_beam(roof+r*.21-front*(d+.66)-UP*.03,roof+r*.21+front*(d+.66)-UP*.03,.065)
		for j in 6:
			var p=roof+front*lerpf(-d-.5,d+.5,j/5.)
			_beam(p+slope*.21+UP*.058,p-slope*.066+UP*.045,.042)
	if stage<3: return
	# Lintel infill is woven. The chief's house uses two broad pigment bands.
	var high=base+front*.059+UP*2.31
	var ridge=base+front*.059+UP*peak
	if w>4. or shop:
		_quad(REED,high-right*w*.9,high+right*w*.9,ridge-UP*.12,ridge-UP*.12,TIMBER,.83,.64)
		for s in [-1,1]:
			var p=high+front*.012+UP*.12
			var end=p+right*s*w*.71
			_quad(REED,p,end,end+UP*.112,p+UP*.112,Color("bc5932"))
			for i in 10:
				var a=p.lerp(end,.09*i)+UP*.142
				_quad(REED,a,a+right*.197*s,a+UP*.195,a+UP*.195,Color("ac583f"))
	else:
		for j in [-1,1]:
			_beam(high+front*.03+right*j*.14,high+front*.03+right*j*.97+UP*.96,.068,TIMBER*.71)
	_plank(base+front*.151+UP*.96,right*1.39,front*.051,UP*1.92,Color("21180f"))
	for i in 8:
		var p=base+right*((i-3.5)*.158)+front*.214+UP*.91
		_plank(p,right*.147,front*.047,UP*1.82,TIMBER*_r(.71,.98))
	for s in [-1,1]:
		var anchor=base+right*.72*s+front*.22
		_beam(anchor,anchor+UP*2.09,.094)
		_beam(base+UP*(.93+.62*s)+front*.27-right*.64,base+UP*(.93+.62*s)+front*.27+right*.64,.054)
	_beam(base-right*.93+UP*1.98+front*.22,base+right*.93+UP*1.98+front*.22,.116)
	_plank(base+front*.38+UP*.045,front*.67,UP*.09,right*1.9,TIMBER*.88)

# Turned ceramics and woven baskets. The rim and triangular clay band are
# continuous geometry so silhouettes hold up within a metre of the camera.
func _vessel(p:Vector3,size:float,basket=false):
	var profile=[Vector2(.23,0),Vector2(.26,.10),Vector2(.33,.34),Vector2(.29,.48),Vector2(.185,.57),Vector2(.198,.62),Vector2(.169,.63),Vector2(.155,.57),Vector2(.18,.32)]
	if basket:
		profile=[Vector2(.24,0),Vector2(.29,.09),Vector2(.37,.37),Vector2(.37,.405),Vector2(.355,.43),Vector2(.334,.40),Vector2(.324,.35),Vector2(.22,.05)]
	var tint=Color(.77,_r(.74,.94),_r(.67,.86))
	var material=REED if basket else CLAY
	var segments=20
	var a=X
	for i in segments:
		var ang=TAU*(i+1)/segments
		var b=X*cos(ang)+Z*sin(ang)
		for j in profile.size()-1:
			var lo=profile[j]
			var hi=profile[j+1]
			var m=p+(UP*lo.y+a*lo.x)*size
			var n=p+(UP*lo.y+b*lo.x)*size
			var o=p+(UP*hi.y+b*hi.x)*size
			var r=p+(UP*hi.y+a*hi.x)*size
			var dark=.47 if j>=profile.size()-3 else 1.
			var strip=tint*dark
			if not basket and j==2:
				var pt=n.lerp(o,.2)+b*.0017
				var mos=m.lerp(r,.2)+a*.0017
				var triangle=(r+o)*.5+(a+b)*.004-UP*.017*size
				_quad(WOOD,pt,mos,triangle,triangle,tint*.5)
			_quad(material,m,n,o,r,strip,1.2,.5 if j==profile.size()-2 else 1.,Vector2(i*.068,lo.y))
			if j==profile.size()-2:
				var center=p+UP*hi.y*size
				_quad(material,r,o,center,center,tint*.24)
		a=b

func _table(p:Vector3,l:Vector3,wide=2.4):
	var cross=l.cross(UP)
	for a in [-1,1]:
		for b in [-1,1]:
			var c=p+cross*.31*a+l*(wide*.44)*b
			_beam(c,c+UP*.82,.087)
		var anchor=p+cross*.31*a+UP*.3
		_beam(anchor-l*wide*.47,anchor+l*wide*.47,.067,TIMBER*.68)
	for i in 4:
		_plank(p+UP*.84+cross*(i-1.5)*.231,cross*.222,UP*.11,l*wide,IVORY*_r(.82,1.))
	obstacles.append(Vector4(p.x,p.z,.49,wide*.51) if abs(l.z)>.5 else Vector4(p.x,p.z,wide*.51,.49))

func _tools(p:Vector3,l:Vector3):
	var transverse=l.cross(UP)
	var top=p+UP*.896
	# Stacked boards
	for i in 4:
		var plank=top+UP*(.038+.074*i)-l*.68+transverse*.05*i
		_plank(plank,l*.42,UP*.076,transverse*.83,IVORY*_r(.73,1.))
	# Mallet
	var handle=top+l*.33-transverse*.27
	var head=handle+l*.55+transverse*.24+UP*.094
	_beam(handle+UP*.035,head,.034,IVORY)
	_beam(head+(transverse*.11-l*.047),head-(transverse*.11-l*.047),.098,TIMBER,9)
	_beam(top-transverse*.29+UP*.084,top+transverse*.22+UP*.084,.091,WHITE,10)
	# Wood shavings
	for i in 65:
		var chip=p+l*_r(-1.47,1.47)+transverse*_r(.31,1.36)+UP*.023
		if i%3==0: chip=top+l*_r(-.51,.62)+transverse*_r(-.42,.4)+UP*.014
		_quad(WOOD,chip,chip+X*.015,chip+l*_r(.04,.145)+UP*_r(.01,.03),chip+Z*.113,WHITE*1.23,1.)
func _logs(p:Vector3,l:Vector3):
	var perpendicular=l.cross(UP)
	for row in 4:
		for i in 6-row:
			var pos=p+UP*(row*.147+.09)+perpendicular*(i-(5-row)*.5)*.177
			_beam(pos-l*_r(.63,.83),pos+l*_r(.68,.85),.089,TIMBER*_r(.64,1.1))
	obstacles.append(Vector4(p.x,p.z,.84,.53) if abs(l.x)>.5 else Vector4(p.x,p.z,.53,.84))

func _fence(a:Vector3,b:Vector3):
	var n=max(2,roundi(a.distance_to(b)/.87))
	var direction=(b-a).normalized()
	var side=direction.cross(UP)
	var previous=a
	for i in n+1:
		var p=a.lerp(b,i/float(n))+side*_r(-.035,.035)
		_beam(p,p+UP*_r(.81,1.09)+direction*_r(-.081,.081),_r(.036,.055))
		if i>0:
			for j in 7:
				var shift=side*(.057 if (i+j)%2 else -.057)
				var h=UP*(.122+.105*j)
				var c=previous+h-shift
				var d=p+h+shift
				var mid=(c+d)*.5+side*_r(-.044,.044)+UP*_r(-.028,.025)
				var hue=IVORY*_r(.62,.95)
				_quad(WOOD,c-UP*.033,c+UP*.033,mid+UP*.034,mid-UP*.034,hue)
				_quad(WOOD,d-UP*.033,d+UP*.033,mid+UP*.034,mid-UP*.034,hue)
		previous=p
	var half=(a+b)*.5
	obstacles.append(Vector4(half.x,half.z,abs(a.x-b.x)*.5+.08,abs(a.z-b.z)*.5+.08))

func _rack(center:Vector3,along:Vector3,cloth=false):
	for i in [-1,1]:
		var p=center+along*1.21*i
		_beam(p,p+UP*2.03,.051)
		var cross=along.cross(UP)
		_beam(p+UP*1.04,p+cross*.38,.037)
		_beam(p+UP*1.04,p-cross*.38,.037)
	_beam(center-along*1.42+UP*1.81,center+along*1.42+UP*1.81,.065)
	for j in 2:
		var p=center+along*(1.092*j-1.012)+UP*1.85
		var color=[Color("bd7250"),Color("53716c")][j] if cloth else [Color("f9ce96"),Color("b6865b")][j]
		var normal=along.cross(UP)
		var top=p
		var bot=p-UP*1.28
		for i in 19:
			var a=p+along*(i+1)*.05+normal*(.08+.023*cos(i*1.5))
			var b=a-UP*(1.33+(.025 if cloth else .101)*cos(.75*i))
			_quad(REED if cloth else CLAY,top,a,b,bot,color,1.,.85,Vector2(i*.05,0))
			if cloth:
				for n in [0,.073,.83]:
					var st=top.lerp(bot,n)+normal*.002
					var end=a.lerp(b,n)+normal*.002
					_quad(REED,st,end,end-UP*.041,st-UP*.041,IVORY)
			top=a
			bot=b
	obstacles.append(Vector4(center.x,center.z,.135,1.29) if abs(along.z)>.5 else Vector4(center.x,center.z,1.29,.135))

func _field(a:Vector3,w:float,d:float):
	# Wheat in small patches, sharing a mesh. The heads are crossed thin cards.
	for i in 1650:
		var p=a+X*_r(0,w)+Z*_r(0,d)
		var height=.65+_r(.0,.22)+.112*cos(p.x*1.9)
		var bend=p+UP*height+X*_r(-.1,.1)+Z*_r(-.17,.17)
		var q=bend+UP*.17+Z*_r(.02,.065)
		var color=Color(1.,_r(.72,1.),_r(.5,.77))
		_quad(STRAW,p,p+X*.018,bend+X*.011,bend,color*.74,1.,1.22)
		for dir in [X,Z]:
			_quad(REED,bend-dir*.018,bend+dir*.018,q+dir*.007,q-dir*.007,color,1.4)
			var tip=bend+dir*.17-UP*.21
			_quad(STRAW,p+UP*.17,p+UP*.19-dir*.055,tip,tip,color*.8)

func _mist(p:Vector3,bright=false):
	var shape=GradientTexture2D.new()
	shape.fill=GradientTexture2D.FILL_RADIAL
	shape.fill_from=Vector2(.5,.5)
	shape.fill_to=Vector2(.98,.5)
	var g=Gradient.new()
	g.colors=PackedColorArray([Color(1,1,1,.85),Color(.9,.9,.9,0)])
	shape.gradient=g
	var node=GPUParticles3D.new()
	var mat=StandardMaterial3D.new()
	mat.albedo_texture=shape
	mat.albedo_color=Color(.82,.75,.66,.34) if not bright else Color("ff9429")
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo=true
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale=true
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	if bright:
		mat.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
	var mesh=QuadMesh.new()
	mesh.size=Vector2(.39,.63) if bright else Vector2(1.22,1.31)
	mesh.material=mat
	var a=ParticleProcessMaterial.new()
	a.direction=UP
	a.spread=24 if bright else 8
	a.gravity=Vector3(.28,.8,0) if bright else Vector3(.22,.012,0)
	a.initial_velocity_min=.28 if bright else .41
	a.initial_velocity_max=.68 if bright else .74
	a.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	a.emission_sphere_radius=.22 if bright else .14
	var ramp=GradientTexture1D.new()
	g=Gradient.new()
	g.colors=PackedColorArray([Color(1,1,1,.92),Color(.84,.45,.09,0)]) if bright else PackedColorArray([Color(1.,1.,1.,.87),Color(.74,.73,.78,0.)])
	ramp.gradient=g
	a.color_ramp=ramp
	var curve=Curve.new()
	curve.max_value=4.
	curve.add_point(Vector2(0.,.77 if bright else .56))
	curve.add_point(Vector2(1.,.08 if bright else 3.1))
	var scale_tex=CurveTexture.new()
	scale_tex.curve=curve
	a.scale_curve=scale_tex
	node.process_material=a
	node.draw_pass_1=mesh
	node.visibility_aabb=AABB(Vector3(-2,-1,-2),Vector3(12,9,6))
	node.lifetime=.79 if bright else 7.
	node.amount=28 if bright else 20
	node.preprocess=node.lifetime
	node.position=p
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _hearth(p):
	for i in 16:
		var u=Vector3(cos(i*TAU/16.),0,sin(i*TAU/16.))
		var rock=p+u*.76
		_beam(rock,rock+UP*_r(.23,.39),.186,Color(.63,.65,.66),7)
		var coal=p+u*.58
		_quad(LIGHT,p+UP*.033,coal+UP*.038,coal+UP*.08+u.cross(UP)*.19,p+UP*.033,WHITE)
		if i%2==0:
			_beam(p+u*.57+UP*.12,p+u.cross(UP)*.14+UP*_r(.38,.63),.082,TIMBER*.42)
			_beam(p+u*.66+UP*.16,p+u*.21+UP*.21,.039,WHITE)
	_mist(p+UP*.25,true)
	_mist(p+UP*.73)
	var flame=OmniLight3D.new()
	flame.light_color=Color("ff912e")
	flame.omni_range=5.
	flame.light_energy=1.38
	flame.position=p+UP*.73
	add_child(flame)
	_flames.append(flame)
	obstacles.append(Vector3(p.x,p.z,.95))

func _process(delta):
	_time+=delta
	for flame in _flames:
		flame.light_energy=1.42+.15*sin(7.4*_time)+.082*cos(18.7*_time)

func build():
	_materials()
	# Carpenter and leatherworker, two farmhouses and their commons
	_hut(Vector3(-12.7,0,13.7),X,3.2,3.9,2.32)
	_hut(Vector3(-13.45,0,-6.),X,2.7,4.49,2.16)
	_hut(Vector3(-22.,0,-8.),Z,2.61,4.07,2.04)
	_hut(Vector3(-23.1,0,10.),-Z,2.86,4.15,2.22)
	_mist(Vector3(-14.,4.81,13.6))
	_fence(Vector3(-19,0,5),Vector3(-19,0,16.5))
	_fence(Vector3(-19,0,16.5),Vector3(-25,0,16.5))
	_fence(Vector3(-10.,0,18.),Vector3(-19.,0,18.))
	_table(Vector3(-6.,0,12.),Z)
	_tools(Vector3(-6.,0,12.),-Z)
	_logs(Vector3(-7.,0,16.25),Z)
	_logs(Vector3(-10.,0,9.),X)
	_vessel(Vector3(-7.32,0,12.36),1.12,true)
	_vessel(Vector3(-7.7,0,11.),.84)
	_rack(Vector3(-7.2,0,-7.),Z)
	_rack(Vector3(-9.35,0,-1.73),X,true)
	_vessel(Vector3(-7.28,0,-3.15),1.42,true)
	_vessel(Vector3(-7.62,0,-3.94),1.17)
	_flush(self)
	# Market stalls, potter and farm
	_hut(Vector3(13.2,0,10.),-X,3.22,3.9,2.16)
	_hut(Vector3(13.8,0,-7.6),-X,3.43,4.36,2.31)
	_hut(Vector3(21.9,0,7.8),-Z,2.68,3.07,1.93)
	_mist(Vector3(14.,4.86,-7.5))
	_table(Vector3(6.3,0,8.),Z,3.3)
	for i in 4:
		_vessel(Vector3(6.31,0,6.94+i*.56)+UP*.9,_r(.48,.92),i%2==0)
	_vessel(Vector3(6.6,0,5.72),1.18,true)
	_vessel(Vector3(7.26,0,6.65),1.43)
	_awning(Vector3(5.51,0,6.15))
	_rack(Vector3(7.97,0,8.),-Z,true)
	for i in 5:
		_vessel(Vector3(7.74+.21*cos(i*2.),0,-6.91+i*.74),_r(.88,1.31),i%2==1)
	_table(Vector3(6.9,0,-8.55),X,2.)
	_vessel(Vector3(6.38,.894,-8.55),.88)
	_vessel(Vector3(7.35,.894,-8.55),.56)
	_vessel(Vector3(6.88,.894,-8.52),.68,true)
	_logs(Vector3(11.4,0,-3.),X)
	_fence(Vector3(4.43,0,18.25),Vector3(4.43,0,25.))
	_fence(Vector3(4.43,0,25.),Vector3(18.2,0,25.))
	_fence(Vector3(18.2,0,25.),Vector3(18.2,0,18.25))
	_fence(Vector3(18.2,0,18.25),Vector3(8.7,0,18.25))
	_vessel(Vector3(6.74,0,17.09),1.31,true)
	_vessel(Vector3(6.63,0,16.27),1.,true)
	_flush(self)
	_field(Vector3(4.72,0,18.58),13.,6.08)
	_flush(self)
	_hut(Vector3(-.5,0,-21.62),Z,4.12,4.71,2.88)
	_hut(Vector3(-13.,0,-20.04),Z,3.13,4.05,2.38)
	_hut(Vector3(12.,0,-20.44),Z,2.87,4.18,2.02)
	_mist(Vector3(-.6,5.46,-21.92))
	_logs(Vector3(-3.36,0,-15.41),X)
	_vessel(Vector3(2.32,0,-15.81),1.42)
	_vessel(Vector3(2.83,0,-15.37),1.08)
	_hearth(Vector3(0,0,-9))
	_flush(self)

func workshop(stage:int):
	if stage==_stage: return
	_stage=stage
	if is_instance_valid(_lot): _lot.queue_free()
	for bounds in _lot_obstacles: obstacles.erase(bounds)
	_lot_obstacles.clear()
	_lot=Node3D.new()
	add_child(_lot)
	_random.seed=75430
	var p=Vector3(-17.,0,34.)
	if stage>0:
		_hut(p,X,2.84,3.24,2.22,stage,true)
		if stage>=3:
			var bench=Vector3(-12.7,0,32.27)
			_table(bench,Z,1.8)
			_lot_obstacles.append(obstacles.pop_back())
			_tools(bench,-Z)
			_vessel(Vector3(-12.9,0,35.39),1.31,true)
			_vessel(Vector3(-12.97,0,36.15),.99)
		obstacles.append_array(_lot_obstacles)
	else:
		for i in [-1,1]:
			for j in [-1,1]:
				var anchor=p+X*3.24*i+Z*2.84*j
				_beam(anchor,anchor+UP*.87,.065)
				_quad(REED,anchor+UP*.55,anchor+UP*.81,anchor+UP*.73+X*.51,anchor+UP*.73+X*.51,HIDE)
	_flush(_lot)

# Dyed woven shade, suspended from a high rail over the trade table.
func _awning(base:Vector3):
	var length=3.68
	for j in 2:
		var line=base+X*(j*2.16)
		var h=2.48+.41*j
		for i in 2:
			var p=line+Z*length*i
			_beam(p,p+UP*(h+.13),.051,TIMBER)
			_beam(p+UP*(h-.45),p+UP*(h-.04)+Z*(.46 if i==0 else -.46),.035,TIMBER)
			obstacles.append(Vector3(p.x,p.z,.062))
		_beam(line-Z*.23+UP*h,line+Z*(length+.23)+UP*h,.059)
	for j in 17:
		var root=base+Z*(length*j/17.)
		var diff=Z*length/17.
		var hue=Color("b86c4b") if j%3 else IVORY
		var a=root+UP*2.52
		var lower=a-UP*(.16+.037*sin(j*1.73))
		_quad(REED,a,a+diff,lower+diff,lower,hue)
		for k in 8:
			var t=(k+1)/8.
			var b=root+X*t*2.16+UP*(2.52+.41*t-sin(PI*t)*.18)
			_quad(REED,a,a+diff,b+diff,b,hue,.81)
			a=b
