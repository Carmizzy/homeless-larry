extends RefCounted

const D = preload("res://city/detail_art.gd")
const Poses = preload("res://city/action_poses.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const BoxArt = preload("res://city/box_art.gd")
const BicycleArt = preload("res://city/bicycle_art.gd")

static func arrest_officer_x(t: float) -> float:
	return 47-33*smoothstep(0.18,0.59,t)-37*smoothstep(0.69,1,t)

static func arrest_cuff(t: float) -> Vector2:
	var pose := Poses.pose("arrest",t)
	return PoseRig.stage_point(pose,pose.front_hand)

static func hydrant_stream_start(pose: Dictionary) -> Vector2:
	return PoseRig.stage_point(pose,pose.get("stream_origin",Vector2(7,-21)))

static func shape(c: CanvasItem, points: Array, color: Color) -> void:
	var packed := PackedVector2Array()
	for point in points:
		packed.append(point)
	c.draw_colored_polygon(packed,color)

static func behind(c: CanvasItem, name: String, t: float, clock: float, pose: Dictionary = {}) -> void:
	match name:
		"bike_ride","bike_hit","bike_wipeout","bike_win":
			BicycleArt.behind(c,name,t,clock,pose)
		"box_enter","box_exit":
			BoxArt.behind(c,name,t,clock)
		"rummage":
			D.gradient(c,Rect2(23,-28,19,28),Color("76847a"),Color("3e5655"))
			for rib in 4:
				D.line(c,Vector2(26+rib*4,-24),Vector2(27+rib*3.5,-3),Color("9ba18a"),0.6)
			c.draw_set_transform(Vector2(32.5,-28),0,Vector2(11,3))
			c.draw_circle(Vector2.ZERO,1,Color("182d32"))
			c.draw_set_transform(Vector2.ZERO)
			D.line(c,Vector2(22,-29),Vector2(43,-29),Color("a8ac91"),1)
			D.line(c,Vector2(40,-29),Vector2(44,-33),Color("abb099"),1)
			D.line(c,Vector2(44,-33),Vector2(56,-30),Color("71887b"),1.5)
		"shop_enter":
			dumpster(c,t,false)
			if t<=0.36:
				dumpster(c,t,true)
		"sewer_enter":
			var layout := Poses.sewer_cover(t)
			c.draw_set_transform(Vector2(50,0),0,Vector2(17,4.5))
			c.draw_circle(Vector2.ZERO,1,Color("0d222a"))
			c.draw_set_transform(Vector2.ZERO)
			D.line(c,Vector2(33,-0.5),Vector2(67,-0.5),Color("879184"),0.7)
			var cover: Vector2 = layout.center
			c.draw_set_transform(cover,layout.angle,Vector2(16,3.5))
			c.draw_circle(Vector2.ZERO,1,Color("78867a"))
			c.draw_set_transform(Vector2.ZERO)
			for slot in 4:
				D.line(c,cover+Vector2(-9+slot*5,-1),cover+Vector2(-7+slot*5,1),Color("3c5355"),0.7)
		"hydrant":
			D.glow(c,Vector2(50,-11),Vector2(20,27),Color("bfa366"),smoothstep(0.83,0.96,t)*0.5)
			D.rect(c,42,-4,16,4,Color("6b3939"))
			D.gradient(c,Rect2(45,-22,10,20),Color("c46e50"),Color("8b473f"))
			D.rect(c,41,-17,5,5,Color("bc614b"))
			D.rect(c,54,-17,5,5,Color("8f4740"))
			c.draw_circle(Vector2(50,-23),5,Color("ba6450"))
			D.rect(c,45,-23,10,2,Color("d48b62"))
			D.line(c,Vector2(47,-19),Vector2(47,-5),Color("dd9270"),0.7)
			D.rect(c,49,-16,3,3,Color("d2a276"))
			D.line(c,Vector2(43,-14),Vector2(44,-9),Color("684642"),0.5)
		"arrest":
			var flash := 0.5+0.5*sin(clock*12)
			D.glow(c,Vector2(74,-23),Vector2(22,25),Color("6ba5b8"),flash*0.3)
			D.glow(c,Vector2(86,-23),Vector2(20,25),Color("c36d61"),(1-flash)*0.3)
			D.gradient(c,Rect2(66,-19,41,19),Color("4a6066"),Color("233c46"))
			D.rect(c,70,-29,31,12,Color("324d58"))
			D.rect(c,73,-26,24,8,Color("6f8d8a"))
			D.rect(c,76,-32,7,3,Color("87b3bc") if flash>0.5 else Color("405963"))
			D.rect(c,84,-32,7,3,Color("d98c79") if flash<0.5 else Color("694a49"))
			for wheel in [74,99]:
				c.draw_circle(Vector2(wheel,0),3.5,Color("142c34"))
				c.draw_circle(Vector2(wheel,0),1.5,Color("78867c"))
			officer(c,t)

static func officer(c: CanvasItem, t: float) -> void:
	# Approach while Larry raises his hands; stay beside him during the escort.
	var officer_x := arrest_officer_x(t)
	var distance := officer_x-47
	var scale := 1.25
	c.draw_set_transform(Vector2(officer_x,0),0,Vector2.ONE*scale)
	var left := Poses.shuffle_foot(distance/scale,0)+Vector2(0,2)
	var right := Poses.shuffle_foot(distance/scale,0.5)+Vector2(0,2)
	for leg in [[Vector2(-2,-12),left,Color("263e50")],[Vector2(2,-12),right,Color("314c5b")]]:
		var hip: Vector2 = leg[0]
		var foot: Vector2 = leg[1]
		var knee := hip.lerp(foot,0.52)+Vector2(-0.6,0)
		limb(c,hip,knee,leg[2],4)
		limb(c,knee,foot,leg[2],3.8)
		D.rect(c,foot.x-2,foot.y-1.5,5,1.5,Color("182e38"))
	D.gradient(c,Rect2(-6,-26,12,16),Color("3d5c6a"),Color("243e50"))
	D.rect(c,-2,-23,2,3,Color("c4b273"))
	c.draw_circle(Vector2(0,-31),4.5,Color("c2b9a3"))
	shape(c,[Vector2(-3,-33),Vector2(-4.5,-30.5),Vector2(-5.3,-30),Vector2(-3.6,-28.5),Vector2(-1,-27.5),Vector2(1,-28.5)],Color("cfc2a9"))
	D.rect(c,-3,-31.5,0.8,0.8,Color("213b44"))
	D.line(c,Vector2(-3.5,-28.6),Vector2(-1.5,-28.4),Color("6c7165"),0.5)
	D.rect(c,-5,-36,10,3,Color("284758"))
	D.rect(c,-6,-33,13,1.2,Color("546b70"))
	var hand := Vector2(-10,-17)
	if t>0.51:
		var cuff: Vector2 = (arrest_cuff(t)-Vector2(officer_x,0))/scale
		hand = hand.lerp(cuff,smoothstep(0.51,0.60,t))
	limb(c,Vector2(-4,-24),Vector2(-10,-22),Color("3d5c6a"),3)
	limb(c,Vector2(-10,-22),hand,Color("3d5c6a"),2.6)
	c.draw_circle(hand,1.4,Color("c2b9a3"))
	c.draw_set_transform(Vector2.ZERO)

static func limb(c: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float) -> void:
	c.draw_line(a,b,Color("18313b"),width+1,true)
	c.draw_line(a,b,color,width,true)

static func dumpster(c: CanvasItem, t: float, front: bool) -> void:
	if not front:
		D.gradient(c,Rect2(22,-42,62,40),Color("486f50"),Color("274b3e"))
		D.rect(c,25,-44,56,5,Color("182f2c"))
		var layout := Poses.shop_lid(t)
		var hinge: Vector2 = layout.hinge
		var lid_end: Vector2 = layout.tip
		D.line(c,lid_end+Vector2(0,-1),hinge+Vector2(0,-1),Color("1c3832"),3.2)
		D.line(c,lid_end+Vector2(0,-2),hinge+Vector2(0,-2),Color("7c9470"),1)
		for handle in [0.3,0.7]:
			var p := lid_end.lerp(hinge,handle)
			D.line(c,p+Vector2(0,-2),p+Vector2(7,-2),Color("9fa985"),0.7)
	else:
		D.gradient(c,Rect2(22,-39,62,37),Color("517d54"),Color("31523e"))
		D.rect(c,19,-41,68,3,Color("7b9470"))
		D.rect(c,21,-37,64,1,Color("263e33"))
		for rib in 4:
			D.rect(c,28+rib*15,-32,2,26,Color("385f43"))
			D.line(c,Vector2(28+rib*15,-32),Vector2(28+rib*15,-7),Color("668963"),0.5)
		D.rect(c,42,-31,24,13,Color("c3bea0"))
		D.rect(c,44,-29,20,9,Color("dad0ad"))
		D.line(c,Vector2(47,-24),Vector2(60,-24),Color("4d6652"),1.3)
		for chip in 7:
			D.rect(c,26+chip*8,-10+(chip%3)*2,2,0.7,Color("a78b60"))
		for wheel in [29,77]:
			c.draw_circle(Vector2(wheel,-1),2.4,Color("1c3031"))
			D.rect(c,wheel-2,-5,4,3,Color("566d58"))

static func foreground(c: CanvasItem, name: String, t: float, clock: float, pose: Dictionary) -> void:
	match name:
		"bike_ride","bike_hit","bike_wipeout","bike_win":
			BicycleArt.foreground(c,name,t,clock,pose)
		"box_enter","box_exit":
			BoxArt.foreground(c,name,t,clock,pose)
		"rummage":
			D.gradient(c,Rect2(23,-25,19,25),Color("667b70"),Color("3d5652"))
			for rib in 4:
				D.line(c,Vector2(26+rib*4,-24),Vector2(27+rib*3.5,-3),Color("8b9985"),0.6)
			D.line(c,Vector2(22,-26),Vector2(43,-26),Color("aab096"),1)
			if t>0.25 and t<0.75:
				var flutter := sin(clock*17)
				shape(c,[Vector2(34,-29),Vector2(39,-32-flutter*2),Vector2(43,-28),Vector2(38,-26)],Color("c3bf99"))
		"shop_enter":
			if t>0.36:
				D.rect(c,22,-2,62,80,Color("314245"))
				dumpster(c,t,true)
			else:
				# The body is behind Larry on approach, preserving the climbing silhouette.
				D.line(c,Vector2(22,-41),Vector2(87,-41),Color("7b9470"),1)
		"sewer_enter":
			if t>0.47:
				D.rect(c,30,0,43,78,Color("314245"))
			D.line(c,Vector2(33,0),Vector2(37,2),Color("8d9481"),0.8)
			D.line(c,Vector2(37,2),Vector2(64,2),Color("687b71"),0.8)
		"hydrant":
			var stream: float = pose.get("stream",0.0)
			if stream>0.01:
				var start := hydrant_stream_start(pose)
				var end: Vector2 = pose.get("stream_end",Vector2(46,-5))
				var previous := start
				for segment in range(1,23):
					var u := segment/22.0
					var point := start.lerp(end,u)+Vector2(0,-11*sin(u*PI))
					point.y += sin(clock*11+u*8)*0.25
					D.line(c,previous,point,Color(Color("d4c780"),stream*0.7),0.55)
					previous = point
				for drop in 3:
					var phase := fposmod(clock*4+drop*0.3,1)
					c.draw_circle(Vector2(46+phase*3,-5+phase*4),0.35,Color(Color("d4c780"),stream*(1-phase)*0.7))
		"arrest":
			if t>0.56:
				var hand := PoseRig.stage_point(pose,pose.front_hand)
				c.draw_arc(hand,2,0,TAU,12,Color("b8c7be"),0.65,true)
				D.line(c,hand,PoseRig.stage_point(pose,pose.back_hand),Color("c8d0bf"),0.6)
	if name in ["jab_1","jab_2","kick"] and t>0.30 and t<0.55:
		var tip: Vector2 = pose.right_foot if name=="kick" else (pose.back_hand if name=="jab_2" else pose.front_hand)
		var strength := sin((t-0.3)/0.25*PI)
		D.line(c,tip+Vector2(-7,-2),tip+Vector2(-2,-3),Color(Color("d9debd"),strength*0.45),0.5)
		D.line(c,tip+Vector2(-9,1),tip+Vector2(-3,1),Color(Color("d9debd"),strength*0.3),0.5)
	if name=="take_hit" and t>0.06 and t<0.25:
		for ray in 5:
			var direction := Vector2.from_angle(ray*TAU/5)
			D.line(c,Vector2(9,-36)+direction*3,Vector2(9,-36)+direction*6,Color("d8d4a9"),0.8)
	if (name=="knockdown" and t>0.22 and t<0.40) or (name=="dodge_roll" and t>0.6 and t<0.88):
		var dust := (t-0.22)/0.18 if name=="knockdown" else (t-0.6)/0.28
		var x: float = -20 if name=="knockdown" else pose.travel-10
		for mote in 6:
			c.draw_circle(Vector2(x+(mote-2.5)*(2+dust*3),-1-dust*(2+mote%3)),0.8,Color(Color("9a9d81"),(1-dust)*0.6))
