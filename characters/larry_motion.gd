extends RefCounted
## Deterministic 3D movement authored for Scruffy Charm, with the old gait as
## timing/character reference. All joints and foot contacts are solved in 3D.

const Rig = preload("res://characters/larry_skeleton.gd")
const THIGH := 9.108787
const SHIN := 10.707474
const ANKLE_Y := 2.2
const WALK_PERIOD := 2.0/3.0
const RUN_PERIOD := 0.5
const SCREEN_FORWARD := 0.8910065242 # sin(63 degrees), the city view direction.
const LAND_DURATION := 0.42

var state := "idle"
var clock := 0.0
var phase := 0.0
var movement := 0.0
var hurry := 0.0
var airborne := 0.0
var was_grounded := true
var vertical := 0.0
var descent := 0.0
var land_age := LAND_DURATION
var crouch_weight := 0.0

static func duration(clip: String) -> float:
	match clip:
		"idle": return 5.6
		"walk": return WALK_PERIOD*2
		"run": return RUN_PERIOD*2
		"jump": return 0.4
		"fall": return 0.5
		"land": return LAND_DURATION
		"crouch": return 5.6
	return 1.0

static func solve(root: Vector3, target: Vector3, a: float, b: float, pole: Vector3) -> Array[Vector3]:
	var difference := target-root
	var distance := clampf(difference.length(),absf(a-b)+0.0001,a+b-0.0001)
	var axis := difference.normalized()
	var direction := pole-axis*pole.dot(axis)
	if direction.length_squared()<0.000001:
		direction = Vector3.RIGHT
	direction = direction.normalized()
	var along := (a*a-b*b+distance*distance)/(2*distance)
	var knee := root+axis*along+direction*sqrt(maxf(0,a*a-along*along))
	return [knee,root+axis*distance]

static func align(rest: Vector3, current: Vector3) -> Basis:
	return Basis(Quaternion(rest.normalized(),current.normalized()))

static func step(cycle: float, running: float, side: float) -> Dictionary:
	var p := fposmod(cycle,1.0)
	var support := lerpf(0.60,0.39,running)+side*0.018
	var period := lerpf(WALK_PERIOD,RUN_PERIOD,running)
	var speed := lerpf(48.0,96.0,running)
	var reach := speed*period*support/(2*SCREEN_FORWARD)
	if p<support:
		return {"forward":lerpf(reach,-reach,p/support),"lift":0.0,"roll":0.0,"contact":true}
	var u := (p-support)/(1-support)
	var heel := (729.0/16)*u*u*pow(1-u,4)
	return {"forward":lerpf(-reach,reach,smoothstep(0,1,u)),
		"lift":lerpf((3.4+side*0.35)*pow(sin(u*PI),2),(7.2+side*0.35)*heel,running),
		"roll":lerpf(-0.22,-0.48,running)*sin(u*TAU)*pow(sin(u*PI),2),"contact":false}

static func landing_compression(age: float) -> float:
	var impact := smoothstep(0,0.08,age)*(1-smoothstep(0.08,0.30,age))
	var rebound := sin(clampf((age-0.24)/0.18,0,1)*PI)
	return impact-0.12*rebound*rebound

static func crouch_cycle(seconds: float) -> float:
	var t := fposmod(seconds,5.6)
	return smoothstep(0,0.55,t)*(1-smoothstep(4.4,5.25,t))

