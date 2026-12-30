extends RefCounted

# The model is independent of rendering. s is the entire persistent simulation.
const NAMES={
	"carpenter":["Aren","Carpenter","You want to carry a load on one wheel? Show me how you mean to keep it upright."],
	"farmer":["Vesa","Grain keeper","The wind took the drying racks. Bring me timber or flax and I’ll pay you in measures of barley."],
	"trader":["Taro","River trader","I trade in grain by the scoop. My buyers pay less once their stores are full. Come back tomorrow for a fresh price."],
	"worker":["Bren","Gatherer","One task at a time. Leave my share with me and come back for the goods. Or we can wait by the fire."],
	"leather":["Liri","Leatherworker","Leather alone won’t take the strain. Double the stitching at the corners. Need a strap?"],
	"potter":["Eda","Potter","Red clay lies by the river. Bring it to me and I can fire that little vessel on your drawing."],
	"elder":["Orun","Keeper of the ford","Prove your single wheel can carry grain. The old yard on the rise could be yours."],
	"bench":["Public workbench","Woodworking","The marks cut into the edge give you a common measure. Use the research screen to choose a design."],
	"plot":["The south yard","Building site","The ground is level. Ask Orun at the north end of the lane about the land."],
	"hearth":["Village fire","Shelter","Let the coals settle. Work orders and gathering continue as the hours pass."],
	"river":["The millrace","River bank","A narrow channel gathers the current here. A wheel could take the strain off your arms."],
	"west":["West ridge","Manor grounds","A flat spur with a clear view over the valley. An ideal place to build once you have the keeper’s seal."],
	"trail":["North trail","Wilderness","Press T to train or F to fight an outlaw. Guard with Q and strike with Space. R retreats."],
	"hall":["Great hall","Household","The great doors stand open. Take your place at the end of the hall."],
	"post":["The fork","Village entrance","After sundown, it is easy to miss the turn. This is a good place for a beacon."]
}
const ITEMS={"wood":"Timber","flax":"Flax","clay":"Clay","grain":"Barley","wheel":"Wheel","axle":"Axle","frame":"Frame","shell":"Lamp bowl","strap":"Leather strap","cord":"Cord","head":"Copper head","board":"Plank","gear":"Wooden gear","saw":"Saw blade"}
const RAW=["wood","flax","clay"]
const SITES={
	"carpenter":Vector2(-5,14),"farmer":Vector2(5,16),"worker":Vector2(-4,5),"trader":Vector2(5,8),
	"leather":Vector2(-6,-4),"potter":Vector2(6,-6),"elder":Vector2(0,-14),"bench":Vector2(-6,12),
	"hearth":Vector2(0,-9),"plot":Vector2(-13,34),"river":Vector2(29,2),"post":Vector2(2.4,24),"west":Vector2(-37,-10),"trail":Vector2(0,-33),"hall":Vector2(-59,-10)}
