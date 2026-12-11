extends Node2D

const Poses = preload("res://city/action_poses.gd")
const Actions = preload("res://city/action_animation.gd")
const Locomotion = preload("res://city/animation_pose.gd")
const Visual = preload("res://city/larry_visual.gd")
const Model3D = preload("res://characters/larry_model_view.gd")
const Motion3D = preload("res://characters/larry_motion.gd")
const Props = preload("res://city/action_props.gd")
const LIST_TOP := 71.0
const LIST_ROW_HEIGHT := 11.0
const LIST_VISIBLE_ROWS := 21

class SpriteView extends Node2D:
	var pose: Dictionary = {}
	var facing := 1
	var model_view: Node2D
	var standard_clip := ""
	func _ready() -> void:
		model_view = Model3D.new()
		add_child(model_view)
		model_view.hide()
	func show_standard(clip: String, time: float, direction: int) -> void:
		standard_clip = clip
		model_view.visible = not clip.is_empty()
		if model_view.visible:
			model_view.set_facing(direction)
			model_view.set_motion_pose(Motion3D.review_pose(clip,time))
	func _draw() -> void:
		if standard_clip.is_empty():
			Visual.draw_pose(self,facing,pose)

class PropView extends Node2D:
	var studio: Node2D
	var front := false
	func _draw() -> void:
		if front:
			Props.foreground(self,studio.render_clip,studio.render_t,studio.review_time,studio.render_pose)
		else:
			Props.behind(self,studio.render_clip,studio.render_t,studio.review_time,studio.render_pose)

var clips: Array = []
var selected := 1
var list_scroll := 0
var review_time := 0.0
var playing := true
var autoplay := false
var facing := 1
var speed_index := 2
var speeds := [0.25,0.5,1.0]
var capture_mode := false
var live_mode := false
var live_actions = Actions.new()
var live_standard := false
var live_motion = Motion3D.new()
var locomotion = Locomotion.new()
var actor: SpriteView
var back_props: PropView
var front_props: PropView
var render_pose: Dictionary = {}
var render_clip := ""
var render_t := 0.0
var display_font: Font = ThemeDB.fallback_font

static func catalog() -> Array:
	var result: Array = [
		{"id":"idle","title":"Unsteady idle","duration":Locomotion.review_duration("idle"),"loop":true,"note":"Uneven torso sway; feet remain planted, head and pack follow."},
		{"id":"walk","title":"Drunken walk","duration":Locomotion.review_duration("walk"),"loop":true,"note":"Loose, uneven steps; his head and backpack lag behind each correction."},
		{"id":"run","title":"Drunken run","duration":Locomotion.review_duration("run"),"loop":true,"note":"A pitched-forward scramble with hurried steps and off-balance recovery."},
		{"id":"run_stumble","title":"Running stumble","duration":Locomotion.review_duration("run_stumble"),"loop":true,"note":"Every 25th running footfall: a deep lurch, late arm catch, overcorrection and final wobble."},
		{"id":"run_stagger","title":"Back-and-forth stagger","duration":Locomotion.review_duration("run_stagger"),"loop":false,"note":"Every fifth stumble sends Larry staggering back and forth before he regains control."},
		{"id":"run_fall","title":"Drunken fall","duration":Locomotion.review_duration("run_fall"),"loop":false,"note":"Every 250th stumble knocks Larry down; he struggles back to his feet."},
		{"id":"jab_combo","title":"Two quick jabs","duration":0.64,"note":"Lead hand, opposite hand, recover. Two punches maximum."},
	]
	for clip in Poses.CLIPS:
		if not clip.id in ["jab_1","jab_2"]:
			var entry: Dictionary = clip.duplicate()
			if entry.id=="crouch":
				entry["duration"] = Motion3D.duration("crouch")
				entry["loop"] = true
			elif entry.id=="land":
				entry["duration"] = Motion3D.duration("land")
			if entry.id=="bike_ride":
				entry["loop"] = true
			result.append(entry)
			if entry.id=="jump":
				result.append({"id":"fall","title":"3D falling","duration":0.5,"note":"Reach toward the pavement and prepare to land."})
	return result

func _ready() -> void:
	clips = catalog()
	var camera := Camera2D.new()
	camera.position = Vector2(320,180)
	camera.zoom = Vector2(2,2)
	camera.enabled = true
	add_child(camera)
	back_props = PropView.new()
	back_props.studio = self
	back_props.z_index = 1
	add_child(back_props)
	actor = SpriteView.new()
	actor.z_index = 2
	actor.scale = Vector2(2.0,2.0)
	add_child(actor)
	front_props = PropView.new()
	front_props.studio = self
	front_props.front = true
	front_props.z_index = 3
	add_child(front_props)
	refresh()

