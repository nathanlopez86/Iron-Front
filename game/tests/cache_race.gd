extends SceneTree
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")

func _init():
	run.call_deferred()

func run():
	var a=A.new(F.DEFAULT,false,0,true)
	a.next_barrage=999
	for u in a.troops:
		u.hold=true
		u.goal=null
		if u.team:
			u.hp=0
	for i in 3:
		a.troops[i].goal=a.deposits[i].pos
	for i in 510:
		a.tick(1./30)
	assert(a.collected==2 and a.winner==-1)
	for i in 100:
		a.tick(1./30)
	assert(a.collected==3 and a.winner==0)
	var game=load("res://front.tscn").instantiate()
	game.SAVE="user://race-test.cfg"
	ConfigFile.new().save(game.SAVE)
	root.add_child(game)
	game.set_physics_process(false)
	for active in [false,true]:
		game.prepare()
		game.start_combat()
		a=game.sim
		assert(a.salvage)
		if active:
			for i in game.allies.size():
				game.selected=[game.allies[i]]
				game.order(a.deposits[mini(i,2)].pos,null)
		for tick in 5402:
			if active and tick==240:
				game.select_all()
				game.order(Vector2.ZERO,null)
			if active and tick%30==0:
				var enemies=a.troops.filter(func(u):return u.team and u.hp>0)
				if enemies.size():
					a.cast(1,enemies[0].pos,game.allies)
			a.tick(1./30)
			if a.winner>=0:
				break
		print("Orders ",active," score ",a.collected," vs ",a.stolen," at ",a.elapsed," result ",a.winner)
		assert(a.winner==(0 if active else 1))
		game.forge()
		await process_frame
	await create_timer(.5).timeout
	quit()
