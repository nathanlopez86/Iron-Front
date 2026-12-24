extends RefCounted

const NAMES=["Voss","Cinder","Morrow","Slate","Karn","Ash","Vigil","Thane","Spite","Carrion","Grief","Hollow","Gore","Thirst","Blight","Maw","Vey","Iria","Ors","Lyss","Kehl","Sera","Tor","Nyra"]
const THRESHOLDS=[0,30,80,150,245,365,515]
const TALENTS=[
	["Executioner","35% more damage against targets below half health."],
	["Iron Will","Gain 35 hull and 1 armor."],
	["Predator","Move 25% faster and gain 1.2 attack range."],
	["Blood Pact","Recover 18% of direct hit damage."],
	["Storm","Recover weapon cooldowns 18% faster."],
	["Last Stand","Take 35% less direct damage below half health."]]
const RELICS=[
	["Furnace heart","+35% damage, −20% maximum hull",1],
	["Grave mantle","+3 armor, −15% movement speed",2],
	["Veil lens","+3 range, −10% damage",3],
	["Ash turbine","+35% speed and +12% fire rate, −15 hull",3],
	["Choir engine","Restore 2 hull per second to adjacent allies",4],
	["Rupture seal","Every direct hit splashes 30% damage within 3 m",5]]
const MISSIONS=[
	["The Slag Coast",0,"Seize three mining caches before your line collapses.",3,1],
	["Choir of Rust",1,"Moving relay. Enemy weapons fire 15% faster.",3,2],
	["The Bone Vault",2,"Break the armored guard. Bring piercing weapons.",4,2],
	["Cinder Fall",0,"Extract under artillery fire every six seconds.",5,2],
	["Hollow Crown",1,"Defend the relay against a fast hunting pack.",5,3],
	["The Black Gate",2,"Destroy the Warden and its escort. Kill the healer first.",7,4]]
const GOALS=["Capture 3 caches","Hold relay for 30s","Destroy all hostiles","Hold sectors to 60","First to 300"]
var medals={}
var charter=0
const CHARTERS=[
	["Standard issue",0,"No modifiers."],
	["Pathfinders",1,"Start with four seconds of Surge. Start with 15 less charge."],
	["Siege train",3,"Start with 35 extra charge. First strike arrives 3s earlier from the enemy."],
	["Iron reserve",6,"Start with 50 reserve. Signature skills take 6 seconds to come online."],
	["Riftbreaker",0,"Gain 3 armor penetration on every weapon. Start with 20 less charge."]]
var records={}
var xp={}
var talents={}
var equipped={}
var owned=[]
var shards=0
var stage=0
var deployments=0
var assignments=[[0,1,2,3,4,5,6,7],[8,9,10,11,12,13,14,15],[16,17,18,19,20,21,22,23]]
var doctrine=0
var stance={}
const TACTICS=["Advance","Hunt wounded","Skirmish","Secure objectives"]
const HINTS=["Attack nearby enemies","Focus weakened enemies in range","Back away between ranged attacks","Rush unguarded caches or the relay"]

func read_data(cfg):
	for field in ["xp","talents","equipped","owned","shards","stage","deployments","assignments","doctrine","stance","medals","records","charter"]:
		set(field,cfg.get_value("war",field,get(field)))

	if assignments.size()==2:
		assignments=assignments.duplicate(true)
		assignments.append(range(16,24))

func write_data(cfg):
	for field in ["xp","talents","equipped","owned","shards","stage","deployments","assignments","doctrine","stance","medals","records","charter"]:
		cfg.set_value("war",field,get(field))

func level(id):
	var result=0
	for threshold in THRESHOLDS:
		if xp.get(id,0)>=threshold:
			result+=1
	return result

func points(id):
	return level(id)-1-talents.get(id,[]).size()

func distinct(current):
	var unique={}
	for skill in current:
		unique[skill]=true
	return unique.size()

func learn(id,index):
	var current=talents.get(id,[])
	if points(id)<=0 or current.count(index)>=2 or index<0 or index>=TALENTS.size():
		return false
	if index not in current and current.size()>0 and distinct(current)>=3:
		return false
	if not talents.has(id):
		talents[id]=[]
	talents[id].append(index)
	return true

func use_relic(id,index):
	if index<0 or index>=RELICS.size():
		return false
	if index not in owned:
		var price=RELICS[index][2]
		if shards<price:
			return false
		shards-=price
		owned.append(index)
	if equipped.get(id,-1)==index:
		equipped.erase(id)
	else:
		for key in equipped.keys():
			if equipped[key]==index:
				equipped.erase(key)
		equipped[id]=index
	return true

func apply_to(u,id):
	u.veteran=id
	u.stance=stance.get(id,0)
	u.traits=talents.get(id,[])
	u.relic=equipped.get(id,-1)
	if 1 in u.traits:
		u.max_hp+=35*u.traits.count(1)
		u.block+=u.traits.count(1)
	if 2 in u.traits:
		u.speed*=1+0.25*u.traits.count(2)
		u.arm.reach+=1.2*u.traits.count(2)
	if 4 in u.traits:
		u.delay/=1+0.18*u.traits.count(4)
	match u.relic:
		0:
			u.arm.hit*=1.35
			u.max_hp=roundi(u.max_hp*0.8)
		1:
			u.block+=3
			u.speed*=0.85
		2:
			u.arm.reach+=3
			u.arm.hit*=0.9
		3:
			u.max_hp-=15
			u.delay/=1.12
			u.speed*=1.35
	match doctrine:
		1:
			u.speed*=1.18
			u.max_hp=roundi(u.max_hp*0.9)
		2:
			u.max_hp+=20
			u.speed*=0.86
	u.hp=float(u.max_hp)

func resolve(army,victory,mission,caches):
	var result={alloy=1,cores=0,records=[],advance=false}
	deployments+=1
	if victory:
		if mission>=0:
			var contract=MISSIONS[mission]
			result.alloy=contract[3]
			result.cores=contract[4]
			if stage%MISSIONS.size()==mission:
				stage+=1
				result.advance=true
		else:
			result.alloy=2
			result.cores=1
	for u in army:
		if u.team!=0 or u.get("recruit",false):
			continue
		var id=u.veteran
		var previous=level(id)
		var amount=15+int(victory)*15+int(u.hp>0)*5+mini(15,int(u.dealt/8))+3*caches
		xp[id]=xp.get(id,0)+amount
		result.records.append([id,amount,level(id)>previous,u.kills])
	shards+=result.cores
	return result

func honors():
	var total=0
	for flags in medals.values():
		for i in 3:
			total+=int((flags&(1<<i))!=0)
	return total

func apply_charter(arena):
	if honors()<CHARTERS[charter][1]:
		return
	match charter:
		1:
			arena.energy-=15
			for u in arena.troops:
				if not u.team:
					u.boost=4.0
		2:
			arena.energy+=35
			arena.next_barrage-=3
		3:
			arena.command.earn(50)
			for u in arena.troops:
				if not u.team:
					u.reuse=6.0
