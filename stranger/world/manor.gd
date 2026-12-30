extends "houses/timber.gd"
# The west bank, with a centre aisle running from the east gate to the great hall.
# All geometry built in local coordinates, collision footprints supplied in world space.
const MASON=6
const BRICK=7
const SLATE=8
const COURT=9
const GLASS=10
const BULB=11
const STONE=Color("ece1ca")
const IRON=Color("383b44")
const METAL=Color("434555")
const GREEN=Color("355135")
const RED=Color("973436")
const GOLD=Color("ecba65")
var powered=false
var _lamps=[]
var _glass
var _bulb

func daylight(t:float):
	if not _glass: return
	_glass.set_shader_parameter("sunlight",t)
	_bulb.albedo_color=Color("fff2b9") if powered else Color("463632")
	for l in _lamps:
		l.light_energy=(1.-t)*2.8+.15 if powered else .0

func _tile(base):
	var m=ShaderMaterial.new()
	m.shader=preload("houses/earth.gdshader")
	m.set_shader_parameter("base",load("res://world/estate/"+base+"_Diffuse.jpg"))
	m.set_shader_parameter("grain",load("res://world/estate/"+base+"_nor_gl.jpg"))
	m.set_shader_parameter("relief",.8)
	var dye=Vector3(1.12,1.09,1.05)
	if base.begins_with("white"): dye=Vector3(.93,.94,.94)
	if base.begins_with("roof"): dye=Vector3(.54,.65,.83)
	m.set_shader_parameter("dye",dye)
	_mats.append(m)

func _no_walk(x,z,w,d):
	obstacles.append(Vector4(x,z-10.,w*.5,d*.5))

func _stone(x,y,z,w,h,d,tint=STONE,mat=DAUB,solid=false):
	if solid: _no_walk(x,z,w,d)
	_plank(Vector3(x,y+h*.5,z),X*w,UP*h,Z*d,tint,mat)

func _wall(x,y,z,w,h,d,mat=MASON,solid=true):
	if solid: _no_walk(x,z,w,d)
	var p=Vector3(x-w*.5,y,z-d*.5)
	var u=UP*h
	var a=X*w
	var b=Z*d
	var freq=.37 if mat==MASON else .49
	_quad(mat,p+u,p+a+u,p+a,p,WHITE,freq,.82)
	_quad(mat,p+a+u,p+a+b+u,p+a+b,p+a,WHITE,freq,.82)
	_quad(mat,p+a+b+u,p+b+u,p+b,p+a+b,WHITE,freq,.82)
	_quad(mat,p+b+u,p+u,p,p+b,WHITE,freq,.82)
	_quad(mat,p+u,p+a+u,p+a+b+u,p+b+u,WHITE,freq)
	_quad(mat,p,p+b,p+b+a,p+a,WHITE,freq)

func _frustum(x,y,z,w,d,h,taper,mat=SLATE,tint=WHITE):
	var p=Vector3(x,y,z)
	var corners=[X*w+Z*d,-X*w+Z*d,-X*w-Z*d,X*w-Z*d]
	for i in 4:
		var a=corners[i]*.5
		var b=corners[(i+1)%4]*.5
		_quad(mat,p+taper*a+UP*h,p+taper*b+UP*h,p+b,p+a,tint,.7)
		if mat==SLATE: _beam(p+a,p+a*taper+UP*h,.055,METAL)
	_stone(x,y+h-.03,z,w*taper,.05,d*taper,tint,mat)

