extends RefCounted

# Cardboard shelter clips use the same fixed-length rig as combat. Travel is
# separate from the crawl, so planted hands can support Larry's weight.
const K = preload("res://city/pose_keys.gd")

# Grow the carton around its grounded entrance, without scaling Larry or his
# crawl. Art and the moving hand grip share this same shelter transform.
const BOX_SCALE = Vector2(1.08,1.16)

static func box_transform() -> Transform2D:
	return Transform2D(Vector2(BOX_SCALE.x,0),Vector2(0,BOX_SCALE.y),Vector2(28*(1-BOX_SCALE.x),0))

static func crawl(values: Dictionary = {}) -> Dictionary:
	var pose := {"body_y":10.0,"pelvis_shift":-8.0,"torso_angle":1.0,
		"front_hand":Vector2(13.5,-2),"back_hand":Vector2(1,-6),
		"left_foot":Vector2(-17,-2),"right_foot":Vector2(-13,-2),
		"head_offset":Vector2(0,0.5),"secondary":0.25}
	pose.merge(values,true)
	return pose

static func frames(name: String) -> Array:
	match name:
		"box_enter":
			return [K.key(0),
				K.key(0.10,{"offset":Vector2(8,0),"body_y":3,"pelvis_shift":-3,"torso_angle":0.22,"front_hand":Vector2(11,-17),"back_hand":Vector2(-3,-20),"left_foot":Vector2(-7,-2),"right_foot":Vector2(4,-4)}),
				K.key(0.15,{"offset":Vector2(12,0),"body_y":6,"pelvis_shift":-4,"torso_angle":0.5,"front_hand":Vector2(18,-27),"back_hand":Vector2(0,-15),"left_foot":Vector2(-10,-2),"right_foot":Vector2(-1,-2)}),
				K.key(0.21,{"offset":Vector2(16,0),"body_y":9,"pelvis_shift":-6,"torso_angle":0.8,"front_hand":Vector2(7,-31),"back_hand":Vector2(1,-9),"left_foot":Vector2(-13,-2),"right_foot":Vector2(-5,-2),"head_offset":Vector2(0,0.5)}),
				K.key(0.27,crawl({"offset":Vector2(20,0),"front_hand":Vector2(18,-17)})),
				K.key(0.32,crawl({"offset":Vector2(24,0)})),
				K.key(0.76,crawl({"offset":Vector2(58,0),"flow":true})),
				K.key(0.90,crawl({"offset":Vector2(68,0),"left_foot":Vector2(-7,-6),"right_foot":Vector2(-5,-8),"opacity":1.0,"blink":true})),
				K.key(0.95,crawl({"offset":Vector2(70,0),"left_foot":Vector2(-7,-6),"right_foot":Vector2(-5,-8),"opacity":1.0,"blink":true})),
				K.key(1,crawl({"offset":Vector2(70,0),"left_foot":Vector2(-7,-6),"right_foot":Vector2(-5,-8),"opacity":0.0,"blink":true}))]
		"box_exit":
			return [K.key(0,crawl({"offset":Vector2(70,0),"opacity":0.0,"blink":true,"left_foot":Vector2(-11,-2),"right_foot":Vector2(-9,-2)})),
				K.key(0.10,crawl({"offset":Vector2(65,0),"opacity":1.0,"blink":true})),
				K.key(0.42,crawl({"offset":Vector2(27,0),"blink":false,"flow":true})),
				K.key(0.52,crawl({"offset":Vector2(12,0),"body_y":11,"pelvis_shift":-7,"torso_angle":0.78,"front_hand":Vector2(12,-2),"back_hand":Vector2(-3,-10),"left_foot":Vector2(-13,-2),"right_foot":Vector2(-4,-2)})),
				# He tries to stand before finding his balance, then pitches forward.
				K.key(0.59,{"offset":Vector2(7,0),"body_y":3,"pelvis_shift":-2,"torso_angle":0.10,"front_hand":Vector2(10,-20),"back_hand":Vector2(-7,-25),"left_foot":Vector2(-7,-2),"right_foot":Vector2(3,-2),"secondary":-0.6}),
				K.key(0.65,{"offset":Vector2(1,0),"body_y":4,"pelvis_shift":2,"torso_angle":0.45,"front_hand":Vector2(18,-17),"back_hand":Vector2(-9,-28),"left_foot":Vector2(-7,-5),"right_foot":Vector2(9,-6),"head_offset":Vector2(1,1),"secondary":0.5}),
				K.key(0.70,{"offset":Vector2(-6,0),"body_y":10,"pelvis_shift":3,"torso_angle":0.85,"front_hand":Vector2(20,-2),"back_hand":Vector2(-3,-23),"left_foot":Vector2(-5,-2),"right_foot":Vector2(14,-2),"head_offset":Vector2(1,1),"secondary":1.2,"blink":true}),
				K.key(0.73,{"offset":Vector2(-5,0),"body_y":10,"pelvis_shift":3,"torso_angle":0.85,"front_hand":Vector2(21,-2),"back_hand":Vector2(-3,-23),"left_foot":Vector2(-4,-2),"right_foot":Vector2(15,-2),"head_offset":Vector2(1,1),"secondary":0.6}),
				K.key(0.78,{"offset":Vector2(-3,0),"body_y":8,"pelvis_shift":2,"torso_angle":0.50,"front_hand":Vector2(18,-10),"back_hand":Vector2(-7,-29),"left_foot":Vector2(-2,-2),"right_foot":Vector2(17,-2),"head_offset":Vector2(-1,0.6),"secondary":-0.8}),
				K.key(0.82,{"body_y":4,"torso_angle":0.15,"front_hand":Vector2(17,-22),"back_hand":Vector2(-13,-32),"left_foot":Vector2(1,-2),"right_foot":Vector2(10,-6),"head_offset":Vector2(-1,0.4),"secondary":-0.4}),
				K.key(0.86,{"body_y":1,"torso_angle":-0.12,"front_hand":Vector2(18,-30),"back_hand":Vector2(-17,-32),"left_foot":Vector2(1,-2),"right_foot":Vector2(3,-2),"head_offset":Vector2(-1,-0.5),"secondary":0.6}),
				K.key(0.89,{"body_y":2,"lean":0.8,"torso_angle":0.10,"front_hand":Vector2(15,-28),"back_hand":Vector2(-14,-30),"left_foot":Vector2(-1,-4),"right_foot":Vector2(3,-2),"head_offset":Vector2(0.5,0.4),"secondary":-0.4}),
				K.key(0.92,{"body_y":2,"lean":0.6,"torso_angle":0.10,"front_hand":Vector2(13,-28),"back_hand":Vector2(-12,-30),"left_foot":Vector2(-3,-2),"right_foot":Vector2(3,-2),"head_offset":Vector2(0.5,0.4),"secondary":-0.4}),
				K.key(0.97,{"body_y":-0.4,"torso_angle":-0.03,"front_hand":Vector2(10,-22),"back_hand":Vector2(-7,-22),"secondary":0.15}),K.key(1)]
	return []

