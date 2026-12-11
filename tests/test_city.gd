extends SceneTree

var checks := 0
var failures := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: " + description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var catalog_path := "res://city/room_catalog.gd"
	check(FileAccess.file_exists(catalog_path), "Ten-room city catalog exists")
	if not FileAccess.file_exists(catalog_path):
		finish()
		return
	var catalog = load(catalog_path)
	var rooms: Array = catalog.rooms()
	check(rooms.size() == 10, "Exactly ten explorable city rooms")
	var ids: Array[String] = []
	var landmarks: Array[String] = []
	for room in rooms:
		check(not room.id in ids, "Unique room: " + room.id)
		ids.append(room.id)
		if not room.landmark.is_empty():
			landmarks.append(room.landmark)
		check(room.buildings.size() >= 3, "Authored street frontage: " + room.id)
		check(room.props.size() >= 8, "Environment detail: " + room.id)
		for exit_data in room.exits:
			var destination: Dictionary = catalog.room(exit_data.to)
			check(not destination.is_empty(), "Exit destination exists: " + room.id)
			if destination.is_empty():
				continue
			var reverse := false
			for back in destination.exits:
				if back.to == room.id:
					reverse = true
			check(reverse, "Reversible route: " + room.id + " / " + destination.id)
			check(exit_data.spawn.x >= 20 and exit_data.spawn.x <= 620, "Spawn within room")
			check(exit_data.spawn.y == 312, "Spawn supported by street floor")
	for landmark in ["SEWER", "PARKING LOT", "ALLEYWAY", "PARK", "BUS STATION"]:
		check(landmark in landmarks, "Dungeon entrance landmark: " + landmark)
	var reached: Array[String] = ["last_stop"]
	var index := 0
	while index < reached.size():
		for route in catalog.room(reached[index]).exits:
			if not route.to in reached:
				reached.append(route.to)
		index += 1
	check(reached.size() == 10, "All ten rooms reachable from arrival")
	animation_checks()
	await load("res://tests/test_larry_motion.gd").run(Callable(self,"check"),self)
	await load("res://tests/test_larry_model.gd").run(Callable(self,"check"),self)
	await scene_checks()
	await load("res://tests/test_larry_movement_player.gd").run(Callable(self,"check"),self)
	await load("res://tests/test_stumble_player.gd").run(Callable(self,"check"),self)
	await studio_checks()
	finish()

func animation_checks() -> void:
	check(FileAccess.file_exists("res://city/animation_pose.gd"), "Refined exploration animation controller exists")
	if not FileAccess.file_exists("res://city/animation_pose.gd"):
		return
	load("res://tests/test_animation.gd").run(Callable(self,"check"))
	load("res://tests/test_run_stumble.gd").run(Callable(self,"check"))
	load("res://tests/test_actions.gd").run(Callable(self,"check"))
	load("res://tests/test_bicycle_actions.gd").run(Callable(self,"check"))
	load("res://tests/test_rig.gd").run(Callable(self,"check"))
	load("res://tests/test_pose_rig.gd").run(Callable(self,"check"))
	load("res://tests/test_interaction_staging.gd").run(Callable(self,"check"))
	load("res://tests/test_shelter_actions.gd").run(Callable(self,"check"))

