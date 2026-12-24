extends Node3D
const Menus=preload("menus.gd")
const Career=preload("career.gd")
const Rift=preload("expedition.gd")
var rift=Rift.new()
const March=preload("marches.gd")
var march=March.new()
var radar
var intel
var intel_text
var enemy_range
var home_mode=[]
const Trial=preload("crucible.gd")
var crucible=Trial.new()
var trial_label
var boss_info
var boss_meter
var war=Career.new()
const Legacy=preload("legacy.gd")
var legacy=Legacy.new()
var training=false
var endless=false
var interval=[]
var section=0
var court_enemy=false
var mission=0
var page="forge"
var report={}
const F=preload("forge.gd")
const A=preload("arena.gd")
const Art=preload("art.gd")
var SAVE="user://wings.cfg"
var art=Art.new()
var cam=Camera3D.new()
var world=Node3D.new()
var ui=CanvasLayer.new()
var rows=F.DEFAULT.duplicate(true)
var slot=0
var bank=1
var config=ConfigFile.new()
var relay=false
var mode=0
var ore=0
var paid=0
var ranks={}
var veins=[]
var reserve={}
var save_error=false
var wave=0
var sim
var selected=[]
var preview
var status
var paused=false
var light=DirectionalLight3D.new()
var angle=0.65
var demo=0
var demo_time=0.0
var beacon
var command
var warning
var markers={}
var gore=true
var aftermath
var towers={}
var shake=0.0
const Cmd=preload("command.gd")
var staging=false
var bid=1
var site_models=[]
var allies=[]
var hud=[]
const Industry=preload("industry.gd")
var build_buttons=[]
var mine_tags=[]
var production
var refund
var depot_tags=[]
var front_info
var supply_info
var field_rewards=[]
var rally_button
var dash_ready=0.
var dash_button
var factory_info
var field_marks=[]
var readout
var info
var reward
var select_box
var anchor=null
var groups={}
var range_ring
var stage_objects
var skill_button
var recovery_button
var skill_hint
var pace=1.0
var pace_button
var formation_button
var reserve_bar
var reinforce
var assault
var threat_ring
const ROLES=["KESTREL    /    +50% opening hit after moving","BASTION    /    22% less damage on hold","BRIAR    /    Leech fangs restore hull","BLOOM    /    Regenerates in combat","HALO    /    Repairs allies within 4.5 m","HARRIER    /    Direct kill grants 3s Surge","RECTOR    /    Direct kill heals nearby Court allies for 20"]
const CHASSIS=[0,1,4]
var spread=2
var mix=preload("soundscape.gd").new()
const CACHE="mechanical1"
const SHIELD="shield"