static func local_layout(name: String, t: float) -> Dictionary:
	var opening: float
	if name=="box_exit":
		opening = smoothstep(0.0,0.14,t)*(1-smoothstep(0.72,0.86,t))
	else:
		opening = smoothstep(0.12,0.25,t)*(1-smoothstep(0.86,1.0,t))
	var tip := Vector2(18,-24).lerp(Vector2(16,-34),opening)
	return {"hinge":Vector2(28,-29),"flap_tip":tip,"grip":Vector2(28,-29).lerp(tip,0.32),"mouth":Rect2(28,-30,30,29),"opening":opening}

static func layout(name: String, t: float) -> Dictionary:
	var result := local_layout(name,t)
	var transform := box_transform()
	for point in ["hinge","flap_tip","grip"]:
		result[point] = transform*result[point]
	result.mouth = transform*result.mouth
	return result

static func crawl_contact(distance: float, base_x: float, base_y: float, phase_offset: float, lift: float) -> Vector2:
	var phase := fposmod(distance/(6.0/0.72)+phase_offset,1.0)
	if phase<0.72:
		return Vector2(base_x+lerpf(3,-3,phase/0.72),base_y)
	var swing := (phase-0.72)/0.28
	return Vector2(base_x+lerpf(-3,3,swing),base_y-lift*sin(swing*PI))

static func apply(name: String, t: float, source: Dictionary) -> Dictionary:
	if name not in ["box_enter","box_exit"]:
		return source
	var pose := source.duplicate()
	var distance: float = pose.offset.x-24.0
	var crawl_weight := smoothstep(0.27,0.34,t)*(1-smoothstep(0.76,0.86,t))
	if name=="box_exit":
		pose["body_facing"] = -1.0
		distance = 65.0-pose.offset.x
		crawl_weight = smoothstep(0.10,0.15,t)*(1-smoothstep(0.42,0.52,t))
	if crawl_weight>0:
		pose.front_hand = pose.front_hand.lerp(crawl_contact(distance,13.5,-2,0,3),crawl_weight)
		pose.back_hand = pose.back_hand.lerp(crawl_contact(distance,1,-6,0.5,2),crawl_weight)
		pose.right_foot = pose.right_foot.lerp(crawl_contact(distance,-13,-2,0.5,1.5),crawl_weight)
		pose.left_foot = pose.left_foot.lerp(crawl_contact(distance,-17,-2,0,1.5),crawl_weight)
		pose.secondary += 0.2*sin(distance*TAU/(6.0/0.72))*crawl_weight
	if name=="box_exit":
		var brace := smoothstep(0.67,0.70,t)*(1-smoothstep(0.73,0.76,t))
		var anchor := Vector2(-26,-2)
		var local_anchor: Vector2 = Vector2(pose.offset.x-anchor.x,anchor.y)
		pose.front_hand = pose.front_hand.lerp(local_anchor,brace)
		pose["brace_anchor"] = anchor
		pose["brace_weight"] = brace
	if name=="box_enter":
		var grip := smoothstep(0.15,0.21,t)*(1-smoothstep(0.23,0.30,t))
		var anchor: Vector2 = layout(name,t).grip
		pose.front_hand = pose.front_hand.lerp(anchor-pose.offset,grip)
		pose.front_hand.x += 5*K.arc(t,0.23,0.32)*(1-grip)
		if grip>0.999:
			pose["hand_anchor"] = anchor
		if t<0.21:
			var root_x: float = pose.offset.x
			pose.left_foot = Vector2(lerpf(-3,3,smoothstep(0.10,0.21,t))-root_x,-2-2.5*sin(clampf((t-0.10)/0.11,0,1)*PI))
			pose.right_foot = Vector2(lerpf(3,11,smoothstep(0.0,0.10,t))-root_x,-2-3*sin(clampf(t/0.10,0,1)*PI))
	return pose



