extends RefCounted

# A compact arc with zero displacement and velocity at both ends.
static func arc(t: float, start: float, finish: float) -> float:
	var u := clampf((t-start)/(finish-start),0,1)
	return 16*u*u*(1-u)*(1-u)

const REST := {
	"body_y":0.0,"lean":0.0,"swing":0.0,"secondary":0.0,
	"left_foot":Vector2(-3,-2),"right_foot":Vector2(3,-2),
	"front_hand":Vector2(7,-19.2),"back_hand":Vector2(-5,-20),
	"head_offset":Vector2.ZERO,"offset":Vector2.ZERO,"pivot":Vector2.ZERO,
	"rotation":0.0,"torso_angle":0.0,"pelvis_shift":0.0,"shoulder_turn":0.0,
	"opacity":1.0,"travel":0.0,"stream":0.0,"blink":false,
}

static func key(time: float, values: Dictionary = {}) -> Dictionary:
	var result := REST.duplicate()
	result.merge(values,true)
	result["t"] = time
	return result

static func sample(time: float, frames: Array) -> Dictionary:
	var t := clampf(time,0,1)
	for index in range(1,frames.size()):
		var end: Dictionary = frames[index]
		if t<=end.t:
			var begin: Dictionary = frames[index-1]
			var linear := clampf((t-begin.t)/maxf(0.0001,end.t-begin.t),0,1)
			var smooth := linear*linear*(3-2*linear)
			var result := REST.duplicate()
			for field in REST:
				var a: Variant = begin[field]
				var b: Variant = end[field]
				var u := linear if end.get("flow",false) and field in ["offset","rotation","travel"] else smooth
				if a is Vector2:
					result[field] = a.lerp(b,u)
				elif a is float or a is int:
					result[field] = lerpf(float(a),float(b),u)
				else:
					result[field] = a if u<0.5 else b
			return result
	var last: Dictionary = frames[-1].duplicate()
	last.erase("t")
	return last