func _ready():
	add_child(world)
	add_child(cam)
	add_child(ui)
	add_child(light)
	add_child(mix)
	mix.setup(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	light.rotation_degrees=Vector3(-34,-52,0)
	light.shadow_enabled=true
	light.light_color=Color("ffe1ba")
	light.light_energy=1.68
	light.shadow_bias=.024
	light.shadow_normal_bias=.54
	light.directional_shadow_max_distance=68
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	light.shadow_blur=1.35
	var rim=DirectionalLight3D.new()
	add_child(rim)
	rim.rotation_degrees=Vector3(-26,141,0)
	rim.light_color=Color("94bfff")
	rim.light_energy=.49
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("08090a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b7c4d4")
	env.ambient_light_energy=.38
	env.sky=Sky.new()
	var sky_mat=PanoramaSkyMaterial.new()
	sky_mat.panorama=preload("../assets/warehouse.hdr")
	sky_mat.energy_multiplier=.48
	env.sky.sky_material=sky_mat
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.12
	env.adjustment_enabled=true
	env.adjustment_contrast=1.08
	env.adjustment_saturation=.86
	get_viewport().msaa_3d=Viewport.MSAA_2X
	cam.environment=env
	config.load(SAVE)
	light.shadow_enabled=config.get_value("visuals","shadows",true)
	mix.level=clampi(config.get_value("settings","sound",0),0,2)
	gore=config.get_value("visuals","gore",true)
	war.read_data(config)
	mission=war.stage%6
	mode=Career.MISSIONS[mission][1]
	relay=mode==1
	var previous=config.get_value("war","wing",[])
	if F.valid(previous):
		rows=previous.duplicate(true)
	ore=config.get_value("career","ore",2)
	ranks=config.get_value("career","ranks",{})
	rift.read(config)
	march.read(config)
	legacy.read(config)
	crucible.read(config)
	wave=config.get_value("career","wins",0)
	forge()
	battles()

func clear(node):
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()

func label_at(x,y,content,size=18,color=Art.BONE):
	var l=Label.new()
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.position=Vector2(x,y)
	l.text=content
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	ui.add_child(l)
	return l

func button(x,y,w,title,action,active=false):
	var b=Button.new()
	b.position=Vector2(x,y)
	b.size=Vector2(w,44)
	b.text=title
	b.focus_mode=Control.FOCUS_NONE
	for state in ["normal","hover","pressed","disabled"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("443522") if active else Color("1c2934")
		if state=="hover":
			style.bg_color=Color("35505b")
		elif state=="pressed":
			style.bg_color=Color("614a2b")
		style.set_corner_radius_all(5)
		style.border_width_left=3 if active else 0
		style.border_color=Menus.HONEY if active else Art.STEEL
		b.add_theme_stylebox_override(state,style)
	b.add_theme_color_override("font_color",Menus.HONEY if active else Color("dde7ec"))
	b.add_theme_color_override("font_disabled_color",Color("8496a2"))
	b.pressed.connect(action)
	ui.add_child(b)
	return b

func forge(note=""):
	crucible.active={}
	endless=false
	interval.clear()
	march.active=-1
	legacy.hunt=-1
	training=false
	if rift.active:
		if not staging:
			rift.settle([],false)
			note="Retreated   /   Rift haul lost"
		rift.active=false
	restore_mode()
	page="forge"
	shake=0.0
	cam.h_offset=0
	cam.v_offset=0
	mix.stop_all()
	markers.clear()
	sim=null
	clear(ui)
	clear(world)
	selected.clear()
	cam.size=7.32
	cam.position=Vector3(0,3.05 if rows[slot][0]>=5 else 4.9,8)
	cam.look_at(Vector3.UP*0.64)
	art.hangar(world)
	var backdrop=MeshInstance3D.new()
	backdrop.mesh=QuadMesh.new()
	backdrop.mesh.size=Vector2(12,10)
	backdrop.rotation=cam.rotation
	backdrop.position=Vector3.UP*.64+cam.basis.z*-7
	backdrop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bay=ShaderMaterial.new()
	bay.shader=preload("hangar.gdshader")
	bay.set_shader_parameter("panorama",preload("../assets/warehouse.hdr"))
	backdrop.material_override=bay
	world.add_child(backdrop)
	shade(0,0,395,810)
	shade(1043,0,397,810)
	shade(395,568,648,242)
	shade(395,0,648,87)
	art.part(world,Vector3(0,-0.17,0),Vector3(3.9,0.32,3.9),Art.STEEL,1)
	for r in [1.55,1.88]:
		art.part(world,Vector3.ZERO,Vector3(r,0.5,r),Art.ICE,3)
	var row=rows[slot]
	art.contact(world,3.48)
	preview=art.model(world,row)
	preview.contact.connect(footfall)
	preview.rotation.y=angle+PI
	Menus.bar(self,0)
	var bio=F.organic(row)
	var total=F.total(rows)
	label_at(34,102,"Your wing",25)
	label_at(231,109,"%d / 600 PT"%total,17,Art.FIRE if total>600 else Menus.AQUA)
	Menus.line(self,34,149,327,Menus.PANEL)
	Menus.line(self,34,149,roundi(327*minf(1.,total/600.)),Art.FIRE if total>600 else Menus.AQUA)
	button(34,171,327,F.HOUSES[F.house(row)]+"     ⇄",switch_house).tooltip_text="Switch faction. Current designs are kept during this session."
	for i in rows.size():
		var unit=rows[i]
		var id=pilot(i)
		var y=233+i*51
		var card=button(34,y,327,"",func(): slot=i; forge(),i==slot)
		card.tooltip_text="%s   •   Level %d   •   %s"%[legacy.title(id),war.level(id),F.weapon(unit).name]
		var title=label_at(48,y+10,legacy.title(id),17,Menus.HONEY if i==slot else Art.BONE)
		title.clip_text=true
		title.size=Vector2(117,26)
		label_at(170,y+11,F.FRAMES[unit[0]].name,16,Menus.MUTED)
		label_at(306,y+11,"%3d"%F.cost(unit),16,Menus.AQUA)
	button(34,655,159,"+ Recruit",recruit).disabled=rows.size()>=8
	button(202,655,159,"Remove",remove_unit).disabled=rows.size()==1
	button(34,717,327,"Save or load wing",wing_files)
	if note!="" or save_error:
		label_at(435,777,"SAVE FAILED" if save_error else note,15,Art.GOLD)
	label_at(1072,103,"Equipment",25)
	var module=row[4] if row.size()>4 else 0
	var labels=["STRAIN","ORGAN","CARAPACE","METABOLISM","MUTATION"] if bio else ["CHASSIS","WEAPON","PLATING","REACTOR","SPECIALIZATION"]
	var items=[F.FRAMES[row[0]].name,F.weapon(row).name,["Hide","Osteoderm"][row[2]] if bio else F.SHELLS[row[2]].name,["Dormant","Frenzy"][row[3]] if bio else F.CORES[row[3]].name,(F.MUTATIONS if bio else F.MODULES)[module]]
	if row[0]>=5:
		labels=["CASTE","ARMAMENT","REGALIA","ENDOCRINE","GENE SPLICE"]
		items=F.regalia(row)
	for i in 5:
		label_at(1072,156+i*66,labels[i],13,Art.GOLD)
		var cost=F.SLOTS[i][row[i]].cost if i<4 else (12 if module else 0)
		var part_button=button(1072,175+i*66,320,"%s     ·     %d PT      ›"%[items[i],cost],open_parts.bind(i,labels[i]))
		part_button.tooltip_text="Compare options   •   Right click to cycle back"
		part_button.gui_input.connect(reverse_cycle.bind(i))
	label_at(1072,494,["No specialization","+25% movement speed","+25 hull   /   −12% speed","+45% damage below 45% enemy hull","Heal 18% of hit damage" if bio else "Hit damage recharges command","−18% speed   /   +1.4 reach" if bio else "−18% speed   /   +2 reach","Heal one nearby ally   /   2.1 per s" if bio else "Repair one nearby ally   /   1.6 per s"][module],15,Art.ICE)
	var rank=ranks.get(row[0],[0,0,0])
	var u=F.build(row,0,Vector2.ZERO,rank)
	war.apply_to(u,pilot(slot))
	legacy.outfit(u)
	march.adjust(u,F.house(row))
	insignia(preview,u)
	label_at(1072,529,"Hull   %d       Block   %d       Speed   %.1f\nRange   %.1f     Pierce   %d    DPS   %.1f"%[u.hp,u.block,u.speed,u.arm.reach,u.arm.pierce,0.25*u.arm.hit/u.delay],17)
	label_at(438,574,"PERMANENT    /    %s      •      %d ALLOY"%[F.FRAMES[row[0]].name.to_upper(),ore],16,Art.GOLD)
	for j in 3:
		var level=rank[j]
		var price="MAX" if level==3 else "%d alloy"%(level+2)
		var buy=button(438+189*j,601,182,"%s %d   /   %s"%[["Hull","Power","Speed"][j],level,price],func(): upgrade(j))
		buy.tooltip_text=["All of this chassis gain 10 hull","All of this chassis gain 5% base damage","All of this chassis gain 6% speed"][j]
		buy.disabled=level>=3 or ore<level+2
	label_at(425,103,legacy.title(pilot(slot))+"    /    "+F.FRAMES[row[0]].name,21,Menus.HONEY)
	label_at(425,135,"Drag to rotate   •   Scroll to zoom",14,Menus.MUTED)
	button(432,654,99,"Idle",func(): demo=0; forge(),demo==0)
	button(539,654,99,"Stride",func(): demo=1; forge(),demo==1)
	button(646,654,99,"Fire",func(): demo=2; forge(),demo==2)
	button(753,654,257,"Orders   /   "+Career.TACTICS[u.stance],change_stance,true).tooltip_text=Career.HINTS[u.stance]
	var traits=["Poison   /   1.8 damage per second for 2.5 s","Splash   /   55% damage within 3.2 m","Drain   /   Heal 12% of damage"] if bio else ["Rapid fire   /   Best against light armor","Piercing shot   /   Ignores 6 armor","Melee   /   Bypasses ranged cover"]
	if row[0]>=5:
		traits=["Nailcaster   /   Hits extend exposure by 0.4s, up to 6s","Judgment bow   /   +40% damage against exposed foes","Goreblade   /   +60% damage below 35% enemy hull"]
	label_at(441,712,traits[row[1]],16,Art.ICE)
	label_at(441,743,ROLES[row[0]],16,Art.BONE)
	var pending=war.points(pilot(slot))
	button(1072,606,330,"Veteran training    •    %d points"%pending,workshop)
	Menus.line(self,1072,675,330,Menus.PANEL)
	label_at(1072,689,"Slot 1 leads. Other designs are built.",15,Menus.AQUA)
	button(1072,721,330,"PLAY    →" if total<=600 else "Over budget by %d points"%(total-600),battles,true).disabled=total>600

func battles():
	Menus.battles(self)

func settings():
	Menus.settings(self)

func wing_files():
	Menus.files(self)

func file_action(number,save):
	bank=number
	if save and F.valid(config.get_value("files",str(bank),[])):
		var dialog=ConfirmationDialog.new()
		dialog.title="Replace saved wing?"
		dialog.dialog_text="Your current roster will replace the designs in slot %d."%bank
		dialog.ok_button_text="Replace"
		dialog.confirmed.connect(save_army)
		dialog.canceled.connect(dialog.queue_free)
		ui.add_child(dialog)
		dialog.popup_centered()
	elif save:
		save_army()
	else:
		load_army()

func open_parts(index,title):
	Menus.parts(self,index,title)

func equip(candidate):
	rows[slot]=candidate
	forge("Equipped   •   %d points remaining"%(600-F.total(rows)))

func cycle(i,direction=1):
	if i==0:
		var options=[CHASSIS,[2,3],[5,6]][F.house(rows[slot])]
		rows[slot][0]=options[posmod(options.find(rows[slot][0])+direction,options.size())]
	elif i==4:
		if rows[slot].size()==4:
			rows[slot].append(0)
		rows[slot][4]=posmod(rows[slot][4]+direction,F.MODULES.size())
	else:
		rows[slot][i]=posmod(rows[slot][i]+direction,F.SLOTS[i].size())
	forge()

func recruit():
	rows.append([[0,2,5][F.house(rows[0])],2,0,0])
	slot=rows.size()-1
	forge()

func remove_unit():
	var crew=war.assignments[F.house(rows[0])]
	crew.append(crew.pop_at(slot))
	rows.remove_at(slot)
	slot=max(0,slot-1)
	forge()

func save_army():
	if F.valid(rows):
		config.set_value("files",str(bank),rows.duplicate(true))
		config.set_value("crew",str(bank),war.assignments[F.house(rows[0])].duplicate())
		persist()
		forge("Wing saved" if config.save(SAVE)==OK else "Save failed")

func load_army():
	var saved=config.get_value("files",str(bank),[])
	if F.valid(saved):
		rows=saved.duplicate(true)
		var family=F.house(rows[0])
		war.assignments[family]=config.get_value("crew",str(bank),war.assignments[family]).duplicate()
		slot=0
		forge("Wing loaded")
	else:
		forge("No valid wing in this file")

func point(p):
	return Vector3(p.x,0,p.y)

var buildup=false
var structures=[]
var build_next
var powers=[]
var factory_panel

func cycle_side():
	switch_house()
	battles()

func skirmish():
	if sim!=null: forge()
	buildup=true
	long_war()
	buildup=false

func long_war():
	if not F.valid(rows):
		forge("Reduce wing cost to 600 first")
		return
	if mode!=4:
		home_mode=[mission,mode,relay]
	mission=-1
	mode=4
	relay=false
	bid=1
	if buildup: deploy(false)
	else: prepare()

func prepare():
	deploy(true)

func deploy(planning=false):
	if not F.valid(rows):
		return
	markers.clear()
	clear(ui)
	clear(world)
	preview=null
	paused=false
	targeting=false
	picking_dash=false
	paid=0
	veins.clear()
	page="battle"
	mix.battle()
	staging=planning
	pace=1.0
	groups.clear()
	anchor=null
	hud.clear()
	field_marks.clear()
	site_models.clear()
	allies.clear()
	persist()
	var foe=march.sites[march.active].foe if march.active>=0 else legacy.hunt
	if not crucible.active.is_empty(): foe=crucible.active.enemy
	sim=A.new(rows,relay,wave,mode==0,ranks,mission,int(war.stage/6.0),mode in [3,4],court_enemy and mission<0,foe,march.terrain() if march.active>=0 else null)
	for i in rows.size():
		war.apply_to(sim.troops[i],pilot(i))
		legacy.outfit(sim.troops[i])
	sim.endless=endless
	war.apply_charter(sim)
	if war.charter==4 and rift.clears>0:
		sim.energy-=20
		for unit in sim.troops:
			if not unit.team:
				unit.arm.pierce+=3
	march.outfit(sim,F.house(rows[0]))
	if not crucible.active.is_empty(): crucible.outfit(sim)
	if legacy.hunt>=0:
		legacy.prepare(sim)
	if rift.active:
		rift.outfit(sim)
	if mode==4:
		sim.industry=Industry.new(rows,ranks)
		for u in sim.troops:
			sim.industry.fortify(u)
		sim.barrage_interval=18
		if buildup: sim.industry.mobilize(sim)
		build_sites()
	for d in sim.deposits:
		var node=Node3D.new()
		world.add_child(node)
		node.position=point(d.pos)
		art.part(node,Vector3.UP*0.08,Vector3.ONE*2.6,Art.GOLD,3)
		art.contact(node,2.65)
		art.part(node,Vector3.UP*.39,Vector3(1.52,.78,1.04),Color("413d36"),4)
		for x in [-.54,.54]:
			art.part(node,Vector3(x,.42,0),Vector3(.15,.85,1.1),Color("9f672e"),4)
		art.part(node,Vector3.UP*.81,Vector3(.55,.06,.13),Art.GOLD)
		var bar=art.part(node,Vector3.UP*1.3,Vector3(0.01,0.16,0.14),Art.ICE)
		var timer=Label3D.new()
		node.add_child(timer)
		timer.position=Vector3.UP*2.
		timer.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		timer.no_depth_test=true
		timer.font_size=40
		timer.pixel_size=.017
		timer.outline_size=10
		veins.append([node,bar,node.get_child(0),timer])
	cam.size=27
	cam.position=Vector3(0,32,22)
	cam.look_at(Vector3.ZERO)
	towers=art.field(world,sim.obstacles)
	aftermath=preload("aftermath.gd").new()
	world.add_child(aftermath)
	aftermath.setup(art,gore)
	shake=0.0
	cam.h_offset=0
	cam.v_offset=0
	shade(0,0,1440,94)
	shade(0,657,1440,153)
	for i in sim.command.sites.size():
		var site=sim.command.sites[i]
		var ring=art.part(world,point(site.pos)+Vector3.UP*0.08,Vector3.ONE*2.8,Art.GOLD,3)
		var tag=Label3D.new()
		tag.position=point(site.pos)+Vector3.UP*0.75+Vector3(0,0,-2.4)
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size=26
		tag.pixel_size=0.02
		world.add_child(tag)
		site_models.append([ring,tag])
	if relay:
		beacon=art.part(world,Vector3.UP*0.05,Vector3(3.5,1,3.5),Art.GOLD,3)
	for u in sim.troops:
		draw_unit(u)
		if not u.team:
			allies.append(u)
	threat_ring=art.part(world,Vector3.ZERO,Vector3.ONE*1.4,Art.FIRE,3)
	threat_ring.visible=false
	select_all()
	range_ring=art.part(world,Vector3.ZERO,Vector3.ONE,Art.ICE,3)
	range_ring.mesh.inner_radius=0.992
	status=label_at(32,13,"",21,Art.ICE)
	warning=label_at(33,55,"",17,Art.GOLD)
	reward=label_at(948,56,"",16,Art.BONE)
	button(1260,6,153,"Leave   [Esc]" if rift.active else "Forge   [Esc]",leave_field)
	if (rift.active and rift.depth==2) or sim.regicide:
		shade(492,100,456,49)
		boss_info=label_at(505,104,"",16,Art.GOLD)
		boss_meter=shade(505,135,430,5)
		boss_meter.color=Art.FIRE
	radar=preload("radar.gd").new()
	radar.game=self
	ui.add_child(radar)
	intel=shade(0,0,357,113)
	intel.hide()
	intel_text=Label.new()
	intel_text.position=Vector2(12,8)
	intel_text.add_theme_font_size_override("font_size",15)
	intel_text.add_theme_color_override("font_color",Art.BONE)
	intel_text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	intel.add_child(intel_text)
	enemy_range=art.part(world,Vector3.ZERO,Vector3.ONE,Art.FIRE,3)
	enemy_range.mesh.inner_radius=0.994
	enemy_range.hide()
	select_box=ColorRect.new()
	select_box.color=Color(0.32,0.86,0.89,0.25)
	select_box.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(select_box)
	select_box.hide()
	for i in allies.size():
		var card=button(25+i*174,663,166,"",select_card.bind(i))
		card.add_theme_font_size_override("font_size",14)
		card.tooltip_text=Cmd.HELP[allies[i].row[0]]
		hud.append(card)
	if staging:
		setup_planning()
	else:
		battle_controls()
	refresh()

func formation():
	spread=3 if spread==2 else 2
	formation_button.text="Open" if spread==3 else "Close"
	refresh()

func pause():
	if staging:
		return
	paused=not paused
	refresh()

func select_all():
	selected=sim.troops.filter(func(u): return u.team==0 and u.hp>0)
	if sim.industry and sim.industry.gradual and selected.size()>1:
		selected=selected.filter(func(u):return not u.get("worker",false))

func refresh():
	radar.queue_redraw()
	if (rift.active and rift.depth==2) or sim.regicide:
		var boss=sim.troops[rows.size()]
		var ratio=maxf(0,boss.hp/boss.max_hp)
		boss_info.text="WARDEN     %d%%     /     "%ceili(100*ratio)+("Destroyed" if ratio==0 else ("Enraged" if rift.enraged else "Mass strike at 50%"))
		if sim.regicide:
			boss_info.text="WARDEN   %d%%   /   "%ceili(100*ratio)+("Escort shield   −50% weapon hits" if sim.shielded() else "Kill to win")
		if legacy.hunt>=0:
			boss_info.text=Legacy.BOSSES[legacy.hunt].to_upper()+"   %d%%    /    "%ceili(100*ratio)+("Enraged" if legacy.burst else "Phase two at 50%")
		boss_meter.size.x=430*ratio
	for u in sim.troops:
		u.ring.visible=u in selected
		u.aura.visible=u.guard>0 or u.boost>0
		u.aura.material_override=art.materials[Art.ICE if u.guard>0 else Art.GOLD]
		u.bar.scale.x=max(0.001,1.6*u.hp/u.max_hp)
		u.bar.material_override=art.materials[Art.GOLD] if u.cover else null
	if not staging:
		command.text="CHARGE    %03d"%sim.energy
	warning.text=""
	if relay:
		beacon.position=point(sim.center)+Vector3.UP*0.05
		warning.text="RELAY    /    F TO CAPTURE    •    MOVES IN   %02d s"%ceil(sim.next_shift-sim.elapsed)
	if sim.salvage:
		warning.text="FIRST TO 3    /    Split up • Right click caches • Hold 2s • Contest red circles"
		for i in veins.size():
			veins[i][0].visible=not sim.deposits[i].done
			var d=sim.deposits[i]
			var timer=veins[i][3]
			timer.text=""
			if sim.elapsed<d.opens:
				timer.text="LOCKED  %ds"%ceili(d.opens-sim.elapsed)
			elif d.contested:
				timer.text="CONTESTED"
			elif d.raid>0:
				timer.text="RAID  %ds"%ceili(A.RAID_SECONDS-d.raid)
			var color=Art.FIRE if d.raid>0 else Art.GOLD
			veins[i][2].material_override=art.materials[color]
			veins[i][1].material_override=art.materials[Art.FIRE if d.raid>0 else Art.ICE]
			veins[i][1].scale.x=maxf(.01,2.*d.raid/A.RAID_SECONDS if d.raid>0 else d.progress)
			if d.raid>0 and not d.done and not warning.text.begins_with("ENEMY"):
				warning.text="CACHE CONTESTED    /    Clear the circle" if d.contested else "ENEMY EXTRACTION   %.1fs    /    Contest red circles"%maxf(0,A.RAID_SECONDS-d.raid)
	for h in sim.hazards:
		if h.team:
			warning.text="INCOMING    /    LEAVE THE RED ZONE    %.1f"%h.time
			if h.time<=1.5 and sim.elapsed>=dash_ready:
				warning.text+="    •    D to sprint for +15 charge"
	if picking_dash:
		warning.text="SPRINT   /   Click destination or right click to cancel"
	elif targeting:
		warning.text="STRIKE    /    CLICK TARGET OR TOWER    •    RMB CANCEL"
	if save_error:
		warning.text="SAVE FAILED    /    CHECK DISK ACCESS"

	refresh_command()

func order(p,enemy,append=false,engage=false):
	if staging:
		position_group(p)
		return
	for i in selected.size():
		var u=selected[i]
		if sim.industry:
			if not append or enemy!=null:
				u.haul=-1
			if enemy==null and not append and sim.industry.assign(u,p):
				continue
		if enemy!=null:
			u.focus=enemy
			u.hold=false
			u.goal=null
			u.waypoints.clear()
		else:
			var offsets=[Vector2.ZERO,Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN,Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1)]
			var dest=sim.free_cell(p+offsets[i]*spread)
			if dest==null:
				dest=sim.free_cell(p)
			if dest!=null:
				if append and u.goal!=null:
					if u.waypoints.size()<12:
						u.waypoints.append(Vector2(dest))
					else:
						sim.command.announce("Route full   /   12 queued moves")
				else:
					u.waypoints.clear()
					u.dest=null
					u.goal=Vector2(dest)
					u.engage=engage
					u.focus=null
					u.hold=true
			else:
				sim.command.announce("Blocked by cover")
	if engage and enemy==null and not append:
		sim.command.announce("Attack move   /   Halt to fire, then resume")
	show_order(p,enemy)

func _unhandled_input(e):
	if sim!=null and sim.intermission:
		return
	if page=="withdraw":
		return
	if page not in ["forge","battle"]:
		if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
			forge()
		return
	if sim==null:
		if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			angle+=e.relative.x*0.012
			preview.rotation.y=PI+angle
		if e is InputEventMouseButton and e.pressed:
			if e.button_index in [4,5]:
				cam.size=clamp(cam.size+(0.35 if e.button_index==5 else -0.35),4.8,8.4)
		return
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
		pan(-e.relative*cam.size/810.0)
	if e is InputEventMouseButton and e.pressed and e.button_index in [4,5]:
		var old=cam.size
		cam.size=clampf(old+(2 if e.button_index==5 else -2),9,27)
		pan((e.position-Vector2(720,405))*(old-cam.size)/810.0)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode>=KEY_1 and e.keycode<=KEY_8:
			var index=e.keycode-KEY_1
			if index<allies.size() and allies[index].hp>0:
				selected=[allies[index]]
		if e.keycode in [KEY_Z,KEY_C,KEY_V]:
			if e.ctrl_pressed:
				groups[e.keycode]=selected.duplicate()
				sim.command.announce("Group saved")
			elif groups.has(e.keycode):
				selected=groups[e.keycode].filter(func(u):return u.hp>0)
		if sim.industry and sim.industry.gradual:
			var needed={KEY_D:1,KEY_Q:2,KEY_X:2,KEY_T:3,KEY_R:3,KEY_E:3,KEY_G:3,KEY_B:3}
			if needed.get(e.keycode,0)>sim.industry.tier: return
		match e.keycode:
			KEY_ENTER:
				if staging:
					start_combat()
			KEY_X: use_skill()
			KEY_T: rescue()
			KEY_G: commit_reserve(false)
			KEY_B: commit_reserve(true)
			KEY_M: radar.visible=not radar.visible
			KEY_ESCAPE:
				if picking_dash or targeting:
					picking_dash=false
					targeting=false
					refresh()
					return
				leave_field()
				return
			KEY_P: pause()
			KEY_TAB: toggle_pace()
			KEY_F:
				if relay:
					order(sim.center,null)
			KEY_D: sprint()
			KEY_Q: ability(0)
			KEY_E: ability(1)
			KEY_R: ability(2)
			KEY_A: select_all()
			KEY_H,KEY_SPACE:
				for u in selected:
					u.goal=null
					u.waypoints.clear()
					u.focus=null
					u.hold=e.keycode==KEY_H
					u.haul=-1
		refresh()
	if e is InputEventMouseMotion and anchor!=null:
		select_box.position=anchor.min(e.position)
		select_box.size=(anchor-e.position).abs()
		select_box.visible=anchor.distance_to(e.position)>9
	if e is InputEventMouseButton and e.pressed:
		if picking_dash:
			picking_dash=false
			if e.button_index==1:
				sprint()
			refresh()
			return
		if targeting:
			if e.button_index==1:
				ability(1)
			targeting=false
			refresh()
			return
		var under=null
		var radius=39.0
		for u in sim.troops:
			if u.hp<=0 or u.team!=(1 if e.button_index==2 else 0):
				continue
			var d=cam.unproject_position(point(u.pos)+Vector3.UP).distance_to(e.position)
			if d<radius:
				under=u
				radius=d
		if e.button_index==1:
			anchor=e.position
			if not e.shift_pressed:
				selected.clear()
			if under!=null and under not in selected:
				selected.append(under)
		elif e.button_index==2:
			var p=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(e.position),cam.project_ray_normal(e.position))
			order(Vector2(p.x,p.z),under,e.shift_pressed,e.ctrl_pressed)
		refresh()

