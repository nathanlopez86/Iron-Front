extends RefCounted

const CENTER_OPEN=18.
const RAID_SECONDS=10.
const Forge = preload("forge.gd")
const ROCKS = [Vector2i(-6,-4),Vector2i(6,4),Vector2i(-6,4),Vector2i(6,-4),Vector2i(0,7),Vector2i(0,-7)]
var evasions=0
var command=preload("command.gd").new()
var industry=null
var trial=null
var conquest=false
var regicide=false
var endless=false
var cleared=0
var intermission=false
var escort_return=false
var court_ready=0.0
var barrage_interval=10
var plan=-1
var intercepts=0
var shells=0
var obstacles=ROCKS.duplicate()
var collapsed=[]
var mission_id=-1
var grid = AStarGrid2D.new()
var troops = []
var shots = []
var score = [0.0,0.0]
var winner = -1
var relay = true
var salvage=false
var deposits=[]
var collected=0
var stolen=0
var next_raid=0.0
var elapsed = 0.0
var energy=60.0
var events=[]
var hazards=[]
var next_barrage=7.0
var next_shift=14.0
var center=Vector2.ZERO
var moves=0
const SITES=[Vector2.ZERO,Vector2(4,-7),Vector2(-4,7)]
const COST=[35,45,30]

func cast(id,p,group):
	if winner>=0 or energy<COST[id]:
		return false
	if id==1:
		hazards.append({pos=p,time=1.25,team=0,radius=3.6,power=65 if shells>0 else 39})
		if trial and trial.has_power(0):
			trial.procs+=1
			hazards.append({pos=p,time=2.45,team=0,radius=3.6,power=hazards.back().power*.5})
		if shells>0:
			shells-=1
			command.announce("Siege shell fired   /   %d remaining"%shells)
	else:
		if group.is_empty():
			return false
		for u in group:
			if trial and id==0:
				trial.barrier(self,u,4.)
			elif trial:
				trial.surge(self,u,5.)
			elif id==0:
				u.guard=4.0
			else:
				u.boost=5.0
	energy-=COST[id]
	return true

func tactics(dt):
	events.clear()
	collapsed.clear()
	energy=minf(100,energy+dt*3.4)
	if relay and elapsed>=next_shift:
		next_shift+=14
		moves+=1
		center=SITES[moves%3]
		for u in troops:
			if u.team==1 and u.hp>0:
				u.goal=center
	if elapsed>=next_barrage:
		next_barrage+=6 if mission_id==3 else barrage_interval
		var best=-1
		var mark=Vector2.ZERO
		for u in troops:
			if u.team or u.hp<=0:
				continue
			var nearby=0
			for v in troops:
				if not v.team and v.hp>0 and v.pos.distance_to(u.pos)<3.2:
					nearby+=1
			if nearby>best:
				best=nearby
				mark=u.pos
		if intercepts>0:
			intercepts-=1
			command.announce("Barrage intercepted   /   %d remaining"%intercepts)
		elif best>0:
			hazards.append({pos=mark,time=2.65,team=1,radius=3.2})
	for h in hazards.duplicate():
		h.time-=dt
		if h.time<=0:
			for u in troops:
				if u.hp>0 and u.team!=h.team and u.pos.distance_to(h.pos)<=h.radius:
					var hit=(23 if h.team else h.get("power",39))*(0.25 if u.guard>0 else 1.0)
					if h.team==0:
						if u.stun>0:
							hit*=1.5
							command.earn(20)
							command.announce("Shatter   /   Strike hit a stunned foe for +50%")
						command.strike_damage+=minf(u.hp,hit)
						if trial and trial.has_power(7) and u.hp>hit:
							trial.procs+=1
							u.stun=maxf(u.stun,2.)
					elif u.guard>0:
						command.blocked+=23-hit
						command.earn(12)
					u.hp-=hit
			if h.team and h.has("dodging"):
				var escaped=h.dodging.filter(func(unit):return unit.hp>0 and unit.pos.distance_to(h.pos)>h.radius)
				if not escaped.is_empty():
					energy=minf(100.,energy+15.)
					command.earn(15)
					evasions+=1
					if trial and trial.has_power(10):
						shells+=1
						trial.procs+=1
					command.announce("Clean escape   •   +15 charge and +15 reserve")
					for runner in escaped:
						command.effects.append([runner.pos,4])
			for rock in obstacles.duplicate():
				if h.pos.distance_to(Vector2(rock))<=2.1:
					obstacles.erase(rock)
					collapsed.append(rock)
					grid.fill_solid_region(Rect2i(rock-Vector2i.ONE,Vector2i(3,3)),false)
					for unit in troops:
						unit.dest=null
						unit.route=[]
					command.announce("Cover destroyed   /   Route open")
			events.append(h)
			hazards.erase(h)
	for u in troops:
		if u.venom>0:
			u.hp-=minf(dt,u.venom)*1.8
			u.venom=maxf(0,u.venom-dt)
		u.rush=maxf(0,u.rush-dt)
		u.guard=maxf(0,u.guard-dt)
		u.boost=maxf(0,u.boost-dt)
		if u.hp<=0:
			continue
		if u.relic==4:
			for ally in troops:
				if ally.team==u.team and ally!=u and ally.hp>0 and ally.pos.distance_to(u.pos)<5.0:
					ally.hp=minf(ally.max_hp,ally.hp+dt*2)
		if u.mod==6:
			var patient=null
			for ally in troops:
				if ally!=u and ally.team==u.team and ally.hp>0 and ally.hp<ally.max_hp and u.pos.distance_to(ally.pos)<4:
					if patient==null or ally.hp/ally.max_hp<patient.hp/patient.max_hp:
						patient=ally
			if patient!=null:
				var heal=2.1 if Forge.organic(u.row) else 1.6
				patient.hp=minf(patient.max_hp,patient.hp+dt*heal)
		if u.row[0]==4:
			for v in troops:
				if v.hp>0 and v.team==u.team and v!=u and v.pos.distance_to(u.pos)<4.5:
					v.hp=minf(v.max_hp,v.hp+dt*1.6)
		if u.row[0]==3:
			u.hp=minf(u.max_hp,u.hp+dt*0.8)


