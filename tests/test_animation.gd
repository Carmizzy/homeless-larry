extends RefCounted

static func run(check: Callable) -> void:
	var Model = load("res://city/animation_pose.gd")
	check.call(Model.has_method("review_pose"),"Walk and run expose deterministic review cycles")
	if not Model.has_method("review_pose"):
		return
	gait_checks(check,Model)
	gait_quality_checks(check,Model)
	transition_checks(check,Model)
	var model = Model.new()
	model.advance(1.0/60,Vector2.ZERO,true,1)
	check.call(model.state=="idle","Stationary Larry uses the idle animation")
	var first: Dictionary = model.sample()
	for frame in 60:
		model.advance(1.0/60,Vector2.ZERO,true,1)
	var idle: Dictionary = model.sample()
	check.call(idle.left_foot==first.left_foot and idle.right_foot==first.right_foot,"Breathing never slides the planted idle feet")
	check.call(not is_equal_approx(idle.body_y,first.body_y),"Idle breathing moves the torso subtly")
	check.call(absf(idle.lean-first.lean)>0.7,"Idle includes an uneven drunken sway")
	var idle_loop = Model.new()
	var loop_start: Dictionary = idle_loop.sample()
	idle_loop.clock = 5.6
	var loop_end: Dictionary = idle_loop.sample()
	check.call(absf(loop_start.lean-loop_end.lean)<0.001,"Drunken sway repeats without a loop seam")
	check.call(absf(loop_start.body_y-loop_end.body_y)<0.001,"Breathing meets the idle loop boundary")
	check.call(loop_start.head_offset.distance_to(loop_end.head_offset)<0.001,"Delayed head sway meets the idle loop boundary")
	for frame in 30:
		model.advance(1.0/60,Vector2(Model.WALK_SPEED,0),true,1)
	check.call(model.state=="walk","Walking speed selects the walk cycle")
	var walk: Dictionary = model.sample()
	for frame in 7:
		model.advance(1.0/60,Vector2(Model.WALK_SPEED,0),true,1)
	check.call(model.sample().left_foot!=walk.left_foot,"Walking articulates the feet over time")
	var walk_lean: float = model.sample().lean
	for frame in 40:
		model.advance(1.0/60,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(model.state=="hurry","Hurrying has a distinct motion state")
	check.call(model.sample().lean>walk_lean,"Hurrying leans the body forward")
	model.advance(1.0/60,Vector2(90,-250),false,1)
	check.call(model.state=="jump","Upward flight selects ascent animation")
	for frame in 15:
		model.advance(1.0/60,Vector2(90,-120),false,1)
	var rising: Dictionary = model.sample()
	check.call(rising.left_foot.y < -2,"Ascent tucks the feet")
	for frame in 15:
		model.advance(1.0/60,Vector2(90,240),false,1)
	check.call(model.state=="fall","Downward flight selects descent animation")
	check.call(model.sample().left_foot.y>rising.left_foot.y,"Descent extends the legs for landing")
	model.advance(1.0/60,Vector2.ZERO,true,1)
	check.call(model.state=="land","Ground contact starts the landing settle")
	var landing_body: float = model.sample().body_y
	for frame in 45:
		model.advance(1.0/60,Vector2.ZERO,true,1)
	check.call(model.state=="idle","Landing settles back into idle")
	check.call(model.sample().body_y<landing_body,"Landing compression relaxes after impact")
	for speed in [Model.WALK_SPEED,Model.RUN_SPEED]:
		var walker = Model.new()
		for frame in 60:
			walker.advance(1.0/60,Vector2(speed,0),true,1)
		var previous: Dictionary = walker.sample()
		var previous_world_x: float = previous.left_foot.x
		var root_x := 0.0
		var worst_slide := 0.0
		var contact_samples := 0
		for frame in 240:
			walker.advance(1.0/240,Vector2(speed,0),true,1)
			root_x += speed/240.0
			var pose: Dictionary = walker.sample()
			var world_x: float = root_x+pose.left_foot.x
			# A recovering toe can skim the floor just before touchdown; contact
			# metadata separates that from two actual planted-foot samples.
			if previous.left_planted and pose.left_planted and absf(previous.left_foot.y+2)<0.00001 and absf(pose.left_foot.y+2)<0.00001:
				contact_samples += 1
				worst_slide = maxf(worst_slide,absf(world_x-previous_world_x))
			previous = pose
			previous_world_x = world_x
		check.call(contact_samples>20,"Gait includes readable stance contact at speed "+str(speed))
		check.call(worst_slide<0.02,"Stance foot stays planted in world space at speed "+str(speed))

static func gait_checks(check: Callable, Model: GDScript) -> void:
	for name in ["walk","run"]:
		var duration: float = Model.review_duration(name)
		var first: Dictionary = Model.review_pose(name,0)
		var last: Dictionary = Model.review_pose(name,duration)
		var seam := 0.0
		var reach := 0.0
		var flight := 0
		var body_tilt := 0.0
		var min_hand := 100.0
		var max_hand := -100.0
		var previous: Dictionary = {}
		var joint_step := 0.0
		for field in ["left_foot","right_foot","front_hand","back_hand","front_elbow","back_elbow","front_knee","back_knee","head_offset"]:
			seam = maxf(seam,first[field].distance_to(last[field]))
		for frame in 721:
			var pose: Dictionary = Model.review_pose(name,duration*frame/720.0)
			if pose.left_foot.y<-2.01 and pose.right_foot.y<-2.01:
				flight += 1
			for field in ["front_reach_error","back_reach_error","front_foot_reach_error","back_foot_reach_error"]:
				reach = maxf(reach,pose[field])
			if not previous.is_empty():
				for field in ["front_knee","back_knee","front_elbow","back_elbow"]:
					joint_step = maxf(joint_step,pose[field].distance_to(previous[field]))
			previous = pose
			body_tilt = maxf(body_tilt,absf(pose.torso_angle-first.torso_angle))
			min_hand = minf(min_hand,pose.front_hand.x)
			max_hand = maxf(max_hand,pose.front_hand.x)
		check.call(seam<0.001,"Drunken "+name+" returns to the same pose at the loop boundary")
		check.call(reach<0.01,"Drunken "+name+" stays within natural arm and leg reach")
		check.call(joint_step<3.0,"Drunken "+name+" has continuous knee and elbow bends")
		check.call(body_tilt>0.05,"Drunken "+name+" includes uneven upper-body balance")
		check.call(max_hand-min_hand>6,"Drunken "+name+" has readable arm movement")
		check.call((flight>15) if name=="run" else (flight==0),"Run has a flight phase while walking keeps support on the ground: "+name)

static func transition_checks(check: Callable, Model: GDScript) -> void:
	var model = Model.new()
	var previous: Dictionary = {}
	var arm_step := 0.0
	var knee_step := 0.0
	var reach_error := 0.0
	var speed := 0.0
	for frame in 648:
		var time := frame/240.0
		var requested: float = 0.0 if time<0.2 else (Model.WALK_SPEED if time<1.1 else Model.RUN_SPEED)
		speed = move_toward(speed,requested,880.0/240)
		var grounded := time<=2.0
		model.advance(1.0/240,Vector2(speed,0 if grounded else -310+(time-2.0)*780),grounded,1)
		var pose: Dictionary = model.sample()
		for field in ["front_reach_error","back_reach_error","front_foot_reach_error","back_foot_reach_error"]:
			reach_error = maxf(reach_error,pose[field])
		if not previous.is_empty():
			for field in ["front_elbow","back_elbow"]:
				arm_step = maxf(arm_step,pose[field].distance_to(previous[field]))
			for field in ["front_knee","back_knee"]:
				knee_step = maxf(knee_step,pose[field].distance_to(previous[field]))
		previous = pose
	check.call(arm_step<4,"Walk to run to jump keeps continuous elbow bends through the apex")
	check.call(knee_step<3.5,"Walk to run to jump keeps continuous knee recovery through the apex")
	check.call(reach_error<0.01,"Accelerating and jumping out of a run keeps hands and feet reachable")

static func gait_quality_checks(check: Callable, Model: GDScript) -> void:
	for name in ["walk","run"]:
		var min_hip := 100.0
		var max_hip := -100.0
		var max_knee_fold := 0.0
		var max_joint_step := 0.0
		var previous: Dictionary = {}
		var duration: float = Model.review_duration(name)
		for frame in int(round(duration*60))+1:
			var pose: Dictionary = Model.review_pose(name,frame/60.0)
			min_hip = minf(min_hip,pose.hip.y)
			max_hip = maxf(max_hip,pose.hip.y)
			for side in ["front","back"]:
				var hip: Vector2 = pose[side+"_hip"]
				var knee: Vector2 = pose[side+"_knee"]
				var ankle: Vector2 = pose["right_foot" if side=="front" else "left_foot"]+Vector2(0,-1)
				var fold := PI-absf((hip-knee).angle_to(ankle-knee))
				max_knee_fold = maxf(max_knee_fold,rad_to_deg(fold))
			if not previous.is_empty():
				for field in ["front_knee","back_knee","front_elbow","back_elbow"]:
					max_joint_step = maxf(max_joint_step,pose[field].distance_to(previous[field]))
			previous = pose
		check.call(max_hip-min_hip<(0.7 if name=="walk" else 1.2),name+" keeps a stable pelvis instead of pogo motion")
		check.call(max_hip<(-19.0 if name=="walk" else -17.5),name+" keeps Larry tall instead of forcing a deep squat")
		check.call(max_knee_fold<(95 if name=="walk" else 120),name+" has a readable passing leg without extreme knee folding")
		check.call(max_joint_step<(3 if name=="walk" else 4),name+" has smooth joint travel at the actual 60 Hz game rate")
