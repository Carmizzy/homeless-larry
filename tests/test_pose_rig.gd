extends RefCounted

static func run(check: Callable) -> void:
	var Poses = load("res://city/action_poses.gd")
	var Rig = load("res://city/larry_rig.gd")
	var PoseRig = load("res://city/pose_rig.gd")
	check.call(Poses.pose("jab_1",0.4).has("front_shoulder"),"All action poses use the fixed-length taller skeleton")
	if not Poses.pose("jab_1",0.4).has("front_shoulder"):
		return
	for clip in Poses.CLIPS:
		var arm_error := 0.0
		var leg_error := 0.0
		var joint_step := 0.0
		var reach_error := 0.0
		var previous: Dictionary = {}
		for frame in 181:
			var pose: Dictionary = Poses.pose(clip.id,frame/180.0)
			for field in ["front_reach_error","back_reach_error","front_foot_reach_error","back_foot_reach_error"]:
				reach_error = maxf(reach_error,pose[field])
			if not previous.is_empty():
				for field in ["front_elbow","back_elbow","front_knee","back_knee"]:
					joint_step = maxf(joint_step,pose[field].distance_to(previous[field]))
			previous = pose
			for side in ["front","back"]:
				var shoulder: Vector2 = pose[side+"_shoulder"]
				var elbow: Vector2 = pose[side+"_elbow"]
				var hand: Vector2 = pose[side+"_hand"]
				var hip: Vector2 = pose[side+"_hip"]
				var knee: Vector2 = pose[side+"_knee"]
				var ankle: Vector2 = pose["right_foot" if side=="front" else "left_foot"]+Vector2(0,-1)
				arm_error = maxf(arm_error,maxf(absf(shoulder.distance_to(elbow)-Rig.UPPER_ARM),absf(elbow.distance_to(hand)-Rig.FOREARM)))
				leg_error = maxf(leg_error,maxf(absf(hip.distance_to(knee)-Rig.THIGH),absf(knee.distance_to(ankle)-Rig.SHIN)))
		check.call(arm_error<0.002,"Arms never stretch in "+clip.id)
		check.call(leg_error<0.002,"Legs never stretch in "+clip.id)
		check.call(joint_step<5,"Joints never flip between bend solutions in "+clip.id)
		check.call(reach_error<0.01,"Authored hands and feet stay within natural reach in "+clip.id)
	# Compare rendered endpoints in world space rather than the gait helper:
	# a foot that stays on the floor must not slide as Larry's root advances.
	for window in [["shop_enter",0.0,0.10],["sewer_enter",0.0,0.43],["rummage",0.0,0.18],["hydrant",0.86,1.0],["arrest",0.74,1.0]]:
		var slip := 0.0
		var planted_samples := 0
		var previous: Dictionary = {}
		for frame in 241:
			var t := lerpf(window[1],window[2],frame/240.0)
			var pose: Dictionary = Poses.pose(window[0],t)
			if not previous.is_empty():
				for field in ["left_foot","right_foot"]:
					var foot: Vector2 = PoseRig.stage_point(pose,pose[field])
					var old_foot: Vector2 = PoseRig.stage_point(previous,previous[field])
					if absf(foot.y+2)<0.00001 and absf(old_foot.y+2)<0.00001:
						planted_samples += 1
						slip = maxf(slip,absf(foot.x-old_foot.x))
			previous = pose
		check.call(planted_samples>20 and slip<0.001,"Grounded action feet stay planted in "+window[0])
