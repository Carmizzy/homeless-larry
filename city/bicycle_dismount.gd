extends RefCounted

const Bicycle = preload("res://city/bicycle_motion.gd")
const Layout = preload("res://city/bicycle_layout.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const Rig = preload("res://city/larry_rig.gd")
const Keys = preload("res://city/pose_keys.gd")

const DURATION := 4.80
const STOP := 0.80
const NEAR_PLANT := 0.95
const FAR_PLANT := 2.28
const BOTH_PLANTED := 2.70
# The left (far) hand catches the rear edge of the saddle within easy reach.
const SADDLE_HAND := Vector2(-7.5,-23.0)
const REST_UPPER := 1.78
const REST_FOREARM := 1.15

# A coasting finish, rather than another pedal cycle: angular speed falls
# continuously to zero and stays there throughout the leg-over and celebration.
static func coast(t: float) -> float:
	var seconds := minf(t,STOP)
	return seconds-seconds*seconds/(2*STOP)

static func frame(t: float, values: Dictionary) -> Dictionary:
	return Keys.key(t/DURATION,values)

static func body(t: float) -> Dictionary:
	return Keys.sample(t/DURATION,[
		frame(0,Bicycle.seated(0,Transform2D.IDENTITY,Bicycle.ride_torso(0))),
		frame(0.35,{"body_y":0.0,"lean":-3.5,"torso_angle":0.25,"head_offset":Vector2(-0.3,0.15),"secondary":-0.15}),
		frame(NEAR_PLANT,{"body_y":4.0,"lean":-3.0,"torso_angle":0.30,"head_offset":Vector2(0.25,0.2),"secondary":0.35}),
		frame(1.20,{"body_y":4.5,"lean":-5.0,"torso_angle":0.50,"head_offset":Vector2(0.5,0.3),"secondary":0.6}),
		frame(1.60,{"body_y":4.5,"lean":-8.5,"torso_angle":0.38,"head_offset":Vector2(0.1,0.2),"secondary":0.1}),
		frame(2.10,{"body_y":4.0,"lean":-9.0,"torso_angle":0.24,"head_offset":Vector2(-0.45,0.2),"secondary":-0.4}),
		frame(FAR_PLANT,{"body_y":3.5,"lean":-9.5,"torso_angle":0.18,"head_offset":Vector2(-0.55,0.1),"secondary":-0.5}),
		frame(BOTH_PLANTED,{"body_y":2.0,"lean":-14.0,"torso_angle":-0.08,"head_offset":Vector2(-0.6,0.25),"secondary":-0.65}),
		frame(3.10,{"body_y":2.8,"lean":-14.0,"torso_angle":0.16,"head_offset":Vector2(0.7,0.45),"secondary":0.8}),
		frame(3.50,{"body_y":2.0,"lean":-14.0,"torso_angle":-0.04,"head_offset":Vector2(-0.4,0.2),"secondary":-0.3}),
		frame(DURATION,{"body_y":2.0,"lean":-14.0,"torso_angle":0.04,"head_offset":Vector2(0,0.15),"secondary":0.1}),
	])

static func far_foot(t: float, crank: float) -> Vector2:
	if t<=1.03:
		return Layout.pedal(crank,true)
	# Step down onto the viewer's side of the bicycle. Keep the ankle
	# below the hip throughout; lifting it above the waist made the knee
	# orbit through the torso and produced an impossible backward kick.
	var frames := [
		frame(1.03,{"left_foot":Layout.pedal(crank,true)}),
		frame(1.34,{"left_foot":Vector2(-5,-7.5)}),
		frame(1.68,{"left_foot":Vector2(-17,-6)}),
		frame(1.99,{"left_foot":Vector2(-21,-4.5)}),
		frame(FAR_PLANT,{"left_foot":Vector2(-19,-1.6)}),
		frame(DURATION,{"left_foot":Vector2(-19,-1.6)}),
	]
	return Keys.sample(t/DURATION,frames).left_foot

static func near_foot(t: float, crank: float) -> Vector2:
	if t<=0.35:
		return Layout.pedal(crank)
	if t<NEAR_PLANT:
		return Layout.pedal(crank).lerp(Vector2(3,-1.6),smoothstep(0.35,NEAR_PLANT,t))
	if t<=FAR_PLANT:
		return Vector2(3,-1.6)
	var step := smoothstep(FAR_PLANT,BOTH_PLANTED,t)
	return Vector2(lerpf(3,-9,step),-1.6-4.2*Keys.arc(t,FAR_PLANT,BOTH_PLANTED))

static func pose(seconds: float) -> Dictionary:
	var t := clampf(seconds,0,DURATION)
	var result := body(t)
	var clock := coast(t)
	var crank := clock*TAU
	var bike := Transform2D(0,Vector2(0,-0.40))
	result.offset = bike.origin
	result.right_foot = near_foot(t,crank)
	result.left_foot = far_foot(t,crank)
	# A loose ankle trails the low step, then the bare sole lands flat.
	result["left_foot_angle"] = 0.32*Keys.arc(t,1.03,FAR_PLANT)
	result.front_hand = Layout.FRONT_GRIP
	result.back_hand = Layout.BACK_GRIP.lerp(SADDLE_HAND,smoothstep(1.35,1.95,t))
	if t>1.95:
		# The left hand is safely on the saddle before the right releases.
		# Fold the forearm toward the chest while the elbow drops, then let
		# the hand hang beside the hip. The fist curls before the upper arm
		# lifts; the two segments also settle at slightly different times.
		var fitted := PoseRig.fit(result)
		var release := smoothstep(1.95,2.55,t)
		var upper: float = (fitted.front_elbow-fitted.front_shoulder).angle()
		var lower: float = (fitted.front_hand-fitted.front_elbow).angle()
		var lift := smoothstep(3.28,3.86,t)*(1-smoothstep(4.02,4.66,t))
		var curl := smoothstep(3.10,3.72,t)*(1-smoothstep(4.08,4.72,t))
		var loose_upper := REST_UPPER+0.035*Keys.arc(t,2.55,3.25)
		upper = lerpf(upper,lerpf(loose_upper,-0.55,lift),release)
		var folded := lerpf(-1.15,REST_FOREARM,smoothstep(2.20,2.80,t))
		lower = lerpf(lower,lerpf(folded,-2.0,curl),smoothstep(1.95,2.20,t))
		var elbow: Vector2 = fitted.front_shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		result.front_hand = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	result["bike_transform"] = bike
	result["bike_crank_angle"] = crank
	result["bike_wheel_angle"] = clock*Bicycle.WHEEL_SPEED
	result["bike_front_grip_weight"] = 1-smoothstep(1.95,2.55,t)
	result["bike_back_grip_weight"] = 1-smoothstep(1.35,1.95,t)
	result["bike_pedal_weight"] = 1-smoothstep(0.35,NEAR_PLANT,t)
	result["bike_seat_weight"] = 1-smoothstep(0.15,0.65,t)
	result["bike_saddle_hand_weight"] = smoothstep(1.35,1.95,t)
	# After the first foot plants, Larry steps onto the viewer's side of
	# the entire bike, including the chain, crank and near pedal.
	result["bike_drivetrain_behind"] = t>=NEAR_PLANT
	result["bike_dismounted"] = t>=BOTH_PLANTED
	result["smile_strength"] = smoothstep(2.8,3.4,t)
	result["bike_clip"] = "bike_win"
	result["bike_t"] = t
	return PoseRig.fit(result)
