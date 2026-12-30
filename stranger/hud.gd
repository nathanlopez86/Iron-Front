extends CanvasLayer

const C=preload("valley_life.gd")
const TITLE=preload("art/title.ttf")
const TEXT=preload("art/sans.ttf")
const GOLD=Color("f3c576")
const MILK=Color("fff4dc")
const SAGE=Color("a4d4bb")
const SUB=Color("b8bab2")
const PINE=Color("151f20")
const INK=Color("0d1517f7")
const LINE=Color("3e4743")
const SHADE=Color("050e11ab")
const FADE=Color("0a0f109e")
const RUST=Color("e6a38d")
const SHEET=preload("art/plans.png")
const ART=preload("art/arrival.png")
const DUSK=preload("art/estate.png")
const APARTMENT=preload("art/apartment.png")
var g
var m
var w
var target
var prompt
var heading
var brief
var spot
var coins
var hud_time
var toast
var tip
var bob
var body
var hands
var turn
var close_hint
var title_card
var backdrop
var pointer
var slot=0
var memo=""
var work
var filters=[]
var cards=[]
var glass
var status_line
var h=""

func wipe():
	for node in get_children():
		remove_child(node)
		node.queue_free()
	m=g.m
	w=g.w
	turn=g.page
	status_line=null

func attach(parent,node,x,y,sx,sy):
	parent.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(sx,sy)
	node.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return node

func box(x,y,sx,sy,color=INK,parent=self):
	var b=attach(parent,ColorRect.new(),x,y,sx,sy)
	b.color=color
	return b

func write(x,y,t,z=20,c=MILK,width=0,serif=false,align=0,parent=self):
	var b=attach(parent,Label.new(),x,y,width,0)
	b.add_theme_font_override("font",TITLE if serif else TEXT)
	b.add_theme_font_size_override("font_size",z)
	b.add_theme_color_override("font_color",c)
	b.add_theme_constant_override("line_spacing",1)
	b.horizontal_alignment=align
	b.text=t
	if width>0: b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return b

func overlay_text(x,y,t,z,c,width,align=0):
	var l=write(x,y,t,z,c,width,false,align)
	l.add_theme_constant_override("outline_size",4)
	l.add_theme_color_override("font_outline_color",Color("080e0fd7"))
	return l

func art(texture,x,y,sx,sy,parent=self):
	var t=attach(parent,TextureRect.new(),x,y,sx,sy)
	t.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.texture=texture
	return t

func style(tone,edge):
	var st=StyleBoxFlat.new()
	st.bg_color=tone
	st.border_color=edge
	st.border_width_left=2
	st.set_corner_radius_all(3)
	st.content_margin_left=15
	st.content_margin_right=15
	return st

func btn(x,y,sx,sy,t,call,main=false,blocked=false,parent=self):
	var b=attach(parent,Button.new(),x,y,sx,sy)
	b.mouse_filter=Control.MOUSE_FILTER_STOP
	b.focus_mode=Control.FOCUS_NONE
	b.add_theme_font_override("font",TEXT)
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",style(Color("4c3824") if main else Color("233032"),GOLD if main else LINE))
	b.add_theme_stylebox_override("hover",style(Color("654c30") if main else Color("374949"),GOLD))
	b.add_theme_stylebox_override("pressed",style(Color("132226"),SAGE))
	b.add_theme_stylebox_override("disabled",style(Color("192122"),Color("333938")))
	b.add_theme_color_override("font_color",GOLD if main else MILK)
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_disabled_color",Color("9faaa5"))
	b.text=t
	b.disabled=blocked
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if not blocked else Control.CURSOR_ARROW
	b.pressed.connect(call)
	return b

func stamp(id,x,y,sx,sy):
	var i=C.ROUTE.find(id)
	var card=AtlasTexture.new()
	card.atlas=SHEET
	card.region=Rect2((i%3)*418,floori(i/3.)*418,418,418)
	var im=art(card,x,y,sx,sy)
	im.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var mix=CanvasItemMaterial.new()
	mix.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
	im.material=mix

