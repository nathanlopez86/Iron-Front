extends SceneTree

const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")

func _init():
	var results=[0,0]
	for mode in 4:
		for faction in 2:
			var wing=F.DEFAULT if faction==0 else F.BROOD
			for commanded in 2:
				var a=A.new(wing,mode==1,0,mode==0,{},-1,0,mode==3)
				if commanded:
					if mode==3 or mode==0:
						for i in wing.size():
							a.troops[i].goal=a.command.sites[i%3].pos if mode==3 else a.deposits[mini(i,2)].pos
							a.troops[i].hold=true
				for tick in 5401:
					if commanded and tick%30==0:
						var enemies=a.troops.filter(func(u):return u.team==1 and u.hp>0)
						var friends=a.troops.filter(func(u):return u.team==0 and u.hp>0)
						if enemies.size()>0 and friends.size()>0:
							for u in friends:
								if u.reuse<=0:
									a.command.signature(a,u)
								if u.hp<0.35*u.max_hp:
									a.command.rally(a,u)
								if mode==1 and tick%420==30:
									u.goal=a.center
							a.command.commit(a,true)
							if tick>=120:
								a.cast(1,enemies[0].pos,friends)
					a.tick(1.0/30)
					if a.winner>=0:
						break
				assert(a.winner>=0)
				results[commanded]+=int(a.winner==0)
				print("mode ",mode," house ",faction," commanded ",commanded," result ",a.winner," score ",a.score," time ",a.elapsed)
	print("Wins of eight, passive then scripted ",results)
	quit()
