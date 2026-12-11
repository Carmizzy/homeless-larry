extends RefCounted

static func run(check: Callable) -> void:
	var Poses = load("res://city/action_poses.gd")
	var PoseRig = load("res://city/pose_rig.gd")
	var Props = load("res://city/action_props.gd")
	var cuffed: Dictionary = Poses.pose("arrest",0.60)
	check.call(cuffed.has("body_facing"),"Arrest has an independent body turn before the cuffs close")
	if not cuffed.has("body_facing"):
		return
	var initial: Dictionary = Poses.pose("arrest",0.0)
	check.call(initial.get("body_facing",1.0)>0.99,"Larry initially faces the approaching officer")
	for t in [0.60,0.74,0.87,1.0]:
		var pose: Dictionary = Poses.pose("arrest",t)
		var cuff: Vector2 = Props.arrest_cuff(t)
		check.call(pose.body_facing < -0.99,"Larry stays turned away after being handcuffed at %.2f" % t)
		for facing in [1,-1]:
			var root: Vector2 = PoseRig.stage_point(pose,Vector2.ZERO,facing)
			var forward: Vector2 = PoseRig.stage_point(pose,Vector2.RIGHT,facing)-root
			var officer := Vector2(Props.arrest_officer_x(t)*facing,0)
			var wrist: Vector2 = PoseRig.stage_point(pose,pose.front_hand,facing)
			check.call(forward.x*(officer.x-root.x)<-1.0,"Officer stays behind cuffed Larry in facing %d at %.2f" % [facing,t])
			check.call(forward.x*(wrist.x-root.x)<-1.0,"Cuffed wrists stay behind Larry in facing %d at %.2f" % [facing,t])
			check.call(wrist.distance_to(Vector2(cuff.x*facing,cuff.y))<0.001,"Cuff contact follows the turned wrist in facing %d at %.2f" % [facing,t])
	var escorted: Dictionary = Poses.pose("arrest",1.0)
	check.call(escorted.offset.x < -36.9,"Cuffed Larry shuffles away from the officer after the turn")
	check.call(absf((Props.arrest_officer_x(1.0)-escorted.offset.x)-14.0)<0.001,"Officer maintains escort spacing while both move left")
	var before: Dictionary = Poses.pose("hydrant",0.0)
	var midpoint: Dictionary = Poses.pose("hydrant",0.50)
	for facing in [1,-1]:
		var hydrant_x: float = 50.0*facing
		var before_root: Vector2 = PoseRig.stage_point(before,Vector2.ZERO,facing)
		var midpoint_root: Vector2 = PoseRig.stage_point(midpoint,Vector2.ZERO,facing)
		var closer := absf(hydrant_x-before_root.x)-absf(hydrant_x-midpoint_root.x)
		check.call(absf(closer-6.0)<0.001,"Checkpoint brings Larry six units closer in facing %d" % facing)
	for t in [0.25,0.50,0.71]:
		var pose: Dictionary = Poses.pose("hydrant",t)
		var start: Vector2 = Props.hydrant_stream_start(pose)
		var waist := Vector2(pose.lean+pose.pelvis_shift+6,-19+pose.body_y)
		check.call(absf(pose.offset.x-6.0)<0.001,"Larry holds his closer checkpoint position at %.2f" % t)
		check.call(start.distance_to(pose.offset+waist)<0.001,"Checkpoint stream remains attached without a doubled approach offset at %.2f" % t)
		check.call(pose.stream_end.distance_to(Vector2(46,-5))<0.001,"Checkpoint stream still lands on the hydrant at %.2f" % t)
	var finished: Dictionary = Poses.pose("hydrant",1.0)
	check.call(absf(finished.offset.x+2.0)<0.001,"Checkpoint exit steps back eight units from the closer stance")
