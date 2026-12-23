extends SceneTree

const F=preload("../scripts/forge.gd")
const C=preload("../scripts/career.gd")
const A=preload("../scripts/arena.gd")

func _init():
	run.call_deferred()

func run():
	var app=load("res://front.tscn")
	var game=app.instantiate()
	game.SAVE="user://war-test.cfg"
	ConfigFile.new().save(game.SAVE)
	root.add_child(game)
	game.set_physics_process(false)
	game.deploy()
	for unit in game.sim.troops:
		if unit.team:
			unit.hp=0
	game._physics_process(1.0/60)
	assert(game.page=="battle" and game.war.stage==0)
	game.sim.elapsed=A.CENTER_OPEN
	for i in 3:
		game.sim.troops[i].pos=game.sim.deposits[i].pos
		game.sim.deposits[i].progress=1.99
	game._physics_process(1.0/60)
	assert(game.page=="report" and game.war.stage==1)
	var xp=game.war.xp[0]
	game.finish_sortie()
	assert(xp==game.war.xp[0])
	game.workshop()
	game.train(1)
	game.train(2)
	assert(game.war.talents[0]==[1])
	game.map_page()
	game.choose_doctrine(1)
	game.contract(1)
	game.deploy()
	assert(game.sim.troops[0].max_hp==176)
	for unit in game.sim.troops:
		if unit.team:
			unit.hp=0
	game._physics_process(1.0/60)
	assert(game.page=="battle")
	game.sim.score[0]=29.99
	game.sim.troops[0].pos=game.sim.center
	game._physics_process(1.0/60)
	game.arm(0)
	assert(game.war.shards==2 and game.war.equipped[0]==0)
	game.forge()
	game.queue_free()
	await process_frame
	game=app.instantiate()
	game.SAVE="user://war-test.cfg"
	root.add_child(game)
	assert(game.war.stage==2 and game.mission==2 and game.war.equipped[0]==0)
	game.deploy()
	assert(game.sim.troops[0].max_hp==140)
	game.forge()
	game.queue_free()
	await process_frame
	var career=C.new()
	for mission in 6:
		for army in [F.DEFAULT,F.BROOD]:
			var mode=C.MISSIONS[mission][1]
			var sim=A.new(army,mode==1,0,mode==0,{},mission)
			for i in army.size():
				career.apply_to(sim.troops[i],i)
			for j in 5401:
				if j%300==0:
					var group=sim.troops.filter(func(u):return u.team==0 and u.hp>0)
					var enemy=sim.troops.filter(func(u):return u.team==1 and u.hp>0)
					if enemy.size():
						sim.cast(1,enemy[0].pos,group)
				sim.tick(1.0/30)
				if sim.winner>=0:
					break
			print("Operation ",mission," organic ",F.organic(army[0])," result ",sim.winner," after ",sim.elapsed)
			assert(sim.winner>=0)
		var dummy=A.new(F.DEFAULT)
		for i in F.DEFAULT.size():
			career.apply_to(dummy.troops[i],i)
		assert(career.resolve(dummy.troops,true,mission,0).advance)
	assert(career.stage==6)
	assert(career.shards==14)
	var poor=C.new()
	assert(not poor.use_relic(0,1) and poor.shards==0 and poor.owned.is_empty())
	for i in 5:
		career.resolve([],true,-1,0)
	for i in 6:
		assert(career.use_relic(0,i))
		assert(career.use_relic(1,i))
		assert(not career.equipped.has(0))
	var seeker=A.new(F.DEFAULT,false,0,true)
	seeker.troops[0].stance=3
	for frame in 390:
		seeker.tick(1.0/60)
	assert(seeker.collected>0)
	var expert=C.new()
	expert.xp[0]=600
	for skill in 3:
		assert(expert.learn(0,skill))
	assert(not expert.learn(0,3))
	for skill in 3:
		assert(expert.learn(0,skill))
	assert(expert.points(0)==0)
	print("War tests passed")
	quit()
