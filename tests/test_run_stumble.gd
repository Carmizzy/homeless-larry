extends RefCounted

static func runner(Model: GDScript):
	var model = Model.new()
	model.state = "hurry"
	model.movement = 1.0
	model.hurry = 1.0
	model.lean = 1.9
	return model

static func run(check: Callable) -> void:
	var Model = load("res://city/animation_pose.gd")
	var model = runner(Model)
	check.call(model.get("run_steps")!=null and model.get("stumble_count")!=null,"Running counts individual footfalls for the periodic stumble")
	if model.get("run_steps")==null:
		return
	var feet: Array = []
	for step in range(1,76):
		model.advance(0.25,Vector2(Model.RUN_SPEED,0),true,1)
		if step in [24,25,49,50,74,75]:
			check.call(model.run_steps==step and model.stumble_count==int(step/25),"Stumble cadence is exactly every 25 running footfalls: "+str(step))
		if step%25==0:
			feet.append(model.stumble_foot)
	check.call(feet==[-1,1,-1],"Successive 25-step stumbles alternate the landing foot")
	var large = runner(Model)
	var small = runner(Model)
	large.advance(6.5,Vector2(Model.RUN_SPEED,0),true,1)
	for frame in 390:
		small.advance(1.0/60,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(large.run_steps==26 and small.run_steps==26 and large.stumble_count==1 and small.stumble_count==1,"Counting every footfall is independent of update size")
	check.call(absf(large.stumble_elapsed-small.stumble_elapsed)<0.0001 and absf(large.stumble_elapsed-0.25)<0.0001,"Stumble age begins at the footfall within the update")
	var paused = [small.clock,small.phase,small.run_steps,small.stumble_elapsed]
	small.advance(0,Vector2(Model.RUN_SPEED,0),true,1)
	small.advance(-1,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(paused==[small.clock,small.phase,small.run_steps,small.stumble_elapsed],"Zero or negative updates do not move the stumble or step counter")
	var resumed = runner(Model)
	resumed.run_steps = 24
	for velocity in [Vector2(Model.WALK_SPEED,0),Vector2.ZERO]:
		resumed.advance(0.2,velocity,true,1)
	resumed.advance(0.4,Vector2(Model.RUN_SPEED,-100),false,1)
	check.call(resumed.run_steps==24 and resumed.stumble_count==0,"Walking, standing and airborne travel do not add running footfalls")
	for frame in 60:
		resumed.advance(1.0/60,Vector2(Model.RUN_SPEED,0),true,1)
		if resumed.run_steps==25:
			break
	check.call(resumed.run_steps==25 and resumed.stumble_count==1,"Stopping and resuming preserves progress toward step 25")
	var wrapping = runner(Model)
	wrapping.phase = 1.95
	wrapping.advance(0.1,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(wrapping.run_steps==1,"Footfalls are counted through the gait phase wrap")
	var mirrored = runner(Model)
	mirrored.advance(6.5,Vector2(-Model.RUN_SPEED,0),true,-1)
	check.call(mirrored.run_steps==large.run_steps and mirrored.stumble_count==large.stumble_count,"Both directions share the same 25-step cadence")
	geometry_checks(check,Model)
	special_checks(check,Model)

static func special_checks(check: Callable, Model: GDScript) -> void:
	var fifth = runner(Model)
	check.call(fifth.has_method("is_recovering"),"Locomotion supports a locked stagger or fall recovery")
	if not fifth.has_method("is_recovering"):
		return
	fifth.run_steps = 124
	fifth.stumble_count = 4
	fifth.advance(0.25,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(fifth.run_steps==125 and fifth.stumble_count==5 and fifth.stumble_kind=="stagger" and fifth.is_recovering(),"The fifth stumble staggers at running step 125")
	var frozen_steps: int = fifth.run_steps
	fifth.advance(0.7,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(fifth.run_steps==frozen_steps and fifth.stumble_count==5,"Recovery motion does not count extra running footfalls")
	var frozen = [fifth.clock,fifth.stumble_elapsed,fifth.recovery_travel(),fifth.sample()]
	fifth.advance(0,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(frozen==[fifth.clock,fifth.stumble_elapsed,fifth.recovery_travel(),fifth.sample()],"Pausing freezes the special pose, counter and cumulative travel")
	var large = runner(Model)
	var small = runner(Model)
	for model in [large,small]:
		model.run_steps = 124
		model.stumble_count = 4
	large.advance(2.0,Vector2(Model.RUN_SPEED,0),true,1)
	for frame in 120:
		small.advance(1.0/60,Vector2(Model.RUN_SPEED,0),true,1)
	check.call(large.run_steps==125 and small.run_steps==125 and large.stumble_count==5 and small.stumble_count==5,"Large updates stop counting at the fifth-stumble boundary")
	check.call(absf(large.stumble_elapsed-small.stumble_elapsed)<0.0001 and absf(large.recovery_travel()-small.recovery_travel())<0.001,"Special recovery timing and travel are independent of update size")
	for event in [10,250,500]:
		var milestone = runner(Model)
		milestone.run_steps = event*25-1
		milestone.stumble_count = event-1
		milestone.advance(0.25,Vector2(-Model.RUN_SPEED,0),true,-1)
		var expected := "fall" if event%250==0 else "stagger"
		check.call(milestone.stumble_count==event and milestone.stumble_kind==expected and milestone.is_recovering(),"Stumble "+str(event)+" selects "+expected+" with fall taking priority")
		check.call(milestone.recovery_facing==-1,"Recovery stores its original facing at milestone "+str(event))
		var recovery_steps: int = milestone.run_steps
		milestone.advance(milestone.stumble_duration()+0.01,Vector2.ZERO,true,-1)
		check.call(not milestone.is_recovering() and milestone.run_steps==recovery_steps and milestone.stumble_count==event,"Recovery completes without losing the milestone counters")
		var final_pose: Dictionary = milestone.sample()
		check.call(absf(final_pose.get("rotation",0.0))<0.01 and absf(final_pose.torso_angle)<0.5,"Larry is upright after recovering from "+expected)
	fifth.cancel_recovery()
	check.call(not fifth.is_recovering() and fifth.run_steps==125 and fifth.stumble_count==5,"Forced interruption cancels special motion while preserving counters")
	var Recovery = load("res://city/stumble_recovery.gd")
	var Gait = load("res://city/gait_pose.gd")
	var Stumble = load("res://city/run_stumble.gd")
	var PoseRig = load("res://city/pose_rig.gd")
	for kind in ["stagger","fall"]:
		var retained := true
		for age in [0.0,0.2,0.7,0.99]:
			var expected: Dictionary = PoseRig.fit(Stumble.apply(Gait.pose(0.5+age/Gait.period(1),1,1.9),age,-1))
			var actual: Dictionary = Recovery.pose(kind,age,0.5,-1)
			for field in ["torso_angle","body_y","head_offset","front_hand","back_hand"]:
				retained = retained and actual[field]==expected[field]
		check.call(retained,"The approved upper-body stumble leads into the "+kind+" unchanged")

static func geometry_checks(check: Callable, Model: GDScript) -> void:
	var Stumble = load("res://city/run_stumble.gd")
	var Gait = load("res://city/gait_pose.gd")
	var PoseRig = load("res://city/pose_rig.gd")
	var max_reach := 0.0
	var max_step := 0.0
	var foot_shift := 0.0
	for lead in [-1,1]:
		var previous: Dictionary = {}
		for frame in 181:
			var age: float = frame*Stumble.DURATION/180.0
			var base: Dictionary = Gait.pose((0.5 if lead==-1 else 1.0)+age/Gait.period(1.0),1.0,1.9)
			var pose: Dictionary = PoseRig.fit(Stumble.apply(base,age,lead))
			for field in ["front_reach_error","back_reach_error","front_foot_reach_error","back_foot_reach_error"]:
				max_reach = maxf(max_reach,pose[field])
			for field in ["left_foot","right_foot"]:
				foot_shift = maxf(foot_shift,pose[field].distance_to(base[field]))
			if not previous.is_empty():
				for field in ["front_elbow","back_elbow","front_knee","back_knee"]:
					max_step = maxf(max_step,pose[field].distance_to(previous[field]))
			previous = pose
	check.call(max_reach<0.01,"Stumbling keeps hands and feet within the fixed skeleton's natural reach")
	check.call(max_step<3,"The running stumble has continuous elbow and knee bends")
	check.call(foot_shift<0.001,"The running stumble preserves the running foot plants")
	var plain: Dictionary = Gait.pose(0.75,1.0,1.9)
	var peak: Dictionary = Stumble.apply(plain,0.23,-1)
	var done: Dictionary = Stumble.apply(plain,Stumble.DURATION,-1)
	check.call(peak.torso_angle>plain.torso_angle+0.2 and peak.body_y>plain.body_y+1,"Every 25th step visibly pitches Larry forward and lowers his weight")
	check.call(done==plain,"Larry returns exactly to the ordinary run after catching his balance")
