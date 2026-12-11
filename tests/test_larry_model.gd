extends RefCounted
## Geometry, skin weights, animation framing and live 3D compositing contract.

static func run(check: Callable, tree: SceneTree) -> void:
	var model: Node3D = load("res://scenes/larry_scruffy_charm.tscn").instantiate()
	tree.root.add_child(model)
	check.call(model.skeleton!=null and model.skeleton.get_bone_count()==19,"Scruffy Charm has its own articulated 3D skeleton")
	var bounds := AABB()
	var first := true
	var triangles := 0
	var meshes := model.find_children("*","MeshInstance3D",true,false)
	check.call(not meshes.is_empty(),"Scruffy Charm is an actual volumetric mesh character")
	for instance: MeshInstance3D in meshes:
		var mesh := instance.mesh
		var local_bounds: AABB = instance.global_transform*mesh.get_aabb()
		bounds = local_bounds if first else bounds.merge(local_bounds)
		first = false
		var valid := local_bounds.position.is_finite() and local_bounds.size.is_finite() and local_bounds.size.length()>0
		check.call(valid,"3D part has finite non-empty geometry: "+str(instance.name))
		check.call(instance.material_override!=null and is_equal_approx(instance.material_override.albedo_color.a,1.0),"3D part has an opaque surface: "+str(instance.name))
		for surface in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var normalized := weights.size()==vertices.size()*4 and bones.size()==weights.size()
			for vertex in vertices.size():
				var total := 0.0
				for influence in 4:
					total += weights[vertex*4+influence]
				normalized = normalized and absf(total-1)<0.0001
			check.call(normalized,"Skin weights remain normalized: "+str(instance.name))
			var finite := true
			for vertex in vertices:
				finite = finite and vertex.is_finite()
			check.call(finite,"All mesh vertices are finite: "+str(instance.name))
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
			triangles += int(indices.size()/3) if not indices.is_empty() else int(vertices.size()/3)
	check.call(bounds.position.y>=-0.2,"Bare feet rest on the pavement rather than below it")
	check.call(bounds.end.y<60 and bounds.end.y>45,"Complete static model fits the gameplay 3D framing")
	check.call(bounds.size.z>10,"The character has real front/back depth")
	check.call(bounds.size.x<24,"Character silhouette fits the side-on gameplay framing")
	check.call(triangles>0 and triangles<300000,"Static model geometry stays within a bounded triangle budget")
	var bridge = load("res://characters/larry_model_view.gd").new()
	tree.root.add_child(bridge)
	check.call(bridge.viewport.transparent_bg and bridge.viewport.own_world_3d,"Live 3D view composites transparently into the 2D scene")
	var camera: Camera3D = bridge.viewport.get_camera_3d()
	check.call(camera.position.y+camera.size*0.5>bounds.end.y+16,"3D framing includes the full translated jump arc")
	check.call(bridge.viewport.size.x==int(camera.size),"Animation headroom preserves one rendered pixel per world unit")
	var before: Basis = bridge.model.basis
	bridge.set_facing(-1)
	check.call(not bridge.model.basis.is_equal_approx(before),"Changing facing turns the 3D geometry")
	check.call(not bridge.get_node("Live3DCharacter").flip_h,"Facing does not mirror a prerendered bitmap")
	check.call(bridge.get_node("Live3DCharacter").texture is ViewportTexture,"Gameplay displays a live render of the real model")
	print("LARRY MODEL: ",meshes.size()," mesh parts / ",triangles," triangles / bounds ",bounds)
	model.queue_free()
	bridge.queue_free()
	await tree.process_frame
