extends SceneTree

const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")

func _init():
	run.call_deferred()

func run():
	assert(F.valid(F.BROOD))
	for frame in 7:
		for gun in 3:
			for armor in 2:
				for core in 2:
					for spec in F.MODULES.size():
						var row=[frame,gun,armor,core,spec]
						assert(F.valid([row]))
						var unit=F.build(row,0,Vector2.ZERO,[3,3,3])
						assert(unit.max_hp>=F.FRAMES[frame].hp+30)
						assert(unit.arm.hit>F.weapon(row).hit)
	var game=load("res://front.tscn").instantiate()
	game.SAVE="user://salvage-test.cfg"
	ConfigFile.new().save(game.SAVE)
	root.add_child(game)
	game.set_physics_process(false)
	game.ore=0
	game.ranks={}
	game.switch_house()
	game.cycle(4)
	assert(F.total(game.rows)==600)
	game.save_army()
	game.switch_house()
	game.load_army()
	assert(game.rows[0][4]==1 and F.organic(game.rows[0]))
	game.deploy()
	assert(game.sim.salvage and not F.organic(game.sim.troops.back().row))
	var a=game.sim
	for i in 3:
		game.selected=[a.troops[i]]
		game.order(a.deposits[i].pos,null)
	for i in 720:
		game._physics_process(1.0/60)
		if a.winner>=0:
			break
	assert(game.ore>=2)
	assert(game.ore==a.collected+(game.report.alloy if a.winner>=0 else 0))
	var earned=game.ore
	game.forge()
	game.upgrade(0)
	assert(game.ore==earned-2)
	game.ore=2
	game.upgrade(0)
	assert(game.ranks[3][0]==1)
	var cfg=ConfigFile.new()
	assert(cfg.load(game.SAVE)==OK)
	assert(cfg.get_value("career","ore")==earned-2)
	assert(cfg.get_value("career","ranks")[3][0]==1)
	game.deploy()
	assert(game.sim.troops[0].max_hp==180)
	game.forge()
	var sim=A.new(F.DEFAULT,false,0,true)
	# Isolate the uncontested capture rule from the new center sentry.
	for defender in sim.troops.slice(F.DEFAULT.size()):
		defender.goal=null
		defender.hold=true
	for i in 3:
		sim.troops[i].pos=sim.deposits[i].pos
		sim.troops[i].hold=true
	sim.elapsed=A.CENTER_OPEN
	sim.next_barrage=100.
	for i in 125:
		sim.tick(1.0/60)
	assert(sim.collected==3 and sim.winner==0)
	print("588 loadouts, salvage, persistence and extraction passed")
	await create_timer(0.5).timeout
	quit()
