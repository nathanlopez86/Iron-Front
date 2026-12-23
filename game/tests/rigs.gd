extends SceneTree

func _init():
	validate.call_deferred()

func validate():
	var art=preload("../scripts/art.gd").new()
	for chassis in 7:
		for arm in 3:
			for shell in 2:
				for reactor in 2:
					var rig=art.model(root,[chassis,arm,shell,reactor])
					assert(rig.legs.size()==[2,4,6,0,0,2,2][chassis])
					var origin=rig.hull.position
					for i in 60:
						rig.animate(1.0/60,0.06)
						for leg in rig.legs:
							assert(leg[1].transform.is_finite() and leg[2].transform.is_finite())
							assert(leg[3].position.y>=0.1)
					assert(rig.fire().is_finite())
					rig.animate(0.06,0)
					assert(absf(rig.hull.position.z-origin.z)>0.001)
					rig.animate(2,0)
					assert(is_zero_approx(rig.hull.position.z))
					rig.free()
	print("84 configurations completed")
	quit()
