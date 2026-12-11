extends RefCounted

const D = preload("res://city/detail_art.gd")

static func shape(c: CanvasItem, points: Array, color: Color) -> void:
	var vertices := PackedVector2Array()
	for point in points:
		vertices.append(point)
	c.draw_colored_polygon(vertices,color)

static func limb(c: CanvasItem, a: Vector2, b: Vector2, width: float, color: Color) -> void:
	c.draw_line(a,b,Color("24363b"),width+1,true)
	c.draw_line(a,b,color,width,true)
	c.draw_line(a+Vector2(-0.75,-0.5),b+Vector2(-0.75,-0.5),color.lightened(0.17),0.7,true)

static func jeans(c: CanvasItem, hip: Vector2, knee: Vector2, foot: Vector2, width: float, denim: Color, skin: Color) -> void:
	limb(c,hip,knee,width,denim)
	limb(c,knee,foot+Vector2(0,-1),width-0.4,denim.darkened(0.08))
	# The exposed knees and loose threads follow the leg joints in every pose.
	shape(c,[knee+Vector2(-1.8,-1),knee+Vector2(0,-1.3),knee+Vector2(1.8,-0.6),knee+Vector2(1.4,1.3),knee+Vector2(-1.5,1)],skin)
	D.line(c,knee+Vector2(-1.8,-1.1),knee+Vector2(1.6,-0.7),Color("acb8ac"),0.6)
	D.line(c,knee+Vector2(-1.5,1.2),knee+Vector2(1.4,1.4),Color("7f9b9d"),0.5)
	for thread in 3:
		D.line(c,knee+Vector2(-1.3+thread,0.9),knee+Vector2(-1.6+thread,1.8),Color("b2b9a7"),0.35)
	D.line(c,foot+Vector2(-1.5,-2.0),foot+Vector2(1.5,-1.5),denim.lightened(0.3),0.6)
	D.line(c,foot+Vector2(-1.2,-1.8),foot+Vector2(-1.5,-0.6),Color("a4afa1"),0.4)

static func bare_foot(c: CanvasItem, foot: Vector2, skin: Color) -> void:
	shape(c,[foot+Vector2(-1.8,-1.5),foot+Vector2(0.9,-1.5),foot+Vector2(1.8,-0.4),foot+Vector2(4,0.2),foot+Vector2(4.6,1.1),foot+Vector2(4,1.9),foot+Vector2(-1.7,1.9),foot+Vector2(-2.2,0.7)],skin.darkened(0.18))
	shape(c,[foot+Vector2(-1.3,-1.3),foot+Vector2(0.8,-1.3),foot+Vector2(1.7,-0.1),foot+Vector2(3.9,0.5),foot+Vector2(4,1.2),foot+Vector2(-1.5,1.2)],skin)
	D.line(c,foot+Vector2(-0.9,-0.8),foot+Vector2(0.5,-0.8),skin.lightened(0.16),0.5)
	for toe in 2:
		D.line(c,foot+Vector2(2.4+toe,0.6),foot+Vector2(2.3+toe,1.2),skin.darkened(0.25),0.4)

static func arm(c: CanvasItem, shoulder: Vector2, elbow: Vector2, hand: Vector2, rear: bool) -> void:
	var skin := Color("b7a99d") if rear else Color("d0bdae")
	limb(c,shoulder,elbow,3.1,skin)
	limb(c,elbow,hand,2.7,skin)
	var cuff := shoulder.lerp(elbow,0.45)
	limb(c,shoulder,cuff,3.9,Color("bec5b5") if rear else Color("e0e2d1"))
	c.draw_circle(hand,1.6,skin.lightened(0.06))
	D.line(c,hand+Vector2(-0.6,-0.7),hand+Vector2(0.6,-0.7),skin.lightened(0.18),0.5)

const PoseRig = preload("res://city/pose_rig.gd")