func select_clip(index: int) -> void:
	selected = posmod(index,clips.size())
	ensure_selection_visible()
	review_time = 0
	live_mode = false
	live_standard = false
	live_actions.reset()
	playing = true
	refresh()

func ensure_selection_visible() -> void:
	if selected<list_scroll:
		list_scroll = selected
	elif selected>=list_scroll+LIST_VISIBLE_ROWS:
		list_scroll = selected-LIST_VISIBLE_ROWS+1
	list_scroll = clampi(list_scroll,0,maxi(0,clips.size()-LIST_VISIBLE_ROWS))

func scroll_list(rows: int) -> void:
	list_scroll = clampi(list_scroll+rows,0,maxi(0,clips.size()-LIST_VISIBLE_ROWS))
	queue_redraw()

func seek(seconds: float) -> void:
	review_time = clampf(seconds,0,clips[selected].duration)
	live_mode = false
	refresh()

func refresh() -> void:
	if clips.is_empty():
		return
	var clip: Dictionary = clips[selected]
	var local_time := minf(review_time,clip.duration)
	render_clip = clip.id
	render_t = clampf(local_time/clip.duration,0,1)
	if live_mode:
		render_pose = live_actions.sample(locomotion.sample())
		render_clip = live_actions.action
		render_t = live_actions.elapsed/maxf(0.01,Poses.duration(render_clip))
	elif clip.id in ["idle","walk","run","run_stumble","run_stagger","run_fall"]:
		render_pose = Locomotion.review_pose(clip.id,local_time)
	elif clip.id=="jab_combo":
		var first: float = Poses.duration("jab_1")
		render_clip = "jab_1" if local_time<first else "jab_2"
		var t := local_time/first if local_time<first else (local_time-first)/Poses.duration("jab_2")
		render_t = clampf(t,0,1)
		render_pose = Poses.pose(render_clip,t,render_clip=="jab_1")
	elif clip.id=="fall":
		render_pose = Locomotion.review_pose("idle",0)
	else:
		render_pose = Poses.pose(clip.id,render_t)
	if render_pose.get("travel",0.0)>0:
		render_pose.offset.x += render_pose.travel
	actor.pose = render_pose
	actor.facing = facing
	if live_mode:
		live_standard = render_clip=="crouch" or (render_clip.is_empty() and live_standard)
	if live_mode and live_standard:
		actor.show_standard("idle",local_time,facing)
		actor.model_view.set_motion_pose(live_motion.pose())
	else:
		actor.show_standard(clip.id if clip.id in ["idle","walk","run","jump","fall","land","crouch"] and not live_mode else "",local_time,facing)
	# The fall's return to running travels farther than the short actions.
	# Leave room for its forward hand in either facing of the fixed stage.
	var stage_inset := 24 if clip.id=="run_fall" else 0
	actor.position = Vector2(150-stage_inset if facing==1 else 324+stage_inset,278)
	actor.modulate.a = render_pose.get("opacity",1.0)
	actor.queue_redraw()
	for prop_view in [back_props,front_props]:
		prop_view.position = actor.position
		prop_view.scale = Vector2(2.0*facing,2.0)
		prop_view.queue_redraw()
	queue_redraw()

func _process(delta: float) -> void:
	if capture_mode or not playing:
		return
	var step: float = delta*speeds[speed_index]
	if live_mode:
		live_actions.advance(step)
		live_motion.advance(step,Vector2.ZERO,true,live_actions.action=="crouch" and live_actions.hold_crouch)
		locomotion.advance(step,Vector2.ZERO,true,facing)
		review_time += step
	else:
		review_time += step
		var gap := 0.0 if clips[selected].get("loop",false) else 0.65
		if review_time>clips[selected].duration+gap:
			if autoplay:
				select_clip(selected+1)
			else:
				review_time = 0
	refresh()

func live_action(name: String) -> void:
	if not live_mode:
		live_actions.reset()
		live_motion = Motion3D.new()
		live_mode = true
		review_time = 0
	playing = true
	live_actions.request(name)
	refresh()