func scene_checks() -> void:
	check(FileAccess.file_exists("res://scenes/main.tscn"), "Explorable native startup scene exists")
	if not FileAccess.file_exists("res://scenes/main.tscn"):
		return
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.begin_exploration()
	await physics_frame
	await physics_frame
	var camera_position: Vector2 = scene.fixed_camera.position
	var world_span: Vector2 = scene.get_viewport().get_visible_rect().size/scene.fixed_camera.zoom
	check(world_span.is_equal_approx(Vector2(640,360)), "Higher drawing density preserves full-room world framing")
	var initial_x: float = scene.player.position.x
	Input.action_press("move_right")
	for frame in 36:
		await physics_frame
	Input.action_release("move_right")
	check(scene.player.position.x > initial_x + 20, "Player can walk through the arrival street")
	check(is_equal_approx(scene.player.velocity.x,scene.player.AnimationPose.WALK_SPEED), "Player walking speed matches the authored foot cadence")
	check(scene.player.animation.state=="walk", "Walking input selects the walking animation")
	check(scene.fixed_camera.position == camera_position, "Camera remains fixed during movement")
	check(scene.player.is_on_floor(), "Player stands on the authored sidewalk")
	scene.player.animation.run_steps = 24
	Input.action_press("move_right")
	Input.action_press("sprint")
	for frame in 24:
		await physics_frame
	Input.action_release("move_right")
	Input.action_release("sprint")
	check(is_equal_approx(scene.player.velocity.x,scene.player.AnimationPose.RUN_SPEED), "Sprint input reaches the running speed used by the authored foot cadence")
	check(scene.player.animation.state=="hurry", "Sprint input selects the running animation")
	check(scene.player.animation.run_steps>=25 and scene.player.animation.stumble_count==1,"Real sprint input triggers the 25th-footfall stumble")
	await player_action_checks(scene)
	scene.toggle_map()
	check(scene.mode == "map" and not scene.player.can_move, "Map suspends exploration input")
	var map_position: Vector2 = scene.player.position
	var map_animation_clock: float = scene.player.animation.clock
	var map_run_steps: int = scene.player.animation.run_steps
	var map_stumble_elapsed: float = scene.player.animation.stumble_elapsed
	for frame in 12:
		await physics_frame
	check(scene.player.position==map_position, "Opening the map freezes existing movement")
	check(scene.player.animation.clock==map_animation_clock, "Map also freezes character animation")
	check(scene.player.animation.run_steps==map_run_steps and scene.player.animation.stumble_elapsed==map_stumble_elapsed,"Map freezes the running footfall count and stumble timer")
	scene.toggle_map()
	check(scene.mode == "explore" and scene.player.can_move, "Closing map restores exploration")
	scene.toggle_pause()
	check(scene.mode == "pause" and not scene.player.can_move, "Pause suspends exploration")
	scene.toggle_pause()
	check(scene.mode == "explore", "Pause resumes cleanly")
	scene.enter_room("last_stop",Vector2(620,312))
	Input.action_press("move_right")
	for frame in 48:
		await physics_frame
	Input.action_release("move_right")
	check(scene.room_id=="tin_row", "Walking off east edge reaches the neighboring street")
	check(scene.player.can_move and scene.transition_timer==0, "Room fade completes and restores controls")
	scene.enter_room("tin_row",Vector2(20,312))
	Input.action_press("move_left")
	for frame in 48:
		await physics_frame
	Input.action_release("move_left")
	check(scene.room_id=="last_stop", "Walking west returns to the original street")
	scene.enter_room("last_stop",Vector2(580,312))
	scene.interact()
	for frame in 40:
		await physics_frame
	check(scene.room_id=="sump_street", "Marked passage connects the second city row")
	check(scene.fixed_camera.position==camera_position, "Passage transition preserves fixed camera")
	scene.enter_room("last_stop",Vector2(238,312))
	for frame in 3:
		await physics_frame
	Input.action_press("jump")
	await physics_frame
	await physics_frame
	Input.action_release("jump")
	check(scene.player.position.y<308, "Exploration jump lifts Larry off the pavement")
	scene.toggle_pause()
	var airborne_position: Vector2 = scene.player.position
	for frame in 12:
		await physics_frame
	check(scene.player.position==airborne_position, "Pause freezes an airborne player")
	scene.toggle_pause()
	for frame in 90:
		await physics_frame
		if scene.player.is_on_floor():
			break
	check(scene.player.is_on_floor(), "Exploration jump lands back on the sidewalk")
	Input.action_press("move_right")
	for frame in 6:
		await physics_frame
	scene._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var unfocused_position: Vector2 = scene.player.position
	for frame in 12:
		await physics_frame
	check(scene.mode=="pause", "Focus loss pauses exploration")
	check(scene.player.position==unfocused_position, "Focus loss freezes player position")
	check(not Input.is_action_pressed("move_right"), "Focus loss releases held movement input")
	scene.toggle_pause()
	for room in load("res://city/room_catalog.gd").rooms():
		scene.enter_room(room.id,Vector2(318,312))
		await physics_frame
		await physics_frame
		check(scene.room_id == room.id, "Can enter room: " + room.id)
		check(scene.player.position.y <= 313, "Ground collision supports room: " + room.id)
		check(scene.fixed_camera.position == camera_position, "Fixed composition: " + room.id)
		for route in room.exits:
			scene.enter_room(route.to,route.spawn)
			for frame in 4:
				await physics_frame
			check(scene.player.position.distance_to(route.spawn)<2, "Exit spawn clear of scenery: " + room.id + " / " + route.to)
	var before_id: String = scene.room_id
	check(not scene.enter_room("does_not_exist",Vector2(20,312)), "Unknown destination rejected")
	check(scene.room_id == before_id, "Rejected destination preserves current room")
	scene.player.position = Vector2(320,420)
	await physics_frame
	await physics_frame
	check(scene.player.position.y <= 313, "Out-of-bounds player recovers to room sidewalk")
	await studio_return_checks(scene)
	scene.queue_free()
	for frame in 5:
		await physics_frame

