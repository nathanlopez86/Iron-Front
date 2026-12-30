extends SceneTree
# Replay the valley economy from an empty pack using only public player actions.
const Life=preload("../valley_life.gd")
var m=Life.new()
var commands=0
var checks=0
var failures=0

func check(ok,context):
	checks+=1
	if ok: return
	if failures<8:
		printerr("Journey failure at step ",commands," / ",context," / bag ",m.s.bag)
	failures+=1

func do_action(who,id):
	var valid=false
	for action in m.actions(who):
		if action.id==id and action.reason=="": valid=true
	commands+=1
	check(valid,"unavailable "+who+" "+id)
	var result=m.act(who,id)
	check(result!="Offer unavailable","rejected "+id)
	check(m.room()>=0 and m.s.bag.values().all(func(v): return v>0),"invalid inventory")

func blocked(who,id):
	var before=m.s.duplicate(true)
	m.act(who,id)
	check(before==m.s,"blocked action mutated state "+id)

func harvest(k,n):
	# Simulate returning to the same gathering patch after its cooldown.
	for i in n:
		var due=m.s.picked.get(k,0)
		if m.s.time<due: m.tick(due-m.s.time+.01)
		var count_before=m.amount(k)
		var expected=mini(m.room(),6 if k=="wood" and m.has("axe") else 3)
		m.gather(k,k)
		check(m.amount(k)==count_before+expected and m.room()>=0,"harvest "+k)
		m.gather(k,k)
		check(m.amount(k)==count_before+expected,"patch cooldown")

func round_trip():
	# Variant serialization must preserve numeric types, nested state and derived offers.
	var again=Life.new()
	again.s=bytes_to_var(var_to_bytes(m.s))
	check(again.s==m.s and again.guide()==m.guide(),"state or guide changed after restore")
	for who in Life.SITES:
		check(again.actions(who)==m.actions(who),"offers after restore at "+who)
	m=again

func make(id):
	m.design(id)
	do_action(Life.PLANS[id][2],"build."+id)
	check(m.has(id),"missing invention "+id)
	blocked(Life.PLANS[id][2],"build."+id)

func part(k):
	var who=Life.PARTS[k][0]
	var n=m.amount(k)
	do_action(who,"part."+k)
	if Life.PARTS[k][2]:
		blocked(who,"take")
		blocked(who,"part."+k)
		do_action(who,"wait")
		do_action(who,"take")
		blocked(who,"take")
	check(m.amount(k)==n+1,"part "+k)

func capacity_and_trade():
	check(m.capacity()==12 and m.s.bag.is_empty(),"empty start")
	harvest("wood",4)
	check(m.room()==0,"pack filled")
	harvest("clay",1)
	do_action("farmer","labor")
	do_action("farmer","labor")
	do_action("worker","hire.flax")
	blocked("worker","take")
	blocked("worker","hire.wood")
	round_trip()
	do_action("worker","wait")
	blocked("worker","take")
	for n in [3,2,1]:
		check(m.price("wood")==n,"diminishing price")
		do_action("trader","sell.wood")
	do_action("worker","take")
	check(m.room()==0 and m.amount("flax")==6,"contract respects capacity")
	blocked("trader","buy.clay")
	do_action("hearth","morning")
	check(m.price("wood")==3,"restored demand")
	do_action("trader","gift")
	blocked("trader","gift")
	do_action("trader","friend")
	check(m.price("wood")==4,"friendship price")
	blocked("trader","friend")

