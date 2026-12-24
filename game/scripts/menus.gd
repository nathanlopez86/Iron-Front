extends RefCounted

const F=preload("forge.gd")
const Art=preload("art.gd")
const C=preload("career.gd")
const INK=Color("0b1016")
const PANEL=Color("121b24")
const MUTED=Color("94abba")
const HONEY=Color("edbb74")
const AQUA=Color("85dbd2")

static func line(g,x,y,w,color):
	g.shade(x,y,w,2).color=color

static func bar(g,active):
	g.shade(0,0,1440,79).color=INK
	g.label_at(34,20,"IRON FRONT",27,HONEY)
	var links=[["FORGE",g.forge],["BATTLES",g.battles],["BLOODLINES",g.hall],["SETTINGS",g.settings]]
	for i in links.size():
		var b=g.button(305+173*i,17,164,links[i][0],links[i][1],i==active)
		b.add_theme_font_size_override("font_size",15)
	g.label_at(1080,26,"%d  ALLOY      •      %d  CORES"%[g.ore,g.war.shards],17,AQUA)
	line(g,0,77,1440,Color("30414e"))

static func screen(g,id,active,title,subtitle):
	g.page=id
	g.clear(g.ui)
	g.shade(0,0,1440,810).color=INK
	bar(g,active)
	g.label_at(56,108,title,34)
	g.label_at(57,162,subtitle,18,MUTED)
	g.button(1175,119,210,"Back to forge   [Esc]",g.forge)

static func battles(g):
	screen(g,"battles",1,"Choose your battle","%s    /    %d units    /    %d of 600 points"%[F.HOUSES[F.house(g.rows[0])],g.rows.size(),F.total(g.rows)])
	var valid=F.valid(g.rows)
	var cards=[
		["LONG WAR","Production warfare","Build units, raid supply depots and\nsecure sectors. First to 300 wins.",g.long_war],
		["WAR MAP","Campaign & skirmish","Continue the story or play a skirmish.\nChoose a doctrine and enemy.",g.map_page],
		["MARCHES","Territory campaign","Conquer provinces and earn seals.\nUnlock tactics and storm the Citadel.",g.march_page],
		["RIFT","Expedition","Fight three linked battles. Extract\nearly or risk your haul for more loot.",g.rift_page],
		["BOSS HUNTS","Rival commanders","Hunt a Warden for a blueprint or\ndefend against endless waves.",g.hall.bind(3)],
		["PRACTICE","Testing arena","Test your wing against a live enemy.\nNo rewards or career changes.",g.launch_hunt.bind(-1)]]
	for i in cards.size():
		var x=56+448*(i%3)
		var y=218+249*floori(i/3.)
		var c=cards[i]
		g.shade(x,y,430,231).color=PANEL if i else Color("20272a")
		line(g,x,y,430,HONEY if not i else Color("344857"))
		g.label_at(x+22,y+20,c[1],24)
		var copy=g.label_at(x+22,y+66,c[2],17,MUTED)
		copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		copy.size=Vector2(380,92)
		var b=g.button(x+21,y+167,388,c[0]+"     →",c[3],not i)
		b.disabled=not valid and i in [0,5]
	g.label_at(57,746,"Select a battle to begin deployment." if valid else "Over budget. Return to the Forge and reduce your wing to 600 points.",18,AQUA if valid else Art.FIRE)

static func settings(g):
	screen(g,"settings",3,"Settings & controls","Changes are saved automatically.")
	g.shade(56,220,525,444).color=PANEL
	g.shade(602,220,782,444).color=PANEL
	g.label_at(85,246,"Presentation",24,HONEY)
	var controls=[["Shadows",g.light.shadow_enabled,g.toggle_light],["Blood and gore",g.gore,g.toggle_gore],["Combat sound",false,g.cycle_sound]]
	for i in controls.size():
		var c=controls[i]
		g.label_at(86,322+i*96,c[0],20)
		g.button(328,314+i*96,220,["Full mix","Quiet","Muted"][g.mix.level] if i==2 else ("On" if c[1] else "Off"),c[2],c[1])
	g.label_at(637,246,"Command reference",24,HONEY)
	var keys=[["1–8   /   A","Select one unit or the entire wing"],["Right click","Move to ground or focus an enemy"],["Ctrl   /   Shift + click","Attack move or queue a right-click order"],["P   /   Tab","Pause to issue orders or switch to half speed"],["Q   E   R","Barrier, aimed strike and surge"],["X   /   T","Use signature ability or emergency repair"],["H   /   Space","Hold position or resume advancing"],["D   /   Cursor","Sprint to the cursor, then hold position"],["Wheel   /   Middle drag","Zoom or pan the battlefield"]]
	for i in keys.size():
		g.label_at(638,303+i*42,keys[i][0],17,AQUA)
		g.label_at(861,303+i*42,keys[i][1],17)

