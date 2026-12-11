extends RefCounted

const A = preload("res://city/pixel_art.gd")

static func rect(c: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
	c.draw_rect(Rect2(x,y,w,h),color)

static func line(c: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float = 0.5) -> void:
	c.draw_line(a,b,color,width,true)

static func gradient(c: CanvasItem, area: Rect2, top: Color, bottom: Color) -> void:
	var steps := maxi(1,int(area.size.y*2))
	for i in steps:
		rect(c,area.position.x,area.position.y+i*0.5,area.size.x,0.5,top.lerp(bottom,float(i)/steps))

static func glow(c: CanvasItem, center: Vector2, radius: Vector2, color: Color, strength: float) -> void:
	for i in range(12,0,-1):
		var t := float(i)/12
		c.draw_set_transform(center,0,radius*t)
		c.draw_circle(Vector2.ZERO,1,Color(color,strength*(1-t)*0.15))
	c.draw_set_transform(Vector2.ZERO)

static func window(c: CanvasItem, x: float, y: float, w: float, h: float, lit: bool, accent: Color, variant: int) -> void:
	rect(c,x-3,y-3,w+6,h+7,Color("273135"))
	rect(c,x-2.5,y-2.5,w+5,1,Color("858373"))
	rect(c,x-2.5,y-1.5,1,h+2,Color("6d7167"))
	rect(c,x-1,y-1,w+2,h+2,Color("17282e"))
	if lit:
		glow(c,Vector2(x+w/2,y+h/2),Vector2(w*1.5,h),accent,0.13)
		gradient(c,Rect2(x,y,w,h),accent.darkened(0.05),accent.darkened(0.45))
		rect(c,x+1,y+2,w-2,0.5,accent.lightened(0.18))
		# Curtains taper into the room; an irregular dark interior lies behind them.
		c.draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+3.5,y),Vector2(x+2,y+h),Vector2(x,y+h)]),accent.darkened(0.34))
		c.draw_colored_polygon(PackedVector2Array([Vector2(x+w-4,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x+w-2,y+h)]),accent.darkened(0.39))
		rect(c,x+3,y+h-4,w-5,4,Color("555344"))
		if variant%3==0:
			rect(c,x+w*0.5,y+h-7,3,5,Color("3a413b"))
			c.draw_circle(Vector2(x+w*0.5+1.5,y+h-8),1.5,Color("3a413b"))
	else:
		gradient(c,Rect2(x,y,w,h),Color("3f535a"),Color("24383e"))
		line(c,Vector2(x+1,y+h*0.6),Vector2(x+w-1,y+1),Color("617476"))
		rect(c,x+1,y+1,w-2,0.5,Color("71817d"))
		if variant%4==0:
			rect(c,x,y+h*0.48,w,h*0.52,Color("495452"))
	for stripe in 3:
		rect(c,x+w/2-0.75+stripe*0.5,y,0.5,h,[Color("232f32"),Color("768074"),Color("34484a")][stripe])
	line(c,Vector2(x,y+h/2),Vector2(x+w,y+h/2),Color("334143"),1)
	rect(c,x-4,y+h+1,w+8,1.5,Color("9d9780"))
	rect(c,x-4,y+h+2.5,w+8,1,Color("424d49"))
	rect(c,x-1,y+h+4,w+3,1,Color(0.07,0.13,0.15,0.4))