func _init(rows, objective=true, wave=0, expedition=false, research={},mission=-1,cycle=0,dominion=false,court_enemy=false,army_override=-1,layout=null):
	conquest=dominion
	if conquest:
		command.init_sites()
		obstacles=[Vector2i(-7,-4),Vector2i(7,4),Vector2i(-7,4),Vector2i(7,-4),Vector2i(3,-4),Vector2i(-3,4)]
	mission_id=mission
	if mission in [1,4]:
		obstacles=[Vector2i(-8,0),Vector2i(8,0),Vector2i(-2,5),Vector2i(2,-5),Vector2i(-9,-8),Vector2i(9,8)]
	elif mission in [2,5]:
		obstacles=[Vector2i(-3,-6),Vector2i(3,6),Vector2i(-3,6),Vector2i(3,-6),Vector2i(-7,0),Vector2i(7,0)]
	elif mission==3:
		obstacles=[Vector2i(-5,0),Vector2i(5,0),Vector2i(0,-5),Vector2i(0,5)]
		next_barrage=4
	if layout!=null:
		obstacles=layout.duplicate()
	salvage=expedition
	if salvage:
		for p in [Vector2(-10,-7),Vector2(-9,7),Vector2.ZERO,Vector2(8,-8),Vector2(10,7)]:
			deposits.append({pos=p,opens=CENTER_OPEN if p==Vector2.ZERO else 0.,progress=0.0,raid=0.0,contested=false,done=false})
	relay = objective
	grid.region = Rect2i(-17,-10,35,21)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for rock in obstacles:
		grid.fill_solid_region(Rect2i(rock-Vector2i.ONE,Vector2i(3,3)))
	var foes = [[3,2,1,0],[2,2,0,1],[2,0,0,0],[3,1,0,0],[2,2,0,0]]
	if wave>0:
		foes[4]=[2,wave%3,1,0]
	if Forge.house(rows[0])==2 and wave%2==1:
		foes=Forge.DEFAULT
	if Forge.organic(rows[0]):
		foes=Forge.DEFAULT
	if court_enemy:
		foes=Forge.COURT
	if army_override>=0:
		foes=[Forge.DEFAULT,Forge.BROOD,Forge.COURT][army_override]
	for team in 2:
		var army = [rows,foes][team]
		for i in army.size():
			var rank=research.get(army[i][0],[0,0,0]) if team==0 else [0,0,0]
			troops.append(Forge.build(army[i],team,Vector2(14*(2*team-1),2.5*(i-(army.size()-1)*0.5)),rank))

	if salvage:
		var sentry=troops[rows.size()+1]
		sentry.pos=Vector2(10,0)
		sentry.goal=Vector2.ZERO
	if mission>=0:
		var enemy_index=0
		for u in troops:
			if not u.team:
				continue
			u.max_hp+=mini(70,cycle*12)
			if mission==1:
				u.delay/=1.15
			if mission==2:
				u.block+=3
			if mission==4:
				u.speed*=1.4
				u.delay*=0.9
			if mission==5:
				if enemy_index==0:
					u.max_hp+=230
					u.arm.hit*=1.4
					u.warden=true
				if enemy_index==1:
					u.relic=4
			u.hp=float(u.max_hp)
			enemy_index+=1