func player_action_checks(scene: Node2D) -> void:
	check(scene.player.has_method("play_action"),"Player exposes animation triggers")
	if not scene.player.has_method("play_action"):
		return
	check(scene.player.play_action("jab"),"Grounded player can punch")
	check(scene.player.play_action("jab"),"Player can buffer a second jab")
	check(not scene.player.play_action("jab"),"Actual player cannot buffer a third jab")
	scene.toggle_map()
	var before: float = scene.player.actions.elapsed
	for frame in 12:
		await physics_frame
	check(scene.player.actions.elapsed==before,"Map freezes an active attack timeline")
	check(not scene.player.play_action("kick"),"Menus reject new actions")
	scene.toggle_map()
	for frame in 45:
		await physics_frame
	check(not scene.player.actions.is_busy(),"Player recovers after two jabs")
	var initial: float = scene.player.position.x
	check(scene.player.play_action("dodge_roll"),"Player can dodge roll")
	for frame in 60:
		await physics_frame
	check(scene.player.position.x>initial+70,"Dodge roll translates the real player along the pavement")
	check(scene.player.is_on_floor(),"Dodge roll returns to a supported stance")
	scene.player.position.y -= 50
	scene.player.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	check(not scene.player.play_action("kick"),"Grounded attack does not start in midair")
	for frame in 70:
		await physics_frame
	check(scene.player.is_on_floor(),"Player still lands after action checks")

func studio_return_checks(scene: Node2D) -> void:
	check(scene.has_method("animation_studio_context"),"City can retain its place across animation review")
	if not scene.has_method("animation_studio_context"):
		return
	scene.enter_room("mercy_square",Vector2(190,312))
	scene.mode = "map"
	scene.player.can_move = false
	scene.player.facing = -1
	scene.muted = true
	scene.ambience.set_muted(true)
	var context: Dictionary = scene.animation_studio_context()
	root.set_meta("larry_city_return",context)
	var returned = load("res://scenes/main.tscn").instantiate()
	root.add_child(returned)
	await process_frame
	check(returned.room_id=="mercy_square","Returning from studio preserves the current city room")
	check(returned.player.position.is_equal_approx(Vector2(190,312)),"Returning preserves Larry's location")
	check(returned.player.facing==-1 and returned.mode=="map","Returning preserves facing and map state")
	check(returned.visited==context.visited,"Returning preserves explored streets")
	check(returned.muted,"Returning preserves the user's mute setting")
	check(not root.has_meta("larry_city_return"),"Return context is consumed once without a save file")
	returned.queue_free()
	await process_frame

