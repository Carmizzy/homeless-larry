extends SceneTree

const Motion = preload("res://characters/larry_motion.gd")
const DIRECTORY := "res://artifacts/larry-3d-movement/frames"
const CLIPS := ["idle","walk","run","jump","fall","land","crouch"]
const FPS := 30

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var studio = load("res://scenes/animation_studio.tscn").instantiate()
	studio.capture_mode = true
	root.add_child(studio)
	var only := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			only = argument.trim_prefix("--only=")
	var manifest: Array = []
	for name: String in CLIPS:
		if not only.is_empty() and name!=only:
			continue
		studio.facing = 1
		for index in studio.clips.size():
			if studio.clips[index].id==name:
				studio.select_clip(index)
		var length := 1.1 if name=="jump" else Motion.duration(name)
		var hold := 0.4 if name in ["jump","fall","land"] else 0.0
		var count := int(ceil((length+hold)*FPS))
		var folder: String = DIRECTORY+"/"+name
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		for frame in count:
			var time := minf(float(frame)/FPS,length)
			studio.actor.show_standard(name,time,1)
			await process_frame
			await RenderingServer.frame_post_draw
			# Exact native stage pixels, retaining the new animated 3D character.
			var rendered := root.get_texture().get_image().get_region(Rect2i(120,200,600,390))
			var error := rendered.save_png(ProjectSettings.globalize_path(folder+"/%03d.png"%frame))
			if error!=OK:
				quit(error)
				return
		studio.facing = -1
		studio.refresh()
		studio.actor.show_standard(name,length*0.32,-1)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().get_region(Rect2i(320,200,600,390)).save_png(ProjectSettings.globalize_path(folder+"/left.png"))
		manifest.append({"id":name,"duration":length,"frames":count,"fps":FPS})
		print("3D MOVEMENT CAPTURE: ",name," / ",count," frames")
	var file := FileAccess.open(DIRECTORY+"/manifest"+("-"+only if not only.is_empty() else "")+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest,"\t"))
	file.close()
	if not only.is_empty() and FileAccess.file_exists(DIRECTORY+"/manifest.json"):
		var existing: Array = JSON.parse_string(FileAccess.get_file_as_string(DIRECTORY+"/manifest.json"))
		for index in existing.size():
			if existing[index].id==only:
				existing[index] = manifest[0]
		var combined := FileAccess.open(DIRECTORY+"/manifest.json",FileAccess.WRITE)
		combined.store_string(JSON.stringify(existing,"\t"))
		combined.close()
	quit()
