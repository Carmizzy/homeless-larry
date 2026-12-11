extends RefCounted

const D = preload("res://city/detail_art.gd")

static func pigeon(c: CanvasItem, prop: Dictionary, time: float) -> void:
	var cycle := fposmod(time*0.15+prop.x*0.017,1)
	var strolling := cycle>0.12 and cycle<0.48
	var step := sin(time*10+prop.x) if strolling else 0.0
	var px: float = prop.x+sin(cycle*TAU)*3
	var py: float = prop.y-absf(step)*0.45
	var peck := sin(clampf((cycle-0.56)/0.18,0,1)*PI)*3
	var body := PackedVector2Array([Vector2(px-5,py-3),Vector2(px-3,py-7),Vector2(px+1,py-7.5),Vector2(px+4,py-4),Vector2(px+3,py-1.5),Vector2(px-3,py-1.5)])
	c.draw_colored_polygon(body,Color("647b78"))
	D.line(c,Vector2(px-3,py-5),Vector2(px+1,py-6),Color("8b9a89"),1)
	D.line(c,Vector2(px-4,py-3),Vector2(px,py-3),Color("3a5a60"),1)
	c.draw_circle(Vector2(px+3+peck*0.3,py-8+peck),2,Color("8b9b8b"))
	D.rect(c,px+4+peck*0.3,py-9+peck,0.5,0.5,Color("162d33"))
	D.line(c,Vector2(px+5,py-7.5+peck),Vector2(px+7,py-7+peck),Color("bea178"),0.65)
	D.line(c,Vector2(px-1,py-2),Vector2(px-1+step,prop.y),Color("bb997e"))
	D.line(c,Vector2(px+2,py-2),Vector2(px+2-step,prop.y),Color("bb997e"))
	if cycle>0.94:
		var flap := sin((cycle-0.94)/0.06*TAU)*4
		var wing := PackedVector2Array([Vector2(px-1,py-5),Vector2(px-8,py-8-flap),Vector2(px-5,py-2),Vector2(px+1,py-2)])
		c.draw_colored_polygon(wing,Color("778d85"))

static func laundry(c: CanvasItem, prop: Dictionary, time: float) -> void:
	var x: float = prop.x
	var y: float = prop.y
	for segment in 15:
		var sx := x-60+segment*9
		var sag_a := sin(segment/15.0*PI)*3
		var sag_b := sin((segment+1)/15.0*PI)*3
		D.line(c,Vector2(sx,y-6+sag_a),Vector2(sx+9,y-6+sag_b),Color("263e42"),0.6)
	for i in 6:
		var lx := x-47+i*19
		var length := 14+i%3*3
		var sway := sin(time*1.35+i*0.8)*1.7
		var base_y := y-5+sin((i+1)/7.0*PI)*3
		var points := PackedVector2Array([Vector2(lx,base_y),Vector2(lx+11,base_y),Vector2(lx+10+sway,base_y+length),Vector2(lx-1+sway,base_y+length-0.5)])
		var cloth: Color = [Color("a4997c"),Color("657b79"),Color("9d786e")][i%3]
		c.draw_colored_polygon(points,cloth)
		for fold in 3:
			D.line(c,Vector2(lx+2+fold*3,base_y+1),Vector2(lx+1+fold*3+sway,base_y+length-1),cloth.darkened(0.16),0.7)
		D.line(c,Vector2(lx+sway,base_y+length-1),Vector2(lx+9+sway,base_y+length-1),cloth.lightened(0.14),0.5)
		D.rect(c,lx+1,base_y-1,1,2,Color("b4a681"))
		D.rect(c,lx+9,base_y-1,1,2,Color("b4a681"))
