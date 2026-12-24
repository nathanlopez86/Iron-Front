extends SceneTree
const Trial=preload("../scripts/crucible.gd")
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")
var g

func _init():
	run.call_deferred()

func snap(name):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://trial-"+name+".png")

func run():
	var t=Trial.new()
	for h in 3:
		for i in 5:
			var opts=t.offers(h)
			assert(opts.size()==3 and opts==t.offers(h))
			for pick in opts:
				assert(pick.power not in t.state(h).powers)
			t.start(h,0)
			t.finish(true,10.)
		assert(t.state(h).clears==1 and t.state(h).best==50.)
	t.state(0).powers=[1,2,3,5]
	t.start(0,0)
	t.active.power=8
	var a=A.new(F.DEFAULT,false)
	t.outfit(a)
	var u=a.troops[0]
	u.hp=10.
	assert(a.cast(2,Vector2.ZERO,[u]))
	assert(u.hp>10 and u.guard>0 and u.boost>0)
	var foe=a.troops.back()
	foe.pos=u.pos+Vector2.RIGHT
	foe.focus=u
	a.tick(1./30)
	assert(foe.exposed>0)
	t.state(0).powers=[0,7]
	a.energy=100
	a.cast(1,Vector2.ZERO,[u])
	assert(a.hazards.size()==2 and a.hazards[1].power==19.5)
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://crucible-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	g.trial_page()
	await snap("start")
	g.launch_trial(1)
	assert(g.staging and g.sim.trial!=null)
	g.forge()
	assert(g.crucible.state(0).powers.is_empty() and g.mode==0 and g.mission==0)
	for stage in 5:
		g.trial_page()
		if stage==4: await snap("final")
		g.launch_trial(stage%3)
		g.start_combat()
		if stage==4:
			assert(g.sim.regicide)
			var lord=g.sim.troops[g.rows.size()]
			lord.hp=lord.max_hp*.49
			g._physics_process(.1)
			assert(g.crucible.burst and not g.sim.hazards.is_empty())
			await snap("combat")
		g.sim.winner=0
		g.finish_sortie()
		assert(g.page=="report" and g.war.stage==0 and g.mission==0)
		if stage==1:
			g.trial_page()
			g.launch_trial(0)
			g.start_combat()
			g.sim.winner=1
			g.finish_sortie()
			var cfg=ConfigFile.new()
			assert(cfg.load(g.SAVE)==OK)
			var loaded=Trial.new()
			loaded.read(cfg)
			assert(loaded.state(0).powers.size()==2 and loaded.state(0).losses==1)
			assert(loaded.offers(0)==g.crucible.offers(0))
		await process_frame
	assert(g.crucible.state(0).clears==1 and g.crucible.state(0).last.size()==5)
	await snap("report")
	g.trial_page()
	g.trial_archive()
	await snap("archive")
	var pin=g.crucible.state(0).last[2]
	g.pin_power(pin)
	var choices=g.crucible.offers(0)
	assert(choices[0].power==pin and choices[1].power!=pin and choices[2].power!=pin)
	g.forge()
	await create_timer(.5).timeout
	print("Draft persistence, effects, boss phase, campaign isolation and settlement passed")
	quit()
