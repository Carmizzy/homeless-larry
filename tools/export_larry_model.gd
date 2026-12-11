extends SceneTree

func _initialize() -> void:
	call_deferred("export_model")

func export_model() -> void:
	var model = load("res://scenes/larry_scruffy_charm.tscn").instantiate()
	root.add_child(model)
	load("res://characters/larry_animation_library.gd").add_to(model)
	# Portable glTF uses meters; the procedural city model uses drawing units.
	model.scale = Vector3.ONE/30.0
	var directory := ProjectSettings.globalize_path("res://assets/characters/larry")
	DirAccess.make_dir_recursive_absolute(directory)
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var error := document.append_from_scene(model,state)
	if error==OK:
		error = document.write_to_filesystem(state,directory+"/larry-scruffy-charm.glb")
	if error==OK:
		var verified := GLTFState.new()
		var verify_document := GLTFDocument.new()
		error = verify_document.append_from_file(directory+"/larry-scruffy-charm.glb",verified)
		if error==OK:
			var scene := verify_document.generate_scene(verified)
			if scene==null or scene.find_children("*","MeshInstance3D",true,false).is_empty():
				error = ERR_INVALID_DATA
			elif scene.find_children("*","Skeleton3D",true,false).is_empty() or scene.find_children("*","AnimationPlayer",true,false).is_empty():
				error = ERR_INVALID_DATA
			else:
				var imported_rig: Skeleton3D = scene.find_children("*","Skeleton3D",true,false)[0]
				var imported_player: AnimationPlayer = scene.find_children("*","AnimationPlayer",true,false)[0]
				if imported_rig.get_bone_count()!=19:
					error = ERR_INVALID_DATA
				for clip in ["idle","walk","run","jump","fall","land","crouch"]:
					if not imported_player.has_animation(clip):
						error = ERR_INVALID_DATA
			if scene!=null:
				scene.free()
	print("LARRY 3D MODEL EXPORT: ",error," / ",directory+"/larry-scruffy-charm.glb")
	model.queue_free()
	await process_frame
	quit(error)
