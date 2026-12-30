extends SceneTree
const Frontier=preload("../frontier.gd")
const Model=preload("../valley_life.gd")
class Clearing extends Node3D:
	var crowd=preload("../world/people.gd").new()
	var eye=Camera3D.new()
	var lantern=OmniLight3D.new()
	var location=Vector2.ZERO
	var time=0.
	var yaw=0.
	var pitch=0.
	var step=0.
	var bob=0.
	func at(p): return Vector3(p.x,0,p.y)
	func can_walk(_p,_r): return true
	func update_eye(_dt):
		eye.position=at(location)+Vector3.UP*1.62
		eye.rotation=Vector3(pitch,yaw,0.)
	func _ready():
		add_child(crowd)
		add_child(eye)
		add_child(lantern)

var duel=Frontier.new()
var model=Model.new()
var world=Clearing.new()
var started=0
var deaths=0
func _init(): run.call_deferred()
func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	return duel.input_event(e)

func fight(assist):
	for frame in 2400:
		if not duel.active: return frame
		if assist and duel.cooldown<=0.:
			if duel.opening>0: key(KEY_SPACE)
			elif duel.winding_up and duel.timing<.3: key(KEY_Q)
		duel.step(1./60.)
	assert(false,"Duel should finish")
	return -1

func run():
	root.add_child(world)
	root.add_child(duel)
	duel.setup(world,model)
	duel.started.connect(func(): started+=1)
	duel.died.connect(func(): deaths+=1)
	assert(not key(KEY_F))
	world.location=Vector2(6,-40)
	key(KEY_F)
	assert(duel.active and started==1)
	key(KEY_SPACE)
	assert(duel.resolve==100)
	fight(false)
	assert(deaths==1 and not duel.active)
	key(KEY_T)
	fight(false)
	assert(deaths==1 and not duel.active)
	key(KEY_T)
	var staff=fight(true)
	assert(model.amount("grain")==0 and deaths==1 and duel.wounds==100)
	key(KEY_F)
	key(KEY_R)
	assert(not duel.active)
	key(KEY_F)
	world.location.y=-25
	duel.step(.1)
	assert(not duel.active)
	world.location.y=-34
	key(KEY_F)
	fight(true)
	assert(model.amount("grain")==7 and model.s.duels==1 and deaths==1)
	model.s.made.append_array(["axe","shoes"])
	key(KEY_F)
	var axe=fight(true)
	assert(axe<staff and model.amount("grain")==14 and model.s.duels==2)
	print("Frontier combat passed. Staff vs axe duration (frames): ",staff," / ",axe)
	duel.queue_free()
	await process_frame
	world.queue_free()
	await create_timer(.50).timeout
	quit()
