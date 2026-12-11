extends RefCounted

static func building(x: int, width: int, height: int, kind: String, sign_text: String, tone: int = 0) -> Dictionary:
	return {"x": x, "w": width, "h": height, "kind": kind, "sign": sign_text, "tone": tone}

static func prop(kind: String, x: int, y: int = 312, variant: int = 0) -> Dictionary:
	return {"kind": kind, "x": x, "y": y, "variant": variant}

static func rooms() -> Array[Dictionary]:
	var data: Array[Dictionary] = [
		{
			"id": "last_stop", "name": "LAST STOP", "subtitle": "NOT MUCH OF A WELCOME.", "grid": Vector2i(0, 0),
			"accent": Color("d69c62"), "sky": Color("293337"), "landmark": "", "landmark_x": 0,
			"buildings": [building(-25, 176, 190, "brick", "ROOMS / WEEKLY", 0), building(166, 134, 157, "shop", "NIGHT OWL", 1), building(314, 146, 179, "brick", "RUSTWATER", 2), building(483, 178, 220, "industrial", "NO VACANCY", 0)],
			"props": [prop("bus_shelter", 74), prop("pole", 155), prop("hydrant", 202), prop("bench", 252), prop("trash", 309, 312, 1), prop("newspaper", 378), prop("dumpster", 445), prop("crate", 500), prop("bicycle", 553), prop("pigeon", 330), prop("puddle", 130, 332), prop("puddle", 412, 338)],
			"platforms": [Rect2(492, 278, 53, 6), Rect2(541, 232, 63, 6), Rect2(485, 187, 58, 6)],
			"inspect": [{"x": 86, "title": "THE LAST BUS", "lines": ["The timetable expired three winters ago.", "Someone has written STILL WAITING beneath it."]}, {"x": 380, "title": "RUSTWATER GAZETTE", "lines": ["MAYOR PROMISES A CLEANER TOMORROW.", "The date is seven years old."]}],
		},
		{
			"id": "tin_row", "name": "TIN ROW", "subtitle": "CHEAP ROOMS. THIN WALLS.", "grid": Vector2i(1, 0),
			"accent": Color("b98363"), "sky": Color("303039"), "landmark": "", "landmark_x": 0,
			"buildings": [building(-15, 160, 248, "tenement", "THE GABLES", 2), building(158, 162, 206, "tenement", "ROOMS $18", 0), building(337, 130, 235, "brick", "HOT WATER?", 1), building(482, 180, 179, "shop", "PAWN", 2)],
			"props": [prop("pole", 48), prop("laundry", 199, 154), prop("fire_escape", 364, 260), prop("trash", 150, 312, 2), prop("mattress", 286), prop("hydrant", 427), prop("crate", 487), prop("bicycle", 550), prop("pigeon", 590), prop("puddle", 228, 332), prop("barrel", 328)],
			"platforms": [Rect2(330, 271, 62, 6), Rect2(371, 224, 62, 6), Rect2(326, 177, 62, 6)],
			"inspect": [{"x": 287, "title": "CURBSIDE COMFORT", "lines": ["FREE MATTRESS. MOSTLY DRY.", "A handwritten sign asks you not to take the bricks."]}, {"x": 515, "title": "THIRD CHANCE PAWN", "lines": ["The neon says OPEN. The door says NEVER.", "Someone is watching television upstairs."]}],
		},
		{
			"id": "coinwash", "name": "COINWASH CORNER", "subtitle": "EVERYTHING COMES OUT A LITTLE GREY.", "grid": Vector2i(2, 0),
			"accent": Color("74b4b0"), "sky": Color("253940"), "landmark": "", "landmark_x": 0,
			"buildings": [building(-30, 150, 206, "brick", "PAYDAY", 2), building(132, 229, 153, "laundry", "SPIN CITY", 1), building(377, 111, 233, "tenement", "DENTAL", 0), building(505, 157, 173, "shop", "COLD BEER", 2)],
			"props": [prop("pole", 121), prop("newspaper", 163), prop("bench", 249), prop("trash", 353, 312, 1), prop("hydrant", 411), prop("bicycle", 463), prop("dumpster", 566), prop("pigeon", 195), prop("puddle", 264, 331), prop("puddle", 512, 342), prop("crate", 543)],
			"platforms": [Rect2(527, 278, 48, 6), Rect2(568, 231, 60, 6)],
			"inspect": [{"x": 230, "title": "SPIN CITY LAUNDROMAT", "lines": ["LAST WASH 9 PM. NO SLEEPING.", "One machine has been spinning the same sock all night."]}, {"x": 552, "title": "AFTER HOURS", "lines": ["The refrigerator hum reaches the pavement.", "The clerk has taped cardboard over the broken glass."]}],
		},
		{
			"id": "the_cut", "name": "THE CUT", "subtitle": "THE CITY LOOKS AWAY HERE.", "grid": Vector2i(3, 0),
			"accent": Color("c6756e"), "sky": Color("302b38"), "landmark": "ALLEYWAY", "landmark_x": 322,
			"buildings": [building(-45, 252, 257, "tenement", "KEEP OUT", 0), building(220, 193, 196, "industrial", "DELIVERIES", 2), building(433, 228, 251, "brick", "ROOMS", 1)],
			"props": [prop("fire_escape", 96, 240), prop("pipe", 198), prop("dumpster", 250), prop("trash", 281, 312, 2), prop("barrel", 374), prop("trash", 412, 312, 1), prop("pole", 471), prop("crate", 539), prop("pigeon", 171), prop("puddle", 331, 332), prop("laundry", 260, 139)],
			"platforms": [Rect2(46, 275, 63, 6), Rect2(96, 228, 63, 6), Rect2(45, 181, 63, 6)],
			"inspect": [{"x": 322, "title": "THE ALLEYWAY", "lines": ["A chained service gate disappears into the dark.", "The graffiti reads: NOTHING GOOD TAKES A SHORTCUT."]}, {"x": 91, "title": "FIRE ESCAPE", "lines": ["The ladder ends a full floor above the pavement.", "A practical joke, approved by the landlord."]}],
		},
		{
			"id": "cinder_yard", "name": "CINDER YARD", "subtitle": "CUSTOMER PARKING. NO CUSTOMERS.", "grid": Vector2i(4, 0),
			"accent": Color("ce9959"), "sky": Color("383535"), "landmark": "PARKING LOT", "landmark_x": 362,
			"buildings": [building(-25, 180, 172, "industrial", "BUD'S AUTO", 0), building(176, 151, 111, "garage", "CASH ONLY", 2), building(475, 192, 180, "industrial", "SELF STORAGE", 1)],
			"props": [prop("fence", 302, 289, 3), prop("car", 92, 312, 0), prop("car", 242, 312, 1), prop("cart", 451), prop("tires", 505), prop("pole", 407), prop("barrel", 167), prop("trash", 553, 312, 2), prop("pigeon", 321), prop("puddle", 130, 337), prop("cone", 384)],
			"platforms": [Rect2(491, 276, 58, 6), Rect2(544, 230, 65, 6)],
			"inspect": [{"x": 362, "title": "CINDER PARKING", "lines": ["A padlocked car park stretches behind the fence.", "The pay machine still wants exact change."]}, {"x": 93, "title": "ONE CAREFUL OWNER", "lines": ["The windshield advertises a price in shoe polish.", "The engine is a family of weeds."]}],
		},
		{
			"id": "sump_street", "name": "SUMP STREET", "subtitle": "EVERYTHING FLOWS DOWNHILL.", "grid": Vector2i(0, 1),
			"accent": Color("8ca47d"), "sky": Color("293b38"), "landmark": "SEWER", "landmark_x": 352,
			"buildings": [building(-18, 206, 227, "industrial", "RUSTWATER WATER", 1), building(207, 167, 164, "industrial", "PUMP 04", 0), building(396, 122, 212, "brick", "NO DUMPING", 2), building(536, 131, 180, "garage", "WORKS", 0)],
			"props": [prop("pipe", 177), prop("pipe", 390), prop("fence", 453, 290, 2), prop("barrel", 80), prop("barrel", 108, 312, 1), prop("trash", 228, 312, 2), prop("hydrant", 285), prop("manhole", 352), prop("crate", 552), prop("pigeon", 476), prop("puddle", 330, 336), prop("puddle", 139, 329)],
			"platforms": [Rect2(538, 274, 62, 6), Rect2(479, 227, 63, 6), Rect2(535, 180, 65, 6)],
			"inspect": [{"x": 352, "title": "MUNICIPAL SEWER ACCESS", "lines": ["Warm air rises through a rusted service grate.", "The water below sounds much deeper than it should."]}, {"x": 89, "title": "NOT FOR DRINKING", "lines": ["Three separate labels say DO NOT DRINK.", "None of them says what is actually inside."]}],
		},
		{
			"id": "market_underpass", "name": "MARKET UNDERPASS", "subtitle": "FRESH TODAY. PROBABLY.", "grid": Vector2i(1, 1),
			"accent": Color("cc9d68"), "sky": Color("30383b"), "landmark": "", "landmark_x": 0,
			"buildings": [building(-35, 169, 184, "shop", "FISH & CHIPS", 0), building(159, 185, 136, "shop", "NICE PRICE", 2), building(365, 132, 201, "brick", "STORAGE", 1), building(510, 155, 155, "shop", "LUCKY FOOD", 0)],
			"props": [prop("overpass", 0, 123), prop("stall", 207), prop("stall", 401, 312, 1), prop("crate", 134), prop("crate", 481), prop("trash", 331, 312, 1), prop("cart", 563), prop("pole", 51), prop("pigeon", 292), prop("puddle", 220, 339), prop("barrel", 600)],
			"platforms": [Rect2(106, 276, 67, 6), Rect2(166, 229, 67, 6)],
			"inspect": [{"x": 206, "title": "NICE PRICE MARKET", "lines": ["The fruit is arranged with its good side facing out.", "A cardboard sign says WE TRUST YOU. CASH UP FRONT."]}, {"x": 401, "title": "CLOSED FOR LUNCH", "lines": ["A folding chair, a cold radio, and a ring of old tea.", "Lunch appears to have lasted several weeks."]}],
		},
		{
			"id": "mercy_square", "name": "MERCY SQUARE", "subtitle": "PLEASE KEEP OFF WHAT IS LEFT OF THE GRASS.", "grid": Vector2i(2, 1),
			"accent": Color("9ba778"), "sky": Color("2e3a38"), "landmark": "PARK", "landmark_x": 325,
			"buildings": [building(-45, 194, 203, "brick", "ST. MERCY", 2), building(174, 122, 146, "brick", "PUBLIC BATHS", 0), building(465, 202, 219, "tenement", "BELLEVUE", 1)],
			"props": [prop("tree", 100), prop("tree", 441), prop("park_gate", 325), prop("bench", 194), prop("bench", 489), prop("hydrant", 559), prop("trash", 236, 312, 2), prop("pigeon", 374), prop("pigeon", 397, 312, 1), prop("pole", 586), prop("puddle", 111, 339), prop("crate", 146)],
			"platforms": [Rect2(37, 274, 60, 6), Rect2(97, 227, 60, 6)],
			"inspect": [{"x": 325, "title": "MERCY MEMORIAL PARK", "lines": ["The gate is chained. The park is losing the argument.", "Someone keeps leaving fresh flowers between the bars."]}, {"x": 198, "title": "A GENEROUS DONATION", "lines": ["THIS BENCH DONATED BY THE RUSTWATER BUSINESS COUNCIL.", "The plaque is screwed to the only surviving slat."]}],
		},
		{
			"id": "deadlight", "name": "DEADLIGHT ARCADE", "subtitle": "A LITTLE LIGHT GOES A LONG WAY.", "grid": Vector2i(3, 1),
			"accent": Color("a68eb7"), "sky": Color("302c41"), "landmark": "", "landmark_x": 0,
			"buildings": [building(-15, 153, 230, "tenement", "WAX HOTEL", 0), building(154, 224, 177, "arcade", "DEADLIGHT", 2), building(398, 117, 213, "brick", "TATTOO", 1), building(532, 137, 156, "shop", "VIDEO", 0)],
			"props": [prop("pole", 144), prop("bicycle", 73), prop("trash", 368, 312, 1), prop("newspaper", 202), prop("dumpster", 453), prop("crate", 552), prop("pigeon", 335), prop("puddle", 278, 337), prop("puddle", 565, 332), prop("barrel", 593), prop("fire_escape", 425, 259)],
			"platforms": [Rect2(391, 276, 63, 6), Rect2(442, 229, 63, 6), Rect2(395, 182, 63, 6)],
			"inspect": [{"x": 270, "title": "DEADLIGHT AMUSEMENTS", "lines": ["The machines inside are dark, except for one.", "INSERT COIN flashes at an empty room."]}, {"x": 200, "title": "MISSING", "lines": ["Rain has washed the face off the flyer.", "The phone number is still legible. Nobody tore a tab."]}],
		},
		{
			"id": "terminal", "name": "RUSTWATER TERMINAL", "subtitle": "SOMEWHERE ELSE IS STILL SOMEWHERE.", "grid": Vector2i(4, 1),
			"accent": Color("d5ad70"), "sky": Color("303943"), "landmark": "BUS STATION", "landmark_x": 333,
			"buildings": [building(-30, 172, 224, "brick", "EASY CREDIT", 0), building(158, 336, 197, "terminal", "RUSTWATER TRANSIT", 1), building(512, 164, 165, "shop", "LAST COFFEE", 2)],
			"props": [prop("pole", 119), prop("bus", 74), prop("bench", 205), prop("newspaper", 484), prop("hydrant", 550), prop("trash", 588, 312, 2), prop("cart", 449), prop("pigeon", 261), prop("puddle", 336, 337), prop("puddle", 501, 329), prop("cone", 373)],
			"platforms": [Rect2(541, 276, 61, 6), Rect2(487, 229, 61, 6)],
			"inspect": [{"x": 333, "title": "RUSTWATER TRANSIT", "lines": ["The departure hall is closed behind a steel shutter.", "A faded poster promises A BETTER PLACE AWAITS."]}, {"x": 73, "title": "OUT OF SERVICE", "lines": ["The bus has not moved, but its tires are still warm.", "Someone has left a paper cup on the driver's seat."]}],
		},
	]
	for i in data.size():
		var exits: Array[Dictionary] = []
		if i % 5 > 0:
			exits.append({"kind": "left", "x": 8, "to": data[i - 1].id, "spawn": Vector2(609, 312)})
		if i % 5 < 4:
			exits.append({"kind": "right", "x": 632, "to": data[i + 1].id, "spawn": Vector2(31, 312)})
		var paired_index := i + 5 if i < 5 else i - 5
		var passage_x: int = [580, 449, 52, 504, 589][i % 5]
		exits.append({"kind": "passage", "x": passage_x, "to": data[paired_index].id, "spawn": Vector2(passage_x, 312)})
		data[i]["exits"] = exits
	return data

static func room(id: String) -> Dictionary:
	for entry in rooms():
		if entry.id == id:
			return entry
	return {}
