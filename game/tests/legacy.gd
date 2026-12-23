extends SceneTree
const L=preload("../scripts/legacy.gd")
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")
var g
func _init():
	run.call_deferred()
func snap(tag):
	if "--shots" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://legacy-"+tag+".png")

func click(fragment):
	for n in g.ui.get_children():
		if n is Button and fragment in n.text and not n.disabled:
			n.pressed.emit()
			return
	assert(false,fragment)

func run():
	g=load("res://front.tscn").instantiate()
	g.SAVE="user://legacy-test.cfg"
	var cfg=ConfigFile.new()
	cfg.set_value("war","xp",{0:123})
	cfg.save(g.SAVE)
	root.add_child(g)
	g.set_physics_process(false)
	var l=g.legacy
	assert(not l.craft(0,6) and g.war.xp[0]==123)
	click("BLOODLINES")
	click("Appoint")
	click("Trim")
	assert(l.leader[0]==0)
	click("Boss hunts")
	await snap("hunts")
	for i in 3:
		g.launch_hunt(i)
		g.start_combat()
		var a=g.sim
		var boss=a.troops[g.rows.size()]
		assert(F.house(boss.row)==i and boss.warden)
		await snap("rival"+str(i))
		boss.hp=100
		g._physics_process(.01)
		assert(l.burst)
		if i==0: assert(a.hazards.size()==5)
		if i==1: assert(boss.hp>=170)
		if i==2: assert(a.troops.back().guard>0)
		a.direct_kill(a.troops[0],boss)
		boss.hp=0
		g._physics_process(.01)
		assert(l.trophies[i]==1 and l.stock[i]==7 and g.war.stage==0)
		g.finish_sortie()
		assert(l.stock[i]==7)
		click("Return to hunts")
	click("Service records")
	assert(l.logbook(0).chiefs==3)
	await snap("records")
	click("Fabricator")
	g.craft_part(6)
	assert(l.owner(6)==0 and l.stock[0]==1)
	g.pick_record(1)
	g.craft_part(6)
	assert(l.owner(6)==1 and l.stock[0]==1)
	await snap("gear")
	click("Research")
	g.study(2)
	assert(l.research[0]==0)
	g.study(0)
	g.study(1)
	assert(l.insight[0]==2)
	await snap("research")
	assert(cfg.load(g.SAVE)==OK)
	var saved=L.new()
	saved.read(cfg)
	assert(saved.owner(6)==1 and saved.trophies==[1,1,1] and saved.leader[0]==0)
	g.hall(3)
	g.launch_hunt(1)
	g.start_combat()
	g.sim.winner=1
	g.finish_sortie()
	assert(l.scars[1]==1)
	g.hall(3)
	g.launch_hunt(-1)
	g.start_combat()
	var xp=g.war.xp.duplicate()
	g.sim.winner=0
	g.finish_sortie()
	assert(g.page=="forge" and xp==g.war.xp and l.logbook(0).battles==4)
	g.hall(3)
	click("Endless survival")
	g.start_combat()
	for wave in 2:
		for u in g.sim.troops:
			if u.team: u.hp=0
		g._physics_process(.016)
		assert(g.sim.intermission and g.sim.cleared==wave+1)
		await snap("break")
		if wave==0:
			click("Hold the line")
			g._physics_process(.016)
			assert(g.sim.troops.back().pos.x<0)
		else:
			click("Extract with victory")
	assert(l.waves[0]==2 and g.page=="report" and g.report.alloy==4)
	g.forge()
	await create_timer(.3).timeout
	print("Hunts, traits, crafting, research, practice and save checks passed")
	quit()