# Each project names a benefit, a build location, its prerequisites and a scientific note.
const PLANS={
	"barrow":["Wheelbarrow","Carry 24 more units. B toggles the handles.","bench",[],{"wheel":1,"axle":1,"frame":1},
	"The wheel supports most of the weight. Keep heavy loads close to the axle and the long handles give you leverage."],
	"lamp":["Oil lamp","Light the way after dusk. Press L to carry it.","bench",[],{"shell":1,"flax":1,"grain":1},
	"Narrow gaps between flax fibres draw oil up the wick by capillary action. Exchange one measure of grain for the first fill."],
	"bag":["Shoulder bag","Carry 10 more units without a cart.","leather",[],{"strap":1,"cord":1,"grain":2},
	"A broad strap spreads the same force across more skin. Reinforced corners keep the seams from tearing."],
	"axe":["Copper axe","Gather twice as much timber from fallen branches.","bench",[],{"head":1,"wood":1,"cord":1},
	"A wedge concentrates force along its edge. Copper is softer than stone but a bent cutting edge can be hammered back into shape."],
	"shoes":["Trail shoes","Walk and sprint 25% faster.","leather",[],{"strap":2,"cord":1,"grain":2},
	"A flexible sole grips uneven ground. The leather over the toes takes abrasion that would otherwise wear away the binding."],
	"shop":["Workshop","Build a private bench and store planks for the mill.","plot",["barrow"],{},
	"A frame carries the roof. Infill keeps the wind out. Overlapping reed bundles shed water before it can soak into the walls."],
	"mill":["Waterwheel","Turn river flow into power for a sawmill.","river",["shop"],{"board":4,"axle":1,"gear":1},
	"An undershot wheel takes energy from moving water. Paddles push against the current and turn a shared shaft."],
	"works":["Powered saw","Produce a plank every 15 seconds, up to eight in storage.","river",["mill","axe"],{"saw":1,"gear":1,"board":3},
	"An eccentric pin and a connecting rod turn rotation into the repeated stroke of a saw. A paid crew feeds logs at the river."],
	"lights":["Lantern road","Light the road from your workshop to the village and earn the keeper’s seal.","post",["lamp","works"],{"shell":3,"board":6,"cord":2,"grain":4},
	"A raised flame throws light past the first row of people. A curved reflector directs more of it toward the path. Your grain supplies the keepers."]
}
const BUILD=[{"clay":3,"wood":4,"grain":2},{"wood":6,"cord":2,"grain":2},{"flax":6,"wood":4,"grain":3}]
const PARTS={
	"wheel":["carpenter",{"wood":2,"grain":2},12],
	"axle":["bench",{"wood":1},0],"frame":["bench",{"wood":2},0],"cord":["bench",{"flax":2},0],
	"shell":["potter",{"clay":2,"grain":1},8],"strap":["leather",{"grain":2},6],
	"head":["trader",{"grain":5},0],"board":["plot",{"wood":1},0],
	"gear":["plot",{"board":1,"cord":1},0],"saw":["trader",{"grain":7},0]
}
const DAY=960.
const STAGES=["Lay the foundation","Raise the frame","Thatch the roof"]
const ROUTE=["barrow","lamp","bag","axe","shoes","shop","mill","works","lights"]
var s={
	"time":280.,"bag":{},"stock":{},"made":[],"jobs":{},"picked":{},"trust":{},"gifts":{},"friends":[],
	"site":0,"rights":false,"track":"barrow","read":[],"glow":false,"push":false,"mill_start":0.,
	"sales":{},"day":1,"moves":0,"skill":"","favor":"","seal":"","choice":"","visits":{},"seen":false,
	"chassis":"","wick":false,"estate":0,"spouse":"","children":[],"family_day":0,"logs":[],"clock":0.,"owner":false,"credit":0
}
func has(id):
	return id in s.made

func amount(id):
	return s.bag.get(id,0)

func count():
	var n=0
	for k in s.bag:
		if k!="grain": n+=amount(k)
	return n

func capacity():
	return 12+(24 if has("barrow") else 0)+(10 if has("bag") else 0)+(12 if s.chassis=="freight" else 0)

func room():
	return capacity()-count()

func fmt(d):
	var out=[]
	for k in d:
		out.append("%d %s"%[d[k],ITEMS[k].to_lower()])
	return "   ·   ".join(out)

func missing(d):
	var out={}
	for k in d:
		if amount(k)<d[k]: out[k]=d[k]-amount(k)
	return out

func change(d,sign=1):
	for k in d:
		s.bag[k]=amount(k)+d[k]*sign
		if s.bag[k]==0: s.bag.erase(k)

func day():
	return 1+floori(s.time/DAY)

func time_string():
	var m=floori(fmod(s.time,DAY)*1440./DAY)
	return "%02d:%02d"%[floori(m/60.),m%60]

func light():
	return smoothstep(-.25,.34,-cos(TAU*s.time/DAY))

func tick(dt):
	s.time+=dt
	if day()!=s.day:
		s.day=day()
		s.sales.clear()
	if has("works"):
		var n=floori((s.time-s.mill_start)/15.)
		if n>0:
			s.credit=mini(8,s.credit+n)
			s.mill_start+=15*n

