extends RefCounted

const Forge = preload("forge.gd")
const ROCKS = [Vector2i(-6,-4),Vector2i(6,4),Vector2i(-6,4),Vector2i(6,-4),Vector2i(0,7),Vector2i(0,-7)]
var grid = AStarGrid2D.new()
var troops = []
var shots = []
var score = [0.0,0.0]
var winner = -1
var relay = true
var elapsed = 0.0

func _init(rows, objective=true, wave=0):
	relay = objective
	grid.region = Rect2i(-17,-10,35,21)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for rock in ROCKS:
		grid.fill_solid_region(Rect2i(rock-Vector2i.ONE,Vector2i(3,3)))
	var foes = [[3,2,1,0],[2,2,0,1],[2,0,0,0],[3,1,0,0],[2,2,0,0]]
	if wave>0:
		foes.append([2, wave%3,0,0])
	for team in 2:
		var army = [rows,foes][team]
		for i in army.size():
			troops.append(Forge.build(army[i],team,Vector2(14*(2*team-1),2.5*(i-(army.size()-1)*0.5))))

func free_cell(point):
	var p = Vector2i(point.round()).clamp(Vector2i(-17,-10),Vector2i(17,10))
	if grid.is_point_solid(p):
		return null
	return p

func walk(u, point, dt):
	var end = free_cell(point)
	if end==null:
		return
	if u.dest!=end:
		u.dest=end
		u.route=Array(grid.get_id_path(Vector2i(u.pos.round()),end))
		if u.route.size()>1:
			u.route.pop_front()
	if u.route.size():
		var next = Vector2(u.route[0])
		u.pos=u.pos.move_toward(next,dt*u.speed)
		if u.pos==next:
			u.route.pop_front()

func tick(dt):
	shots.clear()
	if winner>=0:
		return
	elapsed+=dt
	var alive=[0,0]
	var inside=[0,0]
	for u in troops:
		if u.hp<=0:
			continue
		u.cover=false
		for rock in ROCKS:
			if u.pos.distance_to(Vector2(rock))<3.2:
				u.cover=true
		var target=u.focus
		if target!=null and target.hp<=0:
			u.focus=null
			target=null
		if target==null:
			var best=INF
			for v in troops:
				if v.team==u.team or v.hp<=0:
					continue
				var priority=u.pos.distance_to(v.pos)
				if u.team==1 and priority<=u.arm.reach:
					priority-=5*(1-v.hp/v.max_hp)
				if priority<best:
					target=v
					best=priority
		if target==null:
			continue
		u.cooldown=max(0,u.cooldown-dt)
		var dist=u.pos.distance_to(target.pos)
		if u.goal!=null:
			walk(u,u.goal,dt)
			if u.pos.distance_to(u.goal)<0.1:
				u.pos=u.goal
				u.goal=null
		elif dist<=u.arm.reach:
			if u.cooldown<=0:
				u.cooldown=u.delay
				var damage=max(2,u.arm.hit-max(0,target.block-u.arm.pierce))
				if target.cover and dist>3:
					damage*=0.65
				damage*=0.42
				target.hp-=damage
				if u.team==1 and u.row[1]==2:
					u.hp=min(u.max_hp,u.hp+damage*0.2)
				shots.append([u,target])
		elif not u.hold:
			if relay and u.focus==null and u.pos.length()>3 and dist>6:
				walk(u,Vector2.ZERO,dt)
			else:
				walk(u,target.pos,dt)
	for u in troops:
		if u.hp>0:
			alive[u.team]+=1
			if u.pos.length()<=3.5:
				inside[u.team]+=1
	for i in 2:
		if relay and inside[i]>0 and inside[1-i]==0:
			score[i]+=dt
		if alive[1-i]==0 or score[i]>=20:
			winner=i
	if winner<0 and elapsed>=180:
		if score[0]==score[1]:
			winner=2
		else:
			winner=0 if score[0]>score[1] else 1
