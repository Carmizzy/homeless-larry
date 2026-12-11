extends Node2D
## Pixelated live 3D rendering for both gameplay and animation review.

const MODEL = preload("res://scenes/larry_scruffy_charm.tscn")
const WORLD_SIZE := 88.0
# One rendered pixel per world unit, enlarged to crisp 2x blocks in the city.
const RESOLUTION := 88
var viewport: SubViewport
var model: Node3D
var facing := 0

static func light_stage(parent: Node3D, backdrop: Color = Color(0,0,0,0)) -> void:
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = backdrop
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color("a8bcc5")
	environment.environment.ambient_light_energy = 0.5
	environment.environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	parent.add_child(environment)
	for setup in [["Warm_key",Vector3(-34,-32,0),Color("ffe6c6"),0.65],["Cool_fill",Vector3(-15,132,0),Color("afc6d6"),0.25],["Soft_rim",Vector3(-25,205,0),Color("dad8b7"),0.35]]:
		var light := DirectionalLight3D.new()
		light.name = setup[0]
		light.rotation_degrees = setup[1]
		light.light_color = setup[2]
		light.light_energy = setup[3]
		light.shadow_enabled = setup[0]=="Warm_key"
		parent.add_child(light)

func _ready() -> void:
	viewport = SubViewport.new()
	viewport.name = "Larry3DViewport"
	viewport.size = Vector2i(RESOLUTION,RESOLUTION)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(viewport)
	var stage := Node3D.new()
	stage.name = "LitCharacterStage"
	viewport.add_child(stage)
	light_stage(stage)
	model = MODEL.instantiate()
	stage.add_child(model)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = WORLD_SIZE
	# Headroom includes the studio's translated jump arc at the same pixel density.
	camera.position = Vector3(0,35,100)
	camera.near = 0.1
	camera.far = 200
	stage.add_child(camera)
	var sprite := Sprite2D.new()
	sprite.name = "Live3DCharacter"
	sprite.texture = viewport.get_texture()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var composite := CanvasItemMaterial.new()
	composite.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	sprite.material = composite
	sprite.scale = Vector2.ONE*WORLD_SIZE/RESOLUTION
	sprite.position.y = -35
	add_child(sprite)
	set_facing(1)

func set_facing(direction: int) -> void:
	if model==null or facing==direction:
		return
	facing = direction
	model.rotation_degrees.y = 63.0*direction
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()

func set_motion_pose(pose: Dictionary) -> void:
	if model==null:
		return
	model.set_motion_pose(pose)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func _draw() -> void:
	# Contact shadow belongs on the 2D pavement; mesh self-shadowing is 3D.
	for ring in range(8,0,-1):
		var t := ring/8.0
		draw_set_transform(Vector2(0,0.4),0,Vector2(8*t,1.5*t))
		draw_circle(Vector2.ZERO,1,Color(0.04,0.08,0.09,0.025))
	draw_set_transform(Vector2.ZERO)