static func building(c: CanvasItem, b: Dictionary, accent: Color, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x: float = b.x
	var w: float = b.w
	var y: float = 292-b.h
	var wall: Color = [Color("65534e"),Color("4c5a59"),Color("645b4d")][int(b.tone)%3]
	var industrial: bool = b.kind in ["industrial","garage"]
	rect(c,x-4,y-5,w+8,b.h+9,Color("172b32"))
	gradient(c,Rect2(x,y,w,b.h),wall.lightened(0.06),wall.darkened(0.18))
	# Each brick gets its own hue and worn, finer-than-a-pixel mortar edge.
	var row_index := 0
	for row in range(int(y*2)+18,582,11 if not industrial else 18):
		var ry := row*0.5
		var brick_w := 13 if not industrial else 24
		for column in range(int(x)+2,int(x+w)-2,brick_w):
			var bx: float = column+(brick_w/2.0 if row_index%2 else 0)
			var bw := minf(brick_w-0.8,x+w-2-bx)
			if bw<1:
				continue
			var tone := wall.lightened(rng.randf_range(-0.105,0.06))
			rect(c,bx,ry,bw,4.6 if not industrial else 8.2,Color(tone,0.75))
			line(c,Vector2(bx+0.5,ry),Vector2(bx+bw,ry),Color(wall.lightened(0.22),0.35))
			line(c,Vector2(bx+bw,ry+0.5),Vector2(bx+bw,ry+4.5),Color(wall.darkened(0.4),0.5))
			if rng.randf()<0.1:
				rect(c,bx+1,ry+2,bw*0.4,0.5,wall.lightened(0.17))
		row_index += 1
	for grain in int(w*b.h/50):
		var px := rng.randf_range(x+1,x+w-2)
		var py := rng.randf_range(y+9,291)
		rect(c,px,py,rng.randf_range(0.5,2.5),0.5,Color(wall.lightened(rng.randf_range(-0.3,0.2)),0.55))
	# Broad damp stains and accumulated soot under every architectural ledge.
	for stain in 13:
		var sx := rng.randf_range(x+4,x+w-8)
		gradient(c,Rect2(sx,y+9,rng.randf_range(1,5),rng.randf_range(18,b.h*0.75)),Color(0.09,0.15,0.16,0.2),Color(0.09,0.15,0.16,0))
	gradient(c,Rect2(x,279,w,13),Color(0.05,0.13,0.13,0),Color(0.05,0.13,0.13,0.35))
	for corner in 7:
		rect(c,x+w-7+corner,y,1,b.h,Color(wall.darkened(0.18+corner*0.025),0.55))
	# Projecting cornices, roof fascia and small roof plant.
	rect(c,x-6,y-8,w+12,3,Color("919080"))
	rect(c,x-5,y-5,w+10,1,Color("485b5b"))
	rect(c,x-2,y-3,w+4,4,Color("263b40"))
	line(c,Vector2(x-5,y-8.5),Vector2(x+w+6,y-8.5),Color("acaa92"))
	for dentil in range(int(x)+5,int(x+w)-5,9):
		rect(c,dentil,y-3,3,4,wall.lightened(0.17))
	var roof_x := x+16
	gradient(c,Rect2(roof_x,y-24,23,15),Color("788076"),Color("414e50"))
	for vent in 5:
		line(c,Vector2(roof_x+3,y-21+vent*2),Vector2(roof_x+19,y-21+vent*2),Color("34484c"))
	rect(c,roof_x-2,y-25,27,1,Color("a0a18d"))
	line(c,Vector2(x+w-19,y-8),Vector2(x+w-19,y-38),Color("758780"),0.8)
	line(c,Vector2(x+w-32,y-29),Vector2(x+w-5,y-29),Color("788b84"),0.5)
	# Windows are recessed lit interiors with mullions, curtains and sills.
	var wy := y+23
	var window_index := 0
	while wy<208:
		for wx in range(int(x)+15,int(x+w)-18,40 if b.kind!="tenement" else 34):
			window(c,wx,wy,13 if industrial else 15,18 if not industrial else 13,rng.randf()>0.59,accent,window_index)
			window_index += 1
		wy += 35
	# A projecting shop fascia casts a long shadow rather than a flat black box.
	gradient(c,Rect2(x+4,215,w-8,29),Color("242f35"),Color("182b32"))
	rect(c,x+5,217,w-10,1,Color("8d8772"))
	rect(c,x+6,218,w-12,2,Color("394c4d"))
	line(c,Vector2(x+7,240),Vector2(x+w-7,240),Color(accent,0.6),0.5)
	A.centered(c,b.sign,x+w/2,227,accent)
	rect(c,x+3,241,w-6,3,Color(0.04,0.1,0.12,0.5))
	gradient(c,Rect2(x+4,244,w-8,48),wall.darkened(0.2),wall.darkened(0.4))
	var door_x := x+w-29
	if b.kind in ["shop","laundry","arcade"]:
		var glass: Color = Color("253e45") if b.kind!="arcade" else Color("393449")
		rect(c,x+9,248,w-48,37,Color("162b32"))
		gradient(c,Rect2(x+11,250,w-52,32),glass.lightened(0.05),glass.darkened(0.18))
		rect(c,x+12,251,w-54,1,Color(accent,0.6))
		if b.kind=="laundry":
			for wx in range(int(x)+17,int(x+w)-55,27):
				gradient(c,Rect2(wx,261,21,21),Color("abb0a1"),Color("6d7b77"))
				rect(c,wx+1,262,19,2,Color("d3c9ae"))
				c.draw_circle(Vector2(wx+10.5,273),6.5,Color("374d53"))
				c.draw_arc(Vector2(wx+10.5,273),6.5,0,TAU,24,Color("c0c0a8"),0.75,true)
				c.draw_arc(Vector2(wx+10.5,273),4.5,-2.8,-0.8,16,Color("66868c"),1,true)
				rect(c,wx+14,264,2,1,accent)
		elif b.kind=="arcade":
			for wx in range(int(x)+16,int(x+w)-60,26):
				c.draw_colored_polygon(PackedVector2Array([Vector2(wx,281),Vector2(wx+1,262),Vector2(wx+13,260),Vector2(wx+15,281)]),Color("1c2d39"))
				glow(c,Vector2(wx+8,267),Vector2(11,12),accent,0.2)
				gradient(c,Rect2(wx+3,264,9,7),accent.darkened(0.08),Color("2e3e48"))
				rect(c,wx+1,274,14,2,Color("86707d"))
		else:
			for shelf in [264,276]:
				rect(c,x+13,shelf,w-56,1,Color("756f59"))
				for bottle in range(int(x)+17,int(x+w)-47,11):
					rect(c,bottle,shelf-6,3,6,Color(accent.darkened(rng.randf_range(0.15,0.5)),0.8))
					rect(c,bottle+0.5,shelf-8,2,2,Color("7b8975"))
		for wx in range(int(x)+26,int(x+w)-47,29):
			rect(c,wx,250,1,33,Color("929c8c"))
			line(c,Vector2(wx+1,251),Vector2(wx+1,282),Color("253b41"))
		line(c,Vector2(x+13,278),Vector2(x+w-44,257),Color(0.6,0.72,0.72,0.3),1)
		line(c,Vector2(x+13,273),Vector2(x+w-44,252),Color(0.6,0.72,0.72,0.11),2)
		for awning in range(int(x)+3,int(x+w)-3,10):
			gradient(c,Rect2(awning,240,9,7),accent.darkened(0.2),accent.darkened(0.5))
			line(c,Vector2(awning,247),Vector2(awning+8,247),Color("9d9b7d"))
	elif b.kind in ["terminal","garage"]:
		var margin := 29 if b.kind=="terminal" else 14
		rect(c,x+margin-2,245,w-margin*2+4,47,Color("162b33"))
		for shutter in range(247,290,3):
			gradient(c,Rect2(x+margin,shutter,w-margin*2,3),Color("7b8072"),Color("3a5051"))
		if b.kind=="terminal":
			A.centered(c,"DEPARTURES",x+w/2,260,Color("c9bd96"))
			rect(c,x+w/2-5,279,10,10,Color("a88f60"))
			c.draw_arc(Vector2(x+w/2,280),3.5,PI,TAU,10,Color("c3bb91"),1,true)
		door_x = x+4
	else:
		gradient(c,Rect2(x+13,251,w-56,29),Color("334a4d"),Color("263a3d"))
		for bar in range(int(x)+16,int(x+w)-44,7):
			line(c,Vector2(bar,252),Vector2(bar,279),Color("7e8577"),0.75)
			line(c,Vector2(bar+1,252),Vector2(bar+1,279),Color("253a40"),0.5)
	rect(c,door_x-2,247,23,45,Color("1c2e32"))
	gradient(c,Rect2(door_x,250,19,42),Color("52605a"),Color("344847"))
	gradient(c,Rect2(door_x+2,253,15,17),Color("496268"),Color("293d43"))
	line(c,Vector2(door_x+3,254),Vector2(door_x+15,254),Color("7d928a"))
	rect(c,door_x+13.5,276,2.5,1,Color("d2b57d"))
	rect(c,door_x+2,275,8,12,Color("3c514d"))
	# Worn layered posters, cable conduits, cracks, and damp foundations.
	for i in maxi(1,int(w/80)):
		var px := x+8+i*51
		rect(c,px-0.5,271,9,14,Color("333f3b"))
		rect(c,px,271,8,13,Color("b8ab87"))
		rect(c,px+0.5,272,7,1,Color("7d6f59"))
		for row in 4:
			rect(c,px+1,275+row*1.5,6-(row%2),0.5,Color("6a7060"))
		rect(c,px+5,282,3,3,wall)
	line(c,Vector2(x+w-7,y+4),Vector2(x+w-7,291),Color("293d42"),2)
	line(c,Vector2(x+w-7.5,y+4),Vector2(x+w-7.5,291),Color("899184"),0.5)
	for i in 6:
		rect(c,x+w-9,y+19+i*31,4,1,Color("65776b"))
	rect(c,x-2,291,w+4,1,Color("a09b81"))
	rect(c,x-2,292,w+4,3,Color("263b3e"))
	rect(c,x+1,295,w-2,0.5,Color("7d8575"))

static func prop(c: CanvasItem, d: Dictionary, accent: Color, time: float) -> void:
	if d.kind=="tree":
		# Load lazily because the vegetation helper shares this module's primitives.
		load("res://city/flora.gd").tree(c,float(d.x),float(d.y))
		return
	A.prop(c,d,accent,time)
	var x: float = d.x
	var y: float = d.y
	match d.kind:
		"dumpster":
			gradient(c,Rect2(x-22,y-25,44,21),Color("526c5c"),Color("283e3b"))
			line(c,Vector2(x-24,y-28),Vector2(x+23,y-28),Color("a3a18a"),0.75)
			for rust in 11:
				rect(c,x-18+(rust*13)%37,y-23+(rust*7)%16,1+rust%3,0.5,Color("a07454"))
			for rib in [-12,0,12]:
				line(c,Vector2(x+rib,y-22),Vector2(x+rib,y-7),Color("70816b"))
			rect(c,x-8,y-22,14,8,Color("b0aa86"))
			A.text(c,"RWT",Vector2(x-7,y-21),Color("485c52"))
		"crate":
			for board in 4:
				gradient(c,Rect2(x-11,y-24+board*5.5,22,4.5),Color("a68b64"),Color("76674e"))
			line(c,Vector2(x-10,y-24),Vector2(x+10,y-3),Color("c7aa7b"),1.5)
			for nail in [Vector2(-10,-22),Vector2(10,-5),Vector2(-10,-6),Vector2(10,-23)]:
				rect(c,x+nail.x,y+nail.y,0.75,0.75,Color("2c4142"))
		"bench":
			for slat_y in [-21,-14,-8]:
				gradient(c,Rect2(x-22,y+slat_y,44,3),Color("ae9169"),Color("73664d"))
				for chip in 7:
					rect(c,x-20+chip*6,y+slat_y+0.5,3,0.5,Color("b6a27d"))
		"barrel":
			for sx in 16:
				rect(c,x-7+sx,y-24,1,22,Color("7c7b5d").darkened(absf(sx-7.0)/20))
			c.draw_arc(Vector2(x+0.5,y-25),7.5,0,TAU,24,Color("acaa8a"),0.7,true)
			for rib_y in [-21,-8]:
				line(c,Vector2(x-8,y+rib_y),Vector2(x+8,y+rib_y),Color("273e40"),1.5)
		"car", "bus":
			var width := 84 if d.kind=="car" else 122
			var height := 16 if d.kind=="car" else 21
			var paint: Color = Color("88634e") if d.variant==0 else Color("4c6263")
			gradient(c,Rect2(x-width/2.0+1,y-height-5,width-2,height-3),paint.lightened(0.14),paint.darkened(0.25))
			line(c,Vector2(x-width/2.0+2,y-height-5),Vector2(x+width/2.0-2,y-height-5),paint.lightened(0.35),0.75)
			for wheel_x in [x-(25 if d.kind=="car" else 38),x+(25 if d.kind=="car" else 38)]:
				c.draw_circle(Vector2(wheel_x,y-7),8.5,Color("1a2b31"))
				c.draw_arc(Vector2(wheel_x,y-7),7.25,0,TAU,24,Color("4a5856"),1,true)
				c.draw_circle(Vector2(wheel_x,y-7),4.5,Color("83897b"))
				c.draw_circle(Vector2(wheel_x,y-7),2,Color("3e5153"))
				for bolt in 4:
					var p := Vector2(wheel_x,y-7)+Vector2.from_angle(bolt*PI/2)*3
					rect(c,p.x,p.y,0.5,0.5,Color("b9bda6"))
			if d.kind=="car":
				line(c,Vector2(x-20,y-32),Vector2(x-4,y-32),Color("8a9e98"),0.5)
				line(c,Vector2(x-20,y-23),Vector2(x-7,y-32),Color("526d73"),1)
				line(c,Vector2(x+4,y-23),Vector2(x+16,y-32),Color("526d73"),1)
				line(c,Vector2(x,y-21),Vector2(x,y-8),paint.darkened(0.4),0.5)
				rect(c,x+4,y-19,4,1,Color("c0b89a"))
		"hydrant":
			for bevel in 8:
				rect(c,x-4+bevel,y-18,1,16,Color("b76a51").darkened(absf(2-bevel)/14))
			line(c,Vector2(x-3,y-21),Vector2(x+2,y-21),Color("d49d71"),0.75)
			c.draw_circle(Vector2(x,y-11),2.3,Color("9d5d48"))
			c.draw_circle(Vector2(x-0.5,y-11.5),1,Color("d5a176"))
		"pole":
			line(c,Vector2(x-1,y-190),Vector2(x-1,y-7),Color("939484"))
			line(c,Vector2(x+2,y-186),Vector2(x+2,y-7),Color("263e43"))
		"park_gate":
			for side in [-1,1]:
				var pillar_x: float = x+side*53
				gradient(c,Rect2(pillar_x-8,y-105,16,104),Color("96927b"),Color("596c60"))
				for joint in range(int(y)-97,int(y),13):
					line(c,Vector2(pillar_x-7,joint),Vector2(pillar_x+7,joint),Color("526359"))
				line(c,Vector2(pillar_x-6,y-104),Vector2(pillar_x-6,y),Color("b4ad8c"))
			for bar in range(int(x)-38,int(x)+43,9):
				line(c,Vector2(bar+0.5,y-82),Vector2(bar+0.5,y-1),Color("a1ab90"),0.5)
		"fire_escape":
			for level in 3:
				var fy := y-level*47
				for step in 9:
					line(c,Vector2(x+18-step*3.5,fy+step*4.7),Vector2(x+28-step*3.5,fy+step*4.7),Color("a0ab98"),0.5)
		"trash":
			for fold in 8:
				var fx := x-14+fold*4
				line(c,Vector2(fx,y-8-fold%3*2),Vector2(fx+2,y-2),Color("66796c"),0.5)
		"pipe":
			line(c,Vector2(x-2,y-164),Vector2(x-2,y-20),Color("afb096"),0.5)
			for bolt_y in range(int(y)-157,int(y)-20,35):
				c.draw_circle(Vector2(x-5,bolt_y+1),0.75,Color("c2b590"))
