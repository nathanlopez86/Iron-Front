extends SceneTree
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")
var video=false
var shots=false

func _init():
	run.call_deferred()

func snap(tag):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+tag+".png")

func run():
	video="--video" in OS.get_cmdline_user_args()
	shots="--shots" in OS.get_cmdline_user_args()
	var game=load("res://front.tscn").instantiate()
	game.SAVE="user://destruction-qa.cfg"
	ConfigFile.new().save(game.SAVE)
	root.add_child(game)
	game.set_physics_process(false)
	game.toggle_gore()
	var check=ConfigFile.new()
	assert(check.load(game.SAVE)==OK and not check.get_value("visuals","gore"))
	game.deploy()
	var fx=game.aftermath
	fx.remains(game.sim.troops.back(),Vector3.ZERO)
	assert(fx.marks.all(func(item):return not item[2]))
	game.forge()
	game.toggle_gore()
	game.free_battle(2)
	game.deploy()
	fx=game.aftermath
	fx.rng.seed=495
	var a=game.sim
	var rock=Vector2i(-6,-4)
	assert(a.free_cell(Vector2(rock))==null)
	assert(a.cast(1,Vector2(rock),[]))
	game.cam.size=12
	game.pan(Vector2(-4,-2.6))
	for i in a.troops.size():
		var u=a.troops[i]
		u.pos=Vector2(-8 if not u.team else 1,-2.5+2.5*(i%5))
		u.node.position=game.point(u.pos)
		u.hold=true
	a.troops[5].pos=Vector2(-4,-3)
	a.troops[5].hp=20
	a.troops[6].pos=Vector2(-2,-0.4)
	a.troops[6].hp=19
	a.troops[1].hp=12
	for frame in 144:
		for tick in 3:
			game._physics_process(1.0/72)
		if video:
			await snap("ruin%04d"%frame)
		elif shots and frame in [20,34,46,83,140]:
			await snap("blast%d"%frame)
		elif frame%6==0:
			await process_frame
	assert(not game.towers.has(rock))
	assert(a.free_cell(Vector2(rock))!=null)
	assert(fx.marks.any(func(item):return item[2]))
	assert(fx.bodies.size()>=1)
	for j in 80:
		fx.mark(Vector3.ZERO,1,true)
	assert(fx.marks.size()==fx.MAX_MARKS)
	assert(A.new(F.DEFAULT).free_cell(Vector2(rock))==null)
	game.forge()
	await create_timer(0.4).timeout
	print("Destruction, cover, effect limits and gore settings passed")
	quit()
