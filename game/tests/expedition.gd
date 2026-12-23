extends SceneTree
const Rift=preload("../scripts/expedition.gd")
const Arena=preload("../scripts/arena.gd")
const F=preload("../scripts/forge.gd")
const Career=preload("../scripts/career.gd")

func _init():
	for house in 3:
		var rows=[F.DEFAULT,F.BROOD,F.COURT][house]
		var r=Rift.new()
		var war=Career.new()
		for stage in 3:
			var a=Arena.new(rows,stage==1,stage,stage==0,{},Rift.MAPS[stage])
			for i in rows.size():
				var u=a.troops[i]
				war.apply_to(u,house*8+i)
				if not stage:
					u.goal=a.deposits[mini(i,2)].pos
					u.hold=true
			assert(r.depth==stage)
			r.kit=0 if stage==1 else (1 if stage else -1)
			r.outfit(a)
			for tick in 5402:
				if tick%24==0:
					if stage==0 and tick==240:
						for unit in a.troops.slice(0,2):
							unit.goal=Vector2.ZERO
					var foes=a.troops.filter(func(u):return u.team and u.hp>0)
					var friends=a.troops.filter(func(u):return not u.team and u.hp>0)
					if friends.size() and foes.size():
						for u in friends:
							a.command.signature(a,u)
							if u.hp<u.max_hp*0.4:
								a.command.rally(a,u)
							if stage==1 and tick%420==0:
								u.goal=a.center
						a.command.commit(a,true)
						if tick>110:
							a.cast(1,foes[0].pos,friends)
				a.tick(1.0/30)
				r.phase(a)
				if a.winner>=0:
					break
			assert(a.winner==0)
			print("House ",house," battle ",stage+1," win ",a.winner==0," seconds ",roundi(a.elapsed))
			r.settle(a.troops,a.winner==0)
			war.resolve(a.troops,a.winner==0,-1,a.collected)
		assert(r.clears==1)
	var field=Arena.new(F.DEFAULT,false)
	var soldier=field.troops[0]
	var foe=field.troops[F.DEFAULT.size()]
	foe.pos=soldier.pos+Vector2(2,0)
	foe.hold=true
	soldier.goal=Vector2(-12,-8)
	soldier.engage=true
	var start=soldier.pos
	field.tick(0.05)
	assert(soldier.pos==start and soldier.dealt>0)
	foe.hp=0
	field.tick(0.05)
	assert(soldier.pos!=start)
	print("Attack move passed")
	quit()