static func files(g):
	screen(g,"files",0,"Saved wings","Each slot stores your equipment choices and crew assignments.")
	for i in 3:
		var y=222+145*i
		var saved=g.config.get_value("files",str(i+1),[])
		g.shade(56,y,1328,125).color=PANEL
		g.label_at(85,y+45,"0%d"%(i+1),23,HONEY)
		var valid=F.valid(saved)
		g.label_at(161,y+26,F.HOUSES[F.house(saved[0])] if valid else "Empty slot",22)
		if valid:
			g.label_at(161,y+68,"%d units    •    %d points"%[saved.size(),F.total(saved)],16,MUTED)
		g.button(887,y+39,216,"Overwrite" if valid else "Save here",g.file_action.bind(i+1,true)).disabled=not F.valid(g.rows)
		g.button(1124,y+39,220,"Load",g.file_action.bind(i+1,false),valid).disabled=not valid

static func parts(g,index,title):
	var row=g.rows[g.slot]
	var house=F.house(row)
	var options=[g.CHASSIS,[2,3],[5,6]][house] if index==0 else range(F.MODULES.size() if index==4 else F.SLOTS[index].size())
	screen(g,"parts",0,"Choose "+title.to_lower(),"Select a row to equip it. Stats include veteran bonuses and permanent upgrades.")
	var heads=["EQUIPMENT","WING COST","HULL","BLOCK","SPEED","RANGE","DPS"]
	var columns=[82,520,686,812,944,1076,1208]
	for i in heads.size():
		g.label_at(columns[i],211,heads[i],15,MUTED)
	for j in options.size():
		var choice=options[j]
		var next=row.duplicate()
		if next.size()==4:
			next.append(0)
		next[index]=choice
		var unit=F.build(next,0,Vector2.ZERO,g.ranks.get(next[0],[0,0,0]))
		g.war.apply_to(unit,g.pilot(g.slot))
		g.legacy.outfit(unit)
		g.march.adjust(unit,house)
		var names=[F.FRAMES[next[0]].name,unit.arm.name,["Hide","Osteoderm"][next[2]] if house==1 else F.SHELLS[next[2]].name,["Dormant","Frenzy"][next[3]] if house==1 else F.CORES[next[3]].name,(F.MUTATIONS if house==1 else F.MODULES)[next[4]]]
		if house==2:
			names=F.regalia(next)
		var total=F.total(g.rows)-F.cost(row)+F.cost(next)
		var current=choice==(row[index] if row.size()>index else 0)
		var y=246+68*j
		var b=g.button(56,y,1328,"",g.equip.bind(next),current)
		b.size.y=60
		var detail=""
		if index==4:
			detail=["No extra cost","+25% movement speed","+25 hull, −12% speed","+45% damage below 45% target health","Heal 18% of damage" if house==1 else "Convert 24% of damage to charge","Extra range, −18% speed","Heal the weakest ally within 4 m"][choice]
		elif index==1:
			var parts=["%d damage"%unit.arm.hit,"%.2fs between shots"%unit.arm.delay,"%d pierce"%unit.arm.pierce]
			detail="   •   ".join(parts)
		elif index==0:
			detail=g.Cmd.SKILLS[choice]+"   •   %ds recovery"%g.Cmd.COOLDOWNS[choice]
		if detail!="":
			g.label_at(columns[0],y+34,detail,14,MUTED)
		var values=[names[index]+("    •    Equipped" if current else ""),str(total),str(unit.max_hp),str(unit.block),"%.1f"%unit.speed,"%.1f"%unit.arm.reach,"%.1f"%(unit.arm.hit*.25/unit.delay)]
		for k in values.size():
			var l=g.label_at(columns[k],y+(6 if k==0 and detail!="" else 17),values[k],18,Art.FIRE if k==1 and total>600 else (HONEY if current else Art.BONE))
			l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	g.label_at(57,746,"Budget limit    600 points      •      Red totals require a cheaper item elsewhere before deployment.",17,MUTED)