static func draw_pose(c: CanvasItem, facing: int, source: Dictionary) -> void:
	var pose := PoseRig.fit(source)
	var offset: Vector2 = pose.get("offset",Vector2.ZERO)
	var torso_angle: float = pose.get("torso_angle",0.0)
	var body := PoseRig.body_transform(pose,facing)
	var torso := body*Transform2D(torso_angle,pose.torso)
	D.glow(c,Vector2(offset.x*facing,0.5),Vector2(12,2.6),Color("111f28"),0.8)
	c.draw_set_transform_matrix(body)
	jeans(c,pose.back_hip,pose.back_knee,pose.left_foot,3.7,Color("3e6073"),Color("bfb0a2"))
	jeans(c,pose.front_hip,pose.front_knee,pose.right_foot,3.9,Color("577d8c"),Color("dfcdbd"))
	c.draw_set_transform_matrix(body*Transform2D(pose.get("left_foot_angle",0.0),pose.left_foot))
	bare_foot(c,Vector2.ZERO,Color("cbb9aa"))
	c.draw_set_transform_matrix(body*Transform2D(pose.get("right_foot_angle",0.0),pose.right_foot))
	bare_foot(c,Vector2.ZERO,Color("e0cebd"))
	var secondary: float = pose.get("secondary",0.0)
	c.draw_set_transform_matrix(torso*Transform2D(secondary*0.025,Vector2(-secondary*0.2,secondary*0.45)))
	draw_pack(c,secondary)
	c.draw_set_transform_matrix(body)
	arm(c,pose.back_shoulder,pose.back_elbow,pose.back_hand,true)
	c.draw_set_transform_matrix(torso)
	draw_shirt(c,pose.get("secondary",0.0))
	c.draw_set_transform_matrix(body)
	arm(c,pose.front_shoulder,pose.front_elbow,pose.front_hand,false)
	c.draw_set_transform_matrix(torso)
	draw_head(c,pose)
	c.draw_set_transform(Vector2.ZERO)

static func draw(c: CanvasItem, facing: int, body_y: float, left_foot: Vector2, right_foot: Vector2, swing: float, lean: float, blink: bool, secondary: float = 0.0, extra: Dictionary = {}) -> void:
	var pose := {"body_y":body_y,"left_foot":left_foot,"right_foot":right_foot,"swing":swing,"lean":lean,"blink":blink,"secondary":secondary}
	pose.merge(extra,true)
	draw_pose(c,facing,pose)

static func draw_pack(c: CanvasItem, secondary: float) -> void:
	shape(c,[Vector2(-7,-2),Vector2(-10.5,0),Vector2(-10.5,14),Vector2(-7,17),Vector2(-3,14)],Color("263d43"))
	D.gradient(c,Rect2(-9+secondary*0.3,0,5.5,15),Color("68776b"),Color("3e5755"))
	D.rect(c,-9.5,3,5.5,0.6,Color("96a087"))
	D.rect(c,-8.5,7,3.5,5,Color("4d665e"))
	D.line(c,Vector2(-9,7),Vector2(-6,12),Color("899582"))
	D.line(c,Vector2(-9,14),Vector2(-8,16),Color("8d967d"))

static func draw_shirt(c: CanvasItem, secondary: float) -> void:
	D.rect(c,-2.5,-5,5,3.5,Color("cab8aa"))
	shape(c,[Vector2(-5,-3),Vector2(-2.8,-4),Vector2(-1.8,-2.7),Vector2(0.8,-2.7),Vector2(2.4,-4),Vector2(5,-2.5),Vector2(6,13.4),Vector2(4.5,15.4),Vector2(1.8,14.7),Vector2(0.2,16),Vector2(-2,14.7),Vector2(-5.5,15.4),Vector2(-6,10)],Color("a7afa1"))
	D.gradient(c,Rect2(-4,-2.2,8.5,16.4),Color("f2efdf"),Color("c8c8b5"))
	shape(c,[Vector2(-5,-2),Vector2(-3.7,-1),Vector2(-3,11),Vector2(-4.7,14.6),Vector2(-5.5,11)],Color("d6d9c7"))
	D.line(c,Vector2(-2.8,-3.3),Vector2(-1.7,-2.2),Color("fff9e9"),0.7)
	D.line(c,Vector2(-1.7,-2.2),Vector2(1,-2.2),Color("fff9e9"),0.7)
	D.line(c,Vector2(1,-2.2),Vector2(2.4,-3.3),Color("fff9e9"),0.7)
	D.line(c,Vector2(2.7,4),Vector2(3.5,10.5),Color("b1b9a9"),0.6)
	shape(c,[Vector2(-2,3.2),Vector2(1.1,4),Vector2(0.2,4.6),Vector2(-1.7,4.2)],Color("cab8aa"))
	D.line(c,Vector2(-2.1,3),Vector2(1.3,3.8),Color("fff9e9"),0.5)
	shape(c,[Vector2(0,14.4),Vector2(1.4,11.2),Vector2(2.9,14.2),Vector2(2.1,15.4)],Color("d1bfae"))
	shape(c,[Vector2(-5.5,10.4),Vector2(-3.8,11.2),Vector2(-5.1,13.8)],Color("bca99a"))
	shape(c,[Vector2(-2.5,13.9),Vector2(-0.8,14.2),Vector2(-1.8+secondary*0.4,16.1)],Color("e0e0cc"))
	D.line(c,Vector2(1.4,11.1),Vector2(2.1,12.8),Color("fff9e9"),0.45)
	D.line(c,Vector2(-4.6,14.4),Vector2(-4.9,15.9),Color("e9e7d5"),0.4)
	D.line(c,Vector2(-3.7,-3),Vector2(-4.1,9),Color("506658"),1.1)

