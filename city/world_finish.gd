extends Node2D

func _ready() -> void:
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://city/world_finish.gdshader")
	material = finish
	z_index = 30
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0,0,640,360),Color.WHITE)
