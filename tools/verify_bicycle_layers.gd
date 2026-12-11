extends SceneTree

# Render the real studio against an independent stacking reference: draw
# the entire bicycle first, then Larry. The old chain-over-jeans order
# must produce different pixels, so this catches the reported visual bug.
const TIMES := [0.95,1.68,2.10,2.28,2.70,3.86,4.80]
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("verify")

func capture(studio: Node2D) -> Image:
	studio.actor.queue_redraw()
	studio.back_props.queue_redraw()
	studio.front_props.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image().get_region(Rect2i(32,114,872,478))

func verify() -> void:
	var studio = load("res://scenes/animation_studio.tscn").instantiate()
	studio.capture_mode = true
	root.add_child(studio)
	for index in studio.clips.size():
		if studio.clips[index].id=="bike_win":
			studio.select_clip(index)
			break
	var old_order_detected := false
	for facing in [1,-1]:
		studio.facing = facing
		for seconds in TIMES:
			studio.actor.z_index = 2
			studio.seek(seconds)
			var actual: Image = await capture(studio)
			# Independent expected composition: keep the bicycle's original
			# two art passes together and draw the full actor over both.
			studio.render_pose["bike_drivetrain_behind"] = false
			studio.actor.z_index = 4
			var reference: Image = await capture(studio)
			checks += 1
			if actual.get_data()!=reference.get_data():
				failures += 1
				printerr("FAIL: Bicycle overlaps Larry after dismount at ",seconds," facing ",facing)
			if seconds==3.86:
				studio.actor.z_index = 2
				var old_order: Image = await capture(studio)
				old_order_detected = old_order_detected or old_order.get_data()!=reference.get_data()
	checks += 1
	if not old_order_detected:
		failures += 1
		printerr("FAIL: Layer check did not distinguish the original chain-over-legs bug")
	print("BICYCLE LAYER CHECKS: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
