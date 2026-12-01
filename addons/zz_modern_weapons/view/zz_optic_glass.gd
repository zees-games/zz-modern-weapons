class_name ZzOpticGlass
extends RefCounted

## See-through glass for a model's built-in optic, and a reticle dot on its sight line. A downloaded model paints its
## lenses into the optic's texture, so aimed down sights the eye looks into an opaque disc (judged zz_m4: a solid
## dark-brown plate at the aim point). Generic, measured from the mesh: in every surface whose material or surface name
## names an optic ([constant WORDS]), the faces that look along the bore (their normal within [constant FACING] of Z)
## and sit within [constant LENS_RADIUS] of the sight line move to a tinted transparent surface. A dot then marks the
## sight line at the front glass. Presentation only; a model with no such faces is left as it was.

const WORDS: Array[String] = ["scope", "lens", "glass", "optic", "sight"]
## |normal.z| at or above this is a face looking along the bore.
const FACING := 0.7
## Metres from the sight line that count as glass: a rifle optic's clear aperture, not its tube or hood.
const LENS_RADIUS := 0.018
## Next to clear, unlit-dim: a tinted reflective lens read as a milky disc with concentric rings, the scene barely
## seen through it (judged zz_m4 twice, at alpha 0.08 and 0.05). The stacked lens faces each add their tint.
const GLASS_TINT := Color(0.30, 0.42, 0.40, 0.015)
const GLASS_SPECULAR := 0.0
const DOT_SIZE := 0.005
const DOT_COLOR := Color(1.0, 0.12, 0.08)
## The dot sits this far behind the front glass, toward the eye, so the glass never hides it.
const DOT_INSET := 0.002


## Splits [param model]'s optic glass off and adds the reticle; returns the reticle node, or null when nothing on the
## sight line ([param sight], the model-frame point the aim goes through) looks like glass.
static func dress(model: Node3D, sight: Vector3) -> Node3D:
	if model == null or not sight.is_finite():
		return null
	var front := INF
	var glass_mat := _glass_material()
	for inst in _meshes(model):
		var to_model := _to_model(inst, model)
		var z := _split(inst, to_model, sight, glass_mat)
		front = minf(front, z)
	if front == INF:
		return null
	var dot := MeshInstance3D.new()
	dot.name = "Reticle"
	var quad := QuadMesh.new()
	quad.size = Vector2(DOT_SIZE, DOT_SIZE)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.albedo_color = DOT_COLOR
	mat.albedo_texture = _dot_texture()
	quad.material = mat
	dot.mesh = quad
	dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dot.position = Vector3(sight.x, sight.y, front + DOT_INSET)
	model.add_child(dot)
	return dot


## Moves the glass faces of [param inst]'s optic surfaces into their own surface; returns the most forward (lowest)
## model-frame z of the glass, or INF when there was none.
static func _split(inst: MeshInstance3D, to_model: Transform3D, sight: Vector3, glass_mat: Material) -> float:
	var src := inst.mesh as ArrayMesh
	if src == null or src.get_blend_shape_count() > 0:
		return INF
	var front := INF
	var out := ArrayMesh.new()
	var glass: Array = []
	for s in src.get_surface_count():
		var arrays := src.surface_get_arrays(s)
		var mat := src.surface_get_material(s)
		var keep := arrays
		if src.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES and _is_optic(src, s, mat):
			var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
			var idx: Variant = arrays[Mesh.ARRAY_INDEX]
			if verts is PackedVector3Array and idx is PackedInt32Array:
				var taken := PackedInt32Array()
				var rest := PackedInt32Array()
				var ids: PackedInt32Array = idx
				var vs: PackedVector3Array = verts
				for i in range(0, ids.size() - 2, 3):
					var a: Vector3 = to_model * vs[ids[i]]
					var b: Vector3 = to_model * vs[ids[i + 1]]
					var c: Vector3 = to_model * vs[ids[i + 2]]
					var n := (b - a).cross(c - a)
					var mid := (a + b + c) / 3.0
					var on_line := Vector2(mid.x - sight.x, mid.y - sight.y).length() < LENS_RADIUS
					var tri := PackedInt32Array([ids[i], ids[i + 1], ids[i + 2]])
					if on_line and n.length() > 0.0 and absf(n.normalized().z) >= FACING:
						taken.append_array(tri)
						front = minf(front, mid.z)
					else:
						rest.append_array(tri)
				if not taken.is_empty():
					var cut := arrays.duplicate()
					cut[Mesh.ARRAY_INDEX] = taken
					glass.append(cut)
					keep = arrays.duplicate()
					keep[Mesh.ARRAY_INDEX] = rest if not rest.is_empty() else PackedInt32Array()
		var keep_idx: Variant = keep[Mesh.ARRAY_INDEX]
		if keep_idx is PackedInt32Array and (keep_idx as PackedInt32Array).is_empty():
			continue
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), keep)
		out.surface_set_material(out.get_surface_count() - 1, mat)
	if glass.is_empty():
		return INF
	for cut: Array in glass:
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, cut)
		out.surface_set_name(out.get_surface_count() - 1, "glass")
		out.surface_set_material(out.get_surface_count() - 1, glass_mat)
	inst.mesh = out
	return front


static func _is_optic(mesh: ArrayMesh, s: int, mat: Material) -> bool:
	var names := mesh.surface_get_name(s).to_lower() + " " + (mat.resource_name.to_lower() if mat != null else "")
	for w in WORDS:
		if names.contains(w):
			return true
	return false


static func _glass_material() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.resource_name = "glass"
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = GLASS_TINT
	mat.metallic = 0.0
	mat.roughness = 1.0
	mat.metallic_specular = GLASS_SPECULAR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat


## A round dot: a small alpha disc, so the quad does not read as a square pixel up close.
static func _dot_texture() -> ImageTexture:
	var size := 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := (size - 1) * 0.5
	for y in size:
		for x in size:
			var r := Vector2(x - c, y - c).length() / c
			img.set_pixel(x, y, Color(1, 1, 1, 1.0 if r <= 0.8 else 0.0))
	return ImageTexture.create_from_image(img)


static func _meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out


## [param inst]'s mesh frame to [param model]'s frame, through the glb's own transforms.
static func _to_model(inst: Node3D, model: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var n: Node = inst
	while n != null and n != model:
		if n is Node3D:
			t = (n as Node3D).transform * t
		n = n.get_parent()
	return t
