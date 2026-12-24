extends SceneTree
func _init():
	run.call_deferred()

func run():
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://skirmish-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	assert(g.page=="battles")
	for h in 3:
		g.skirmish()
		var a=g.sim
		var f=a.industry
		assert(f.house==h and g.selected.size()==1 and a.troops.size()==2)
		assert(not g.powers[0].visible and not g.dash_button.visible)
		assert(not f.enqueue(a,0))
		g.construct()
		assert(f.remaining==6 and not f.construct())
		for frame in 240: g._physics_process(1./30)
		print("Faction ",h," gathered ",f.stock)
		assert(f.tier==1 and f.stock>5 and g.dash_button.visible)
		while f.stock<40 and a.elapsed<31: g._physics_process(1./30)
		g.construct()
		assert(f.remaining>0)
		for frame in 280: g._physics_process(1./30)
		assert(f.tier==2 and not f.available(0) and f.available(1))
		assert(g.powers[0].visible and not g.powers[1].visible)
		while f.stock<f.price(1) and a.elapsed<55: g._physics_process(1./30)
		assert(f.enqueue(a,1))
		while a.elapsed<48: g._physics_process(1./30)
		assert(f.built>0 and a.troops.any(func(u):return u.team))
		f.stock+=110
		g.construct()
		for frame in 490: g._physics_process(1./30)
		assert(f.tier==3 and f.available(0) and g.powers[1].visible)
		assert(g.structures.size()==3)
		a.score[0]=300
		g._physics_process(.1)
		assert(g.page=="report" and g.report.records.size()==1)
		g.return_to_play()
		g.cycle_side()
		await process_frame
	await create_timer(.5).timeout
	print("All faction build orders passed")
	quit()
