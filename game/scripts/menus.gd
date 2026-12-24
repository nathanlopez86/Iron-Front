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
	var links=[["FORGE",g.forge],["BATTLES",g.battles],["BLOODLINES",g.hall],["SETTINGS",g.settings],["CRUCIBLE",g.trial_page]]
	for i in links.size():
		var b=g.button(232+162*i,17,154,links[i][0],links[i][1],i==active)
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
	g.label_at(57,746,"Five battles. Stack powers and challenge the Sovereign." if valid else "Return to the Forge and reduce your wing to 600 points.",18,AQUA if valid else Art.FIRE)
	g.button(964,730,408,"CRUCIBLE    →",g.trial_page,true)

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

static func trial_routes(g):
	var t=g.crucible
	var h=F.house(g.rows[0])
	var r=t.state(h)
	var stage=r.powers.size()
	var heading="The Sovereign" if stage==4 else "Choose a route"
	screen(g,"crucible",4,heading,"%s     /     Battle %d of 5     •     Crowns %d     •     Powers discovered %d / 12"%[F.HOUSES[h],stage+1,r.clears,String.num_int64(r.archive,2).count("1")])
	var tier=g.button(907,119,244,t.TIERS[r.tier]+("    ⇄" if stage==0 else "    •    Locked"),g.change_tier)
	tier.disabled=stage>0
	tier.tooltip_text="Choose before battle one. Each tier gives enemies +15% hull and +12% damage. Each win pays +1 extra alloy per tier."
	for j in 5:
		var x=56+268*j
		var cleared=j<stage
		var tint=AQUA if cleared else (HONEY if j==stage else MUTED)
		line(g,x,212,254,tint)
		var power=t.POWERS[r.powers[j]] if cleared else []
		var text=power[0] if cleared else ("Sovereign" if j==4 else "Draft %d"%(j+1))
		var tag=g.label_at(x,225,"%02d    %s"%[j+1,text],17,tint)
		if cleared:
			tag.mouse_filter=Control.MOUSE_FILTER_STOP
			tag.tooltip_text=power[1]
	g.label_at(56,273,"Slay the Sovereign for 8 bonus alloy and 4 cores. Dodge the barrage at half hull." if stage==4 else "Your chosen power works immediately. Win to keep it for this run. Losing preserves earlier victories.",18)
	var i=0
	for pick in t.offers(h):
		var x=56+i*448
		g.shade(x,323,429,363).color=PANEL
		line(g,x,323,429,[AQUA,HONEY,Color("e48870")][pick.enemy])
		g.label_at(x+24,343,F.HOUSES[pick.enemy].to_upper(),15,MUTED)
		g.label_at(x+24,373,t.OBJECTIVES[pick.mode],24)
		g.label_at(x+24,417,t.FOES[pick.rule][0],18,Color("f3987e"))
		g.label_at(x+24,445,t.FOES[pick.rule][1],16)
		line(g,x+24,502,378,Color("334351"))
		g.label_at(x+24,515,t.POWERS[pick.power][0],20,HONEY)
		g.label_at(x+24,550,t.POWERS[pick.power][1],17)
		if PARTNERS[pick.power] in r.powers:
			g.label_at(x+24,593,"Pairs with "+t.POWERS[PARTNERS[pick.power]][0],15,AQUA)
		elif stage==0 and r.pinned==pick.power:
			g.label_at(x+24,593,"Pinned opening power",15,AQUA)
		g.button(x+23,619,382,"Plan deployment   →" if F.valid(g.rows) else "Refit over-budget wing",g.launch_trial.bind(i),true).disabled=not F.valid(g.rows)
		i+=1
	var history="Each faction has a separate checkpoint. Return to the Forge to change your army."
	if r.clears>0:
		var names=[]
		for id in r.last: names.append(t.POWERS[id][0])
		history="Last crown    /    "+"   +   ".join(names)
	g.label_at(56,711,history,16,AQUA)
	g.label_at(56,750,"Winning battle time    %.1fs      •      Defeats this run    %d      •      Best clear    %s"%[r.duration,r.losses,"%.1fs"%r.best if r.best>0 else "Unclaimed"],16,MUTED)
	g.button(1094,724,290,"Power archive   →",g.trial_archive)

const PARTNERS=[7,5,3,2,9,8,4,0,5,8,1,9]

static func archive(g):
	var t=g.crucible
	var h=F.house(g.rows[0])
	var r=t.state(h)
	var ready=r.clears>0 and r.powers.is_empty()
	var tip="Pin one discovered power to guarantee it on the first route of future runs." if ready else ("Finish this run to change your pin." if r.clears else "Win a crown to pin a discovered power to the opening draft.")
	screen(g,"archive",4,"Power archive",F.HOUSES[h]+"    /    "+tip)
	g.button(910,119,244,"←   Routes",g.trial_page,true)
	for id in t.POWERS.size():
		var x=56+448*(id%3)
		var y=211+146*floori(id/3.)
		var known=r.archive & (1<<id)
		var tint=HONEY if id==r.pinned else (AQUA if known else MUTED)
		g.shade(x,y,429,135).color=PANEL
		line(g,x,y,429,tint)
		g.label_at(x+15,y+10,t.POWERS[id][0],20,tint)
		g.label_at(x+15,y+43,t.POWERS[id][1],15)
		g.label_at(x+15,y+99,"Pairs with "+t.POWERS[PARTNERS[id]][0],15,MUTED)
		if ready and known:
			g.button(x+316,y+75,101,"Unpin" if id==r.pinned else "Pin",g.pin_power.bind(id),id==r.pinned)
		else:
			g.label_at(x+313,y+99,"Pinned" if id==r.pinned else ("Found" if known else "Unclaimed"),15,tint)