static func sample(clip: String, seconds: float, options: Dictionary = {}) -> Dictionary:
	var rest := Rig.rest_pose()
	var bones := rest.duplicate()
	var running: float = options.get("hurry",1.0 if clip=="run" else 0.0)
	var moving: float = options.get("movement",1.0 if clip in ["walk","run"] else 0.0)
	var clock_time: float = options.get("clock",seconds)
	var p: float = options.get("phase",seconds/lerpf(WALK_PERIOD,RUN_PERIOD,running))
	var beat := p*TAU
	var idle := lerpf(clock_time*TAU/5.6,p*PI,moving)
	var air: float = options.get("airborne",1.0 if clip in ["jump","fall"] else 0.0)
	var foot_air: float = options.get("foot_airborne",air)
	var rise: float = options.get("rise",1.0-clampf(seconds/duration("jump"),0,1) if clip=="jump" else 0.0)
	var crouch: float = options.get("crouch",crouch_cycle(seconds) if clip=="crouch" else 0.0)
	var land_age: float = options.get("land_age",seconds if clip=="land" else LAND_DURATION)
	var land: float = options.get("land",landing_compression(land_age))
	var follow := sin(clampf((land_age-0.05)/0.37,0,1)*PI)
	var drop: float = options.get("drop",smoothstep(0,duration("fall"),seconds) if clip=="fall" else 0.0)
	var tuck := 0.45+0.55*sin((1-clampf(rise,0,1))*PI*0.85)
	var ground_move := moving*(1-air)*(1-crouch)
	var foot_move := moving*(1-foot_air)*(1-crouch)
	var sway := lerpf(0.70*sin(idle)+0.12*sin(idle*2-0.4),0.80*sin(p*PI-0.25)+0.10*sin(beat),ground_move)
	sway *= 1-air*0.65
	var hip_y := lerpf(20.4+0.28*sin(idle*2-0.3),lerpf(17.9,16.9,running)+cos(beat*2-0.2)*lerpf(0.30,0.68,running),ground_move)
	hip_y = lerpf(hip_y,19.7-tuck*2.0+drop*0.6,air)
	hip_y = lerpf(hip_y,12.3+0.12*sin(idle*2),crouch)-land*4.7
	var hip_forward := lerpf(0.35*sin(idle-0.3),0.50*sin(p*PI-0.2)+running*0.6,ground_move)
	hip_forward = lerpf(hip_forward,-2.1,crouch)-land*0.65
	var hips := Vector3(sway,hip_y,hip_forward)
	# On touchdown the feet plant before the upper body finishes its air blend.
	# Lower the pelvis as needed so every support target remains reachable.
	if foot_air<0.001 and foot_move>0:
		for side in [-1.0,1.0]:
			var support := step(p+(0.0 if side<0 else 0.5),running,side)
			if support.contact:
				var forward: float = support.forward*foot_move-hips.z
				var reach_y := sqrt(maxf(0,pow(THIGH+SHIN-0.05,2)-hips.x*hips.x-forward*forward))
				hips.y = minf(hips.y,ANKLE_Y+reach_y)
	var lean := lerpf(0.065+sin(idle-0.2)*0.035,lerpf(0.12,0.34,running)+0.045*sin(p*PI-0.3),ground_move)
	lean = lerpf(lean,lerpf(0.19,0.08,drop),air)
	lean = lerpf(lean,0.28,crouch)+land*0.16
	var torso_basis := Basis.from_euler(Vector3(lean,0.065*sin(beat-0.35)*ground_move,-sway*0.065))
	var spine := Transform3D(torso_basis,hips+torso_basis*Vector3(0,11,0))
	bones.hips = Transform3D(Basis.from_euler(Vector3(0,0,-sway*0.018)),hips)
	bones.spine = spine
	var head_basis := torso_basis*Basis.from_euler(Vector3(0.055*sin(idle-0.75)-ground_move*0.065*sin(beat-0.85)+follow*0.10,-0.045*sin(idle-0.65),0.035*sin(idle-0.8)))
	bones.head = Transform3D(head_basis,spine*Vector3(0,11+0.15*sin(idle*2-0.6)-follow*0.45,2))
	var pack_lag := 0.045*sin(idle-0.9)+ground_move*lerpf(0.075,0.13,running)*sin(beat-0.95)+follow*0.15
	bones.pack = Transform3D(torso_basis*Basis.from_euler(Vector3(pack_lag,0,0.035*sin(p*PI-0.8)*ground_move)),spine*Vector3(0,-4-follow*0.55,-4.6))
	var blink_phase := fposmod(clock_time,5.6)
	var blink := 1.0-0.88*smoothstep(0,0.10,blink_phase-4.2)*(1-smoothstep(0.10,0.24,blink_phase-4.2))
	blink *= 1.0-0.55*smoothstep(0,0.06,blink_phase-4.52)*(1-smoothstep(0.06,0.16,blink_phase-4.52))
	for side: String in ["left","right"]:
		var sign_side := -1.0 if side=="left" else 1.0
		var offset := 0.0 if side=="left" else 0.5
		var foot := step(p+offset,running,sign_side)
		var ankle := Vector3(sign_side*2.8,ANKLE_Y+foot.lift*foot_move,sign_side*0.15+foot.forward*foot_move)
		var lifted := 1.4+6.5*tuck if side=="left" else 0.9+4.3*tuck
		var extended := 0.7 if side=="left" else 1.3
		ankle.y = lerpf(ankle.y,ANKLE_Y+lerpf(lifted,extended,drop),foot_air)
		var air_forward := lerpf(-6.5*tuck,1.6,drop) if side=="left" else lerpf(4.0*tuck,4.0,drop)
		ankle.z = lerpf(ankle.z,sign_side*0.15+air_forward,foot_air)
		var hip := hips+Vector3(sign_side*2.8,0,sign_side*0.15)
		var knee_pole := Vector3(sign_side*crouch*0.65,0,1)
		var leg := solve(hip,ankle,THIGH,SHIN,knee_pole)
		var rest_thigh: Vector3 = rest[side+"_shin"].origin-rest[side+"_thigh"].origin
		var rest_shin: Vector3 = rest[side+"_foot"].origin-rest[side+"_shin"].origin
		bones[side+"_thigh"] = Transform3D(align(rest_thigh,leg[0]-hip),hip)
		bones[side+"_shin"] = Transform3D(align(rest_shin,leg[1]-leg[0]),leg[0])
		bones[side+"_foot"] = Transform3D(Basis(Vector3.RIGHT,foot.roll*foot_move+foot_air*lerpf(0.30,-0.10,drop)),leg[1])
		var shoulder: Vector3 = spine*Vector3(sign_side*5,1.9,0.85)
		var swing := sin(beat+offset*TAU)
		var upper_angle := -0.08+sign_side*0.055+0.045*sin(idle-0.7+sign_side*0.4)
		upper_angle = lerpf(upper_angle,-0.06+lerpf(0.46,0.92,running)*swing,ground_move)
		var bend := lerpf(0.16,lerpf(0.24,1.00,running),ground_move)
		var ascent_arm := -0.70-tuck*0.55 if side=="left" else 0.25-tuck*0.15
		var falling_arm := -0.45 if side=="left" else -0.65
		upper_angle = lerpf(upper_angle,lerpf(ascent_arm,falling_arm,drop),air)
		bend = lerpf(bend,lerpf(0.95 if side=="left" else 1.15,0.50 if side=="left" else 0.70,drop),air)
		upper_angle = lerpf(upper_angle,-0.50 if side=="left" else -0.88,crouch)
		bend = lerpf(bend,0.9 if side=="left" else 0.65,crouch)
		upper_angle += land*(0.12 if side=="left" else -0.35)
		bend += land*0.25
		var arm_basis := torso_basis*Basis.from_euler(Vector3(upper_angle,0,sign_side*(0.065+air*0.17+crouch*0.06)))
		var elbow: Vector3 = shoulder+arm_basis*(rest[side+"_forearm"].origin-rest[side+"_arm"].origin)
		var fore_basis := arm_basis*Basis(Vector3.RIGHT,-bend)
		var hand: Vector3 = elbow+fore_basis*(rest[side+"_hand"].origin-rest[side+"_forearm"].origin)
		bones[side+"_arm"] = Transform3D(arm_basis,shoulder)
		bones[side+"_forearm"] = Transform3D(fore_basis,elbow)
		bones[side+"_hand"] = Transform3D(fore_basis,hand)
		var eye_position: Vector3 = bones.head*(rest[side+"_eye"].origin-rest.head.origin)
		bones[side+"_eye"] = Transform3D(head_basis.scaled_local(Vector3(1,blink,1)),eye_position)
	var contacts := {}
	var feet := {}
	for side: String in ["left","right"]:
		feet[side] = bones[side+"_foot"].origin
		contacts[side] = foot_air<0.001 and (foot_move<0.001 or step(p+(0.0 if side=="left" else 0.5),running,-1 if side=="left" else 1).contact)
	return {"bones":bones,"feet":feet,"contacts":contacts,"clip":clip}