func _window(base,facing,wide=1.15,tall=1.9):
	var r=facing.cross(UP)
	_plank(base+UP*tall*.5,r*(wide+.32),UP*(tall+.32),facing*.1,STONE*.7,DAUB)
	_plank(base+UP*tall*.5+facing*.063,r*wide,UP*tall,facing*.05,WHITE,GLASS)
	for i in [-1,0,1]:
		_plank(base+r*wide*.5*i+UP*tall*.5+facing*.1,r*.072,UP*(tall+.07),facing*.075,IRON)
	for i in 5:
		_plank(base+UP*tall*i*.25+facing*.1,r*wide,UP*.05,facing*.076,IRON)
	for i in [-1,1]:
		_plank(base+r*i*(wide*.5+.11)+UP*tall*.5+facing*.08,r*.155,UP*(tall+.33),facing*.15,STONE,DAUB)
	for h in [-.1,tall+.09]:
		_plank(base+UP*h+facing*.115,r*(wide+.55),UP*.18,facing*.28,STONE,DAUB)
	_plank(base+UP*(tall+.23)+facing*.15,r*(wide+.72),UP*.09,facing*.36,STONE,DAUB)
	_plank(base+UP*(tall+.16)+facing*.23,r*.21,UP*.34,facing*.21,IVORY,DAUB)

func _cornice(x,y,z,w,d):
	_stone(x,y,z,w+.15,.19,d+.15,STONE*.75)
	_stone(x,y+.19,z,w+.36,.14,d+.36)
	_stone(x,y+.33,z,w+.49,.09,d+.49,METAL)

func _peak(x,y,z,high):
	_stone(x,y,z,.26,.28,.26,IRON)
	_beam(Vector3(x,y,z),Vector3(x,y+high,z),.041,GOLD)
	_frustum(x,y+high*.53,z,.26,.26,.48,.01,DAUB,GOLD)

func _wing(x,z):
	_wall(x,-.14,z,5.,8.85,4.24)
	_cornice(x,.21,z,5.,4.24)
	_cornice(x,4.13,z,5.,4.24)
	_cornice(x,8.43,z,5.,4.24)
	for i in [-1,1]:
		for j in [-1,1]:
			for k in 18:
				var size=.4 if k%2 else .59
				_stone(x+i*(2.55-size*.5),.48*k,z+j*1.94,size,.461,.51)
	for level in [1.,5.1]:
		for i in [-1,1]:
			_window(Vector3(x+2.5*i,level,z),X*i,1.38,2.45)
			for j in [-1,1]:
				_window(Vector3(x+1.15*j,level,z+2.12*i),Z*i,1.08,2.45)
	_frustum(x,8.85,z,5.55,4.72,3.84,.46)
	_stone(x,12.69,z,2.87,.14,2.4,METAL)
	_peak(x,12.8,z,1.31)
	for i in [-1,1]:
		_stone(x+i*2.,8.86,z,.98,1.49,1.58)
		_window(Vector3(x+i*2.48,9.12,z),X*i,.62,.85)
		_frustum(x+i*2.4,10.37,z,1.35,1.66,.78,.03)
		_peak(x+i*2.4,11.16,z,.6)

