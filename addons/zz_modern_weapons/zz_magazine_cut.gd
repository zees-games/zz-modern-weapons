class_name ZzMagazineCut
extends RefCounted

## The detachable magazine cut out of a weapon model: [method split_magazine] for the view model's reload, and
## [method loose_magazine] for a magazine dropped, carried or inserted on its own. Split from [ZzWeaponArt], which
## measures where the magazine is ([method ZzWeaponArt.magazine_of], the `magazine` socket).

## The magazines a TABLE row names by surface or builds.
const PistolMagazine := preload("zz_pistol_magazine.gd")


## Cuts the detachable magazine out of the model's first mesh into its own `Magazine` node (a sibling of the mesh, the same transform), so a reload can pull the real magazine out instead of leaving it seated under a substitute.
## The connected parts whose middle lies in the measured magazine box ([method ZzWeaponArt.magazine_of]) go, or, when the magazine is not a part of its own, the triangles whose centre does; surface by surface (a glb with a material per part cuts like a one-surface one).
## Null for a gun with no magazine, a mesh with an unindexed surface, a box that holds nothing, or a cut that is no magazine's shape ([method plausible]).
static func split_magazine(model: Node3D, id: StringName) -> MeshInstance3D:
	var mag := ZzWeaponArt.magazine_of(id)
	if model == null or mag.is_empty():
		return null
	var inst := ZzWeaponArt.first_mesh(model)
	if inst == null or inst.mesh == null or inst.mesh.get_surface_count() == 0:
		return null
	# Model-frame numbers (sockets) against mesh-frame vertices: carry each vertex through the glb's own transforms.
	var to_model := ZzWeaponArt.to_model(inst, model)
	var spec: Dictionary = ZzWeaponArt.TABLE[id].get("magazine", {})
	if not spec.is_empty() and not spec.has("box"):
		return _magazine_node(inst, PistolMagazine.split(inst, to_model, spec))
	var size: Vector3 = mag["size"]
	var foot: Vector3 = ZzWeaponArt.socket_points(id).get("magazine", Vector3.ZERO)
	var surfaces: Array[Array] = []
	for s in inst.mesh.get_surface_count():
		var arrays := inst.mesh.surface_get_arrays(s)
		if not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arrays[Mesh.ARRAY_INDEX] is PackedInt32Array):
			return null
		surfaces.append(arrays)
	var picks: Array[PackedByteArray] = []
	var any := false
	# A row's `box` names the magazine outright, for the models where the measured one took a crumb, a slab or nothing.
	if spec.has("box"):
		var box: AABB = spec["box"]
		for arrays in surfaces:
			var pick := _boxed_parts(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX], to_model, box)
			any = any or pick.has(1)
			picks.append(pick)
		if not any:
			return null
	else:
		# Whole parts first: a triangle-by-triangle cut leaves the magazine's edge triangles with the gun and takes the gun's
		# long ones that only end in the box, a spiky shard in the hand and on the floor (judged zz_m4 r16).
		for arrays in surfaces:
			var pick := _magazine_parts(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX], to_model, foot, size)
			any = any or pick.has(1)
			picks.append(pick)
		if not any:
			picks.clear()
			for arrays in surfaces:
				picks.append(_magazine_triangles(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX], to_model, foot, size))
	# A cut that took the stock or receiver with it is no magazine: the gun keeps it whole and a box stands in.
	if not plausible(id, _picked_box(surfaces, picks, to_model).size):
		return null
	var body := ArrayMesh.new()
	var clip := ArrayMesh.new()
	for s in surfaces.size():
		var arrays: Array = surfaces[s]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var taken := PackedInt32Array()
		var rest := PackedInt32Array()
		for t in idx.size() / 3:
			(taken if picks[s][t] == 1 else rest).append_array(idx.slice(t * 3, t * 3 + 3))
		var mat := inst.mesh.surface_get_material(s)
		var flags := _kept_flags(inst.mesh.surface_get_format(s))
		for cut: Array in [[body, rest], [clip, taken]]:
			if (cut[1] as PackedInt32Array).is_empty():
				continue
			var into := cut[0] as ArrayMesh
			var count := into.get_surface_count()
			arrays[Mesh.ARRAY_INDEX] = cut[1]
			into.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
			if into.get_surface_count() == count:
				return null
			into.surface_set_material(count, mat)
	if body.get_surface_count() == 0 or clip.get_surface_count() == 0:
		return null
	inst.mesh = body
	return _magazine_node(inst, clip)


