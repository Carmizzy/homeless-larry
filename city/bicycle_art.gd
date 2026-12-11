extends RefCounted

const D = preload("res://city/detail_art.gd")
const L = preload("res://city/bicycle_layout.gd")

static func shape(c: CanvasItem, points: Array, color: Color) -> void:
	var packed := PackedVector2Array()
	for point in points:
		packed.append(point)
	c.draw_colored_polygon(packed,color)

static func tube(c: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float = 1.7) -> void:
	D.line(c,a,b,Color("26383a"),width+0.9)
	D.line(c,a,b,color,width)
	D.line(c,a+Vector2(-0.25,-0.35),b+Vector2(-0.25,-0.35),color.lightened(0.24),0.45)

static func wheel(c: CanvasItem, axle: Vector2, angle: float, front: bool) -> void:
	# Open spokes leave the city visible through the wheel. All spoke nipples,
	# the reflector and the small rim join follow the same rolling angle.
	c.draw_arc(axle,L.WHEEL_RADIUS,0,TAU,48,Color("172c32"),1.4,true)
	c.draw_arc(axle,L.WHEEL_RADIUS-0.45,0,TAU,48,Color("42514e"),0.45,true)
	c.draw_arc(axle,L.WHEEL_RADIUS-1.25,0,TAU,48,Color("a3aea0"),0.65,true)
	c.draw_arc(axle,L.WHEEL_RADIUS-1.85,0,TAU,48,Color("526c6b"),0.4,true)
	for spoke in 10:
		var direction := Vector2.from_angle(angle+spoke*TAU/10.0)
		var offset := direction.orthogonal()*0.55
		var endpoint := axle+direction*(L.WHEEL_RADIUS-1.55)
		D.line(c,axle+offset,endpoint,Color("8b9c91") if spoke%2 else Color("657f7b"),0.4)
		D.line(c,endpoint-direction*0.7,endpoint,Color("c0c6b1"),0.5)
	var join := Vector2.from_angle(angle+0.4)
	D.line(c,axle+join*7.1,axle+join*8.1,Color("425a5b"),0.5)
	var reflector := axle+Vector2.from_angle(angle+(1.3 if front else 3.2))*5.4
	var reflector_axis := Vector2.from_angle(angle+(1.3 if front else 3.2))
	D.line(c,reflector-reflector_axis*1.25,reflector+reflector_axis*1.25,Color("c3ad79"),0.85)
	c.draw_circle(axle,1.45,Color("263d43"))
	c.draw_circle(axle,0.9,Color("b0baab"))
	D.line(c,axle,axle+Vector2.from_angle(angle)*0.8,Color("546e6d"),0.55)

static func pedal(c: CanvasItem, angle: float, rear: bool) -> void:
	var endpoint := L.pedal(angle,rear)
	var metal := Color("677b74") if rear else Color("aab5a5")
	D.line(c,L.CRANK,endpoint,Color("243a3e"),1.7)
	D.line(c,L.CRANK,endpoint,metal,0.9)
	# Feet are authored at the crank endpoint. Their sole extends 1.9 units
	# below that point, so the platform sits beneath it instead of in the foot.
	var platform := endpoint+Vector2(0,1.8)
	D.line(c,endpoint,platform,metal,0.65)
	D.rect(c,platform.x-3.1,platform.y,6.2,0.6,Color("273b3b"))
	D.line(c,platform+Vector2(-2.8,0),platform+Vector2(2.8,0),Color("8e9c86") if rear else Color("b7baa2"),0.5)
	for tooth in 4:
		D.line(c,platform+Vector2(-2.3+tooth*1.5,0.1),platform+Vector2(-2.3+tooth*1.5,0.4),Color("586d60"),0.3)
	D.rect(c,platform.x+1.5,platform.y+0.2,1.2,0.3,Color("a98b57"))

