extends RefCounted

static func release_inputs() -> void:
	for name in ["move_left","move_right","sprint","jump","crouch","punch","kick","dodge","interact"]:
		Input.action_release(name)

static func ticks(tree: SceneTree, count: int) -> void:
	for frame in count:
		await tree.physics_frame

static func trigger(scene: Node2D, tree: SceneTree, event: int) -> bool:
	release_inputs()
	scene.enter_room("last_stop",Vector2(300,312))
	scene.begin_exploration()
	await ticks(tree,5)
	var player = scene.player
	player.animation = player.AnimationPose.new()
	player.animation.run_steps = event*25-1
	player.animation.stumble_count = event-1
	player.animation.hurry = 1.0
	player.animation.movement = 1.0
	player.animation.lean = 1.9
	player.facing = 1
	Input.action_press("move_right")
	Input.action_press("sprint")
	for frame in 60:
		await tree.physics_frame
		if player.animation.is_recovering():
			release_inputs()
			return true
	release_inputs()
	return false

static func frozen_snapshot(player: CharacterBody2D) -> Array:
	return [player.position,player.animation.clock,player.animation.stumble_elapsed,player.animation.run_steps,player.animation.stumble_count,player.current_pose()]

static func run(check: Callable, tree: SceneTree) -> void:
	release_inputs()
	var scene = load("res://scenes/main.tscn").instantiate()
	tree.root.add_child(scene)
	await tree.process_frame
	scene.begin_exploration()
	await ticks(tree,6)
	var player = scene.player
	var supported: bool = player.has_method("is_busy") and player.has_method("advance_recovery") and player.animation.has_method("is_recovering")
	check.call(supported,"Player exposes a collision-aware recovery state for the rare running stumbles")
	if supported:
		await stagger_checks(check,tree,scene)
		await fall_checks(check,tree,scene)
	release_inputs()
	scene.queue_free()
	await ticks(tree,4)

static func stagger_checks(check: Callable, tree: SceneTree, scene: Node2D) -> void:
	var triggered: bool = await trigger(scene,tree,5)
	check.call(triggered,"Real sprinting triggers the fifth stumble without a scripted animation request")
	if not triggered:
		return
	var player = scene.player
	var model = player.animation
	check.call(model.stumble_kind=="stagger" and model.run_steps==125 and model.stumble_count==5,"The fifth live stumble starts a stagger at running footfall 125")
	check.call(player.is_busy() and player.is_on_floor(),"The live stagger owns player movement while supported by the street")
	var before_steps: int = model.run_steps
	var before_count: int = model.stumble_count
	Input.action_press("move_left")
	Input.action_press("sprint")
	for name in ["jump","crouch","punch","kick","dodge"]:
		Input.action_press(name)
	check.call(not player.play_action("jab") and not player.play_action("kick") and not player.play_action("dodge_roll"),"Ordinary action requests cannot interrupt the live stagger")
	var previous_x: float = player.position.x
	var forward := false
	var backward := false
	var held_facing := true
	var remained_grounded := true
	for frame in 12:
		await tree.physics_frame
		var displacement: float = player.position.x-previous_x
		forward = forward or displacement>0.001
		backward = backward or displacement< -0.001
		previous_x = player.position.x
		held_facing = held_facing and player.facing==1
		remained_grounded = remained_grounded and player.is_on_floor()
	check.call(not player.actions.is_busy() and held_facing and remained_grounded and player.jump_buffer==0,"Opposite movement, attacks and held jump cannot turn or launch Larry during recovery")
	scene.toggle_map()
	var frozen := frozen_snapshot(player)
	await ticks(tree,8)
	check.call(scene.mode=="map" and frozen_snapshot(player)==frozen,"Opening the map freezes recovery pose, age, counters and position")
	scene.toggle_map()
	scene.toggle_pause()
	frozen = frozen_snapshot(player)
	await ticks(tree,8)
	check.call(scene.mode=="pause" and frozen_snapshot(player)==frozen,"Pause freezes the live stagger without advancing hidden root travel")
	scene.toggle_pause()
	for frame in 360:
		if model.stumble_elapsed>=model.stumble_duration()*0.88 or not model.is_recovering():
			break
		await tree.physics_frame
		var displacement: float = player.position.x-previous_x
		forward = forward or displacement>0.001
		backward = backward or displacement< -0.001
		previous_x = player.position.x
		held_facing = held_facing and player.facing==1
	check.call(forward and backward and held_facing,"The live stagger carries Larry forward and backward while preserving the facing captured at its start")
	check.call(model.run_steps==before_steps and model.stumble_count==before_count,"Recovery root travel never adds ordinary running footfalls or extra stumbles")
	release_inputs()
	var accepted: bool = player.play_action("take_hit")
	var hit_position: Vector2 = player.position
	await ticks(tree,5)
	check.call(accepted and not model.is_recovering() and player.actions.action=="take_hit","A forced hit interrupts the stagger and cancels its recovery state")
	check.call(absf(player.position.x-hit_position.x)<0.01,"An interrupted stagger does not continue invisible horizontal root travel")

static func fall_checks(check: Callable, tree: SceneTree, scene: Node2D) -> void:
	var triggered: bool = await trigger(scene,tree,250)
	check.call(triggered,"Real sprinting can trigger the 250th stumble")
	if not triggered:
		return
	var player = scene.player
	var model = player.animation
	check.call(model.stumble_kind=="fall" and model.run_steps==6250 and model.stumble_count==250,"Stumble 250 selects the fall instead of the overlapping fifth-stumble stagger")
	player.position.x = 580
	scene.interact()
	check.call(scene.mode=="explore" and scene.transition_timer==0,"A passage interaction cannot skip the fall recovery")
	player.position.x = 630
	Input.action_press("move_right")
	await ticks(tree,4)
	check.call(scene.room_id=="last_stop" and scene.transition_timer==0,"Holding movement at the room edge cannot start a transition during the fall")
	release_inputs()
	player.position.x = 300
	player.velocity = Vector2.ZERO
	var wall_x := 308.0
	scene.add_solid(Rect2(wall_x,245,12,67))
	var max_x: float = player.position.x
	var reached_wall := false
	for frame in 45:
		await tree.physics_frame
		max_x = maxf(max_x,player.position.x)
		reached_wall = reached_wall or player.is_on_wall()
	check.call(reached_wall and max_x<=wall_x-6+0.1 and player.is_on_floor(),"Fall recovery root travel reaches and respects a real collision wall and the street floor")
	check.call(model.run_steps==6250 and model.stumble_count==250,"The fall and its collision response do not consume running steps")
	model.stumble_elapsed = maxf(model.stumble_elapsed,model.stumble_duration()-0.04)
	await ticks(tree,8)
	var pose: Dictionary = player.current_pose()
	check.call(not player.is_busy() and player.is_on_floor() and pose.hip.y< -16 and absf(pose.get("rotation",0.0))<0.05,"Larry stands upright and releases the movement lock after the fall")
	var restored_x: float = player.position.x
	Input.action_press("move_left")
	await ticks(tree,12)
	release_inputs()
	check.call(player.position.x<restored_x-2 and player.facing==-1,"Movement controls work again after Larry gets back up")
