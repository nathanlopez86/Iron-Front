extends SceneTree
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
const M=preload("../scripts/marches.gd")

func _init():
	var m=M.new()
	m.map_seed=23
	m.generate()
	m.buy(0,0)
	assert(m.equipped[0]==-1)
	m.seals=100
	for i in M.PLANS.size():
		m.buy(0,i)
		var a=A.new(F.DEFAULT,false)
		m.outfit(a,0)
		var u=a.troops[0]
		var v=a.troops[5]
		assert(a.plan==i)
		match i:
			0:
				u.hp=30
				u.venom=2
				a.tick(.01)
				assert(u.venom==0 and u.hp>47)
				u.hp=30
				a.tick(.01)
				assert(u.hp==30)
			1:
				u.hold=true
				u.pos=Vector2(-8,4)
				u.hp=30
				a.tick(.1)
				assert(u.hp>30)
			2:
				var hp=a.troops[6].hp
				a.direct_kill(u,v)
				assert(a.troops[6].hp==hp-22)
			3:
				v.pos=u.pos+Vector2(2,0)
				assert(a.command.signature(a,u))
				assert(u.boost==3)
			4:
				assert(u.max_hp==144)
				u.hp=30
				v.pos=u.pos+Vector2(2,0)
				v.stun=3
				a.tick(.01)
				assert(u.hp>30)
			5:
				assert(u.speed<F.build(u.row,0,Vector2.ZERO).speed)
				var shooter=a.troops[2]
				for other in a.troops:
					if other!=shooter:
						other.cooldown=5
				v.pos=shooter.pos+Vector2(8,0)
				v.block=5
				v.stun=2
				var hp=v.hp
				a.tick(.01)
				assert(is_equal_approx(hp-v.hp,shooter.arm.hit*.25))
	m.active=6
	m.held=3
	for i in range(1,4):
		var a=A.new(F.DEFAULT,false)
		m.outfit(a,0)
		m.support=i
		var before=m.seals
		m.requisition(a)
		assert(m.seals==before-M.SUPPORT[i][1])
		assert(a.shielded())
		for u in a.troops:
			if u.team and not u.get("warden",false):
				u.hp=0
		assert(not a.shielded())
		a.reinforce(.01)
		a.reinforce(12.1)
		assert(a.shielded())
		match i:
			1:
				a.elapsed=6.1
				a.tactics(.05)
				assert(a.intercepts==1 and a.hazards.is_empty())
			2:
				a.cast(1,Vector2.ZERO,[])
				assert(a.hazards[0].power==65 and a.shells==1)
			3: assert(a.command.momentum==100)
	print("Six field tactics, three support orders and escort shield passed")
	quit()
