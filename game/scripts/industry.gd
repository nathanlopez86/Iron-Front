extends RefCounted

const F=preload("forge.gd")
const NAMES=["Ore","Biomass","Tribute"]
const HELP=[
	"Right click a vein with one unit. It shuttles ore to base until redirected.",
	"Hold a feeder pool for 3s to root. Keep a unit inside to drain biomass.",
	"Capture sectors. Each pays tribute, with a bonus for linked sectors."]
const SOURCES=[Vector2(-10,-7),Vector2(-10,7)]
const HOME=Vector2(-15,0)
const LIMIT=8
const GOAL=300
const TIME=420
var house
var plans
var ranks
var stock=0.
var spent=0
var built=0
var jobs=[]
var roots=[0.,0.]
var rate=0.
var arrivals=[]

func _init(rows,research):
	plans=rows.duplicate(true)
	ranks=research.duplicate(true)
	house=F.house(rows[0])

func price(i):
	return ceili(F.cost(plans[i])*.4)

func living(a):
	return a.troops.filter(func(u):return not u.team and u.hp>0).size()

func enqueue(a,i):
	if i<0 or i>=plans.size() or a.winner>=0 or jobs.size()>=3 or living(a)+jobs.size()>=LIMIT or stock<price(i):
		return false
	var cost=price(i)
	stock-=cost
	spent+=cost
	jobs.append({index=i,time=4.+cost*.085})
	return true

func cancel():
	if jobs.is_empty():
		return
	var cost=price(jobs.pop_back().index)
	stock+=cost
	spent-=cost

func assign(u,pos):
	u.haul=-1
	if house!=0:
		return false
	for i in SOURCES.size():
		if SOURCES[i].distance_to(pos)<1.9:
			u.haul=i
			u.goal=HOME if u.get("cargo",false) else SOURCES[i]
			u.dest=null
			u.focus=null
			u.hold=true
			u.engage=false
			u.waypoints.clear()
			return true
	return false

func fortify(u):
	u.max_hp*=2
	u.hp=float(u.max_hp)

func update(a,dt):
	update_front(a,dt)
	rate=0.
	var occupied=[false,false]
	var blocked=[false,false]
	for u in a.troops:
		if u.hp<=0 or u.stun>0:
			continue
		if house==0 and not u.team and u.get("haul",-1)>=0:
			var mine=SOURCES[u.haul]
			if u.get("cargo",false) and u.pos.distance_to(HOME)<1.2:
				stock+=25
				u.cargo=false
				u.goal=mine
				a.command.announce("Ore delivered   +25")
			elif not u.get("cargo",false) and u.pos.distance_to(mine)<1.:
				u.cargo=true
				u.goal=HOME
		if house==1:
			for i in SOURCES.size():
				if u.pos.distance_to(SOURCES[i])<=1.95:
					if u.team:
						blocked[i]=true
					elif u.goal==null:
						occupied[i]=true
	if house==1:
		for i in roots.size():
			roots[i]=minf(3.,roots[i]+dt) if occupied[i] and not blocked[i] else 0.
			if roots[i]>=3.:
				rate+=4.
	elif house==2:
		var linked=a.command.sites.filter(func(s):return s.owner==0 and s.pressure in [-1,0]).size()
		rate=linked*4.+maxi(0,linked-1)*2.
	stock+=rate*dt
	if jobs.is_empty():
		return
	jobs[0].time-=dt
	if jobs[0].time>0:
		return
	var row=plans[jobs.pop_front().index].duplicate()
	var recruit=F.build(row,0,HOME+Vector2(0,(built%5)-2),ranks.get(row[0],[0,0,0]))
	fortify(recruit)
	recruit.hold=true
	if rally>=0:
		recruit.goal=a.command.sites[rally].pos
		recruit.engage=true
	recruit.guard=4.
	recruit.recruit=true
	recruit.commander=false
	recruit.parts=[]
	built+=1
	arrivals.append(recruit)
	a.troops.append(recruit)
	a.command.announce(F.FRAMES[row[0]].name+" ready at base")

# An intact depot supplies one replacement roughly every 30 seconds.
const DEPOTS=[Vector2(10,-7),Vector2(10,7)]
const LOCKOUT=36.
const TICK=40.
var supply=30.
var downtime=[0.,0.]
var breach=[0.,0.]
var raids=0
var replacements=0
var bounty=1
var deadline=TICK
var claimed=0
var tokens=0
var rally=-1

func fund_replacement(unit):
	var cost=ceili(F.cost(unit.row)*.4)
	if supply<cost:
		return false
	supply-=cost
	replacements+=1
	return true

func update_front(a,dt):
	for i in 2:
		if downtime[i]>0:
			downtime[i]=maxf(0,downtime[i]-dt)
			continue
		var attackers=false
		var defended=false
		for u in a.troops:
			if u.hp>0 and u.stun<=0 and u.pos.distance_to(DEPOTS[i])<=2.2:
				if u.team: defended=true
				else: attackers=true
		if not attackers:
			breach[i]=0.
		elif not defended:
			breach[i]+=dt
		if breach[i]>=3.:
			downtime[i]=LOCKOUT
			breach[i]=0.
			raids+=1
			supply=maxf(0,supply-35.)
			stock+=35
			a.command.effects.append([DEPOTS[i],1])
			a.command.announce("Depot offline for 36s   •   +35 "+NAMES[house])
		else:
			supply=minf(140.,supply+1.65*dt)
	if a.elapsed<deadline:
		return
	var site=a.command.sites[bounty]
	if site.owner==0 and site.pressure==0:
		tokens+=1
		claimed+=1
		a.command.announce("Sector secured   •   Choose a field reward")
	elif site.owner==1 and site.pressure==1:
		supply=minf(140.,supply+50)
		a.command.announce("Enemy secured the bonus   •   +50 supplies")
	else:
		a.command.announce("Bonus denied   •   Neither side held the sector")
	a.command.effects.append([site.pos,4])
	deadline+=TICK
	bounty=(bounty+1)%3

func spend(a,offense):
	if tokens<=0 or a.winner>=0:
		return false
	tokens-=1
	if offense:
		a.shells+=2
		a.energy=minf(100.,a.energy+45.)
		a.command.announce("Two heavy strikes loaded   •   +45 charge")
	else:
		stock+=60
		for u in a.troops:
			if u.hp>0 and not u.team:
				u.hp=minf(u.max_hp,u.hp+u.max_hp*.20)
				a.command.effects.append([u.pos,4])
		a.command.announce("Wing repaired   •   +60 "+NAMES[house])
	return true
