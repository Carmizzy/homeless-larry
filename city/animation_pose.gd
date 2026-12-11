extends RefCounted
const PoseRig = preload("res://city/pose_rig.gd")
const Gait = preload("res://city/gait_pose.gd")
const Defaults = preload("res://city/pose_keys.gd")
const Stumble = preload("res://city/run_stumble.gd")
const Recovery = preload("res://city/stumble_recovery.gd")

const STANCE_FRACTION := 0.58
const IDLE_PERIOD := 5.6
const WALK_SPEED := Gait.WALK_SPEED
const RUN_SPEED := Gait.RUN_SPEED
const RUN_THRESHOLD := (WALK_SPEED+RUN_SPEED)*0.5

var state := "idle"
var clock := 0.0
var phase := 0.0
var movement := 0.0
var hurry := 0.0
var lean := 0.0
var landing := 0.0
var airborne := 0.0
var was_grounded := true
var previous_vertical := 0.0
var run_steps := 0
var stumble_count := 0
var stumble_elapsed := Stumble.DURATION
var stumble_foot := 1
var stumble_kind := "normal"
var stumble_start_phase := 0.0
var recovery_facing := 1

func stumble_duration() -> float:
	return Stumble.DURATION if stumble_kind=="normal" else Recovery.duration(stumble_kind)

func is_recovering() -> bool:
	return stumble_kind!="normal" and stumble_elapsed<stumble_duration()

func recovery_travel(age: float = -1.0) -> float:
	return 0.0 if stumble_kind=="normal" else Recovery.travel(stumble_kind,stumble_elapsed if age<0 else age)

func cancel_recovery() -> void:
	stumble_elapsed = stumble_duration()

func advance(delta: float, velocity: Vector2, grounded: bool, facing: int) -> void:
	if delta<=0:
		return
	if is_recovering():
		var used := minf(delta,stumble_duration()-stumble_elapsed)
		clock += used
		stumble_elapsed = minf(stumble_duration(),stumble_elapsed+used)
		phase = fposmod(stumble_start_phase+stumble_elapsed/Gait.period(1.0),2)
		state = ("stagger" if stumble_kind=="stagger" else "stumble_fall") if is_recovering() else "hurry"
		if delta-used>0.0000001:
			advance(delta-used,velocity,grounded,facing)
		return
	clock += delta
	stumble_elapsed = minf(stumble_duration(),stumble_elapsed+delta)
	var speed := absf(velocity.x)
	movement = move_toward(movement,clampf(speed/WALK_SPEED,0,1),delta*8)
	hurry = move_toward(hurry,1.0 if speed>RUN_THRESHOLD else 0.0,delta*6)
	airborne = move_toward(airborne,0.0 if grounded else 1.0,delta*12)
	# Backward local foot travel during stance exactly cancels forward world travel.
	var phase_distance := speed*delta/Gait.stride(hurry)
	var next_phase := phase+phase_distance
	if grounded and speed>RUN_THRESHOLD and phase_distance>0:
		# A full gait cycle has two actual footfalls. Count all half-cycle
		# crossings, including phase wraps and updates spanning several steps.
		var first := int(floor(phase*2+0.000001))+1
		var last := int(floor(next_phase*2+0.000001))
		for footfall in range(first,last+1):
			run_steps += 1
			if run_steps%25==0:
				stumble_count += 1
				stumble_foot = 1 if footfall%2==0 else -1
				var crossing := clampf((footfall*0.5-phase)/phase_distance,0,1)
				stumble_kind = "fall" if stumble_count%250==0 else ("stagger" if stumble_count%5==0 else "normal")
				if stumble_kind!="normal":
					# Stop ordinary footfalls at the exact trigger. The remainder
					# belongs to the recovery, even when one update spans many steps.
					var remaining := delta*(1-crossing)
					clock -= remaining
					stumble_elapsed = 0
					stumble_start_phase = fposmod(footfall*0.5,2)
					recovery_facing = facing
					phase = stumble_start_phase
					state = "stagger" if stumble_kind=="stagger" else "stumble_fall"
					was_grounded = grounded
					previous_vertical = velocity.y
					if remaining>0:
						advance(remaining,velocity,grounded,facing)
					return
				stumble_elapsed = minf(Stumble.DURATION,delta*(1-crossing))
	phase = fposmod(next_phase,2)
	lean = lerpf(lean,clampf(velocity.x*facing/RUN_SPEED,-1,1)*(0.6+1.3*hurry),minf(1,delta*10))
	landing *= exp(-16*delta)
	if grounded and not was_grounded:
		landing = clampf(previous_vertical/260.0,0.25,1)
	if not grounded:
		state = "jump" if velocity.y<0 else "fall"
	elif landing>0.12 and speed<15:
		state = "land"
	elif speed>RUN_THRESHOLD:
		state = "hurry"
	elif speed>5:
		state = "walk"
	else:
		state = "idle"
	was_grounded = grounded
	previous_vertical = velocity.y

func step_foot(cycle: float, amplitude: float, lift: float) -> Vector2:
	var normalized := fposmod(cycle,1)
	if normalized<STANCE_FRACTION:
		return Vector2(lerpf(amplitude,-amplitude,normalized/STANCE_FRACTION),-2)
	var swing := (normalized-STANCE_FRACTION)/(1-STANCE_FRACTION)
	return Vector2(lerpf(-amplitude,amplitude,swing),-2-sin(swing*PI)*lift)