func _physics_process(dt):
	if sim==null or staging or paused or sim.winner>=0 or sim.intermission:
		return
	dt*=pace
	var previous_raids=sim.industry.raids if sim.industry else 0
	sim.tick(dt)
	if sim.industry and sim.industry.raids>previous_raids:
		cue(CACHE)
	if sim.industry:
		for enemy in sim.industry.invaders: draw_unit(enemy)
		sim.industry.invaders.clear()
		for fresh in sim.industry.arrivals:
			deliver(fresh)
		sim.industry.arrivals.clear()
	if rift.active and sim.winner<0:
		rift.phase(sim)
	if legacy.hunt>=0 and sim.winner<0:
		legacy.phase(sim)
	aftermath.step(dt)
	shake=move_toward(shake,0.0,dt*0.84)
	cam.h_offset=sin(sim.elapsed*79)*shake
	cam.v_offset=cos(sim.elapsed*57)*shake*0.57
	for rock in sim.collapsed:
		if towers.has(rock):
			aftermath.demolish(towers[rock])
			towers.erase(rock)
	for effect_data in sim.command.effects:
		impact(point(effect_data[0])+Vector3.UP,Art.ICE if effect_data[1]==4 else Art.GOLD,1.18)
	sim.command.effects.clear()
	if sim.collected>paid:
		ore+=sim.collected-paid
		paid=sim.collected
		cue(CACHE)
		persist()
	for h in sim.hazards:
		if not markers.has(h.pos):
			var tint=Art.FIRE if h.team else Art.ICE
			var ring=art.part(world,point(h.pos)+Vector3.UP*0.13,Vector3.ONE*h.radius,tint,3)
			ring.mesh.inner_radius=0.89
			for i in 12:
				var ang=i*TAU/12
				art.part(ring,Vector3(sin(ang),0.12,cos(ang)),Vector3(0.04,0.24,0.04),tint,2)
			markers[h.pos]=ring
	for h in sim.events:
		if markers.has(h.pos):
			markers[h.pos].queue_free()
			markers.erase(h.pos)
		var tint=Art.FIRE if h.team else Art.ICE
		var beam=art.part(world,point(h.pos)+Vector3.UP*5,Vector3(h.radius*0.23,10,h.radius*0.23),tint,1)
		var fade=beam.create_tween()
		fade.tween_property(beam,"scale",Vector3(0.03,10,0.03),0.19)
		fade.tween_callback(beam.queue_free)
		aftermath.blast(point(h.pos),h.radius)
		shake=0.17
		impact(point(h.pos),tint,h.radius)
		mix.play("wreck",point(h.pos),-9,.91,.35)
		mix.play("crack",point(h.pos),-15)
	for u in sim.troops:
		if not u.node.visible:
			if u.hp<=0:
				continue
			u.node.position=point(u.pos)
			u.node.show()
			impact(u.node.position,Art.ICE if not u.team else Art.FIRE,0.8)
		var dest=point(u.pos)
		if u.hp<=0:
			u.node.hide()
			aftermath.remains(u,dest)
			if not F.living(u.row):
				mix.play("wreck",dest,-13,1.15,.28)
			shake=maxf(0.08,shake)
			selected.erase(u)
			continue
		var travel=dest-u.node.position
		if travel.length()>0.0001:
			u.node.position=dest
		if travel.length()>dt*1.55:
			u.body.rotation.y=lerp_angle(u.body.rotation.y,atan2(-travel.x,-travel.z),dt*12)
		u.body.animate(dt,travel.length())
		if u.hp<u.max_hp*0.38:
			aftermath.wounded(u,travel)
	for pair in sim.shots:
		var a=pair[0]
		var b=pair[1]
		var dir=b.pos-a.pos
		if dir.length()>0.01:
			a.body.rotation.y=atan2(-dir.x,-dir.y)
		var start=a.body.fire()
		var end=point(b.pos)+Vector3.UP
		var tint=Art.FIRE if a.team else Art.ICE
		if a.row[0]>=5:
			tint=Art.GOLD
			if a.row[1]==2:
				art.plume(world,end,Art.GOLD,1.12,Art.SPARK,0.16)
			else:
				art.plume(world,start,Art.GOLD,1.34,Art.FLASH,0.1)
		elif F.organic(a.row):
			tint=Color("bed764")
			if a.row[1]!=2:
				art.plume(world,end,tint,1.65,Art.SMOKE,0.49)
		elif a.row[1]!=2:
			art.plume(world,start,Art.GOLD,1.62,Art.FLASH,0.13)
		if a.row[1]!=2:
			var length=start.distance_to(end)
			if length>0.01:
				var bolt=art.part(world,(start+end)*0.5,Vector3(0.09,0.09,length),tint)
				bolt.look_at(end)
				var t=bolt.create_tween()
				t.tween_property(bolt,"scale",Vector3(0.001,0.001,length),0.18 if a.row[1]==1 else 0.08)
				t.tween_callback(bolt.queue_free)
		aftermath.hit(b,point(dir.normalized()),a.row[1]!=0)
		if not F.living(b.row) or not gore:
			impact(end,tint,0.4 if a.row[1]==0 else 0.85)
		discharge(a.row,a.body.mass,start)
		if a.row[1]==2 or not F.living(b.row):
			mix.play("hit",end,-17,.85,.16)
	refresh()
	if sim.intermission:
		wave_break()
	if sim.winner>=0:
		finish_sortie()

var targeting=false
var picking_dash=false

func pan(delta):
	var limit=27-cam.size
	cam.position.x=clampf(cam.position.x+delta.x,-limit*0.85,limit*0.85)
	cam.position.z=22+clampf(cam.position.z-22+delta.y*1.21,-limit*0.54,limit*0.54)

func footfall(pos,weight):
	mix.play("step" if mix.rng.randf()<.5 else "stride",pos,-21,1./sqrt(weight),.16)
	if weight>1.15:
		mix.play("rattle1",pos,-5,.8,.32)
	if weight<1 and sim!=null:
		return
	pos.y=0.04
	art.plume(world,pos,Color("564636"),weight*.56,Art.SMOKE,.31)

func ability(id,map_pos=null):
	if staging:
		return
	var mouse=get_viewport().get_mouse_position()
	var p=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(mouse),cam.project_ray_normal(mouse))
	if map_pos!=null:
		p=point(map_pos)
	if sim.cast(id,Vector2(clampf(p.x,-17,17),clampf(p.z,-10,10)),selected):
		cue(SHIELD)
	else:
		sim.command.announce("Check charge and unit selection")
	refresh()