func studio_checks() -> void:
	var studio = load("res://scenes/animation_studio.tscn").instantiate()
	studio.capture_mode = true
	root.add_child(studio)
	await process_frame
	check(studio.clips.size()==27,"Animation studio includes standard 3D falling, bicycle win and saved victory celebration")
	check(studio.clips[0].id=="idle" and studio.clips[1].id=="walk" and studio.clips[2].id=="run","Walking and running appear immediately after idle in the native studio")
	check(studio.clips[3].id=="run_stumble" and studio.clips[3].get("loop",false),"Periodic running stumble follows the regular run as a continuous preview")
	check(studio.clips[4].id=="run_stagger" and studio.clips[5].id=="run_fall","Stagger and fall previews follow the approved ordinary stumble")
	check(studio.LIST_TOP+mini(studio.clips.size(),studio.LIST_VISIBLE_ROWS)*studio.LIST_ROW_HEIGHT<=304,"Visible animation rows remain within the native selection panel")
	for index in studio.clips.size():
		studio.select_clip(index)
		check(index>=studio.list_scroll and index<studio.list_scroll+studio.LIST_VISIBLE_ROWS,"Selecting an animation scrolls its row into view")
		studio.seek(studio.clips[index].duration*0.5)
		check(not studio.actor.pose.is_empty(),"Studio renders clip: "+studio.clips[index].id)
		var standard: bool = studio.clips[index].id in ["idle","walk","run","jump","fall","land","crouch"]
		check(studio.actor.model_view.visible==standard,"Studio selects actual 3D for standard movements: "+studio.clips[index].id)
		if studio.clips[index].id=="crouch":
			check(studio.clips[index].get("loop",false) and is_equal_approx(studio.clips[index].duration,5.6),"3D crouch review loops through its full breathing cycle")
		studio.facing = -1
		studio.refresh()
		check(studio.actor.facing==-1 and studio.front_props.scale.x<0,"Actor and interaction props flip together")
	var locomotion = load("res://city/animation_pose.gd")
	for clip_index in [0,1,2]:
		studio.select_clip(clip_index)
		var clip: Dictionary = studio.clips[clip_index]
		check(clip.get("loop",false) and is_equal_approx(clip.duration,locomotion.review_duration(clip.id)),"Locomotion review uses its full loop duration: "+clip.id)
		studio.seek(clip.duration*0.37)
		check(studio.actor.pose==locomotion.review_pose(clip.id,clip.duration*0.37),"Studio uses a fresh deterministic locomotion pose: "+clip.id)
		studio.seek(clip.duration*0.81)
		studio.seek(clip.duration*0.37)
		check(studio.actor.pose==locomotion.review_pose(clip.id,clip.duration*0.37),"Seeking backward reproduces the same locomotion pose: "+clip.id)
		studio.capture_mode = false
		studio.seek(clip.duration-0.01)
		studio._process(0.02)
		check(is_zero_approx(studio.review_time),"Locomotion loops without the action review pause: "+clip.id)
		studio.capture_mode = true
	studio.select_clip(3)
	var stumble_clip: Dictionary = studio.clips[3]
	check(is_equal_approx(stumble_clip.duration,locomotion.review_duration("run_stumble")),"Stumble review uses its controller's duration")
	studio.seek(0.8)
	check(studio.actor.pose==locomotion.review_pose("run_stumble",0.8),"Studio renders the real running stumble at its balance catch")
	studio.seek(1.4)
	studio.seek(0.8)
	check(studio.actor.pose==locomotion.review_pose("run_stumble",0.8),"Seeking backward reproduces the periodic stumble deterministically")
	studio.seek(0)
	var stumble_start: Dictionary = studio.actor.pose.duplicate(true)
	studio.seek(stumble_clip.duration)
	for key in ["front_hand","back_hand","left_foot","right_foot"]:
		check(studio.actor.pose[key].distance_to(stumble_start[key])<0.001,"Stumble preview rejoins the running cycle at the seam: "+key)
	studio.capture_mode = false
	studio.seek(stumble_clip.duration-0.01)
	studio._process(0.02)
	check(is_zero_approx(studio.review_time),"Stumble review loops immediately after the recovered running stride")
	studio.capture_mode = true
	studio.select_clip(1)
	studio.seek(0.2)
	studio.playing = false
	studio.capture_mode = false
	studio._process(0.5)
	check(is_equal_approx(studio.review_time,0.2),"Studio pause preserves the current frame")
	studio.seek(studio.review_time+1.0/60)
	check(is_equal_approx(studio.review_time,0.2+1.0/60),"Studio advances by exactly one review frame")
	studio.live_action("jab")
	studio.live_action("jab")
	studio._process(0.31)
	check(studio.live_actions.action=="jab_2","Studio live controls use the real bounded jab controller")
	studio.live_actions.reset()
	studio.live_action("crouch")
	studio.live_actions.set_crouching(true)
	studio._process(0.2)
	check(studio.actor.model_view.visible,"Studio live crouch keeps the revised 3D Larry visible")
	if studio.actor.model_view.visible:
		check(studio.actor.model_view.model.skeleton.get_bone_pose_position(1).y<13,"Studio held crouch uses the new low 3D pose")
		studio.live_actions.set_crouching(false)
		studio._process(0.2)
		check(studio.actor.model_view.model.skeleton.get_bone_pose_position(1).y>20,"Studio release stands the new 3D Larry promptly")
	studio.queue_free()
	await process_frame

func finish() -> void:
	print("CITY TESTS: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