func sample() -> Dictionary:
	if is_recovering():
		return Recovery.pose(stumble_kind,stumble_elapsed,stumble_start_phase,stumble_foot)
	var amplitude := lerpf(8.5,10,hurry)
	var lift := lerpf(4,7,hurry)
	var left := Vector2(-3,-2).lerp(step_foot(phase,amplitude,lift),movement)
	var right := Vector2(3,-2).lerp(step_foot(phase+0.5,amplitude,lift),movement)
	var rise := 1-smoothstep(-100.0,40.0,previous_vertical)
	var left_air := Vector2(-4,-2.5).lerp(Vector2(-4,-7),rise)
	var right_air := Vector2(3,-2).lerp(Vector2(2,-4),rise)
	left = left.lerp(left_air,airborne)
	right = right.lerp(right_air,airborne)
	var idle_phase := clock*TAU/IDLE_PERIOD
	var breathing := sin(idle_phase*2)*0.25
	var bob := -absf(sin(phase*TAU))*lerpf(0.6,1.1,hurry)
	var body_y := lerpf(breathing,bob,movement)*(1-airborne*0.8)+landing*2.5
	body_y += lerpf(2.5,4.4,hurry)*movement*(1-airborne)
	var idle_weight := (1-movement)*(1-airborne)*(1-minf(1,landing))
	var unsteady := (sin(idle_phase)*1.15+sin(idle_phase*2+0.8)*0.30)*idle_weight
	var pose := {
		"left_foot":left,"right_foot":right,"body_y":body_y,
		"swing":sin(phase*TAU)*lerpf(2.3,4.3,hurry)*movement*(1-airborne*0.7)+sin(idle_phase-0.3)*0.7*idle_weight,
		"lean":lean+unsteady,"blink":fposmod(clock,4.7)>4.53,
		"secondary":sin(phase*TAU-0.8)*movement*0.6+sin(idle_phase)*0.12,
		"head_offset":Vector2(sin(idle_phase-0.5)*0.45,sin(idle_phase*2)*0.3)*idle_weight,
		"torso_angle":sin(idle_phase-0.2)*0.035*idle_weight,
		"pelvis_shift":-sin(idle_phase)*0.3*idle_weight,
	}
	if airborne>0.05 or landing>0.05:
		var weight := maxf(airborne,minf(1,landing*2))
		pose["articulated"] = true
		pose["front_hand"] = Vector2(7,-10.5).lerp(Vector2(11,-18).lerp(Vector2(10,-28),rise),weight)
		pose["back_hand"] = Vector2(-7,-13).lerp(Vector2(-10,-18).lerp(Vector2(-8,-24),rise),weight)
		pose["front_elbow"] = Vector2(9,-20+body_y)
		pose["back_elbow"] = Vector2(-8,-21+body_y)
		if landing>0.05:
			pose.body_y = body_y+landing*3.5
			pose.front_hand = Vector2(8,-12+body_y)
			pose.back_hand = Vector2(-8,-12+body_y)
	var result := PoseRig.retarget(pose)
	var gait_weight := movement*(1-airborne)*(1-minf(1,landing*2))
	if gait_weight>0:
		var gait := Gait.pose(phase,hurry,lean)
		for field in gait:
			var fallback: Variant = Defaults.REST.get(field,0.0 if gait[field] is float else gait[field])
			var old: Variant = result.get(field,fallback)
			if gait[field] is Vector2:
				result[field] = old.lerp(gait[field],gait_weight)
			elif gait[field] is float or gait[field] is int:
				result[field] = lerpf(float(old),float(gait[field]),gait_weight)
			else:
				result[field] = gait[field] if gait_weight>0.5 else old
	if airborne>0 and airborne<1 and movement>0 and result.has("back_hand"):
		# Hands arc outside the shoulders while the running guard rises. A
		# straight blend cuts too close to the shoulder and whips the elbow.
		var lift_arc := sin(airborne*PI)*movement
		result.back_hand.x -= 4*lift_arc
		result.front_hand.x += 2.5*lift_arc
	result = Stumble.apply(result,stumble_elapsed,stumble_foot,1-airborne)
	return PoseRig.fit(result)

static func review_duration(name: String) -> float:
	if name=="idle":
		return IDLE_PERIOD
	if name=="run_stumble":
		return 2.0
	if name in ["run_stagger","run_fall"]:
		return 1.0+Recovery.duration("stagger" if name=="run_stagger" else "fall")
	return Gait.period(1.0 if name in ["run","hurry"] else 0.0)*6

static func review_pose(name: String, seconds: float) -> Dictionary:
	if name=="idle":
		var idle = load("res://city/animation_pose.gd").new()
		idle.clock = seconds
		return idle.sample()
	if name in ["run_stumble","run_stagger","run_fall"]:
		# Two ordinary footfalls lead into step 25. Use the live controller's
		# counter and overlay so deterministic seeking previews the real event.
		var running = load("res://city/animation_pose.gd").new()
		running.state = "hurry"
		running.hurry = 1.0
		running.movement = 1.0
		running.lean = 1.9
		var event := 250 if name=="run_fall" else (5 if name=="run_stagger" else 1)
		running.run_steps = event*25-2
		running.stumble_count = event-1
		var sample_time := seconds
		if name!="run_stumble":
			sample_time = minf(seconds,0.5+Recovery.duration("stagger" if name=="run_stagger" else "fall"))
		running.advance(sample_time,Vector2(RUN_SPEED,0),true,1)
		var result: Dictionary = running.sample()
		if name!="run_stumble":
			# Retain the recovered root in the final review hold. Live Larry
			# has already moved there through collision-aware physical travel.
			result["travel"] = running.recovery_travel()
		return result
	var running := 1.0 if name in ["run","hurry"] else 0.0
	return PoseRig.fit(Gait.pose(seconds/Gait.period(running),running,1.9 if running>0 else 0.6*WALK_SPEED/RUN_SPEED))
