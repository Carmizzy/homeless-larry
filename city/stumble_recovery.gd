extends RefCounted

const Gait = preload("res://city/gait_pose.gd")
const RunStumble = preload("res://city/run_stumble.gd")
const ActionPoses = preload("res://city/action_poses.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const Rig = preload("res://city/larry_rig.gd")
const Keys = preload("res://city/pose_keys.gd")

const STAGGER_DURATION := 3.30
const FALL_DURATION := 4.40
const APPROVED_END := 1.00
const BRAKE_END := 1.20
const BRAKE_POSITION := 105.60
const FALL_START := 1.15
const FALL_END := 3.45
const RESUME_START := 3.80

static func duration(kind: String) -> float:
	return FALL_DURATION if kind=="fall" else STAGGER_DURATION

static func ramp_distance(u: float) -> float:
	# Integral of smoothstep: zero initial speed, full running speed at one.
	u = clampf(u,0,1)
	return u*u*u-0.5*u*u*u*u

static func travel(kind: String, elapsed: float) -> float:
	var t := clampf(elapsed,0,duration(kind))
	if t<=APPROVED_END:
		return Gait.RUN_SPEED*t
	if t<BRAKE_END:
		var u := (t-APPROVED_END)/(BRAKE_END-APPROVED_END)
		return 96.0+Gait.RUN_SPEED*(BRAKE_END-APPROVED_END)*(u-ramp_distance(u))
	if kind=="fall":
		if t<=RESUME_START:
			return BRAKE_POSITION
		var u := (t-RESUME_START)/(FALL_DURATION-RESUME_START)
		return BRAKE_POSITION+Gait.RUN_SPEED*(FALL_DURATION-RESUME_START)*ramp_distance(u)
	# Each 24-unit correction crosses a whole footfall. At every reversal
	# the other foot supports him, instead of swivelling around one ankle.
	if t<1.65:
		return lerpf(BRAKE_POSITION,81.60,smoothstep(BRAKE_END,1.65,t))
	if t<2.05:
		return lerpf(81.60,BRAKE_POSITION,smoothstep(1.65,2.05,t))
	if t<2.40:
		return lerpf(BRAKE_POSITION,81.60,smoothstep(2.05,2.40,t))
	var u := (t-2.40)/(STAGGER_DURATION-2.40)
	return 81.60+Gait.RUN_SPEED*(STAGGER_DURATION-2.40)*ramp_distance(u)

static func approved(elapsed: float, start_phase: float, lead_foot: int) -> Dictionary:
	return PoseRig.fit(RunStumble.apply(Gait.pose(start_phase+elapsed/Gait.period(1),1,1.9),elapsed,lead_foot))

static func fitted_result(source: Dictionary, kind: String, elapsed: float) -> Dictionary:
	var result := PoseRig.fit(source)
	result["travel"] = travel(kind,elapsed)
	result["recovery_kind"] = kind
	result["recovery_t"] = clampf(elapsed/duration(kind),0,1)
	return result

static func pose(kind: String, elapsed: float, start_phase: float, lead_foot: int) -> Dictionary:
	var t := clampf(elapsed,0,duration(kind))
	if t<=APPROVED_END:
		return fitted_result(approved(t,start_phase,lead_foot),kind,t)
	if t>=duration(kind):
		return fitted_result(Gait.pose(start_phase+duration(kind)/Gait.period(1),1,1.9),kind,t)
	if kind=="fall":
		return fitted_result(fall_pose(t,start_phase,lead_foot),kind,t)
	return fitted_result(stagger_pose(t,start_phase,lead_foot),kind,t)

static func stagger_pose(t: float, start_phase: float, lead_foot: int) -> Dictionary:
	# Signed distance drives the legs both ways. During stance local foot
	# speed cancels the physical root speed, including the backward shuffles.
	var phase := start_phase+travel("stagger",t)/Gait.stride(1)
	var base := PoseRig.fit(RunStumble.apply(Gait.pose(phase,1,1.9),t,lead_foot))
	var result := base.duplicate()
	result.erase("_rigged")
	var backward := Keys.arc(t,1.02,1.82)
	var forward := Keys.arc(t,1.55,2.33)
	var second_back := Keys.arc(t,1.98,2.72)
	var regain := Keys.arc(t,2.50,STAGGER_DURATION)
	result.body_y += 0.65*backward+0.90*forward+0.55*second_back+0.25*regain
	result.lean += -backward+1.3*forward-0.8*second_back
	result.pelvis_shift += 0.7*backward-forward+0.6*second_back
	result.torso_angle += -0.48*backward+0.46*forward-0.36*second_back+0.13*regain
	result.head_offset += Vector2(-0.8,0.4)*backward+Vector2(0.9,0.55)*forward+Vector2(-0.5,0.25)*second_back
	result.secondary += 1.2*Keys.arc(t,1.16,2.0)-1.0*Keys.arc(t,1.80,2.60)+0.75*Keys.arc(t,2.25,3.15)
	var torso := PoseRig.torso_origin(result)
	for rear in [false,true]:
		var prefix := "back" if rear else "front"
		var upper: float = (base[prefix+"_elbow"]-base[prefix+"_shoulder"]).angle()
		var lower: float = (base[prefix+"_hand"]-base[prefix+"_elbow"]).angle()
		# The hands react after each change of weight; they never flap in sync.
		var first := Keys.arc(t,1.26 if rear else 1.18,2.08 if rear else 1.95)*0.92
		upper = lerpf(upper,2.80 if rear else -0.30,first)
		lower = lerpf(lower,1.60 if rear else -1.10,first)
		var middle := Keys.arc(t,1.85 if rear else 1.72,2.65 if rear else 2.50)*0.92
		upper = lerpf(upper,3.10 if rear else 0.45,middle)
		lower = lerpf(lower,2.00 if rear else -0.25,middle)
		var last := Keys.arc(t,2.28 if rear else 2.15,3.08 if rear else 2.95)*0.85
		upper = lerpf(upper,2.60 if rear else -0.15,last)
		lower = lerpf(lower,1.40 if rear else -1.00,last)
		var shoulder := torso+Vector2(-4 if rear else 4.5,-1).rotated(result.torso_angle)
		var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		result[prefix+"_hand"] = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	settle_feet(result)
	return PoseRig.fit(result)

static func settle_feet(result: Dictionary) -> void:
	# The early heel pickup descends faster than the decorative toe rotation.
	# Flatten the bare sole before it reaches the street on these slow steps.
	for field in ["left_foot","right_foot"]:
		var lift: float = maxf(0,-2-result[field].y)
		var angle_field := "left_foot_angle" if field=="left_foot" else "right_foot_angle"
		result[angle_field] = result.get(angle_field,0.0)*smoothstep(0.0,0.50,lift)

static func blend_pose(a: Dictionary, b: Dictionary, weight: float) -> Dictionary:
	var u := clampf(weight,0,1)
	if u<=0:
		return a
	if u>=1:
		return b
	var first := PoseRig.fit(a)
	var last := PoseRig.fit(b)
	var result := Keys.REST.duplicate()
	for field in Keys.REST:
		var begin: Variant = first.get(field,Keys.REST[field])
		var end: Variant = last.get(field,Keys.REST[field])
		if begin is Vector2:
			result[field] = begin.lerp(end,u)
		elif begin is float or begin is int:
			result[field] = lerpf(float(begin),float(end),u)
		else:
			result[field] = begin if u<0.5 else end
	# Blend the arm angles, then reconstruct the hands at their new shoulders.
	# Straight wrist interpolation can collapse the elbow across its pole.
	var torso := PoseRig.torso_origin(result)
	for rear in [false,true]:
		var prefix := "back" if rear else "front"
		var upper_a: float = (first[prefix+"_elbow"]-first[prefix+"_shoulder"]).angle()
		var upper_b: float = (last[prefix+"_elbow"]-last[prefix+"_shoulder"]).angle()
		var lower_a: float = (first[prefix+"_hand"]-first[prefix+"_elbow"]).angle()
		var lower_b: float = (last[prefix+"_hand"]-last[prefix+"_elbow"]).angle()
		var upper := lerp_angle(upper_a,upper_b,u)
		var lower := lerp_angle(lower_a,lower_b,u)
		var shoulder := torso+Vector2(-4 if rear else 4.5,-1).rotated(result.torso_angle)
		var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		result[prefix+"_hand"] = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	return PoseRig.fit(result)

static func resume_pose(t: float, start_phase: float) -> Dictionary:
	var target_phase := start_phase+FALL_DURATION/Gait.period(1)
	var tail_distance := travel("fall",t)-BRAKE_POSITION
	var phase := target_phase-0.60+tail_distance/Gait.stride(1)
	var result := Gait.pose(phase,1,1.9)
	var first := Gait.pose(target_phase-0.60,1,1.9)
	var phase_distance := tail_distance/Gait.stride(1)
	for side in [1,-1]:
		var start_cycle := fposmod(target_phase-0.60+(0.0 if side==1 else 0.5),1)
		var contact: float = Gait.stance(1)+side*0.01
		if start_cycle>=contact:
			continue
		var field := "left_foot" if side==1 else "right_foot"
		var anchor: Vector2 = Keys.REST[field]
		var correction: float = anchor.x-first[field].x
		# Keep the standing support foot anchored until it actually lifts.
		var release := smoothstep(contact-start_cycle,contact-start_cycle+0.15,phase_distance)
		result[field].x += correction*(1-release)
	settle_feet(result)
	return PoseRig.fit(result)

static func clear_transition_ground(source: Dictionary) -> Dictionary:
	var result := PoseRig.fit(source)
	var lowest := 0.0
	var transform := PoseRig.body_transform(result)
	for field in ["left_foot","right_foot"]:
		var angle: float = result.get("left_foot_angle" if field=="left_foot" else "right_foot_angle",0.0)
		for corner in [Vector2(-2.2,0.7),Vector2(-1.7,1.9),Vector2(4,1.9),Vector2(4.6,1.1)]:
			var point: Vector2 = transform*(result[field]+corner.rotated(angle))
			lowest = maxf(lowest,point.y)
	if lowest>0:
		result.offset.y -= lowest
	return result

static func fall_pose(t: float, start_phase: float, lead_foot: int) -> Dictionary:
	if t<1.30:
		var phase := start_phase+travel("fall",t)/Gait.stride(1)
		var incoming := PoseRig.fit(RunStumble.apply(Gait.pose(phase,1,1.9),t,lead_foot))
		var knock := ActionPoses.pose("knockdown",clampf((t-FALL_START)/(FALL_END-FALL_START),0,1))
		var result := blend_pose(incoming,knock,smoothstep(APPROVED_END,1.30,t)).duplicate()
		# He loses his footing before the backward fall. The brief lift also
		# releases the planted sole before its stance changes into the fall.
		result.offset.y -= 2.0*Keys.arc(t,APPROVED_END,1.30)
		result["left_planted"] = false
		result["right_planted"] = false
		return clear_transition_ground(result)
	if t<=FALL_END:
		return clear_transition_ground(ActionPoses.pose("knockdown",clampf((t-FALL_START)/(FALL_END-FALL_START),0,1)))
	if t<RESUME_START:
		return blend_pose(ActionPoses.pose("knockdown",1),resume_pose(RESUME_START,start_phase),smoothstep(FALL_END,RESUME_START,t))
	return resume_pose(t,start_phase)
