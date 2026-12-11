extends RefCounted

static func ticks(tree: SceneTree, count: int) -> void:
	for frame in count:
		await tree.physics_frame

static func release() -> void:
	for action in ["move_left","move_right","sprint","jump","crouch"]:
		Input.action_release(action)

static func run(check: Callable, tree: SceneTree) -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	tree.root.add_child(scene)
	scene.begin_exploration()
	release()
	await ticks(tree,8)
	var actor = scene.player
	Input.action_press("move_right")
	await ticks(tree,18)
	check.call(actor.motion_3d.state=="walk","Actual walking input drives the 3D walk")
	Input.action_press("sprint")
	await ticks(tree,18)
	check.call(actor.motion_3d.state=="run","Actual sprint input drives the 3D run")
	scene.toggle_map()
	var clock: float = actor.motion_3d.clock
	var pose: Dictionary = actor.motion_3d.pose()
	await ticks(tree,12)
	check.call(actor.motion_3d.clock==clock and actor.motion_3d.pose()==pose,"Map freezes every new 3D bone pose")
	scene.toggle_map()
	release()
	await ticks(tree,20)
	Input.action_press("move_left")
	await ticks(tree,12)
	check.call(actor.facing==-1 and actor.model_view.model.rotation_degrees.y<0,"Walking left turns the animated 3D model")
	release()
	await ticks(tree,12)
	Input.action_press("jump")
	await ticks(tree,3)
	Input.action_release("jump")
	check.call(not actor.is_on_floor() and actor.motion_3d.state=="jump","Actual jump input plays 3D ascent")
	scene.toggle_pause()
	clock = actor.motion_3d.clock
	await ticks(tree,8)
	check.call(actor.motion_3d.clock==clock,"Pause freezes the 3D airborne animation")
	scene.toggle_pause()
	var saw_fall := false
	var saw_land := false
	for frame in 100:
		await tree.physics_frame
		saw_fall = saw_fall or actor.motion_3d.state=="fall"
		saw_land = saw_land or actor.motion_3d.state=="land"
	check.call(saw_fall and saw_land,"Live jump transitions through falling and landing")
	check.call(actor.is_on_floor() and actor.motion_3d.state=="idle","Live landing settles to idle on the pavement")
	Input.action_press("crouch")
	await ticks(tree,20)
	check.call(actor.motion_3d.state=="crouch" and actor.motion_3d.pose().bones.hips.origin.y<15,"Crouch input lowers the actual 3D hips")
	release()
	await ticks(tree,10)
	check.call(actor.motion_3d.pose().bones.hips.origin.y>20,"Releasing crouch promptly raises Larry before the old action ends")
	await ticks(tree,55)
	check.call(actor.motion_3d.state=="idle","Releasing crouch restores the standing animation")
	scene.queue_free()
	await ticks(tree,3)
