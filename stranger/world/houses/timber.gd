extends Node3D
# Geometry is assembled into batches by material and district. Coordinates are in
# metres, with Y up and -Z towards the mountains.
var obstacles=[]
var _random=RandomNumberGenerator.new()
var _mats=[]
var _batches={}
const WOOD=0
const STRAW=1
const DAUB=2
const CLAY=3
const REED=4
const LIGHT=5
const UP=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const WHITE=Color.WHITE
const TIMBER=Color("bc9876")
const IVORY=Color("ffeacc")
const HIDE=Color("ba7953")
const WEAVE=Color("d9ad69")

func _material(base,normal,dye):
	var m=ShaderMaterial.new()
	m.shader=preload("earth.gdshader")
	var tex=load("res://world/houses/"+base+".jpg")
	m.set_shader_parameter("base",tex)
	m.set_shader_parameter("grain",load("res://world/houses/"+normal+".jpg") if normal else tex)
	m.set_shader_parameter("relief",.68 if normal else 0.)
	m.set_shader_parameter("dye",dye)
	_mats.append(m)

func _reset():
	_batches.clear()
	for i in _mats.size():
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(_mats[i])
		_batches[i]=[st,0]

func _flush(parent):
	var mesh=ArrayMesh.new()
	for row in _batches.values():
		if row[1]>0:
			row[0].generate_tangents()
			row[0].commit(mesh)
	var rendered=MeshInstance3D.new()
	rendered.mesh=mesh
	parent.add_child(rendered)
	_reset()

func _r(a:float,b:float)->float:
	return _random.randf_range(a,b)

func _quad(mat:int,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color=WHITE,scale_uv:float=1.,dim:float=1.,offset:=Vector2.ZERO):
	var edge=b-a
	var face=edge.cross(d-a)
	if face.length_squared()<.000000001: return
	var normal=-face.normalized()
	var st:SurfaceTool=_batches[mat][0]
	var i:int=_batches[mat][1]
	_batches[mat][1]=i+4
	var u=Vector2(edge.length()*scale_uv,0)
	var v=Vector2(0,a.distance_to(d)*scale_uv)
	st.set_normal(normal)
	st.set_color(tint)
	st.set_uv(offset)
	st.add_vertex(a)
	st.set_uv(offset+u)
	st.add_vertex(b)
	st.set_color(tint*dim)
	st.set_uv(offset+u+v)
	st.add_vertex(c)
	st.set_uv(offset+v)
	st.add_vertex(d)
	st.add_index(i)
	st.add_index(i+1)
	st.add_index(i+2)
	st.add_index(i+2)
	st.add_index(i+3)
	st.add_index(i)

# Oriented plank. Grain follows the third axis.
func _plank(pos:Vector3,w:Vector3,h:Vector3,l:Vector3,tint:Color=TIMBER,mat:int=WOOD):
	var a=pos-(w+h+l)*.5
	for side in [0,1]:
		var m=1-2*side
		var p=a+(w+h+l)*side
		_quad(mat,p,p+w*m,p+(w+l)*m,p+l*m,tint,.76)
		_quad(mat,p,p+h*m,p+(h+l)*m,p+l*m,tint,.77)
		_quad(mat,p,p+h*m,p+(h+w)*m,p+w*m,tint*.81,1.6)
func _beam(a:Vector3,b:Vector3,r:float,tint:Color=TIMBER,segments:int=6):
	var f=b-a
	var x=f.cross(X if abs(f.normalized().y)>.9 else UP).normalized()*r
	var y=x.cross(f.normalized())
	var side=x
	var uv=Vector2(_random.randf(),_random.randf())
	for j in segments:
		var ang=TAU*(j+1)/segments
		var next=cos(ang)*x+sin(ang)*y
		_quad(WOOD,a+side,a+next,b+next*.89,b+side*.89,tint,.88,1.,uv)
		uv.x+=side.distance_to(next)*.88
		if j>=1 and j<segments-1:
			_quad(WOOD,a+x,a+side,a+next,a+next,tint*.9)
			_quad(WOOD,b+x*.89,b+side*.89,b+next*.89,b+next*.89,tint*.95)
		side=next

func _materials():
	_random.seed=2500
	_material("rough_wood","rough_wood_nor_gl",Vector3(1.19,1.12,1.02))
	_material("thatch_roof_angled","thatch_roof_angled_nor_gl",Vector3(1.86,1.49,1.15))
	_material("white_rough_plaster_diff","clay_plaster_nor_gl",Vector3(.99,.93,.81))
	_material("clay_plaster","clay_plaster_nor_gl",Vector3(1.36,1.05,1.04))
	_material("bamboo_wall_02","",Vector3(1.,1.05,1.07))
	var coal=StandardMaterial3D.new()
	coal.cull_mode=BaseMaterial3D.CULL_DISABLED
	coal.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	coal.albedo_color=Color("fc6137")
	_mats.append(coal)
	_reset()
