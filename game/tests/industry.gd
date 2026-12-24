extends SceneTree

const I=preload("../scripts/industry.gd")
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")

func _init():
	run.call_deferred()

func run():
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://industry-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	for house in 3:
		g.long_war()
		g.start_combat()
		var a=g.sim
		var f=a.industry
		assert(f.house==house and not f.enqueue(a,0))
		var count=g.allies.size()
		g.selected=[g.allies[1]]
		g.order(I.SOURCES[0] if house!=2 else a.command.sites[0].pos,null)
		for u in a.troops:
			if u.team:
				u.hold=true
		a.next_barrage=INF
		for tick in 1200:
			g._physics_process(1./30)
			if f.stock>=f.price(1):
				break
		print("House ",house," earned ",f.stock," at ",a.elapsed)
		assert(f.stock>=f.price(1))
		var credit=f.stock
		g.buy_unit(1)
		assert(f.jobs.size()==1)
		g.cancel_unit()
		assert(is_equal_approx(f.stock,credit))
		g.buy_unit(1)
		g.pause()
		var remaining=f.jobs[0].time
		g._physics_process(1.)
		assert(f.jobs[0].time==remaining)
		g.pause()
		for tick in 350:
			g._physics_process(1./30)
			if f.built: break
		assert(f.built==1 and g.allies.size()==count+1)
		assert(g.allies.back().row==g.rows[1])
		g.select_all()
		assert(g.selected.size()==count+1)
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("user://factory%d.png"%house)
		g.allies[0].hp=0
		f.stock=500
		g.buy_unit(0)
		for tick in 380: g._physics_process(1./30)
		assert(g.allies.size()==count+1 and g.allies[0].get("recruit",false))
		assert(a.troops[0].hp<=0)
		a.score[0]=I.GOAL
		g._physics_process(.03)
		assert(g.page=="report" and g.report.records.size()==count)
		assert(not g.war.xp.has(-1))
		g.forge()
		assert(g.mode==0)
		g.switch_house()
		await process_frame
	await create_timer(.45).timeout
	print("Extraction, construction, replacement and career checks passed")
	quit()
