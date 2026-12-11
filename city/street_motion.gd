extends Node2D

const A = preload("res://city/pixel_art.gd")
const D = preload("res://city/detail_art.gd")
const AmbientMotion = preload("res://city/ambient_motion.gd")
var room: Dictionary = {}
var time := 0.0

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	if room.is_empty():
		return
	for b in room.buildings:
		if b.kind in ["shop","laundry","arcade","terminal"]:
			var accent: Color = room.accent
			var center_x: float = b.x+b.w*0.5
			D.glow(self,Vector2(center_x,328),Vector2(b.w*0.42,8),accent,0.12)
			for reflection in 10:
				var ry := 319+reflection*2.0
				var wobble := sin(time*1.25+reflection*2.2)*2
				var width: float = b.w*(0.3+float(reflection%4)*0.06)
				D.rect(self,center_x-width*0.5+wobble,ry,width,0.5,Color(accent,0.06-float(reflection)*0.003))
	for prop in room.props:
		if prop.kind=="pigeon":
			AmbientMotion.pigeon(self,prop,time)
		elif prop.kind=="laundry":
			AmbientMotion.laundry(self,prop,time)
		elif prop.kind=="puddle":
			var center := Vector2(prop.x,prop.y)
			D.glow(self,center,Vector2(37,3),Color("547078"),0.35)
			D.line(self,center+Vector2(-25,0),center+Vector2(22,0),Color(room.accent,0.35),0.5)
			D.line(self,center+Vector2(-13,1.5),center+Vector2(10,1.5),Color("718a86"),0.5)
			var ripple := fposmod(time*0.7+prop.x*0.01,1.0)
			draw_set_transform(center,0,Vector2(1,0.15))
			draw_arc(Vector2.ZERO,3+ripple*10,0,TAU,24,Color(0.6,0.73,0.7,(1-ripple)*0.35),0.5,true)
			draw_set_transform(Vector2.ZERO)
	for drop in 105:
		var dx := fposmod(drop*73.7-time*31.0,656.0)-8
		var dy := fposmod(drop*47.3+time*151.0,358.0)
		D.line(self,Vector2(dx,dy),Vector2(dx-1.5,dy+5),Color(0.56,0.69,0.71,0.16 if drop%3 else 0.25),0.5)
	for splash in 12:
		var phase := fposmod(time*2+splash*0.29,1.0)
		if phase<0.2:
			var sx := (splash*61+int(time)*37)%640
			D.rect(self,sx,318+splash%4*5,4,0.5,Color("7a8b83"))
	var steam_x: float = room.landmark_x if room.landmark=="SEWER" else 42
	for plume in 5:
		var phase := fposmod(time*0.23+plume*0.21,1.0)
		var drift := sin(phase*5+plume)*5
		D.glow(self,Vector2(steam_x+drift,309-phase*38),Vector2(7+phase*8,2+phase*3),Color("a3bab2"),sin(phase*PI)*0.18)
	if room.id in ["deadlight","coinwash"]:
		var flicker := maxf(0,sin(time*2.1)-0.97)*4
		D.rect(self,155,220,220 if room.id=="deadlight" else 200,21,Color(0.1,0.13,0.16,flicker))
