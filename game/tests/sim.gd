extends SceneTree
const F=preload("../scripts/forge.gd")
const A=preload("../scripts/arena.gd")
func _init():
	assert(F.valid(F.DEFAULT))
	assert(F.total(F.DEFAULT)==582)
	assert(not F.valid([[9,0,1,0]]))
	assert(not F.valid(F.DEFAULT+[[0,0,0,0]]))
	for mode in [true,false]:
		for wave in 4:
			var a=A.new(F.DEFAULT,mode,wave)
			for t in 5400:
				a.tick(1.0/60)
				for u in a.troops:
					assert(a.free_cell(u.pos)!=null)
				if a.winner>=0:
					break
			print(mode," ",wave," ",a.winner," ",a.elapsed)
			assert(a.winner>=0)
	var idle=A.new(F.DEFAULT,false)
	idle.elapsed=179.99
	idle.tick(0.02)
	assert(idle.winner==2)
	quit()
