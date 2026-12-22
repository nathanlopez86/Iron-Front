extends SceneTree
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
func _init():
	var a=A.new(F.DEFAULT)
	var wing=a.troops.slice(0,5)
	assert(a.cast(0,Vector2.ZERO,wing))
	assert(not a.cast(1,Vector2.ZERO,wing))
	assert(wing[0].guard==4.0)
	assert(not F.valid([[2,0,0,0],[0,0,0,0]]))
	for relay in [true,false]:
		for wave in 4:
			a=A.new(F.DEFAULT,relay,wave)
			for i in 10801:
				wing=a.troops.filter(func(u): return u.team==0 and u.hp>0)
				if i%60==0 and not wing.is_empty():
					var foes=a.troops.filter(func(u): return u.team==1 and u.hp>0)
					if not foes.is_empty():
						foes.sort_custom(func(u,v): return u.pos.distance_to(a.center)<v.pos.distance_to(a.center))
						if i%600==0 and relay:
							for u in wing:
								u.goal=a.center
						elif i>=180 and a.energy>=45:
							a.cast(1,foes[0].pos,wing)
						elif i%600==540:
							a.cast(0,Vector2.ZERO,wing)
				a.tick(1.0/60)
				if a.winner>=0:
					break
			print(relay," ",wave," winner ",a.winner," seconds ",a.elapsed)
			assert(a.winner>=0)
	quit()