static func draw_head(c: CanvasItem, pose: Dictionary) -> void:
	var blink: bool = pose.get("blink",false)
	# Bareheaded profile with short unkempt black hair and a black beard.
	var head: Vector2 = Vector2(0,-7)+pose.get("head_offset",Vector2.ZERO)
	shape(c,[head+Vector2(-4,-5),head+Vector2(3,-5),head+Vector2(5,-2),head+Vector2(5,0),head+Vector2(7,1),head+Vector2(5,2),head+Vector2(4,5),head+Vector2(-2,5),head+Vector2(-4,1)],Color("a69a91"))
	D.gradient(c,Rect2(head+Vector2(-2.5,-3.5),Vector2(7,7)),Color("eadbd1"),Color("c7b8ab"))
	D.rect(c,head.x+4,head.y,2,2,Color("efdfd2"))
	c.draw_circle(head+Vector2(-2.5,0),1.5,Color("cbb7a9"))
	D.line(c,head+Vector2(-3,-0.5),head+Vector2(-2,1),Color("a18e84"))
	shape(c,[head+Vector2(-3,0.9),head+Vector2(-0.8,2),head+Vector2(2.6,1.3),head+Vector2(5,2),head+Vector2(4,5.5),head+Vector2(2.2,6.6),head+Vector2(-0.2,5.8),head+Vector2(-3,3)],Color("171d1c"))
	D.line(c,head+Vector2(1.9,1.5),head+Vector2(5,1.9),Color("252b25"),0.9)
	if pose.get("smile_strength",0.0)>0.1:
		D.line(c,head+Vector2(1.9,2.1),head+Vector2(3.2,2.8),Color("e4d3bd"),0.65)
		D.line(c,head+Vector2(3.2,2.8),head+Vector2(4.7,1.9),Color("e4d3bd"),0.65)
	for strand in 8:
		var sx := head.x-2+strand*0.8
		D.line(c,Vector2(sx,head.y+2.8),Vector2(sx-0.5,head.y+4.2+strand%2),Color("333b32") if strand%2 else Color("0e1717"),0.45)
	D.line(c,head+Vector2(2.5,-1.5),head+Vector2(4.5,-1),Color("575a4d"),0.6)
	D.rect(c,head.x+3,head.y-0.5,1.2,0.4 if blink else 1,Color("22383b"))
	shape(c,[head+Vector2(-4.8,-2.4),head+Vector2(-4.7,-4.7),head+Vector2(-3.5,-5),head+Vector2(-3.8,-6.4),head+Vector2(-1.5,-5.9),head+Vector2(-0.6,-6.8),head+Vector2(0.8,-5.8),head+Vector2(2.6,-6.1),head+Vector2(4.2,-4.4),head+Vector2(2.5,-4),head+Vector2(1,-4.8),head+Vector2(-0.2,-3.9),head+Vector2(-2.8,-4),head+Vector2(-3.1,-1.6)],Color("1b2320"))
	D.line(c,head+Vector2(-3.4,-5),head+Vector2(-1.2,-5.4),Color("3b4437"),0.6)
	D.line(c,head+Vector2(-4,-2.7),head+Vector2(-3,1.7),Color("202a23"),1)