func _hall():
	# Enclosed lower hall with an open doorway and a furnished interior.
	_wall(-61.8,-.15,0,.4,7.86,12.2)
	_wall(-57.9,3.36,0,8.,4.03,12.27,MASON,false)
	for i in [-1,1]:
		_wall(-54,-.12,3.68*i,.35,3.5,4.61)
		_wall(-58,-.12,6*i,7.8,3.54,.27)
		_window(Vector3(-53.82,.76,3.51*i),X,1.17,2.01)
		for j in [-55.8,-58.,-60.2]:
			_window(Vector3(j,.78,5.85*i),-Z*i,1.18,1.9)
		for j in [2.07,4.23]:
			_window(Vector3(-53.89,4.24,j*i),X,1.09,2.36)
		_wing(-55.42,7.45*i)
		_wall(-59.,6.,3.61*i,.79,5.17,.93,BRICK,false)
		_stone(-59,10.98,3.61*i,1.1,.19,1.19)
		for x in [-58.79,-59.22]:
			_beam(Vector3(x,11.09,3.61*i),Vector3(x,11.66,3.61*i),.16,HIDE)
	_cornice(-57.91,3.39,0.,8.,12.19)
	_cornice(-57.91,7.34,0.,8.,12.19)
	_window(Vector3(-53.88,4.24,0),X,1.25,2.36)
	_frustum(-57.9,7.76,0.,8.56,12.89,2.86,.56)
	# Portico and balcony.
	for i in [-1,1]:
		for j in [-53.61,-52.18]:
			var z=i*1.71
			_stone(j,0,z,.63,.57,.63,STONE,DAUB,true)
			_stone(j,.57,z,.46,.18,.46,IVORY)
			_stone(j,.75,z,.323,2.21,.323)
			_stone(j,2.96,z,.46,.17,.46)
			_stone(j,3.13,z,.66,.24,.66)
	_stone(-52.87,3.35,0.,2.5,.44,4.6)
	for i in range(-8,9):
		_stone(-51.87,3.79,i*.25,.07,.78,.07,IRON)
	_stone(-51.87,4.56,0.,.16,.1,4.26,IRON)
	# Hall floor, oak dado, runner, council tables, chair and hanging fixture.
	for i in 38:
		_stone(-57.8,.018,-5.66+i*.305,7.65,.021,.298,TIMBER*_r(.61,.97),WOOD)
	for i in [-1,1]:
		_stone(-57.8,.06,1.01*i,7.6,.012,.06,GOLD)
		_stone(-57.8,.06,1.16*i,7.6,.012,.23,RED)
		_stone(-57.8,.05,5.82*i,7.65,.55,.16,TIMBER,WOOD)
		_stone(-57.8,3.09,5.82*i,7.65,.24,.22,TIMBER,WOOD)
		for j in [-55.,-57.,-59.,-61.]:
			_stone(j,3.21,0,.22,.21,11.9,TIMBER,WOOD)
			_stone(j,0,5.8*i,.16,3.31,.16,TIMBER,WOOD)
		_stone(-57.41,.74,i*3.3,3.61,.14,1.09,TIMBER,WOOD,true)
		for dx in [-1,1]:
			for dz in [-1,1]:
				_stone(-57.41+dx*1.57,0,i*3.3+dz*.4,.14,.76,.14,TIMBER,WOOD)
		for q in 7:
			_stone(-58.89+q*.467,.89,i*3.45,.27,.027,.37,IVORY)
			if q%2: _stone(-58.92+q*.467,.92,i*3.45,.19,.068,.26,RED)
			_stone(-58.89+q*.467,.89,i*2.99,.08,.125,.08,GOLD)
		_stone(-61.5,0,i*3.26,.25,3.28,3.07,TIMBER*.63,WOOD)
		for j in 6:
			_stone(-61.31,j*.49+.39,i*3.26,.37,.07,3.08,TIMBER,WOOD)
			for q in 18:
				_stone(-61.24,j*.49+.46,i*3.26-1.32+.149*q,.213,_r(.24,.39),.127,[RED,IRON,GREEN,HIDE][(q+j*7)%4])
	_stone(-57.8,.05,0,7.6,.018,2.,RED)
	_stone(-60.83,.08,0,.84,.53,1.,TIMBER,WOOD,true)
	_stone(-61.2,.36,0,.19,1.75,1.03,RED)
	_stone(-60.95,.57,0,.94,.15,1.03,RED)
	for i in [-1,1]:
		_stone(-60.96,.72,i*.49,.91,.2,.1,GOLD)
		_stone(-61.2,.92,i*.49,.12,1.31,.12,GOLD)
	_stone(-61.21,2.14,0,.12,.12,1.13,GOLD)
	_stone(-61.49,.46,0,.08,2.82,2.31,RED*.72)
	for i in [-1,1]:
		_stone(-61.4,.46,i*1.13,.04,2.82,.047,GOLD)
		_stone(-61.4,.46,i*1.,.04,2.82,.035,GOLD)
		_stone(-61.39,1.3,i*.82,.03,1.34,.077,GOLD)
	_florin(Vector3(-61.29,2.68,0),.346)
	_florin(Vector3(-53.39,7.67,0),.47)
	_beam(Vector3(-57.97,3.31,0),Vector3(-57.97,2.37,0),.054,METAL)
	for j in 8:
		var a=Vector3(-57.97,2.39,0)
		var b=a+X.rotated(UP,j*TAU/8)*.68
		_beam(a,b,.033,GOLD)
		_stone(b.x,2.39,b.z,.095,.174,.095,WHITE,BULB)
	var globe=OmniLight3D.new()
	globe.position=Vector3(-58.,2.63,0)
	globe.omni_range=7.5
	globe.light_color=Color("ffd4a2")
	globe.light_energy=4.3 if powered else 2.85
	add_child(globe)

