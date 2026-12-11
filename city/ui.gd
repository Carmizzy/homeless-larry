extends Node2D

const A = preload("res://city/pixel_art.gd")
const Catalog = preload("res://city/room_catalog.gd")
var city: Node2D
var display_font: Font = ThemeDB.fallback_font

func fine_text(value: String, pos: Vector2, size: int, color: Color) -> void:
	draw_string(display_font,pos+Vector2(0,size),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func panel(rect: Rect2, color: Color = Color("1b2b32")) -> void:
	A.box(self,rect.position.x+3,rect.position.y+3,rect.size.x,rect.size.y,Color(0.025,0.055,0.07,0.75))
	draw_rect(rect,color)
	draw_rect(rect,Color("64756e"),false,1)
	A.box(self,rect.position.x,rect.position.y,rect.size.x,2,A.GOLD)

func _draw() -> void:
	if not is_instance_valid(city) or city.current_room.is_empty():
		return
	if city.mode=="title":
		draw_title()
		return
	A.box(self,0,0,640,23,Color(0.045,0.085,0.105,0.87))
	A.box(self,12,8,4,7,A.GOLD)
	A.text(self,"RUSTWATER",Vector2(22,8),A.PAPER)
	A.text(self,"COLD RAIN / 08:43 PM",Vector2(438,8),Color("84958a"))
	A.text(self,"%02d/10" % city.visited.size(),Vector2(594,8),A.GOLD)
	A.line(self,12,22,628,22,Color("5d675d"))
	draw_string_outline(display_font,Vector2(14,48),city.current_room.name,HORIZONTAL_ALIGNMENT_LEFT,-1,18,2,Color("1c2e33"))
	fine_text(city.current_room.name,Vector2(14,30),18,A.PAPER)
	if city.room_title_time>0:
		A.text(self,city.current_room.subtitle,Vector2(15,52),Color("b2b39a"),1,true)
	A.box(self,0,345,640,15,Color(0.045,0.085,0.105,0.94))
	A.text(self,"A/D MOVE  SPACE JUMP  J JAB  K KICK  L ROLL  S CROUCH",Vector2(12,350),Color("a5b3a6"))
	A.text(self,"F2 ANIMATIONS  TAB MAP",Vector2(493,350),A.GOLD)
	if city.mode=="explore" and city.transition_timer<=0:
		draw_context()
	if city.mode=="map":
		draw_map()
	elif city.mode=="pause":
		draw_pause()
	elif city.mode=="inspect":
		draw_inspection()
	if city.transition_timer>0:
		var alpha := 1.0-absf(city.transition_timer-0.25)*4
		A.box(self,0,0,640,360,Color(0.055,0.09,0.11,clampf(alpha,0,1)))

func draw_context() -> void:
	for route in city.current_room.exits:
		if route.kind=="left":
			A.text(self,"<",Vector2(3,284),A.GOLD,1,true)
		elif route.kind=="right":
			A.text(self,">",Vector2(631,284),A.GOLD,1,true)
	var prompt := ""
	for route in city.current_room.exits:
		if route.kind=="passage" and absf(city.player.position.x-route.x)<25:
			prompt = "E / X  CUT THROUGH"
	if prompt.is_empty():
		for detail in city.current_room.inspect:
			if absf(city.player.position.x-detail.x)<36:
				prompt = "E / X  TAKE A LOOK"
	if not prompt.is_empty() and city.player.position.y>275:
		var px: float = clampf(city.player.position.x,75,565)
		var w := prompt.length()*6+10
		A.box(self,px-w/2.0,city.player.position.y-54,w,14,Color(0.07,0.13,0.16,0.94))
		A.centered(self,prompt,px,city.player.position.y-50,A.GOLD)

func draw_title() -> void:
	A.box(self,0,0,640,360,Color(0.025,0.07,0.10,0.59))
	A.box(self,29,28,582,301,Color(0.055,0.105,0.13,0.88))
	A.line(self,45,47,595,47,Color("68796d"))
	A.text(self,"A PLACE TO GET LOST",Vector2(54,59),Color("929f8c"))
	draw_string_outline(display_font,Vector2(50,128),"HOMELESS",HORIZONTAL_ALIGNMENT_LEFT,-1,44,2,Color("142a31"))
	fine_text("HOMELESS",Vector2(50,84),44,Color("d9c59c"))
	draw_string_outline(display_font,Vector2(49,181),"LARRY",HORIZONTAL_ALIGNMENT_LEFT,-1,58,2,Color("142a31"))
	fine_text("LARRY",Vector2(49,123),58,Color("ca9160"))
	A.box(self,54,187,76,3,Color("bf8d60"))
	A.text(self,"RUSTWATER",Vector2(54,205),Color("c2c5aa"),2)
	A.text(self,"TEN STREETS. NO CLEAN WAY THROUGH.",Vector2(54,226),Color("92a794"))
	A.text(self,"CITY ENVIRONMENT PREVIEW",Vector2(54,247),Color("768e87"))
	A.text(self,"> ENTER / A  WALK INTO TOWN",Vector2(54,283),Color("deb67b"))
	A.text(self,"FIXED CAMERA / KEYBOARD + CONTROLLER",Vector2(54,304),Color("748e85"))
	A.text(self,"RWT",Vector2(433,103),Color("52675e"),6)
	A.text(self,"WELCOME TO NOWHERE",Vector2(435,163),Color("879c87"))
	# Small directory motif, inspired by a municipal street sign.
	A.box(self,417,202,148,75,Color("263d42"))
	A.box(self,421,206,140,67,Color("21373e"))
	A.text(self,"CITY OF",Vector2(436,219),Color("9aa88e"))
	A.text(self,"RUSTWATER",Vector2(436,231),A.PAPER)
	A.line(self,435,246,549,246,Color("697c70"))
	A.text(self,"EST. 1908",Vector2(436,255),Color("829783"))

func draw_map() -> void:
	A.box(self,0,0,640,360,Color(0.055,0.105,0.13,0.97))
	A.text(self,"RUSTWATER",Vector2(27,27),A.PAPER,3)
	A.text(self,"MUNICIPAL STREET DIRECTORY",Vector2(29,58),Color("a1b09b"))
	A.text(self,"OVERWORLD / 10 ROOMS",Vector2(463,36),A.GOLD)
	var rooms: Array = Catalog.rooms()
	for row in 2:
		A.line(self,78,123+row*95,562,123+row*95,Color("6d8174"),2)
	for column in 5:
		A.line(self,79+column*120,123,79+column*120,218,Color("6d8174"),2)
	for i in rooms.size():
		var room: Dictionary = rooms[i]
		var x: int = 25+(i%5)*120
		var y: int = 91+(i/5)*95
		var active: bool = room.id==city.room_id
		var seen: bool = room.id in city.visited
		A.box(self,x,y,109,65,Color("334f50") if active else Color("243b42"))
		draw_rect(Rect2(x,y,109,65),A.GOLD if active else Color("60796b"),false,2 if active else 1)
		A.text(self,"%02d" % (i+1),Vector2(x+7,y+7),A.GOLD if seen else Color("6e8a7b"))
		var words := String(room.name).split(" ")
		var lines: Array[String] = [""]
		for word in words:
			if lines[-1].length()+word.length()>15:
				lines.append(word)
			else:
				lines[-1] += (" " if not lines[-1].is_empty() else "")+word
		for li in lines.size():
			A.text(self,lines[li],Vector2(x+7,y+23+li*10),A.PAPER if seen else Color("7b9586"))
		if not room.landmark.is_empty():
			A.text(self,"GATE",Vector2(x+7,y+52),Color("aa9e76"))
		if active:
			A.box(self,x+91,y+7,7,7,A.GOLD)
	A.text(self,"GOLD MARKER: YOU ARE HERE",Vector2(29,283),A.GOLD)
	A.text(self,"STREET EDGES CONNECT EAST / WEST.",Vector2(29,302),Color("a2b09a"))
	A.text(self,"MARKED PASSAGES CONNECT THE TWO ROWS. PRESS E / X.",Vector2(29,315),Color("a2b09a"))
	A.text(self,"TAB / BACK / ESC  RETURN TO STREET",Vector2(29,341),A.PAPER)

func draw_pause() -> void:
	A.box(self,0,0,640,360,Color(0.03,0.07,0.1,0.7))
	panel(Rect2(143,69,354,227))
	A.text(self,"TAKE A BREATHER",Vector2(165,92),A.PAPER,2)
	A.text(self,"ENTER / START  BACK TO THE STREET",Vector2(166,128),A.GOLD)
	A.text(self,"R  WALK FROM THE LAST STOP AGAIN",Vector2(166,148),Color("9eae99"))
	A.text(self,"Q  QUIT TO DESKTOP",Vector2(166,168),Color("9eae99"))
	A.line(self,165,188,473,188,Color("50695f"))
	A.text(self,"A/D OR LEFT STICK   WALK",Vector2(166,202),Color("aab5a2"))
	A.text(self,"SPACE / A  JUMP   SHIFT / LB  HURRY",Vector2(166,217),Color("aab5a2"))
	A.text(self,"E / X  LOOK OR USE PASSAGE",Vector2(166,232),Color("aab5a2"))
	A.text(self,"TAB / BACK  MAP    V  SOUND "+("OFF" if city.muted else "ON"),Vector2(166,247),Color("aab5a2"))
	A.text(self,"J JAB  K KICK  L ROLL  S CROUCH  F2 STUDIO",Vector2(166,277),Color("9eae99"))

func draw_inspection() -> void:
	A.box(self,0,0,640,360,Color(0.03,0.07,0.1,0.28))
	panel(Rect2(35,234,570,98),Color("22363d"))
	fine_text(city.inspection.title,Vector2(51,244),12,A.GOLD)
	for i in city.inspection.lines.size():
		fine_text(city.inspection.lines[i],Vector2(51,262+i*15),10,A.PAPER)
	A.text(self,"E / X / ESC  BACK",Vector2(483,314),Color("859f8d"))
