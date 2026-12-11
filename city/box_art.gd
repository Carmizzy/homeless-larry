extends RefCounted

const D = preload("res://city/detail_art.gd")
const Tracks = preload("res://city/box_tracks.gd")

static func shape(c: CanvasItem, points: Array, color: Color) -> void:
	var packed := PackedVector2Array()
	for point in points:
		packed.append(point)
	c.draw_colored_polygon(packed,color)

static func behind(c: CanvasItem, name: String, t: float, _clock: float) -> void:
	if name not in ["box_enter","box_exit"]:
		return
	c.draw_set_transform_matrix(Tracks.box_transform())
	# A long appliance carton, tipped onto its side. The opening faces left;
	# the nearer right panel is drawn over Larry separately as he crawls in.
	shape(c,[Vector2(28,-29),Vector2(58,-31),Vector2(85,-28),Vector2(85,0),Vector2(28,0)],Color("28302d"))
	D.gradient(c,Rect2(29,-28,55,27),Color("5d513c"),Color("302f28"))
	# The far inner wall disappears into the unlit end of the shelter.
	for band in 15:
		var u := float(band)/14.0
		D.rect(c,29+band*2,-28,2.1,27,Color("6b5940").lerp(Color("30342c"),u))
	shape(c,[Vector2(29,-28),Vector2(58,-29),Vector2(81,-26),Vector2(57,-25),Vector2(29,-25)],Color("807052"))
	D.line(c,Vector2(31,-26),Vector2(55,-27),Color("a28c64"),0.55)
	D.line(c,Vector2(31,-24.5),Vector2(57,-25),Color("3b3b2e"),0.75)
	D.line(c,Vector2(56,-25),Vector2(56,-2),Color("34362b"),0.7)
	D.line(c,Vector2(58,-25),Vector2(80,-23),Color("706448"),0.55)
	# Compressed cardboard under an old olive cloth makes a modest bed.
	shape(c,[Vector2(29,-4.5),Vector2(72,-5),Vector2(81,-2),Vector2(32,-1)],Color("88724e"))
	D.line(c,Vector2(30,-2.5),Vector2(77,-2.5),Color("b49a68"),0.55)
	for ridge in 14:
		D.line(c,Vector2(32+ridge*3,-2.2),Vector2(33+ridge*3,-1.4),Color("4a4733"),0.45)
	shape(c,[Vector2(33,-5),Vector2(41,-7),Vector2(55,-6),Vector2(64,-4),Vector2(57,-2.5),Vector2(35,-3)],Color("59604a"))
	D.line(c,Vector2(36,-4.8),Vector2(48,-5.4),Color("777c5d"),0.6)
	D.line(c,Vector2(45,-3),Vector2(57,-3.7),Color("343e33"),0.6)
	shape(c,[Vector2(30,-4),Vector2(34,-5),Vector2(39,-4.4),Vector2(36,-3),Vector2(30,-3)],Color("a8a18a"))
	D.line(c,Vector2(31,-3.6),Vector2(36,-4.3),Color("5c6656"),0.45)
	# The narrow far edge stays behind the character, keeping the mouth open.
	D.line(c,Vector2(28,-29),Vector2(28,-0.5),Color("ac9164"),1.4)
	D.line(c,Vector2(29.5,-27),Vector2(29.5,-5),Color("67583f"),0.55)
	var layout := Tracks.local_layout(name,t)
	var hinge: Vector2 = layout.hinge
	# The roof behind the hinged front flap has crushed, uneven corners.
	shape(c,[hinge,Vector2(58,-31),Vector2(85,-28),Vector2(82,-26.5),Vector2(58,-28),hinge+Vector2(0,1.7)],Color("9b7e52"))
	D.line(c,Vector2(59,-30),Vector2(82,-27.8),Color("b49a68"),0.65)
	D.line(c,Vector2(63,-28.6),Vector2(79,-27.2),Color("695c40"),0.5)
	c.draw_set_transform(Vector2.ZERO)