func free_cell(point):
	var p = Vector2i(point.round()).clamp(Vector2i(-17,-10),Vector2i(17,10))
	if grid.is_point_solid(p):
		return null
	return p

func walk(u, point, dt):
	var end = free_cell(point)
	if end==null:
		return
	if u.dest!=end:
		u.dest=end
		u.route=Array(grid.get_id_path(Vector2i(u.pos.round()),end))
		if u.route.size()>1:
			u.route.pop_front()
	if u.route.size():
		var next = Vector2(u.route[0])
		u.rush=1.0
		u.pos=u.pos.move_toward(next,dt*u.speed*(2.8 if u.get("dash_until",0.)>elapsed else (1.6 if u.boost>0 else 1.0)))
		if u.pos==next:
			u.route.pop_front()

# Detach scouts for unguarded lanes. A pinned scout can be replaced.
func raid_orders():
	if elapsed<next_raid:
		return
	next_raid=elapsed+1.
	var available=troops.filter(func(u):return u.team and u.hp>0 and not u.hold)
	for u in available:
		if u.get("raider",false):
			u.goal=null
			u.raider=false
	var targets=deposits.filter(func(d):return not d.done)
	targets.sort_custom(func(a,b):return a.raid>b.raid if a.raid!=b.raid else a.pos.x>b.pos.x)
	for d in targets.slice(0,2):
		if available.is_empty():
			break
		var scout=available[0]
		for u in available:
			if u.pos.distance_squared_to(d.pos)<scout.pos.distance_squared_to(d.pos):
				scout=u
		available.erase(scout)
		scout.raider=true
		if scout.pos.distance_to(d.pos)>2.1:
			scout.goal=d.pos