func title():
	wipe()
	backdrop=art(ART,0,0,1440,810)
	var grad=Gradient.new()
	grad.colors=PackedColorArray([Color("060e11fc"),Color("050e10d1"),Color("06101500")])
	grad.offsets=PackedFloat32Array([0.,.42,1.])
	var tex=GradientTexture2D.new()
	tex.gradient=grad
	tex.width=640
	var cover=art(tex,0,0,1040,810)
	cover.stretch_mode=TextureRect.STRETCH_SCALE
	write(89,117,"C E N T R A L   E U R O P E      /      2 5 0 0   B C E",17,GOLD)
	write(84,163,"The Immortal",76,MILK,0,true)
	write(83,231,"Stranger",91,MILK,0,true)
	box(89,371,81,2,GOLD)
	write(89,389,"One life beyond time. A valley to change.",23)
	var resume=g.latest()
	if resume:
		btn(90,487,335,57,"Continue    •    "+g.date_for(resume),g.resume_game.bind(resume),true)
	btn(90,555,335,57,"New journey",g.begin,not resume)
	btn(90,622,162,48,"Settings",g.open.bind("settings"))
	btn(263,622,162,48,"Quit",g.leave)
	write(90,751,"I     /     The First Wheel",19,SUB)
	if g.problem: write(90,694,g.problem,17,RUST)

func intro():
	wipe()
	backdrop=art(APARTMENT,0,0,1440,810)
	box(0,0,1440,69,Color.BLACK)
	box(0,741,1440,69,Color.BLACK)
	title_card=overlay_text(200,655,"",30,MILK,1040,1)
	write(1175,759,"Space    /    Skip",18,SUB,223,false,2)

func transition():
	wipe()
	box(0,0,1440,810,INK)
	write(200,330,"The valley of the ford",48,MILK,1040,true,1)
	write(200,425,"Preparing the settlement…",21,GOLD,1040,false,1)

func hud():
	wipe()
	if ResourceLoader.exists("res://world/folk/body.png"):
		body=art(load("res://world/folk/body.png"),350,394,740,416)
		body.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hands=art(preload("art/barrow.png"),240,425,960,540)
	hands.visible=false
	spot=overlay_text(480,53,"",19,MILK,480,1)
	target=overlay_text(0,0,"",19,GOLD,320,1)
	box(32,31,339,101,Color("091215d9"))
	box(32,31,3,101,GOLD)
	hud_time=write(53,42,"",15,GOLD)
	heading=write(53,65,"",23,MILK)
	brief=write(53,98,"",17,SAGE,304)
	box(1162,31,245,48,Color("091215d9"))
	coins=write(1170,41,"",19,MILK,226,false,1)
	overlay_text(706,385,"•",28,MILK,28,1)
	prompt=box(516,480,408,50,Color("0b1719e9"))
	close_hint=write(0,9,"",21,MILK,408,false,1,prompt)
	tip=overlay_text(50,743,"",20,MILK,1340,1)
	toast=overlay_text(305,645,"",25,GOLD,830,1)

