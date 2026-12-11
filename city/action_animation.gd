extends RefCounted

const Poses = preload("res://city/action_poses.gd")
const PRIORITY := {"take_hit":1,"bike_hit":1,"knockdown":2,"bike_wipeout":2,"arrest":3}

var action := ""
var elapsed := 0.0
var queued_jab := false
var hold_crouch := false
var completed: Array[String] = []

func is_busy() -> bool:
	return not action.is_empty()

func request(name: String) -> bool:
	if name=="jab":
		if action=="jab_1" and not queued_jab:
			queued_jab = true
			return true
		name = "jab_1"
	if Poses.duration(name)<=0:
		return false
	if is_busy():
		var interrupts: bool = PRIORITY.get(name,0)>PRIORITY.get(action,0)
		if not interrupts and not (action=="crouch" and name=="dodge_roll"):
			return false
	action = name
	elapsed = 0
	queued_jab = false
	completed.clear()
	return true

func set_crouching(held: bool) -> void:
	hold_crouch = held
	if held and not is_busy():
		request("crouch")

func reset() -> void:
	action = ""
	elapsed = 0
	queued_jab = false
	hold_crouch = false
	completed.clear()

func advance(delta: float) -> void:
	completed.clear()
	if delta<=0:
		return
	if not is_busy() and hold_crouch:
		action = "crouch"
		elapsed = 0
	if not is_busy():
		return
	elapsed += delta
	if action=="crouch" and hold_crouch:
		elapsed = minf(elapsed,Poses.duration(action)*0.5)
	while is_busy() and elapsed>=Poses.duration(action):
		elapsed -= Poses.duration(action)
		completed.append(action)
		if action=="jab_1" and queued_jab:
			action = "jab_2"
			queued_jab = false
		else:
			action = ""
			elapsed = 0
	if not is_busy() and hold_crouch:
		action = "crouch"
		elapsed = 0

func sample(base: Dictionary) -> Dictionary:
	if not is_busy():
		return base.duplicate()
	var composed := base.duplicate()
	composed.merge(Poses.pose(action,elapsed/Poses.duration(action),action=="jab_1" and queued_jab),true)
	return composed