func impact(pos,tint,size):
	art.plume(world,pos,tint,size*2.4,Art.SPARK,0.19)
	if size>1:
		art.plume(world,pos,Color("67554e"),size*1.7,Art.SMOKE,0.93)
		art.plume(world,pos,Art.GOLD,size*2.3,Art.FLASH,0.23)
	for i in 6:
		var dir=Vector3(sin(i*2.4),randf_range(0.3,1.5),cos(i*2.4))
		var chip=art.part(world,pos,Vector3(0.08,0.21,0.08)*size,tint,2)
		chip.rotation=Quaternion(Vector3.UP,dir.normalized()).get_euler()
		var tween=chip.create_tween()
		tween.tween_property(chip,"position",pos+dir*size,0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(chip,"scale",Vector3.ONE*0.001,0.27)
		tween.tween_callback(chip.queue_free)

func inspect_enemy(mouse):
	intel.hide()
	enemy_range.hide()
	if sim.intermission or targeting or anchor!=null or mouse.y<94 or mouse.y>657 or (radar.visible and radar.get_rect().has_point(mouse)):
		return
	var target=null
	var radius=39.0
	for enemy in sim.troops:
		if enemy.team and enemy.hp>0:
			var distance=cam.unproject_position(point(enemy.pos)+Vector3.UP).distance_to(mouse)
			if distance<radius:
				radius=distance
				target=enemy
	if target==null:
		return
	var nameplate=F.FRAMES[target.row[0]].name
	var advice="Split your wing to set up crossfire."
	if target.arm.reach<4:
		advice="Keep moving and fire from range."
	elif target.arm.pierce>=6:
		advice="Use cover against piercing shots."
	elif target.block>=3:
		advice="Bring piercing weapons or use Strike."
	if target.row[0]==5:
		advice="Finish Harriers before they chain kills."
	if target.row[0]==6:
		advice="Spread out to avoid their group stun."
	if target.relic==4:
		nameplate+="   /   HEALER"
		advice="Restores nearby allies. Focus fire here."
	if target.get("warden",false):
		nameplate+="   /   WARDEN"
		advice="Kill escorts to break the shield." if sim.shielded() else "Focus the Warden."
		if sim.troops.any(func(v):return v.team and v.hp>0 and v.relic==4):
			advice="Kill the healer or draw the Warden away."
	var effects=[]
	if target.cover: effects.append("Cover")
	if target.guard>0: effects.append("Barrier")
	if target.stun>0: effects.append("Stun")
	if target.exposed>0: effects.append("Exposed")
	if target.venom>0: effects.append("Venom")
	intel_text.text="%s    •    %d / %d HP
%s    •    %.1f m    •    %d armor
%s
%s"%[nameplate,ceili(target.hp),target.max_hp,target.arm.name,target.arm.reach,target.block,advice,"   /   ".join(effects)]
	intel.position=Vector2(mouse.x+24 if mouse.x<1030 else mouse.x-381,clampf(mouse.y-54,153,537))
	intel.show()
	enemy_range.position=point(target.pos)+Vector3.UP*0.1
	enemy_range.scale=Vector3.ONE*target.arm.reach
	enemy_range.show()

func _process(dt):
	if page=="battle":
		inspect_enemy(get_viewport().get_mouse_position())
	if sim!=null and sim.winner>=0 and is_instance_valid(aftermath):
		aftermath.step(dt)

	if page!="forge" or sim!=null or not is_instance_valid(preview):
		return
	demo_time+=dt
	preview.animate(dt,F.FRAMES[rows[slot][0]].speed*dt*0.66 if demo==1 else 0.0)
	if demo==2 and demo_time>F.weapon(rows[slot]).delay:
		demo_time=0
		var muzzle=preview.fire()
		impact(muzzle,Art.ICE,0.44)
		discharge(rows[slot],preview.mass)

func cycle_mode():
	mission=-1
	mode=(mode+1)%3
	relay=mode==1
	forge()

func switch_house():
	var faction=F.house(rows[0])
	reserve[faction]=rows
	faction=(faction+1)%3
	rows=reserve.get(faction,[F.DEFAULT,F.BROOD,F.COURT][faction].duplicate(true))
	slot=0
	forge()

func persist():
	march.write(config)
	legacy.write(config)
	crucible.write(config)
	rift.write(config)
	if rift.active and not staging:
		config.set_value("rift","depth",0)
	war.write_data(config)
	if F.valid(rows):
		config.set_value("war","wing",rows.duplicate(true))
	config.set_value("career","ore",ore)
	config.set_value("career","ranks",ranks)
	save_error=config.save(SAVE)!=OK

func upgrade(track):
	var frame=rows[slot][0]
	var rank=ranks.get(frame,[0,0,0])
	var price=rank[track]+2
	if rank[track]>=3 or ore<price:
		return
	ore-=price
	rank[track]+=1
	ranks[frame]=rank
	persist()
	forge("Save failed" if save_error else ["+10 hull","+5% base damage","+6% movement"][track])

func shade(x,y,w,h):
	var panel=ColorRect.new()
	panel.position=Vector2(x,y)
	panel.size=Vector2(w,h)
	panel.color=Color(0.027,0.032,0.04,0.94)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(panel)
	return panel

func cue(clip):
	mix.play(clip)

func discharge(row,mass,pos=Vector3.ZERO):
	var key=[["burst","cannon","blade"],["fire","crack","swing"],["bow","cannon","blade"]][F.house(row)][row[1]]
	mix.play(key,pos,-11 if row[1]==1 else -14,1./sqrt(mass),.17)
	if row[0]>=5:
		mix.play("swing" if row[1]==2 else "clank1",pos,-18,1.12)
	elif not F.organic(row):
		mix.play("lightclunk2",pos,-4,.8)

func cycle_sound():
	mix.level=(mix.level+1)%3
	config.set_value("settings","sound",mix.level)
	persist()
	if page=="settings":
		settings()
	else:
		forge()
	cue(CACHE)

func reverse_cycle(event,index):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
		get_viewport().set_input_as_handled()
		cycle(index,-1)

func pilot(i):
	return war.assignments[F.house(rows[0])][i]

func toggle_light():
	light.shadow_enabled=not light.shadow_enabled
	config.set_value("visuals","shadows",light.shadow_enabled)
	persist()
	settings()

func mission_name():
	if sim and sim.industry and sim.industry.gradual: return "Skirmish"
	if not crucible.active.is_empty(): return "Crucible %d"%(crucible.active.stage+1)
	if endless:
		return "Last watch"
	if training:
		return "Practice"
	if legacy.hunt>=0:
		return Legacy.BOSSES[legacy.hunt]
	if march.active>=0:
		return March.SITES[march.active]
	if rift.active:
		return Rift.TITLES[rift.depth]
	return Career.MISSIONS[mission][0] if mission>=0 else ["Salvage","Relay","Elimination","Dominion","Long War"][mode]

func payout():
	if training:
		return [0,0]
	if march.active>=0:
		return march.prize(march.active).slice(0,2)
	if rift.active:
		return [2,1]
	return [Career.MISSIONS[mission][3],Career.MISSIONS[mission][4]] if mission>=0 else [2,1]

func insignia(body,u):
	if not u.team:
		var hue=[Art.GOLD,Art.ICE,Art.FIRE,Art.BONE][legacy.colors.get(u.veteran,0)]
		if u.commander or legacy.colors.has(u.veteran):
			for s in [-1,1]:
				art.part(body.hull,Vector3(s*.39,.63,.23),Vector3(.16,.9,.16),hue,5).rotation.z=-s*.38
		if u.commander:
			art.part(body.hull,Vector3(0,1.05,0),Vector3.ONE*.4,hue,3)
		for item in u.parts:
			if item<0:
				continue
			var group=floori(item/3.0)
			for s in [-1,1]:
				var mount=Vector3(s*(.52+group*.12),.21+group*.19,.12)
				var attachment=art.part(body.hull,mount,[Vector3(.15,.18,.96),Vector3(.39,.33,.57),Vector3(.21,1.24,.26)][group],[Art.ICE,Art.FIRE,Art.GOLD][item%3],[4,4,5][group])
				attachment.rotation.z=-s*.4

	if u.relic<0:
		return
	var tint=[Art.FIRE,Art.BONE,Art.ICE,Art.GOLD,Color("92ab82"),Art.FIRE][u.relic]
	for s in [-1,1]:
		var mount=Vector3(s*0.58,0.56,0.16)
		art.part(body.hull,mount,Vector3(0.26,0.54,0.26),Art.STEEL,8)
		for i in 1+u.relic%3:
			art.part(body.hull,mount+Vector3(0,0.18+i*0.09,0),Vector3.ONE*0.18,tint,3)

func overlay(title,section):
	if sim==null and F.valid(rows):
		persist()
	page=section
	clear(ui)
	shade(0,0,1440,810)
	label_at(54,29,title,34)
	label_at(748,39,"ALLOY   %d      /      CORES   %d"%[ore,war.shards],21,Art.GOLD)
	button(1160,30,222,"Back to forge   [Esc]",forge)
	if save_error:
		label_at(56,777,"Saving failed. Check disk access.",16,Art.FIRE)

func workshop():
	overlay("VETERANS    /    ARMORY","workshop")
	var id=pilot(slot)
	var level=war.level(id)
	var xp=war.xp.get(id,0)
	label_at(54,112,"ACTIVE WING",16,Art.GOLD)
	for i in rows.size():
		var member=pilot(i)
		button(54,149+i*53,273,"%s    /    Lv. %d      +%d pts"%[legacy.title(member),war.level(member),war.points(member)],func(): slot=i; workshop(),i==slot)
	label_at(363,112,"%s    /    %s    /    LEVEL %d"%[legacy.title(id).to_upper(),F.FRAMES[rows[slot][0]].name.to_upper(),level],24,Art.ICE)
	var next=str(Career.THRESHOLDS[level]) if level<7 else "MAX"
	label_at(363,159,"%d / %s XP     •     Available points   %d     •     1 per level"%[xp,next,war.points(id)],18)
	label_at(363,217,"TRAINING    /    Pick 3 skills, 2 ranks each",17,Art.GOLD)
	label_at(876,217,"RELICS    /    One bearer per relic",17,Art.GOLD)
	for i in 6:
		var y=254+i*78
		var talent=Career.TALENTS[i]
		var learned=war.talents.get(id,[])
		var rank=learned.count(i)
		var known=rank>0
		button(363,y,479,talent[0]+"     /     %d of 2"%rank,train.bind(i),known).disabled=rank==2 or war.points(id)<1 or (not known and war.distinct(learned)>=3)
		label_at(363,y+46,talent[1],15)
		var relic=Career.RELICS[i]
		var current=war.equipped.get(id,-1)==i
		var owner=war.equipped.find_key(i)
		var action="Craft   1 core" if relic[2]==1 else "Craft   %d cores"%relic[2]
		if i in war.owned:
			action="Unequip" if current else ("Equip" if owner==null else "Take from "+legacy.title(owner))
		button(876,y,506,relic[0]+"     /     "+action,arm.bind(i),current).disabled=i not in war.owned and war.shards<relic[2]
		label_at(876,y+46,relic[1],15)
	button(54,591,273,"Rotate reserve" if rows.size()<8 else "Swap with next veteran",swap_crew)
	button(54,648,273,"Reset skills   /   Free",reset_skills)
	var behavior=war.stance.get(id,0)
	button(54,705,273,"Orders    /    "+Career.TACTICS[behavior],change_stance,true)
	label_at(54,754,Career.HINTS[behavior],14,Art.ICE)
	var kit=F.build(rows[slot],0,Vector2.ZERO,ranks.get(rows[slot][0],[0,0,0]))
	war.apply_to(kit,id)
	legacy.outfit(kit)
	march.adjust(kit,F.house(rows[0]))
	label_at(363,739,"HULL   %d      ARMOR   %d      SPEED   %.1f      REACH   %.1f      BASE DPS    %.1f"%[kit.max_hp,kit.block,kit.speed,kit.arm.reach,kit.arm.hit*0.25/kit.delay],18,Art.ICE)

func swap_crew():
	var team=war.assignments[F.house(rows[0])]
	var old=team[slot]
	if rows.size()<8:
		team[slot]=team.pop_at(rows.size())
		team.append(old)
	else:
		var other=(slot+1)%8
		team[slot]=team[other]
		team[other]=old
	persist()
	workshop()

func train(index):
	if war.learn(pilot(slot),index):
		persist()
	workshop()

func arm(index):
	if war.use_relic(pilot(slot),index):
		persist()
	workshop()

func reset_skills():
	war.talents.erase(pilot(slot))
	persist()
	workshop()

func map_page():
	overlay("WAR MAP    /    ASHEN REACH","map")
	var stage=war.stage%6
	label_at(55,109,"CAMPAIGN    %02d     /     %d OF 6 STRONGHOLDS TAKEN"%[1+int(war.stage/6.0),stage],20,Art.GOLD)
	for i in 6:
		var m=Career.MISSIONS[i]
		var y=164+i*84
		var state=["CLEARED","FRONT","LOCKED"][int(sign(i-stage))+1]
		button(55,y,350,"%02d    %s    /    %s"%[i+1,m[0],state],contract.bind(i),mission==i).disabled=i>stage
		label_at(428,y+1,"%s     Alloy +%d     Cores +%d"%[Career.GOALS[m[1]],m[3],m[4]],17,Art.ICE)
		label_at(428,y+29,m[2],16)
	label_at(1035,113,"WING DOCTRINE",18,Art.GOLD)
	for d in 3:
		button(1035,164+d*84,345,["Balanced","Forced march","Iron line"][d],choose_doctrine.bind(d),war.doctrine==d)
		label_at(1035,212+d*84,["Standard issue","+18% movement, −10% hull","+20 hull, −14% movement"][d],16)
	label_at(1035,443,"FREE BATTLES    /    Replay anytime",16,Art.GOLD)
	for i in 4:
		button(1035,477+i*51,345,["Salvage","Relay","Elimination","Dominion   /   Three sectors"][i],free_battle.bind(i),mission<0 and mode==i)
	button(1035,750,345,"Free battle foe    /    "+("Aurum Court" if court_enemy else "Standard"),toggle_enemy,court_enemy)
	label_at(55,696,"Win the front mission to advance. Clear the Black Gate to start a harder campaign.",18)
	label_at(55,736,"COMMAND MEDALS    %d / 41    •    Earn medals to unlock new starting orders."%war.honors(),16,Art.ICE)
	button(1035,699,345,"Medals    /    "+Career.CHARTERS[war.charter][0],honors_page,true)

func honors_page():
	overlay("HONORS    /    %d OF 41"%war.honors(),"honors")
	label_at(52,113,"Win with each objective for one medal. Repeat wins still pay the extra core.",18,Art.GOLD)
	for j in 3:
		label_at(329+151*j,173,Cmd.BIDS[j],15,Art.ICE)
	for i in 14:
		var title=Career.MISSIONS[i][0] if i<6 else (["Salvage","Relay","Elimination","Dominion"]+Rift.TITLES+["Long War"])[i-6]
		var y=213+i*34
		label_at(52,y,title,18)
		for j in 3:
			if i==13 and j==2:
				continue
			var earned=war.medals.get(title,0)&(1<<j)
			label_at(343+151*j,y,"WON" if earned else "—",16,Art.GOLD if earned else Art.STEEL)
	label_at(814,173,"STARTING ORDERS    /    Choose one",19,Art.ICE)
	for i in Career.CHARTERS.size():
		var c=Career.CHARTERS[i]
		var y=212+103*i
		var requirement=""
		if i==4:
			requirement="   /   Clear the Rift" if not rift.clears else "   /   Unlocked"
		elif c[1]>0:
			requirement="   /   %d medal"%c[1]+("s" if c[1]>1 else "")
		button(814,y,557,c[0]+requirement,set_charter.bind(i),war.charter==i).disabled=war.honors()<c[1] or (i==4 and not rift.clears)
		var caption=label_at(814,y+50,c[2],15)
		caption.size.x=550
		caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(52,713,276,"Play menu",return_to_play,true)

func set_charter(index):
	if war.honors()>=Career.CHARTERS[index][1] and (index!=4 or rift.clears>0):
		war.charter=index
		persist()
	honors_page()

func choose_doctrine(d):
	war.doctrine=d
	persist()
	map_page()

func toggle_enemy():
	court_enemy=not court_enemy
	map_page()

func free_battle(index):
	mission=-1
	mode=index
	relay=mode==1
	forge()

func contract(i):
	if i>war.stage%6:
		return
	mission=i
	mode=Career.MISSIONS[i][1]
	relay=mode==1
	forge()

func finish_sortie():
	if page!="battle" or sim.winner<0:
		return
	if training:
		var message="Practice   /   "+["Victory","Defeat","Draw"][sim.winner]+"   •   %.1f seconds   •   No rewards"%sim.elapsed
		forge(message)
		return
	var hunting=legacy.hunt>=0
	var survival=endless
	var win=sim.winner==0
	var expedition=rift.active
	var site=march.active
	var spoils=[]
	var result=war.resolve(sim.troops,win,-1 if expedition else mission,paid)
	if win:
		wave+=1
		config.set_value("career","wins",wave)
	var in_trial=sim.trial!=null
	var achieved=sim.command.completed(sim,bid)
	var key=mission_name()
	legacy.settle(sim,key)
	if hunting or survival:
		endless=false
		restore_mode()
	if survival:
		result.alloy+=sim.cleared
		result.cores+=sim.cleared>>1
		war.shards+=sim.cleared>>1
	if achieved:
		result.cores+=1
		war.shards+=1
		if site<0 and not hunting and not survival and not in_trial:
			war.medals[key]=war.medals.get(key,0)|(1<<bid)
	if win:
		war.records[key]=minf(war.records.get(key,INF),sim.elapsed)
	if site>=0:
		spoils=march.settle(win,F.house(rows[0]),achieved)
		if win:
			result.alloy+=spoils[0]-2
			result.cores+=spoils[1]-1
			war.shards+=spoils[1]-1
		restore_mode()
	if expedition:
		var extra=rift.settle(sim.troops,win)
		result.alloy+=extra[0]
		result.cores+=extra[1]
		war.shards+=extra[1]
		restore_mode()
	var trial_summary=""
	if in_trial:
		if win:
			var tier=crucible.state(crucible.active.house).tier
			var finale=crucible.active.stage==Trial.LENGTH-1
			result.alloy+=tier+(8 if finale else 0)
			if finale:
				result.cores+=4
				war.shards+=4
		trial_summary=crucible.finish(win,sim.elapsed)
		restore_mode()
	ore+=result.alloy
	report=result
	persist()
	overlay(["VICTORY","DEFEAT","DRAW"][sim.winner]+"    /    "+key.to_upper(),"report")
	label_at(55,111,"ALLOY   +%d      /      CORES   +%d      /      CACHES BANKED   %d"%[result.alloy+paid,result.cores,paid],24,Art.GOLD)
	button(800,101,570,legacy.loot+"   →",hall,true).add_theme_font_size_override("font_size",15)
	label_at(1020,158,"COMMAND REPORT",20,Art.ICE)
	var recap=sim.command
	var lines=[
		Cmd.BIDS[bid]+("   +1 core" if achieved else "   /   Missed"),
		"Duration    %.1f s"%sim.elapsed,
		"Crossfire hits    %d"%recap.flanks,
		"Exposed hits    %d"%recap.assists,
		"Signature abilities    %d"%recap.casts,
		"Strike damage    %d"%recap.strike_damage,
		"Damage blocked    %d"%recap.blocked,
		"Hull restored    %d"%(recap.healing+recap.damage_denied),
		"Clean escapes    %d"%sim.evasions if sim.evasions else "Reserve    "+(recap.reserve if recap.reserve else "Unused"),
		"Sectors   %d   /   Score   %d – %d"%[recap.captures,sim.score[0],sim.score[1]] if sim.conquest else "Rescues    %d"%recap.rallies,
		"Personal best    %.1f s"%war.records[key] if war.records.has(key) else "No victory yet"]
	for j in lines.size():
		label_at(1020,206+j*38,lines[j],17,Art.GOLD if j==0 else Art.BONE)
	label_at(55,163,"VETERAN                         DIRECT KILLS              EXPERIENCE                   PROMOTION",16,Art.ICE)
	for i in result.records.size():
		var rec=result.records[i]
		var y=205+54*i
		label_at(55,y,legacy.title(rec[0]),21)
		label_at(290,y,str(rec[3]),21)
		label_at(509,y,"+%d XP"%rec[1],21)
		label_at(755,y,"Lv. %d   %s"%[war.level(rec[0]),"  +1 SKILL POINT" if rec[2] else ""],19,Art.GOLD if rec[2] else Art.BONE)
	if in_trial:
		label_at(55,649,trial_summary,18,Menus.HONEY)
		label_at(55,674,"Power triggers   %d     •     "%crucible.procs+field_tip(),15,Menus.AQUA)
	elif sim.industry:
		label_at(55,653,"Built %d units    •    Raids %d    •    Bonuses %d    •    Enemy rebuilds %d"%[sim.industry.built,sim.industry.raids,sim.industry.claimed,sim.industry.replacements],19,Art.GOLD)
	elif survival:
		label_at(55,653,"Waves cleared   %d    /    Faction best   %d    •    Wave bonuses included above"%[sim.cleared,legacy.waves[F.house(rows[0])]],19,Art.GOLD)
	elif hunting:
		label_at(55,653,"Blueprint unlocked. Visit the Fabricator to craft your prize." if win else "Your rival survived. Inspect their armor before the next hunt.",19,Art.GOLD)
	elif site>=0:
		var summary="Defenders held. Your territories are safe. Refit or attack another route."
		if win:
			summary=("Capital fallen   /   New front in "+march.region if site==6 else key+" secured")+"    •    +%d seals    /    %d available"%[spoils[2],march.seals]
		label_at(55,653,summary,19,Art.GOLD)
	elif expedition:
		var summary="Rift lost. Regular rewards and XP secured."
		if win:
			summary="+13 alloy and 6 cores included   •   Riftbreaker available in Honors"
			if rift.depth:
				summary="At risk   /   %d alloy and %d cores   •   Open Rift to extract or continue"%Rift.LOOT[rift.depth]
		label_at(55,653,summary,19,Art.GOLD)
	elif result.advance:
		mission=war.stage%6
		mode=Career.MISSIONS[mission][1]
		relay=mode==1
		label_at(55,653,"Unlocked    /    "+mission_name(),21,Art.GOLD)
	else:
		label_at(55,653,field_tip(),18,Menus.AQUA)
	button(55,710,300,"Spend XP and cores",workshop,true)
	button(376,710,300,"Play menu",return_to_play)
	button(697,710,300,"Upgrade chassis",forge)
	if in_trial:
		button(1020,710,350,"Choose next route" if win else "Review routes",trial_page,true)
	elif sim.industry:
		button(1020,710,350,"New skirmish",skirmish,true)
	elif survival:
		button(1020,710,350,"Last watch    /    Try again",hall.bind(3),true)
	elif hunting:
		button(1020,710,350,"Return to hunts",hall.bind(3),true)
	elif site>=0:
		button(1020,710,350,"MARCHES    /    Return to front",march_page,true)
	elif expedition:
		button(1020,710,350,"RIFT    /    Continue or extract" if rift.depth else "New expedition",rift_page,true)
	else:
		button(1020,710,350,"Next operation" if result.advance else "Redeploy",prepare,true)
	button(1020,648,350,"Honors    /    Medals  %d"%war.honors(),honors_page)

func toggle_gore():
	gore=not gore
	config.set_value("visuals","gore",gore)
	persist()
	settings() if page=="settings" else forge()

func change_stance():
	var id=pilot(slot)
	war.stance[id]=(war.stance.get(id,0)+1)%Career.TACTICS.size()
	persist()
	if page=="workshop":
		workshop()
	else:
		forge()

func select_card(i):
	if allies[i].hp>0:
		if Input.is_key_pressed(KEY_SHIFT):
			if allies[i] in selected:
				selected.erase(allies[i])
			else:
				selected.append(allies[i])
		else:
			selected=[allies[i]]
	refresh()

func setup_planning():
	stage_objects=Node3D.new()
	world.add_child(stage_objects)
	for x in range(-17,-9):
		for z in range(-9,10,2):
			art.part(stage_objects,Vector3(x,0.04,z),Vector3(0.1,0.04,0.1),Art.ICE)
	art.part(stage_objects,Vector3(-9.55,0.03,0),Vector3(0.055,0.06,20),Art.ICE)
	if march.active>=0:
		var item=March.SUPPORT[march.support]
		var support_button=button(677,6,311,"%s   /   %d seals   ⇄"%[item[0],item[1]],cycle_support,march.support>0)
		support_button.tooltip_text=item[2]+"   •   Balance   %d"%march.seals
		field_marks.append(support_button)
	field_marks.append(button(1002,6,246,"START BATTLE    [Enter]",start_combat,true))
	for j in (2 if sim.industry else 3):
		var challenge=button(25+j*247,718,235,Cmd.BIDS[j],choose_bid.bind(j),bid==j)
		challenge.tooltip_text=Cmd.TERMS[j]
		field_marks.append(challenge)
	field_marks.append(button(818,718,165,"Spearhead",preset.bind(0)))
	field_marks.append(button(993,718,165,"Split flanks",preset.bind(1)))
	field_marks.append(button(1168,718,220,"Defensive line",preset.bind(2)))
	info=label_at(29,773,"",16,Art.GOLD)
	field_marks.append(info)

func cycle_support():
	if not staging or march.active<0:
		return
	for step in March.SUPPORT.size():
		march.support=(march.support+1)%March.SUPPORT.size()
		if march.support==1 and sim.next_barrage==INF:
			continue
		if March.SUPPORT[march.support][1]<=march.seals:
			break
	choose_bid(bid)
	warning.text=March.SUPPORT[march.support][2] if march.seals>=2 else "Win territories to earn seals. Support costs 2 or 3 seals."

func choose_bid(j):
	bid=j
	for item in field_marks:
		item.hide()
		item.queue_free()
	field_marks.clear()
	stage_objects.queue_free()
	setup_planning()
	refresh()

func preset(index):
	for i in allies.size():
		var u=allies[i]
		var offset=i-(allies.size()-1)*0.5
		var pos=Vector2(-11-absf(offset),offset*2)
		if index==1:
			pos=Vector2(-11-2*floori(i/2.0),(-1 if i%2 else 1)*(6+i%3))
		if index==2:
			pos=Vector2(-12 if u.arm.reach<4 else -16,offset*2.5)
		set_start(u,pos)
	refresh()

func set_start(u,pos):
	pos=pos.clamp(Vector2(-17,-9),Vector2(-10,9))
	if sim.free_cell(pos)==null:
		return
	u.pos=pos
	u.spawn=pos
	u.goal=null
	u.focus=null
	u.dest=null
	u.node.position=point(pos)

func position_group(p):
	if p.x> -9.5:
		sim.command.announce("Choose a position inside the blue deployment zone")
		return
	for i in selected.size():
		var offset=Vector2(-int(i/4.0)*2.3,2.3*(i%4-(mini(4,selected.size())-1)*0.5))
		set_start(selected[i],p+offset)
	refresh()

func start_combat():
	if not staging:
		return
	staging=false
	if sim.salvage or sim.relay or sim.conquest:
		for u in allies:
			u.hold=u.stance!=3
	if march.active>=0:
		march.requisition(sim)
		persist()
	if rift.active:
		persist()
	stage_objects.queue_free()
	for item in field_marks:
		item.hide()
		item.queue_free()
	field_marks.clear()
	battle_controls()
	sim.command.announce("Kill the Warden before time runs out" if sim.regicide else "Signal received   /   "+Career.GOALS[mode])
	cue(SHIELD)
	refresh()

func battle_controls():
	if sim.trial:
		shade(18,103,223,76+26*crucible.active.stage)
		trial_label=label_at(31,115,"",15,Menus.AQUA)
	dash_ready=0.
	dash_button=button(26,600,179,"D   Sprint",arm_dash)
	dash_button.tooltip_text="Click, then pick a destination. Or press D to sprint to the cursor. Recover for 16 seconds."

	if sim.industry:
		factory_controls()
	reserve_bar=label_at(589,16,"",16,Art.GOLD)
	reinforce=button(617,7,172,"G   Repair",commit_reserve.bind(false),true)
	assault=button(797,7,171,"B   Assault",commit_reserve.bind(true),true)
	reinforce.tooltip_text="All living allies restore 25% hull and gain a 3 second barrier."
	assault.tooltip_text="Ready all signature abilities and surge the wing for 6 seconds."
	reserve_bar.tooltip_text="Earn reserves from combos, kills, abilities, objectives and blocking artillery."

	formation_button=button(978,6,83,"Open" if spread==3 else "Close",formation)
	formation_button.tooltip_text="Switch spacing for group moves"
	pace_button=button(1069,6,72,"1×",toggle_pace)
	pace_button.tooltip_text="Tab    /    Toggle tactical half speed"
	button(1149,6,103,"Pause P",pause)
	command=label_at(25,728,"",17,Art.ICE)
	powers.clear()
	powers.append(button(196,718,158,"Q    Barrier  35",func(): ability(0)))
	powers.append(button(365,718,158,"E    Strike  45",func(): picking_dash=false; targeting=true; refresh()))
	powers.append(button(534,718,158,"R    Surge  30",func(): ability(2)))
	skill_button=button(706,718,317,"X    Signature",use_skill,true)
	recovery_button=button(1034,718,213,"T    Last stand",rescue)
	recovery_button.tooltip_text="Once per battle. Select a veteran below 45% hull for a cleanse, 32% repair and barrier."
	button(1259,718,151,"All   [A]",select_all_and_refresh)
	skill_hint=label_at(25,774,"",16,Art.BONE)

func select_all_and_refresh():
	select_all()
	refresh()

func use_skill():
	if staging:
		return
	if selected.size()!=1:
		sim.command.announce("Select one veteran for a signature ability")
	elif sim.command.signature(sim,selected[0]):
		cue(SHIELD)
	refresh()

func rescue():
	if staging:
		return
	if selected.size()==1 and sim.command.rally(sim,selected[0]):
		cue(SHIELD)
	else:
		sim.command.announce("Once per battle   /   Select one ally at 45% hull or less")
	refresh()

func show_order(p,enemy):
	if selected.is_empty():
		return
	var pos=enemy.pos if enemy!=null else p
	var ring=art.part(world,point(pos)+Vector3.UP*0.15,Vector3.ONE*1.5,Art.FIRE if enemy!=null else Art.ICE,3)
	var t=ring.create_tween()
	t.tween_property(ring,"scale",Vector3.ONE*0.07,0.65)
	t.tween_callback(ring.queue_free)

func refresh_command():
	var c=sim.command
	for i in allies.size():
		var u=allies[i]
		var card=hud[i]
		var hp=ceili(100*maxf(0,u.hp)/u.max_hp)
		card.disabled=hp<=0
		var destination=u.goal
		if u.focus!=null and u.focus.hp>0:
			destination=u.focus.pos
		u.path_line.visible=hp>0 and u in selected and destination!=null and destination.distance_to(u.pos)>0.2
		if u.path_line.visible:
			var midpoint=point((destination+u.pos)*0.5)+Vector3.UP*0.18
			u.path_line.position=midpoint
			u.path_line.rotation.y=atan2(destination.x-u.pos.x,destination.y-u.pos.y)
			u.path_line.scale=Vector3(0.032,0.028,destination.distance_to(u.pos))
			u.path_line.material_override=art.materials[Art.FIRE if u.focus!=null else Art.ICE]
		card.text="%d    %s    %d%%\n%s"%[i+1,unit_title(u),hp,Cmd.SKILLS[u.row[0]] if hp>0 else ("Return in %ds"%ceili(maxf(0,u.return_time)) if sim.conquest and not sim.industry else "FALLEN")]
		card.modulate=Art.FIRE if hp<=30 else (Color.WHITE if u in selected else Color("9bafa8"))
		card.get_theme_stylebox("normal").border_color=Art.ICE if u in selected else Art.STEEL
	for u in sim.troops:
		u.status_ring.visible=u.stun>0 or u.exposed>0
	for j in site_models.size():
		var site=c.sites[j]
		var color=[Art.GOLD,Art.ICE,Art.FIRE][site.owner+1]
		site_models[j][0].material_override=art.materials[color]
		site_models[j][1].modulate=color
		site_models[j][1].text=Cmd.TITLES[j]+"   "+("CONTESTED" if site.pressure==2 else "%d%%"%roundi(absf(site.control)*100))
	if sim.industry and staging:
		for pair in depot_tags:
			pair[0].text="RAID   3s"
	range_ring.visible=false
	if staging:
		status.text="DEPLOYMENT    /    "+mission_name().to_upper()+"    /    "+("Kill the Warden" if sim.regicide else Career.GOALS[mode])
		warning.text="Hover enemies for range and counters. Right click in the blue zone to reposition. Enter to engage."
		reward.text="Victory    +%d alloy    +%d cores"%payout()
		if rift.active:
			reward.text="RIFT   /   Starting puts the bonus haul at risk"
		var earned=(war.medals.get(mission_name(),0)&(1<<bid))!=0
		info.text="BONUS   +1 CORE    /    "+Cmd.TERMS[bid]+("    •    Medal already earned" if earned else "    •    New medal available")
		if endless:
			status.text="LAST WATCH    /    Endless survival"
			info.text="Bonus core   /   "+Cmd.TERMS[bid]+"    •    End between waves for victory. Survive for more loot."
			reward.text="+1 alloy per wave   •   +1 core every two"
		if training:
			info.text="PRACTICE    /    No career progress or rewards"
			reward.text="Training arena"
		if legacy.hunt>=0:
			warning.text=Legacy.WARN[legacy.hunt]
			info.text="HUNT    /    "+Legacy.PARTS[6+legacy.hunt][0]+" blueprint    •    Bonus core    /    "+Cmd.TERMS[bid]
		if march.active>=0:
			info.text="BONUS    +1 CORE AND +1 SEAL    /    "+Cmd.TERMS[bid]
			reward.text+="   +%d seals"%march.prize(march.active)[2]
			warning.text=March.CONDITIONS[march.sites[march.active].rule] if not sim.regicide else "Kill the Warden within 180s. Escort kills are optional."
		if sim.industry:
			warning.text=Industry.HELP[sim.industry.house]
			info.text="Hold the starred sector at zero for a bonus. Raid a red depot for 3s to cut enemy supply."
		if sim.salvage:
			warning.text="Hold flanks for 2s. Center opens at 18s. Interrupt enemy raids before 10s."
		if c.ttl>0:
			warning.text=c.message
		if sim.trial:
			var pick=crucible.active
			info.text=Trial.POWERS[pick.power][0]+"    •    "+Trial.POWERS[pick.power][1].replace("\n"," ")+"    /    "+Cmd.TERMS[bid]
			warning.text=Trial.FOES[pick.rule][0]+"    •    "+Trial.FOES[pick.rule][1].replace("\n"," ")
		if bid==1 and not sim.trial and not sim.industry and not training and legacy.hunt<0 and not endless:
			info.text+="    •    Hit from two sides or expose a target with X."
		return
	if sim.trial:
		var pick=crucible.active
		var list=["TRIGGERS     %d"%crucible.procs]
		for id in crucible.state(pick.house).powers+[pick.power]:
			list.append("•   "+Trial.POWERS[id][0])
		trial_label.text="\n".join(list)
	dash_button.disabled=sim.elapsed<dash_ready or selected.is_empty()
	dash_button.text="Sprint   %ds"%ceili(dash_ready-sim.elapsed) if sim.elapsed<dash_ready else "D   Sprint"
	var ready=c.momentum>=100 and c.reserve.is_empty()
	reinforce.visible=ready
	assault.visible=ready
	reserve_bar.visible=not ready
	reserve_bar.text=("RESERVE   %d / 100    •    Earn combos"%c.momentum) if c.reserve.is_empty() else "RESERVE   /   "+c.reserve.to_upper()
	if sim.conquest:
		status.text="DOMINION   %d  vs  %d   •   First to 60"%sim.score
		if warning.text.is_empty():
			warning.text="Hold the circles. 1 pt per second each. Reinforcements after 9s."
	if sim.industry:
		refresh_factory()
	if not sim.conquest:
		status.text="%03ds     "%maxi(0,ceili(180-sim.elapsed))+("RELAY    %.1f  /  %.1f"%sim.score if relay else ("CACHES    %d vs %d   / 3"%[sim.collected,sim.stolen] if sim.salvage else ("REGICIDE" if sim.regicide else "ELIMINATION")))+"    •    %d selected"%selected.size()
	if endless:
		status.text="LAST WATCH    /    Wave %d    •    %d standing"%[sim.cleared+1,allies.filter(func(u):return u.hp>0).size()]
	if paused:
		status.text="PAUSED    "+status.text
	reward.text="BONUS    "+[("Keep everyone alive" if sim.troops.all(func(u):return u.team or (u.hp>0 and u.losses==0)) else "Casualty suffered"),"Combo hits   %d / 6"%c.combo_count(sim),"Blitz   %.1f s left"%maxf(0,35-sim.elapsed)][bid]
	threat_ring.visible=c.threat_time>0 and c.target_index>=0 and sim.troops[c.target_index].hp>0
	if threat_ring.visible:
		threat_ring.position=point(sim.troops[c.target_index].pos)+Vector3.UP*0.15
		reward.text=c.focus_warning+"   %.1fs"%c.threat_time
	if c.ttl>0 and not picking_dash and not targeting and not save_error and not warning.text.begins_with("INCOMING"):
		warning.text=c.message
	skill_hint.text="1–8   Select     •     RMB   Move / focus    •    Ctrl + RMB   Attack move    •    Shift + RMB   Queue    •    M   Map    •    H   Hold    •    Space   Advance    •    Ctrl + Z/C/V   Group"
	skill_button.disabled=selected.size()!=1
	skill_button.text="X    Select one veteran"
	recovery_button.disabled=c.contingency
	recovery_button.text="Rescue spent" if c.contingency else "T    Last stand"
	if selected.size()==1:
		var u=selected[0]
		var kind=u.row[0]
		skill_hint.text=unit_title(u)+"   /   "+Cmd.HELP[kind]+"      •      T    Emergency repair below 45% hull"
		skill_button.disabled=u.stun>0 or u.reuse>0
		skill_button.text="X    "+Cmd.SKILLS[kind]+("   %.1fs"%u.reuse if u.reuse>0 else "    READY")
		range_ring.visible=true
		range_ring.position=point(u.pos)+Vector3.UP*0.042
		range_ring.scale=Vector3.ONE*Cmd.RADIUS[kind]

	if sim.industry and sim.industry.gradual:
		refresh_base(sim.industry)

func _input(event):
	if page=="battle" and anchor!=null and event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed:
		if anchor.distance_to(event.position)>9:
			var rect=Rect2(anchor,event.position-anchor).abs()
			selected=allies.filter(func(u):return u.hp>0 and rect.has_point(cam.unproject_position(point(u.pos)+Vector3.UP)))
		select_box.hide()
		anchor=null
		refresh()

func commit_reserve(offense):
	if not staging and sim.command.commit(sim,offense):
		cue(SHIELD)
		refresh()

func toggle_pace():
	if staging:
		return
	pace=0.5 if pace==1.0 else 1.0
	pace_button.text="½×" if pace<1 else "1×"

func restore_mode():
	if not home_mode.is_empty():
		mission=home_mode[0]
		mode=home_mode[1]
		relay=home_mode[2]
		home_mode=[]

func leave_field():
	if page=="withdraw":
		return
	if staging or training:
		forge()
		return
	var previous=paused
	paused=true
	page="withdraw"
	var dialog=ConfirmationDialog.new()
	dialog.title="Abandon the Rift?" if rift.active else "Leave the battle?"
	dialog.dialog_text="Retreat ends this run and forfeits the bonus haul.\nPreviously banked resources and XP stay safe."
	if not rift.active:
		dialog.dialog_text="Return to the Forge without finishing this battle? Banked resources stay safe."
	dialog.ok_button_text="Abandon run" if rift.active else "Return to Forge"
	dialog.cancel_button_text="Keep fighting"
	ui.add_child(dialog)
	dialog.confirmed.connect(forge)
	dialog.canceled.connect(func():
		page="battle"
		paused=previous
		dialog.queue_free()
		refresh())
	dialog.popup_centered()

func rift_page():
	if page=="report":
		forge()
	overlay("THE RIFT    /    EXPEDITION","rift")
	var d=rift.depth
	label_at(54,99,"Three linked battles    •    Keep normal rewards and XP after each fight    •    Full clears   %d"%rift.clears,19,Art.ICE)
	for i in 3:
		var x=54+449*i
		var color=Art.GOLD if i==d else (Art.ICE if i<d else Art.STEEL)
		var panel=shade(x,151,433,192)
		panel.color=Color("19242bf5") if i==d else Color("11161bf5")
		var edge=shade(x,151,433,3)
		edge.color=color
		label_at(x+17,165,"0%d    /    "%(i+1)+("SECURED" if i<d else ("UP NEXT" if i==d else "LOCKED")),15,color)
		label_at(x+17,194,Rift.TITLES[i],25)
		label_at(x+17,234,Rift.INTEL[i],15)
		label_at(x+17,265,Rift.DANGER[i],15,Art.FIRE)
		label_at(x+17,301,("Total haul    %d alloy    /    %d core"%Rift.LOOT[i+1])+("s" if i else ""),18,Art.GOLD)
	label_at(54,366,"FIELD REPAIRS    /    +25% after a win, minimum 40%    •    Replacements arrive at 60%",18,Art.ICE)
	for i in rows.size():
		var x=54+i*167
		var hp=rift.fraction(pilot(i))
		label_at(x,408,"%s   %d%%"%[legacy.title(pilot(i)),roundi(hp*100)],16)
		shade(x,439,147,6).color=Art.STEEL
		shade(x,439,147*hp,6).color=Art.ICE if hp>=0.65 else Art.FIRE
	if d:
		label_at(54,477,"CHOOSE ONE FIELD KIT    /    Next battle only",18,Art.ICE)
		for i in 3:
			button(54+449*i,517,433,Rift.KITS[i],select_kit.bind(i),rift.kit==i)
			label_at(54+449*i,572,Rift.EFFECTS[i],17,Art.GOLD if rift.kit==i else Art.BONE)
	else:
		label_at(54,488,"Win to unlock field kits. Between battles, return to the Forge to spend XP and refit your wing.",20)
		label_at(54,532,"Extract early to bank the current haul, or clear the third battle to collect the full bonus automatically.",18,Art.GOLD)
	label_at(54,629,"Defeat, retreat or quitting mid-fight costs the haul. Clear all three to unlock Riftbreaker in Honors.",18,Art.FIRE)
	label_at(54,662,"Progress saves between battles. You can leave deployment safely before combat starts.",16,Art.BONE)
	button(54,714,433,"Refit wing    /    %d of 600 points"%F.total(rows),forge)
	button(503,714,433,("Extract    +%d alloy    +%d core"%Rift.LOOT[d])+("" if d==1 else "s"),cash_out).disabled=d==0
	var ready=F.valid(rows) and (d==0 or rift.kit>=0)
	button(952,714,433,"Plan deployment    →" if ready else ("Choose a kit" if F.valid(rows) else "Refit wing first"),enter_rift,true).disabled=not ready

func select_kit(i):
	rift.kit=i
	rift_page()

func enter_rift():
	if page!="rift" or not F.valid(rows) or (rift.depth>0 and rift.kit<0):
		return
	home_mode=[mission,mode,relay]
	rift.active=true
	mission=Rift.MAPS[rift.depth]
	mode=Rift.MODES[rift.depth]
	relay=mode==1
	prepare()

func cash_out():
	if page!="rift" or rift.depth==0:
		return
	var haul=rift.extract()
	ore+=haul[0]
	war.shards+=haul[1]
	persist()
	forge("Banked   +%d alloy   +%d cores"%haul)

func march_page():
	if sim!=null:
		forge()
	overlay("THE MARCHES    /    %02d"%(march.serial+1),"march")
	label_at(55,101,march.region.to_upper(),24,Art.GOLD)
	label_at(55,145,"Take both sites on a route to cut a supply line. One cut opens the Citadel.",18)
	label_at(55,195,"01    /    OUTPOSTS",15,Art.ICE)
	label_at(395,195,"02    /    SUPPLY LINES",15,Art.ICE)
	label_at(737,195,"03    /    CAPITAL",15,Art.ICE)
	for lane in 3:
		var y=230+133*lane
		var cut=march.taken(lane*2+1)
		shade(55,y+42,635,3).color=Art.ICE if march.taken(lane*2) else Art.STEEL
		shade(687,y+42,26,3).color=Art.ICE if cut else Art.STEEL
		shade(711,min(y+42,405),3,abs(y+42-405)+3).color=Art.ICE if cut else Art.STEEL
		for j in 2:
			var id=lane*2+j
			var x=55+340*j
			var site=march.sites[id]
			var taken=march.taken(id)
			var available=march.open(id)
			shade(x,y,294,89).color=Color("153237") if taken else Color("111920")
			var title=March.SITES[id]+("    /    Held" if taken else ("    /    Locked" if not available else ""))
			button(x,y,294,title,inspect_site.bind(id),march.selected==id)
			label_at(x+12,y+54,March.MODES[site.mode]+"   •   "+F.HOUSES[site.foe],15,Art.ICE if taken else Art.BONE)
		label_at(395,y+94,("CUT    /    " if cut else "Stops    /    ")+March.DEFENSES[lane],15,Art.ICE if cut else Art.GOLD)
	shade(711,405,28,3).color=Art.STEEL
	button(737,383,174,"Citadel" if march.open(6) else "Citadel   /   Locked",inspect_site.bind(6),march.selected==6)
	label_at(740,436,"%d / 3 lines cut"%march.cuts(),16,Art.ICE)
	shade(938,108,449,548).color=Color("12191ffb")
	var i=march.selected
	var pick=march.sites[i]
	label_at(967,129,"TARGET    /    "+March.SITES[i].to_upper(),23,Art.GOLD)
	label_at(967,180,F.HOUSES[pick.foe]+"    •    "+March.MODES[pick.mode],18,Art.ICE)
	if i==6:
		label_at(967,226,"Kill the Warden within 180 seconds.",18)
		for lane in 3:
			var cut=march.taken(lane*2+1)
			label_at(967,274+lane*32,("Offline" if cut else "Active")+"    /    "+March.DEFENSES[lane],16,Art.ICE if cut else Art.FIRE)
		label_at(967,367,"Live escorts halve weapon hits and return in 12s." if not march.taken(3) else "Escorts cannot shield or reinforce.",15,Art.BONE)
		label_at(967,400,"+4 seals per active defense. Victory starts\na new region and closes this one.",16)
	else:
		label_at(967,226,Career.GOALS[pick.mode],19)
		label_at(967,274,March.CONDITIONS[pick.rule],17,Art.FIRE)
		var tip=["Use piercing weapons or a strike.","Hold your ground and cover the flanks.","Split your wing. Watch for red circles.","Save charge for your first engagement.","Expose targets and focus fire.","Use a barrier to survive the first rush."]
		label_at(967,310,tip[pick.rule],16)
		if i==3:
			label_at(967,346,"Escorts halve hits on the Warden and respawn.",15)
		label_at(967,388,("Capture to unlock "+March.SITES[i+1] if i%2==0 else "Cuts    /    "+March.DEFENSES[i>>1]) if not march.taken(i) else "Territory secured.",17,Art.ICE)
	var loot=march.prize(i)
	label_at(967,475,"VICTORY    /    %d alloy    %d cores    %d seals"%loot,17,Art.GOLD)
	label_at(967,514,"Complete your bonus for +1 core and +1 seal.",16)
	var ready=march.open(i) and F.valid(rows)
	var action="Plan assault    →" if ready else ("Already held" if march.taken(i) else ("Refit wing first" if march.open(i) else "Route locked"))
	button(967,579,389,action,enter_march,true).disabled=not ready
	label_at(55,670,"CAPITALS    /    Foundry   %d      Thorn   %d      Court   %d"%march.crowns,17,Art.BONE)
	label_at(544,670,"Most defenses beaten    %d / 2"%march.best,16,Art.GOLD)
	var plan=march.equipped[F.house(rows[0])]
	label_at(55,729,"Field manual    /    "+("No tactic equipped" if plan<0 else March.PLANS[plan][0]),18,Art.ICE)
	button(532,714,379,"Refit    /    "+F.HOUSES[F.house(rows[0])],forge)
	button(938,714,449,"FIELD MANUAL    /    %d seals"%march.seals,manual_page,true)

func inspect_site(i):
	march.selected=i
	march_page()

func enter_march():
	if page!="march" or not march.open(march.selected) or not F.valid(rows):
		return
	home_mode=[mission,mode,relay]
	march.support=0
	march.active=march.selected
	mission=-1
	mode=2 if march.active==6 else march.sites[march.active].mode
	relay=mode==1
	prepare()

func manual_page():
	overlay("FIELD MANUAL    /    %d SEALS"%march.seals,"manual")
	var house=F.house(rows[0])
	label_at(55,108,"Unlock once for all factions. Equip one tactic per faction across all modes. Click again to unequip.",18)
	label_at(55,153,"ACTIVE WING    /    "+F.HOUSES[house].to_upper(),18,Art.ICE)
	for i in March.PLANS.size():
		var x=55+(i%2)*676
		var y=205+(i>>1)*151
		var plan=March.PLANS[i]
		var on=march.equipped[house]==i
		var unlocked=march.owned & (1<<i)
		shade(x,y,650,132).color=Color("123336") if on else Color("151b21")
		label_at(x+20,y+18,plan[0],22,Art.GOLD if on else Art.BONE)
		label_at(x+20,y+82,plan[1],17)
		var action="Equipped" if on else ("Equip" if unlocked else "Buy & equip    /    %d seals"%plan[2])
		button(x+382,y+14,247,action,toggle_plan.bind(i),on).disabled=not unlocked and march.seals<plan[2]
	label_at(55,685,"Win Marches battles to earn seals. Defeat leaves your land and unlocked tactics intact.",17,Art.GOLD)
	button(55,731,320,"Return to the Marches",march_page,true)

func toggle_plan(i):
	if page!="manual":
		return
	march.buy(F.house(rows[0]),i)
	persist()
	manual_page()

func hall(tab=0):
	if sim!=null:
		forge()
	section=tab
	overlay("BLOODLINES    /    "+F.HOUSES[F.house(rows[0])].to_upper(),"hall")
	var h=F.house(rows[0])
	var id=pilot(slot)
	for j in 3:
		button(55+j*334,100,320,["Service records","Fabricator","Research","Boss hunts"][j],hall.bind(j),tab==j)
	label_at(55,163,"SCRAP   %d        BIOMASS   %d        GENES   %d"%legacy.stock,18,Art.GOLD)
	label_at(880,163,"FACTION INSIGHT   %d"%legacy.insight[h],18,Art.ICE)
	if tab<2:
		for i in rows.size():
			var member=pilot(i)
			var prefix="★   " if legacy.leader[h]==member else ""
			button(55,218+58*i,238,prefix+legacy.title(member),pick_record.bind(i),i==slot)
		button(55,714,238,"Veteran training",workshop)
	if tab==0:
		var b=legacy.logbook(id)
		label_at(341,219,legacy.title(id).to_upper()+"    /    "+F.FRAMES[rows[slot][0]].name,26,Art.GOLD)
		label_at(341,274,"Battles   %d      Wins   %d      Survived   %d      Direct kills   %d      Damage   %d"%[b.battles,b.wins,b.survived,b.kills,b.damage],19)
		label_at(341,319,"Last action    /    "+b.last,17,Art.ICE)
		var feats=[["Butcher",b.kills,10,"+6% weapon damage"],["Kingslayer",b.chiefs,1,"+1 pierce"],["Unbroken",b.close,2,"+15 hull"]]
		for j in 3:
			var f=feats[j]
			var x=341+343*j
			shade(x,372,326,122).color=Color("143235") if f[1]>=f[2] else Color("161f26")
			label_at(x+16,385,"%s    %d / %d"%[f[0],f[1],f[2]],19,Art.GOLD)
			label_at(x+16,423,["Direct kills","Direct Warden kills","Win alive at 25% HP or lower"][j],16)
			label_at(x+16,452,f[3],16,Art.ICE)
		var name_box=LineEdit.new()
		name_box.position=Vector2(341,528)
		name_box.size=Vector2(188,44)
		name_box.max_length=9
		name_box.text=legacy.title(id)
		ui.add_child(name_box)
		button(539,528,148,"Rename",func():
			var value=name_box.text.strip_edges()
			if value!="":
				legacy.aliases[id]=value
			hall())
		button(703,528,297,"Trim    /    "+["Gold","Frost","Ember","Ivory"][legacy.colors.get(id,0)],func():
			legacy.colors[id]=(legacy.colors.get(id,0)+1)%4
			hall())
		button(1018,528,330,"Stand down" if legacy.leader[h]==id else "Appoint commander",func():
			legacy.leader[h]=-1 if legacy.leader[h]==id else id
			hall(),legacy.leader[h]==id)
		label_at(341,600,"One commander per faction. While alive, their wing gains 10% weapon damage within 5 m of them.",17)
		label_at(341,649,"Records begin with this update. Earned traits and crafted gear follow the veteran across refits.",17,Art.ICE)
		button(341,714,308,"Inspect in Forge",forge,true)

	elif tab==1:
		label_at(321,212,legacy.title(id)+"    /    One weapon, armor and legendary upgrade per veteran. One bearer per item.",18,Art.ICE)
		for i in 9:
			var p=Legacy.PARTS[i]
			var y=257+i*53
			var owner=legacy.owner(i)
			var known=legacy.made & (1<<i)
			var locked=i>=6 and legacy.trophies[i-6]==0
			label_at(321,y+9,p[1],15,Art.GOLD)
			label_at(429,y+8,p[0],17)
			label_at(610,y+9,p[2],15)
			var action="Craft   /   %d %s"%[p[4],Legacy.MATS[p[3]]]
			if locked:
				action="Hunt    /    "+Legacy.BOSSES[i-6]
			elif known:
				action="Remove" if owner==id else ("Equip" if owner<0 else "Take from "+legacy.title(owner))
			var btn=button(1114,y,264,action,craft_part.bind(i),owner==id)
			btn.disabled=locked or (not known and legacy.stock[p[3]]<p[4])
		label_at(321,749,"Defeat Foundry for scrap, Thorn for biomass or Court for genes. Craft once and transfer freely.",17,Art.ICE)
	elif tab==2:
		label_at(55,224,"Win for 2 insight. Losses and draws grant 1. Research applies to every veteran in this faction.",19)
		for i in 4:
			var x=55+(i%2)*670
			var y=288+(i>>1)*178
			var tech=Legacy.TREES[h][i]
			var known=legacy.research[h] & (1<<i)
			var on=known and (i<2 or legacy.branch[h]==i)
			var locked=i>0 and not (legacy.research[h] & (1<<(mini(i,2)-1)))
			shade(x,y,650,156).color=Color("143235") if on else Color("151b22")
			label_at(x+20,y+20,["I","II","III A","III B"][i]+"    /    "+tech[0],22,Art.GOLD)
			label_at(x+20,y+90,tech[1],18)
			var action="Active" if on else ("Switch" if known else ("Locked" if locked else "%d insight"%Legacy.COST[i]))
			button(x+413,y+51,213,action,study.bind(i),on).disabled=on or locked or (not known and legacy.insight[h]<Legacy.COST[i])
		label_at(55,687,"Complete I and II in order. Unlock both final branches to switch between them freely. Only one can be active.",18,Art.ICE)
	else:
		label_at(55,215,"Kill a rival within 180 seconds. Defeat adds armor up to +3. Victory resets armor and raises future hull.",18)
		for i in 3:
			var x=55+i*446
			shade(x,273,425,413).color=Color("151b22")
			label_at(x+19,295,Legacy.BOSSES[i].to_upper(),24,Art.GOLD)
			label_at(x+19,344,F.HOUSES[i]+"    /    %d trophies"%legacy.trophies[i],17)
			label_at(x+19,382,"Armor +%d     •     Extra hull +%d"%[legacy.scars[i],mini(6,legacy.trophies[i])*25],16,Art.FIRE)
			var danger=label_at(x+19,427,Legacy.WARN[i],17)
			danger.size.x=382
			danger.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			label_at(x+19,511,"Blueprint    /    "+Legacy.PARTS[i+6][0],18,Art.GOLD)
			label_at(x+19,554,"Victory    +7 "+Legacy.MATS[i],17,Art.ICE)
			button(x+19,611,385,"Hunt    →" if F.valid(rows) else "Refit first",launch_hunt.bind(i),true).disabled=not F.valid(rows)
		button(501,720,425,"Last watch    /    Endless survival",launch_hunt.bind(-2),true).disabled=not F.valid(rows)
		label_at(951,730,"Faction record    /    %d waves"%legacy.waves[h],18,Art.ICE)
		button(55,720,425,"Practice    /    No rewards",launch_hunt.bind(-1)).disabled=not F.valid(rows)

func pick_record(i):
	slot=i
	hall(section)

func craft_part(i):
	legacy.craft(pilot(slot),i)
	hall(1)

func study(i):
	legacy.study(F.house(rows[0]),i)
	hall(2)

func launch_hunt(i):
	if page not in ["hall","battles"] or not F.valid(rows):
		return
	home_mode=[mission,mode,relay]
	legacy.hunt=maxi(-1,i)
	training=i==-1
	endless=i==-2
	mission=-1
	mode=2
	relay=false
	prepare()

func wave_break():
	targeting=false
	anchor=null
	select_box.hide()
	warning.text="Choose whether to extract or continue."
	status.text="LAST WATCH    /    Regroup"
	var curtain=shade(0,0,1440,810)
	curtain.color=Color(0,0,0,.31)
	curtain.mouse_filter=Control.MOUSE_FILTER_STOP
	interval=[curtain,
		shade(310,261,820,274),
		label_at(352,288,"WAVE %d CLEARED    /    Next attack from the "%sim.cleared+("west" if sim.cleared%2 else "east"),24,Art.GOLD),
		label_at(352,346,"Survivors restore 30% hull. Enemies gain 18 HP and 10% weapon damage.",18),
		label_at(352,389,"Earned   +%d alloy   /   +%d cores   /   +%d materials even on defeat."%[sim.cleared,sim.cleared>>1,sim.cleared],17,Art.ICE),
		button(352,453,340,"Extract with victory",resume_watch.bind(true)),
		button(723,453,355,"Hold the line",resume_watch.bind(false),true)]

func resume_watch(extract):
	if not sim.intermission:
		return
	for item in interval:
		item.queue_free()
	interval.clear()
	if extract:
		sim.intermission=false
		sim.winner=0
		finish_sortie()
		return
	for ring in markers.values():
		ring.queue_free()
	markers.clear()
	sim.next_wave()
	paused=false
	refresh()

func rival_armor(body):
	var parent=body.hull
	for side in [-1,1]:
		match legacy.hunt:
			0:
				for i in 3:
					var p=Vector3(side*(.63+.2*i),.7-i*.13,.42)
					art.part(parent,p,Vector3(.18,1.55,.2),Art.STEEL,8)
					art.part(parent,p+Vector3.UP*.78,Vector3(.14,.14,.14),Art.ICE,1)
			1:
				for i in 5:
					var p=Vector3(side*(.57+.17*i),.43-i*.12,.12)
					art.part(parent,p,Vector3(.37,2.0,.42),Color("863440"),5).rotation.z=-side*(.33+.17*i)
					art.part(parent,p+Vector3.FORWARD*.15,Vector3(.18,.59,.18),Art.FIRE,5)
			2:
				for i in 4:
					var p=Vector3(side*(.42+i*.22),.95-i*.15,.33)
					art.part(parent,p,Vector3(.2,1.6-i*.16,.22),Art.GOLD,5).rotation.z=-side*(.68+i*.12)
		for j in legacy.scars[legacy.hunt]:
			art.part(parent,Vector3(side*.62,.16+j*.13,-.35),Vector3(.56,.1,.19),Art.FIRE,4)

func draw_unit(u):
	u.node=Node3D.new()
	world.add_child(u.node)
	u.node.position=point(u.pos)
	art.contact(u.node,3.2*F.FRAMES[u.row[0]].scale)
	u.body=art.model(u.node,u.row)
	u.body.contact.connect(footfall)
	insignia(u.body,u)
	if u.get("warden",false):
		u.body.scale*=1.38
		if legacy.hunt>=0:
			rival_armor(u.body)
	if u.team and (u.relic==4 or u.get("warden",false)):
		var tag=Label3D.new()
		tag.text="WARDEN" if u.relic!=4 else "HEALER"
		if legacy.hunt>=0:
			tag.text=Legacy.BOSSES[legacy.hunt].to_upper()
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.position.y=4.4 if legacy.hunt>=0 else 3.2
		tag.pixel_size=0.018
		u.node.add_child(tag)
	u.body.rotation.y=PI/2 if u.team else -PI/2
	u.ring=art.part(u.node,Vector3.UP*0.07,Vector3.ONE,Art.ICE,3)
	u.aura=art.part(u.node,Vector3.UP*0.45,Vector3.ONE*1.18,Art.GOLD,3)
	u.bar=art.part(u.node,Vector3.UP*2.5,Vector3(1.6,0.09,0.09),Art.FIRE if u.team else Art.ICE)
	var effect_ring=art.part(u.node,Vector3.UP*0.32,Vector3.ONE*1.21,Art.GOLD,3)
	effect_ring.visible=false
	u.status_ring=effect_ring
	if not u.team:
		u.path_line=art.part(world,Vector3.ZERO,Vector3.ONE,Art.ICE)
		u.path_line.visible=false

func unit_title(u):
	return F.FRAMES[u.row[0]].name+" +" if u.get("recruit",false) else legacy.title(u.veteran)

func build_sites():
	depot_tags.clear()
	for pos in Industry.DEPOTS:
		var base=Node3D.new()
		world.add_child(base)
		base.position=point(pos)
		art.contact(base,4.)
		var ring=art.part(base,Vector3.UP*.09,Vector3.ONE*2.2,Art.FIRE,3)
		for side in [-1,1]:
			art.part(base,Vector3(side*.48,.6,0),Vector3(.65,1.2,1.3),Art.STEEL,4)
			art.part(base,Vector3(side*.48,1.22,0),Vector3(.38,.07,.89),Art.FIRE,4)
		var tag=Label3D.new()
		tag.no_depth_test=true
		tag.position.y=2.3
		tag.font_size=30
		tag.pixel_size=.019
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		base.add_child(tag)
		depot_tags.append([tag,ring])

	mine_tags.clear()
	var house=sim.industry.house
	for pos in [Industry.HOME]+(Industry.SOURCES if house!=2 else []):
		var root=Node3D.new()
		world.add_child(root)
		root.position=point(pos)
		var base=pos==Industry.HOME
		art.contact(root,3.7)
		art.part(root,Vector3.UP*.08,Vector3.ONE*(1.42 if base else 1.95),Art.ICE if base else Art.GOLD,3)
		for i in 6:
			var angle=i*TAU/6
			var height=.48+.19*(i%3)
			var bit=art.part(root,Vector3(cos(angle),height*.42,sin(angle))*.87,Vector3(.46,height,.55),[Art.STEEL,Color("771c36"),Art.GOLD][house],5 if house==1 else 4)
			bit.rotation=Vector3(.23,-angle,.21)
		var tag=Label3D.new()
		tag.position.y=2.1
		tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		tag.font_size=32
		tag.pixel_size=.018
		tag.no_depth_test=true
		tag.text=["FOUNDRY","NEST","GATE"][house] if base else ("ORE" if house==0 else "ROOT")
		root.add_child(tag)
		if not base:
			mine_tags.append(tag)

func factory_controls():
	shade(18,106,226,129)
	front_info=label_at(32,117,"",16,Menus.HONEY)
	supply_info=label_at(32,168,"",15,Menus.MUTED)
	rally_button=button(18,242,226,"",cycle_rally)
	rally_button.tooltip_text="New recruits attack move to the chosen sector. Existing troops keep their orders."
	field_rewards=[button(18,293,226,"Repair + supplies",spend_token.bind(false),true),button(18,344,226,"Load heavy strikes",spend_token.bind(true),true)]
	field_rewards[0].tooltip_text="Spend one bonus to repair 20% hull and receive 60 resources."
	field_rewards[1].tooltip_text="Spend one bonus to gain 45 charge and upgrade the next two E strikes from 39 to 65 damage."

	build_buttons.clear()
	factory_panel=shade(1180,101,240,129+sim.industry.plans.size()*33)
	production=label_at(1193,112,"",18,Art.GOLD)
	factory_info=label_at(1193,140,"",15,Art.ICE)
	for i in sim.industry.plans.size():
		var row=sim.industry.plans[i]
		var b=button(1190,172+33*i,220,"%s • %s   %d"%[F.FRAMES[row[0]].name,F.weapon(row).name.split(" ")[0],sim.industry.price(i)],buy_unit.bind(i))
		b.add_theme_font_size_override("font_size",14)
		b.size.y=30
		b.tooltip_text="Copy design %d with chassis upgrades and equipment. Veteran talents and relics stay with the original."%(i+1)
		build_buttons.append(b)
	refund=button(1190,172+33*sim.industry.plans.size(),220,"Cancel last   /   Refund",cancel_unit)
	refund.add_theme_font_size_override("font_size",14)

	if sim.industry.gradual:
		build_next=button(1190,173,220,"",construct,true)
		build_next.add_theme_font_size_override("font_size",15)
		structures.clear()

func buy_unit(i):
	if sim.industry.enqueue(sim,i):
		cue(CACHE)
	refresh()

func cancel_unit():
	sim.industry.cancel()
	refresh()

func refresh_factory():
	var f=sim.industry
	var count=f.living(sim)
	var time=ceili(f.deadline-sim.elapsed)
	var sector=["A","B","C"][f.bounty]
	front_info.text="BONUS   %s     •     %ds\nOccupy at zero"%[sector,time]
	supply_info.text="Enemy supply    %d\nRaids   %d    •    Bonuses   %d"%[floori(f.supply),f.raids,f.tokens]
	rally_button.text="Rally    /    "+["Home","Sector A","Sector B","Sector C"][f.rally+1]+"   ⇄"
	for b in field_rewards:
		b.visible=f.tokens>0
	var bonus_tag=site_models[f.bounty][1]
	bonus_tag.text="★ "+bonus_tag.text+"   %ds"%time
	bonus_tag.no_depth_test=true
	for i in 2:
		var tag=depot_tags[i][0]
		tag.text="RAID   3s"
		tag.modulate=Color("ff9276")
		if f.downtime[i]>0:
			tag.text="OFFLINE  %ds"%ceili(f.downtime[i])
			tag.modulate=Art.ICE
		elif f.breach[i]>0:
			tag.text="RAID  %.1fs"%(3.-f.breach[i])
		depot_tags[i][1].visible=f.downtime[i]<=0
	production.text="%s  %d     •     %d/8"%[Industry.NAMES[f.house].to_upper(),floori(f.stock),count]
	factory_info.text="Choose a design" if count<8 else "Field limit reached"
	if f.jobs.size():
		var job=f.jobs[0]
		factory_info.text="%s   %ds     Queue %d/3"%[F.FRAMES[f.plans[job.index][0]].name,ceili(job.time),f.jobs.size()]
	for i in f.plans.size():
		build_buttons[i].disabled=f.stock<f.price(i) or count+f.jobs.size()>=8 or f.jobs.size()>=3
	refund.disabled=f.jobs.is_empty()
	if f.house==1:
		for i in mine_tags.size():
			mine_tags[i].text="+4 / s" if f.roots[i]>=3 else "ROOT  %ds"%ceili(3-f.roots[i])
	for i in allies.size():
		var u=allies[i]
		if u.hp>0 and u.get("haul",-1)>=0:
			hud[i].text=hud[i].text.split("\n")[0]+("\nReturning ore" if u.get("cargo",false) else "\nMining")
	status.text="LONG WAR    %d vs %d   /   300     •    %ds"%[sim.score[0],sim.score[1],ceili(Industry.TIME-sim.elapsed)]
	if not warning.text.begins_with("INCOMING") and not picking_dash and not targeting and not save_error:
		warning.text=Industry.HELP[f.house]+("   +%d/s"%f.rate if f.house else "")

func deliver(u):
	draw_unit(u)
	var index=allies.find_custom(func(v):return v.hp<=0)
	if index<0:
		index=allies.size()
		allies.append(u)
		var card=button(25+index*174,663,166,"",select_card.bind(index))
		card.add_theme_font_size_override("font_size",14)
		hud.append(card)
	else:
		allies[index].path_line.hide()
		selected.erase(allies[index])
		allies[index]=u
	hud[index].tooltip_text=Cmd.HELP[u.row[0]]
	impact(u.node.position,Art.ICE,1.3)
	cue(CACHE)

func cycle_rally():
	sim.industry.rally=(sim.industry.rally+2)%4-1
	refresh()

func spend_token(offense):
	if sim.industry.spend(sim,offense):
		cue(SHIELD)
		refresh()

func arm_dash():
	targeting=false
	picking_dash=not picking_dash
	refresh()

func sprint(dest=null):
	if staging or selected.is_empty() or sim.elapsed<dash_ready:
		return
	if dest==null:
		var mouse=get_viewport().get_mouse_position()
		var pos=Plane(Vector3.UP,0).intersects_ray(cam.project_ray_origin(mouse),cam.project_ray_normal(mouse))
		dest=Vector2(pos.x,pos.z)
	if sim.free_cell(dest)==null:
		sim.command.announce("Choose open ground to sprint")
		return
	targeting=false
	picking_dash=false
	dash_ready=sim.elapsed+(7. if sim.trial and crucible.has_power(10) else 16.)
	for h in sim.hazards:
		if h.team and h.time<=1.5:
			h.dodging=selected.filter(func(u):return u.hp>0 and u.pos.distance_to(h.pos)<=h.radius)
	order(dest,null)
	for u in selected:
		u.dash_until=sim.elapsed+1.6
		if sim.trial and crucible.has_power(1):
			crucible.procs+=1
			crucible.barrier(sim,u,3.)
		art.plume(world,point(u.pos),Art.ICE,1.25,Art.SMOKE,.4)
	cue(SHIELD)
	refresh()

func trial_page():
	if sim!=null: forge()
	Menus.trial_routes(self)

func change_tier():
	var r=crucible.state(F.house(rows[0]))
	if not r.powers.is_empty(): return
	r.tier=(r.tier+1)%3
	persist()
	trial_page()

func launch_trial(index):
	if page!="crucible" or not F.valid(rows): return
	home_mode=[mission,mode,relay]
	crucible.start(F.house(rows[0]),index)
	mission=-1
	mode=2 if crucible.active.mode==4 else crucible.active.mode
	relay=mode==1
	bid=1
	if buildup: deploy(false)
	else: prepare()

func field_tip():
	if sim.winner==0:
		var star=allies[0]
		for u in allies:
			if u.dealt>star.dealt: star=u
		return "%s led weapon damage with %d. Try a different loadout to beat that mark."%[unit_title(star),roundi(star.dealt)]
	if sim.salvage:
		return "You banked %d caches. Send two scouts wide and regroup before the center opens."%sim.collected
	if sim.relay:
		return "Relay time   %ds vs %ds. Press F to follow the moving beacon."%sim.score
	if sim.conquest:
		return "Captured %d sectors. Split into two groups to contest two circles."%sim.command.captures
	if sim.regicide:
		return "Break the escort shield, then save a sprint for the Sovereign’s half-hull barrage."
	if sim.command.casts==0: return "No signatures used. Select a veteran in range and press X."
	return "Try a stun with X just before your strike lands for 50% extra damage."

func trial_archive():
	Menus.archive(self)

func pin_power(id):
	var r=crucible.state(F.house(rows[0]))
	if page!="archive" or r.clears<1 or not r.powers.is_empty() or not (r.archive & (1<<id)): return
	r.pinned=-1 if r.pinned==id else id
	persist()
	trial_page()

func return_to_play():
	forge()
	battles()

func construct():
	if sim.industry.construct():
		cue(CACHE)
		refresh()

func raise_structure(f,index):
	var node=Node3D.new()
	world.add_child(node)
	structures.append(node)
	node.position=point(Vector2(-16,[-4,4,7][index]))
	art.contact(node,3.2)
	var shell=[Art.STEEL,Color("61253a"),Color("ac8344")][f.house]
	var shape=5 if f.house==1 else 4
	art.part(node,Vector3.UP*.26,Vector3(2.1,.54,2.35),shell,shape)
	for i in 4+index:
		var yaw=TAU*i/(4+index)
		var p=Vector3(cos(yaw),0,sin(yaw))*.85
		var h=1.+index*.34+.35*(i%2)
		var pillar=art.part(node,p+Vector3.UP*h*.5,Vector3(.48,h,.61),shell,shape)
		pillar.rotation=Vector3(.16,-yaw,.12)
		art.part(node,p+Vector3.UP*h,Vector3(.29,.13,.28),Art.ICE,shape)
	art.part(node,Vector3.UP*.94,Vector3(.81,1.35,.81),Art.GOLD,shape)

func refresh_base(f):
	while structures.size()<f.tier: raise_structure(f,structures.size())
	var tech=f.tier
	status.text="SKIRMISH    %d vs %d    /    300     •    %ds"%[sim.score[0],sim.score[1],ceili(Industry.TIME-sim.elapsed)]
	if paused: status.text="PAUSED    "+status.text
	build_next.visible=tech<3
	if tech<3:
		var title=Industry.STRUCTURES[f.house][tech]
		build_next.text=title+"    "+(str(ceili(f.remaining))+"s" if f.remaining>0 else str(Industry.COSTS[tech]))
		build_next.disabled=f.remaining>0 or f.stock<Industry.COSTS[tech]
		build_next.tooltip_text=["Steady income of 1.5 per second and Sprint","Unlock light designs, Barrier and signature skills","Unlock heavy designs and all support powers"][tech]
		if f.jobs.is_empty(): factory_info.text=["Build for steady income","Unlock troop production","Unlock heavy units"][tech]
		front_info.text="BASE    /    %d of 3\n"%tech+("Building "+title if f.remaining>0 else "Next   "+title)
		var income="+1.5 / s   Base" if tech else "Gathering"
		if f.house>0: income="+%.1f / s   Income"%(f.rate+(1.5 if tech else 0.))
		supply_info.text=income+"\n"+("Enemy deploys in %ds"%ceili(32.-sim.elapsed) if sim.elapsed<32 else "Hold A, B or C")
		site_models[f.bounty][1].text=site_models[f.bounty][1].text.trim_prefix("★ ").rsplit("   ",true,1)[0]
		for pair in depot_tags: pair[0].text="Depot"
	var y=221 if tech<3 else 172
	for i in build_buttons.size():
		var b=build_buttons[i]
		b.visible=f.available(i)
		if b.visible:
			b.position.y=y
			y+=33
	refund.visible=not f.jobs.is_empty()
	refund.position.y=y
	factory_panel.size.y=y-96+(47 if refund.visible else 0)
	rally_button.visible=tech>=2
	dash_button.visible=tech>=1
	powers[0].visible=tech>=2
	skill_button.visible=tech>=2
	for b in [powers[1],powers[2],recovery_button,reserve_bar,reinforce,assault]:
		if tech<3: b.hide()
	for b in [powers[1],powers[2],recovery_button]: b.visible=tech>=3
	command.visible=tech>=2
	if tech<3:
		reward.text="Hold sectors    •    First to 300"
		skill_hint.text="Left click to select     •     Right click to move or attack     •     A selects fighters"
		if allies[1].get("worker",false) and allies[1].hp>0: skill_hint.text+="     •     2 selects your starting gatherer"
		if not warning.text.begins_with("INCOMING") and not targeting and not picking_dash and not save_error:
			warning.text="Train units on the right. Send them to A, B or C to score."
			if tech<2:
				var task="Build "+Industry.STRUCTURES[f.house][tech]+" on the right." if f.remaining<=0 else "Construction underway."
				warning.text=task+"    "+["Your courier starts on the northern vein.","Your gatherer starts on the northern pool.","Your envoy starts with orders to claim A."][f.house]
				if sim.elapsed>7: warning.text=task+"    "+Industry.HELP[f.house]