func _unhandled_input(event: InputEvent) -> void:
	if capture_mode:
		return
	if event is InputEventMouseButton and event.pressed:
		var mouse := get_global_mouse_position()
		var on_list := Rect2(468,LIST_TOP,156,LIST_VISIBLE_ROWS*LIST_ROW_HEIGHT).has_point(mouse)
		if on_list and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			scroll_list(-3 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 3)
			get_viewport().set_input_as_handled()
			return
		if on_list and event.button_index==MOUSE_BUTTON_LEFT:
			var index := list_scroll+int((mouse.y-LIST_TOP)/LIST_ROW_HEIGHT)
			if index<clips.size():
				select_clip(index)
		elif event.button_index==MOUSE_BUTTON_LEFT and Rect2(25,300,419,10).has_point(mouse):
			playing = false
			seek((mouse.x-25)/419*clips[selected].duration)
	if not event is InputEventKey or event.echo:
		return
	if event.physical_keycode==KEY_S and not event.pressed:
		live_actions.set_crouching(false)
		return
	if not event.pressed:
		return
	match event.physical_keycode:
		KEY_UP: select_clip(selected-1)
		KEY_DOWN: select_clip(selected+1)
		KEY_LEFT,KEY_RIGHT:
			playing = false
			seek(review_time+(-1.0/60 if event.physical_keycode==KEY_LEFT else 1.0/60))
		KEY_SPACE: playing = not playing
		KEY_R: select_clip(selected)
		KEY_F:
			facing *= -1
			refresh()
		KEY_T: speed_index = (speed_index+1)%speeds.size()
		KEY_A: autoplay = not autoplay
		KEY_J: live_action("jab")
		KEY_K: live_action("kick")
		KEY_L: live_action("dodge_roll")
		KEY_S:
			if not live_mode:
				live_action("crouch")
			live_actions.set_crouching(true)
		KEY_ESCAPE: get_tree().change_scene_to_file("res://scenes/main.tscn")

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not capture_mode:
		playing = false
		live_actions.set_crouching(false)

func text(value: String, pos: Vector2, size: int = 10, color: Color = Color("b9c5b2")) -> void:
	draw_string(display_font,pos,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360),Color("172b33"))
	draw_rect(Rect2(16,57,436,239),Color("20383e"))
	# Simple workshop street, with enough contrast to judge pale skin and denim.
	for brick in 18:
		draw_line(Vector2(18,90+brick*10),Vector2(450,90+brick*10),Color("294248"),0.5)
	for column in 12:
		draw_line(Vector2(25+column*39,65),Vector2(25+column*39,276),Color("294248"),0.5)
	draw_rect(Rect2(16,278,436,18),Color("314245"))
	draw_line(Vector2(16,278),Vector2(452,278),Color("768475"),0.8)
	text("LARRY / MOTION STUDY",Vector2(22,30),20,Color("ddc399"))
	text("RUSTWATER  /  CHARACTER ANIMATION REVIEW",Vector2(23,46),9,Color("829d91"))
	if clips.is_empty():
		return
	var clip: Dictionary = clips[selected]
	text("LIVE INPUT" if live_mode else clip.title,Vector2(28,78),12,Color("e0d7b7"))
	text("%.2fs   /   %.2fs" % [minf(review_time,clip.duration),clip.duration],Vector2(28,92),9,Color("849f91"))
	draw_rect(Rect2(464,57,162,247),Color("1d333b"))
	text("ANIMATIONS",Vector2(472,67),9,Color("d8c194"))
	if clips.size()>LIST_VISIBLE_ROWS:
		text("WHEEL",Vector2(592,67),7,Color("829d91"))
	for index in range(list_scroll,mini(clips.size(),list_scroll+LIST_VISIBLE_ROWS)):
		var y := LIST_TOP+(index-list_scroll)*LIST_ROW_HEIGHT
		if index==selected and not live_mode:
			draw_rect(Rect2(468,y,154,LIST_ROW_HEIGHT-1),Color("3e5a53"))
		text("%02d  %s" % [index+1,clips[index].title],Vector2(473,y+10),9,Color("e2d9b8") if index==selected else Color("99afa0"))
	if clips.size()>LIST_VISIBLE_ROWS:
		var track_height := LIST_VISIBLE_ROWS*LIST_ROW_HEIGHT
		var thumb_height := track_height*LIST_VISIBLE_ROWS/float(clips.size())
		var thumb_y := LIST_TOP+(track_height-thumb_height)*list_scroll/float(clips.size()-LIST_VISIBLE_ROWS)
		draw_rect(Rect2(624,LIST_TOP,1,track_height),Color("304b4b"))
		draw_rect(Rect2(624,thumb_y,1,thumb_height),Color("b49c72"))
	draw_rect(Rect2(25,302,419,4),Color("3a5657"))
	draw_rect(Rect2(25,302,419*clampf(review_time/clip.duration,0,1),4),Color("c6ab7b"))
	text("SPACE  "+("PAUSE" if playing else "PLAY")+"     R  REPLAY     F  FLIP     T  %.2fx" % speeds[speed_index],Vector2(25,321),9,Color("d0cfad"))
	text("UP/DOWN  CLIP    LEFT/RIGHT  STEP    A  AUTOPLAY "+("ON" if autoplay else "OFF"),Vector2(25,335),8)
	text("J  JAB (TAP TWICE)    K  KICK    L  ROLL    HOLD S  CROUCH    ESC  CITY",Vector2(25,349),8,Color("859e90"))
	text("%d CLIPS" % clips.size(),Vector2(472,322),10,Color("d4bb8b"))
	text("Facing "+("right" if facing==1 else "left"),Vector2(472,338),9)