func tick(dt):
	shots.clear()
	if winner>=0 or intermission:
		return
	elapsed+=dt
	if conquest or escort_return:
		reinforce(dt)
	command.update(self,dt)
	if trial: trial.step(self,dt)
	if industry:
		industry.update(self,dt)
	tactics(dt)
	if salvage:
		raid_orders()
	separate(dt)
	var alive=[0,0]
	var inside=[0,0]
	for u in troops:
		if u.hp<=0:
			continue
		u.cover=false
		for rock in obstacles:
			if u.pos.distance_to(Vector2(rock))<3.2:
				u.cover=true
		if not u.team:
			if u.get("regen",0)>0:
				u.hp=minf(u.max_hp,u.hp+dt*u.regen)
			if plan==0 and u.hp<u.max_hp*0.5 and not u.get("second_wind",false):
				u.second_wind=true
				u.venom=0
				u.hp=minf(u.max_hp,u.hp+18)
				command.effects.append([u.pos,4])
				command.announce("Second wind   /   Hull restored")
			if plan==1 and u.hold and u.cover:
				u.hp=minf(u.max_hp,u.hp+dt*3)
		if u.stun>0:
			continue
		if u.team and u.row[0]>=5 and u.reuse<=0 and elapsed>=court_ready and not (regicide and u.get("warden",false)):
			if command.signature(self,u,true) and regicide:
				court_ready=elapsed+4.0
		var target=u.focus
		var hunter=command.hunt(self,u)
		if hunter!=null:
			target=hunter
		if target!=null and target.hp<=0:
			u.focus=null
			target=null
		if target==null:
			var best=INF
			for v in troops:
				if v.team==u.team or v.hp<=0:
					continue
				var priority=u.pos.distance_to(v.pos)
				if u.stance==1 and priority<=u.arm.reach:
					priority=-100+v.hp/v.max_hp
				if u.team==1 and priority<=u.arm.reach:
					priority-=5*(1-v.hp/v.max_hp)
				if priority<best:
					target=v
					best=priority
		if target==null:
			# Orders still matter after the last defender falls.
			if u.goal!=null:
				walk(u,u.goal,dt)
				if u.pos.distance_to(u.goal)<.1:
					u.goal=null if u.waypoints.is_empty() else u.waypoints.pop_front()
					u.dest=null
			elif u.stance==3 and not u.hold:
				advance_objective(u,dt)
			continue
		u.cooldown=max(0,u.cooldown-dt*(1.85 if u.boost>0 else 1.0))
		var dist=u.pos.distance_to(target.pos)
		if u.goal!=null and not (u.engage and dist<=u.arm.reach):
			walk(u,u.goal,dt)
			if u.pos.distance_to(u.goal)<0.1:
				u.pos=u.goal
				u.goal=null if u.waypoints.is_empty() else u.waypoints.pop_front()
				u.dest=null
		elif conquest and hunter==null and u.sector>=0 and u.focus==null and not u.hold and dist>3.0 and u.pos.distance_to(command.sites[u.sector].pos)>2.1:
			walk(u,command.sites[u.sector].pos,dt)
		elif u.stance==3 and not u.hold and u.focus==null and advance_objective(u,dt):
			continue
		elif u.stance==2 and not u.hold and u.focus==null and u.cooldown>0 and u.arm.reach>4 and dist<u.arm.reach*0.62:
			walk(u,u.pos+(u.pos-target.pos).normalized()*2.1,dt)
		elif dist<=u.arm.reach:
			if u.cooldown<=0:
				u.cooldown=u.delay
				var extra=5 if not u.team and plan==5 and dist>7 else 0
				var damage=max(2,u.arm.hit-max(0,target.block-u.arm.pierce-extra))
				if target.cover and dist>3:
					damage*=0.65
				if target.guard>0:
					if u.team:
						command.blocked+=damage*0.75*0.19
						if trial and trial.has_power(2):
							trial.procs+=1
							u.exposed=maxf(u.exposed,4.)
					damage*=0.25
				if target.row[0]==1 and target.hold:
					damage*=0.78
				if u.row[0]==0 and u.rush>0:
					damage*=1.5
					u.rush=0
				damage*=0.19 if u.team else 0.25
				if not u.team:
					damage*=command.amplify(u,target)
					if trial and trial.has_power(3) and target.exposed>0:
						damage*=1.5
						trial.procs+=1
					if troops.any(func(v):return v.get("commander",false) and v.hp>0 and v.pos.distance_to(u.pos)<=5):
						damage*=1.1
					if 8 in u.get("parts",[]) and target.hp<target.max_hp*.3:
						damage*=2
				if u.row[0]>=5:
					match u.row[1]:
						0:
							if target.exposed>0:
								target.exposed=minf(6,target.exposed+0.4)
						1:
							if target.exposed>0:
								damage*=1.4
						2:
							if target.hp<target.max_hp*0.35:
								damage*=1.6
				if u.mod==3 and target.hp<target.max_hp*0.45:
					damage*=1.45
				if u.mod==4:
					if Forge.organic(u.row):
						u.hp=minf(u.max_hp,u.hp+damage*0.18)
					elif u.team==0:
						energy=minf(100,energy+damage*0.24)
				if 0 in u.traits and target.hp<target.max_hp*0.5:
					damage*=1+0.35*u.traits.count(0)
				if 5 in target.traits and target.hp<target.max_hp*0.5:
					damage*=pow(0.65,target.traits.count(5))
				if 3 in u.traits:
					u.hp=minf(u.max_hp,u.hp+damage*0.18*u.traits.count(3))
				if target.get("warden",false) and shielded():
					damage*=0.5
				if not u.team and plan==4 and u.row[1]==2:
					u.hp=minf(u.max_hp,u.hp+minf(target.hp,damage)*0.3)
				if u.relic==5:
					for v in troops:
						if v.team!=u.team and v!=target and v.hp>0 and v.pos.distance_to(target.pos)<3:
							v.hp-=damage*0.30
				if 1 in u.get("parts",[]):
					u.hp=minf(u.max_hp,u.hp+minf(target.hp,damage)*.12)
				if 6 in u.get("parts",[]):
					u.salvo=u.get("salvo",0)+1
					if u.salvo%4==0:
						target.stun=maxf(1,target.stun)
						command.effects.append([target.pos,1])
				u.dealt+=minf(damage,target.hp)
				target.hp-=damage
				if target.hp<=0:
					direct_kill(u,target)
				if Forge.organic(u.row):
					if u.row[1]==0:
						target.venom=2.5
					if u.row[1]==1:
						for victim in troops:
							if victim.team!=u.team and victim!=target and victim.pos.distance_to(target.pos)<3.2:
								victim.hp-=damage*0.55
				if Forge.organic(u.row) and u.row[1]==2:
					u.hp=min(u.max_hp,u.hp+damage*0.12)
				shots.append([u,target])
		elif not u.hold and not u.get("raider",false):
			if conquest and hunter==null and u.sector>=0 and u.focus==null:
				continue
			if u.stance==3 and u.focus==null and holding_objective(u):
				continue
			if relay and hunter==null and u.focus==null and u.pos.distance_to(center)>3 and dist>6:
				walk(u,center,dt)
			else:
				walk(u,target.pos,dt)
	for u in troops:
		if u.hp>0:
			alive[u.team]+=1
			if u.pos.distance_to(center)<=3.5:
				inside[u.team]+=1
	for i in 2:
		if relay and inside[i]>0 and inside[1-i]==0:
			score[i]+=dt
		if (not conquest and alive[1-i]==0 and (i==1 or (not salvage and not relay))) or score[i]>=(industry.GOAL if industry else (60 if conquest else 30)):
			winner=i
	if salvage and alive[0]>0:
		for d in deposits:
			if d.done or elapsed<d.opens:
				continue
			var nearby=[false,false]
			for unit in troops:
				if unit.hp>0 and unit.pos.distance_to(d.pos)<=2.6:
					nearby[unit.team]=true
			d.contested=nearby==[true,true]
			if nearby==[false,true]:
				d.raid+=dt
				if d.raid>=RAID_SECONDS:
					d.done=true
					stolen+=1
					command.announce("Enemy extracted a cache   /   %d of 3"%stolen)
			elif not d.contested:
				d.raid=maxf(0,d.raid-dt*2.)
			if nearby==[true,false]:
				d.progress+=dt
				if d.progress>=2:
					d.done=true
					collected+=1
					command.earn(24)
		if stolen>=3:
			winner=1
		if collected>=3:
			winner=0
	if endless:
		if alive[0]==0:
			winner=1
		elif alive[1]==0:
			winner=-1
			intermission=true
			cleared+=1
		return
	if regicide:
		var lord=troops.filter(func(u):return u.get("warden",false))[0]
		if lord.hp<=0:
			winner=0 if alive[0]>0 else 2
		elif alive[0]==0 or elapsed>=180:
			winner=1
		return
	if not conquest and alive==[0,0]:
		winner=2
	if industry and alive[0]==0 and industry.jobs.is_empty():
		winner=1
	if winner<0 and elapsed>=(industry.TIME if industry else 180):
		if salvage:
			winner=1
		elif score[0]==score[1]:
			winner=2
		else:
			winner=0 if score[0]>score[1] else 1