func run_valley():
	m=Life.new()
	check(m.guide()[0]=="phone","guide points to phone")
	m.design("barrow")
	check(m.guide()[0]=="wood","guide points to wood")
	harvest("wood",3)
	check(m.guide()[0]=="farmer","guide points to barter")
	do_action("farmer","rack")
	check(m.guide()[0]=="carpenter","guide points to commission")
	blocked("elder","claim")
	do_action("carpenter","part.wheel")
	round_trip()
	part("axle")
	part("frame")
	blocked("bench","build.barrow")
	m.tick(12.1)
	do_action("carpenter","take")
	make("barrow")
	check(m.capacity()==36,"wheelbarrow capacity")
	check(m.s.track=="lamp","guide advances")
	harvest("clay",1)
	harvest("flax",1)
	part("shell")
	make("lamp")
	check(m.s.glow and not m.s.push,"lamp in hand")
	for i in 3: do_action("farmer","labor")
	part("strap")
	part("cord")
	make("bag")
	check(m.capacity()==46,"shoulder bag capacity")
	harvest("flax",2)
	part("cord")
	for i in 2: do_action("farmer","labor")
	part("head")
	make("axe")
	harvest("wood",2)
	for i in 3: do_action("farmer","rack")
	part("strap")
	part("strap")
	part("cord")
	make("shoes")
	m.design("works")
	blocked("river","build.works")
	blocked("trader","part.saw")
	blocked("plot","part.gear")
	m.design("shop")
	blocked("plot","build.shop")
	do_action("elder","claim")
	blocked("elder","claim")
	harvest("clay",1)
	harvest("wood",2)
	harvest("flax",3)
	for i in 2: part("cord")
	for i in 3: do_action("farmer","labor")
	for i in 3:
		check(m.recipe("shop")==Life.BUILD[i],"building recipe")
		do_action("plot","build.shop")
		check(m.s.site==i+1 and m.has("shop")==(i==2),"building stage")
		round_trip()
	blocked("plot","build.shop")
	harvest("wood",2)
	harvest("flax",2)
	for i in 5: part("board")
	part("axle")
	part("cord")
	part("gear")
	make("mill")
	blocked("river","planks")
	for i in 5: do_action("farmer","labor")
	do_action("plot","team")
	do_action("plot","wait")
	do_action("plot","take")
	part("board")
	part("cord")
	part("gear")
	part("saw")
	make("works")
	m.tick(14.9)
	check(m.s.credit==0,"no early planks")
	m.tick(.2)
	check(m.s.credit==1,"mill production")
	m.tick(200)
	check(m.s.credit==8,"mill storage cap")
	round_trip()
	do_action("river","planks")
	blocked("river","planks")
	harvest("clay",2)
	harvest("flax",2)
	for i in 4: do_action("farmer","labor")
	for i in 3: part("shell")
	for i in 2: part("cord")
	blocked("elder","seat")
	make("lights")
	check(m.s.made==Life.ROUTE and m.guide()[0]=="elder","all nine inventions and final guide")
	round_trip()
	var checkpoint=var_to_bytes(m.s)
	for ending in ["seat","timber"]:
		m.s=bytes_to_var(checkpoint)
		do_action("elder",ending)
		blocked("elder","seat")
		blocked("elder","timber")
		round_trip()
		check(m.s.seal==ending,"choice persisted")
		var grain=m.amount("grain")
		var wood=m.amount("wood")
		if ending=="seat":
			blocked("plot","timberload")
			do_action("worker","hire.wood")
			do_action("worker","wait")
			do_action("worker","take")
		else:
			do_action("plot","timberload")
		check(m.amount("grain")==grain and m.amount("wood")==wood+6,"reward "+ending)

		estate()

func estate():
	# Exercise late-game goals with payments from real work and mill output.
	do_action("hearth","morning")
	do_action("river","planks")
	harvest("clay",3)
	for j in 14: do_action("farmer","labor")
	do_action("west","estate1")
	blocked("hall","enthrone")
	round_trip()
	do_action("river","planks")
	harvest("flax",2)
	for j in 2:
		part("cord")
		part("gear")
	for j in 21: do_action("farmer","labor")
	for j in 2: part("head")
	do_action("west","estate2")
	check(m.s.estate==2 and m.guide()[0]=="hall","visit the hall")
	do_action("hall","enthrone")
	do_action("hall","market")
	do_action("hall","millwait")
	do_action("hall","grant")
	for i in 5:
		do_action("hearth","morning")
		if m.s.trust.get("leather",0)<5: do_action("leather","gift")
	do_action("leather","friend")
	do_action("leather","marry")
	for j in 5: do_action("farmer","labor")
	do_action("leather","family")
	harvest("wood",1)
	harvest("flax",2)
	part("cord")
	part("strap")
	do_action("carpenter","freight")
	check(m.capacity()==58,"high sides")
	do_action("carpenter","light")
	check(m.capacity()==46,"running frame")
	do_action("potter","wick")
	check(m.s.wick,"double wick")
	check(m.s.children.size()==1 and m.s.spouse=="leather" and m.s.owner,"household and authority")
	round_trip()

func _init():
	capacity_and_trade()
	run_valley()
	print("Journey  /  ",commands," actions  /  ",checks," checks  /  ",failures," failures")
	quit(1 if failures else 0)
