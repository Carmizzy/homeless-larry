extends SceneTree

const FPS := 24
const DIRECTORY := "res://artifacts/action-frames"

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var studio = load("res://scenes/animation_studio.tscn").instantiate()
	studio.capture_mode = true
	root.add_child(studio)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIRECTORY))
	var manifest: Array = []
	var only := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--only="):
			only = argument.trim_prefix("--only=")
	for index in studio.clips.size():
		var clip: Dictionary = studio.clips[index]
		if not only.is_empty() and clip.id!=only:
			continue
		studio.select_clip(index)
		var folder: String = DIRECTORY+"/"+clip.id
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
		var hold := 0.0 if clip.get("loop",false) else 0.45
		# Retain the short flight interval between the drunken run's footfalls.
		var fps := 48 if clip.id in ["walk","run","run_stumble","run_stagger","run_fall","bike_ride","bike_hit","bike_wipeout","bike_win","victory"] else FPS
		# Floating-point cycle lengths must not add a duplicate loop endpoint.
		var count := int(ceil((float(clip.duration)+hold)*fps-0.0001))
		for frame in count:
			studio.seek(minf(frame/float(fps),clip.duration))
			await process_frame
			await RenderingServer.frame_post_draw
			var rendered := root.get_texture().get_image()
			var cropped := rendered.get_region(Rect2i(32,114,872,478))
			var error := cropped.save_png(ProjectSettings.globalize_path(folder+"/%03d.png" % frame))
			if error!=OK:
				printerr("Action capture failed: ",clip.id," ",error)
				quit(1)
				return
			if clip.id=="jab_combo" and frame==10:
				rendered.save_png(ProjectSettings.globalize_path("res://artifacts/larry-animation-studio.png"))
		studio.facing = -1
		# Sample the decisive contact when checking mirrored staging.
		var mirror_time := 0.48
		if clip.id=="arrest":
			mirror_time = 0.78
		elif clip.id=="box_exit":
			mirror_time = 0.715
		elif clip.id=="run_stumble":
			mirror_time = 0.37
		elif clip.id=="run_stagger":
			mirror_time = 1.95/float(clip.duration)
		elif clip.id=="run_fall":
			mirror_time = 2.6/float(clip.duration)
		elif clip.id=="victory":
			mirror_time = 1.1/float(clip.duration)
		elif clip.id=="bike_ride":
			mirror_time = 0.35/float(clip.duration)
		elif clip.id=="bike_hit":
			mirror_time = 0.22/float(clip.duration)
		elif clip.id=="bike_wipeout":
			mirror_time = 1.8/float(clip.duration)
		elif clip.id=="bike_win":
			mirror_time = 1.68/float(clip.duration)
		studio.seek(clip.duration*mirror_time)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().get_region(Rect2i(32,114,872,478)).save_png(ProjectSettings.globalize_path(folder+"/left.png"))
		studio.facing = 1
		manifest.append({"id":clip.id,"title":clip.title,"duration":clip.duration,"note":clip.note,"loop":clip.get("loop",false),"frames":count,"fps":fps})
		print("ACTION CAPTURE: ",clip.id," / ",count," frames")
	if not only.is_empty() and not manifest.is_empty() and FileAccess.file_exists(DIRECTORY+"/manifest.json"):
		# A timing revision to one clip must update its frame count too.
		var existing: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIRECTORY+"/manifest.json"))
		if existing is Array:
			var replaced := false
			for index in existing.size():
				if existing[index].id==only:
					existing[index] = manifest[0]
					replaced = true
					break
			if not replaced:
				existing.append(manifest[0])
			# Godot parses JSON numbers as floats; frame consumers require counts.
			for clip in existing:
				clip.frames = int(clip.frames)
				clip.fps = int(clip.fps)
			# A new partial capture belongs in the same order as the native selector.
			var ordered: Array = []
			for catalog_clip in studio.clips:
				for captured_clip in existing:
					if captured_clip.id==catalog_clip.id:
						# Labels can change independently of the captured pixels.
						captured_clip.title = catalog_clip.title
						captured_clip.note = catalog_clip.note
						ordered.append(captured_clip)
			for captured_clip in existing:
				if not captured_clip in ordered:
					ordered.append(captured_clip)
			var updated := FileAccess.open(DIRECTORY+"/manifest.json",FileAccess.WRITE)
			updated.store_string(JSON.stringify(ordered,"\t"))
			updated.close()
	if only.is_empty():
		var file := FileAccess.open(DIRECTORY+"/manifest.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(manifest,"\t"))
		file.close()
	elif manifest.is_empty():
		printerr("Unknown capture clip: ",only)
		quit(1)
		return
	print("ACTION CAPTURES COMPLETE: ",manifest.size()," clips")
	quit()
