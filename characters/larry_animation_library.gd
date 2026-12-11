extends RefCounted
## Bakes the same sampler used by gameplay into portable skeletal clips.

const Motion = preload("res://characters/larry_motion.gd")
const Rig = preload("res://characters/larry_skeleton.gd")
const CLIPS := ["idle","walk","run","jump","fall","land","crouch"]

static func add_to(model: Node3D) -> AnimationPlayer:
	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	model.add_child(player)
	var library := AnimationLibrary.new()
	for clip: String in CLIPS:
		var animation := Animation.new()
		animation.length = Motion.duration(clip)
		animation.loop_mode = Animation.LOOP_LINEAR if clip in ["idle","walk","run","crouch"] else Animation.LOOP_NONE
		var tracks := {}
		for bone: String in Rig.PARENTS:
			var ids: Array[int] = []
			for type in [Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]:
				var index := animation.add_track(type)
				animation.track_set_path(index,NodePath("Skeleton3D:"+bone))
				ids.append(index)
			tracks[bone] = ids
		var frames := int(ceil(animation.length*30))
		for frame in frames+1:
			var time := minf(float(frame)/30,animation.length)
			var pose := Motion.sample(clip,time)
			for bone: String in Rig.PARENTS:
				var parent: String = Rig.PARENTS[bone]
				var local: Transform3D = pose.bones[bone] if parent.is_empty() else pose.bones[parent].affine_inverse()*pose.bones[bone]
				animation.position_track_insert_key(tracks[bone][0],time,local.origin)
				animation.rotation_track_insert_key(tracks[bone][1],time,local.basis.get_rotation_quaternion())
				animation.scale_track_insert_key(tracks[bone][2],time,local.basis.get_scale())
		library.add_animation(clip,animation)
	player.add_animation_library("",library)
	return player
