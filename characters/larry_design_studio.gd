extends Node3D
## Inspect the pixelated 3D character and its standard movement animations.

const MODEL = preload("res://scenes/larry_scruffy_charm.tscn")
const VIEW = preload("res://characters/larry_model_view.gd")
const Motion = preload("res://characters/larry_motion.gd")
var model: Node3D
var camera: Camera3D
var yaw := 25.0
var pitch := -3.0
var zoom := 66.0
var dragging := false
var capture_path := ""
var pixel_viewport: SubViewport
var animation_clip := ""
var animation_time := 0.0
var animation_playing := true
var animation_label: Label

func _ready() -> void:
	# Keep the labels sharp while the actual 3D stage renders at arcade resolution.
	pixel_viewport = SubViewport.new()
	pixel_viewport.name = "Pixel3DStage"
	pixel_viewport.size = Vector2i(320,180)
	pixel_viewport.own_world_3d = true
	pixel_viewport.msaa_3d = Viewport.MSAA_DISABLED
	pixel_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(pixel_viewport)
	var stage := Node3D.new()
	pixel_viewport.add_child(stage)
	VIEW.light_stage(stage,Color("172d32"))
	model = MODEL.instantiate()
	stage.add_child(model)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 0.1
	camera.far = 220
	stage.add_child(camera)
	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 17
	floor_mesh.bottom_radius = 18
	floor_mesh.height = 1.1
	floor_mesh.radial_segments = 64
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.position.y = -0.7
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("32494a")
	floor_material.roughness = 0.95
	floor_node.material_override = floor_material
	stage.add_child(floor_node)
	var pixel_layer := CanvasLayer.new()
	pixel_layer.layer = -1
	add_child(pixel_layer)
	var pixel_display := TextureRect.new()
	pixel_display.name = "Pixelated3DPreview"
	pixel_display.texture = pixel_viewport.get_texture()
	pixel_display.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pixel_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pixel_display.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pixel_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pixel_layer.add_child(pixel_display)
	pixel_display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var title := Label.new()
	title.text = "LARRY  /  SCRUFFY CHARM"
	title.position = Vector2(32,22)
	title.add_theme_font_size_override("font_size",25)
	title.modulate = Color("e7d9bb")
	canvas.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "PIXEL ARCADE  •  3D CHARACTER AND MOVEMENT"
	subtitle.position = Vector2(34,59)
	subtitle.add_theme_font_size_override("font_size",13)
	subtitle.modulate = Color("9eada4")
	canvas.add_child(subtitle)
	animation_label = subtitle
	var choices := VBoxContainer.new()
	choices.position = Vector2(32,116)
	choices.custom_minimum_size.x = 190
	canvas.add_child(choices)
	for item in [["","Rest design"],["idle","Unsteady idle"],["walk","Drunken walk"],["run","Drunken run"],["jump","Jump and landing"],["fall","Falling"],["land","Landing"],["crouch","Crouch"]]:
		var button := Button.new()
		button.text = item[1]
		button.custom_minimum_size = Vector2(190,34)
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(select_motion.bind(item[0]))
		choices.add_child(button)
	var help := Label.new()
	help.text = "Drag/arrows: rotate   Wheel: zoom   Space: pause   [ / ]: step   1–4: views   R: replay/reset   Esc: close"
	help.position = Vector2(32,676)
	help.add_theme_font_size_override("font_size",15)
	help.modulate = Color("c4c9b7")
	canvas.add_child(help)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--yaw="):
			yaw = float(argument.trim_prefix("--yaw="))
		if argument.begins_with("--capture="):
			capture_path = argument.trim_prefix("--capture=")
		if argument.begins_with("--clip="):
			animation_clip = argument.trim_prefix("--clip=")
		if argument.begins_with("--time="):
			animation_time = float(argument.trim_prefix("--time="))
	refresh()
	refresh_motion()
	if not capture_path.is_empty():
		capture.call_deferred()

func refresh() -> void:
	model.rotation_degrees.y = yaw
	var target := Vector3(0,35 if animation_clip=="jump" else 27,0)
	camera.size = zoom+(18 if animation_clip=="jump" else 0)
	camera.position = target+Vector3(0,0,110).rotated(Vector3.RIGHT,deg_to_rad(pitch))
	camera.look_at(target,Vector3.UP)
	pixel_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func select_motion(clip: String) -> void:
	animation_clip = clip
	animation_time = 0
	animation_playing = true
	refresh()
	refresh_motion()

func refresh_motion() -> void:
	if animation_clip.is_empty():
		model.skeleton.reset_bone_poses()
		animation_label.text = "PIXEL ARCADE  •  REST DESIGN"
	else:
		model.set_motion_pose(Motion.review_pose(animation_clip,animation_time))
		animation_label.text = "PIXEL ARCADE  •  "+animation_clip.to_upper()+"  •  "+("PLAYING" if animation_playing else "PAUSED")
	pixel_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _process(delta: float) -> void:
	if animation_clip.is_empty() or not animation_playing or not capture_path.is_empty():
		return
	var length := 1.1 if animation_clip=="jump" else Motion.duration(animation_clip)
	animation_time = fposmod(animation_time+delta,length+(0.4 if animation_clip in ["jump","fall","land"] else 0.0))
	refresh_motion()

func capture() -> void:
	for frame in 5:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var error := get_viewport().get_texture().get_image().save_png(capture_path)
	print("LARRY DESIGN CAPTURE: ",capture_path," / ",error)
	get_tree().quit(error)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			dragging = event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom = clampf(zoom+(-4 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 4),28,100)
			refresh()
	elif event is InputEventMouseMotion and dragging:
		yaw += event.relative.x*0.55
		pitch = clampf(pitch-event.relative.y*0.15,-12,15)
		refresh()
	elif event is InputEventKey and event.pressed:
		match event.physical_keycode:
			KEY_ESCAPE:
				get_tree().quit()
			KEY_SPACE:
				animation_playing = not animation_playing
				refresh_motion()
			KEY_BRACKETLEFT, KEY_BRACKETRIGHT:
				animation_playing = false
				animation_time = maxf(0,animation_time+(-1.0 if event.physical_keycode==KEY_BRACKETLEFT else 1.0)/30.0)
				refresh_motion()
			KEY_LEFT:
				yaw -= 10
			KEY_RIGHT:
				yaw += 10
			KEY_1:
				yaw = 0
			KEY_2:
				yaw = 35
			KEY_3:
				yaw = 90
			KEY_4:
				yaw = 180
			KEY_R:
				yaw = 25
				pitch = -3
				zoom = 66
				animation_time = 0
				refresh_motion()
		refresh()
