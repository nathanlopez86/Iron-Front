extends SceneTree
const A=preload("../scripts/arena.gd")
const M=preload("../scripts/marches.gd")
const F=preload("../scripts/forge.gd")

func _init():
	var m=M.new()
	m.map_seed=423
	var results=[0,0]
	for turn in 12:
		m.serial=turn
		m.generate()
		for i in 7:
			m.active=i
			var site=m.sites[i]
			var a=A.new(F.DEFAULT,site.mode==1,0,site.mode==0,{},-1,0,site.mode==3,false,site.foe,m.terrain())
			for obj in a.command.sites+a.deposits:
				assert(a.free_cell(obj.pos)!=null)
			for p in A.SITES:
				assert(a.free_cell(p)!=null)
	for house in 3:
		for foe in 3:
			for safe in 2:
				m.serial=0
				m.generate()
				m.active=6
				m.held=63 if safe else 3
				var rows=[F.DEFAULT,F.BROOD,F.COURT][house]
				var a=A.new(rows,false,0,false,{},-1,0,false,false,foe,m.terrain())
				m.outfit(a,house)
				var lord=a.troops[rows.size()]
				assert(lord.warden and a.escort_return==not safe)
				for u in a.troops:
					if not u.team:
						u.focus=lord
				for t in 5402:
					if t%24==0:
						var friends=a.troops.filter(func(u):return not u.team and u.hp>0)
						for u in friends:
							a.command.signature(a,u)
							if u.hp<u.max_hp*.4:
								a.command.rally(a,u)
						a.command.commit(a,true)
						if t>110:
							a.cast(1,lord.pos,friends)
					a.tick(1.0/30)
					if a.winner>=0:
						break
				assert(a.winner>=0)
				results[safe]+=int(a.winner==0)
				print(house," versus ",foe," safe ",safe," winner ",a.winner," time ",roundi(a.elapsed))
	print("Early vs full assault wins out of nine ",results)
	quit()
