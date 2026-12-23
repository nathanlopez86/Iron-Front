extends SceneTree
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")

func _init():
	run.call_deferred()

func run():
	assert(F.valid(F.COURT) and not F.valid([F.COURT[0],F.DEFAULT[1]]))
	var cfg=ConfigFile.new()
	cfg.set_value("war","assignments",[[1,0,2,3,4,5,6,7],range(8,16)])
	cfg.set_value("war","xp",{1:125})
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://court-test.cfg"
	cfg.save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	assert(g.pilot(0)==1 and g.war.xp[1]==125)
	g.switch_house()
	g.switch_house()
	assert(g.pilot(0)==16 and g.rows==F.COURT)
	g.cycle(4)
	g.save_army()
	g.switch_house()
	assert(g.pilot(0)==1)
	g.load_army()
	assert(g.pilot(0)==16 and g.rows[0][4]==1)
	g.workshop()
	g.forge()
	g.free_battle(2)
	g.deploy()
	var a=g.sim
	var foe=a.troops[4]
	var h=g.allies[1]
	var rector=g.allies[0]
	foe.pos=h.pos+Vector2.RIGHT*2
	assert(a.command.signature(a,rector))
	assert(foe.stun>0 and rector.guard>0)
	foe.hp=20
	assert(a.command.signature(a,h))
	assert(foe.hp<1 and h.boost>0 and h.kills==1)
	h.hp=50
	a.direct_kill(rector)
	assert(h.hp==70)
	g._physics_process(0.05)
	g.forge()
	g.switch_house()
	g.map_page()
	g.toggle_enemy()
	g.free_battle(2)
	g.deploy()
	assert(g.sim.troops.back().row[0]==6)
	for tick in 5401:
		g.sim.tick(1.0/30)
		if g.sim.winner>=0:
			break
	assert(g.sim.winner>=0)
	g.forge()
	for i in 6:
		var battle=A.new(F.COURT,i in [1,4],i,i in [0,3],{},i)
		for tick in 5402:
			battle.tick(1.0/30)
			if battle.winner>=0:
				break
		assert(battle.winner>=0)
	await create_timer(0.4).timeout
	print("Court roster migration, armory, signatures, AI and six campaign simulations passed")
	quit()
