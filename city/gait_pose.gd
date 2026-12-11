extends RefCounted

const Rig = preload("res://city/larry_rig.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const Keys = preload("res://city/pose_keys.gd")
const WALK_SPEED := 48.0
const RUN_SPEED := 96.0
const WALK_PERIOD := 2.0/3.0
const RUN_PERIOD := 0.5

static func stance(hurry: float) -> float:
	return lerpf(0.56,0.40,hurry)

static func amplitude(hurry: float) -> float:
	return lerpf(WALK_SPEED*WALK_PERIOD*0.56/2,RUN_SPEED*RUN_PERIOD*0.40/2,hurry)

static func stride(hurry: float) -> float:
	return 2*amplitude(hurry)/stance(hurry)

static func period(hurry: float) -> float:
	return stride(hurry)/lerpf(WALK_SPEED,RUN_SPEED,hurry)

static func planted(cycle: float, hurry: float, side: float) -> bool:
	return fposmod(cycle,1.0)<stance(hurry)+side*0.01

static func foot(cycle: float, hurry: float, side: float = 0.0) -> Vector2:
	var phase := fposmod(cycle,1.0)
	var contact := stance(hurry)+side*0.01
	var reach := stride(hurry)*contact/2
	var center := -side*2.0
	if phase<contact:
		return Vector2(center+lerpf(reach,-reach,phase/contact),-2)
	var swing := (phase-contact)/(1-contact)
	# Bounded recovery: the old backward Hermite tangents overshot the stride
	# and forced the hips down. A compact passing arc keeps the knee readable.
	var x := lerpf(-reach,reach,smoothstep(0.0,1.0,swing))
	var round_lift := pow(sin(swing*PI),2)
	# Running picks the heel up behind the hip, then lowers the foot as it
	# swings forward. A symmetric arch made the passing leg look like a march.
	var heel_pickup := (729.0/16.0)*swing*swing*pow(1-swing,4)
	var lift := lerpf(2.0,4.0,hurry)*lerpf(round_lift,heel_pickup,hurry)
	return Vector2(center+x,-2-lift)

static func foot_angle(cycle: float, hurry: float, side: float = 0.0) -> float:
	var phase := fposmod(cycle,1.0)
	var contact := stance(hurry)+side*0.01
	if phase<contact:
		return 0.0
	var swing := (phase-contact)/(1-contact)
	return -lerpf(0.18,0.35,hurry)*pow(sin(swing*PI),2)*sin(swing*TAU)

static func pose(phase: float, hurry: float, forward_lean: float) -> Dictionary:
	var result := Keys.REST.duplicate()
	var beat := phase*TAU
	var stagger := sin(phase*PI)
	# Small unequal support windows supply the stagger. Each leg tracks its
	# own hip, with the same backward speed while planted on the pavement.
	result.left_foot = foot(phase,hurry,1)
	result.right_foot = foot(phase+0.5,hurry,-1)
	result["left_planted"] = planted(phase,hurry,1)
	result["right_planted"] = planted(phase+0.5,hurry,-1)
	result["left_foot_angle"] = foot_angle(phase,hurry,1)
	result["right_foot_angle"] = foot_angle(phase+0.5,hurry,-1)
	result.lean = forward_lean+0.18*stagger
	result.pelvis_shift = -forward_lean-stagger*0.08
	result.torso_angle = lerpf(0.045,0.14,hurry)+lerpf(0.065,0.075,hurry)*sin(phase*PI-0.3)+0.008*sin(beat*2+0.5)
	# Height is authored smoothly. The stride fits the legs at this height;
	# there is no reach correction tugging the whole body up and down.
	var hip_y := lerpf(-19.5,-18.6,hurry)+lerpf(0.20,0.40,hurry)*cos(beat*2-0.25)
	result.body_y = hip_y-Rig.HIP_Y
	result.head_offset = Vector2(-0.45*sin(phase*PI-0.6),0.12*sin(beat-0.8))
	result.secondary = lerpf(0.35,0.55,hurry)*sin(beat-0.85)+0.15*sin(phase*PI-0.5)
	result.blink = fposmod(phase,2.0)>1.83 and fposmod(phase,2.0)<1.93
	var torso := PoseRig.torso_origin(result)
	for rear in [false,true]:
		var shoulder := torso+Vector2(-4 if rear else 4.5,-1).rotated(result.torso_angle)
		var opposition := -1.0 if rear else 1.0
		var swing := cos(beat)*opposition
		var backswing := smoothstep(0.0,1.0,-swing)
		var upper := PI/2-lerpf(0.32,0.50+0.28*backswing,hurry)*swing-0.07*hurry+(0.05 if rear else -0.04)*sin(phase*PI-0.4)
		var lower := upper-lerpf(0.50,0.98-0.12*backswing,hurry)+0.035*sin(beat-0.6)*opposition
		var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		var hand := elbow+Vector2.from_angle(lower)*Rig.FOREARM
		result["back_hand" if rear else "front_hand"] = hand
	return result
