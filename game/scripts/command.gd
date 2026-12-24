extends RefCounted

const SKILLS=["Paint target","Shockwave","Snare","Spore storm","Restoration","Blood writ","Kneel"]
const HELP=["Expose nearest foe within 12 for 6s. Direct hits deal +45%.","Stun enemies within 4.5 for 2s and hit for 18.","Trap and expose nearest foe within 7 for 2s.","Poison foes within 7 for 8s and inflict 12 damage.","Heal all allies within 6 for 28 hull.","Expose nearest within 9 for 5s. Strike for 14 or 45 below 35% HP.","Stun foes within 5 for 1.5s. Gain a 3s barrier."]
const COOLDOWNS=[13.0,18.0,11.0,17.0,20.0,12.0,18.0]
const RADIUS=[12.0,4.5,7.0,7.0,6.0,9.0,5.0]
const BIDS=["No casualties","Break their line","Blitz"]
const TERMS=["Win with everyone alive","Win with 6 crossfire or exposed hits","Win in 35 seconds"]
const POINTS=[Vector2(-2,-7),Vector2(0,0),Vector2(2,7)]
const TITLES=["A   FOUNDRY","B   CITADEL","C   REFINERY"]
var sites=[]
var captures=0
var assists=0
var flanks=0
var casts=0
var blocked=0.0
var strike_damage=0.0
var healing=0
var effects=[]
var message=""
var ttl=0.0
var contingency=false
var rallies=0
var next_plan=0.0

func init_sites():
	for i in 3:
		sites.append({pos=POINTS[i],owner=-1,control=0.0,pressure=-1})

func announce(line):
	message=line
	ttl=2.35

func update(arena,dt):
	ttl=maxf(0,ttl-dt)
	counterattack(arena,dt)
	if arena.relay and arena.score[0]>=charge_gain+3:
		charge_gain+=3
		earn(12)
	for unit in arena.troops:
		unit.reuse=maxf(0,unit.reuse-dt)
		unit.exposed=maxf(0,unit.exposed-dt)
		unit.stun=maxf(0,unit.stun-dt)
		unit.cross_time=maxf(0,unit.cross_time-dt)
	if sites.is_empty():
		return
	for i in sites.size():
		var site=sites[i]
		var count=[0,0]
		for unit in arena.troops:
			if unit.hp>0 and unit.pos.distance_to(site.pos)<=2.8:
				count[unit.team]+=1
		site.pressure=-1
		if count[0]>0 and count[1]>0:
			site.pressure=2
		elif count[0]+count[1]>0:
			var team=int(count[1]>0)
			site.pressure=team
			var polarity=1 if team==0 else -1
			site.control=clampf(site.control+polarity*dt*minf(1.6,1+0.3*(count[team]-1))/2.5,-1,1)
			if site.owner==1-team and site.control*polarity>=0:
				site.owner=-1
			if site.owner!=team and site.control*polarity>=1:
				site.owner=team
				if team==0:
					captures+=1
					earn(24)
					arena.energy=minf(100,arena.energy+12)
				announce(TITLES[i]+(" secured   +12 charge" if team==0 else " lost"))
		if site.owner>=0 and site.pressure in [-1,site.owner]:
			arena.score[site.owner]+=dt
	if arena.elapsed>=next_plan:
		next_plan=arena.elapsed+4
		var index=0
		for unit in arena.troops:
			if unit.hp<=0 or (unit.team==0 and unit.stance!=3):
				continue
			var pick=index%3
			var best=INF
			for j in 3:
				var site=sites[j]
				var cost=unit.pos.distance_to(site.pos)
				if unit.team and arena.industry and arena.industry.bounty==j and arena.industry.deadline-arena.elapsed<12. and index%2==0:
					cost-=15
				if site.owner==unit.team and site.pressure!=2:
					cost+=14
				if site.pressure==2:
					cost-=4
				if j==index%3:
					cost-=8
				if cost<best:
					best=cost
					pick=j
			unit.sector=pick
			if unit.team and arena.industry and not unit.hold and index<2 and arena.industry.breach[index]>.0:
				unit.goal=arena.industry.DEPOTS[index]
			index+=1

