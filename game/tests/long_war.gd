extends SceneTree
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
const I=preload("../scripts/industry.gd")

func _init():
	for rows in [F.DEFAULT,F.BROOD,F.COURT]:
		var a=A.new(rows,false,0,false,{},-1,0,true)
		var f=I.new(rows,{})
		a.industry=f
		a.barrage_interval=18
		for u in a.troops:
			f.fortify(u)
			if not u.team:
				u.hold=true
		for t in 12605:
			if t%60==0:
				var units=a.troops.filter(func(u):return not u.team and u.hp>0)
				for j in units.size():
					var u=units[j]
					if f.house<2 and j==0:
						if f.house==0 and u.get("haul",-1)<0:
							f.assign(u,I.SOURCES[0])
						if f.house==1 and u.pos.distance_to(I.SOURCES[0])>1.:
							u.goal=I.SOURCES[0]
					else:
						var site=a.command.sites[j%2]
						if u.goal==null and u.pos.distance_to(site.pos)>2.5:
							u.goal=site.pos
							u.engage=true
						a.command.signature(a,u)
				f.enqueue(a,1)
				var foes=a.troops.filter(func(u):return u.team and u.hp>0)
				if not foes.is_empty(): a.cast(1,foes[0].pos,units)
			a.tick(1./30)
			if a.winner>=0: break
		print("Long War ",f.house," duration ",roundi(a.elapsed)," score ",a.score," built ",f.built," winner ",a.winner)
		assert(a.winner>=0 and f.living(a)<=8 and f.built>0)
	quit()