static func behind(c: CanvasItem, name: String, _t: float, _clock: float, pose: Dictionary) -> void:
	if name not in ["bike_ride","bike_hit","bike_wipeout","bike_win"]:
		return
	var transform: Transform2D = pose.get("bike_transform",Transform2D.IDENTITY)
	var crank_angle: float = pose.get("bike_crank_angle",0.0)
	var wheel_angle: float = pose.get("bike_wheel_angle",0.0)
	c.draw_set_transform_matrix(transform)
	wheel(c,L.REAR_AXLE,pose.get("bike_rear_wheel_angle",wheel_angle),false)
	wheel(c,L.FRONT_AXLE,pose.get("bike_front_wheel_angle",wheel_angle),true)
	# Bent mudguards, a small luggage rack and a chipped rear reflector give
	# the city bicycle the same tired, repaired look as Rustwater's streets.
	c.draw_arc(L.REAR_AXLE,9.15,PI+0.12,TAU-0.32,28,Color("294347"),1.1,true)
	c.draw_arc(L.REAR_AXLE,9.15,PI+0.12,TAU-0.32,28,Color("6d8b7d"),0.65,true)
	c.draw_arc(L.FRONT_AXLE,9.15,PI+0.3,TAU-0.65,24,Color("3a504e"),1.1,true)
	c.draw_arc(L.FRONT_AXLE,9.15,PI+0.3,TAU-0.65,24,Color("839488"),0.45,true)
	D.line(c,Vector2(-23,-21),Vector2(-7,-21),Color("9aa48e"),0.8)
	D.line(c,Vector2(-22,-20),L.REAR_AXLE,Color("657f76"),0.6)
	D.line(c,Vector2(-8,-20),L.REAR_AXLE,Color("657f76"),0.6)
	D.line(c,Vector2(-22.5,-21.7),Vector2(-8,-21.7),Color("3c5855"),0.5)
	D.rect(c,-24,-21.7,2,2.9,Color("373f39"))
	D.rect(c,-24,-21.3,1.2,2,Color("a9644b"))
	D.rect(c,-24,-21.1,0.4,0.9,Color("dc9b73"))
	pedal(c,crank_angle,true)
	# The frame is a real pair of triangles meeting at the shared crank.
	var seat_joint := Vector2(-4.8,-20.2)
	var head_top := Vector2(10.2,-22.8)
	var head_low := Vector2(12,-18)
	var rust := Color("ad7755")
	var teal := Color("597c70")
	tube(c,L.REAR_AXLE,seat_joint,teal,1.25)
	tube(c,L.REAR_AXLE,L.CRANK,teal,1.3)
	tube(c,seat_joint,L.CRANK,rust)
	tube(c,seat_joint,head_top,rust,1.8)
	tube(c,L.CRANK,head_low,rust,1.8)
	tube(c,head_top,head_low,teal,2.0)
	# Offset fork blades meet the actual front axle; their bright tips read
	# through the spokes without making an extra, floating wheel centre.
	tube(c,head_low+Vector2(-0.7,0),L.FRONT_AXLE+Vector2(-0.6,-0.1),Color("82978a"),1.05)
	tube(c,head_low+Vector2(0.7,-0.3),L.FRONT_AXLE+Vector2(0.4,0),teal,1.25)
	D.line(c,Vector2(12.8,-16.8),Vector2(15,-13.8),Color("c2c3aa"),0.6)
	# Worn paint exposes steel at the welds and the lower, muddy frame tube.
	for nick in [[Vector2(-3,-20.5),Vector2(-0.8,-20.9)],[Vector2(4,-13.9),Vector2(5.3,-15)],[Vector2(-9,-15.3),Vector2(-8,-16.2)]]:
		D.line(c,nick[0],nick[1],Color("c1b58d"),0.6)
	D.line(c,Vector2(-0.3,-20.7),Vector2(1,-21),Color("6f5a43"),0.6)
	D.line(c,Vector2(2,-14),Vector2(3.1,-15),Color("77563f"),0.65)
	c.draw_circle(L.CRANK,1.6,Color("3a524d"))
	D.line(c,Vector2(-4.8,-20.2),L.SEAT+Vector2(0,1.3),Color("bac0ab"),1.0)
	var saddle := L.SEAT+Vector2(0,1.5)
	shape(c,[saddle+Vector2(-4.5,-0.3),saddle+Vector2(-2,-1.1),saddle+Vector2(2.8,-0.6),saddle+Vector2(4,-0.1),saddle+Vector2(3,1.2),saddle+Vector2(-3.7,1.2)],Color("273835"))
	D.line(c,saddle+Vector2(-3.5,-0.5),saddle+Vector2(2.5,-0.2),Color("7a8270"),0.65)
	D.line(c,saddle+Vector2(-2.5,0.6),saddle+Vector2(0,0.7),Color("485a4e"),0.5)
	# Both rubber grips end on the shared rig contacts. The curved silver bar
	# and hanging cable distinguish the little bike from an angular stick prop.
	tube(c,head_top,Vector2(8.7,-27.6),Color("a3b09e"),1.0)
	var bar := [Vector2(8.7,-27.6),Vector2(8.8,-29),Vector2(10.2,-29.6),L.FRONT_GRIP]
	for i in range(1,bar.size()):
		D.line(c,bar[i-1],bar[i],Color("c1c6ac"),0.85)
	D.line(c,Vector2(8.8,-29),L.BACK_GRIP,Color("8caa9c"),0.8)
	D.line(c,L.BACK_GRIP+Vector2(-1.5,0.3),L.BACK_GRIP+Vector2(1,0),Color("364a43"),1.6)
	D.line(c,L.FRONT_GRIP+Vector2(-1.5,0.1),L.FRONT_GRIP+Vector2(1.5,0),Color("263e3b"),1.7)
	D.line(c,L.FRONT_GRIP+Vector2(-0.9,0.7),L.FRONT_GRIP+Vector2(0.8,1.7),Color("aab7a4"),0.6)
	var cable := [L.FRONT_GRIP+Vector2(0.7,1.7),Vector2(13.7,-25),Vector2(13,-20.5),Vector2(15,-16.5)]
	for i in range(1,cable.size()):
		D.line(c,cable[i-1],cable[i],Color("344e49"),0.5)
	# Once Larry steps onto the near pavement, the complete bicycle is
	# behind him. Its chain and crank must no longer cut across his jeans.
	if pose.get("bike_drivetrain_behind",false):
		drivetrain(c,crank_angle)
	c.draw_set_transform(Vector2.ZERO)

