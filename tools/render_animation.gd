extends SceneTree

var city: Node2D
var frame := 0

func _initialize() -> void:
	call_deferred("setup")

func setup() -> void:
	city = load("res://scenes/main.tscn").instantiate()
	root.add_child(city)
	city.begin_exploration()
	city.capture_active = true
	city.player.can_move = true
	city.enter_room("last_stop",Vector2(80,312))
	city.room_title_time = 0

func _physics_process(_delta: float) -> bool:
	if not is_instance_valid(city):
		return false
	frame += 1
	if frame==30:
		Input.action_press("move_right")
	if frame==120:
		Input.action_press("sprint")
	if frame==175:
		Input.action_release("sprint")
		Input.action_press("jump")
	if frame==194:
		Input.action_release("jump")
	if frame==225:
		Input.action_release("move_right")
	if frame==260:
		Input.action_press("move_left")
	if frame==335:
		Input.action_release("move_left")
	return false
