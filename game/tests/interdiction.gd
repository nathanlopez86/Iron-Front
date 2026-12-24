extends SceneTree
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")
const I=preload("../scripts/industry.gd")

func _init():
	run.call_deferred()

func run():
	var a=A.new(F.DEFAULT,false,0,false,{},-1,0,true)
	var f=I.new(F.DEFAULT,{})
	a.industry=f
	var foe=a.troops.back()
	for i in 2:
		a.troops[i].pos=I.DEPOTS[i]
	foe.pos=I.DEPOTS[0]
	for t in 100:
		f.update_front(a,1./30)
	assert(f.raids==1 and f.stock==35 and f.downtime[0]==0.)
	foe.pos=foe.spawn
	for t in 100:
		f.update_front(a,1./30)
	assert(f.raids==2 and f.stock==70 and f.supply==0.)
	foe.hp=0
	foe.return_time=0
	a.reinforce(1.)
	assert(foe.hp==0)
	for i in 2: a.troops[i].pos=a.troops[i].spawn
	for t in 60:
		f.update_front(a,1.)
		a.reinforce(1.)
	assert(foe.hp>0 and f.replacements==1)
	var site=a.command.sites[f.bounty]
	site.owner=0
	site.pressure=2
	a.elapsed=f.deadline
	f.update_front(a,.01)
	assert(f.claimed==0)
	for i in 2:
		site=a.command.sites[f.bounty]
		site.owner=0
		site.pressure=0
		a.elapsed=f.deadline
		f.update_front(a,.01)
	assert(f.tokens==2)
	a.troops[0].hp=10.
	assert(f.spend(a,false) and f.stock==130 and a.troops[0].hp>10)
	assert(f.spend(a,true) and a.shells==2 and not f.spend(a,true))
	f.rally=2
	assert(f.enqueue(a,0))
	f.update(a,15)
	assert(f.arrivals[0].goal==a.command.sites[2].pos and f.arrivals[0].engage)
	var g=load("res://front.tscn").instantiate()
	g.SAVE="user://escape-test.cfg"
	ConfigFile.new().save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	g.free_battle(2)
	g.deploy()
	var runner=g.allies[1]
	g.selected=[runner]
	g.sim.hazards.append({team=1,pos=runner.pos,time=1.1,radius=3.2})
	g.sprint(runner.pos+Vector2(5,0))
	var dest=runner.goal
	g.sprint(Vector2.ZERO)
	assert(runner.goal==dest)
	for t in 36: g._physics_process(1./30)
	assert(g.sim.evasions==1 and runner.hp==runner.max_hp)
	g.leave_field()
	assert(g.paused and g.page=="withdraw")
	g.ui.get_child(-1).canceled.emit()
	assert(g.page=="battle" and not g.paused)
	g.forge()
	await create_timer(.5).timeout
	print("Depots, disruption, field bonuses, rally, evasion and return passed")
	quit()
