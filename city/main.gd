extends Node2D

const Catalog = preload("res://city/room_catalog.gd")
const Renderer = preload("res://city/city_renderer.gd")
const Larry = preload("res://city/larry.gd")
const UI = preload("res://city/ui.gd")
const Ambience = preload("res://city/ambience.gd")
const PracticalLights = preload("res://city/practical_lights.gd")
const WorldFinish = preload("res://city/world_finish.gd")

var room_id := "last_stop"
var current_room: Dictionary = {}
var renderer: Node2D
var player: CharacterBody2D
var fixed_camera: Camera2D
var interface: Node2D
var geometry: Node2D
var ambience: AudioStreamPlayer
var lights: Node2D
var mode := "title"
var visited: Array[String] = []
var room_title_time := 4.0
var inspection: Dictionary = {}
var transition_timer := 0.0
var transition_changed := false
var transition_route: Dictionary = {}
var muted := false
var help_visible := false
var preview_capture := ""
var capture_clock := 0.0
var capture_active := false
var capture_view := ""

func _ready() -> void:
	configure_input()
	renderer = Renderer.new()
	add_child(renderer)
	geometry = Node2D.new()
	add_child(geometry)
	player = Larry.new()
	add_child(player)
	fixed_camera = Camera2D.new()
	fixed_camera.position = Vector2(320,180)
	fixed_camera.zoom = Vector2(2,2)
	fixed_camera.position_smoothing_enabled = false
	fixed_camera.enabled = true
	add_child(fixed_camera)
	lights = PracticalLights.new()
	lights.z_index = 20
	add_child(lights)
	add_child(WorldFinish.new())
	interface = UI.new()
	interface.city = self
	interface.z_index = 100
	add_child(interface)
	ambience = Ambience.new()
	add_child(ambience)
	enter_room("last_stop",Vector2(238,312))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--room="):
			enter_room(arg.trim_prefix("--room="),Vector2(238,312))
			begin_exploration()
		if arg.begins_with("--capture="):
			preview_capture = arg.trim_prefix("--capture=")
			capture_active = true
			begin_exploration()
			room_title_time = 0
		if arg.begins_with("--view="):
			capture_view = arg.trim_prefix("--view=")
	if capture_active:
		player.can_move = false
		if capture_view in ["title","map","pause","explore"]:
			mode = capture_view
	elif get_tree().root.has_meta("larry_city_return"):
		var context: Dictionary = get_tree().root.get_meta("larry_city_return")
		get_tree().root.remove_meta("larry_city_return")
		enter_room(context.room_id,context.position)
		visited.assign(context.visited)
		mode = context.mode
		inspection = context.inspection
		player.facing = context.facing
		player.can_move = mode=="explore"
		room_title_time = context.room_title_time
		muted = context.get("muted",false)
		ambience.set_muted(muted)
	set_process_unhandled_input(true)

func animation_studio_context() -> Dictionary:
	return {"room_id":room_id,"position":player.position,"facing":player.facing,"visited":visited.duplicate(),"mode":mode,"inspection":inspection.duplicate(true),"room_title_time":room_title_time,"muted":muted}

func open_animation_studio() -> void:
	get_tree().root.set_meta("larry_city_return",animation_studio_context())
	var error := get_tree().change_scene_to_file("res://scenes/animation_studio.tscn")
	if error!=OK:
		get_tree().root.remove_meta("larry_city_return")

func configure_input() -> void:
	var keys := {
		"move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],
		"jump":[KEY_SPACE],"sprint":[KEY_SHIFT],"interact":[KEY_E,KEY_W,KEY_UP],
		"map":[KEY_TAB,KEY_M],"pause":[KEY_ESCAPE],"confirm":[KEY_ENTER],
		"mute":[KEY_V],"help":[KEY_F1],"restart":[KEY_R],"quit_confirm":[KEY_Q],
		"punch":[KEY_J],"kick":[KEY_K],"dodge":[KEY_L],"crouch":[KEY_S,KEY_DOWN],
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action,0.2)
		for keycode in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action,event)
	var buttons := {"jump":JOY_BUTTON_A,"interact":JOY_BUTTON_X,"map":JOY_BUTTON_BACK,"pause":JOY_BUTTON_START,"confirm":JOY_BUTTON_A,"sprint":JOY_BUTTON_LEFT_SHOULDER,"move_left":JOY_BUTTON_DPAD_LEFT,"move_right":JOY_BUTTON_DPAD_RIGHT}
	buttons.merge({"punch":JOY_BUTTON_Y,"kick":JOY_BUTTON_B,"dodge":JOY_BUTTON_RIGHT_SHOULDER,"crouch":JOY_BUTTON_DPAD_DOWN})
	for action in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = buttons[action]
		InputMap.action_add_event(action,event)
	for side in [-1,1]:
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_LEFT_X
		event.axis_value = side
		InputMap.action_add_event("move_left" if side<0 else "move_right",event)