func separate(dt):
	for i in troops.size():
		var u=troops[i]
		if u.hp<=0:
			continue
		for j in range(i):
			var v=troops[j]
			if v.hp<=0:
				continue
			var delta=u.pos-v.pos
			var space=(Forge.FRAMES[u.row[0]].scale+Forge.FRAMES[v.row[0]].scale)*0.9
			if delta.length()>=space:
				continue
			var push=(delta.normalized() if delta.length()>0 else Vector2.RIGHT)*minf(space-delta.length(),dt*3)*0.5
			for unit in [u,v]:
				var pos=unit.pos+(push if unit==u else -push)
				if unit.goal==null and not unit.hold and absf(pos.x)<=17 and absf(pos.y)<=10 and free_cell(pos)!=null:
					unit.pos=pos

func advance_objective(u,dt):
	if relay and u.pos.distance_to(center)>2.4:
		walk(u,center,dt)
		return true
	if not salvage:
		return false
	var nearest=null
	var best=INF
	for d in deposits:
		if d.done:
			continue
		var distance=u.pos.distance_to(d.pos)
		if distance<2.35:
			return false
		var contested=false
		for v in troops:
			if v.hp>0 and v.team!=u.team and v.pos.distance_to(d.pos)<=2.6:
				contested=true
				break
		if not contested and distance<best:
			best=distance
			nearest=d.pos
	if nearest==null:
		return false
	walk(u,nearest,dt)
	return true

