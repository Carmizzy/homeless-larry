@tool
extends Node3D
## Volumetric Scruffy Charm with a real skeleton. Units match the city scale.

const Rig = preload("res://characters/larry_skeleton.gd")

const SKIN := Color("e5bd96")
const SKIN_SHADE := Color("ba8664")
const HAIR := Color("18201f")
const HAIR_LIGHT := Color("27332e")
const CREAM := Color("e9dfbd")
const DENIM := Color("3e6594")
const OLIVE := Color("64734a")

var materials: Dictionary = {}
var head: Node3D
var skeleton: Skeleton3D

func _ready() -> void:
	if get_child_count()==0:
		if Engine.is_editor_hint() or Rig.cached_parts.is_empty():
			build()
		if not Engine.is_editor_hint():
			skeleton = Rig.install(self)
			head = null

func set_motion_pose(pose: Dictionary) -> void:
	if skeleton!=null:
		Rig.apply(skeleton,pose.bones)

func material(color: Color, roughness: float = 0.88) -> StandardMaterial3D:
	var key := color.to_html()+str(roughness)
	if materials.has(key):
		return materials[key]
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = roughness
	# Banded diffuse light and matte highlights give the real meshes an arcade
	# character treatment, while preserving round silhouettes and actual depth.
	result.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	result.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	materials[key] = result
	return result

