extends SceneTree
const Trial=preload("../scripts/crucible.gd")
const A=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")

func _init():
	for house in 3:
		var rows=[F.DEFAULT,F.BROOD,F.COURT][house]
		var wins=[0,0]
		for path in 3:
			var t=Trial.new()
			for stage in 4:
				t.start(house,path)
				t.finish(true,45.)
			for lane in 3:
				for active in 2:
					t.start(house,lane)
					var a=A.new(rows,false,0,false,{},-1,0,false,false,t.active.enemy)
					t.outfit(a)
					var boss=a.troops[rows.size()]
					for frame in 5402:
						if active and frame%24==0:
							var friends=a.troops.filter(func(u):return not u.team and u.hp>0)
							for u in friends:
								u.focus=boss
								a.command.signature(a,u)
								if u.hp<u.max_hp*.4: a.command.rally(a,u)
							a.command.commit(a,true)
							if frame>110: a.cast(1,boss.pos,friends)
						a.tick(1./30)
						if a.winner>=0: break
					assert(a.winner>=0)
					wins[active]+=int(a.winner==0)
		print(F.HOUSES[house]," boss victories (idle, directed) /9 ",wins)
		assert(wins[1]>0)
	quit()
