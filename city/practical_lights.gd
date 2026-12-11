extends Node2D

const D = preload("res://city/detail_art.gd")
var room: Dictionary = {}
var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	if room.is_empty():
		return
	for prop in room.props:
		if prop.kind=="pole":
			var lamp := Vector2(prop.x+30,prop.y-199)
			var intensity := 0.85+sin(time*1.1+prop.x)*0.025
			D.glow(self,lamp,Vector2(25,17),Color("ddb482"),0.7*intensity)
			for layer in range(5,0,-1):
				var spread := 13+layer*8
				var shaft := PackedVector2Array([lamp+Vector2(-5,1),lamp+Vector2(5,1),Vector2(lamp.x+spread,314),Vector2(lamp.x-spread*0.65,314)])
				draw_colored_polygon(shaft,Color(0.92,0.72,0.45,0.006*intensity))
			D.glow(self,Vector2(lamp.x+5,308),Vector2(54,8),Color("c7a675"),0.16)
	for b in room.buildings:
		if b.kind in ["shop","laundry","arcade","terminal"]:
			var accent: Color = room.accent
			D.glow(self,Vector2(b.x+b.w*0.5,230),Vector2(b.w*0.65,22),accent,0.09)
	# Cold moisture settles along the pavement, without obscuring the actor.
	D.gradient(self,Rect2(0,276,640,44),Color(0.28,0.42,0.43,0),Color(0.28,0.42,0.43,0.025))
