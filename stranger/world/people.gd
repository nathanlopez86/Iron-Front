extends Node3D

# The figures and conversation portraits share the same hand-selected atlas
# regions. Body crops leave room for irregular silhouettes and tool handles.
const SHEETS = [
	preload("res://world/folk/artisans.png"),
	preload("res://world/folk/market.png"),
	preload("res://world/folk/villagers.png"),
	preload("res://world/folk/fields.png"),
	preload("res://world/folk/woods.png")
]
const DRAW = preload("res://world/folk/villager.gdshader")
const SHADOW = preload("res://world/folk/contact.gdshader")
const ROLES = ["carpenter","leather","potter","elder","farmer","trader","worker","healer"]
# Left bound, right bound, top, shoe level, face center X, stature, portrait width.
const PEOPLE = [
	[65,525,0,720,322,1.77,266],
	[651,991,5,719,801,1.63,256],
	[1157,1490,8,719,1312,1.57,255],
	[1640,2070,0,718,1834,1.75,278],
	[12,425,5,881,208,1.62,305],
	[430,836,0,881,611,1.74,322],
	[838,1330,0,882,1092,1.83,328],
	[1351,1774,5,881,1534,1.67,328],
	[54,455,0,717,299,1.74,246],
	[618,988,4,717,807,1.63,266],
	[1141,1540,0,717,1317,1.62,265],
	[1632,2049,0,717,1855,1.73,268],
	[1,445,0,881,258,1.78,305],
	[457,871,1,881,634,1.66,326],
	[877,1300,5,881,1082,1.61,322],
	[1306,1773,10,881,1515,1.69,326],
	[1,441,0,880,252,1.70,321],
	[448,866,2,880,676,1.65,318],
	[874,1324,5,880,1093,1.62,324],
	[1325,1773,1,880,1510,1.83,319]
]
var sunlight := 1.0
var materials: Array[ShaderMaterial] = []
var contact: ShaderMaterial

func daylight(sun:float):
	var next=clampf(sun,0.,1.)
	if abs(sunlight-next)<0.004:
		return
	sunlight=next
	for material in materials:
		material.set_shader_parameter("sunlight",sunlight)

func index_for(role:String,variant:int):
	var index=ROLES.find(role)
	return index if index>=0 else 8+posmod(variant,12)

func portrait(role:String,variant:int=0)->Texture2D:
	var index=index_for(role,variant)
	var p=PEOPLE[index]
	var art=AtlasTexture.new()
	art.atlas=SHEETS[index>>2]
	art.region=Rect2(p[4]-0.5*p[6],p[2],p[6],p[6])
	art.filter_clip=true
	return art

func place(role:String,at:Vector3,variant:int=0)->Node3D:
	var index=index_for(role,variant)
	var p=PEOPLE[index]
	var node=Node3D.new()
	node.position=at
	node.name=role.capitalize()
	add_child(node,true)
	var art=SHEETS[index>>2]
	var resolution=Vector2(art.get_size())
	var ratio=float(p[1]-p[0])/(p[3]-p[2])
	var height=p[5]
	var general=index>=8
	if general:
		height*=1.0+0.045*sin(0.79*variant)
	var body=MeshInstance3D.new()
	body.name="Villager"
	node.add_child(body)
	var quad=QuadMesh.new()
	quad.size=Vector2(ratio*height,height)
	quad.center_offset=Vector3(0,height*.5,0)
	body.mesh=quad
	body.extra_cull_margin=1.2
	var mat=ShaderMaterial.new()
	mat.shader=DRAW
	mat.set_shader_parameter("atlas",art)
	mat.set_shader_parameter("start",Vector2(p[0],p[2])/resolution)
	mat.set_shader_parameter("extent",Vector2(p[1]-p[0],p[3]-p[2])/resolution)
	mat.set_shader_parameter("sunlight",sunlight)
	mat.set_shader_parameter("phase",at.x*.43+at.z*.67)
	if general:
		mat.set_shader_parameter("mirror",posmod(variant,24)>=12)
		mat.set_shader_parameter("dye",sin(variant*1.51)*0.14)
	body.material_override=mat
	materials.append(mat)
	if not contact:
		contact=ShaderMaterial.new()
		contact.shader=SHADOW
	var shadow=MeshInstance3D.new()
	shadow.name="Footshade"
	node.add_child(shadow)
	shadow.position.y=0.025
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var spot=PlaneMesh.new()
	spot.size=Vector2(.97,.90)
	shadow.mesh=spot
	shadow.material_override=contact
	return node
