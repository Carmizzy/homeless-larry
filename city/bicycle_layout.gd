extends RefCounted

# Native sprite units, shared by the bicycle renderer and Larry's contact rig.
# Seat is the centre of his hips; the saddle sits just below the denim.
const REAR_AXLE := Vector2(-16,-9.5)
const FRONT_AXLE := Vector2(18,-9.5)
const WHEEL_RADIUS := 9.0
const CRANK := Vector2(-2,-10.5)
const PEDAL_RADIUS := 4.5
const SEAT := Vector2(-4,-24)
const FRONT_GRIP := Vector2(12,-29.5)
const BACK_GRIP := Vector2(10,-30.2)
const RIDE_PERIOD := 1.0

static func pedal(angle: float, rear: bool = false) -> Vector2:
	return CRANK+Vector2.from_angle(angle+(PI if rear else 0.0))*PEDAL_RADIUS

static func transform_point(pose: Dictionary, point: Vector2) -> Vector2:
	var transform: Transform2D = pose.get("bike_transform",Transform2D.IDENTITY)
	return transform*point
