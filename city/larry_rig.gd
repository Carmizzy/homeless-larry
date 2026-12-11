extends RefCounted

const TORSO_Y := -35.0
const HIP_Y := -22.0
const HEAD_OFFSET := Vector2(0.0, -7.0)
const UPPER_ARM := 9.0
const FOREARM := 8.5
const THIGH := 10.0
const SHIN := 9.5

## Solve a two-bone limb without stretching either segment. The pole is the
## desired joint location; unreachable targets stop at the nearest reach limit.
static func solve(root: Vector2, target: Vector2, length_a: float, length_b: float, pole: Vector2) -> Dictionary:
	var offset := target - root
	var distance := offset.length()
	var axis := Vector2.DOWN
	if distance > 0.0:
		axis = offset / distance
	elif pole != root:
		axis = (pole - root).normalized()
	var reach := clampf(distance, absf(length_a - length_b), length_a + length_b)
	var endpoint := root + axis * reach
	var joint: Vector2
	if reach == 0.0:
		# Equal-length bones can fold completely onto the root. There is no
		# target direction here, so the pole supplies a deterministic fold.
		joint = root + axis * length_a
	else:
		var along := (length_a * length_a - length_b * length_b + reach * reach) / (2.0 * reach)
		var height := sqrt(maxf(0.0, length_a * length_a - along * along))
		var normal := axis.orthogonal()
		if normal.dot(pole - root) < 0.0:
			normal = -normal
		joint = root + axis * along + normal * height
	return {"root": root, "joint": joint, "end": endpoint, "reach_error": endpoint.distance_to(target)}

static func arm(shoulder: Vector2, hand: Vector2, pole: Vector2) -> Dictionary:
	return solve(shoulder, hand, UPPER_ARM, FOREARM, pole)

static func leg(hip: Vector2, foot: Vector2, pole: Vector2) -> Dictionary:
	return solve(hip, foot, THIGH, SHIN, pole)
