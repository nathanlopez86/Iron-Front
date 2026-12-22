extends RefCounted

const LIMIT = 600
const HOUSES = ["Vesper Foundry", "Thorn Communion"]
const FRAMES = [
	{name="Kestrel", cost=56, hp=78, speed=4.5, scale=0.83},
	{name="Bastion", cost=91, hp=160, speed=2.8, scale=1.12},
	{name="Briar", cost=62, hp=93, speed=4.1, scale=0.91},
	{name="Bloom", cost=101, hp=170, speed=2.6, scale=1.04},
	{name="Halo", cost=78, hp=85, speed=3.5, scale=0.93}]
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
const DEFAULT = [[1,2,1,0],[0,1,0,0],[0,0,0,1],[1,0,1,0],[4,1,0,0]]

static func cost(row):
	var points = 0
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
		if not row is Array or row.size()!=4:
			return false
		for i in 4:
			if not row[i] is int or row[i]<0 or row[i]>=SLOTS[i].size() or (i==0 and row[i] in [2,3]):
				return false
	return total(rows)<=LIMIT

static func build(row, team, pos):
	var frame = FRAMES[row[0]]
	var shell = SHELLS[row[2]]
	var arm = ARMS[row[1]]
	return {row=row, team=team, pos=pos, hp=float(frame.hp), max_hp=frame.hp,
		speed=frame.speed*shell.speed, block=shell.block, arm=arm,
		delay=arm.delay*CORES[row[3]].delay, cooldown=0.0, focus=null,
		goal=null, hold=false, route=[], dest=null, cover=false, guard=0.0, boost=0.0, rush=0.0}
