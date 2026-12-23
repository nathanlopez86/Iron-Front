extends SceneTree
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")
func _init():
	run.call_deferred()

func run():
	var view="--shots" in OS.get_cmdline_user_args()
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://command-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	g.map_page()
	g.honors_page()
	assert(g.war.honors()==0)
	g.set_charter(1)
	assert(g.war.charter==0)
	g.map_page()
	if view:
		await capture("operations")
	g.free_battle(3)
	g.prepare()
	g.preset(1)
	g.choose_bid(2)
	g.choose_bid(1)
	g.choose_bid(2)
	assert(g.staging and g.sim.conquest)
	g._physics_process(0.1)
	assert(g.sim.elapsed==0)
	if view:
		await capture("deployment")
	g.start_combat()
	g.select_card(0)
	g.order(Vector2(-2,-7),null)
	g.select_card(1)
	g.order(Vector2.ZERO,null)
	g.select_card(2)
	g.order(Vector2(2,7),null)
	for i in 420:
		g._physics_process(1.0/60)
		if i%60==0:
			await process_frame
	if view:
		await capture("dominion")
	g.sim.troops[0].hp=10
	g.select_card(0)
	g.rescue()
	assert(g.sim.command.contingency and g.selected[0].hp>10)
	g.select_card(1)
	g.sim.troops.back().pos=g.selected[0].pos+Vector2.ONE
	g.use_skill()
	assert(g.sim.command.casts==1)
	g.use_skill()
	assert(g.sim.command.casts==1)
	g.sim.score[0]=60
	g._physics_process(0.02)
	assert(g.page=="report" and g.war.medals["Dominion"]==4)
	assert(g.war.shards==2)
	assert(g.war.honors()==1)
	g.set_charter(1)
	assert(g.war.charter==1)
	var custom=A.new(F.DEFAULT)
	g.war.apply_charter(custom)
	assert(custom.energy==45 and custom.troops[0].boost==4)
	if view:
		await capture("report")
	g.forge()
	await process_frame
	var a=A.new(F.DEFAULT,false,0,false,{},-1,0,true)
	for u in a.troops:
		u.hold=true
		u.arm.reach=0
	a.troops[0].pos=a.command.sites[0].pos
	for i in 160:
		a.tick(1.0/60)
	assert(a.command.captures==1 and a.score[0]>0)
	a.troops.back().pos=a.troops[0].pos
	var before=a.score[0]
	a.tick(0.1)
	assert(a.score[0]==before)
	for kind in 5:
		var actor=F.build([kind,0,0,0],0,Vector2.ZERO)
		var foe=F.build([1,0,0,0],1,Vector2.ONE)
		actor.hp-=10
		a.troops=[actor,foe]
		assert(a.command.signature(a,actor))
		assert(not a.command.signature(a,actor))
		match kind:
			0: assert(foe.exposed==6)
			1: assert(foe.stun==2)
			2: assert(foe.stun==2 and foe.exposed==2)
			3: assert(foe.venom>0)
			4: assert(actor.hp==actor.max_hp)
	var b=A.new(F.DEFAULT,false)
	var c=b.command
	var ally=b.troops[0]
	var rival=b.troops.back()
	ally.pos=Vector2(-2,0)
	rival.pos=Vector2.ZERO
	assert(c.amplify(ally,rival)==1.0)
	b.troops[1].pos=Vector2(2,0)
	assert(c.amplify(b.troops[1],rival)>1.3)
	assert(c.flanks==1 and c.combo_count(b)==1)
	assert(not c.commit(b,false))
	c.earn(100)
	ally.hp=20
	assert(c.commit(b,false) and ally.hp>20 and ally.guard==3)
	assert(not c.commit(b,true))
	var d=A.new(F.DEFAULT,false)
	d.command.earn(100)
	d.troops[0].reuse=17
	assert(d.command.commit(d,true) and d.troops[0].reuse==0 and d.troops[0].boost==6)
	var recovery=A.new(F.DEFAULT,false,0,false,{},-1,0,true)
	for unit in recovery.troops:
		unit.hp=0
	for step in 275:
		recovery.tick(1.0/30)
	assert(recovery.winner==-1 and recovery.troops[0].hp>0 and recovery.troops[0].losses==1)
	print("Command checks passed")
	await create_timer(0.4).timeout
	quit()

func capture(name):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://"+name+".png")
