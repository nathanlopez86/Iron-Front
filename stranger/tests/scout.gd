extends SceneTree
func _init(): explore.call_deferred()
func explore():
	var w=preload("../place.gd").new()
	var m=preload("../valley_life.gd").new()
	root.add_child(w)
	w.build()
	w.sync(m)
	for i in 4:
		w.location=[Vector2(0,62),Vector2(0,25),Vector2(-3,16),Vector2(24,6)][i]
		w.yaw=[0.,0.,.78,-1.04][i]
		if i==3:
			m.s.made.append_array(["works","mill"])
			w.sync(m)
		w.update_eye(0)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg("/tmp/im%d.jpg"%i)
	quit()
