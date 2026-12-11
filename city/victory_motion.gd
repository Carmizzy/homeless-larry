extends RefCounted

const Keys = preload("res://city/pose_keys.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const Rig = preload("res://city/larry_rig.gd")
const DURATION := 3.2

static func pose(seconds: float) -> Dictionary:
	var t := clampf(seconds/DURATION,0,1)
	var result := Keys.REST.duplicate()
	var rest := PoseRig.fit(Keys.REST)
	var windup := Keys.arc(t,0,0.26)
	var flight := Keys.arc(t,0.29,0.52)
	var landing := Keys.arc(t,0.52,0.70)
	var sway := Keys.arc(t,0.58,0.86)-0.65*Keys.arc(t,0.76,1.0)
	var front_raise := smoothstep(0.04,0.23,t)*(1-smoothstep(0.73,1.0,t))
	var rear_raise := smoothstep(0.16,0.35,t)*(1-smoothstep(0.68,0.96,t))
	var pump := Keys.arc(t,0.19,0.40)+0.65*Keys.arc(t,0.55,0.77)
	result.body_y = 2.5*windup+3.8*landing
	result.lean = -0.8*windup+0.9*sway
	result.pelvis_shift = -0.6*result.lean
	result.torso_angle = 0.06*windup-0.10*front_raise+0.14*sway
	result.offset.y = -6.5*flight
	result.left_foot = Vector2(-3,-2).lerp(Vector2(-4,-5.5),flight)
	result.right_foot = Vector2(3,-2).lerp(Vector2(4,-7),flight)
	result.head_offset = Vector2(-0.45*Keys.arc(t,0.22,0.51)+0.6*sway,0.35*landing)
	result.secondary = 0.8*Keys.arc(t,0.34,0.64)-0.65*Keys.arc(t,0.60,0.92)
	result.blink = t>0.32 and t<0.48
	result["smile_strength"] = front_raise
	result["victory_weight"] = maxf(front_raise,rear_raise)
	var torso := PoseRig.torso_origin(result)
	for rear in [false,true]:
		var prefix := "back" if rear else "front"
		var upper: float = (rest[prefix+"_elbow"]-rest[prefix+"_shoulder"]).angle()
		var lower: float = (rest[prefix+"_hand"]-rest[prefix+"_elbow"]).angle()
		var raised := rear_raise if rear else front_raise
		# The rear fist takes the outside arc; the front fist punches upward.
		# Preserve a bent elbow throughout instead of stretching a wrist target.
		upper = lerpf(upper,4.20 if rear else -0.65-0.20*pump,raised)
		lower = lerpf(lower,3.40 if rear else -1.55-0.32*pump,raised)
		var shoulder := torso+Vector2(-4 if rear else 4.5,-1).rotated(result.torso_angle)
		var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		result[prefix+"_hand"] = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	return PoseRig.fit(result)
