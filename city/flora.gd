extends RefCounted

const D = preload("res://city/detail_art.gd")

static func tree(c: CanvasItem, x: float, y: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(x)*1908
	# Contiguous irregular silhouettes keep foliage organic at a distance.
	for layer in 4:
		var contour := PackedVector2Array()
		var center := Vector2(x-2-layer,y-119-layer*3)
		for point in 40:
			var angle := point*TAU/40
			var radius := rng.randf_range(0.82,1.04)
			contour.append(center+Vector2(cos(angle)*(51-layer*2),sin(angle)*(30-layer))*radius)
		c.draw_colored_polygon(contour,[Color("2b443d"),Color("344d40"),Color("3e5543"),Color("485d47")][layer])
	for cluster in 23:
		var center := Vector2(x+rng.randf_range(-39,40),y+rng.randf_range(-140,-105))
		var points := PackedVector2Array()
		for point in 9:
			var a := point*TAU/9
			points.append(center+Vector2(cos(a)*rng.randf_range(7,13),sin(a)*rng.randf_range(4,9)))
		c.draw_colored_polygon(points,Color("4c6048").lightened(rng.randf_range(-0.05,0.045)))
	var trunk := PackedVector2Array([Vector2(x-3,y),Vector2(x-2,y-67),Vector2(x-7,y-95),Vector2(x-4,y-104),Vector2(x+2,y-73),Vector2(x+4,y)])
	c.draw_colored_polygon(trunk,Color("565644"))
	D.line(c,Vector2(x-1.5,y-3),Vector2(x-1.5,y-79),Color("8d8060"),0.8)
	D.line(c,Vector2(x+1,y-2),Vector2(x+1,y-75),Color("2d4038"),1.2)
	for branch in [Vector2(-20,-106),Vector2(22,-119),Vector2(37,-104)]:
		D.line(c,Vector2(x,y-70),Vector2(x,y)+branch,Color("545b45"),2)
	for leaf in 160:
		var lx := x+rng.randf_range(-44,44)
		var ly := y+rng.randf_range(-144,-99)
		D.line(c,Vector2(lx,ly),Vector2(lx+1.5,ly-0.5),Color("82906a") if leaf%4==0 else Color("324e3d"),0.5)
	for root in [-10,-5,6,11]:
		D.line(c,Vector2(x+root,y),Vector2(x,y-5),Color("746d51"),1)