func part(parent: Node3D, label: String, mesh: Mesh, color: Color, at: Vector3, size: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = material(color)
	node.position = at
	node.scale = size
	parent.add_child(node)
	return node

func group(parent: Node3D, label: String, at: Vector3 = Vector3.ZERO) -> Node3D:
	var node := Node3D.new()
	node.name = label
	node.position = at
	parent.add_child(node)
	return node

func oval(parent: Node3D, label: String, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 1
	mesh.height = 2
	mesh.radial_segments = 24
	mesh.rings = 16
	return part(parent,label,mesh,color,at,size)

func link(parent: Node3D, label: String, a: Vector3, b: Vector3, radius_a: float, radius_b: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius_a
	mesh.bottom_radius = radius_b
	mesh.height = a.distance_to(b)
	mesh.radial_segments = 18
	var node := part(parent,label,mesh,color,(a+b)*0.5)
	var axis := (a-b).normalized()
	var tangent := Vector3.RIGHT if absf(axis.dot(Vector3.RIGHT))<0.9 else Vector3.FORWARD
	var z_axis := tangent.cross(axis).normalized()
	node.basis = Basis(axis.cross(z_axis).normalized(),axis,z_axis)
	return node

func box(parent: Node3D, label: String, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return part(parent,label,mesh,color,at)

## Elliptical rings create a continuous cloth or leather shell, with real depth.
## A per-vertex hem makes ragged cloth silhouette geometry rather than a decal.
func cloth(parent: Node3D, label: String, profile: Array, color: Color, ragged: float = 0.0, holes: Array = []) -> MeshInstance3D:
	const SEGMENTS := 32
	var descending: bool = profile[0].x>profile[-1].x
	var rings: Array = []
	for index in range(profile.size()-1):
		var first: Vector4 = profile[index]
		var last: Vector4 = profile[index+1]
		var steps := maxi(1,int(ceil(absf(first.x-last.x)/0.65))) if not holes.is_empty() else 1
		for step in steps:
			rings.append(first.lerp(last,float(step)/steps))
	rings.append(profile[-1])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(rings.size()-1):
		for column in SEGMENTS:
			var center_y: float = (rings[row].x+rings[row+1].x)*0.5
			var center_angle := (column+0.5)/SEGMENTS*TAU
			var cut := false
			for hole: Vector4 in holes:
				var u := (center_y-(hole.x+hole.y)*0.5)/((hole.y-hole.x)*0.5)
				var v := (center_angle-(hole.z+hole.w)*0.5)/((hole.w-hole.z)*0.5)
				if u*u+v*v<1.0+0.2*sin(column*3.0+row*1.7):
					cut = true
			if cut:
				continue
			var corners: Array[Vector3] = []
			for corner in [Vector2i(row,column),Vector2i(row+1,column),Vector2i(row+1,column+1),Vector2i(row,column+1)]:
				var ring: Vector4 = rings[corner.x]
				var angle := float(corner.y)/SEGMENTS*TAU
				var wave := sin(angle*7+0.4)*ragged if corner.x==rings.size()-1 else 0.0
				corners.append(Vector3(cos(angle)*ring.y,ring.x+wave,sin(angle)*ring.z+ring.w))
			for index in [0,1,2,0,2,3] if descending else [0,2,1,0,3,2]:
				var tone := 1.0
				if label in ["Ragged_cream_tee","Loose_denim"]:
					var point: Vector3 = corners[index]
					tone = 1.0
					if label=="Ragged_cream_tee":
						var stain := exp(-pow((point.y-26.0)/2.8,2))*exp(-pow((point.x+1.7)/2,2))
						tone -= 0.12 if stain>0.4 else 0.0
				surface.set_color(Color(tone,tone,tone))
				surface.add_vertex(corners[index])
	# Closed shoulders/top and hem/bottom prevent holes when viewing from above.
	for end in [0,rings.size()-1]:
		var ring: Vector4 = rings[end]
		for column in SEGMENTS:
			var a := float(column)/SEGMENTS*TAU
			var b := float(column+1)/SEGMENTS*TAU
			var center := Vector3(0,ring.x,ring.w)
			var first := Vector3(cos(a)*ring.y,ring.x,sin(a)*ring.z+ring.w)
			var second := Vector3(cos(b)*ring.y,ring.x,sin(b)*ring.z+ring.w)
			var top: bool = (end==0)==descending
			for vertex in [center,first,second] if top else [center,second,first]:
				surface.set_color(Color.WHITE)
				surface.add_vertex(vertex)
	surface.generate_normals()
	var node := part(parent,label,surface.commit(),color,Vector3.ZERO)
	var cloth_material: StandardMaterial3D = node.material_override.duplicate()
	cloth_material.vertex_color_use_as_albedo = true
	node.material_override = cloth_material
	return node

func stitch(parent: Node3D, label: String, a: Vector3, b: Vector3, color: Color, radius: float = 0.12) -> void:
	link(parent,label,a,b,radius,radius,color)

func hair_lock(parent: Node3D, label: String, base: Vector3, tip: Vector3, width: float, depth: float, color: Color) -> void:
	var length := base.distance_to(tip)
	var node := cloth(parent,label,[Vector4(0,width*0.68,depth*0.68,0),Vector4(length*0.32,width,depth,0),Vector4(length*0.72,width*0.65,depth*0.65,depth*0.2),Vector4(length,width*0.04,depth*0.04,depth*0.25)],color)
	var axis := base.direction_to(tip)
	var tangent := Vector3.RIGHT if absf(axis.dot(Vector3.RIGHT))<0.9 else Vector3.FORWARD
	var z_axis := tangent.cross(axis).normalized()
	node.basis = Basis(axis.cross(z_axis).normalized(),axis,z_axis)
	node.position = base

func sleepy_eye(parent: Node3D) -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 1
	sphere.height = 2
	sphere.radial_segments = 32
	sphere.rings = 24
	var arrays := sphere.surface_get_arrays(0)
	var colors := PackedColorArray()
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		colors.append(SKIN if vertex.y>-0.18 else Color("ece5cf"))
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var node := part(parent,"Eye_and_heavy_lid",mesh,Color.WHITE,Vector3(0,0,0.38),Vector3(1.42,1.83,0.66))
	var eye_material := StandardMaterial3D.new()
	eye_material.vertex_color_use_as_albedo = true
	eye_material.vertex_color_is_srgb = true
	eye_material.roughness = 0.8
	eye_material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	eye_material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	node.material_override = eye_material

## Reversed, expanded mesh shells provide a portable ink contour. These are
## actual geometry, so the outline survives GLB export without custom shaders.
func arcade_contours() -> void:
	var ink := StandardMaterial3D.new()
	ink.albedo_color = Color("17212b")
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var outlined := ["Rounded_face","Soft_cheeks","Large_round_nose","Bushy_beard_mass",
		"Ragged_cream_tee","Rounded_shoulder_and_sleeve","Upper_arm","Forearm","Palm",
		"Loose_denim","Bare_foot","Pack_body","Outside_pocket","Rounded_top_flap"]
	for original: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		if not String(original.name) in outlined:
			continue
		var mesh := ArrayMesh.new()
		var thickness := 0.09 if original.name=="Bare_foot" else 0.13
		var expansion := thickness/maxf(original.scale.length()/sqrt(3.0),1.0)
		for surface in original.mesh.get_surface_count():
			var arrays := original.mesh.surface_get_arrays(surface).duplicate(true)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX].duplicate()
			var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL].duplicate()
			var indices := PackedInt32Array()
			if arrays[Mesh.ARRAY_INDEX]!=null:
				indices = arrays[Mesh.ARRAY_INDEX].duplicate()
			if indices.is_empty():
				for index in vertices.size():
					indices.append(index)
			for index in vertices.size():
				vertices[index] += normals[index]*expansion
				normals[index] = -normals[index]
			for triangle in range(0,indices.size(),3):
				var swap := indices[triangle+1]
				indices[triangle+1] = indices[triangle+2]
				indices[triangle+2] = swap
			arrays[Mesh.ARRAY_VERTEX] = vertices
			arrays[Mesh.ARRAY_NORMAL] = normals
			arrays[Mesh.ARRAY_INDEX] = indices
			arrays[Mesh.ARRAY_COLOR] = null
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var contour := MeshInstance3D.new()
		contour.name = "Arcade_ink_contour"
		contour.mesh = mesh
		contour.material_override = ink
		contour.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		original.add_child(contour)

func build() -> void:
	var body := group(self,"Body")
	# A soft pear-shaped shirt; its shoulder slope and belly are sculpted rings.
	var shirt_rings := [Vector4(37,3.5,2.7,1.0),Vector4(35.9,5.5,3.4,0.8),Vector4(32,5.2,3.5,0.5),Vector4(27,5.5,3.8,0.3),Vector4(23,5.8,3.8,0.3),Vector4(21.1,5.5,3.5,0.2)]
	var skin_rings: Array = []
	for ring: Vector4 in shirt_rings:
		skin_rings.append(Vector4(ring.x+0.5,ring.y-0.38,ring.z-0.38,ring.w))
	cloth(body,"Skin_inside_clothing_tears",skin_rings,SKIN_SHADE)
	cloth(body,"Ragged_cream_tee",shirt_rings,CREAM,0.65,[Vector4(31.8,33.0,1.05,1.65),Vector4(23.1,25.4,2.0,2.4)])
	oval(body,"Neck",Vector3(0,38,0.9),Vector3(2.6,3,2.6),SKIN)
	# Raised fabric collar outlines the neck, with uneven little rolled edges.
	var collar := TorusMesh.new()
	collar.inner_radius = 2.25
	collar.outer_radius = 2.75
	collar.rings = 32
	collar.ring_segments = 10
	part(body,"Stretched_collar",collar,Color("bcb59f"),Vector3(0,37.1,1.2),Vector3(1,0.6,0.9))
	# Worn tear interiors and edge threads are raised low-profile surface details.
	stitch(body,"Chest_tear_edge",Vector3(-0.2,33,4.0),Vector3(2.3,32.9,3.5),Color("f4ecd5"),0.12)
	oval(body,"Shirt_worn_spot",Vector3(3.8,27.0,2.7),Vector3(0.9,1.4,0.15),Color("cbc1a7"))
	for fold in [[-3.9,30.2,-3.5,27.2],[3.9,30.8,3.5,28.8],[-1.5,23.1,1.2,22.7]]:
		stitch(body,"Cloth_fold",Vector3(fold[0],fold[1],3.1),Vector3(fold[2],fold[3],3.65),Color("c3bda8"),0.13)
	build_pack(body)
	build_leg(body,-1)
	build_leg(body,1)
	build_arm(body,-1)
	build_arm(body,1)
	build_head(body)
	arcade_contours()

func build_arm(parent: Node3D, side: int) -> void:
	var arm := group(parent,"Left_arm" if side<0 else "Right_arm")
	var shoulder := Vector3(side*5,34.9,0.85)
	var elbow := Vector3(side*6.3,28.0,0.9)
	var wrist := Vector3(side*6.2,21.1,2.0)
	oval(arm,"Shoulder",shoulder,Vector3(2.15,2.5,2.15),SKIN)
	link(arm,"Upper_arm",shoulder,elbow,1.8,1.45,SKIN)
	oval(arm,"Elbow",elbow,Vector3(1.47,1.5,1.45),SKIN)
	link(arm,"Forearm",elbow,wrist,1.6,1.15,SKIN)
	# A continuous domed sleeve replaces the old flat cylinder cap. The small
	# top rings grow into a rounded shoulder and taper into the ragged cuff.
	var sleeve := cloth(arm,"Rounded_shoulder_and_sleeve",[
		Vector4(3.3,0.18,0.22,0),Vector4(3.05,1.1,1.1,0),
		Vector4(2.55,1.85,1.85,0),Vector4(1.7,2.45,2.35,0),
		Vector4(0.6,2.65,2.45,0),Vector4(-0.8,2.6,2.4,0),
		Vector4(-2.3,2.4,2.25,0),Vector4(-3.4,2.25,2.15,0)],CREAM,0.22,
		[Vector4(-1.3,0.0,1.15,1.8)])
	sleeve.position = shoulder
	sleeve.rotation_degrees.z = side*9
	var hand := group(arm,"Hand",wrist)
	hand.rotation_degrees.z = side*7
	oval(hand,"Palm",Vector3(0,-1.3,0),Vector3(1.65,2.0,0.98),SKIN)
	for finger in 4:
		var x := (finger-1.5)*0.65
		oval(hand,"Finger_%d"%finger,Vector3(x,-2.8-0.15*sin(finger),0.1),Vector3(0.39,1.18 if finger in [1,2] else 0.9,0.48),SKIN)
	oval(hand,"Thumb",Vector3(-side*1.3,-1.5,0.5),Vector3(0.65,1.0,0.65),SKIN)
	for mark in 1:
		stitch(arm,"Forearm_crease",elbow.lerp(wrist,0.35+mark*0.14)+Vector3(-0.5,0,1.15),elbow.lerp(wrist,0.36+mark*0.14)+Vector3(0.4,0,1.15),SKIN_SHADE,0.055)

func build_leg(parent: Node3D, side: int) -> void:
	var leg := group(parent,"Left_leg" if side<0 else "Right_leg",Vector3(side*2.8,0,side*0.15))
	cloth(leg,"Loose_denim",[Vector4(22,2.65,2.8,0),Vector4(18.5,2.65,2.65,0.1),Vector4(13.1,2.15,2.3,0.4),Vector4(8,1.8,1.9,0.15),Vector4(3,1.75,1.8,0)],DENIM,0.15,[Vector4(11.5,14.2,0.8,2.3)])
	oval(leg,"Exposed_knee",Vector3(0.08,12.85,0.45),Vector3(1.8,2.0,1.98),SKIN)
	stitch(leg,"Knee_tear_upper_edge",Vector3(-1.4,14.1,2.5),Vector3(1.4,14.4,2.5),Color("b2bdaf"),0.17)
	for thread in 3:
		var x := -1.0+thread*0.95
		stitch(leg,"Frayed_denim_thread",Vector3(x,11.5,2.5),Vector3(x+0.13,10.9-(thread%2)*0.3,2.5),Color("b4bcaa"),0.055)
	cloth(leg,"Rolled_jeans_cuff",[Vector4(4.7,1.95,2.0,0),Vector4(3.1,2.05,2.05,0)],Color("8aabc1"))
	stitch(leg,"Side_seam",Vector3(side*2.0,18,0.3),Vector3(side*1.7,5,0.3),Color("768b90"),0.085)
	oval(leg,"Ankle",Vector3(0,2.2,0),Vector3(1.35,1.7,1.55),SKIN)
	oval(leg,"Bare_foot",Vector3(0,1.05,1.7),Vector3(2.2,1.05,3.3),SKIN)
	oval(leg,"Heel",Vector3(0,1.0,-0.4),Vector3(1.5,1,1.6),SKIN_SHADE)
	for toe in 5:
		var x := (toe-2)*0.72
		var big := 1.0-float(toe if side>0 else 4-toe)*0.12
		oval(leg,"Toe_%d"%toe,Vector3(x,0.75,3.95-big*0.12),Vector3(0.52,0.6,0.75+big*0.3),SKIN)

func build_pack(parent: Node3D) -> void:
	var pack := group(parent,"Worn_olive_backpack",Vector3(0,29,-4.6))
	oval(pack,"Pack_body",Vector3(0,0,-1),Vector3(5.7,8.4,3.8),OLIVE)
	oval(pack,"Pack_side_gusset",Vector3(0,-0.1,-2.6),Vector3(5.2,7.3,2.9),Color("555d49"))
	oval(pack,"Rounded_top_flap",Vector3(0,5.0,-3.2),Vector3(5.7,3.4,2.0),Color("778064"))
	oval(pack,"Outside_pocket",Vector3(0,-2.8,-4.7),Vector3(3.85,3.4,1.6),Color("6e745a"))
	box(pack,"Pocket_patch",Vector3(0.4,-2.3,-6.18),Vector3(2.6,2.3,0.14),Color("a69c7b"))
	for mark in 4:
		var x := -0.8+mark*0.72
		stitch(pack,"Patch_stitch",Vector3(x,-3.6,-6.28),Vector3(x,-3.25,-6.28),Color("5b604b"),0.07)
	for side in [-1,1]:
		box(pack,"Leather_tab",Vector3(side*3,1.7,-5),Vector3(1.05,3.2,0.3),Color("4d5140"))
		box(pack,"Flap_buckle",Vector3(side*3,0.6,-5.23),Vector3(1.4,1.2,0.3),Color("a2926b"))
		# Front straps follow shoulder, chest and waist in three volumetric pieces.
		var x: float = side*3.8
		link(parent,"Canvas_rear_shoulder_strap",Vector3(x,35.5,-3.7),Vector3(x,37.3,0),0.5,0.5,Color("77816a"))
		link(parent,"Canvas_front_shoulder_strap",Vector3(x,37.3,0),Vector3(x,35.8,2.8),0.5,0.5,Color("77816a"))
		link(parent,"Canvas_chest_strap",Vector3(x,35.8,2.8),Vector3(side*4.5,25.4,3.1),0.48,0.48,Color("717b61"))
		box(parent,"Chest_strap_buckle",Vector3(side*4.3,28.9,3.6),Vector3(1.2,1.5,0.35),Color("a69e7b"))
		link(parent,"Canvas_lower_strap",Vector3(side*4.5,25.4,3.1),Vector3(side*4.1,23.5,-3.5),0.42,0.42,Color("5b654e"))

func build_head(parent: Node3D) -> void:
	head = group(parent,"Scruffy_Charm_head",Vector3(0,44.0,2.0))
	head.rotation_degrees.z = -4
	oval(head,"Rounded_face",Vector3.ZERO,Vector3(6.0,7.4,5.15),SKIN)
	oval(head,"Soft_cheeks",Vector3(0,-1.4,1.3),Vector3(5.8,4.4,4.4),SKIN)
	oval(head,"Muzzle",Vector3(0,-2.0,4.6),Vector3(3.7,2.4,1.25),SKIN)
	for side in [-1,1]:
		oval(head,"Ear",Vector3(side*5.7,-0.3,0),Vector3(1.55,2.1,1.05),SKIN)
		oval(head,"Ear_concha",Vector3(side*6.13,-0.25,0.65),Vector3(0.72,1.17,0.42),SKIN_SHADE)
		oval(head,"Ear_inner_fold",Vector3(side*6.22,-0.5,0.9),Vector3(0.35,0.55,0.18),SKIN)
		var eye := group(head,"Sleepy_eye_left" if side<0 else "Sleepy_eye_right",Vector3(side*2.5,1.35,4.35))
		eye.rotation_degrees.y = side*17
		oval(eye,"Eye_socket",Vector3(0,-0.2,0),Vector3(1.63,2.1,0.75),SKIN_SHADE)
		sleepy_eye(eye)
		oval(eye,"Dark_iris",Vector3(0.20,-0.95,0.9),Vector3(0.62,0.63,0.17),Color("45493c"))
		oval(eye,"Pupil",Vector3(0.25,-0.95,1.04),Vector3(0.32,0.46,0.1),Color("171c19"))
		oval(eye,"Eye_glint",Vector3(0.04,-0.7,1.14),Vector3(0.12,0.14,0.04),Color("f7ecd5"))
		stitch(eye,"Lid_rim",Vector3(-1.25,-0.28,0.72),Vector3(1.3,-0.37,0.72),Color("8a6d58"),0.105)
		stitch(eye,"Under_eye_crease",Vector3(-0.9,-1.67,0.45),Vector3(0.7,-1.8,0.4),Color("b08b70"),0.09)
		var brow := oval(eye,"Thick_expressive_brow",Vector3(-side*0.08,2.68,0.15),Vector3(1.7,0.5,0.5),HAIR)
		brow.rotation_degrees.z = side*10
	oval(head,"Nose_bridge",Vector3(0,0.0,5.0),Vector3(1.2,1.65,1.2),SKIN)
	oval(head,"Large_round_nose",Vector3(0,-0.75,6.1),Vector3(2.0,1.35,1.8),Color("e9c4a1"))
	for side in [-1,1]:
		oval(head,"Nostril",Vector3(side*1.12,-1.55,6.52),Vector3(0.43,0.24,0.23),Color("9e7d63"))
	# Black sculpted beard forms one broad mass with smaller irregular edge locks.
	oval(head,"Bushy_beard_mass",Vector3(0,-4.3,2.3),Vector3(5.4,4.15,3.7),HAIR)
	for lock in [[-4.6,-3.4,3.1,1.7,2.7,1.6],[-3.3,-5.8,3.3,1.8,2.5,1.7],[-1.5,-6.8,3.8,1.8,2.0,1.5],[0.4,-7.0,3.9,1.8,2.1,1.5],[2.5,-6.0,3.7,1.8,2.5,1.7],[4.4,-3.9,3.3,1.6,2.8,1.5]]:
		hair_lock(head,"Tapered_beard_lock",Vector3(lock[0]*0.8,-2.7,lock[2]-0.4),Vector3(lock[0]*1.05,lock[1]-1.2,lock[2]+0.3),lock[3],lock[5],HAIR_LIGHT)
	oval(head,"Mouth_smile_shadow",Vector3(0,-3.22,5.8),Vector3(2.4,0.67,0.3),Color("151d18"))
	oval(head,"Lower_lip",Vector3(0.2,-3.65,5.9),Vector3(1.35,0.22,0.15),SKIN_SHADE)
	for side in [-1,1]:
		var mustache := oval(head,"Swept_mustache",Vector3(side*1.55,-2.35,5.65),Vector3(1.9,0.78,0.77),HAIR)
		mustache.rotation_degrees.z = side*-15
	# Tufts wrap around a true three-dimensional hair cap, not a flat silhouette.
	oval(head,"Black_hair_cap",Vector3(0,3.9,-1),Vector3(6.15,4.4,4.7),HAIR)
	for side in [-1,1]:
		oval(head,"Sideburn",Vector3(side*5.3,-0.55,0.7),Vector3(0.9,3.1,1.1),HAIR)
	for index in 11:
		var angle := float(index)/11*TAU
		var base := Vector3(cos(angle)*4.5,4.6,sin(angle)*3.4-0.8)
		var tip := Vector3(cos(angle)*7,6.7+sin(index*2.1)*0.7,sin(angle)*5.0-0.5)
		hair_lock(head,"Shaggy_hair_lock_%02d"%index,base,tip,1.65,1.25,HAIR_LIGHT if index%3==0 else HAIR)
	# Swept fringe and a broken-up cowlick give the approved friendly silhouette.
	for tuft in [[-3.5,5.8,3.0,-45],[-1.5,7.1,2.3,-27],[1.0,7.8,0.8,25],[3.2,6.8,1.6,43]]:
		hair_lock(head,"Loose_forelock",Vector3(tuft[0]*0.6,5.3,tuft[2]-0.7),Vector3(tuft[0]+1.3,tuft[1]+1.3,tuft[2]),1.5,1.1,HAIR)
