extends SceneTree
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		if failures<16:
			printerr("FAIL: ",message)
func run() -> void:
	create_timer(20).timeout.connect(func(): printerr("Motion tests timed out"); quit(1))
	await load("res://tests/test_larry_motion.gd").run(Callable(self,"check"),self)
	print("3D MOTION TESTS: ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)
