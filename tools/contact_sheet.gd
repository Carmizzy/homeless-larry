extends SceneTree

func _initialize() -> void:
	var ids := ["last_stop","tin_row","coinwash","the_cut","cinder_yard","sump_street","market_underpass","mercy_square","deadlight","terminal"]
	var sheet := Image.create(1280,1800,false,Image.FORMAT_RGB8)
	for i in ids.size():
		var path := ProjectSettings.globalize_path("res://artifacts/"+ids[i]+".png")
		var frame := Image.load_from_file(path)
		if frame==null:
			printerr("Missing capture: "+path)
			quit(1)
			return
		frame.resize(640,360,Image.INTERPOLATE_NEAREST)
		frame.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(frame,Rect2i(0,0,640,360),Vector2i(i%2*640,i/2*360))
	var status := sheet.save_png(ProjectSettings.globalize_path("res://artifacts/rustwater-ten-rooms.png"))
	print("CONTACT SHEET: "+str(status))
	quit(status)