func advance(delta: float, velocity: Vector2, grounded: bool, crouching: bool = false) -> void:
	if delta<=0:
		return
	clock += delta
	var speed := absf(velocity.x)
	hurry = move_toward(hurry,clampf((speed-48)/48,0,1),delta*5)
	movement = move_toward(movement,clampf(speed/48,0,1),delta*9)
	airborne = move_toward(airborne,0.0 if grounded else 1.0,delta*14)
	crouch_weight = move_toward(crouch_weight,1.0 if crouching else 0.0,delta*8)
	# Short steps at low speeds retain cadence: amplitude already includes movement.
	phase += speed*delta/(lerpf(48.0,96.0,hurry)*lerpf(WALK_PERIOD,RUN_PERIOD,hurry)*maxf(movement,0.001))
	if grounded and not was_grounded:
		land_age = 0
	else:
		land_age = minf(LAND_DURATION,land_age+delta)
	vertical = velocity.y
	if not grounded:
		descent = clampf(vertical/280.0,0,1)
	if not grounded:
		state = "jump" if velocity.y<0 else "fall"
	elif crouching:
		state = "crouch"
	elif land_age<LAND_DURATION:
		state = "land"
	elif speed>72:
		state = "run"
	elif speed>5:
		state = "walk"
	else:
		state = "idle"
	was_grounded = grounded

func pose() -> Dictionary:
	return sample(state,clock,{"phase":phase,"clock":clock,"movement":movement,"hurry":hurry,
		"airborne":airborne,"foot_airborne":0.0 if was_grounded else airborne,
		"rise":clampf(-vertical/240.0,0,1),"drop":descent,"crouch":crouch_weight,
		"land_age":land_age})

static func review_pose(clip: String, seconds: float) -> Dictionary:
	if clip=="fall":
		return translated(sample("fall",seconds),12*(1-smoothstep(0,duration("fall"),seconds)))
	if clip!="jump":
		return sample(clip,seconds)
	var u := clampf(seconds/1.1,0,1)
	if u<0.15:
		return sample("idle",seconds,{"crouch":sin(u/0.15*PI)*0.25})
	if u>=0.84:
		return sample("land",(u-0.84)/0.16*LAND_DURATION,{"clock":seconds})
	var flight := (u-0.15)/0.69
	var air := smoothstep(0,0.12,flight)*(1-smoothstep(0.86,1,flight))
	var rise := 1-smoothstep(0.1,0.55,flight)
	var pose := sample("idle",seconds,{"airborne":air,"rise":rise,"drop":smoothstep(0.48,0.92,flight)})
	return translated(pose,16*sin(flight*PI))

static func translated(pose: Dictionary, height: float) -> Dictionary:
	var lift := Vector3(0,height,0)
	for bone: String in pose.bones:
		pose.bones[bone].origin += lift
	for side: String in pose.feet:
		pose.feet[side] += lift
		pose.contacts[side] = false
	return pose