func enter_room(id: String, spawn: Vector2) -> bool:
	var destination: Dictionary = Catalog.room(id)
	if destination.is_empty():
		return false
	room_id = id
	current_room = destination
	renderer.configure(destination)
	lights.room = destination
	for child in geometry.get_children():
		geometry.remove_child(child)
		child.queue_free()
	add_solid(Rect2(-8,312,656,60))
	for platform in destination.platforms:
		add_solid(platform,true)
	for data in destination.props:
		if data.kind == "crate":
			add_solid(Rect2(data.x-14,data.y-27,28,27))
	player.position = Vector2(clampf(spawn.x,20,620),clampf(spawn.y,20,312))
	player.velocity = Vector2.ZERO
	player.reset_action()
	if not id in visited:
		visited.append(id)
	room_title_time = 3.5
	return true

func add_solid(rect: Rect2, one_way: bool = false) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = rect.size
	shape.shape = rectangle
	shape.position = rect.get_center()
	shape.one_way_collision = one_way
	body.add_child(shape)
	geometry.add_child(body)

func begin_exploration() -> void:
	mode = "explore"
	player.can_move = true
	room_title_time = 4

func toggle_map() -> void:
	if not mode in ["explore","map"] or transition_timer>0:
		return
	mode = "explore" if mode=="map" else "map"
	player.can_move = mode=="explore"

func toggle_pause() -> void:
	if mode=="title":
		return
	if transition_timer>0:
		return
	mode = "explore" if mode=="pause" else "pause"
	player.can_move = mode=="explore"
	help_visible = false

func request_route(route: Dictionary) -> void:
	if transition_timer>0 or mode!="explore":
		return
	transition_route = route
	transition_changed = false
	transition_timer = 0.5
	player.can_move = false

func interact() -> void:
	if transition_timer>0 or player.is_busy():
		return
	for route in current_room.exits:
		if route.kind=="passage" and absf(player.position.x-route.x)<24 and player.position.y>280:
			request_route(route)
			return
	var nearest: Dictionary = {}
	var distance := 36.0
	for detail in current_room.inspect:
		var candidate := absf(player.position.x-detail.x)
		if candidate<distance:
			distance = candidate
			nearest = detail
	if not nearest.is_empty():
		inspection = nearest
		mode = "inspect"
		player.can_move = false

func _unhandled_input(event: InputEvent) -> void:
	if capture_active:
		return
	if event is InputEventKey and event.echo:
		return
	if event is InputEventKey and event.pressed and event.physical_keycode==KEY_F2 and transition_timer<=0:
		open_animation_studio()
		return
	if event.is_action_pressed("mute"):
		muted = not muted
		ambience.set_muted(muted)
	if mode=="title":
		if event.is_action_pressed("confirm") or event.is_action_pressed("jump"):
			begin_exploration()
		return
	if mode=="inspect":
		if event.is_action_pressed("interact") or event.is_action_pressed("pause") or event.is_action_pressed("confirm"):
			mode = "explore"
			player.can_move = true
		return
	if event.is_action_pressed("pause"):
		if mode=="map":
			toggle_map()
		else:
			toggle_pause()
		return
	if event.is_action_pressed("help"):
		if mode=="explore":
			toggle_pause()
		help_visible = not help_visible
	if mode=="pause":
		if event.is_action_pressed("confirm"):
			toggle_pause()
		elif event.is_action_pressed("restart"):
			visited.clear()
			enter_room("last_stop",Vector2(238,312))
			begin_exploration()
		elif event.is_action_pressed("quit_confirm"):
			get_tree().quit()
		return
	if event.is_action_pressed("map"):
		toggle_map()
		return
	if mode=="explore" and event.is_action_pressed("interact"):
		interact()

func _physics_process(_delta: float) -> void:
	if mode!="explore" or transition_timer>0 or player.position.y<280 or player.is_busy():
		return
	for route in current_room.exits:
		if route.kind=="left" and player.position.x<=12 and Input.get_axis("move_left","move_right")<0:
			request_route(route)
		elif route.kind=="right" and player.position.x>=628 and Input.get_axis("move_left","move_right")>0:
			request_route(route)

func _process(delta: float) -> void:
	room_title_time = maxf(0,room_title_time-delta)
	if transition_timer>0:
		transition_timer = maxf(0,transition_timer-delta)
		if transition_timer<=0.25 and not transition_changed:
			enter_room(transition_route.to,transition_route.spawn)
			transition_changed = true
		if transition_timer<=0:
			player.can_move = mode=="explore"
	if not preview_capture.is_empty():
		capture_clock += delta
		if capture_clock>0.65:
			capture_frame(preview_capture)
			preview_capture = ""
	interface.queue_redraw()

func capture_frame(path: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var status := image.save_png(path)
	print("CAPTURE: %s (%d)" % [path,status])
	get_tree().quit(status)

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(player):
		Input.action_release("move_left")
		Input.action_release("move_right")
		Input.action_release("sprint")
		if mode=="explore" and not capture_active:
			mode = "pause"
			player.can_move = false