static func foreground(c: CanvasItem, name: String, t: float, _clock: float, _pose: Dictionary) -> void:
	if name not in ["box_enter","box_exit"]:
		return
	c.draw_set_transform_matrix(Tracks.box_transform())
	# This opaque near side only masks the carton itself, never the street.
	shape(c,[Vector2(58,-29),Vector2(61,-28.5),Vector2(63,-29),Vector2(85,-27.5),Vector2(85,-1),Vector2(82,0),Vector2(58,0)],Color("665039"))
	D.gradient(c,Rect2(59,-27,25,26),Color("a38355"),Color("796041"))
	shape(c,[Vector2(59,-27),Vector2(72,-26),Vector2(83,-23.5),Vector2(83,-21),Vector2(70,-24),Vector2(59,-24.5)],Color("ae8c5a"))
	# A broad fold, sagged lower edge and paper fibres keep it visibly used.
	D.line(c,Vector2(59,-26.5),Vector2(59,-1.5),Color("c1a171"),0.9)
	D.line(c,Vector2(60.7,-25),Vector2(60.7,-3),Color("786040"),0.55)
	D.line(c,Vector2(82.5,-25),Vector2(82.5,-2),Color("5c4f38"),0.8)
	shape(c,[Vector2(59,-5.5),Vector2(67,-4),Vector2(73,-5),Vector2(84,-3),Vector2(84,-1),Vector2(59,-1)],Color("68573d"))
	D.line(c,Vector2(62,-3),Vector2(78,-2.4),Color("a68a5c"),0.55)
	# Clouded packing tape is split where the carton has been opened.
	shape(c,[Vector2(68,-27),Vector2(72,-26.5),Vector2(72,-16),Vector2(70.5,-14.5),Vector2(71,-5),Vector2(67.5,-5.5)],Color("b19a68"))
	D.line(c,Vector2(69,-25),Vector2(69.7,-16),Color("c8af7d"),0.55)
	D.line(c,Vector2(70,-13.5),Vector2(69.5,-7),Color("8c7953"),0.6)
	D.line(c,Vector2(67,-15),Vector2(72,-17),Color("695b40"),0.65)
	# Rustwater grime: water tide, scuffs and a soft patch of delaminated paper.
	shape(c,[Vector2(75,-11),Vector2(79,-12.5),Vector2(82,-11.5),Vector2(82,-8.5),Vector2(79,-7),Vector2(75,-8.5)],Color("8a754f"))
	D.line(c,Vector2(76,-10.5),Vector2(80,-11),Color("b59a69"),0.5)
	D.line(c,Vector2(76,-9),Vector2(80,-8.7),Color("655a3d"),0.5)
	for scuff in [Vector2(63,-20),Vector2(78,-19),Vector2(64,-9),Vector2(76,-4.5)]:
		D.line(c,scuff,scuff+Vector2(2,-0.6),Color("c1a172"),0.5)
	D.line(c,Vector2(60,-17),Vector2(64,-15),Color("7d6746"),0.6)
	D.line(c,Vector2(74,-22),Vector2(80,-20),Color("7a6445"),0.55)
	# A thin lower flap and its corrugated cut edge stop exactly at ground.
	shape(c,[Vector2(28,-1.5),Vector2(58,-1.5),Vector2(61,0),Vector2(29,0)],Color("a78b5d"))
	D.line(c,Vector2(30,-1),Vector2(57,-1),Color("d0ad74"),0.5)
	for fibre in 11:
		D.line(c,Vector2(30+fibre*2.5,-0.8),Vector2(30.5+fibre*2.5,-0.2),Color("5f5339"),0.4)
	var layout := Tracks.local_layout(name,t)
	var hinge: Vector2 = layout.hinge
	var tip: Vector2 = layout.flap_tip
	# This is the same hinge and free edge used by the animation's hand grip.
	var span := Vector2(30,-1)
	# The flap briefly becomes edge-on while opening. Keep the projected
	# quad convex and draw only its edge at that instant.
	if absf((tip-hinge).cross(span))>0.1:
		shape(c,[hinge,tip,tip+span,hinge+span],Color("a88b5b"))
	D.line(c,tip,tip+Vector2(30,-0.8),Color("c5a575"),0.8)
	D.line(c,hinge,hinge+Vector2(30,-1),Color("6c593d"),0.7)
	D.line(c,tip+Vector2(3,-0.1),tip+Vector2(25,-0.7),Color("8b734d"),0.55)
	D.line(c,tip+Vector2(19,-0.5),hinge+Vector2(19,-0.6),Color("bca16b"),1.4)
	# A torn bite out of the free edge is outlined without cutting into Larry.
	D.line(c,tip+Vector2(7,-0.2),tip+Vector2(9,0.6),Color("63553c"),0.55)
	D.line(c,tip+Vector2(9,0.6),tip+Vector2(11,-0.3),Color("d0ac76"),0.5)
	c.draw_set_transform(Vector2.ZERO)