func note(line):
	s.logs.push_front(time_string()+"    "+line)
	if s.logs.size()>12: s.logs.pop_back()
	return line

func gather(id,key):
	if s.picked.get(key,0)>s.time: return "This patch needs time."
	var n=mini(room(),(6 if has("axe") and id=="wood" else 3)+(1 if s.skill=="forager" else 0))
	if n<=0: return "Pack full. Press I to store or drop goods."
	s.picked[key]=s.time+65
	s.bag[id]=amount(id)+n
	return note("+%d %s"%[n,ITEMS[id].to_lower()])

func bond(who,n=1):
	s.trust[who]=s.trust.get(who,0)+n

func talk(who):
	if who.begins_with("local"):
		if s.owner: return "I can see your hall from the far side of the river. Give the word, and I will bring what you need."
		if has("lights"): return "I walked home by lamplight yesterday. We could never have done it without you."
		if s.trust.has(who): return "You kept your side of the bargain. Will you be needing more supplies today?"
		return "Pay for a trip to the woods, the meadow or the river. We can walk there together."
	if who=="hall":
		if not s.owner: return "There is a folded map on the chair. From this seat even the mill on the far bank seems small. How will you be remembered?"
		return "Your steward kneels. “The river crew has sent word. What shall we do with their timber?”"
	if s.owner and who=="farmer": return "You have a hall full of servants now. You’re still welcome to work the fields with me."
	if s.owner and who=="elder": return "Your lamps burn all night while our fires turn to ash. What more could I grant you?"
	if who=="west" and s.seal:
		if s.estate==0: return "Your first deed covers the ridge. Deliver planks, clay and provisions to raise the great hall."
		if s.estate==1: return "The hall is ready. Pay a team to bring the generator from the mill. At dusk, our lamps will shine across the valley."
		return "The valley is yours. Order supplies for the household or call on the mill crew for a shipment."
	if who==s.spouse:
		if s.children.size(): return "Little "+s.children[-1]+" asks why the river keeps turning in the dark. I think we have another inventor."
		return "From this day we share our hearth. Let’s see how far that little wheel will take us."
	if who=="plot":
		if has("shop"): return "Your own roof. Shape parts, store goods or put a crew to work."
		if s.rights: return "The land is yours. Bring materials and pay the builders for each stage."
	if who=="river" and has("mill"):
		return "The crew has %d of 8 planks ready. The wheel runs day and night."%s.credit if has("works") else "The shaft is turning. Fit the saw and hire a crew."
	if who in s.jobs:
		return "Your order is ready. Take it with you." if left(who)==0 else "The work is underway. You can wait here or come back."
	if who=="elder":
		if s.seal: return "We keep the road bright, as we agreed. Our guests ask who owns those lights. I tell them your name."
		if has("lights"): return "You turned a dark road into a ribbon of fire. Choose what you want in return."
		if s.rights: return "Our runners lose the road at night. Light it to your yard and I will grant you a seat or the timber rights."
		if has("barrow"): return "One person can now move a household’s grain. Bring three measures to the common store and take the yard."
	if who=="carpenter" and has("barrow"): return "I watched you cross the ford without putting the load down once. Tell me what you need next."
	if who=="farmer" and has("barrow"): return "You can move a whole stack in one trip now. My buyers have bigger orders for you."
	if who=="post" and has("lights"): return "Your lanterns mark the lane. Visit Orun for your reward."
	if who in s.friends: return "I knew you when you owned nothing. You’ll always have a place by my fire."
	return NAMES[who][2]

func left(who):
	return maxi(0,ceili(s.jobs[who].due-s.time))

func recipe(id):
	if id=="shop": return BUILD[mini(s.site,2)]
	return PLANS[id][4]

func design(id):
	if id not in s.read: s.read.append(id)
	s.track=id

func price(k):
	return maxi(1,3-mini(2,s.sales.get(k,0))+(1 if s.skill=="broker" else 0)+(1 if "trader" in s.friends else 0))