func update_hud():
	var s=m.s
	var id=g.focus
	var goal=m.guide()
	var key=w.aim(g.pin if g.pin else goal[0])
	if key in C.SITES or key in w.patches:
		var rel=w.poi(key)-w.location
		var a=wrapf(rel.angle()+PI/2+w.yaw,-PI,PI)
		var title=C.NAMES[key][0] if key in C.SITES else C.ITEMS[w.patches[key].id]
		var world=w.at(w.poi(key))+Vector3.UP*(2.15 if key in C.SITES else 1.03)
		var screen=w.eye.unproject_position(world)
		var on=absf(a)<.77 and screen.y>160 and screen.y<649 and rel.length()>2.4
		target.visible=on
		if on:
			target.position=screen-Vector2(160,43)
			target.text="%s   %dm\n◆"%[title,ceili(rel.length())]
		spot.text=("%s     %s   %dm"%["‹‹" if a<0 else "››",title,ceili(rel.length())]) if not on else ""
	else:
		target.hide()
		spot.text=""
	heading.text=C.PLANS[s.track][0] if s.track else ("The west ridge" if s.seal else "The lantern road")
	brief.text="Pin    /    "+C.NAMES[g.pin][0] if g.pin in C.SITES else goal[1]
	hud_time.text="DAY %d    /    %s         %s"%[m.day(),m.time_string(),"FIND YOUR WAY" if g.pin else "PROJECT"]
	coins.text="%d barley     •     Pack %d / %d"%[m.amount("grain"),m.count(),m.capacity()]
	prompt.visible=id!=""
	if id in C.SITES:
		close_hint.text="E     "+C.NAMES[id][0]+"    /    "+C.NAMES[id][1]
	elif id.begins_with("local"):
		close_hint.text="E     "+w.FOLK[int(id.substr(5))]+"    /    Hire a villager"
	elif id:
		close_hint.text="E     Gather "+C.ITEMS[w.patches[id].id].to_lower()
	tip.text="WASD   Walk      Shift   Run      E   Interact      Tab   Research      I   Pack      M   Map      Esc   Menu"
	if g.help<0: tip.text="Tab   Research       I   Pack       M   Map       Esc   Menu"
	if w.outside: tip.text="The valley ends here. Turn back toward the village."
	if g.toast_time>0: toast.text=g.message
	elif s.skill=="" and s.moves>=4: toast.text="New expertise available    /    Choose it in your pack    [ I ]"
	else: toast.text=""
	hands.visible=s.push or s.glow
	if hands.visible:
		var v=sin(w.step)*w.bob*270.
		if s.glow:
			hands.texture=preload("art/lamp.png")
			hands.position=Vector2(979,414+v)
			hands.size=Vector2(521,521)
		else:
			hands.texture=preload("art/barrow.png")
			hands.position=Vector2(240,457+v+minf(w.pitch,0.)*104.)
			hands.size=Vector2(960,540)
		hands.modulate=Color.WHITE if s.glow else Color("5b6681").lerp(Color.WHITE,m.light())
	if is_instance_valid(body):
		body.visible=w.pitch<-.98 and not hands.visible
		body.position.y=394+maxf(w.pitch+1.5,0.)*800.+sin(w.step)*w.bob*160.
		body.modulate=Color("5b6681").lerp(Color.WHITE,m.light())

func menu(name,sub):
	wipe()
	box(0,0,1440,810,Color("061115eb"))
	write(65,38,name,43,MILK,0,true)
	write(66,100,sub,19,SUB)
	btn(1172,53,200,46,"Back    [Esc]",g.back)
	box(65,144,1310,1,LINE)
	status_line=write(65,755,g.message if g.toast_time>0 and g.page!="map" else "",19,GOLD,1308)

func nav(active):
	for i in 3:
		var id=["research","pack","map"][i]
		btn(654+163*i,53,149,46,["Research","Pack","Map"][i],g.open.bind(id),active==id)

