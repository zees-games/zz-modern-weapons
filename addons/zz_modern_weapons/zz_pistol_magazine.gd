extends RefCounted

## A sidearm's magazine for a TABLE row with a `magazine` map: the sidearm models have no magazine the measured cut can
## find (it took a slab of the grip), so the row names the model's own (`surface`, a material) or gives the grip's
## numbers (`foot`, `size`, `rake`) and it is built here from primitives, in code as fc-weapons builds its reload parts
## (aw_reload_parts.gd). `plate` (m above the foot) takes the model's own floorplate with it instead of building one.
## Preloaded by path (no class_name): a new global name would need a re-import in every consumer.


## Cuts or builds [param spec]'s magazine for [param inst] and returns it in the mesh's own frame, taking its parts off
## [param inst]; null when the model has not what the row names. [param to_model] carries mesh to model frame.
static func split(inst: MeshInstance3D, to_model: Transform3D, spec: Dictionary) -> ArrayMesh:
	var body := ArrayMesh.new()
	var clip := ArrayMesh.new()
	var named := String(spec.get("surface", ""))
	var plate := float(spec.get("plate", 0.0))
	var foot: Vector3 = spec.get("foot", Vector3.ZERO)
	for s in inst.mesh.get_surface_count():
		var arrays := inst.mesh.surface_get_arrays(s)
		var mat := inst.mesh.surface_get_material(s)
		var flags := ZzMagazineCut._kept_flags(inst.mesh.surface_get_format(s))
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var taken := PackedInt32Array()
		var rest := idx
		if named != "":
			if mat != null and mat.resource_name == named:
				taken = idx
				rest = PackedInt32Array()
		elif plate > 0.0:
			var boxes := ZzMagazineCut._part_boxes(arrays[Mesh.ARRAY_VERTEX], idx, to_model)
			rest = PackedInt32Array()
			for t in boxes.size():
				(taken if boxes[t].end.y < foot.y + plate else rest).append_array(idx.slice(t * 3, t * 3 + 3))
		for cut: Array in [[body, rest], [clip, taken]]:
			if (cut[1] as PackedInt32Array).is_empty():
				continue
			var into := cut[0] as ArrayMesh
			arrays[Mesh.ARRAY_INDEX] = cut[1]
			into.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
			into.surface_set_material(into.get_surface_count() - 1, mat)
	if body.get_surface_count() == 0 or (named != "" and clip.get_surface_count() == 0):
		return null
	if named == "":
		_build(clip, to_model.affine_inverse(), spec)
	inst.mesh = body
	return clip


## Adds the built magazine to [param into]: a raked steel box with feed lips, witness holes, a floorplate (unless the
## model's own came with it) and the top round. Laid out standing on its foot, +Y up, then raked back by `rake` degrees.
static func _build(into: ArrayMesh, to_mesh: Transform3D, spec: Dictionary) -> void:
	var size: Vector3 = spec["size"]
	var w := size.x
	var d := size.z
	var plate := float(spec.get("plate", 0.0))
	var base := plate if plate > 0.0 else 0.007
	var tall := size.y - base
	var lean := Basis(Vector3.RIGHT, -deg_to_rad(float(spec.get("rake", 0.0))))
	var at := to_mesh * Transform3D(lean, spec["foot"] as Vector3)
	var steel := _metal("magazine_steel", Color(0.085, 0.088, 0.095), 0.85, 0.38)
	var dark := _metal("magazine_dark", Color(0.02, 0.02, 0.022), 0.5, 0.6)
	var brass := _metal("magazine_brass", Color(0.78, 0.6, 0.28), 1.0, 0.32)
	var copper := _metal("magazine_copper", Color(0.66, 0.38, 0.24), 1.0, 0.35)
	var shell: Array = [_box(Vector3(w, tall, d), Vector3(0.0, base + tall * 0.5, 0.0))]
	for x: float in [-0.36, 0.36]:
		shell.append(_box(Vector3(w * 0.22, 0.006, d * 0.7), Vector3(x * w, size.y + 0.003, d * 0.1)))
	_surface(into, at, shell, steel)
	var holes: Array = []
	for i in 4:
		holes.append(_box(Vector3(w + 0.0004, 0.004, 0.004), Vector3(0.0, base + tall * (0.2 + 0.18 * i), d * 0.22)))
	if plate <= 0.0:
		holes.append(_box(Vector3(w + 0.003, base, d + 0.004), Vector3(0.0, base * 0.5, 0.0)))
	_surface(into, at, holes, dark)
	var r := w * 0.25
	var case := d * 0.62
	_surface(into, at, [_round(r, r, case, Vector3(0.0, size.y + r * 0.6, d * 0.14))], brass)
	_surface(into, at, [_round(r * 0.45, r * 0.95, d * 0.24, Vector3(0.0, size.y + r * 0.6, d * 0.14 - (case + d * 0.24) * 0.5))], copper)


static func _box(size: Vector3, at: Vector3) -> Array:
	var mesh := BoxMesh.new()
	mesh.size = size
	return [mesh, Transform3D(Basis.IDENTITY, at)]


## A cylinder lying along the bore, its `top` radius toward the muzzle (-Z).
static func _round(top: float, bottom: float, long: float, at: Vector3) -> Array:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = long
	mesh.radial_segments = 12
	mesh.rings = 0
	return [mesh, Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), at)]


static func _surface(into: ArrayMesh, at: Transform3D, parts: Array, material: Material) -> void:
	var st := SurfaceTool.new()
	for part: Array in parts:
		st.append_from(part[0] as Mesh, 0, at * (part[1] as Transform3D))
	st.commit(into)
	into.surface_set_material(into.get_surface_count() - 1, material)


static func _metal(named: String, albedo: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = named
	m.albedo_color = albedo
	m.metallic = metallic
	m.roughness = roughness
	return m