func option(out,id,title,cost={},gain={},reason="",extra=""):
	var gap=missing(cost)
	if gap.size() and reason=="": reason="Need "+fmt(gap)
	var size=0
	for k in cost:
		if k!="grain": size-=cost[k]
	for k in gain:
		if k!="grain": size+=gain[k]
	if size>room() and reason=="": reason="Free %d pack space"%(size-room())
	var desc=fmt(cost)
	if extra!="": desc+=("    /    " if desc else "")+extra
	out.append({"id":id,"title":title,"cost":cost,"gain":gain,"reason":reason,"desc":desc})

func actions(who):
	var out=[]
	if who.begins_with("local"):
		var discount=1 if s.trust.get(who,0)>=3 or s.owner else 0
		for k in RAW:
			option(out,"assist."+k,"Collect 4 "+ITEMS[k].to_lower(),{"grain":3-discount},{k:4},"","Pass one hour")
		return out
	if who in s.jobs:
		var job=s.jobs[who]
		var wait=left(who)
		if wait>0:
			option(out,"wait","Wait here   ·   %ds"%wait,{},{}, "","For "+fmt(job.goods))
		else:
			option(out,"take","Collect "+fmt(job.goods),{},job.goods)
	if who=="farmer":
		option(out,"rack","Repair a rack   +4 barley",{"wood":2},{"grain":4})
		option(out,"reed","Weave mats   +3 barley",{"flax":2},{"grain":3})
		option(out,"labor","Work the fields   +2 barley",{},{"grain":2},"","Pass 2 hours")
		if has("barrow"): option(out,"bulk","Deliver a load   +12 barley",{"wood":6,"clay":2},{"grain":12})
	if who=="trader":
		for k in RAW:
			option(out,"sell."+k,"Sell "+ITEMS[k].to_lower()+"   +%d barley"%price(k),{k:2},{"grain":price(k)})
		for k in RAW:
			option(out,"buy."+k,"Buy 3 "+ITEMS[k].to_lower(),{"grain":5},{k:3})
		if has("shop"): option(out,"export","Sell 4 planks   +9 barley",{"board":4},{"grain":9})
	if who=="worker" and who not in s.jobs:
		for k in RAW:
			option(out,"hire."+k,"Gather 6 "+ITEMS[k].to_lower(),{"grain":2 if "worker" in s.friends else 3},{},"","20 seconds")
	if who=="carpenter" and has("barrow"):
		if s.chassis!="freight":
			option(out,"freight","Fit high sides to your cart",{"wood":3,"cord":1},{},"","12 more spaces")
		if s.chassis!="light":
			option(out,"light","Fit a light running frame",{"wood":1,"strap":1},{},"Unload the extra freight first" if s.chassis=="freight" and room()<10 else "","15% faster with handles up")
	if who=="potter" and has("lamp") and not s.wick:
		option(out,"wick","Fit a second wick",{"flax":2,"grain":2},{},"","Longer light range")
	if who=="hall":
		if not s.owner: option(out,"enthrone","Take your seat",{},{},"Power your estate at the gate" if s.estate!=2 else "")
		elif s.credit>0:
			option(out,"market","Sell the stock   +%d barley"%(s.credit*2),{},{"grain":s.credit*2},"","Send a steward to trade")
			option(out,"grant","Give the timber to local families",{},{},"","Strengthen ties with your neighbors")
		else: option(out,"millwait","Wait for the next shipment")
		option(out,"sunset","Wait until nightfall")
	if who=="west" and s.seal:
		if s.estate==0: option(out,"estate1","Commission the great hall",{"board":8,"clay":8,"grain":25})
		elif s.estate==1: option(out,"estate2","Install the power house",{"gear":2,"head":2,"board":4,"grain":20})
		else:
			option(out,"shipment","Order 8 planks",{"grain":4},{"board":8})
			option(out,"sunset","Watch the lamps come on")
	if who in ["leather","carpenter","worker","trader"] and who in s.friends and not s.spouse:
		option(out,"marry","Ask to share a home",{"grain":4},{},"Build a workshop first" if not has("shop") else ("Earn more trust" if s.trust.get(who,0)<5 else ""),"Marriage")
	if who==s.spouse and s.children.size()<3:
		option(out,"family","Raise a child together",{"grain":10},{},"Requires a family estate" if not s.estate else "", "Pass a year")
	if who=="elder":
		if not s.rights: option(out,"claim","Claim the south yard",{"grain":3},{},"" if has("barrow") else "Demonstrate a wheelbarrow")
		elif has("lights") and not s.seal:
			option(out,"seat","Take a council seat",{},{},"","Free gathering contracts")
			option(out,"timber","Claim timber rights",{},{},"","Free timber at the yard")
	if who in ["hearth","plot"]:
		option(out,"morning","Rest until sunrise")
		option(out,"evening","Wait until nightfall")
	if who=="river" and has("works") and s.credit>0:
		option(out,"planks","Take %d mill planks"%s.credit,{},{"board":s.credit})
	if who=="plot" and has("shop"):
		if s.seal=="timber": option(out,"timberload","Take timber   +6",{},{"wood":6})
		if "plot" not in s.jobs:
			option(out,"team","Commission 3 planks",{"grain":3},{},"","15 seconds")
	for id in PLANS:
		if has(id): continue
		var p=PLANS[id]
		if p[2]!=who and not (p[2]=="bench" and who=="plot" and has("shop")): continue
		if id not in s.read:
			option(out,"read."+id,"Research "+p[0].to_lower(),{},{},"","Open the design on your phone")
			continue
		var reason=""
		for req in p[3]:
			if not has(req): reason="Requires "+PLANS[req][0]
		if id=="shop" and not s.rights: reason="Claim the yard from Orun"
		option(out,"build."+id,STAGES[s.site] if id=="shop" else "Make "+p[0].to_lower(),recipe(id),{},reason)
	for k in PARTS:
		var p=PARTS[k]
		if p[0]!=who and not (p[0]=="bench" and who=="plot" and has("shop")): continue
		if p[0]=="plot" and not has("shop"): continue
		if p[2] and who in s.jobs: continue
		if k=="saw" and not has("shop"): continue
		var gain={}
		if not p[2]: gain[k]=1
		option(out,"part."+k,("Commission " if p[2] else "Make " if who!="trader" else "Buy ")+ITEMS[k].to_lower(),p[1],gain,"",str(p[2])+" seconds" if p[2] else "")
	if who in ["carpenter","potter","leather","worker","farmer","trader","elder"]:
		if who not in s.friends:
			option(out,"gift","Share a meal",{"grain":1},{},"You shared a meal today" if s.gifts.get(who,0)==day() else "","Build trust")
			if s.trust.get(who,0)>=3: option(out,"friend","Offer your friendship",{},{},"","Share a promise by the fire")
	if s.seal=="seat" and who=="worker":
		for a in out:
			if a.id.begins_with("hire."):
				a.cost={}
				a.desc="Council order   /   20 seconds"
				a.reason=""
	return out

