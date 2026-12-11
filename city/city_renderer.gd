extends Node2D

const A = preload("res://city/pixel_art.gd")
const D = preload("res://city/detail_art.gd")
const Motion = preload("res://city/street_motion.gd")
var room: Dictionary = {}
var time := 0.0
var motion: Node2D

func _ready() -> void:
	motion = Motion.new()
	add_child(motion)

func configure(value: Dictionary) -> void:
	room = value
	if is_instance_valid(motion):
		motion.room = value
	queue_redraw()

func _draw() -> void:
	if room.is_empty():
		return
	var accent: Color = room.accent
	var sky: Color = room.sky
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(String(room.id).hash())
	D.gradient(self,Rect2(0,0,640,190),sky.darkened(0.19),sky.lerp(Color("817762"),190.0/280.0).darkened(0.19))
	for cloud in 12:
		var cx := rng.randi_range(-30,640)
		var cy := rng.randi_range(20,100)
		D.glow(self,Vector2(cx,cy),Vector2(rng.randi_range(35,110),rng.randi_range(3,8)),sky.lightened(0.2),0.12)
	for block in range(-10,660,27):
		var by := rng.randi_range(93,165)
		var bw := rng.randi_range(19,43)
		A.box(self,block,by,bw,210-by,Color("303e43"))
		A.box(self,block+3,by-4,bw-6,4,Color("35464a"))
		for wy in range(by+9,203,12):
			for wx in range(block+4,block+bw-4,8):
				if rng.randf()>0.6:
					A.box(self,wx,wy,2,3,Color("6b7166"))
	A.box(self,0,179,640,113,Color("314247"))
	for far_x in range(-5,650,53):
		A.box(self,far_x,184+rng.randi_range(-12,12),46,108,Color("37494a"))
	for index in room.buildings.size():
		D.building(self,room.buildings[index],accent,absi(String(room.id).hash())+index*271)
	# Overhead service wires are part of the fixed composition.
	for wire in 3:
		for seg in 16:
			var x1 := seg*40
			var x2 := (seg+1)*40
			var y1 := 52+wire*9+sin(float(seg)/16.0*PI)*32
			var y2 := 52+wire*9+sin(float(seg+1)/16.0*PI)*32
			A.line(self,x1,y1,x2,y2,Color("203138"))
	D.gradient(self,Rect2(0,297,640,17),Color("747668"),Color("565f5a"))
	A.box(self,0,298,640,1,Color("7d7b69"))
	for crack in range(0,640,33):
		A.line(self,crack,298,crack+4,310,Color("454e4b"))
		A.box(self,crack+8,306,12,1,Color("747366"))
	A.box(self,0,312,640,3,Color("9a9076"))
	A.box(self,0,315,640,4,Color("273b40"))
	A.box(self,0,319,640,41,Color("3b4548"))
	for speck in 150:
		D.rect(self,rng.randi_range(0,639),rng.randi_range(320,359),rng.randf_range(0.5,2.5),0.5,Color("53605d") if speck%3 else Color("303b41"))
	for crack in 9:
		var crack_x := rng.randf_range(0,640)
		var crack_y := rng.randf_range(320,341)
		for segment in 5:
			var next := Vector2(crack_x+rng.randf_range(2,7),crack_y+rng.randf_range(-1.5,1.5))
			D.line(self,Vector2(crack_x,crack_y),next,Color("273a3f"),0.5)
			crack_x = next.x
			crack_y = next.y
	for mark in range(12,640,118):
		A.box(self,mark,350,57,2,Color("77735a"))
		A.box(self,mark+6,350,9,1,Color("414a46"))
	# Street drains and scattered refuse keep the ground from looking tiled.
	for drain in [42,615]:
		A.box(self,drain-10,315,20,3,Color("172f35"))
		for grate in range(drain-8,drain+9,4):
			A.box(self,grate,315,1,2,Color("7a8070"))
	for scrap in 18:
		var sx := rng.randi_range(4,635)
		var sy := rng.randi_range(303,325)
		A.box(self,sx,sy,rng.randi_range(2,5),1,Color("9c9273") if scrap%3 else Color("6a7d72"))
	# Distant greenery and wall markings.
	for gx in [18,146,302,477,626]:
		for leaf in 4:
			A.line(self,gx+leaf*3,312,gx+leaf*3-2,307-leaf%3,Color("626f51"))
	if room.id == "the_cut":
		A.box(self,300,243,45,49,Color("101f29"))
		for bar in range(303,345,6):
			A.box(self,bar,244,2,47,Color("64716b"))
		A.line(self,304,268,343,268,Color("a6885b"))
		A.text(self,"NOTHING GOOD",Vector2(19,257),Color("a68674"))
		A.text(self,"LIVES HERE",Vector2(28,268),Color("a68674"))
	elif room.id == "cinder_yard":
		A.box(self,326,203,73,31,Color("27393c"))
		A.box(self,328,205,69,27,Color("a8976c"))
		A.centered(self,"PARKING",363,210,Color("34494a"))
		A.centered(self,"$2 / HOUR",363,221,Color("34494a"))
		A.box(self,359,234,5,58,Color("6e7565"))
	elif room.id == "sump_street":
		A.box(self,301,263,75,23,Color("323f3e"))
		A.text(self,"SEWER ACCESS",Vector2(304,267),Color("a4b28c"))
		A.text(self,"AUTHORIZED ONLY",Vector2(295,279),Color("6c7d6d"))
	elif room.id == "tin_row":
		A.text(self,"RENT DUE",Vector2(194,258),Color("b18b71"))
	elif room.id == "terminal":
		A.box(self,167,197,319,14,Color("314447"))
		A.centered(self,"A BETTER PLACE AWAITS",327,201,Color("b5b49a"))
	# Railings and market architecture go behind other street props.
	for data in room.props:
		if data.kind in ["fence","park_gate","tree","overpass","fire_escape","pipe"]:
			D.prop(self,data,accent,time)
	for platform in room.platforms:
		A.box(self,platform.position.x,platform.position.y,platform.size.x,platform.size.y,Color("263e43"))
		A.box(self,platform.position.x,platform.position.y,platform.size.x,1,Color("98a18a"))
		for rivet in range(int(platform.position.x)+4,int(platform.end.x)-2,9):
			A.box(self,rivet,platform.position.y+3,2,1,Color("6c7f76"))
		A.line(self,platform.position.x+5,platform.end.y,platform.position.x+14,platform.end.y+9,Color("3c5554"))
	# Warm shop lighting reflected on damp pavement.
	for b in room.buildings:
		if b.kind in ["shop","laundry","arcade","terminal"]:
			for glow in 4:
				A.box(self,b.x+10+glow*4,305+glow*3,b.w-28-glow*8,2,Color(accent,0.035))
	for data in room.props:
		if not data.kind in ["fence","park_gate","tree","overpass","laundry","fire_escape","pipe","puddle","pigeon"]:
			D.prop(self,data,accent,time)
	# Narrow passages are clearly different from the five sealed dungeons.
	for route in room.exits:
		if route.kind == "passage":
			var px: int = route.x
			A.box(self,px-12,274,24,21,Color("1c2e35"))
			A.box(self,px-14,271,28,4,Color("859083"))
			A.box(self,px-10,276,2,18,Color("536d6a"))
			D.gradient(self,Rect2(px-39,260,78,12),Color("465d58"),Color("293f43"))
			D.line(self,Vector2(px-38,260),Vector2(px+38,260),Color("9aab91"))
			A.centered(self,"CUT THROUGH",px,263,Color("c2c3a1"))
