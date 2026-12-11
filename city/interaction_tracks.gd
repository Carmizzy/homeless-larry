extends RefCounted

const K = preload("res://city/pose_keys.gd")

static func frames(name: String) -> Array:
	match name:
		"rummage":
			return [K.key(0),
				K.key(0.10,{"body_y":1,"lean":1,"pelvis_shift":-2,"torso_angle":0.24,"front_hand":Vector2(16,-27),"back_hand":Vector2(1,-24)}),
				K.key(0.19,{"body_y":3,"lean":2,"pelvis_shift":-4,"torso_angle":0.50,"front_hand":Vector2(24,-26),"back_hand":Vector2(17,-27),"head_offset":Vector2(1,0.5)}),
				K.key(0.65,{"body_y":3,"lean":2,"pelvis_shift":-4,"torso_angle":0.50,"front_hand":Vector2(24,-27),"back_hand":Vector2(17,-27),"head_offset":Vector2(1,0.5)}),
				K.key(0.77,{"lean":1,"pelvis_shift":-1,"torso_angle":0.12,"front_hand":Vector2(12,-39),"back_hand":Vector2(-4,-22),"head_offset":Vector2(1,1),"secondary":0.3}),
				K.key(0.86,{"lean":1,"pelvis_shift":-1,"torso_angle":0.12,"front_hand":Vector2(12,-39),"back_hand":Vector2(-4,-22),"head_offset":Vector2(1,1)}),
				K.key(0.95,{"body_y":1,"front_hand":Vector2(8,-24),"back_hand":Vector2(-5,-21)}),K.key(1)]
		"shop_enter":
			return [K.key(0),
				K.key(0.10,{"offset":Vector2(17,0),"body_y":2.8,"lean":2,"pelvis_shift":-2,"torso_angle":0.05,"front_hand":Vector2(15,-39),"back_hand":Vector2(0,-28),"left_foot":Vector2(-10,-2),"right_foot":Vector2(3,-5)}),
				K.key(0.18,{"offset":Vector2(29,-3),"body_y":2.2,"lean":3,"pelvis_shift":-2,"torso_angle":0.10,"front_hand":Vector2(16,-43),"back_hand":Vector2(5,-39),"left_foot":Vector2(-8,-1),"right_foot":Vector2(4,-7)}),
				K.key(0.31,{"offset":Vector2(35,-20),"body_y":2.5,"lean":2,"pelvis_shift":-2,"torso_angle":0.18,"front_hand":Vector2(14,-40),"back_hand":Vector2(-1,-22),"left_foot":Vector2(-7,0),"right_foot":Vector2(7,-6),"secondary":-0.4}),
				K.key(0.40,{"offset":Vector2(44,-31),"body_y":10,"pelvis_shift":-4,"torso_angle":0.25,"front_hand":Vector2(12,-39),"back_hand":Vector2(3,-11),"left_foot":Vector2(-7,-2),"right_foot":Vector2(7,-9),"secondary":0.8}),
				K.key(0.46,{"offset":Vector2(49,-35),"body_y":13,"pelvis_shift":-4,"torso_angle":0.30,"front_hand":Vector2(15,-7),"back_hand":Vector2(-1,-7),"left_foot":Vector2(-7,-6),"right_foot":Vector2(7,-8)}),
				K.key(0.54,{"offset":Vector2(51,-34),"body_y":14,"pelvis_shift":-4,"torso_angle":0.35,"front_hand":Vector2(12,-8),"back_hand":Vector2(-4,-8),"left_foot":Vector2(-8,-8),"right_foot":Vector2(5,-8),"secondary":0.5}),
				K.key(0.66,{"offset":Vector2(52,-36),"body_y":11,"pelvis_shift":-4,"torso_angle":0.40,"front_hand":Vector2(11,-6),"back_hand":Vector2(-8,-17),"left_foot":Vector2(-5,-12),"right_foot":Vector2(5,-14)}),
				K.key(0.80,{"offset":Vector2(52,-7),"body_y":3,"pelvis_shift":-3,"torso_angle":0.15,"front_hand":Vector2(11,-35),"back_hand":Vector2(-7,-23),"left_foot":Vector2(-4,-13),"right_foot":Vector2(4,-8),"secondary":0.7}),
				K.key(0.91,{"offset":Vector2(52,15),"front_hand":Vector2(8,-30),"back_hand":Vector2(-6,-28),"opacity":0.45}),
				K.key(1,{"offset":Vector2(52,29),"front_hand":Vector2(8,-30),"back_hand":Vector2(-6,-28),"opacity":0.0})]
		"sewer_enter":
			return [K.key(0),
				K.key(0.10,{"offset":Vector2(8,0),"body_y":4,"lean":2,"pelvis_shift":-3,"torso_angle":0.45,"front_hand":Vector2(13,-20),"back_hand":Vector2(2,-19),"left_foot":Vector2(-7,-2),"right_foot":Vector2(3,-5),"head_offset":Vector2(1,0)}),
				K.key(0.19,{"offset":Vector2(21,0),"body_y":10,"lean":3,"pelvis_shift":-6,"torso_angle":1.0,"front_hand":Vector2(14,-3),"back_hand":Vector2(7,-10),"left_foot":Vector2(-3,-2),"right_foot":Vector2(8,-2),"head_offset":Vector2(1,1)}),
				K.key(0.30,{"offset":Vector2(36,0),"body_y":10,"lean":3,"pelvis_shift":-7,"torso_angle":0.90,"front_hand":Vector2(19,-11),"back_hand":Vector2(4,-12),"left_foot":Vector2(-2,-2),"right_foot":Vector2(8,-2),"secondary":-0.4}),
				K.key(0.43,{"offset":Vector2(47,0),"body_y":11,"lean":2,"pelvis_shift":-7,"torso_angle":0.70,"front_hand":Vector2(22,-19),"back_hand":Vector2(3,-12),"left_foot":Vector2(-1,-2),"right_foot":Vector2(9,-2)}),
				K.key(0.54,{"offset":Vector2(50,3),"body_y":12,"pelvis_shift":-6,"torso_angle":0.80,"front_hand":Vector2(12,-4),"back_hand":Vector2(-2,-13),"left_foot":Vector2(-1,-8),"right_foot":Vector2(8,-2),"secondary":0.5}),
				K.key(0.66,{"offset":Vector2(50,12),"body_y":9,"pelvis_shift":-6,"torso_angle":0.50,"front_hand":Vector2(12,-13),"back_hand":Vector2(-6,-13),"left_foot":Vector2(-4,-5),"right_foot":Vector2(5,-13)}),
				K.key(0.76,{"offset":Vector2(50,23),"body_y":3,"pelvis_shift":-4,"torso_angle":0.25,"front_hand":Vector2(12,-24),"back_hand":Vector2(-6,-24),"left_foot":Vector2(-5,-14),"right_foot":Vector2(4,-5)}),
				K.key(0.87,{"offset":Vector2(50,35),"pelvis_shift":-1,"torso_angle":0.05,"front_hand":Vector2(9,-29),"back_hand":Vector2(-7,-27),"left_foot":Vector2(-4,-5),"right_foot":Vector2(4,-14),"opacity":0.70}),
				K.key(1,{"offset":Vector2(50,49),"front_hand":Vector2(8,-29),"back_hand":Vector2(-6,-27),"opacity":0.0})]
		"hydrant":
			return [K.key(0),
				K.key(0.16,{"lean":1.5,"pelvis_shift":-2,"torso_angle":0.07,"front_hand":Vector2(5,-21),"back_hand":Vector2(-4,-22),"left_foot":Vector2(-6,-2),"right_foot":Vector2(5,-2),"head_offset":Vector2(1,1)}),
				K.key(0.25,{"lean":1.5,"pelvis_shift":-2,"torso_angle":0.07,"front_hand":Vector2(5,-21),"back_hand":Vector2(-4,-22),"left_foot":Vector2(-6,-2),"right_foot":Vector2(5,-2),"head_offset":Vector2(1,1),"stream":1.0}),
				K.key(0.71,{"lean":1.5,"pelvis_shift":-2,"torso_angle":0.07,"front_hand":Vector2(5,-21),"back_hand":Vector2(-4,-22),"left_foot":Vector2(-6,-2),"right_foot":Vector2(5,-2),"head_offset":Vector2(1,1),"stream":1.0}),
				K.key(0.78,{"lean":1,"pelvis_shift":-1,"torso_angle":0.04,"front_hand":Vector2(5,-21),"back_hand":Vector2(-4,-22),"left_foot":Vector2(-6,-2),"right_foot":Vector2(5,-2),"stream":0.0}),
				K.key(0.85,{"body_y":0.2,"lean":0.5,"front_hand":Vector2(6,-22),"back_hand":Vector2(-5,-21),"left_foot":Vector2(-6,-2),"right_foot":Vector2(5,-2),"secondary":0.5}),
				K.key(0.94,{"body_y":1.5,"lean":-0.7,"front_hand":Vector2(7,-20),"back_hand":Vector2(-5,-21),"secondary":-0.3}),K.key(1,{"offset":Vector2(-8,0)})]
	return []

