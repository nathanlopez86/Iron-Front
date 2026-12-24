extends RefCounted
const F=preload("forge.gd")
const LENGTH=5
const TIERS=["Standard","Veteran","Inferno"]
const OBJECTIVES=["Capture 3 caches","Control the relay","Destroy their wing","Hold sectors to 60","Slay the Sovereign"]
const FOES=[
	["Glass cannons","Enemy fire hits 30% harder.\nThey lose 20% hull."],
	["Black rain","Artillery falls every 6 seconds.\nKeep your troops moving."],
	["Iron tide","Enemy units gain 4 armor\nbut move 25% slower."],
	["Blood rush","Enemy troops begin with\n7 seconds of Surge."],
	["Living steel","Foes regenerate 2 hull per second.\nFocus your fire."],
	["Sniper line","Ranged foes gain 2 reach.\nClose the distance."]]
const POWERS=[
	["Storm echo","Strikes repeat at half power\nafter 1.2 seconds."],
	["Phase veil","Sprinting grants a barrier\nfor 3 seconds."],
	["Reprisal","Enemies hitting a barrier become\nexposed for 4 seconds."],
	["Executioner","Weapon hits against exposed\ntargets deal 50% more damage."],
	["War engine","Direct kills restore 25 charge\nand reset the killer’s skill."],
	["Field surgery","Barrier also restores 22% hull\nto selected troops."],
	["Chain reaction","Direct kills blast nearby enemies\nfor 35 damage within 4 m."],
	["Thunderhead","Strikes stun survivors for 2s.\nFollow up for shatter damage."],
	["Afterburn","Surge grants 4s of barrier\nto the same units."],
	["Blood rite","Signature abilities give their\nuser 5 seconds of Surge."],
	["Slipstream","Sprint recovers in 7 seconds.\nClean escapes load a heavy shot."],
	["Capacitor","Signature abilities restore\n15 command charge."]]
var runs={}
var active={}
var burst=false
var procs=0

func state(h):
	if not runs.has(h):
		runs[h]={powers=[],clears=0,tier=0,best=0.,duration=0.,losses=0,archive=0,pinned=-1,last=[]}
	return runs[h]

func read(cfg):
	var saved=cfg.get_value("crucible","runs",{})
	if not saved is Dictionary:
		return
	for h in 3:
		var d=saved.get(h)
		if not d is Dictionary or not d.get("powers") is Array:
			continue
		if d.powers.size()>=LENGTH or not d.powers.all(func(id):return id is int and id>=0 and id<POWERS.size()):
			continue
		var r=state(h)
		for field in r.keys():
			if typeof(d.get(field))==typeof(r[field]):
				r[field]=d[field]
		r.tier=clampi(r.tier,0,2)

func write(cfg):
	cfg.set_value("crucible","runs",runs)

func offers(h):
	var r=state(h)
	var stage=r.powers.size()
	var rng=RandomNumberGenerator.new()
	rng.seed=7501+151*h+stage*19+r.clears*509
	var powers=range(POWERS.size())
	for p in r.powers: powers.erase(p)
	var traits=range(FOES.size())
	var modes=[0,1,2,3]
	var enemies=[0,1,2]
	var options=[]
	for i in 3:
		var p=powers.pop_at(rng.randi_range(0,powers.size()-1))
		var enemy=enemies.pop_at(rng.randi_range(0,enemies.size()-1))
		var rule=traits.pop_at(rng.randi_range(0,traits.size()-1))
		var mode=4 if stage==LENGTH-1 else modes.pop_at(rng.randi_range(0,modes.size()-1))
		options.append({house=h,power=p,enemy=enemy,rule=rule,mode=mode,stage=stage})
	if stage==0 and r.clears>0 and r.pinned in range(POWERS.size()) and r.archive & (1<<r.pinned):
		for pick in options:
			if pick.power==r.pinned:
				pick.power=options[0].power
				break
		options[0].power=r.pinned
	return options

func start(h,index):
	active=offers(h)[index]
	burst=false
	procs=0

func has_power(id):
	return not active.is_empty() and (active.power==id or id in state(active.house).powers)

func outfit(a):
	a.trial=self
	var r=state(active.house)
	a.regicide=active.mode==4
	a.escort_return=a.regicide
	var first=true
	for u in a.troops:
		if not u.team: continue
		u.max_hp+=active.stage*7
		u.arm.hit*=1.+r.tier*.12
		u.max_hp=roundi(u.max_hp*(1.+r.tier*.15))
		match active.rule:
			0:
				u.arm.hit*=1.3
				u.max_hp=roundi(u.max_hp*.8)
			1:
				a.next_barrage=5.
				a.barrage_interval=6.
			2:
				u.block+=4
				u.speed*=.75
			3: u.boost=7.
			5:
				if u.arm.reach>4: u.arm.reach+=2.
		if first and a.regicide:
			first=false
			u.warden=true
			u.max_hp+=220
			u.arm.hit*=1.25
		u.hp=float(u.max_hp)

func step(a,dt):
	for u in a.troops:
		if not u.team or u.hp<=0: continue
		if active.rule==4:
			u.hp=minf(u.max_hp,u.hp+2.*dt)
		if not burst and u.get("warden",false) and u.hp<=.5*u.max_hp:
			burst=true
			u.boost=6.
			for ally in a.troops:
				if not ally.team and ally.hp>0:
					var pos=ally.pos
					if not a.hazards.any(func(h):return h.pos.distance_to(pos)<3.5):
						a.hazards.append({pos=pos,time=3.,team=1,radius=2.7})
			a.command.announce("Sovereign unleashed   •   Sprint out of the impact zones")

func barrier(a,u,duration):
	u.guard=maxf(u.guard,duration)
	if has_power(5):
		var before=u.hp
		u.hp=minf(u.max_hp,u.hp+.22*u.max_hp)
		if u.hp>before:
			procs+=1
			a.command.healing+=roundi(u.hp-before)

func surge(a,u,duration):
	u.boost=maxf(u.boost,duration)
	if has_power(8):
		procs+=1
		barrier(a,u,4.)

func signature(a,u):
	if has_power(9):
		procs+=1
		surge(a,u,5.)
	if has_power(11):
		procs+=1
		a.energy=minf(100.,a.energy+15.)

func kill(a,u,target):
	if has_power(4):
		procs+=1
		u.reuse=0.
		a.energy=minf(100.,a.energy+25.)
	if has_power(6) and target!=null:
		procs+=1
		a.command.effects.append([target.pos,1])
		for foe in a.troops:
			if foe.team and foe.hp>0 and foe!=target and foe.pos.distance_to(target.pos)<=4.:
				foe.hp-=35.

func finish(win,seconds):
	if active.is_empty(): return ""
	var r=state(active.house)
	var result=""
	if win:
		r.powers.append(active.power)
		r.archive|=1<<active.power
		r.duration+=seconds
		if r.powers.size()==LENGTH:
			r.clears+=1
			if r.best==0. or r.duration<r.best: r.best=r.duration
			r.last=r.powers.duplicate()
			r.powers=[]
			result="Crown %d earned   •   %.1fs of winning battles   •   New draft ready"%[r.clears,r.duration]
			r.duration=0.
			r.losses=0
		else:
			result="%s secured   •   %d / 5 victories   •   Checkpoint saved"%[POWERS[active.power][0],r.powers.size()]
	else:
		r.losses+=1
		result="Checkpoint kept   •   %d / 5 victories   •   Refit or try another route"%r.powers.size()
	active={}
	return result