func research():
	menu("Research","OFFLINE    /    Select a drawing to see its parts and where to make them.")
	nav("research")
	for i in C.ROUTE.size():
		var id=C.ROUTE[i]
		var x=66+233*(i%3)
		var y=167+188*floori(i/3.)
		var b=btn(x,y,221,178,"",g.inspect.bind(id),id==g.design)
		stamp(id,x+29,y+2,163,136)
		write(x+3,y+137,("✓   " if m.has(id) else "")+C.PLANS[id][0],21,SAGE if m.has(id) else MILK,215,false,1)
	var id=g.design
	var p=C.PLANS[id]
	box(793,167,579,554,PINE)
	write(820,184,p[0],35,GOLD,0,true)
	write(820,238,p[1],21,MILK,530)
	write(820,306,p[5],18,SUB,525)
	box(820,395,521,1,LINE)
	write(820,408,"MATERIALS    /    "+C.NAMES[p[2]][0].to_upper(),16,SAGE)
	var cost=m.recipe(id)
	var j=0
	for k in cost:
		var from=C.NAMES[C.PARTS[k][0]][0] if k in C.PARTS else ("Vesa" if k=="grain" else "Gather outdoors")
		write(820,440+32*j,C.ITEMS[k],20)
		write(1032,440+32*j,from,18,SUB)
		write(1232,440+32*j,"%d / %d"%[m.amount(k),cost[k]],19,SAGE if m.amount(k)>=cost[k] else GOLD,101,false,2)
		j+=1
	var deps=[]
	for req in p[3]:
		if not m.has(req): deps.append(C.PLANS[req][0])
	var next="First build "+" and ".join(deps) if deps.size() else "All prerequisites met"
	if id=="shop" and not m.s.rights: next="Bring Orun 3 barley once you have a wheelbarrow."
	var done="Completed in this valley"
	if id=="barrow": done="Visit Aren to refit the cart.   /   "+(m.s.chassis.capitalize() if m.s.chassis else "Standard")
	if id=="lamp": done="Double wick fitted" if m.s.wick else "Visit Eda to add a second wick."
	write(820,582,done if m.has(id) else next,19,SAGE,520)
	btn(820,644,519,54,"View in pack" if m.has(id) else "Track project    →",g.track.bind(id),true)

func interact(id):
	wipe()
	h=id
	var local=id.begins_with("local")
	var npc=id in w.SPECIAL or local
	var person=int(id.substr(5)) if local else 0
	var details=[w.FOLK[person],"Village resident"] if local else C.NAMES[id]
	box(0,0,1440,810,Color("07101445"))
	box(35,27,593,754,INK)
	box(35,27,593,3,GOLD)
	if npc:
		art(w.crowd.portrait("local" if local else id,person),64,55,114,114)
	var x=202 if npc else 66
	write(x,53,details[1].to_upper(),16,GOLD)
	write(x,76,details[0],39,MILK,0,true)
	var trust="Auto translation" if m.s.trust.get(id,0)<2 else "Familiar"
	if id in m.s.friends: trust="Friend"
	write(x,138,trust if npc else "%d barley    /    Pack %d of %d"%[m.amount("grain"),m.count(),m.capacity()],17,SAGE)
	write(66,182,m.talk(id),20,MILK,522)
	box(66,278,526,1,LINE)
	var scroll=attach(self,ScrollContainer.new(),60,295,554,350)
	scroll.mouse_filter=Control.MOUSE_FILTER_STOP
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	var list=Control.new()
	scroll.add_child(list)
	list.custom_minimum_size=Vector2(526,0)
	var actions=m.actions(id)
	for i in actions.size():
		var a=actions[i]
		var y=70*i
		var primary=a.id=="build."+m.s.track or a.id in ["wait","take","enthrone","estate1","estate2"]
		var b=btn(0,y,526,63,"",g.choose.bind(id,a.id),primary and not a.reason,a.reason!="",list)
		write(16,y+5,a.title,20,SUB if a.reason else MILK,490,false,0,list)
		write(16,y+33,a.reason if a.reason else (a.desc if a.desc else "Confirm"),17,RUST if a.reason else SAGE,491,false,0,list)
	list.custom_minimum_size.y=70*actions.size()
	if not actions: write(68,336,"Nothing else to do here yet.",20,SUB)
	status_line=write(65,655,g.message if g.toast_time>0 else "",18,GOLD,520)
	btn(63,706,230,48,"Leave   [E]",g.back)
	btn(308,706,284,48,"Pack   •   %d barley"%m.amount("grain"),g.open.bind("pack"))
	if actions.size()>5: write(470,252,"Scroll for more",15,SUB)
	btn(1156,32,240,44,"Research    [Tab]",g.open.bind("research"))

