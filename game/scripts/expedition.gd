extends RefCounted

const TITLES=["Ash landing","The crossing","The heart engine"]
const INTEL=["Secure three caches or wipe out the defenders.","Hold the relay for 30 s or wipe out the hunters.","Destroy the Warden and its escort."]
const DANGER=["Artillery every 6 s. Split your wing.","Fast hunters. Protect your back line.","At half hull the Warden targets all allies."]
const MAPS=[3,4,5]
const MODES=[0,1,2]
const LOOT=[[0,0],[3,1],[7,3],[13,6]]
const KITS=["Field hospital","Siege rounds","Phase drive"]
const EFFECTS=["Restore another 35% hull","+28% damage, −12% speed","+35% speed and +2 range"]
var depth=0
var health={}
var kit=-1
var active=false
var enraged=false
var clears=0

func read(config):
	clears=config.get_value("rift","clears",0)
	depth=config.get_value("rift","depth",0)
	health=config.get_value("rift","health",{})

func write(config):
	config.set_value("rift","clears",clears)
	config.set_value("rift","depth",depth)
	config.set_value("rift","health",health.duplicate())

func fraction(id):
	if depth==0:
		return 1.0
	return minf(1.0,health.get(id,0.6)+(0.35 if kit==0 else 0.0))

func outfit(arena):
	enraged=false
	for u in arena.troops:
		if u.team:
			continue
		u.hp=u.max_hp*fraction(u.veteran)
		if kit==1:
			u.arm.hit*=1.28
			u.speed*=0.88
		elif kit==2:
			u.speed*=1.35
			u.arm.reach+=2

func phase(arena):
	if depth!=2 or enraged:
		return
	for boss in arena.troops:
		if boss.get("warden",false) and boss.hp>0 and boss.hp<=boss.max_hp*0.5:
			enraged=true
			arena.command.announce("WARDEN   /   Break formation! Move out of the red circles.")
			for u in arena.troops:
				if not u.team and u.hp>0:
					arena.hazards.append({pos=u.pos,time=3.4,team=1,radius=2.35})
			return

func settle(army,win):
	active=false
	kit=-1
	health.clear()
	if not win:
		depth=0
		return [0,0]
	depth+=1
	if depth==3:
		clears+=1
		return extract()
	for u in army:
		if not u.team:
			health[u.veteran]=clampf(u.hp/u.max_hp+0.25,0.4,1.0)
	return [0,0]

func extract():
	var haul=LOOT[depth]
	depth=0
	health.clear()
	kit=-1
	return haul