static func drivetrain(c: CanvasItem, crank_angle: float) -> void:
	# Shared art moves as one layer; there is never a second chain or pedal
	# left in the foreground when the rider has moved beside the bicycle.
	var chain_top_a := L.REAR_AXLE+Vector2(0,-1.9)
	var chain_top_b := L.CRANK+Vector2(0,-2.3)
	var chain_low_a := L.REAR_AXLE+Vector2(0,1.9)
	var chain_low_b := L.CRANK+Vector2(0,2.3)
	for run in [[chain_top_a,chain_top_b],[chain_low_b,chain_low_a]]:
		D.line(c,run[0],run[1],Color("203738"),1.25)
		D.line(c,run[0],run[1],Color("89917b"),0.5)
		for link in 6:
			var phase := fposmod(link/6.0+crank_angle/TAU*0.5,1.0)
			var point: Vector2 = run[0].lerp(run[1],phase)
			c.draw_circle(point,0.3,Color("c0b994"))
	c.draw_arc(L.REAR_AXLE,1.9,PI*0.5,PI*1.5,14,Color("8c9a83"),0.6,true)
	c.draw_circle(L.CRANK,2.55,Color("304a46"))
	c.draw_arc(L.CRANK,2.4,0,TAU,24,Color("a5b09b"),0.7,true)
	for tooth in 8:
		var ray := Vector2.from_angle(crank_angle+tooth*TAU/8.0)
		D.line(c,L.CRANK+ray*1.2,L.CRANK+ray*2.2,Color("657e6d"),0.65)
	pedal(c,crank_angle,false)
	c.draw_circle(L.CRANK,0.75,Color("bdc0a5"))

static func foreground(c: CanvasItem, name: String, _t: float, clock: float, pose: Dictionary) -> void:
	if name not in ["bike_ride","bike_hit","bike_wipeout","bike_win"]:
		return
	var transform: Transform2D = pose.get("bike_transform",Transform2D.IDENTITY)
	var crank_angle: float = pose.get("bike_crank_angle",0.0)
	c.draw_set_transform_matrix(transform)
	if not pose.get("bike_drivetrain_behind",false):
		drivetrain(c,crank_angle)
	var hit: float = pose.get("bike_hit_weight",0.0)
	if hit>0.01:
		for ray in 4:
			var direction := Vector2.from_angle(-1.7+ray*0.85)
			var origin := L.FRONT_AXLE+Vector2(4,-8)
			D.line(c,origin+direction*(2+hit),origin+direction*(3.5+hit*2),Color(Color("d9c79a"),hit*0.8),0.6)
	c.draw_set_transform(Vector2.ZERO)
	var dust: float = pose.get("bike_dust",0.0)
	if dust>0.01:
		var tire := transform*(L.REAR_AXLE+Vector2(0,L.WHEEL_RADIUS))
		for mote in 5:
			var phase := fposmod(clock*1.7+mote*0.19,1.0)
			var point := Vector2(tire.x-2-phase*(5+mote),-0.8-phase*(1.5+mote%2))
			c.draw_circle(point,0.45+phase*0.3,Color(Color("a49e7e"),dust*(1-phase)*0.65))
