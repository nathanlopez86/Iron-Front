extends Control
const FACE=preload("art/sans.ttf")
const C=preload("valley_life.gd")
var g
func project(p):
	return Vector2(393,256)+p*4.55

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("192826"))
	for i in 13:
		draw_line(Vector2(i*55,0),Vector2(i*55,size.y),Color("303a33"))
		draw_line(Vector2(0,i*50),Vector2(size.x,i*50),Color("303a33"))
	for i in 23:
		var x=564+17*sin(i*.48)
		draw_line(Vector2(x,i*25),Vector2(564+17*sin((i+1)*.48),i*25+25),Color("34585c"),61,true)
	draw_string(FACE,Vector2(27,39),"N   ↑",0,-1,20,Color("e9ce99"))
	draw_string(FACE,Vector2(610,257),"River",0,-1,19,Color("88c3be"))
	draw_line(project(Vector2(0,69)),project(Vector2(0,-35)),Color("65563e"),16)
	draw_line(project(Vector2(-37,-10)),project(Vector2(28,0)),Color("65563e"),9)
	for v in g.w.patches.values():
		if v.node.visible: draw_circle(project(v.p),4,[Color("caa976"),Color("95c5e2"),Color("e5864e")][C.RAW.find(v.id)])
	for i in C.SITES.size():
		var k=C.SITES.keys()[i]
		var p=project(C.SITES[k])
		if k in ["carpenter","leather","plot","bench"]: p.x-=13.
		if k=="bench": p+=Vector2(-29,-5)
		if k=="hearth": p+=Vector2(-48,-14)
		if k=="hall" and not g.m.s.estate: continue
		if k=="post": p+=Vector2(16,0)
		if k=="worker": p.x-=12.
		var col=Color("ffd081") if k==g.pin else Color("eee1bb")
		draw_circle(p,14,col)
		draw_string(FACE,p+Vector2(-8,6),"%02d"%(i+1),0,24,16,Color("101811"))
	var pos=project(g.w.location).clamp(Vector2(13,13),size-Vector2(13,13))
	var dir=Vector2.UP.rotated(-g.w.yaw)
	draw_circle(pos,9,Color("14211d"))
	draw_colored_polygon(PackedVector2Array([pos+dir*15,pos+dir.rotated(2.45)*10,pos+dir.rotated(-2.45)*10]),Color("61ffcd"))