func _florin(center,r):
	# Sun wheel motif, repeated above the hall doors and the seat of government.
	for i in 16:
		var j=UP.rotated(X,TAU*i/16.)
		var k=UP.rotated(X,TAU*(i+1)/16.)
		_plank(center+r*(j+k)*.5,X*.078,j*r*.12,r*(k-j),GOLD,DAUB)
		_plank(center+j*r*.5,X*.06,j*r,j.cross(X)*r*.132,GOLD,DAUB)
		_plank(center+j*r*1.35,X*.06,j*r*(.52 if i%2 else .86),j.cross(X)*r*.12,GOLD,DAUB)
	_stone(center.x+.037,center.y-.092,center.z,.09,.184,.184,RED)

func _lamp(x,z):
	_stone(x,0,z,.35,.3,.35,METAL,DAUB,true)
	_stone(x,.3,z,.18,.4,.18,IRON)
	_stone(x,.7,z,.097,1.79,.097,IRON)
	for y in [1.,2.11,2.3]:
		_stone(x,y,z,.167,.064,.167,GOLD)
	_frustum(x,2.41,z,.14,.14,.23,2.8,DAUB,IRON)
	_stone(x,2.64,z,.331,.42,.331,WHITE,BULB)
	for i in [-1,1]:
		for j in [-1,1]: _stone(x+i*.166,2.64,z+j*.166,.033,.42,.033,METAL)
	_frustum(x,3.06,z,.54,.54,.26,.17,DAUB,METAL)
	_peak(x,3.27,z,.26)
	var lamp=OmniLight3D.new()
	lamp.position=Vector3(x,2.83,z)
	lamp.omni_range=5.5
	lamp.light_color=Color("ffcc80")
	add_child(lamp)
	_lamps.append(lamp)

func _court():
	# The garden is divided by a long central path. Square clipped yew beds and gold finials guide the eye.
	_quad(COURT,Vector3(-63.42,.014,-13.5),Vector3(-38.03,.014,-13.5),Vector3(-38.03,.014,13.5),Vector3(-63.42,.014,13.5),WHITE,.34)
	for i in [-1,1]:
		_stone(-45.51,.016,i*2.04,14.75,.027,.23,STONE)
		_wall(-38.71,-.6,i*8.07,.71,2.47,11.08)
		_stone(-38.71,1.87,i*8.07,1.,.19,11.11)
		_wall(-50.9,-.6,i*13.27,24.13,2.47,.71)
		_stone(-50.9,1.87,i*13.27,24.13,.18,.97)
		_wall(-38.8,-.3,i*2.64,1.16,3.31,1.16)
		_cornice(-38.8,2.97,i*2.64,1.08,1.08)
		_frustum(-38.8,3.38,i*2.64,1.23,1.23,.7,.2,DAUB)
		_peak(-38.8,4.,i*2.64,.65)
		# Open wrought iron gate leaves.
		for j in 16:
			var x=-39.23-j*.131
			var z=i*2.45
			var height=2.57+.29*cos(j*.37)
			_stone(x,.18,z,.037,height,.037,IRON)
			_frustum(x,height+.17,z,.103,.103,.15,.015,DAUB,GOLD)
		for h in [.21,.45,2.37,2.49]:
			_stone(-40.21,h,i*2.45,2.02,.054,.056,IRON)
		_no_walk(-40.21,i*2.45,2.02,.056)
		for j in 4:
			_wall(-38.69,0,i*(5.04+j*2.61),.9,2.31,.73)
			_stone(-38.69,2.31,i*(5.04+j*2.61),1.14,.15,.87)
		for x in [-41.14,-46.21,-51.23]:
			_lamp(x,2.17*i)
			_stone(x,.04,4.65*i,1.7,.19,2.16,STONE,DAUB,true)
			_stone(x,.23,4.65*i,1.48,.38,1.98,GREEN,DAUB)
			_stone(x,.61,4.65*i,.84,.35,.88,GREEN*.91,DAUB)
			for j in 9:
				_frustum(x+_r(-.41,.41),.96,4.65*i+_r(-.42,.42),.12,.13,.18,.82,DAUB,[IVORY,RED,GOLD][j%3])
	_wall(-63.31,-.6,0,.58,2.47,27.)
	_stone(-63.31,1.87,0,.81,.19,27.)
	for z in [-10.33,10.33]:
		if z<0 and powered: continue
		for x in [-48.51,-43.68]:
			_stone(x,.02,z,3.64,.28,3.73,STONE,DAUB,true)
			_stone(x,.3,z,3.3,.59,3.39,GREEN*.81)
			_stone(x,.89,z,2.77,.55,2.77,GREEN)
			_stone(x,1.44,z,1.34,.63,1.34,GREEN*.76)

