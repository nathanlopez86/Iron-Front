extends SceneTree
const M=preload("../scripts/marches.gd")
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
var g
func _init():
	run.call_deferred()

func snap(tag):
	if "--shots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://march-"+tag+".png")

func click(fragment):
	for n in g.ui.get_children():
		if n is Button and not n.disabled and fragment in n.text:
			n.pressed.emit()
			return
	assert(false,fragment)

func run():
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://march-qa.cfg"
	var c=ConfigFile.new()
	c.set_value("marches","map_seed",53)
	c.save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	var m=g.march
	var first=m.sites.duplicate(true)
	click("BATTLES")
	click("MARCHES")
	assert(not m.open(6))
	g.inspect_site(6)
	g.enter_march()
	assert(g.page=="march")
	for i in [0,1]:
		g.inspect_site(i)
		click("Plan assault")
		assert(g.staging)
		g.choose_bid(0)
		g.start_combat()
		g.sim.winner=0
		g.finish_sortie()
		g.finish_sortie()
		assert(m.taken(i) and not m.open(i) and g.war.stage==0)
		click("Return to front")
	assert(m.seals==5 and m.open(6) and not g.war.honors())
	await snap("map")
	click("FIELD MANUAL")
	click("Buy & equip")
	assert(m.seals==3 and m.equipped[0]==0)
	await snap("manual")
	var cfg=ConfigFile.new()
	assert(cfg.load(g.SAVE)==OK)
	var load_m=M.new()
	load_m.read(cfg)
	assert(load_m.sites==first and load_m.held==3 and load_m.equipped==[0,-1,-1])
	click("Return to the Marches")
	click("Plan assault")
	g.cycle_support()
	assert(m.support==1 and m.seals==3)
	g.cycle_support()
	g.cycle_support()
	g.cycle_support()
	assert(m.support==0)
	g.start_combat()
	var a=g.sim
	var ally=a.troops[0]
	ally.hp=10
	g._physics_process(0.02)
	assert(ally.hp==28 and a.escort_return and a.regicide)
	await snap("capital")
	a.winner=1
	g.finish_sortie()
	assert(m.seals==3 and m.held==3)
	click("Return to front")
	click("Plan assault")
	g.start_combat()
	a=g.sim
	var lord=a.troops[g.rows.size()]
	assert(lord.warden)
	lord.hp=0
	g._physics_process(0.02)
	assert(a.winner==0 and m.serial==1 and m.held==0 and m.crowns==[1,0,0])
	assert(m.sites!=first and m.seals==16 and g.mission==0)
	g.forge()
	g.switch_house()
	g.march_page()
	g.manual_page()
	g.toggle_plan(0)
	assert(m.seals==16 and m.equipped==[0,0,-1])
	g.forge()
	g.deploy()
	assert(g.sim.plan==0)
	g.forge()
	await create_timer(.4).timeout
	print("Marches routes, prizes, cross-faction manuals, saves and regicide passed")
	quit()
