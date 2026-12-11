extends RefCounted

const Rig = preload("res://city/larry_rig.gd")

# A body turn is independent of root travel and the surrounding props.
static func body_transform(pose: Dictionary, facing: int = 1) -> Transform2D:
	var offset: Vector2 = pose.get("offset",Vector2.ZERO)
	var pivot: Vector2 = pose.get("pivot",Vector2.ZERO)
	var angle: float = pose.get("rotation",0.0)
	var body_facing: float = pose.get("body_facing",1.0)
	var stage := Transform2D(Vector2(facing,0),Vector2(0,1),Vector2.ZERO)
	var body := Transform2D(Vector2(body_facing,0),Vector2(0,1),offset)
	return stage*body*Transform2D(angle,pivot-pivot.rotated(angle))

static func stage_point(pose: Dictionary, point: Vector2, facing: int = 1) -> Vector2:
	return body_transform(pose,facing)*point

static func torso_origin(pose: Dictionary) -> Vector2:
	var lean: float = pose.get("lean",0.0)
	var y: float = pose.get("body_y",0.0)
	var waist := Vector2(lean+pose.get("pelvis_shift",0.0),Rig.HIP_Y+y)
	return waist+Vector2(0,Rig.TORSO_Y-Rig.HIP_Y).rotated(pose.get("torso_angle",0.0))

static func retarget(pose: Dictionary) -> Dictionary:
	var result := pose.duplicate()
	result["body_y"] = pose.get("body_y",0.0)*1.4
	for field in ["front_hand","back_hand","front_elbow","back_elbow"]:
		if result.has(field):
			var point: Vector2 = result[field]
			point.y -= lerpf(7.5,14.0,clampf((-point.y-11)/10.0,0,1))
			result[field] = point
	if result.get("pivot",Vector2.ZERO)!=Vector2.ZERO:
		result.pivot.y *= 1.65
	return result

static func fit(pose: Dictionary) -> Dictionary:
	if pose.get("_rigged",false):
		return pose
	var result := pose.duplicate()
	var lean: float = result.get("lean",0.0)
	var y: float = result.get("body_y",0.0)
	var torso := torso_origin(result)
	var angle: float = result.get("torso_angle",0.0)
	var hip := Vector2(lean+result.get("pelvis_shift",0.0),Rig.HIP_Y+y)
	var front_shoulder := torso+Vector2(4.5,-1).rotated(angle)
	var back_shoulder := torso+Vector2(-4+result.get("shoulder_turn",0.0),-1).rotated(angle)
	var swing: float = result.get("swing",0.0)
	var front_target: Vector2 = result.get("front_hand",torso+Vector2(6+swing*0.5,15.8))
	var back_target: Vector2 = result.get("back_hand",torso+Vector2(-5-swing*0.3,15))
	# Bend sides are defined relative to each limb's axis. Positional hints can
	# cross that axis and suddenly flip a joint to the other solution.
	var front_axis := front_shoulder.direction_to(front_target)
	var back_axis := back_shoulder.direction_to(back_target)
	var front_pole := front_shoulder+front_axis.orthogonal()*-10
	var back_pole := back_shoulder+back_axis.orthogonal()*-10
	if result.has("back_pole"):
		back_pole = result.back_pole
	var front := Rig.arm(front_shoulder,front_target,front_pole)
	var back := Rig.arm(back_shoulder,back_target,back_pole)
	var front_hip := hip+Vector2(2,0)
	var back_hip := hip+Vector2(-2,0)
	var front_foot: Vector2 = result.get("right_foot",Vector2(3,-2))
	var back_foot: Vector2 = result.get("left_foot",Vector2(-3,-2))
	var front_ankle := front_foot+Vector2(0,-1)
	var back_ankle := back_foot+Vector2(0,-1)
	var front_leg := Rig.leg(front_hip,front_ankle,front_hip+front_hip.direction_to(front_ankle).orthogonal()*10)
	var back_leg := Rig.leg(back_hip,back_ankle,back_hip+back_hip.direction_to(back_ankle).orthogonal()*10)
	result.merge({"torso":torso,"hip":hip,"front_shoulder":front_shoulder,"back_shoulder":back_shoulder,
		"front_elbow":front.joint,"back_elbow":back.joint,"front_hand":front.end,"back_hand":back.end,
		"front_hip":front_hip,"back_hip":back_hip,"front_knee":front_leg.joint,"back_knee":back_leg.joint,
		"right_foot":front_leg.end+Vector2(0,1),"left_foot":back_leg.end+Vector2(0,1),
		"front_reach_error":front.reach_error,"back_reach_error":back.reach_error,
		"front_foot_reach_error":front_leg.reach_error,"back_foot_reach_error":back_leg.reach_error,"_rigged":true},true)
	return result