func act(who,action):
	# Always reconstruct the offer so a stale menu cannot spend the same inventory twice.
	for a in actions(who):
		if a.id!=action: continue
		if a.reason: return a.reason
		change(a.cost,-1)
		change(a.gain)
		var parts=action.split(".")
		var id=parts[-1]
		var msg=a.title
		match parts[0]:
			"wait":
				tick(left(who)+.1)
				msg="Order ready. Collect it here."
			"assist":
				tick(DAY/24.)
				bond(who)
				msg="Returned with "+fmt(a.gain)
			"take":
				s.jobs.erase(who)
				bond(who)
				msg="Collected "+fmt(a.gain)
			"morning","evening":
				var h=7 if action=="morning" else 20
				tick(fposmod(h*DAY/24.-s.time-.01,DAY)+.01)
				msg="Day %d    %s"%[day(),time_string()]
			"sell":
				s.sales[id]=s.sales.get(id,0)+1
				bond(who)
			"hire": s.jobs[who]={"due":s.time+20,"goods":{id:6}}
			"team": s.jobs[who]={"due":s.time+15,"goods":{"board":3}}
			"claim":
				s.rights=true
				msg="The south yard is yours."
			"friend":
				s.friends.append(who)
				msg=NAMES[who][0]+" has given you their word."
			"gift":
				s.gifts[who]=day()
				bond(who)
			"labor":
				tick(DAY/12.)
				bond(who)
			"rack","reed","bulk": bond(who)
			"seat","timber":
				s.seal=action
				s.track=""
			"marry":
				s.spouse=who
				tick(DAY)
				msg="You and "+NAMES[who][0]+" wed by the river."
			"family":
				tick(365*DAY)
				var child=["Rin","Nera","Sen"][s.children.size()]
				s.children.append(child)
				msg="A year passes. Welcome home, "+child+"."
			"estate1","estate2":
				s.estate+=1
				tick(DAY*30)
				msg="The great hall stands on the ridge." if s.estate==1 else "Your estate is powered."
			"freight","light":
				s.chassis=id
				bond(who)
				msg="Cart refitted. "+a.desc
			"wick":
				s.wick=true
				bond(who)
				msg="The second flame extends the reach of your lamp."
			"enthrone": s.owner=true
			"grant":
				for role in ["trader","farmer","carpenter","potter","worker","leather","elder"]: bond(role)
				s.credit=0
			"market": s.credit=0
			"millwait": tick(120)
			"sunset": tick(fposmod(20*DAY/24.-s.time-.01,DAY)+.01)
			"planks": s.credit=0
			"part":
				if PARTS[id][2]:
					s.jobs[who]={"due":s.time+PARTS[id][2],"goods":{id:1}}
					msg="Ordered "+ITEMS[id].to_lower()+" from "+NAMES[who][0]
				else: s.moves+=1
			"build":
				if id=="shop":
					s.site+=1
					tick(24)
					if s.site<3: return note("Building stage %d of 3 complete"%s.site)
				s.made.append(id)
				s.moves+=2
				if id=="works": s.mill_start=s.time
				if id=="barrow":
					s.push=true
					s.glow=false
				if id=="lamp":
					s.glow=true
					s.push=false
				msg=PLANS[id][0]+" complete"
				if id=="lights":
					s.track=""
				elif s.track==id:
					s.track=""
					for k in ROUTE:
						if not has(k):
							s.track=k
							break
		return note(msg)
	return "Offer unavailable"

