extends RefCounted

static func run(check: Callable, tree: SceneTree) -> void:
	var path := "res://characters/larry_motion.gd"
	check.call(FileAccess.file_exists(path),"New 3D Larry movement sampler exists")
	if not FileAccess.file_exists(path):
		return
	var motion = load(path)
	for clip in ["idle","walk","run","jump","fall","land","crouch"]:
		var first: Dictionary = motion.sample(clip,0.0)
		check.call(first.has("bones") and first.has("feet"),"3D movement supplies rig and contact poses: "+clip)
		var duration: float = motion.duration(clip)
		var previous: Dictionary = first
		for frame in 121:
			var pose: Dictionary = motion.sample(clip,duration*frame/120.0)
			for bone: Transform3D in pose.bones.values():
				check.call(bone.is_finite(),"Finite 3D bone transform: "+clip)
			for side in ["left","right"]:
				var upper: Vector3 = pose.bones[side+"_thigh"].origin
				var knee: Vector3 = pose.bones[side+"_shin"].origin
				var ankle: Vector3 = pose.bones[side+"_foot"].origin
				check.call(absf(upper.distance_to(knee)-motion.THIGH)<0.001,"Thigh does not stretch: "+clip)
				check.call(absf(knee.distance_to(ankle)-motion.SHIN)<0.001,"Shin does not stretch: "+clip)
				if pose.contacts[side]:
					check.call(absf(ankle.y-motion.ANKLE_Y)<0.001,"Supporting bare foot stays on pavement: "+clip)
			previous = pose
		if clip in ["idle","walk","run","crouch"]:
			var last: Dictionary = motion.sample(clip,duration)
			for bone in first.bones:
				check.call(first.bones[bone].is_equal_approx(last.bones[bone]),"Animation loops without a seam: "+clip+" / "+bone)
	var resting: Dictionary = motion.sample("idle",0)
	var sway: Dictionary = motion.sample("idle",0.8)
	check.call(resting.feet==sway.feet,"Idle sway keeps both feet fixed")
	check.call(not resting.bones.head.is_equal_approx(sway.bones.head),"Idle has visible head follow-through")
	var idle_min := INF
	var idle_max := -INF
	for frame in 60:
		var pose: Dictionary = motion.sample("idle",5.6*frame/60.0)
		idle_min = minf(idle_min,pose.bones.hips.origin.x)
		idle_max = maxf(idle_max,pose.bones.hips.origin.x)
	check.call(idle_max-idle_min>1.2,"Reworked idle visibly transfers weight between planted feet")
	var jump: Dictionary = motion.sample("jump",0.2)
	check.call(absf(jump.feet.left.y-jump.feet.right.y)>2.0,"Jump has a readable asymmetric knee tuck")
	var high_fall: Dictionary = motion.sample("fall",0)
	var low_fall: Dictionary = motion.sample("fall",motion.duration("fall"))
	check.call(high_fall.feet.left.y-low_fall.feet.left.y>2.0,"Falling extends the tucked leg toward landing")
	check.call(high_fall.feet.right.y-low_fall.feet.right.y>1.0,"Falling extends both legs with independent timing")
	check.call(motion.review_pose("fall",0).bones.hips.origin.y-motion.review_pose("fall",0.5).bones.hips.origin.y>10,"Fall preview shows actual downward root travel")
	var impact: Dictionary = motion.sample("land",0.09)
	var settle: Dictionary = motion.sample("land",0.29)
	check.call(impact.bones.hips.origin.y+2.0<settle.bones.hips.origin.y,"Landing absorbs weight quickly, then recovers")
	var crouched: Dictionary = motion.sample("crouch",1.2)
	check.call(crouched.bones.hips.origin.y<13.0,"Reworked crouch is a distinct low pose")
	check.call(crouched.bones.right_shin.origin.x-crouched.bones.left_shin.origin.x>7.0,"Crouch bends the knees outward for balance")
	check.call(motion.sample("crouch",0).bones.hips.origin.y>20 and motion.sample("crouch",5.6).bones.hips.origin.y>20,"Crouch review includes lowering and standing again")
	var rig = load("res://characters/larry_skeleton.gd")
	var rest: Dictionary = rig.rest_pose()
	for clip in ["idle","walk","run","jump","fall","land","crouch"]:
		for frame in 31:
			var pose: Dictionary = motion.sample(clip,motion.duration(clip)*frame/30.0)
			for side in ["left","right"]:
				var shoulder: Vector3 = pose.bones[side+"_arm"].origin
				var elbow: Vector3 = pose.bones[side+"_forearm"].origin
				var hand: Vector3 = pose.bones[side+"_hand"].origin
				check.call(absf(shoulder.distance_to(elbow)-rest[side+"_arm"].origin.distance_to(rest[side+"_forearm"].origin))<0.001,"Upper arm stays fixed in the reworked "+clip)
				check.call(absf(elbow.distance_to(hand)-rest[side+"_forearm"].origin.distance_to(rest[side+"_hand"].origin))<0.001,"Forearm stays fixed in the reworked "+clip)
	for boundary in [0.165,0.924]:
		var before: Dictionary = motion.review_pose("jump",boundary-0.0001)
		var after: Dictionary = motion.review_pose("jump",boundary+0.0001)
		for bone in before.bones:
			check.call(before.bones[bone].origin.distance_to(after.bones[bone].origin)<0.1,"Jump preview has continuous takeoff and touchdown: "+bone)
	for speed in [12.0,24.0,48.0,96.0]:
		var walking = motion.new()
		walking.advance(1.0,Vector2(speed,0),true)
		walking.phase = 0.1
		var before: Dictionary = walking.pose()
		walking.advance(0.001,Vector2(speed,0),true)
		var after: Dictionary = walking.pose()
		var displacement: float = (after.feet.left.z-before.feet.left.z)*motion.SCREEN_FORWARD+speed*0.001
		check.call(before.contacts.left and after.contacts.left and absf(displacement)<0.0001,"Supporting foot cancels world travel at speed "+str(speed))
	var live = motion.new()
	live.advance(0.2,Vector2(48,0),true)
	check.call(live.state=="walk","Live velocity selects walking")
	live.advance(0.2,Vector2(96,0),true)
	check.call(live.state=="run","Live velocity selects running")
	live.advance(0.1,Vector2(80,-220),false)
	check.call(live.state=="jump","Upward airborne motion selects jump")
	live.advance(0.1,Vector2(80,180),false)
	check.call(live.state=="fall","Downward airborne motion selects fall")
	live.advance(0.01,Vector2(0,0),true)
	check.call(live.state=="land","Ground contact triggers landing")
	var frozen: Dictionary = live.pose()
	live.advance(0.0,Vector2(96,0),true)
	check.call(live.pose()==frozen,"Zero-time advance freezes all movement")
	live.advance(0.7,Vector2.ZERO,true)
	check.call(live.state=="idle","Landing settles back to idle")
	var falling = motion.new()
	falling.advance(0.3,Vector2(0,400),false)
	for frame in 8:
		falling.advance(1.0/60,Vector2.ZERO,true)
		var landed: Dictionary = falling.pose()
		for side in ["left","right"]:
			check.call(absf(landed.feet[side].y-motion.ANKLE_Y)<0.001 and landed.contacts[side],"Touchdown plants the foot without a delayed upward retuck: "+side)
	for speed in [24.0,48.0,96.0]:
		for phase in 24:
			var moving_fall = motion.new()
			moving_fall.advance(1.0,Vector2(speed,400),false)
			moving_fall.advance(1.0/60,Vector2(speed,0),true)
			moving_fall.phase = phase/24.0
			var landed: Dictionary = moving_fall.pose()
			for side in ["left","right"]:
				if landed.contacts[side]:
					check.call(absf(landed.feet[side].y-motion.ANKLE_Y)<0.001,"Moving touchdown keeps the support target reachable: "+str(speed)+" / "+side)
