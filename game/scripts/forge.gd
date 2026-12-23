extends RefCounted

const LIMIT = 600
const HOUSES = ["Vesper Foundry", "Thorn Communion","Aurum Court"]
const COURT=[[6,2,1,0],[5,2,0,1],[5,0,0,0],[6,1,0,0]]
const GENES=["Unspliced","Fleet sinew","Iron marrow","Death instinct","Blood dynamo","Far sight","Mender glands"]
const REGALIA=[
	{name="Nailcaster",cost=23,reach=8,hit=14,delay=0.44,pierce=1},
	{name="Judgment bow",cost=42,reach=11,hit=42,delay=1.68,pierce=5},
	{name="Goreblade",cost=11,reach=2.6,hit=32,delay=0.57,pierce=4}]
const FRAMES = [
	{name="Kestrel", cost=56, hp=78, speed=4.5, scale=0.83},
	{name="Bastion", cost=91, hp=160, speed=2.8, scale=1.12},
	{name="Briar", cost=62, hp=93, speed=4.1, scale=0.91},
	{name="Bloom", cost=101, hp=170, speed=2.6, scale=1.04},
	{name="Halo", cost=78, hp=85, speed=3.5, scale=0.93},
	{name="Harrier",cost=92,hp=116,speed=5.1,scale=1.0},
	{name="Rector",cost=128,hp=178,speed=3.6,scale=1.13}]
const ARMS = [
	{name="Arc repeater", cost=23, reach=8, hit=9, delay=0.32, pierce=0},
	{name="Sun lance", cost=42, reach=12, hit=39, delay=1.85, pierce=6},
	{name="Rift talons", cost=11, reach=2.3, hit=23, delay=0.58, pierce=2}]
const SHELLS = [
	{name="Silk", cost=0, block=0, speed=1.0},
	{name="Ceramic", cost=24, block=5, speed=0.76}]
const CORES = [
	{name="Pulse", cost=0, delay=1.0},
	{name="Overdrive", cost=21, delay=0.74}]
const SLOTS = [FRAMES, ARMS, SHELLS, CORES]
const BROOD=[[3,1,0,0],[2,2,1,0],[2,0,0,1],[3,0,0,0],[2,2,1,1]]
const ORGANIC=[
	{name="Spore volley",cost=23,reach=7,hit=9,delay=0.46,pierce=1},
	{name="Acid cyst",cost=42,reach=10,hit=31,delay=1.86,pierce=4},
	{name="Leech fangs",cost=11,reach=2.3,hit=23,delay=0.58,pierce=2}]
const MODULES=["Standard","Outrider","Ward","Assassin","Capacitor","Siege drive","Field medic"]
const MUTATIONS=["Wild","Longstride","Brood sac","Ravenous","Siphon","Burrower","Symbiote"]
const DEFAULT = [[1,2,1,0],[0,1,0,0],[0,0,0,1],[1,0,1,0],[4,1,0,0]]

static func cost(row):
	var points = 12 if row.size()==5 and row[4]!=0 else 0
	for i in 4:
		points += SLOTS[i][row[i]].cost
	return points

static func total(rows):
	var sum = 0
	for row in rows:
		sum += cost(row)
	return sum

static func valid(rows):
	if not rows is Array or rows.is_empty() or rows.size()>8:
		return false
	for row in rows:
		if not row is Array or row.size() not in [4,5]:
			return false
		if row.size()==5 and (not row[4] is int or row[4]<0 or row[4]>=MODULES.size()):
			return false
		for i in 4:
			if not row[i] is int or row[i]<0 or row[i]>=SLOTS[i].size():
				return false
		if house(row)!=house(rows[0]):
			return false
	return total(rows)<=LIMIT

static func organic(row):
	return row[0] in [2,3]

static func house(row):
	return 2 if row[0]>=5 else int(organic(row))

static func living(row):
	return house(row)!=0

static func regalia(row):
	return [FRAMES[row[0]].name,weapon(row).name,["Duelist weave","Cathedral plate"][row[2]],["Steady","Adrenal graft"][row[3]],GENES[row[4] if row.size()>4 else 0]]

static func weapon(row):
	if house(row)==2:
		return REGALIA[row[1]]
	return (ORGANIC if organic(row) else ARMS)[row[1]]

static func build(row, team, pos, ranks=[0,0,0]):
	var frame = FRAMES[row[0]]
	var shell = SHELLS[row[2]]
	var arm = weapon(row).duplicate()
	var mod=row[4] if row.size()==5 else 0
	var hp=frame.hp+10*ranks[0]+(25 if mod==2 else 0)
	arm.hit*=1.0+0.05*ranks[1]
	var pace=1.0+0.06*ranks[2]+[0.0,0.25,-0.12,0.0,0.0,-0.18,0.0][mod]
	if mod==5:
		arm.reach+=1.4 if organic(row) else 2.0
	return {spawn=pos,return_time=-1.0,losses=0,reuse=0.0,exposed=0.0,stun=0.0,last_dir=Vector2.ZERO,cross_time=0.0,combos=0,sector=-1,stance=0,traits=[],relic=-1,dealt=0.0,kills=0,veteran=-1,row=row, team=team, pos=pos, hp=float(hp), max_hp=hp, mod=mod, venom=0.0,
		speed=frame.speed*shell.speed*pace, block=shell.block, arm=arm,
		delay=arm.delay*CORES[row[3]].delay, cooldown=0.0, focus=null,
		engage=false,waypoints=[], goal=null, hold=false, route=[], dest=null, cover=false, guard=0.0, boost=0.0, rush=0.0}
