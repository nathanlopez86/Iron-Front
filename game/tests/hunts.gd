extends SceneTree
const L=preload("../scripts/legacy.gd")
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
func _init():
	var wins=0
	for house in 3:
		for foe in 3:
			var rows=[F.DEFAULT,F.BROOD,F.COURT][house]
			var a=A.new(rows,false,0,false,{},-1,0,false,false,foe)
			var l=L.new()
			l.hunt=foe
			l.prepare(a)
			var boss=a.troops[rows.size()]
			for i in rows.size():
				var u=a.troops[i]
				u.veteran=house*8+i
				l.outfit(u)
				u.focus=boss
			for t in 5402:
				if t%24==0:
					var friends=a.troops.filter(func(u):return not u.team and u.hp>0)
					for u in friends:
						a.command.signature(a,u)
						if u.hp<u.max_hp*.4: a.command.rally(a,u)
					a.command.commit(a,true)
					if t>=110: a.cast(1,boss.pos,friends)
				a.tick(1.0/30)
				if a.winner>=0: break
				l.phase(a)
			assert(a.winner>=0)
			l.settle(a,"Trial")
			wins+=int(a.winner==0)
			print(house," vs ",foe," result ",a.winner," time ",roundi(a.elapsed))
	print("Hunt wins ",wins," of 9")
	quit()
