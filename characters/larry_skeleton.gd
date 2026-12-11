extends RefCounted
## Builds the new character's own skeleton and skins the approved geometry.

const PARENTS := {"root":"","hips":"root","spine":"hips","head":"spine","pack":"spine",
	"left_eye":"head","right_eye":"head",
	"left_arm":"spine","left_forearm":"left_arm","left_hand":"left_forearm",
	"right_arm":"spine","right_forearm":"right_arm","right_hand":"right_forearm",
	"left_thigh":"hips","left_shin":"left_thigh","left_foot":"left_shin",
	"right_thigh":"hips","right_shin":"right_thigh","right_foot":"right_shin"}
static var cached_parts: Array = []

static func rest_pose() -> Dictionary:
	var bones := {"root":Transform3D.IDENTITY,"hips":Transform3D(Basis.IDENTITY,Vector3(0,22,0)),
		"spine":Transform3D(Basis.IDENTITY,Vector3(0,33,0)),
		"head":Transform3D(Basis.IDENTITY,Vector3(0,44,2)),
		"pack":Transform3D(Basis.IDENTITY,Vector3(0,29,-4.6))}
	for side: String in ["left","right"]:
		var sign_side := -1.0 if side=="left" else 1.0
		bones[side+"_arm"] = Transform3D(Basis.IDENTITY,Vector3(sign_side*5,34.9,0.85))
		bones[side+"_forearm"] = Transform3D(Basis.IDENTITY,Vector3(sign_side*6.3,28,0.9))
		bones[side+"_hand"] = Transform3D(Basis.IDENTITY,Vector3(sign_side*6.2,21.1,2))
		bones[side+"_thigh"] = Transform3D(Basis.IDENTITY,Vector3(sign_side*2.8,22,sign_side*0.15))
		bones[side+"_shin"] = Transform3D(Basis.IDENTITY,Vector3(sign_side*2.8,12.9,sign_side*0.15+0.4))
		bones[side+"_foot"] = Transform3D(Basis.IDENTITY,Vector3(sign_side*2.8,2.2,sign_side*0.15))
		var eye_offset := Vector3(sign_side*2.5,1.35,4.35).rotated(Vector3.BACK,deg_to_rad(-4))
		bones[side+"_eye"] = Transform3D(Basis.IDENTITY,Vector3(0,44,2)+eye_offset)
	return bones

static func blend_weights(a: String, b: String, weight_b: float) -> Dictionary:
	return {a:1.0-weight_b,b:weight_b}

static func weights(context: String, label: String, point: Vector3) -> Dictionary:
	if context.contains("Scruffy_Charm_head"):
		if context.contains("Sleepy_eye") and not label in ["Thick_expressive_brow","Under_eye_crease"]:
			return {"left_eye" if context.contains("Sleepy_eye_left") else "right_eye":1.0}
		return {"head":1.0}
	if context.contains("_leg"):
		var side := "left" if context.contains("Left_leg") else "right"
		if point.y<5.0:
			return blend_weights(side+"_foot",side+"_shin",smoothstep(2.4,5.0,point.y))
		return blend_weights(side+"_shin",side+"_thigh",smoothstep(11.2,14.6,point.y))
	if context.contains("_arm"):
		var side := "left" if context.contains("Left_arm") else "right"
		if context.contains("/Hand/"):
			return {side+"_hand":1.0}
		return blend_weights(side+"_forearm",side+"_arm",smoothstep(26.5,29.5,point.y))
	if context.contains("Worn_olive_backpack"):
		return {"pack":1.0}
	return blend_weights("hips","spine",smoothstep(22,32,point.y))

static func install(model: Node3D) -> Skeleton3D:
	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	model.add_child(skeleton)
	var rest := rest_pose()
	var indices := {}
	for name: String in PARENTS:
		var index := skeleton.add_bone(name)
		indices[name] = index
		var parent: String = PARENTS[name]
		if not parent.is_empty():
			skeleton.set_bone_parent(index,indices[parent])
		var local: Transform3D = rest[name] if parent.is_empty() else rest[parent].affine_inverse()*rest[name]
		skeleton.set_bone_rest(index,local)
	skeleton.reset_bone_poses()
	var skin := skeleton.create_skin_from_rest_transforms()
	if cached_parts.is_empty():
		var inverse := model.global_transform.affine_inverse()
		for original: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			var context := str(original.get_path())+"/"
			var label := str(original.name)
			if label=="Arcade_ink_contour":
				label = str(original.get_parent().name)
			var transform := inverse*original.global_transform
			var normal_basis := transform.basis.inverse().transposed()
			var mesh := ArrayMesh.new()
			for surface in original.mesh.get_surface_count():
				var arrays := original.mesh.surface_get_arrays(surface).duplicate(true)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX].duplicate()
				var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL].duplicate()
				var bone_ids := PackedInt32Array()
				var bone_weights := PackedFloat32Array()
				for vertex in vertices.size():
					vertices[vertex] = transform*vertices[vertex]
					normals[vertex] = (normal_basis*normals[vertex]).normalized()
					var binding := weights(context,label,vertices[vertex])
					var names: Array = binding.keys()
					for slot in 4:
						bone_ids.append(indices[names[slot]] if slot<names.size() else 0)
						bone_weights.append(binding[names[slot]] if slot<names.size() else 0.0)
				arrays[Mesh.ARRAY_VERTEX] = vertices
				arrays[Mesh.ARRAY_NORMAL] = normals
				arrays[Mesh.ARRAY_TANGENT] = null
				arrays[Mesh.ARRAY_BONES] = bone_ids
				arrays[Mesh.ARRAY_WEIGHTS] = bone_weights
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
			cached_parts.append({"mesh":mesh,"material":original.material_override,"label":label,
				"shadow":original.cast_shadow})
	for data: Dictionary in cached_parts:
		var instance := MeshInstance3D.new()
		instance.name = data.label
		instance.mesh = data.mesh
		instance.material_override = data.material
		instance.cast_shadow = data.shadow
		instance.skeleton = NodePath("..")
		instance.skin = skin
		# Rest AABBs do not contain bent or airborne limbs. Keep animated parts
		# visible throughout the small orthographic character stage.
		instance.custom_aabb = AABB(Vector3(-18,-2,-26),Vector3(36,64,52))
		skeleton.add_child(instance)
	var source := model.get_node_or_null("Body")
	if source!=null:
		source.free()
	return skeleton

static func apply(skeleton: Skeleton3D, bones: Dictionary) -> void:
	for name: String in PARENTS:
		var parent: String = PARENTS[name]
		var local: Transform3D = bones[name] if parent.is_empty() else bones[parent].affine_inverse()*bones[name]
		skeleton.set_bone_pose(skeleton.find_bone(name),local)