func pack():
	menu("Field pack","%d of %d carried    /    %d barley    /    Grain is measured separately."%[m.count(),m.capacity(),m.amount("grain")])
	nav("pack")
	var storage=w.location.distance_to(C.SITES.plot)<4. and m.has("shop")
	box(65,164,514,557,PINE)
	write(86,180,"Workshop storage" if storage else "Carried goods",26,GOLD,0,true)
	var i=0
	for k in C.ITEMS:
		if k=="grain": continue
		var n=m.amount(k)
		if not n and not (storage and m.s.stock.get(k,0)): continue
		var y=228+i*34
		write(86,y,"%s   × %d"%[C.ITEMS[k],n],19)
		btn(285,y,119,30,"Store" if storage else "Drop one",g.transfer.bind(k,false,storage),false,n==0).add_theme_font_size_override("font_size",16)
		if storage: btn(412,y,135,30,"Take   •   %d"%m.s.stock.get(k,0),g.transfer.bind(k,true,true),false,m.s.stock.get(k,0)==0 or m.room()==0).add_theme_font_size_override("font_size",16)
		i+=1
	if i==0: write(86,235,"Pick up fallen timber and flax along the track. Vesa will trade barley for your work.",20,SUB,421)
	write(86,667,"Use your workshop to store spare goods." if not storage else "Store and retrieve one item at a time.",18,SAGE)
	box(598,164,776,557,PINE)
	write(628,179,"Expertise",25,GOLD,0,true)
	if m.s.skill:
		write(628,224,"Forager    /    Gather one extra per patch" if m.s.skill=="forager" else "Broker    /    Taro pays one extra per trade",20,SAGE)
	elif m.s.moves<4:
		write(628,224,"Craft parts or inventions to specialize.    %d / 4"%m.s.moves,20,SUB)
	else:
		write(628,214,"Choose one permanent benefit",17,SUB)
		btn(628,244,334,46,"Forager    /    +1 per patch",g.skill.bind("forager"),true)
		btn(974,244,365,46,"Broker    /    +1 barley per sale",g.skill.bind("broker"),true)
	if m.s.spouse:
		var home="Married to "+C.NAMES[m.s.spouse][0]
		if m.s.children: home+="     /     Children    "+", ".join(m.s.children)
		write(628,708,home,17,GOLD)
	write(628,302,"Orders",25,GOLD,0,true)
	i=0
	for k in m.s.jobs:
		write(628,339+25*i,C.NAMES[k][0]+"    /    "+m.fmt(m.s.jobs[k].goods),18)
		write(1157,339+25*i,"Ready" if m.left(k)==0 else "%ds"%m.left(k),18,SAGE)
		i+=1
	if not i: write(628,342,"Nothing pending. Talk to Bren to commission gathering.",19,SUB)
	write(628,472,"Field notes",25,GOLD,0,true)
	for j in mini(m.s.logs.size(),5):
		write(628,515+j*29,m.s.logs[j],18,SUB)
	write(628,673,"B   Cart · %s        L   Lamp · %s        /        %d of 9 inventions"%[m.s.chassis.capitalize() if m.s.chassis else "Standard","Double" if m.s.wick else "Single",m.s.made.size()],18,SAGE)

