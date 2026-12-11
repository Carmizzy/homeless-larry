extends SceneTree

const Actions = preload("res://city/action_poses.gd")
const Locomotion = preload("res://city/animation_pose.gd")
const Rig = preload("res://city/larry_rig.gd")
const PoseRig = preload("res://city/pose_rig.gd")
const SAMPLES := 241
const OUTPUT := "res://artifacts/tall-rig-audit.json"

func _initialize() -> void:
	call_deferred("audit")

func maximum(stats: Dictionary, field: String, value: float, t: float) -> void:
	var previous: Dictionary = stats.get(field,{"value":-1.0,"t":0.0})
	if value>float(previous.value):
		stats[field] = {"value":value,"t":t}

func world_point(pose: Dictionary, point: Vector2) -> Vector2:
	return PoseRig.stage_point(pose,point)

func inspect(stats: Dictionary, pose: Dictionary, t: float, previous: Dictionary) -> void:
	maximum(stats,"front_reach_error",float(pose.get("front_reach_error",0.0)),t)
	maximum(stats,"back_reach_error",float(pose.get("back_reach_error",0.0)),t)
	maximum(stats,"front_foot_reach_error",float(pose.get("front_foot_reach_error",0.0)),t)
	maximum(stats,"back_foot_reach_error",float(pose.get("back_foot_reach_error",0.0)),t)
	var bones := [
		["front_upper_arm",pose.front_shoulder,pose.front_elbow,Rig.UPPER_ARM],
		["front_forearm",pose.front_elbow,pose.front_hand,Rig.FOREARM],
		["back_upper_arm",pose.back_shoulder,pose.back_elbow,Rig.UPPER_ARM],
		["back_forearm",pose.back_elbow,pose.back_hand,Rig.FOREARM],
		["front_thigh",pose.front_hip,pose.front_knee,Rig.THIGH],
		["front_shin",pose.front_knee,pose.right_foot+Vector2(0,-1),Rig.SHIN],
		["back_thigh",pose.back_hip,pose.back_knee,Rig.THIGH],
		["back_shin",pose.back_knee,pose.left_foot+Vector2(0,-1),Rig.SHIN],
	]
	var pose_error := 0.0
	for bone: Array in bones:
		var a: Vector2 = bone[1]
		var b: Vector2 = bone[2]
		var error := absf(a.distance_to(b)-float(bone[3]))
		pose_error += error
		maximum(stats,"max_bone_error",error,t)
		var by_bone: Dictionary = stats.bones
		maximum(by_bone,String(bone[0]),error,t)
	maximum(stats,"max_pose_total_bone_error",pose_error,t)
	stats.total_absolute_bone_error += pose_error
	if pose.has("hand_anchor") and t>=0.2 and t<=0.4:
		var anchor: Vector2 = pose.hand_anchor
		var hand: Vector2 = world_point(pose,pose.front_hand)
		maximum(stats,"entry_anchor_error",hand.distance_to(anchor),t)
		stats.entry_contact_samples += 1
	if not previous.is_empty():
		for joint: String in ["front_elbow","back_elbow","front_knee","back_knee"]:
			var point: Vector2 = pose[joint]
			var old_point: Vector2 = previous[joint]
			var steps: Dictionary = stats.max_joint_step
			maximum(steps,joint,point.distance_to(old_point),t)

func locomotion_pose(name: String, t: float) -> Dictionary:
	if name in ["idle","walk","hurry","run_stumble","run_stagger","run_fall"]:
		return Locomotion.review_pose(name,t*Locomotion.review_duration(name))
	var animation := Locomotion.new()
	animation.state = name
	animation.clock = t
	animation.phase = t
	match name:
		"jump":
			animation.airborne = 1.0
			animation.previous_vertical = -150.0
		"land":
			animation.landing = 1.0-t
	return animation.sample()