func holding_objective(u):
	if relay:
		return u.pos.distance_to(center)<=2.4
	for d in deposits:
		if not d.done and u.pos.distance_to(d.pos)<2.35:
			return true
	return false

func reinforce(dt):
	for u in troops:
		if industry and not u.team:
			continue
		if regicide and (not u.team or u.get("warden",false)):
			continue
		if u.hp>0:
			continue
		if u.return_time<0:
			u.return_time=12.0 if industry else (12.0 if regicide else 9.0)
			u.losses+=1
			continue
		u.return_time=maxf(0.,u.return_time-dt)
		if u.return_time>0:
			continue
		if industry and not industry.fund_replacement(u):
			continue
		u.hp=float(u.max_hp)
		u.pos=u.spawn
		u.waypoints.clear()
		u.goal=null
		u.focus=null
		u.hold=false
		u.dest=null
		u.cooldown=0
		u.stun=0
		u.venom=0
		u.exposed=0
		u.boost=0
		u.guard=2
		u.cross_time=0
		u.reuse=maxf(0,u.reuse-9)
		u.return_time=-1
		if not u.team:
			command.announce("Reinforcements have arrived")

func direct_kill(u,target=null):
	if trial and not u.team: trial.kill(self,u,target)
	if not u.team and plan==2 and target!=null:
		command.effects.append([target.pos,2])
		for v in troops:
			if v.team and v.hp>0 and v.pos.distance_to(target.pos)<=3:
				v.hp-=22
	if target!=null and target.get("warden",false):
		u.chiefs=u.get("chiefs",0)+1
	if u.get("hunger",false):
		u.hp=minf(u.max_hp,u.hp+30)
	if 7 in u.get("parts",[]):
		for v in troops:
			if v.team==u.team and v.hp>0:
				v.hp=minf(v.max_hp,v.hp+14)
				command.effects.append([v.pos,4])
	u.kills+=1
	if not u.team:
		command.earn(16)
	if u.row[0]==5:
		u.boost=maxf(u.boost,3)
	elif u.row[0]==6:
		for ally in troops:
			if ally.team==u.team and ally.hp>0 and ally.pos.distance_to(u.pos)<=6:
				if not u.team:
					command.healing+=roundi(minf(20,ally.max_hp-ally.hp))
				ally.hp=minf(ally.max_hp,ally.hp+20)
				command.effects.append([ally.pos,4])

func shielded():
	return escort_return and troops.any(func(v):return v.team and not v.get("warden",false) and v.hp>0)

func next_wave():
	if not intermission:
		return
	intermission=false
	hazards.clear()
	events.clear()
	next_barrage=elapsed+7
	energy=minf(100,energy+40)
	command.threat_time=0
	command.target_index=-1
	for u in troops:
		if u.team:
			u.max_hp+=18
			u.arm.hit*=1.10
			u.pos=Vector2(-14 if cleared%2 else 14,u.spawn.y)
			u.hp=float(u.max_hp)
			u.guard=1
		elif u.hp>0:
			u.hp=minf(u.max_hp,u.hp+u.max_hp*.3)
			u.guard=2
		u.focus=null
		u.goal=null
		u.dest=null
		u.route.clear()
		u.waypoints.clear()
		u.stun=0
		u.venom=0
		u.exposed=0
		u.cooldown=0
		u.reuse=0
	command.announce("Wave %d   /   Incoming from the "%(cleared+1)+("west" if cleared%2 else "east"))
