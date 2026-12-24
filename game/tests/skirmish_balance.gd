extends SceneTree
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
const I=preload("../scripts/industry.gd")

func _init():
	for rows in [F.DEFAULT,F.BROOD,F.COURT]:
		for play in 2:
			var a=A.new(rows,false,0,false,{},-1,0,true)
			var f=I.new(rows,{})
			a.industry=f
			a.barrage_interval=18
			for u in a.troops: f.fortify(u)
			f.mobilize(a)
			for frame in 12610:
				if play and frame%45==0:
					if f.tier<2 or f.built>=2: f.construct()
					if f.built<2 or f.tier==3: f.enqueue(a,1)
					var j=0
					for u in a.troops:
						if u.team or u.hp<=0 or u.get("worker",false): continue
						var site=a.command.sites[j%2]
						if u.goal==null and u.pos.distance_to(site.pos)>2.5:
							u.goal=site.pos
							u.engage=true
						if f.tier>=2: a.command.signature(a,u)
						j+=1
				a.tick(1./30)
				if a.winner>=0: break
			print(f.house," active ",play," winner ",a.winner," seconds ",roundi(a.elapsed)," built ",f.built," points ",a.score)
			assert(a.winner>=0 and (play or a.winner!=0))
	quit()
