extends RefCounted

const INK := Color("172129")
const DARK := Color("202a30")
const PAPER := Color("d2c6a5")
const GOLD := Color("d0a16c")
const GLYPHS := {
	"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],"C":[14,17,16,16,16,17,14],
	"D":[30,17,17,17,17,17,30],"E":[31,16,16,30,16,16,31],"F":[31,16,16,30,16,16,16],
	"G":[14,17,16,23,17,17,15],"H":[17,17,17,31,17,17,17],"I":[14,4,4,4,4,4,14],
	"J":[7,2,2,2,18,18,12],"K":[17,18,20,24,20,18,17],"L":[16,16,16,16,16,16,31],
	"M":[17,27,21,21,17,17,17],"N":[17,25,25,21,19,19,17],"O":[14,17,17,17,17,17,14],
	"P":[30,17,17,30,16,16,16],"Q":[14,17,17,17,21,18,13],"R":[30,17,17,30,20,18,17],
	"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],"U":[17,17,17,17,17,17,14],
	"V":[17,17,17,17,17,10,4],"W":[17,17,17,21,21,21,10],"X":[17,17,10,4,10,17,17],
	"Y":[17,17,10,4,4,4,4],"Z":[31,1,2,4,8,16,31],
	"0":[14,17,19,21,25,17,14],"1":[4,12,4,4,4,4,14],"2":[14,17,1,2,4,8,31],
	"3":[30,1,1,14,1,1,30],"4":[2,6,10,18,31,2,2],"5":[31,16,16,30,1,1,30],
	"6":[14,16,16,30,17,17,14],"7":[31,1,2,4,8,8,8],"8":[14,17,17,14,17,17,14],
	"9":[14,17,17,15,1,1,14],".":[0,0,0,0,0,12,12],
	",": [0,0,0,0,0,4,8],":":[0,4,4,0,4,4,0],
	"!": [4,4,4,4,4,0,4],"?": [14,17,1,2,4,0,4],"-": [0,0,0,31,0,0,0],
	"/": [1,1,2,4,8,16,16],"'": [4,4,8,0,0,0,0],"$": [4,15,20,14,5,30,4],
	"+": [0,4,4,31,4,4,0],"(": [2,4,8,8,8,4,2],")": [8,4,2,2,2,4,8],
	">": [16,8,4,2,4,8,16],"<": [1,2,4,8,4,2,1],"=": [0,0,31,0,31,0,0],
}

static func box(c: CanvasItem, x: float, y: float, w: float, h: float, color: Color) -> void:
	if w > 0 and h > 0:
		c.draw_rect(Rect2(floorf(x), floorf(y), ceilf(w), ceilf(h)), color)

static func line(c: CanvasItem, x1: float, y1: float, x2: float, y2: float, color: Color, width: float = 1) -> void:
	c.draw_line(Vector2(roundf(x1), roundf(y1)), Vector2(roundf(x2), roundf(y2)), color, width, false)

static func text(c: CanvasItem, value: String, pos: Vector2, color: Color = PAPER, scale: int = 1, shadow: bool = false) -> void:
	if shadow:
		text(c, value, pos + Vector2(scale, scale), Color("111b22"), scale, false)
	var cursor := pos
	for ch in value.to_upper():
		if ch == "\n":
			cursor.x = pos.x
			cursor.y += 10 * scale
			continue
		if GLYPHS.has(ch):
			var glyph: Array = GLYPHS[ch]
			for row in 7:
				for col in 5:
					if int(glyph[row]) & (1 << (4 - col)):
						box(c, cursor.x + col * scale, cursor.y + row * scale, scale, scale, color)
		cursor.x += 6 * scale

static func centered(c: CanvasItem, value: String, x: float, y: float, color: Color = PAPER, scale: int = 1) -> void:
	text(c, value, Vector2(roundf(x - value.length() * 3 * scale), y), color, scale)