## [param clip] as the `Magazine` node beside [param inst]; null for no mesh.
static func _magazine_node(inst: MeshInstance3D, clip: ArrayMesh) -> MeshInstance3D:
	if clip == null:
		return null
	var node := MeshInstance3D.new()
	node.name = "Magazine"
	node.mesh = clip
	node.transform = inst.transform
	inst.get_parent().add_child(node)
	return node


## The model-frame box of the picked triangles' vertices (the cut keeps the whole gun's vertex arrays, so its mesh's own
## AABB is the gun's).
static func _picked_box(surfaces: Array[Array], picks: Array[PackedByteArray], to_model: Transform3D) -> AABB:
	var box := AABB()
	var seen := false
	for s in surfaces.size():
		var verts: PackedVector3Array = surfaces[s][Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = surfaces[s][Mesh.ARRAY_INDEX]
		for t in picks[s].size():
			if picks[s][t] != 1:
				continue
			for k in 3:
				var p := to_model * verts[idx[t * 3 + k]]
				box = box.expand(p) if seen else AABB(p, Vector3.ZERO)
				seen = true
	return box


## The parts of a surface's format that [method ArrayMesh.add_surface_from_arrays] needs told again: the custom channels'
## layouts (zz_bren carries one; without its layout the surface is refused) and eight-bone skinning.
static func _kept_flags(format: int) -> int:
	var keep := Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
	for i in 4:
		keep |= Mesh.ARRAY_FORMAT_CUSTOM_MASK << (Mesh.ARRAY_FORMAT_CUSTOM_BASE + i * Mesh.ARRAY_FORMAT_CUSTOM_BITS)
	return format & keep


static func _in_magazine(p: Vector3, foot: Vector3, size: Vector3) -> bool:
	return p.y < foot.y + size.y * 0.9 and absf(p.z - foot.z) < size.z * 1.2 and absf(p.x - foot.x) < size.x * 1.5


## 1 per triangle whose centre is in the magazine box.
static func _magazine_triangles(verts: PackedVector3Array, idx: PackedInt32Array, to_model: Transform3D, foot: Vector3,
		size: Vector3) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(idx.size() / 3)
	for t in out.size():
		var mid := to_model * ((verts[idx[t * 3]] + verts[idx[t * 3 + 1]] + verts[idx[t * 3 + 2]]) / 3.0)
		out[t] = 1 if _in_magazine(mid, foot, size) else 0
	return out


## The model-frame box of each triangle's connected part (vertices welded by position, so a UV seam does not split it).
static func _part_boxes(verts: PackedVector3Array, idx: PackedInt32Array, to_model: Transform3D) -> Array[AABB]:
	var root := PackedInt32Array()
	root.resize(verts.size())
	for i in verts.size():
		root[i] = i
	var welded := {}
	var links := PackedInt32Array()
	for i in verts.size():
		var key := (verts[i] * 20000.0).round()
		if welded.has(key):
			links.append_array(PackedInt32Array([i, welded[key]]))
		else:
			welded[key] = i
	for t in range(0, idx.size() - 2, 3):
		links.append_array(PackedInt32Array([idx[t], idx[t + 1], idx[t], idx[t + 2]]))
	for l in range(0, links.size(), 2):
		var a := links[l]
		while root[a] != a:
			root[a] = root[root[a]]
			a = root[a]
		var b := links[l + 1]
		while root[b] != b:
			root[b] = root[root[b]]
			b = root[b]
		if a != b:
			root[maxi(a, b)] = mini(a, b)
	var boxes := {}
	for i in verts.size():
		var r := i
		while root[r] != r:
			r = root[r]
		root[i] = r
		var p := to_model * verts[i]
		boxes[r] = (boxes[r] as AABB).expand(p) if boxes.has(r) else AABB(p, Vector3.ZERO)
	var out: Array[AABB] = []
	for t in idx.size() / 3:
		out.append(boxes[root[idx[t * 3]]])
	return out


## 1 per triangle of a connected part ([method _part_boxes]) lying wholly inside [param region].
static func _boxed_parts(verts: PackedVector3Array, idx: PackedInt32Array, to_model: Transform3D,
		region: AABB) -> PackedByteArray:
	var boxes := _part_boxes(verts, idx, to_model)
	var out := PackedByteArray()
	out.resize(idx.size() / 3)
	for t in out.size():
		out[t] = 1 if region.encloses(boxes[t]) else 0
	return out


## 1 per triangle of a connected part ([method _part_boxes]) whose middle is in the
## magazine box and which is no bigger than a magazine; all 0 when the magazine is not a part of its own.
static func _magazine_parts(verts: PackedVector3Array, idx: PackedInt32Array, to_model: Transform3D, foot: Vector3,
		size: Vector3) -> PackedByteArray:
	var boxes := _part_boxes(verts, idx, to_model)
	var limit := size * Vector3(2.5, 2.5, 3.0)
	var out := PackedByteArray()
	out.resize(idx.size() / 3)
	var tall := false
	for t in out.size():
		var box := boxes[t]
		var fits := box.size.x <= limit.x and box.size.y <= limit.y and box.size.z <= limit.z
		if fits and _in_magazine(box.get_center(), foot, size):
			out[t] = 1
			tall = tall or box.size.y >= size.y * 0.4
	# Only crumbs (a rivet, a pin: zz_ak's one pick was 7 mm) are not a magazine; the triangle cut does better.
	if not tall:
		out.fill(0)
	return out


static var _loose_mags: Dictionary = {}


## The real magazine of [param id] as a loose prop's mesh: cut once from a fresh model ([method split_magazine]), carried
## into the model's frame and centred on its own middle, then cached. Null when the model has none to cut, or the cut is
## no magazine's shape ([method plausible]); a box stands in.
static func loose_magazine(id: StringName) -> Mesh:
	if _loose_mags.has(id):
		return _loose_mags[id]
	var out: Mesh = null
	var model := ZzWeaponArt.instantiate(id)
	var part := split_magazine(model, id) if model != null else null
	if part != null:
		out = _centred_mesh(part.mesh, ZzWeaponArt.to_model(part, model))
	if model != null:
		model.free()
	_loose_mags[id] = out
	return out


## Whether a cut of [param size] can be [param id]'s magazine: within a few times the measured box on every side. A cut
## that took a stock or a receiver with it (the MP5's 23 cm deep one, the LMG's 11 cm wide one, judged zz_m4 r18) is not.
static func plausible(id: StringName, size: Vector3) -> bool:
	var mag := ZzWeaponArt.magazine_of(id)
	if mag.is_empty():
		return false
	var limit: Vector3 = mag["size"] * PLAUSIBLE_SIDES
	return size.x <= limit.x and size.y <= limit.y and size.z <= limit.z


## How many times the measured magazine box ([method ZzWeaponArt.magazine_of]) a loose cut may be, per side: a curved
## or drum magazine is deeper than the box, never three times as wide.
const PLAUSIBLE_SIDES := Vector3(3.0, 2.5, 4.0)


## [param mesh]'s surfaces with only the vertices each uses (the cut keeps the whole gun's vertex arrays), carried by
## [param xf] and then centred on their joint middle; normals, tangents and materials kept.
static func _centred_mesh(mesh: Mesh, xf: Transform3D) -> ArrayMesh:
	var parts: Array[Array] = []
	var box := AABB()
	var seen := false
	for s in mesh.get_surface_count():
		var st := SurfaceTool.new()
		var source := mesh.surface_get_arrays(s)
		for c in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:
			source[c] = null
		st.create_from_arrays(source)
		st.deindex()
		st.index()
		var arrays := st.commit_to_arrays()
		var verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		if verts.is_empty():
			continue
		for i in verts.size():
			verts[i] = xf * verts[i]
			box = box.expand(verts[i]) if seen else AABB(verts[i], Vector3.ZERO)
			seen = true
		arrays[Mesh.ARRAY_VERTEX] = verts
		if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array:
			var normals := arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array
			var turn := xf.basis.inverse().transposed()
			for i in normals.size():
				normals[i] = (turn * normals[i]).normalized()
			arrays[Mesh.ARRAY_NORMAL] = normals
		if arrays[Mesh.ARRAY_TANGENT] is PackedFloat32Array:
			var tangents := arrays[Mesh.ARRAY_TANGENT] as PackedFloat32Array
			for i in range(0, tangents.size() - 3, 4):
				var t := (xf.basis * Vector3(tangents[i], tangents[i + 1], tangents[i + 2])).normalized()
				tangents[i] = t.x
				tangents[i + 1] = t.y
				tangents[i + 2] = t.z
			arrays[Mesh.ARRAY_TANGENT] = tangents
		parts.append([arrays, mesh.surface_get_material(s)])
	if not seen:
		return null
	var centre := box.get_center()
	var out := ArrayMesh.new()
	for part in parts:
		var arrays: Array = part[0]
		var verts := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
		for i in verts.size():
			verts[i] -= centre
		arrays[Mesh.ARRAY_VERTEX] = verts
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(out.get_surface_count() - 1, part[1])
	return out
