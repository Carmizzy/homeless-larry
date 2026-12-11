extends RefCounted

const TOLERANCE := 0.001

static func run(check: Callable) -> void:
	var path := "res://city/larry_rig.gd"
	check.call(FileAccess.file_exists(path), "Larry has a fixed-length limb solver")
	if not FileAccess.file_exists(path):
		return
	var rig = load(path)
	var root := Vector2(3.0, -12.0)
	for angle in [0.0, 0.47, PI / 2.0, PI, -1.8]:
		var direction := Vector2.RIGHT.rotated(angle)
		var normal := direction.orthogonal()
		for distance in [0.0, 0.001, 0.25, 0.5, 4.0, 12.0, 17.5, 18.0, 80.0]:
			var target: Vector2 = root + direction * distance
			var pole: Vector2 = root + direction * 4.0 + normal * 10.0
			var solved: Dictionary = rig.solve(root, target, 9.0, 8.5, pole)
			var label := "distance %.3f / angle %.3f" % [distance, angle]
			check_limb(check, solved, root, 9.0, 8.5, label)
			var expected_distance: float = clampf(distance, 0.5, 17.5)
			check.call(absf(root.distance_to(solved.end) - expected_distance) < TOLERANCE, "Endpoint clamps to the reachable annulus: " + label)
			check.call(absf(solved.reach_error - solved.end.distance_to(target)) < TOLERANCE, "Reach error measures target displacement: " + label)
			check.call(absf(solved.reach_error - absf(distance - expected_distance)) < TOLERANCE, "Reach error is zero only for reachable targets: " + label)
			var mirrored_root := Vector2(-root.x, root.y)
			var mirrored: Dictionary = rig.solve(mirrored_root, Vector2(-target.x, target.y), 9.0, 8.5, Vector2(-pole.x, pole.y))
			check_limb(check, mirrored, mirrored_root, 9.0, 8.5, "mirrored " + label)
			check.call(mirrored.joint.distance_to(Vector2(-solved.joint.x, solved.joint.y)) < TOLERANCE, "Mirroring keeps the same elbow bend: " + label)
			check.call(mirrored.end.distance_to(Vector2(-solved.end.x, solved.end.y)) < TOLERANCE, "Mirroring keeps the same endpoint: " + label)
			var repeated: Dictionary = rig.solve(root, target, 9.0, 8.5, pole)
			check.call(repeated == solved, "Identical input produces the same limb: " + label)
	var upper: Dictionary = rig.solve(Vector2.ZERO, Vector2(10.0, 0.0), 9.0, 8.5, Vector2(5.0, -10.0))
	var lower: Dictionary = rig.solve(Vector2.ZERO, Vector2(10.0, 0.0), 9.0, 8.5, Vector2(5.0, 10.0))
	check.call(upper.joint.y < -1.0 and lower.joint.y > 1.0, "Pole puts the elbow on the requested side")
	check.call(upper.end.distance_to(lower.end) < TOLERANCE, "Changing bend side keeps the hand on its target")
	for pole in [Vector2.ZERO, Vector2(8.0, 3.0)]:
		var folded: Dictionary = rig.solve(Vector2.ZERO, Vector2.ZERO, 9.0, 9.0, pole)
		check_limb(check, folded, Vector2.ZERO, 9.0, 9.0, "fully folded equal-length limb")
		check.call(folded.end.length() < TOLERANCE and folded.reach_error < TOLERANCE, "Equal-length bones fold to their root without NaNs")
		var nested: Dictionary = rig.solve(Vector2.ZERO, Vector2.ZERO, 9.0, 8.5, pole)
		check_limb(check, nested, Vector2.ZERO, 9.0, 8.5, "coincident target and pole")
		check.call(absf(nested.reach_error - 0.5) < TOLERANCE, "Unequal bones report the unreachable inner gap")
	var arm: Dictionary = rig.arm(Vector2(-4.0, -35.0), Vector2(-7.0, -20.0), Vector2(-10.0, -28.0))
	check_limb(check, arm, Vector2(-4.0, -35.0), 9.0, 8.5, "arm proportions")
	var leg: Dictionary = rig.leg(Vector2(0.0, -20.0), Vector2(3.0, -2.0), Vector2(5.0, -11.0))
	check_limb(check, leg, Vector2(0.0, -20.0), 10.0, 9.5, "leg proportions")

static func check_limb(check: Callable, solved: Dictionary, root: Vector2, length_a: float, length_b: float, label: String) -> void:
	var joint: Vector2 = solved.joint
	var endpoint: Vector2 = solved.end
	check.call(solved.root == root, "Solver preserves the attachment point: " + label)
	check.call(joint.is_finite() and endpoint.is_finite() and is_finite(solved.reach_error), "Limb coordinates and reach error stay finite: " + label)
	check.call(absf(root.distance_to(joint) - length_a) < TOLERANCE, "First bone keeps its authored length: " + label)
	check.call(absf(joint.distance_to(endpoint) - length_b) < TOLERANCE, "Second bone keeps its authored length: " + label)
