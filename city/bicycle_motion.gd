extends RefCounted

const Layout = preload("res://city/bicycle_layout.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const Rig = preload("res://city/larry_rig.gd")
const Keys = preload("res://city/pose_keys.gd")

const RIDE_DURATION := 4.00
const HIT_DURATION := 1.20
const WIPEOUT_DURATION := 3.40
const RELEASE := 0.60
const IMPACT := 1.55
const WHEEL_SPEED := TAU*1.5

static func duration(name: String) -> float:
	if name=="bike_hit":
		return HIT_DURATION
	if name=="bike_wipeout":
		return WIPEOUT_DURATION
	return RIDE_DURATION

static func ride_transform(seconds: float) -> Transform2D:
	return Transform2D(0,Vector2(0.32*sin(seconds*PI),-0.40))

static func ride_torso(seconds: float) -> float:
	# He leans on the bars. The delayed nod and pack supply the loose rhythm;
	# the hips stay on the saddle and neither leg changes its pedal contact.
	return 0.38+0.09*sin(seconds*PI)+0.025*sin(seconds*TAU-0.40)

static func seated(seconds: float, transform: Transform2D, torso_angle: float) -> Dictionary:
	var result := Keys.REST.duplicate()
	var crank := seconds*TAU/Layout.RIDE_PERIOD
	result.body_y = Layout.SEAT.y-Rig.HIP_Y
	result.lean = Layout.SEAT.x
	result.torso_angle = torso_angle
	result.front_hand = Layout.FRONT_GRIP
	result.back_hand = Layout.BACK_GRIP
	result.right_foot = Layout.pedal(crank)
	result.left_foot = Layout.pedal(crank,true)
	result.head_offset = Vector2(-0.48*sin(seconds*PI-0.45),0.25*sin(seconds*TAU-0.65))
	result.secondary = 0.65*sin(seconds*PI-0.65)+0.20*sin(seconds*TAU-1.0)
	result.blink = fposmod(seconds,4)>3.65 and fposmod(seconds,4)<3.88
	result.offset = transform.origin
	result.rotation = transform.get_rotation()
	result["bike_transform"] = transform
	result["bike_crank_angle"] = crank
	result["bike_wheel_angle"] = seconds*WHEEL_SPEED
	result["bike_front_wheel_angle"] = result.bike_wheel_angle
	result["bike_rear_wheel_angle"] = result.bike_wheel_angle
	result["bike_front_grip_weight"] = 1.0
	result["bike_back_grip_weight"] = 1.0
	result["bike_pedal_weight"] = 1.0
	result["bike_seat_weight"] = 1.0
	result["bike_hit_weight"] = 0.0
	result["bike_dust"] = 0.0
	return result

static func pose(name: String, seconds: float) -> Dictionary:
	var t := clampf(seconds,0,duration(name))
	var result: Dictionary
	if name=="bike_wipeout":
		result = wipeout(t)
	elif name=="bike_hit":
		result = hit(t)
	else:
		result = seated(t,ride_transform(t),ride_torso(t))
	result["bike_clip"] = name
	result["bike_t"] = t
	return PoseRig.fit(result)

static func hit(t: float) -> Dictionary:
	var jolt := Keys.arc(t,0.02,0.48)
	var aftershock := Keys.arc(t,0.30,0.98)
	var transform := ride_transform(t)
	transform.origin.x += -1.3*jolt+0.45*aftershock
	var result := seated(t,transform,ride_torso(t)-0.16*jolt+0.11*aftershock)
	result.head_offset += Vector2(-0.95,-0.30)*jolt+Vector2(0.25,0.35)*aftershock
	result.secondary += 1.15*Keys.arc(t,0.10,0.70)-0.45*aftershock
	result.blink = jolt>0.15
	result["bike_hit_weight"] = jolt
	# The rear hand keeps steering. His near hand briefly recoils toward his
	# chest, then closes on the exact handlebar contact again.
	var release := Keys.arc(t,0.06,0.78)*0.95
	var base := PoseRig.fit(result)
	var upper: float = (base.front_elbow-base.front_shoulder).angle()
	var lower: float = (base.front_hand-base.front_elbow).angle()
	upper = lerpf(upper,0.90,release)
	lower = lerpf(lower,-0.80,release)
	var elbow: Vector2 = base.front_shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
	result.front_hand = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	result["bike_front_grip_weight"] = 1-release
	return PoseRig.fit(result)

static func bike_rotation(t: float) -> float:
	if t<0.62:
		return 0.72*smoothstep(0.22,0.62,t)
	if t<1.36:
		return lerpf(0.72,PI+0.15,smoothstep(0.62,1.36,t))
	if t<1.60:
		return lerpf(PI+0.15,PI-0.10,smoothstep(1.36,1.60,t))
	return lerpf(PI-0.10,PI,smoothstep(1.60,1.92,t))

static func bike_floor(transform: Transform2D, crank: float) -> float:
	var lowest := -1000.0
	for axle in [Layout.REAR_AXLE,Layout.FRONT_AXLE]:
		lowest = maxf(lowest,(transform*axle).y+9.70)
	for grip in [Layout.FRONT_GRIP,Layout.BACK_GRIP]:
		lowest = maxf(lowest,(transform*grip).y+2.0)
	for rear in [false,true]:
		var pedal := Layout.pedal(crank,rear)
		for corner in [Vector2(-3.1,1.8),Vector2(3.1,1.8),Vector2(-3.1,2.4),Vector2(3.1,2.4)]:
			lowest = maxf(lowest,(transform*(pedal+corner)).y+0.20)
	for corner in [Vector2(-4.5,0.4),Vector2(4,1.4),Vector2(-3.7,2.7),Vector2(3,2.7)]:
		lowest = maxf(lowest,(transform*(Layout.SEAT+corner)).y+0.35)
	for point in [Vector2(-24,-21.7),Vector2(-24,-18.8),Layout.CRANK,Vector2(12,-18),Vector2(10.2,-22.8)]:
		lowest = maxf(lowest,(transform*point).y+1.65)
	return lowest

static func wreck_transform(t: float, crank: float) -> Transform2D:
	var angle := bike_rotation(t)
	var pivot := Layout.FRONT_AXLE
	var origin := pivot-pivot.rotated(angle)+ride_transform(t).origin
	origin.x -= 36*smoothstep(0.62,1.50,t)
	var transform := Transform2D(angle,origin)
	# The circular tire stays circular while the frame pitches around its
	# front axle. Later the bars take the weight of the inverted wreck.
	transform.origin.y -= maxf(0,bike_floor(transform,crank)+0.20)
	transform.origin.y -= 1.8*Keys.arc(t,0.62,1.48)
	return transform

static func prone() -> Dictionary:
	var result := Keys.REST.duplicate()
	result.front_hand = Vector2(6,-25)
	result.back_hand = Vector2(-4,-24)
	result.left_foot = Vector2(-2,-3)
	result.right_foot = Vector2(2,-3)
	result.head_offset = Vector2(0.25,0.6)
	result.secondary = 0.25
	result.blink = true
	return PoseRig.fit(result)

static func airborne(t: float) -> Dictionary:
	var release_bike := wreck_transform(RELEASE,RELEASE*TAU)
	var start := PoseRig.fit(seated(RELEASE,release_bike,ride_torso(RELEASE)))
	var finish := prone()
	var result := Keys.REST.duplicate()
	var out := smoothstep(RELEASE,0.98,t)
	var tuck := smoothstep(0.96,IMPACT,t)
	result.body_y = lerpf(start.body_y,1.5,out)*(1-tuck)
	result.lean = lerpf(start.lean,-1.5,out)*(1-tuck)
	result.torso_angle = lerpf(start.torso_angle,0.12,out)*(1-tuck)
	result.left_foot = start.left_foot.lerp(Vector2(-9,-7),out).lerp(finish.left_foot,tuck)
	result.right_foot = start.right_foot.lerp(Vector2(7,-9),out).lerp(finish.right_foot,tuck)
	result.head_offset = start.head_offset.lerp(Vector2(0.7,0.4),out).lerp(finish.head_offset,tuck)
	result.secondary = lerpf(lerpf(start.secondary,1.5,out),finish.secondary,tuck)
	result.blink = t>0.78
	var torso := PoseRig.torso_origin(result)
	for rear in [false,true]:
		var prefix := "back" if rear else "front"
		var upper: float = (start[prefix+"_elbow"]-start[prefix+"_shoulder"]).angle()
		var lower: float = (start[prefix+"_hand"]-start[prefix+"_elbow"]).angle()
		upper = lerpf(upper,2.70 if rear else -0.15,out)
		lower = lerpf(lower,1.60 if rear else -1.00,out)
		var end_upper: float = (finish[prefix+"_elbow"]-finish[prefix+"_shoulder"]).angle()
		var end_lower: float = (finish[prefix+"_hand"]-finish[prefix+"_elbow"]).angle()
		upper = lerpf(upper,end_upper,tuck)
		lower = lerpf(lower,end_lower,tuck)
		var shoulder := torso+Vector2(-4 if rear else 4.5,-1).rotated(result.torso_angle)
		var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		result[prefix+"_hand"] = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	result.rotation = lerpf(start.rotation,1.55,smoothstep(RELEASE,IMPACT,t))
	result.offset = Vector2.ZERO
	result = PoseRig.fit(result)
	var floor_y := -0.30-rider_floor(result)
	var u := clampf((t-RELEASE)/(IMPACT-RELEASE),0,1)
	var origin: Vector2 = start.offset.lerp(Vector2(27,floor_y),smoothstep(0.0,1.0,u))
	origin.y -= 16*4*u*(1-u)
	origin.y = minf(origin.y,floor_y)
	result.offset = origin
	return result

static func rider_floor(source: Dictionary) -> float:
	var result := PoseRig.fit(source)
	var body := PoseRig.body_transform(result)
	var lowest := -1000.0
	for field in ["front_hip","back_hip","front_knee","back_knee"]:
		lowest = maxf(lowest,(body*result[field]).y+2.45)
	for field in ["front_shoulder","back_shoulder","front_elbow","back_elbow"]:
		lowest = maxf(lowest,(body*result[field]).y+2.05)
	for field in ["front_hand","back_hand"]:
		lowest = maxf(lowest,(body*result[field]).y+1.60)
	for field in ["left_foot","right_foot"]:
		var angle: float = result.get("left_foot_angle" if field=="left_foot" else "right_foot_angle",0.0)
		for corner in [Vector2(-1.8,-1.5),Vector2(0.9,-1.5),Vector2(4.6,1.1),Vector2(4,1.9),Vector2(-1.7,1.9),Vector2(-2.2,0.7)]:
			lowest = maxf(lowest,(body*(result[field]+corner.rotated(angle))).y)
	var torso := body*Transform2D(result.torso_angle,result.torso)
	for corner in [Vector2(-6,-4),Vector2(6,-4),Vector2(-6,16.1),Vector2(6,16.1)]:
		lowest = maxf(lowest,(torso*corner).y)
	var head: Vector2 = Vector2(0,-7)+result.head_offset
	for corner in [Vector2(-4.8,-6.8),Vector2(7,-6.8),Vector2(-4.8,6.6),Vector2(7,6.6)]:
		lowest = maxf(lowest,(torso*(head+corner)).y)
	var secondary: float = result.secondary
	var pack := torso*Transform2D(secondary*0.025,Vector2(-secondary*0.2,secondary*0.45))
	for corner in [Vector2(-10.5,-2),Vector2(-3,-2),Vector2(-10.5,17),Vector2(-3,17)]:
		lowest = maxf(lowest,(pack*corner).y)
	return lowest

static func fallen(t: float) -> Dictionary:
	var result := prone().duplicate()
	result.erase("_rigged")
	var bounce := Keys.arc(t,IMPACT,1.95)
	var settle := Keys.arc(t,1.90,2.25)
	result.rotation = 1.55+0.055*bounce-0.015*settle
	result.secondary += 0.7*bounce-0.25*settle
	result.offset = Vector2.ZERO
	result = PoseRig.fit(result)
	result.offset = Vector2(27+1.4*smoothstep(IMPACT,1.90,t),-0.30-rider_floor(result)-2.5*bounce-0.45*settle)
	return result

static func wipeout(t: float) -> Dictionary:
	var crank := t*TAU
	if t>RELEASE:
		crank = RELEASE*TAU+0.8*(1-exp(-3.0*(t-RELEASE)))
	var transform := wreck_transform(t,crank)
	var result: Dictionary
	if t<=RELEASE:
		result = seated(t,transform,ride_torso(t))
	elif t<IMPACT:
		result = airborne(t)
	else:
		result = fallen(t)
	var wheel := t*WHEEL_SPEED
	if t>1.42:
		wheel = 1.42*WHEEL_SPEED+3.0*(1-exp(-1.7*(t-1.42)))
	result["bike_transform"] = transform
	result["bike_crank_angle"] = crank
	result["bike_wheel_angle"] = wheel
	result["bike_rear_wheel_angle"] = wheel
	result["bike_front_wheel_angle"] = minf(t,0.28)*WHEEL_SPEED
	result["bike_front_grip_weight"] = 1.0 if t<=RELEASE else 0.0
	result["bike_back_grip_weight"] = 1.0 if t<=RELEASE else 0.0
	result["bike_pedal_weight"] = 1.0 if t<=RELEASE else 0.0
	result["bike_seat_weight"] = 1.0 if t<=RELEASE else 0.0
	result["bike_hit_weight"] = Keys.arc(t,0.20,0.60)
	result["bike_dust"] = maxf(Keys.arc(t,1.25,1.80),Keys.arc(t,1.48,2.10))
	result["bike_released"] = t>RELEASE
	return result