func signature(arena,u,enemy_cast=false):
	if u==null or u.hp<=0 or u.team!=int(enemy_cast) or u.reuse>0 or u.stun>0 or arena.winner>=0:
		return false
	var kind=u.row[0]
	if enemy_cast and kind<5:
		return false
	var radius=RADIUS[kind]
	var targets=[]
	for v in arena.troops:
		if v.hp<=0 or v.team!=(0 if enemy_cast else int(kind!=4)) or u.pos.distance_to(v.pos)>radius:
			continue
		if kind==4 and v.hp>=v.max_hp:
			continue
		targets.append(v)
	if enemy_cast and (targets.is_empty() or (kind==6 and targets.size()<2)):
		return false
	if targets.is_empty():
		announce("No wounded allies in reach" if kind==4 else "No enemy in reach")
		return false
	targets.sort_custom(func(a,b):return u.pos.distance_squared_to(a.pos)<u.pos.distance_squared_to(b.pos))
	if kind in [0,2,5]:
		targets.resize(1)
	for v in targets:
		match kind:
			0: v.exposed=6
			1:
				v.stun=2
				v.hp-=18
			2:
				v.exposed=2
				v.stun=2
			3:
				v.venom=8
				v.hp-=12
			4:
				healing+=roundi(minf(28,v.max_hp-v.hp))
				v.hp=minf(v.max_hp,v.hp+28)
			5:
				v.exposed=maxf(v.exposed,5)
				var wound=45 if v.hp<v.max_hp*0.35 else 14
				u.dealt+=minf(wound,v.hp)
				v.hp-=wound
				if v.hp<=0:
					arena.direct_kill(u,v)
			6:
				v.stun=maxf(v.stun,1.5)
				u.guard=maxf(u.guard,3)
		effects.append([v.pos,kind])
	u.reuse=COOLDOWNS[kind]
	if enemy_cast:
		announce("Court   /   Enemy used "+SKILLS[kind])
		return true
	if arena.plan==3:
		u.boost=maxf(u.boost,3)
	casts+=1
	if arena.trial: arena.trial.signature(arena,u)
	earn(12)
	announce("%s   /   %d affected"%[SKILLS[kind],targets.size()])
	return true

func amplify(attacker,victim):
	var direction=attacker.pos.direction_to(victim.pos)
	var cross=victim.cross_time>0 and direction.dot(victim.last_dir)<0.1
	victim.last_dir=direction
	victim.cross_time=2.4
	if cross:
		flanks+=1
		if ttl<=0:
			announce("Crossfire   /   +35% damage")
	if victim.exposed>0:
		assists+=1
	if cross or victim.exposed>0:
		attacker.combos+=1
		earn(10)
	return (1.35 if cross else 1.0)*(1.45 if victim.exposed>0 else 1.0)

func completed(arena,bid):
	if arena.winner!=0:
		return false
	match bid:
		0: return arena.troops.all(func(u):return u.team==1 or (u.hp>0 and u.losses==0))
		1: return combo_count(arena)>=6
		2: return arena.elapsed<=35
	return false

func combo_count(arena):
	var count=0
	for u in arena.troops:
		if not u.team:
			count+=u.combos
	return count

func rally(arena,u):
	if contingency or u==null or u.hp<=0 or u.team or arena.winner>=0 or u.hp>u.max_hp*0.45:
		return false
	contingency=true
	rallies+=1
	u.hp=minf(u.max_hp,u.hp+0.32*u.max_hp)
	u.guard=3.0
	u.stun=0.0
	u.venom=0.0
	effects.append([u.pos,4])
	announce("Last stand   /   32% hull restored")
	return true

var momentum=0
var reserve=""
var damage_denied=0.0
var focus_warning=""
var threat_time=0.0
var next_attack=11.0
var target_index=-1
var attack_until=0.0
var charge_gain=0.0

func earn(amount):
	if not reserve.is_empty() or momentum>=100:
		return
	momentum=mini(100,momentum+amount)
	if momentum==100:
		announce("Reserves ready   /   G to repair or B to assault")

func commit(arena,offense):
	if momentum<100 or not reserve.is_empty() or arena.winner>=0:
		return false
	reserve="Assault" if offense else "Reinforce"
	for u in arena.troops:
		if u.team or u.hp<=0:
			continue
		if offense:
			u.reuse=0
			u.boost=maxf(6,u.boost)
		else:
			var restore=minf(u.max_hp-u.hp,u.max_hp*0.25)
			u.hp+=restore
			damage_denied+=restore
			u.guard=maxf(u.guard,3.0)
		effects.append([u.pos,4])
	announce("Assault   /   Skills reset and surge for 6s" if offense else "Reinforced   /   Hull restored and barrier for 3s")
	return true

func counterattack(arena,dt):
	threat_time=maxf(0,threat_time-dt)
	if arena.elapsed<next_attack or not arena.troops.any(func(u):return u.team and u.hp>0 and u.row[1]==2):
		return
	next_attack=arena.elapsed+16
	var best=INF
	target_index=-1
	for i in arena.troops.size():
		var u=arena.troops[i]
		if u.team or u.hp<=0:
			continue
		var support=0
		for v in arena.troops:
			if v!=u and not v.team and v.hp>0 and v.pos.distance_to(u.pos)<5:
				support+=1
		var rating=support+u.hp/u.max_hp
		if rating<best:
			target_index=i
			best=rating
	if target_index>=0:
		threat_time=2.8
		attack_until=arena.elapsed+7.8
		focus_warning="Enemy hunters targeting slot %d"%(target_index+1)

func hunt(arena,u):
	if target_index<0 or arena.elapsed>=attack_until or threat_time>0 or u.team!=1 or u.row[1]!=2:
		return null
	var victim=arena.troops[target_index]
	return victim if victim.hp>0 else null