func audit() -> void:
	var clips: Array = []
	for clip: Dictionary in Actions.CLIPS:
		clips.append({"id":clip.id,"source":"action","duration":clip.duration})
	for name: String in ["idle","walk","hurry","run_stumble","run_stagger","run_fall","jump","land"]:
		clips.append({"id":name,"source":"locomotion","duration":Locomotion.review_duration(name) if name in ["idle","walk","hurry","run_stumble","run_stagger","run_fall"] else 1.0})
	var report := {
		"samples_per_clip":SAMPLES,
		"units":"native character pixels before facing, scene scale or camera scale",
		"entry_contact_window":[0.2,0.4],
		"bone_measurement":"Independent distances between returned geometry points; eight bones per pose. Feet use the renderer's ankle offset (0,-1).",
		"locomotion_sampling":"Idle, walk and hurry: full deterministic studio review loops using the gameplay sampler. Running stumble, stagger and fall: complete controller-seeded event previews. Hurry is the running state. Jump: settled airborne pose; land: landing impulse decreases from 1 to 0.",
		"expected_lengths":{"upper_arm":Rig.UPPER_ARM,"forearm":Rig.FOREARM,"thigh":Rig.THIGH,"shin":Rig.SHIN},
		"source_sha256":{
			"action_poses.gd":FileAccess.get_sha256("res://city/action_poses.gd"),
			"action_tracks.gd":FileAccess.get_sha256("res://city/action_tracks.gd"),
			"interaction_tracks.gd":FileAccess.get_sha256("res://city/interaction_tracks.gd"),
			"pose_keys.gd":FileAccess.get_sha256("res://city/pose_keys.gd"),
			"animation_pose.gd":FileAccess.get_sha256("res://city/animation_pose.gd"),
			"gait_pose.gd":FileAccess.get_sha256("res://city/gait_pose.gd"),
			"run_stumble.gd":FileAccess.get_sha256("res://city/run_stumble.gd"),
			"stumble_recovery.gd":FileAccess.get_sha256("res://city/stumble_recovery.gd"),
			"bicycle_motion.gd":FileAccess.get_sha256("res://city/bicycle_motion.gd"),
			"bicycle_dismount.gd":FileAccess.get_sha256("res://city/bicycle_dismount.gd"),
			"bicycle_layout.gd":FileAccess.get_sha256("res://city/bicycle_layout.gd"),
			"victory_motion.gd":FileAccess.get_sha256("res://city/victory_motion.gd"),
			"pose_rig.gd":FileAccess.get_sha256("res://city/pose_rig.gd"),
			"larry_rig.gd":FileAccess.get_sha256("res://city/larry_rig.gd"),
		},
		"clips":[],
		"max_bone_error":0.0,
		"max_reach_error":0.0,
		"total_absolute_bone_error":0.0,
	}
	for clip: Dictionary in clips:
		var stats := {"id":clip.id,"source":clip.source,"duration":clip.duration,"samples":SAMPLES,"bones":{},"max_joint_step":{},"total_absolute_bone_error":0.0,"entry_contact_samples":0}
		var previous: Dictionary = {}
		for index in SAMPLES:
			var t := index/float(SAMPLES-1)
			var pose: Dictionary = Actions.pose(clip.id,t) if clip.source=="action" else locomotion_pose(clip.id,t)
			inspect(stats,pose,t,previous)
			previous = pose
		stats.front_reach_error["seconds"] = float(stats.front_reach_error.t)*float(clip.duration)
		stats.back_reach_error["seconds"] = float(stats.back_reach_error.t)*float(clip.duration)
		report.clips.append(stats)
		report.max_bone_error = maxf(report.max_bone_error,stats.max_bone_error.value)
		for field in ["front_reach_error","back_reach_error","front_foot_reach_error","back_foot_reach_error"]:
			report.max_reach_error = maxf(report.max_reach_error,stats[field].value)
		report.total_absolute_bone_error += stats.total_absolute_bone_error
		print("RIG FEET %s/%s front %.4f @ %.4f back %.4f @ %.4f" % [clip.source,clip.id,stats.front_foot_reach_error.value,stats.front_foot_reach_error.t,stats.back_foot_reach_error.value,stats.back_foot_reach_error.t])
		var contact := ""
		if stats.has("entry_anchor_error"):
			contact = " anchor %.4f @ %.4f" % [stats.entry_anchor_error.value,stats.entry_anchor_error.t]
		print("RIG AUDIT %s/%s front %.4f @ %.4f back %.4f @ %.4f bone %.8f%s" % [clip.source,clip.id,stats.front_reach_error.value,stats.front_reach_error.t,stats.back_reach_error.value,stats.back_reach_error.t,stats.max_bone_error.value,contact])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://artifacts"))
	var file := FileAccess.open(OUTPUT,FileAccess.WRITE)
	if file==null:
		printerr("RIG AUDIT: cannot write ",OUTPUT)
		quit(1)
		return
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("RIG AUDIT COMPLETE: %d poses, %d bone measurements; max bone error %.8f; total absolute error %.8f; %s" % [clips.size()*SAMPLES,clips.size()*SAMPLES*8,report.max_bone_error,report.total_absolute_bone_error,ProjectSettings.globalize_path(OUTPUT)])
	quit(0 if float(report.max_bone_error)<0.001 and float(report.max_reach_error)<0.01 else 1)
