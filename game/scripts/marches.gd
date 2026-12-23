extends RefCounted
const F=preload("forge.gd")
const REGIONS=["Mourn","Sable","Vael","Cinder","Dusk","Ivory","Oath","Ash"]
const DISTRICTS=["Reach","Divide","Wastes","Expanse","Basin","Narrows"]
const SITES=["Kilns","Plate mill","Viaduct","Barracks","Listening post","Gun pits","Citadel"]
const MODES=["Salvage","Relay","Elimination","Dominion","Regicide"]
const DEFENSES=["+4 enemy armor","Escort shield + respawns","Barrage every 6s"]
const CONDITIONS=["Armored   +2 armor","Hunt   +25% enemy speed","Storm   6s barrages","Drought   −25 starting charge","Veterans   +20 enemy HP","Ambush   4s enemy Surge"]
const PLANS=[
	["Second wind","First time below half hull, heal 18 and cleanse venom.",2],
	["Entrench","In cover, restore 3 hull per second while holding.",3],
	["Chain reaction","Direct kills blast other enemies within 3 m for 22.",4],
	["Aftershock","Casting a signature grants its user 3 seconds of Surge.",4],
	["Blood price","Melee hits heal for 30% of damage. Lose 10% max hull.",5],
	["Long watch","Shots beyond 7 m pierce 5 extra armor. Lose 12% speed.",5]]
var serial=0
var map_seed=0
var sites=[]
var held=0
var seals=0
var owned=0
var equipped=[-1,-1,-1]
var crowns=[0,0,0]
var best=0
var active=-1
var selected=0
var region=""

func read(cfg):
	for key in ["serial","map_seed","held","seals","owned","equipped","crowns","best"]:
		set(key,cfg.get_value("marches",key,get(key)))
	if map_seed==0:
		map_seed=randi_range(1,999999999)
	generate()

func write(cfg):
	for key in ["serial","map_seed","held","seals","owned","equipped","crowns","best"]:
		cfg.set_value("marches",key,get(key))

func generate():
	var rng=RandomNumberGenerator.new()
	rng.seed=map_seed+serial*8191
	region=REGIONS[rng.randi_range(0,7)]+" "+DISTRICTS[rng.randi_range(0,5)]
	var rules=range(6)
	var modes=[0,1,2,3,rng.randi_range(0,3),rng.randi_range(0,3)]
	var armies=[0,0,1,1,2,2]
	sites.clear()
	for i in 6:
		sites.append({mode=modes.pop_at(rng.randi_range(0,modes.size()-1)),foe=armies.pop_at(rng.randi_range(0,armies.size()-1)),rule=rules.pop_at(rng.randi_range(0,rules.size()-1))})
	sites.append({mode=4,foe=(map_seed+serial)%3,rule=-1})
	selected=0
	for i in 7:
		if open(i):
			selected=i
			break

func taken(i):
	return (held & (1<<i))!=0

func cuts():
	return int(taken(1))+int(taken(3))+int(taken(5))

func open(i):
	if i==6:
		return cuts()>0
	return not taken(i) and (i%2==0 or taken(i-1))

func prize(i):
	return [2,1,1] if i%2==0 and i<6 else ([4,2,2] if i<6 else [7,3,4+(3-cuts())*4])

func buy(house,i):
	if i<0 or i>=PLANS.size():
		return
	if not (owned & (1<<i)):
		if seals<PLANS[i][2]:
			return
		seals-=PLANS[i][2]
		owned|=1<<i
	equipped[house]=-1 if equipped[house]==i else i

func outfit(a,house):
	a.plan=equipped[house]
	if active>=0:
		var site=sites[active]
		if active==6:
			a.regicide=true
			a.escort_return=not taken(3)
			a.next_barrage=INF if taken(5) else 6.0
			a.barrage_interval=6
			var lord=a.troops.filter(func(u):return u.team)[0]
			lord.warden=true
			lord.max_hp+=90 if F.house(lord.row)==2 else 220
			lord.arm.hit*=1.22
		elif site.rule==2:
			a.next_barrage=6
			a.barrage_interval=6
		elif site.rule==3:
			a.energy=maxf(0,a.energy-25)
		for u in a.troops:
			if not u.team:
				continue
			u.max_hp+=mini(serial,8)*5
			if active==6 and not taken(1):
				u.block+=4
			match site.rule:
				0: u.block+=2
				1: u.speed*=1.25
				4: u.max_hp+=20
				5: u.boost=4
			u.hp=float(u.max_hp)
	for u in a.troops:
		if u.team:
			continue
		adjust(u,house)

func adjust(u,house):
	match equipped[house]:
		4:
			u.max_hp=roundi(u.max_hp*0.9)
			u.hp=float(u.max_hp)
		5: u.speed*=0.88

func settle(win,house,bonus):
	var i=active
	active=-1
	if i<0 or not win or not open(i):
		return [0,0,0]
	var loot=prize(i)
	loot[2]+=int(bonus)
	seals+=loot[2]
	if i==6:
		crowns[house]+=1
		best=maxi(best,3-cuts())
		serial+=1
		held=0
		generate()
	else:
		held|=1<<i
		selected=i+1 if i%2==0 else 6
	return loot

const SUPPORT=[
	["No support",0,"Cycle support before deployment. Pay only on Start Battle."],
	["Interceptors",2,"Cancel the first two enemy barrages."],
	["Siege shells",2,"The first two orbital strikes hit for 65 instead of 39."],
	["Vanguard",3,"Start with a full reserve. Use G or B immediately."]]
var support=0

func requisition(a):
	var price=SUPPORT[support][1]
	if active<0 or price>seals:
		return
	seals-=price
	match support:
		1: a.intercepts=2
		2: a.shells=2
		3: a.command.earn(100)
	support=0

func terrain():
	# Rotate each pair through the center. Preserve the approach to every objective.
	var rng=RandomNumberGenerator.new()
	rng.seed=map_seed+serial*1777+active*37
	var cover=[]
	for x in [3,7,10]:
		var z=[-4,4][rng.randi_range(0,1)]
		if x==7 and active!=6 and sites[active].mode==0:
			z=0
		var p=Vector2i(x,z)
		cover.append(p)
		cover.append(-p)
	return cover
