extends CharacterBody2D

const ModelView = preload("res://characters/larry_model_view.gd")
const AnimationPose = preload("res://city/animation_pose.gd")
const ActionAnimation = preload("res://city/action_animation.gd")
const ActionPoses = preload("res://city/action_poses.gd")
const Motion3D = preload("res://characters/larry_motion.gd")
var animation = AnimationPose.new()
var actions = ActionAnimation.new()
var motion_3d = Motion3D.new()
signal action_finished(name: String)
var can_move := false
var facing := 1
var coyote := 0.0
var jump_buffer := 0.0
var model_view: Node2D

func _ready() -> void:
	model_view = ModelView.new()
	add_child(model_view)
	model_view.set_motion_pose(motion_3d.pose())
	var hitbox := CollisionShape2D.new()
	var capsule := RectangleShape2D.new()
	capsule.size = Vector2(12,44)
	hitbox.shape = capsule
	hitbox.position.y = -22
	add_child(hitbox)
	collision_layer = 2
	collision_mask = 1
	z_index = 10

func _physics_process(delta: float) -> void:
	if not can_move:
		velocity.x = 0
		jump_buffer = 0
		coyote = 0
		return
	if animation.is_recovering():
		advance_recovery(delta)
		return
	if Input.is_action_just_pressed("punch"):
		play_action("jab")
	if Input.is_action_just_pressed("kick"):
		play_action("kick")
	if Input.is_action_just_pressed("dodge"):
		play_action("dodge_roll")
	actions.set_crouching(Input.is_action_pressed("crouch") and is_on_floor())
	if actions.is_busy():
		advance_action(delta)
		return
	var axis := Input.get_axis("move_left","move_right") if can_move else 0.0
	var speed: float = AnimationPose.RUN_SPEED if can_move and Input.is_action_pressed("sprint") else AnimationPose.WALK_SPEED
	velocity.x = move_toward(velocity.x,axis*speed,delta*(880 if is_on_floor() else 430))
	if absf(axis)>0.1:
		facing = 1 if axis>0 else -1
	coyote = 0.1 if is_on_floor() else maxf(0,coyote-delta)
	jump_buffer = maxf(0,jump_buffer-delta)
	if can_move and Input.is_action_just_pressed("jump"):
		jump_buffer = 0.12
	if jump_buffer>0 and coyote>0:
		velocity.y = -310
		jump_buffer = 0
		coyote = 0
	if can_move and Input.is_action_just_released("jump") and velocity.y < -130:
		velocity.y = -130
	velocity.y = minf(velocity.y+780*delta,450)
	move_and_slide()
	position.x = clampf(position.x,8,632)
	if position.y>380 or position.y < -40:
		position = Vector2(clampf(position.x,24,616),312)
		velocity = Vector2.ZERO
	animation.advance(delta,velocity,is_on_floor(),facing)
	advance_model(delta,velocity)
	modulate.a = 1
	queue_redraw()

func play_action(name: String) -> bool:
	if not can_move:
		return false
	if animation.is_recovering() and not name in ["take_hit","knockdown","arrest"]:
		return false
	if not is_on_floor() and not name in ["take_hit","knockdown","arrest"]:
		return false
	var accepted: bool = actions.request(name)
	if accepted and animation.is_recovering():
		animation.cancel_recovery()
	return accepted

func is_busy() -> bool:
	return actions.is_busy() or animation.is_recovering()

func advance_recovery(delta: float) -> void:
	jump_buffer = 0
	coyote = 0
	facing = animation.recovery_facing
	var before: float = animation.recovery_travel()
	var after: float = animation.recovery_travel(animation.stumble_elapsed+delta)
	velocity.x = (after-before)*facing/maxf(delta,0.0001)
	velocity.y = minf(velocity.y+780*delta,450)
	move_and_slide()
	position.x = clampf(position.x,8,632)
	animation.advance(delta,Vector2.ZERO,is_on_floor(),facing)
	advance_model(delta,velocity)
	if not animation.is_recovering():
		velocity.x = 0
	modulate.a = 1
	queue_redraw()

func reset_action() -> void:
	actions.reset()
	animation.cancel_recovery()
	motion_3d = Motion3D.new()
	model_view.set_motion_pose(motion_3d.pose())
	modulate.a = 1
	queue_redraw()

func advance_action(delta: float) -> void:
	var name: String = actions.action
	var previous_time: float = actions.elapsed
	var travel := 0.0
	if name=="dodge_roll":
		var duration: float = ActionPoses.duration(name)
		var before: Dictionary = ActionPoses.pose(name,previous_time/duration)
		var after: Dictionary = ActionPoses.pose(name,(previous_time+delta)/duration)
		travel = (after.travel-before.travel)*facing
	velocity.x = travel/maxf(delta,0.0001)
	velocity.y = minf(velocity.y+780*delta,450)
	move_and_slide()
	position.x = clampf(position.x,8,632)
	actions.advance(delta)
	animation.advance(delta,Vector2.ZERO,is_on_floor(),facing)
	advance_model(delta,Vector2.ZERO,name=="crouch" and actions.hold_crouch)
	modulate.a = current_pose().get("opacity",1.0)
	for completed in actions.completed:
		action_finished.emit(completed)
	queue_redraw()

func current_pose() -> Dictionary:
	return actions.sample(animation.sample())

func _draw() -> void:
	if model_view!=null:
		model_view.set_facing(facing)

func advance_model(delta: float, speed: Vector2, crouching: bool = false) -> void:
	motion_3d.advance(delta,speed,is_on_floor(),crouching)
	model_view.set_facing(facing)
	model_view.set_motion_pose(motion_3d.pose())
