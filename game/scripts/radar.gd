extends Control

const Art=preload("art.gd")
var game
var scale_factor=6.0

func _ready():
	position=Vector2(1192,496)
	size=Vector2(228,146)
	tooltip_text="Left click to zoom and center   •   Right click to move\nShift + right click queues a waypoint   •   M hides map"

func project(p):
	return size/2+p*scale_factor

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		var p=(event.position-size/2)/scale_factor
		if game.picking_dash:
			game.picking_dash=false
			if event.button_index==1:
				game.sprint(p)
			game.refresh()
			accept_event()
			return
		if game.targeting:
			game.targeting=false
			if event.button_index==1:
				game.ability(1,p)
			game.refresh()
		elif event.button_index==1:
			game.cam.size=minf(game.cam.size,15)
			game.cam.position=Vector3(0,32,22)
			game.pan(Vector2(p.x,p.y/1.21))
		elif event.button_index==2:
			game.order(p,null,event.shift_pressed,event.ctrl_pressed)
			game.refresh()
		accept_event()

func _draw():
	var a=game.sim
	if a==null:
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("091015e8"))
	draw_rect(Rect2(Vector2.ZERO,size),Art.STEEL,false,2)
	for x in range(-15,16,5):
		draw_line(project(Vector2(x,-10)),project(Vector2(x,10)),Color("253139"))
	for z in range(-10,11,5):
		draw_line(project(Vector2(-17,z)),project(Vector2(17,z)),Color("253139"))
	for rock in a.obstacles:
		draw_rect(Rect2(project(Vector2(rock))-Vector2.ONE*8,Vector2.ONE*16),Art.STEEL)
	for d in a.deposits:
		if not d.done:
			draw_circle(project(d.pos),6,Art.FIRE if d.raid>0 else Art.GOLD,false,2)
	if a.industry:
		for i in 2:
			draw_circle(project(a.industry.DEPOTS[i]),9,Art.FIRE if a.industry.downtime[i]<=0 else Art.STEEL,false,2)
		draw_circle(project(a.command.sites[a.industry.bounty].pos),17,Color.WHITE,false,1)
		draw_rect(Rect2(project(a.industry.HOME)-Vector2.ONE*6,Vector2.ONE*12),Art.ICE,false,2)
		if a.industry.house!=2:
			for source in a.industry.SOURCES:
				draw_circle(project(source),9,Art.GOLD,false,2)
	for s in a.command.sites:
		draw_circle(project(s.pos),13,[Art.GOLD,Art.ICE,Art.FIRE][s.owner+1],false,2)
	if a.relay:
		draw_circle(project(a.center),20,Art.GOLD,false,2)
	for h in a.hazards:
		draw_circle(project(h.pos),h.radius*scale_factor,Art.FIRE if h.team else Art.ICE,false,2)
	for u in a.troops:
		if u.hp<=0:
			continue
		var p=project(u.pos)
		if u in game.selected:
			draw_circle(p,6,Color.WHITE,false,1)
			if u.goal!=null:
				for dest in [u.goal]+u.waypoints:
					draw_line(p,project(dest),Art.GOLD if u.engage else Art.ICE,1.2)
					p=project(dest)
					draw_circle(p,2,Art.BONE)
		draw_circle(project(u.pos),5 if u.get("warden",false) else 3,Art.FIRE if u.team else Art.ICE)
	var corners=PackedVector2Array()
	for screen in [Vector2(0,94),Vector2(1440,94),Vector2(1440,657),Vector2(0,657),Vector2(0,94)]:
		var v=Plane(Vector3.UP,0).intersects_ray(game.cam.project_ray_origin(screen),game.cam.project_ray_normal(screen))
		corners.append(project(Vector2(v.x,v.z)).clamp(Vector2.ZERO,size))
	draw_polyline(corners,Color("ffffff90"),1.0)
