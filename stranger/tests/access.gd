extends SceneTree
const Life=preload("../valley_life.gd")
var w
func _init(): run.call_deferred()

func run():
	w=preload("../place.gd").new()
	root.add_child(w)
	w.build()
	var model=Life.new()
	for stage in [0,1,2]:
		model.s.estate=stage
		if stage:
			model.s.site=3
			model.s.made=Life.ROUTE.duplicate()
		w.sync(model)
		var grid=AStarGrid2D.new()
		grid.region=Rect2i(-67,-40,99,108)
		grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.update()
		for x in range(-67,32):
			for z in range(-40,68):
				var p=Vector2(x,z)
				if not w.can_walk(p): grid.set_point_solid(Vector2i(x,z))
		for id in Life.SITES.keys()+w.patches.keys():
			if id=="hall" and not stage: continue
			var found=false
			var target=w.poi(id)
			for v in range(24):
				var approach=Vector2i((target+Vector2.UP.rotated(v*TAU/24)*2).round())
				if not grid.is_in_boundsv(approach) or grid.is_point_solid(approach): continue
				w.location=Vector2(approach)
				w.yaw=-(target-w.location).angle()-PI/2
				if w.focus(id)!=id: continue
				if not grid.get_id_path(Vector2i(0,62),approach).is_empty():
					found=true
					break
			if not found:
				print("Inaccessible ",id," stage ",stage)
				if id in Life.SITES: quit(1); return
		print("Route from hillside to every station verified at stage ",stage)
	quit()