func map_page():
	menu("The ford","Choose a destination to mark it. Select the same one again to return to project guidance.")
	nav("map")
	var paper=attach(self,preload("chart.gd").new(),65,163,697,563)
	paper.g=g
	for j in C.SITES.size():
		var k=C.SITES.keys()[j]
		var x=781+(j%2)*301
		var y=163+floori(j/2.)*70
		if k=="hall" and not m.s.estate: continue
		var b=btn(x,y,290,62,"",g.navigate.bind(k),g.pin==k)
		write(x+14,y+6,"%02d    %s"%[j+1,C.NAMES[k][0]],20,MILK)
		write(x+53,y+32,C.NAMES[k][1]+"    •    %dm"%ceili(w.location.distance_to(C.SITES[k])),17,SUB)
	btn(1082,654,290,60,"Follow my project",g.navigate.bind(""),true)
	write(65,749,"◆   You",18,SAGE)
	write(164,749,"•   Timber",18,Color("caa976"))
	write(293,749,"•   Flax",18,Color("95c5e2"))
	write(402,749,"•   Clay",18,Color("e5864e"))

func pause_page():
	menu("The Immortal Stranger","Day %d    /    %s     •     Game paused"%[m.day(),m.time_string()])
	btn(65,182,384,56,"Continue",g.back,true)
	btn(65,250,384,56,"Save now    [F5]",g.save_click,false,g.danger())
	btn(65,318,384,56,"Load manual save    [F9]",g.confirm_load.bind("manual"),false,not g.exists("manual"))
	btn(65,386,384,56,"Load autosave",g.confirm_load.bind("auto"),false,not g.exists("auto"))
	btn(65,454,384,56,"Settings",g.open.bind("settings"))
	btn(65,522,384,56,"Return to the south path",g.rescue,false,g.danger())
	btn(65,590,384,56,"Title screen",g.go_home)
	box(510,180,863,464,PINE)
	write(548,203,"Life at the ford",32,GOLD,0,true)
	var help=["Walk with WASD. Hold Shift to run. Move the mouse to look around.",
		"Press E near a person, workbench or resource. Use the mouse to choose.",
		"Tab opens research. Track the wheelbarrow for step-by-step help.",
		"Press M to pin a villager or location. I opens your pack and orders.",
		"Vesa pays for work. Taro buys materials. Bren gathers on commission.",
		"Rest by the fire to change the time. L toggles your finished lamp.",
		"Use B to show or stow the barrow. Its cargo space stays available.",
		"Make the lantern road, win Orun’s favor and build on the western ridge."]
	for j in help.size(): write(549,267+43*j,help[j],20,MILK)

func settings():
	menu("Settings","Changes are saved on this device.")
	var config=g.prefs
	var list=[["Display", "Fullscreen" if config.fullscreen else "Windowed","F11 also toggles fullscreen."],
		["Detail", "High" if config.high else "Low","Low disables sun shadows and anti-aliasing."],
		["Look sensitivity", ["Slow","Normal","Quick"][config.look],"Controls horizontal and vertical mouse movement."],
		["Sound",["Full","Quiet","Muted"][config.volume],"Footsteps, tools and outdoor ambience."],
		["Guidance","On" if config.hints else "Off","Hide the project marker for a quieter view."]]
	for i in list.size():
		var y=185+100*i
		box(65,y,1309,87,PINE)
		write(98,y+21,list[i][0],26,GOLD,0,true)
		write(448,y+27,list[i][2],19,SUB)
		btn(1094,y+18,237,50,list[i][1]+"    ›",g.setting.bind(i))

func prompt_box(name,line,action,callback):
	menu(name,"The Immortal Stranger")
	write(65,226,line,26,MILK,1000)
	btn(65,370,355,58,action,callback,true)
	btn(435,370,266,58,"Cancel",g.back)

func legacy():
	wipe()
	art(DUSK,0,0,1440,810)
	box(0,490,1440,320,Color("071217ea"))
	write(68,515,"The light across the river",42,GOLD,0,true)
	write(70,589,"The children of the ford have a new word for you. When the lamps flare to life across the water, they point up at the ridge and call you the Immortal Stranger.",23,MILK,870)
	write(70,725,"The valley is yours to explore. Take a seat in the great hall to direct your steward.",18,SAGE)
	btn(1040,620,316,62,"Keep playing",g.back,true)
