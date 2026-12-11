extends RefCounted
const PoseRig = preload("res://city/pose_rig.gd")
const Rig = preload("res://city/larry_rig.gd")
const Bicycle = preload("res://city/bicycle_motion.gd")
const Victory = preload("res://city/victory_motion.gd")
const BikeWin = preload("res://city/bicycle_dismount.gd")

# Seconds are authored independently of render frame rate. Contact frames are
# deliberately closer together than anticipation and recovery frames.
const CLIPS := [
	{"id":"jab_1","title":"First jab","duration":0.30,"note":"Short shoulder load, straight lead hand, quick guard return."},
	{"id":"jab_2","title":"Second jab","duration":0.34,"note":"Opposite hand follows; the chain stops at two."},
	{"id":"kick","title":"Kick","duration":0.62,"note":"Weight shifts to the rear leg before a sharp barefoot kick."},
	{"id":"dodge_roll","title":"Dodge roll","duration":0.84,"note":"Crouch, tuck, one full roll, planted recovery."},
	{"id":"crouch","title":"Crouch","duration":1.25,"note":"Lower the hips, bend the knees, keep both feet planted."},
	{"id":"jump","title":"Jump","duration":1.10,"note":"Push off, tuck at the apex, reach for the ground."},
	{"id":"land","title":"Landing","duration":0.52,"note":"Toes contact, knees absorb, backpack settles a beat later."},
	{"id":"take_hit","title":"Taking a hit","duration":0.58,"note":"Sharp recoil, a guarded flinch, uneven recovery."},
	{"id":"knockdown","title":"Knocked down","duration":2.30,"note":"Fall back, impact, prone hold, brace and stand."},
	{"id":"rummage","title":"Trash rummage","duration":2.70,"note":"Reach into the can, rummage twice, inspect the empty hand."},
	{"id":"shop_enter","title":"Dumpster shop entry","duration":2.25,"note":"Lift the big green lid, brace on the rim, climb inside."},
	{"id":"sewer_enter","title":"Manhole entry","duration":2.45,"note":"Lift the cover, kneel, find the ladder, lower into the sewer."},
	{"id":"arrest","title":"Getting arrested","duration":3.30,"note":"Freeze, hands up, wrists behind the back, escorted shuffle."},
	{"id":"hydrant","title":"Hydrant checkpoint","duration":3.65,"note":"A clothed comic pause, small stream, shake, step away."},
	{"id":"box_enter","title":"Cardboard box entry","duration":2.70,"note":"Crouch under the flap, crawl into the shelter, settle to rest."},
	{"id":"box_exit","title":"Cardboard box exit","duration":3.60,"note":"Crawl out, stand too soon, stumble, catch himself and stagger upright."},
	{"id":"bike_ride","title":"Bicycle riding","duration":4.0,"note":"Barefoot pedalling, loose drunken balance and a softly rattling bicycle."},
	{"id":"bike_hit","title":"Bicycle damage","duration":1.2,"note":"A sharp jolt through the bike; Larry flinches, wobbles and keeps riding."},
	{"id":"bike_wipeout","title":"Bicycle wipeout","duration":3.4,"note":"Larry is thrown clear; rider and bicycle both hit the pavement and settle."},
	{"id":"bike_win","title":"Bicycle level win","duration":BikeWin.DURATION,"note":"Brake, plant a foot, step down beside the bicycle and steady a drunken celebration with the left hand on the saddle."},
	{"id":"victory","title":"Victory celebration (saved)","duration":Victory.DURATION,"note":"Saved for a later level: a drunken fist-pump, a small celebratory hop and a wobbly landing."},
]

const K = preload("res://city/pose_keys.gd")
const Tracks = preload("res://city/action_tracks.gd")
const Interactions = preload("res://city/interaction_tracks.gd")
const Shelter = preload("res://city/box_tracks.gd")
const REST = K.REST

static func duration(name: String) -> float:
	for clip in CLIPS:
		if clip.id==name:
			return clip.duration
	return 0.0

static func shop_lid(time: float) -> Dictionary:
	return Interactions.shop_lid(time)

static func sewer_cover(time: float) -> Dictionary:
	return Interactions.sewer_cover(time)

static func shuffle_foot(distance: float, phase_offset: float) -> Vector2:
	var phase := fposmod(distance/(8.0/0.65)+phase_offset,1)
	if phase<0.65:
		return Vector2(lerpf(4,-4,phase/0.65),-2)
	var swing := (phase-0.65)/0.35
	return Vector2(lerpf(-4,4,swing),-2-sin(swing*PI)*2)