static func window(c: CanvasItem, x: int, y: int, w: int, h: int, lit: bool, accent: Color) -> void:
	box(c,x-2,y-2,w+4,h+5,INK)
	box(c,x,y,w,h,Color("313b40"))
	if lit:
		box(c,x+1,y+1,w-2,h-2,accent.darkened(0.22))
		box(c,x+1,y+1,w-2,3,accent.lightened(0.04))
		box(c,x+3,y+4,2,h-5,accent.darkened(0.4))
		box(c,x+w-4,y+3,3,h-3,accent.darkened(0.45))
	else:
		box(c,x+2,y+2,w-4,2,Color("4b5555"))
	line(c,x+w/2.0,y,x+w/2.0,y+h,INK)
	line(c,x,y+h/2.0,x+w,y+h/2.0,INK)
	box(c,x-3,y+h,w+6,2,Color("6a6861"))

static func building(c: CanvasItem, data: Dictionary, accent: Color, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var x: int = data.x
	var w: int = data.w
	var h: int = data.h
	var y := 292 - h
	var tones := [Color("65534e"),Color("4c5a59"),Color("645b4d")]
	var wall: Color = tones[int(data.tone) % 3]
	box(c,x-3,y-5,w+6,h+7,INK)
	box(c,x,y,w,h,wall)
	box(c,x+3,y+4,w-6,5,wall.lightened(0.13))
	box(c,x+w-9,y+8,9,h-8,wall.darkened(0.25))
	var industrial: bool = data.kind in ["industrial","garage"]
	for row in range(y+12,289,7 if not industrial else 12):
		line(c,x+2,row,x+w-3,row,wall.darkened(0.14))
		for column in range(x + (8 if row % 2 else 0),x+w,17 if not industrial else 30):
			line(c,column,row,column,row+6,wall.darkened(0.16))
	for i in int(w * h / 150.0):
		var sx := rng.randi_range(x+2,x+w-4)
		var sy := rng.randi_range(y+12,289)
		box(c,sx,sy,rng.randi_range(1,5),1,wall.lightened(rng.randf_range(-0.18,0.12)))
	for stain in 7:
		box(c,x+rng.randi_range(5,w-10),y+10,rng.randi_range(1,3),rng.randi_range(12,h-25),Color(wall.darkened(0.3),0.25))
	var top := y+23
	var stride := 40 if data.kind != "tenement" else 34
	while top < 208:
		for wx in range(x+15,x+w-18,stride):
			window(c,wx,top,13 if industrial else 15,18 if not industrial else 13,rng.randf()>0.59,accent)
		top += 35
	box(c,x-5,y-8,w+10,4,Color("696c64"))
	box(c,x-2,y-4,w+4,3,Color("303d42"))
	box(c,x+14,y-24,21,16,Color("41484a"))
	box(c,x+12,y-26,25,3,Color("69706a"))
	line(c,x+w-20,y-8,x+w-20,y-38,Color("48575b"))
	line(c,x+w-33,y-29,x+w-6,y-29,Color("48575b"))
	box(c,x+7,219,w-14,22,INK)
	box(c,x+8,220,w-16,1,accent.darkened(0.15))
	centered(c,data.sign,x+w/2.0,227,accent)
	box(c,x+5,244,w-10,48,wall.darkened(0.31))
	var door_x := x+w-29
	if data.kind in ["shop","laundry","arcade"]:
		var glass := Color("233d44") if data.kind != "arcade" else Color("343245")
		box(c,x+9,248,w-48,36,INK)
		box(c,x+11,250,w-52,31,glass)
		box(c,x+12,251,w-54,3,accent.darkened(0.16))
		for wx in range(x+26,x+w-47,29):
			box(c,wx,253,2,29,Color("627071"))
		line(c,x+13,279,x+w-44,260,Color("566569"))
		if data.kind == "laundry":
			for wx in range(x+17,x+w-55,27):
				box(c,wx,261,21,20,Color("95978a"))
				box(c,wx+2,263,17,2,Color("c0b99e"))
				box(c,wx+5,267,11,10,INK)
				box(c,wx+7,269,7,6,Color("536e74"))
		elif data.kind == "arcade":
			for wx in range(x+16,x+w-60,26):
				box(c,wx,260,15,22,Color("111c29"))
				box(c,wx+2,263,11,8,Color("846e91") if wx%3 else Color("496764"))
				box(c,wx+1,273,14,3,Color("6d575c"))
		else:
			for wx in range(x+17,x+w-55,17):
				box(c,wx,267,6,10,accent.darkened(0.3))
		for awning in range(x+3,x+w-3,10):
			box(c,awning,240,9,7,accent.darkened(0.4) if awning%20 else Color("445759"))
	elif data.kind == "terminal":
		box(c,x+27,246,w-54,45,INK)
		for shutter in range(247,289,4):
			box(c,x+29,shutter,w-58,2,Color("636c68"))
		box(c,x+29,247,w-58,3,Color("7c8071"))
		centered(c,"DEPARTURES",x+w/2.0,260,Color("c0b68f"))
		box(c,x+w/2.0-5,280,10,9,Color("a38553"))
		box(c,x+w/2.0-3,277,6,4,INK)
		door_x = x+4
	elif data.kind == "garage":
		box(c,x+12,247,w-26,44,INK)
		for shutter in range(249,289,5):
			box(c,x+14,shutter,w-30,3,Color("716c60"))
		door_x = x+4
	else:
		box(c,x+13,252,w-57,28,Color("303a3c"))
		for bar in range(x+16,x+w-44,7):
			line(c,bar,252,bar,279,Color("626963"))
	box(c,door_x-2,248,23,44,INK)
	box(c,door_x,250,19,41,Color("3f4a48"))
	box(c,door_x+2,253,15,17,Color("24363b"))
	box(c,door_x+14,277,2,2,GOLD)
	box(c,x-2,291,w+4,3,Color("212d32"))
	box(c,x+2,294,w-4,2,Color("61625b"))
	for poster in range(0,maxi(1,int(w/80.0))):
		var px := x+8+poster*51
		box(c,px,272,8,13,Color("9a967e"))
		box(c,px+1,275,6,1,Color("6b5c50"))
		box(c,px+1,279,4,3,Color("5c6056"))

static func prop(c: CanvasItem, d: Dictionary, accent: Color, time: float) -> void:
	var x: int = d.x
	var y: int = d.y
	var v: int = d.variant
	match d.kind:
		"pole":
			box(c,x-2,y-196,5,196,INK)
			box(c,x-1,y-191,2,185,Color("64665b"))
			line(c,x,y-194,x+25,y-201,Color("6c7064"),2)
			box(c,x+21,y-203,20,4,Color("35464a"))
			box(c,x+23,y-199,16,2,Color("e0b57a"))
			c.draw_colored_polygon(PackedVector2Array([Vector2(x+23,y-197),Vector2(x-8,y),Vector2(x+79,y),Vector2(x+39,y-197)]),Color(0.9,0.68,0.36,0.032))
			box(c,x-5,y-76,11,16,Color("a1a08a"))
			text(c,"P",Vector2(x-2,y-72),Color("38494d"))
			box(c,x-5,y-5,10,5,INK)
		"hydrant":
			box(c,x-7,y-3,15,3,INK)
			box(c,x-5,y-19,10,17,Color("964e42"))
			box(c,x-3,y-22,6,4,Color("c17b60"))
			box(c,x-8,y-14,16,5,Color("ad6651"))
			box(c,x-4,y-18,2,12,Color("d18865"))
			box(c,x+3,y-7,2,4,Color("513c38"))
		"trash":
			for i in 4+v:
				var tx := x+i*6-12
				box(c,tx,y-8-(i%3)*3,9,8+(i%3)*3,Color("28363a"))
				box(c,tx+2,y-11-(i%3)*3,4,3,Color("324348"))
				line(c,tx+2,y-7,tx+6,y-4,Color("49514d"))
			box(c,x+22,y-3,7,2,Color("a59879"))
			box(c,x-21,y-3,5,2,Color("8c806c"))
		"bench":
			box(c,x-23,y-21,46,5,Color("88705a"))
			box(c,x-23,y-14,46,4,Color("745f4c"))
			box(c,x-24,y-8,48,3,Color("aa8661"))
			box(c,x-19,y-6,3,6,INK)
			box(c,x+16,y-6,3,6,INK)
			box(c,x-20,y-22,2,18,Color("354247"))
			box(c,x+18,y-22,2,18,Color("354247"))
		"dumpster":
			box(c,x-23,y-26,46,23,Color("354c47"))
			box(c,x-25,y-29,50,5,Color("576351"))
			box(c,x-21,y-23,42,2,Color("6e7459"))
			box(c,x-15,y-20,9,10,Color("6e6853"))
			box(c,x+8,y-19,8,4,Color("293a38"))
			box(c,x-19,y-3,6,3,INK)
			box(c,x+14,y-3,6,3,INK)
			line(c,x-20,y-6,x+17,y-7,Color("744f3e"))
		"newspaper":
			box(c,x-9,y-30,18,28,Color("7c5050"))
			box(c,x-7,y-28,14,6,Color("c0ad87"))
			box(c,x-6,y-19,12,12,Color("28373a"))
			box(c,x-4,y-17,8,6,Color("b3aa8e"))
			box(c,x-8,y-2,3,2,INK)
			box(c,x+6,y-2,3,2,INK)
		"crate":
			box(c,x-14,y-27,28,27,INK)
			box(c,x-12,y-25,24,23,Color("7f6950"))
			for slat in range(y-23,y-3,6):
				box(c,x-11,slat,22,1,Color("4d493b"))
			line(c,x-10,y-24,x+10,y-3,Color("ad885b"),2)
		"barrel":
			box(c,x-8,y-26,17,25,Color("6f6350") if v==0 else Color("576354"))
			box(c,x-7,y-25,3,23,Color("8b795a"))
			box(c,x-9,y-23,19,3,INK)
			box(c,x-9,y-8,19,3,INK)
			box(c,x-7,y-27,15,2,Color("aaa082"))
		"puddle":
			box(c,x-29,y-2,58,4,Color("3b5158"))
			box(c,x-37,y,73,2,Color("2c424b"))
			box(c,x-22,y-1,32,1,Color(accent,0.38))
			box(c,x+7,y+2,13,1,Color(accent,0.22))
			var ripple := int(time*9+x)%28
			line(c,x-9-ripple/2.0,y,x-4+ripple/2.0,y,Color("60777a"))
		"bicycle":
			for wheel_x in [x-13,x+14]:
				c.draw_circle(Vector2(wheel_x,y-8),8,INK)
				c.draw_arc(Vector2(wheel_x,y-8),6,0,TAU,12,Color("7a8175"),1,false)
			line(c,x-13,y-8,x-3,y-22,Color("a77e5b"))
			line(c,x-3,y-22,x+5,y-8,Color("a77e5b"))
			line(c,x+5,y-8,x-13,y-8,Color("a77e5b"))
			line(c,x+14,y-8,x+7,y-26,Color("889185"))
			line(c,x+3,y-26,x+12,y-26,Color("889185"))
			box(c,x-7,y-25,9,2,INK)
		"cart":
			box(c,x-17,y-29,31,18,Color("6b7f7a"))
			box(c,x-15,y-27,27,14,Color("334b4b"))
			for cx in range(x-13,x+13,5):
				line(c,cx,y-27,cx,y-13,Color("87928a"))
			line(c,x-15,y-21,x+12,y-21,Color("87928a"))
			line(c,x+16,y-33,x+12,y-5,Color("a0a393"),2)
			line(c,x+16,y-33,x+23,y-33,Color("b28463"),2)
			box(c,x-12,y-7,26,2,Color("87928a"))
			box(c,x-12,y-4,5,4,INK)
			box(c,x+8,y-4,5,4,INK)
		"car":
			var paint := Color("88634e") if v==0 else Color("4c6263")
			box(c,x-42,y-22,84,17,paint)
			box(c,x-25,y-36,47,16,paint)
			box(c,x-21,y-34,18,12,Color("22373d"))
			box(c,x+1,y-34,17,12,Color("33484b"))
			box(c,x-38,y-21,75,2,paint.lightened(0.21))
			box(c,x-42,y-9,84,3,Color("454f4b"))
			for wheel_x in [x-25,x+25]:
				c.draw_circle(Vector2(wheel_x,y-7),9,INK)
				c.draw_circle(Vector2(wheel_x,y-7),4,Color("656b63"))
			box(c,x-42,y-19,5,5,Color("d4bf8b"))
			box(c,x+38,y-19,4,4,Color("9b5149"))
			box(c,x+10,y-18,10,3,Color("8d684d"))
			box(c,x-10,y-12,6,3,Color("3e4947"))
		"bus":
			box(c,x-61,y-65,122,53,Color("837b61"))
			box(c,x-57,y-61,114,22,Color("263c43"))
			for wx in range(x-55,x+52,17):
				box(c,wx,y-59,14,17,Color("3d555a"))
				box(c,wx,y-58,14,2,Color("82928a"))
			box(c,x-61,y-33,122,8,Color("a57a50"))
			box(c,x-61,y-15,122,3,Color("43524f"))
			for wheel_x in [x-38,x+38]:
				c.draw_circle(Vector2(wheel_x,y-10),10,INK)
				c.draw_circle(Vector2(wheel_x,y-10),4,Color("798176"))
			box(c,x+42,y-39,16,27,Color("253b3f"))
			box(c,x+44,y-37,5,15,Color("6b776b"))
			box(c,x+51,y-37,5,15,Color("6b776b"))
			text(c,"RWT",Vector2(x-16,y-22),Color("c2b189"))
		"fence":
			var width := 48+v*24
			box(c,x-width/2.0,y-49,width,48,Color(0.1,0.16,0.18,0.38))
			for fx in range(x-width/2,x+width/2,10):
				line(c,fx,y-46,fx+35,y-2,Color("69736a"))
				line(c,fx,y-2,fx+35,y-46,Color("69736a"))
			line(c,x-width/2.0,y-49,x+width/2.0,y-49,Color("92907b"),2)
			box(c,x-width/2.0-2,y-53,3,55,Color("748175"))
			box(c,x+width/2.0,y-53,3,55,Color("748175"))
		"pipe":
			box(c,x-5,y-166,11,152,Color("2c3839"))
			box(c,x-3,y-166,3,152,Color("7b806c"))
			for py in range(y-158,y-15,35):
				box(c,x-7,py,15,4,Color("8b8871"))
			box(c,x-5,y-18,22,11,Color("626e61"))
			box(c,x+14,y-20,5,15,Color("263a3c"))
		"fire_escape":
			for level in 3:
				var fy := y-level*47
				box(c,x-29,fy,60,4,Color("233438"))
				line(c,x-28,fy-16,x+29,fy-16,Color("839084"))
				for rail in range(x-27,x+31,7):
					line(c,rail,fy-16,rail,fy,Color("65766f"))
				line(c,x+19,fy,x-13,fy+43,Color("77887d"),2)
				line(c,x+29,fy,x-3,fy+43,Color("77887d"),2)
		"laundry":
			line(c,x-60,y-6,x+75,y,Color("172b32"))
			for i in 6:
				var lx := x-47+i*19
				var sw := int(sin(time*1.6+i)*1.5)
				box(c,lx+sw,y-3,12,15+i%3*3,[Color("a4997c"),Color("657b79"),Color("9d786e")][i%3])
				box(c,lx+sw+3,y-3,1,13,Color(0,0,0,0.14))
		"mattress":
			box(c,x-25,y-15,50,13,Color("8f866f"))
			box(c,x-23,y-14,46,1,Color("b7aa89"))
			for mx in range(x-20,x+24,8):
				box(c,mx,y-10,2,2,Color("6c6c5b"))
		"tires":
			for i in 3:
				box(c,x-13,y-7-i*7,26,6,INK)
				box(c,x-11,y-6-i*7,22,1,Color("495754"))
		"cone":
			box(c,x-7,y-3,15,3,Color("453c32"))
			box(c,x-4,y-13,9,10,Color("ac7250"))
			box(c,x-2,y-22,5,10,Color("c38e5e"))
			box(c,x-3,y-12,7,3,Color("c5b58e"))
		"tree":
			box(c,x-4,y-105,8,105,Color("4e4a3c"))
			line(c,x,y-68,x-19,y-105,Color("645d45"),3)
			line(c,x,y-76,x+22,y-120,Color("645d45"),3)
			for branch in [Vector2(-27,-123),Vector2(12,-141),Vector2(31,-115),Vector2(-8,-108)]:
				box(c,x+branch.x-22,y+branch.y-12,44,25,Color("3b5148"))
				box(c,x+branch.x-16,y+branch.y-17,30,7,Color("4d5f4b"))
				box(c,x+branch.x-27,y+branch.y-3,9,14,Color("344a43"))
		"park_gate":
			box(c,x-61,y-105,17,105,Color("6f7060"))
			box(c,x+45,y-105,17,105,Color("6f7060"))
			box(c,x-64,y-109,23,5,Color("9b977a"))
			box(c,x+42,y-109,23,5,Color("9b977a"))
			box(c,x-42,y-82,86,81,Color("1c3435"))
			for bar in range(x-38,x+43,9):
				box(c,bar,y-83,2,83,Color("7f8876"))
			line(c,x-42,y-64,x+44,y-64,Color("8f9279"),2)
			line(c,x-42,y-19,x+44,y-19,Color("8f9279"),2)
			box(c,x-4,y-42,8,10,Color("b4a16c"))
			centered(c,"MERCY PARK",x,y-98,Color("c6c19f"))
		"manhole":
			box(c,x-20,y-3,40,4,Color("202e32"))
			box(c,x-16,y-4,32,2,Color("727f72"))
			for mx in range(x-13,x+15,5):
				box(c,mx,y-3,2,2,Color("202e32"))
		"stall":
			box(c,x-27,y-28,54,27,Color("6f5e48"))
			box(c,x-30,y-31,60,5,Color("ae8b5c"))
			box(c,x-29,y-70,2,43,Color("625845"))
			box(c,x+27,y-70,2,43,Color("625845"))
			for stripe in range(x-33,x+34,11):
				box(c,stripe,y-72,11,9,Color("8d6552") if stripe%2 else Color("a59b73"))
			for fruit in 10:
				box(c,x-25+fruit*5,y-35,4,4,[Color("a18751"),Color("7c8954"),Color("a26c4c")][fruit%3])
		"overpass":
			box(c,0,y-25,640,20,Color("26353d"))
			box(c,0,y-27,640,3,Color("64716c"))
			box(c,0,y-6,640,6,Color("172b34"))
			for pillar in [72,540]:
				box(c,pillar,y,23,169,Color("4a5654"))
				box(c,pillar+2,y,3,167,Color("69736a"))
		"bus_shelter":
			box(c,x-43,y-77,86,5,Color("6c786c"))
			box(c,x-40,y-72,80,62,Color(0.25,0.36,0.38,0.22))
			for pole_x in [x-39,x+37]:
				box(c,pole_x,y-72,3,72,Color("7f8b7e"))
			box(c,x-32,y-63,27,40,Color("a59f82"))
			box(c,x-30,y-61,23,7,Color("445654"))
			text(c,"BUS",Vector2(x-26,y-60),Color("ccc3a0"))
			for row in 5:
				box(c,x-29,y-49+row*4,19-row%2*4,1,Color("656e5c"))
			box(c,x-24,y-20,47,3,Color("8b7d60"))
			box(c,x-18,y-17,3,17,Color("59685e"))
			box(c,x+17,y-17,3,17,Color("59685e"))
		"pigeon":
			var bob := 1 if sin(time*2+x)>0.8 else 0
			var step := int(sin(time+x)*2)
			box(c,x-4+step,y-7+bob,9,5,Color("6c7b78"))
			box(c,x+2+step,y-10+bob,5,6,Color("879184"))
			box(c,x+6+step,y-7+bob,3,1,Color("b69b6b"))
			box(c,x+5+step,y-9+bob,1,1,INK)
			box(c,x-6+step,y-5+bob,4,2,Color("445d60"))
			line(c,x-1+step,y-2,x-2+step,y,Color("b18e6e"))
			line(c,x+3+step,y-2,x+4+step,y,Color("b18e6e"))