# Recursively resolve a missing part into a concrete person or resource.
func guide(id="",depth=0):
	if has("lights") and not s.seal: return ["elder","Choose your reward"]
	if depth>9: return ["bench","Check your pack"]
	if id=="": id=s.track
	if id=="" or has(id):
		if has("lights") and not s.seal: return ["elder","Choose your reward"]
		if s.seal and s.estate<2: return ["west","Build on the west ridge" if s.estate==0 else "Power the great hall"]
		if s.estate==2: return ["hall","Take your seat" if not s.owner else "Hold court"]
		return ["plot","Return home"]
	if id not in s.read: return ["phone","Tab   /   Study "+PLANS[id][0],id]
	for req in PLANS[id][3]:
		if not has(req): return guide(req,depth+1)
	if id=="shop" and not s.rights:
		if amount("grain")<3: return ["farmer","Earn 3 barley for the yard"]
		return ["elder","Claim the yard from Orun"]
	var result=source(recipe(id))
	if result.size(): return result
	return [PLANS[id][2],STAGES[s.site] if id=="shop" else "Make "+PLANS[id][0].to_lower()]

func source(cost):
	for k in missing(cost):
		for job in s.jobs:
			if k in s.jobs[job].goods: return [job,"Collect "+ITEMS[k].to_lower()+" from "+NAMES[job][0]]
		if k in RAW and room()==0: return ["pack","Pack full   /   I to free space"]
		if k in RAW: return [k,"Gather "+ITEMS[k].to_lower()]
		if k=="grain": return ["farmer","Earn barley from Vesa"]
		if k=="board" and s.credit: return ["river","Collect sawn planks"]
		var p=PARTS[k]
		var other=source(p[1])
		if other.size(): return other
		if p[0] in s.jobs: return [p[0],"Collect the previous order"]
		return [p[0],("Commission " if p[2] else "Get ")+ITEMS[k].to_lower()]
	return []