static func arrest_raise(pose: Dictionary, t: float, frames: Array) -> Dictionary:
	if t>=0.51:
		return pose
	# Author the rear shoulder and forearm arcs directly. A wrist target alone
	# folds this elbow toward the head; these angles keep it outside the torso.
	var rest := PoseRig.fit(K.sample(0,frames))
	var handoff := PoseRig.fit(K.sample(0.51,frames))
	var upper_start: float = (rest.back_elbow-rest.back_shoulder).angle()
	var lower_start: float = (rest.back_hand-rest.back_elbow).angle()
	var upper_hold := deg_to_rad(188)
	var lower_hold := deg_to_rad(-75)
	var upper := lerpf(upper_start,upper_hold,smoothstep(0.01,0.24,t))
	var lower := lerpf(lower_start,lower_hold,smoothstep(0.06,0.31,t))
	if t>0.43:
		var release := smoothstep(0.43,0.51,t)
		var upper_end: float = (handoff.back_elbow-handoff.back_shoulder).angle()+TAU
		var lower_end: float = (handoff.back_hand-handoff.back_elbow).angle()-TAU
		upper = lerpf(upper_hold,upper_end,release)
		lower = lerpf(lower_hold,lower_end,release)
	var angle: float = pose.torso_angle
	var shoulder := PoseRig.torso_origin(pose)+Vector2(-4+pose.shoulder_turn,-1).rotated(angle)
	var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
	pose.back_hand = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	pose["back_pole"] = elbow
	return pose

static func pose(name: String, time: float, chained: bool = false) -> Dictionary:
	var t := clampf(time,0,1)
	if name=="bike_win":
		return BikeWin.pose(t*BikeWin.DURATION)
	if name in ["bike_ride","bike_hit","bike_wipeout"]:
		return Bicycle.pose(name,t*duration(name))
	if name=="victory":
		return Victory.pose(t*Victory.DURATION)
	if name=="jab_1" and chained:
		t = minf(t,0.77)
	var frames: Array = Tracks.frames(name)
	if frames.is_empty():
		frames = Interactions.frames(name)
	if frames.is_empty():
		frames = Shelter.frames(name)
	if frames.is_empty():
		frames = [K.key(0),K.key(1)]
	var result := K.sample(t,frames)
	result["clip_id"] = name
	result["clip_t"] = t
	if name=="dodge_roll":
		result.rotation = TAU*smoothstep(0.18,0.80,t)
		result.travel = 80*smoothstep(0.13,0.88,t)
		result.pivot = Vector2(4,-20)
		# The rear ankle passes around the hip during tuck/recovery. Passing
		# through it makes even a fixed-length knee spin abruptly.
		result.left_foot.x -= 6*(K.arc(t,0.15,0.27)+K.arc(t,0.72,0.84))
		# A small push-off clears the folding knee before the full rotation.
		result.offset.y -= 2.5*(K.arc(t,0.13,0.30)+K.arc(t,0.72,0.88))
	if name=="jump":
		if t>0.14 and t<0.81:
			var flight := (t-0.14)/0.67
			result.offset.y = -52*4*flight*(1-flight)
	if name=="knockdown":
		var brace := smoothstep(0.60,0.69,t)*(1-smoothstep(0.77,0.82,t))
		var anchor := Vector2(4,-1)
		var local_anchor: Vector2 = (anchor-result.offset).rotated(-result.rotation)
		result.front_hand = result.front_hand.lerp(local_anchor,brace)
		result["brace_anchor"] = anchor
		result["brace_weight"] = brace
	if name=="arrest":
		result = arrest_raise(result,t,frames)
		result["body_facing"] = cos(PI*smoothstep(0.46,0.56,t))
	if name=="arrest" and t>0.69:
		var distance := 37*smoothstep(0.69,1,t)
		var blend := smoothstep(0.69,0.74,t)
		result.offset.x = -distance
		result.left_foot = result.left_foot.lerp(shuffle_foot(distance,0),blend)
		result.right_foot = result.right_foot.lerp(shuffle_foot(distance,0.5),blend)
		result.body_y = (0.9-absf(sin(distance*TAU/(8.0/0.65)))*0.3)*blend
	result = Interactions.apply(name,t,result)
	result = Shelter.apply(name,t,result)
	return PoseRig.fit(result)
