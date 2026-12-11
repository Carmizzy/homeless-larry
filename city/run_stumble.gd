extends RefCounted

const Rig = preload("res://city/larry_rig.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const Keys = preload("res://city/pose_keys.gd")
const DURATION := 1.24

static func apply(source: Dictionary, elapsed: float, lead_foot: int, weight: float = 1.0) -> Dictionary:
	if elapsed<=0 or elapsed>=DURATION or weight<=0:
		return source
	var base := PoseRig.fit(source)
	var result := source.duplicate()
	result.erase("_rigged")
	# His weight gets ahead of his feet before he notices. The late catch
	# overcorrects, then a smaller forward bobble finally settles into the run.
	var trip := Keys.arc(elapsed,0,0.70)*weight
	var catch := Keys.arc(elapsed,0.12,0.82)*weight
	var recoil := Keys.arc(elapsed,0.50,1.06)*weight
	var bobble := Keys.arc(elapsed,0.90,DURATION)*weight
	result.body_y += 2.2*trip+0.35*catch+0.4*bobble
	result.lean += 2.0*trip-recoil+0.5*bobble
	result.pelvis_shift += -1.4*trip+0.45*recoil-0.3*bobble
	result.torso_angle += 0.78*trip-0.30*recoil+0.20*bobble
	result.head_offset += Vector2(1.2,0.9)*Keys.arc(elapsed,0.10,0.80)*weight-Vector2(0.55,0.2)*recoil
	result.secondary += 1.8*Keys.arc(elapsed,0.14,0.94)*weight-0.9*recoil+0.5*bobble
	result["stumble_weight"] = trip
	result["stumble_foot"] = lead_foot
	var torso := PoseRig.torso_origin(result)
	for rear in [false,true]:
		var prefix := "back" if rear else "front"
		var upper: float = (base[prefix+"_elbow"]-base[prefix+"_shoulder"]).angle()
		var lower: float = (base[prefix+"_hand"]-base[prefix+"_elbow"]).angle()
		# The front hand braces late; the rear arm flails behind him another
		# beat later. Bent elbows keep their natural side throughout the catch.
		var arm_catch := Keys.arc(elapsed,0.19,0.92) if rear else Keys.arc(elapsed,0.10,0.80)
		arm_catch *= weight
		upper = lerpf(upper,3.20 if rear else 0.70,arm_catch)
		lower = lerpf(lower,2.20 if rear else 0.08,arm_catch)
		# His hands rise as he jerks upright, then lag through the last wobble.
		var correction := Keys.arc(elapsed,0.62,1.14)*weight
		upper = lerpf(upper,2.40 if rear else -0.25,correction*0.75)
		lower = lerpf(lower,1.25 if rear else -1.30,correction*0.75)
		var shoulder := torso+Vector2(-4 if rear else 4.5,-1).rotated(result.torso_angle)
		var elbow := shoulder+Vector2.from_angle(upper)*Rig.UPPER_ARM
		result[prefix+"_hand"] = elbow+Vector2.from_angle(lower)*Rig.FOREARM
	return result