func _powerhouse():
	_wall(-45.7,-.13,-10.55,10.2,4.24,4.,BRICK)
	_stone(-45.7,4.1,-10.55,10.56,.21,4.3,METAL)
	_frustum(-45.7,4.31,-10.55,10.74,4.45,1.16,.75)
	for i in [-1,1]:
		for j in [2.,3.97]:
			_window(Vector3(-45.7+i*j,.86,-8.51),Z,1.09,2.48)
		_window(Vector3(-45.7+5.11*i,.86,-10.55),X*i,1.29,2.48)
	for j in [-1,1]:
		_stone(-45.7+.43*j,.04,-8.51,.82,2.89,.17,TIMBER,WOOD)
		_stone(-45.7+.14*j,1.09,-8.4,.086,.44,.15,GOLD)
	_stone(-45.7,3.05,-8.45,2.39,.19,.67,IRON)
	for x in [-49.4,-48.05]:
		_frustum(x,4.52,-10.85,1.09,1.09,5.65,.67,BRICK)
		for h in [9.51,9.94,10.17]:
			_stone(x,h,-10.85,.98,.17,.98,METAL)
		for h in [6.,7.,8.,9.]:
			_stone(x,h,-10.85,1.04-.066*(h-6.),.07,1.04-.066*(h-6.),IRON)
	var a=Vector3(-46.21,3.5,-2.17)
	var b=Vector3(-45.7,4.,-8.27)
	var c=Vector3(-53.4,5.12,-7.02)
	for pair in [[a,b],[b,c]]:
		for i in 8:
			var l=pair[0].lerp(pair[1],i/8.)-UP*.46*sin(PI*i/8.)
			var h=pair[0].lerp(pair[1],(i+1)/8.)-UP*.46*sin(PI*(i+1)/8.)
			_beam(l,h,.021,IRON,4)

func build(stage:int):
	powered=stage>=2
	position=Vector3(0.,3.,-10.)
	_materials()
	for n in ["white_sandstone_bricks_03","factory_brick","roof_slates_02","patterned_cobblestone"]: _tile(n)
	_glass=ShaderMaterial.new()
	_glass.shader=preload("estate/glass.gdshader")
	_glass.set_shader_parameter("electricity",float(powered))
	_bulb=StandardMaterial3D.new()
	_bulb.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	_bulb.cull_mode=BaseMaterial3D.CULL_DISABLED
	_mats.append(_glass)
	_mats.append(_bulb)
	_reset()
	_hall()
	_court()
	if powered: _powerhouse()
	_flush(self)
	daylight(1.)