static func shop_lid(t: float) -> Dictionary:
	var opening := smoothstep(0.12,0.50,t)*(1-smoothstep(0.84,0.99,t))
	var hinge := Vector2(83,-44)
	var angle := opening*0.88
	return {"hinge":hinge,"tip":hinge+Vector2(-63,0).rotated(angle),"grip":hinge+Vector2(-37.8,0).rotated(angle)}

static func sewer_cover(t: float) -> Dictionary:
	var opening := smoothstep(0.15,0.43,t)*(1-smoothstep(0.87,1.0,t))
	var center := Vector2(50+opening*29,-opening*12)
	var angle := opening*0.65
	return {"center":center,"angle":angle,"grip":center+Vector2(-12,0).rotated(angle)}

static func ground_step(distance: float, start_x: float, delay: float) -> Vector2:
	var advance := maxf(0,distance-delay)
	var cycle := floorf(advance/12)
	var phase := fposmod(advance,12)
	return Vector2(start_x+cycle*12+12*smoothstep(0,6,phase),-2-3*K.arc(phase,0,6))

static func apply(name: String, t: float, source: Dictionary) -> Dictionary:
	var pose := source.duplicate()
	match name:
		"rummage":
			pose.offset.x = 8*smoothstep(0.0,0.18,t)*(1-smoothstep(0.86,1.0,t))
			var root_x: float = pose.offset.x
			var left_world := -3.0+8*smoothstep(0.10,0.18,t)-8*smoothstep(0.94,1.0,t)
			var right_world := 3.0+8*smoothstep(0.0,0.10,t)-8*smoothstep(0.86,0.94,t)
			var left_lift := sin(clampf((t-0.10)/0.08,0,1)*PI)*2.5+sin(clampf((t-0.94)/0.06,0,1)*PI)*2.5
			var right_lift := sin(clampf(t/0.10,0,1)*PI)*3+sin(clampf((t-0.86)/0.08,0,1)*PI)*3
			pose.left_foot = Vector2(left_world-root_x,-2-left_lift)
			pose.right_foot = Vector2(right_world-root_x,-2-right_lift)
			var hand_keys := [K.key(0.19,{"front_hand":Vector2(32,-26)}),K.key(0.25,{"front_hand":Vector2(33,-29)}),K.key(0.34,{"front_hand":Vector2(31,-20)}),K.key(0.42,{"front_hand":Vector2(33,-30)}),K.key(0.53,{"front_hand":Vector2(31,-21)}),K.key(0.62,{"front_hand":Vector2(33,-30)}),K.key(0.66,{"front_hand":Vector2(31,-29)})]
			var contact := smoothstep(0.10,0.19,t)*(1-smoothstep(0.66,0.75,t))
			var reach: Vector2 = K.sample(clampf(t,0.19,0.66),hand_keys).front_hand
			pose.front_hand = pose.front_hand.lerp(reach-pose.offset,contact)
			pose.back_hand = pose.back_hand.lerp(Vector2(25,-27)-pose.offset,contact)
			var stir := sin((t-0.19)*TAU*4.4)*contact
			pose.secondary += stir*0.35
			pose.head_offset.y += stir*0.35
		"shop_enter":
			if t<0.18:
				var climb := smoothstep(0.10,0.18,t)
				pose.left_foot = (ground_step(pose.offset.x,-3,6)-pose.offset).lerp(pose.left_foot,climb)
				pose.right_foot = (ground_step(pose.offset.x,3,0)-pose.offset).lerp(pose.right_foot,climb)
			var lid := shop_lid(t)
			var grip := smoothstep(0.10,0.18,t)*(1-smoothstep(0.40,0.46,t))
			pose.front_hand = pose.front_hand.lerp(lid.grip-pose.offset,grip)
			var rim := smoothstep(0.40,0.46,t)*(1-smoothstep(0.75,0.82,t))
			pose.front_hand = pose.front_hand.lerp(Vector2(63,-42)-pose.offset,rim)
			# Round the shoulder while transferring from the lid to the rim.
			pose.front_hand.x += 4*K.arc(t,0.40,0.45)
			var brace := smoothstep(0.15,0.23,t)*(1-smoothstep(0.55,0.62,t))
			var back_anchor := Vector2(lerpf(34,47,smoothstep(0.32,0.41,t)),-42)
			pose.back_hand = pose.back_hand.lerp(back_anchor-pose.offset,brace)
			if grip>0.999 or rim>0.999:
				pose["hand_anchor"] = pose.offset+pose.front_hand
		"sewer_enter":
			if t<0.54:
				var kneel := smoothstep(0.43,0.54,t)
				pose.left_foot = (ground_step(pose.offset.x,-3,6)-pose.offset).lerp(pose.left_foot,kneel)
				pose.right_foot = (ground_step(pose.offset.x,3,0)-pose.offset).lerp(pose.right_foot,kneel)
				pose.left_foot.y -= K.arc(t,0.43,0.54)
				pose.right_foot.y -= 2*K.arc(t,0.43,0.54)
			var cover := sewer_cover(t)
			var grip := smoothstep(0.13,0.19,t)*(1-smoothstep(0.43,0.50,t))
			pose.front_hand = pose.front_hand.lerp(cover.grip-pose.offset,grip)
			var rim := smoothstep(0.46,0.54,t)*(1-smoothstep(0.78,0.86,t))
			pose.front_hand = pose.front_hand.lerp(Vector2(62,-1)-pose.offset,rim)
			var brace := smoothstep(0.56,0.66,t)*(1-smoothstep(0.78,0.86,t))
			pose.back_hand = pose.back_hand.lerp(Vector2(44,-1)-pose.offset,brace)
			if grip>0.999 or rim>0.999:
				pose["hand_anchor"] = pose.offset+pose.front_hand
		"hydrant":
			var approach := 6*smoothstep(0.0,0.16,t)
			pose.offset.x = approach
			if t<0.16:
				var left_world := lerpf(-3,0,smoothstep(0.08,0.16,t))
				var right_world := lerpf(3,11,smoothstep(0.0,0.08,t))
				pose.left_foot = Vector2(left_world-approach,-2-2*sin(clampf((t-0.08)/0.08,0,1)*PI))
				pose.right_foot = Vector2(right_world-approach,-2-3*sin(clampf(t/0.08,0,1)*PI))
				pose.body_y += 0.8*K.arc(t,0.0,0.16)
			if t>0.25 and t<0.71:
				pose.lean += sin(t*TAU*1.5)*0.25
			if t>0.78 and t<0.85:
				var shake := sin((t-0.78)/0.07*TAU*2)*sin((t-0.78)/0.07*PI)
				pose.front_hand.x += shake*0.8
				pose.secondary += shake*0.3
			# Keep the planted stance through the handoff into the exit steps.
			if t>0.85:
				pose.offset.x = 6-8*smoothstep(0.86,1.0,t)
				var left_world := 6+lerpf(-6,-11,smoothstep(0.86,0.94,t))
				var right_world := 6+lerpf(5,-5,smoothstep(0.94,1.0,t))
				pose.left_foot = Vector2(left_world-pose.offset.x,-2-sin(clampf((t-0.86)/0.08,0,1)*PI)*2.5)
				pose.right_foot = Vector2(right_world-pose.offset.x,-2-sin(clampf((t-0.94)/0.06,0,1)*PI)*3)
			pose["stream_origin"] = Vector2(pose.lean+pose.pelvis_shift+6,-19+pose.body_y)
			pose["stream_end"] = Vector2(46,-5)
	return pose
