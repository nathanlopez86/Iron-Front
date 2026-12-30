extends "houses/timber.gd"
# This undershot wheel drives a reciprocating blade via a crank and pitman.
const PIVOT=Vector3(34.,.86,2.)
const PIN=Vector3(31.76,.86,2.)
const RPM=4.
var _wheel=Node3D.new()
var _rod
var _blade
var _theta=0.

func build(stage:int):
	_materials()
	add_child(_wheel)
	_wheel.position=PIVOT
	var axle=Vector3.ZERO
	_beam(axle-X*(2.42 if stage==2 else 1.31),axle+X*1.34,.135,IVORY,12)
	for side in [-1,1]:
		var p=X*side*.57
		_beam(p-X*.13,p+X*.13,.299,TIMBER,14)
		for j in 20:
			var a=UP.rotated(X,j*TAU/20)
			var b=UP.rotated(X,(j+1)*TAU/20)
			var mid=(a+b)*.5
			_plank(p+mid*1.61,mid*.177,X*.118,(b-a)*1.67,TIMBER)
			_plank(p+mid*1.31,mid*.109,X*.097,(b-a)*1.36,TIMBER)
			_plank(p+a*1.52,a.cross(X)*.078,X*.14,a*.56,TIMBER)
			if j%2==0:
				_plank(p+a*.81,a.cross(X)*.142,X*.108,a*1.61,TIMBER)
			_beam(p+a*1.6+X*side*.058,p+a*1.6+X*side*.11,.042,IVORY)
			if side==1:
				_plank(a*1.73,a.cross(X)*.052,a*.42,X*1.04,IVORY*.77)
	if stage==2:
		_beam(-X*2.24,X*-2.24+UP*.38,.074,TIMBER)
		_beam(-X*2.19+UP*.38,X*-2.39+UP*.38,.068,IVORY)
	_flush(_wheel)
	for side in [-1,1]:
		var anchor=PIVOT+X*side*1.03
		_beam(anchor-UP*2.73,anchor-UP*.06,.183)
		for direction in [-1,1]:
			var offset=anchor+Z*direction*1.1
			_beam(offset-UP*2.73,offset-UP*.15,.129)
			_beam(offset-UP*1.59,anchor-UP*.31,.097)
		_plank(anchor-UP*.211,X*.165,UP*.185,Z*2.73)
		_beam(anchor-X*.119,anchor+X*.119,.224)
	obstacles.append(Vector4(34.,2.,1.27,1.96))
	if stage<2:
		_flush(self)
		return
	# The workdeck sits level with the shore, above the drop to the bank.
	for j in 24:
		_plank(Vector3(30.63,-.013,-1.4+j*.291),Z*.279,UP*.105,X*2.08,IVORY*_r(.76,1.))
	for j in [-1,1]:
		var mid=Vector3(30.63,0.,2.+j*2.94)
		for s in [-1,1]:
			var p=mid+X*s*.91
			_beam(p-UP*.9,p+UP*2.84,.128)
			_beam(p+UP*1.86,p+UP*2.61-Z*1.12*j,.081)
			_plank(mid+UP*3.06+X*s*.73,Z*.126,UP*.12,X*1.46*s-UP*.84)
		_plank(mid+UP*2.6,Z*.13,UP*.14,X*2.63)
	for i in 2:
		var edge=Vector3(30.63,3.52,-1.69)
		var e=X*(1 if i else -1)*1.62-UP*.86
		_quad(STRAW,edge,edge+Z*7.41,edge+e+Z*7.41,edge+e,WHITE,.49)
		_beam(edge+e,edge+e+Z*7.41,.121,TIMBER)
		_beam(edge-.081*UP,edge+Z*7.41-.081*UP,.135)
	for s in [-1,1]:
		var f=Vector3(30.91,0,2.)
		_plank(f+X*.36*s+UP*.71,X*.135,UP*.173,Z*5.9,TIMBER)
		for j in [-1,1]:
			var p=f+X*.36*s+Z*2.37*j
			_beam(p,p+UP*.71,.105)
			_beam(f+X*.44*s+Z*.31*j,f+X*.44*s+Z*.31*j+UP*2.8,.066)
	for j in 12:
		_plank(Vector3(30.91,.84,-.72+j*.465),Z*.441,UP*.087,X*.98,IVORY*.81)
	_plank(Vector3(30.84,1.04,2.35),X*.31,UP*.31,Z*3.75,IVORY)
	obstacles.append(Vector4(30.62,2.,1.07,3.54))
	_flush(self)
	_blade=Node3D.new()
	add_child(_blade)
	_blade.position=Vector3(30.91,1.71,2.)
	_plank(Vector3.ZERO,Z*.093,UP*.12,X*1.81)
	_plank(-UP*.636,Z*.173,X*.025,UP*1.31,Color("958c80"))
	for i in 20:
		var p=-UP*.064*i+Z*.086
		_quad(WOOD,p,p+Z*.045,p-UP*.046,p-UP*.046,Color("aba29a"))
	_flush(_blade)
	_rod=Node3D.new()
	add_child(_rod)
	_beam(Vector3.ZERO,UP,.044,IVORY)
	_flush(_rod)

func _process(dt):
	_theta=fmod(_theta+dt*RPM*TAU/60.,TAU)
	_wheel.rotation.x=_theta
	if _blade:
		var c=PIN+UP.rotated(X,_theta)*.38
		_rod.position=c
		var offset=sqrt(.92*.92-(c.z-2.)*(c.z-2.))
		_blade.position.y=c.y+offset
		_rod.rotation.x=atan2(2.-c.z,offset)
		_rod.scale.y=.92
