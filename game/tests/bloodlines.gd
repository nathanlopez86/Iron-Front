extends SceneTree
const L=preload("../scripts/legacy.gd")
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")

func _init():
	var l=L.new()
	l.insight=[20,20,20]
	l.stock=[50,50,50]
	l.trophies=[1,1,1]
	for h in 3:
		for i in 4:
			l.study(h,i)
		assert(l.research[h]==15 and l.branch[h]==3)
		l.study(h,2)
		assert(l.branch[h]==2 and l.insight[h]==6)
		for i in 9:
			assert(l.craft(h*8,i))
			var u=F.build([F.DEFAULT,F.BROOD,F.COURT][h][0],0,Vector2.ZERO)
			u.veteran=h*8
			l.outfit(u)
			assert(i in u.parts and u.max_hp>0 and u.speed>0)
	l=L.new()
	var a=A.new(F.DEFAULT,false)
	var attacker=a.troops[2]
	var target=a.troops[5]
	attacker.veteran=2
	l.gear[2]=[1,4,6]
	l.leader[0]=2
	l.outfit(attacker)
	attacker.hp=20
	target.pos=attacker.pos+Vector2(3,0)
	for u in a.troops:
		if u!=attacker: u.cooldown=100
	for n in 4:
		attacker.cooldown=0
		a.tick(.01)
	assert(target.stun>0 and attacker.hp>20.1)
	attacker.parts=[7]
	attacker.hp=10
	a.direct_kill(attacker,target)
	assert(attacker.hp==24)
	var b=l.logbook(2)
	b.kills=10
	b.close=2
	b.chiefs=1
	l.history[2]=b
	var vet=F.build(F.DEFAULT[2],0,Vector2.ZERO)
	vet.veteran=2
	l.gear.clear()
	l.outfit(vet)
	assert(vet.max_hp==F.FRAMES[0].hp+15 and vet.arm.pierce==1 and vet.arm.hit>9)
	print("All 12 research nodes, 9 equipment recipes, combat triggers and 3 earned traits passed")
	quit()
