class_name ZzWeaponArt
extends RefCounted

## The one file with a filename in it: a model is `addons/zz_modern_weapons/assets/<id>.glb`, else a labelled
## PLACEHOLDER of boxes and cylinders. A model's contract: origin at the grip, muzzle toward -Z, length in metres.
## CREDITS.md lists the candidate models for the rest.

const CHANNEL := "zz.art"
const DEFAULT_ASSET_DIR := "res://addons/zz_modern_weapons/assets"

## Where the models are. A delivered pack mounts under `res://gs_cloud/<author>/<id>/<version>/`, and the publisher
## rewrites paths in scenes but not a directory held in a string, so a game that mounts the pack calls
## [method set_pack_root] with the mount (the manifest's `meta.asset_root` is "." for exactly that). Empty means
## [constant DEFAULT_ASSET_DIR], the addon linked into the project.
static var _asset_dir := ""


## Points the models at a mounted pack: [param root] is the pack's mount directory. "" puts the default back.
static func set_pack_root(root: String) -> void:
	_asset_dir = "" if root == "" else root.path_join("addons/zz_modern_weapons/assets")


static func asset_dir() -> String:
	if _asset_dir != "":
		return _asset_dir
	return DEFAULT_ASSET_DIR

## length: metres, muzzle: the bore end along -Z measured from the grip, model: a glb under
## [method asset_dir] (empty while it is a placeholder). parts: [size, offset, shape, tint]
## (shape b = box, c = cylinder along Z).
const TABLE := {
	&"zz_m4": {
		"model": "zz_m4.glb", "style": "rifle", "length": 0.84, "muzzle": 0.50,
		"parts": [
			[Vector3(0.05, 0.09, 0.30), Vector3(0, 0.02, -0.02), "b", 0],
			[Vector3(0.025, 0.025, 0.36), Vector3(0, 0.03, -0.33), "c", 0],
			[Vector3(0.05, 0.14, 0.05), Vector3(0, -0.10, -0.06), "b", 1],
			[Vector3(0.045, 0.10, 0.04), Vector3(0, -0.09, 0.07), "b", 1],
			[Vector3(0.05, 0.10, 0.22), Vector3(0, 0.0, 0.30), "b", 1],
			[Vector3(0.03, 0.04, 0.12), Vector3(0, 0.09, -0.04), "b", 0],
		],
	},
	&"zz_sniper": {
		"model": "zz_sniper.glb", "style": "sniper", "length": 1.20, "muzzle": 0.75,
		"parts": [
			[Vector3(0.05, 0.08, 0.50), Vector3(0, 0.02, -0.02), "b", 0],
			[Vector3(0.022, 0.022, 0.55), Vector3(0, 0.03, -0.48), "c", 0],
			[Vector3(0.04, 0.04, 0.26), Vector3(0, 0.10, -0.05), "c", 1],
			[Vector3(0.05, 0.12, 0.30), Vector3(0, -0.02, 0.38), "b", 1],
			[Vector3(0.04, 0.10, 0.05), Vector3(0, -0.09, 0.07), "b", 1],
		],
	},
	&"zz_vss": {
		"suppressed": true, "model": "zz_vss.glb", "style": "rifle", "length": 0.95, "muzzle": 0.57,
		"parts": [
			[Vector3(0.05, 0.08, 0.50), Vector3(0, 0.02, -0.02), "b", 0],
			[Vector3(0.03, 0.03, 0.55), Vector3(0, 0.03, -0.30), "c", 0],
			[Vector3(0.05, 0.12, 0.30), Vector3(0, -0.02, 0.30), "b", 1],
		],
	},
	&"zz_knife": {
		"model": "zz_knife.glb", "style": "melee", "length": 0.30, "muzzle": 0.0,
		"parts": [
			[Vector3(0.025, 0.11, 0.025), Vector3(0, -0.03, 0), "b", 1],
			[Vector3(0.008, 0.17, 0.03), Vector3(0, 0.115, 0), "b", 2],
		],
	},
	&"zz_pistol": {
		"model": "zz_pistol.glb", "style": "pistol", "length": 0.20, "muzzle": 0.165,
		"parts": [
			[Vector3(0.03, 0.035, 0.19), Vector3(0, 0.04, -0.03), "b", 0],
			[Vector3(0.032, 0.11, 0.04), Vector3(0, -0.04, 0.025), "b", 1],
		],
	},
	&"zz_shotgun": {
		"model": "zz_shotgun.glb", "style": "rifle", "length": 1.05, "muzzle": 0.68,
		"parts": [
			[Vector3(0.035, 0.035, 0.62), Vector3(0, 0.04, -0.28), "c", 0],
			[Vector3(0.04, 0.035, 0.30), Vector3(0, 0.0, -0.20), "c", 1],
			[Vector3(0.05, 0.08, 0.24), Vector3(0, 0.02, 0.10), "b", 0],
			[Vector3(0.05, 0.12, 0.26), Vector3(0, -0.02, 0.34), "b", 1],
		],
	},
	&"zz_smg": {
		"model": "zz_smg.glb", "style": "smg", "length": 0.62, "muzzle": 0.45,
		"parts": [
			[Vector3(0.045, 0.08, 0.30), Vector3(0, 0.02, -0.02), "b", 0],
			[Vector3(0.02, 0.02, 0.14), Vector3(0, 0.03, -0.24), "c", 0],
			[Vector3(0.04, 0.16, 0.04), Vector3(0, -0.12, -0.04), "b", 1],
			[Vector3(0.04, 0.10, 0.04), Vector3(0, -0.08, 0.08), "b", 1],
		],
	},
	&"zz_frag": {
		"model": "zz_frag.glb", "style": "throw", "length": 0.11, "muzzle": 0.0,
		"parts": [
			[Vector3(0.058, 0.075, 0.058), Vector3(0, 0, 0), "c", 3],
			[Vector3(0.02, 0.02, 0.02), Vector3(0, 0.05, 0), "b", 0],
		],
	},
	&"zz_revolver": {
		"model": "zz_revolver.glb", "style": "pistol", "length": 0.28, "muzzle": 0.24,
		"view": {"hold": Vector3(0.14, -0.15, -0.34)},
		"parts": [[Vector3(0.03, 0.04, 0.26), Vector3(0, 0.04, -0.08), "b", 2]],
	},
	&"zz_mp5": {
		"model": "zz_mp5.glb", "style": "smg", "length": 0.66, "muzzle": 0.34,
		"parts": [[Vector3(0.045, 0.08, 0.5), Vector3(0, 0.02, -0.1), "b", 0]],
	},
	&"zz_spas": {
		"model": "zz_spas.glb", "style": "rifle", "length": 1.0, "muzzle": 0.90,
		"view": {"hold": Vector3(0.16, -0.17, -0.40)},
		"parts": [[Vector3(0.05, 0.08, 0.9), Vector3(0, 0.02, -0.4), "b", 0]],
	},
	&"zz_lmg": {
		"model": "zz_lmg.glb", "style": "rifle", "length": 1.0, "muzzle": 0.68,
		"view": {"hold": Vector3(0.18, -0.20, -0.55), "aim": Vector3(0.0, -0.15, -0.34), "support": -0.35, "kick": 2.8, "back": 0.045},
		"parts": [[Vector3(0.06, 0.1, 0.9), Vector3(0, 0.02, -0.3), "b", 0]],
	},
	&"zz_dmr": {
		"model": "zz_dmr.glb", "style": "rifle", "length": 1.12, "muzzle": 0.77,
		"view": {"hold": Vector3(0.17, -0.17, -0.5), "kick": 3.2, "back": 0.05, "zoom": 0.6},
		"parts": [[Vector3(0.05, 0.1, 1.0), Vector3(0, 0.02, -0.2), "b", 1]],
	},
	&"zz_m79": {
		"model": "zz_m79.glb", "style": "rifle", "length": 0.78, "muzzle": 0.40,
		"view": {"hold": Vector3(0.19, -0.17, -0.46), "support": -0.52, "kick": 4.0, "back": 0.06},
		"parts": [[Vector3(0.07, 0.09, 0.7), Vector3(0, 0.02, -0.2), "b", 0]],
	},
	&"zz_ak": {
		"model": "zz_ak.glb", "style": "rifle", "length": 0.88, "muzzle": 0.53,
		"view": {"hold": Vector3(0.17, -0.17, -0.50)},
		"parts": [[Vector3(0.05, 0.09, 0.8), Vector3(0, 0.02, -0.2), "b", 0]],
	},
	&"zz_scar": {
		"model": "zz_scar.glb", "style": "rifle", "length": 0.96, "muzzle": 0.56,
		"view": {"hold": Vector3(0.17, -0.17, -0.52), "kick": 2.8, "back": 0.04},
		"parts": [[Vector3(0.05, 0.09, 0.9), Vector3(0, 0.02, -0.2), "b", 0]],
	},
	&"zz_bren": {
		"model": "zz_bren.glb", "style": "rifle", "length": 0.78, "muzzle": 0.487,
		"view": {"hold": Vector3(0.16, -0.16, -0.46)},
		"parts": [[Vector3(0.05, 0.09, 0.7), Vector3(0, 0.02, -0.15), "b", 0]],
	},
	&"zz_glock": {
		"model": "zz_glock.glb", "style": "pistol", "length": 0.19, "muzzle": 0.133,
		"slide": {"above": 0.019, "travel": 0.03},
		"parts": [[Vector3(0.03, 0.035, 0.18), Vector3(0, 0.04, -0.03), "b", 0]],
	},
	&"zz_deagle": {
		"model": "zz_deagle.glb", "style": "pistol", "length": 0.27, "muzzle": 0.189,
		"view": {"kick": 5.0, "back": 0.04},
		"parts": [[Vector3(0.035, 0.05, 0.26), Vector3(0, 0.04, -0.06), "b", 2]],
	},
	&"zz_p90": {
		"model": "zz_p90.glb", "style": "smg", "length": 0.50, "muzzle": 0.20, "bullpup": true,
		"parts": [[Vector3(0.05, 0.1, 0.45), Vector3(0, 0.02, -0.0), "b", 0]],
	},
	&"zz_aa12": {
		"model": "zz_aa12.glb", "style": "rifle", "length": 0.97, "muzzle": 0.669,
		"view": {"hold": Vector3(0.17, -0.18, -0.52), "kick": 2.4, "back": 0.05},
		"parts": [[Vector3(0.06, 0.1, 0.9), Vector3(0, 0.02, -0.2), "b", 0]],
	},
	&"zz_rpg": {
		"model": "zz_rpg.glb", "style": "rifle", "length": 0.95, "muzzle": 0.52,
		"view": {"hold": Vector3(0.17, -0.20, -0.55), "support": -0.30, "kick": 4.5, "back": 0.06},
		"parts": [[Vector3(0.09, 0.09, 0.9), Vector3(0, 0.02, -0.1), "c", 0]],
	},
	&"zz_machete": {
		"model": "zz_machete.glb", "style": "melee", "length": 0.75, "muzzle": 0.0,
		"view": {"hold": Vector3(0.22, -0.36, -0.46)},
		"parts": [
			[Vector3(0.03, 0.15, 0.03), Vector3(0, -0.05, 0), "b", 1],
			[Vector3(0.01, 0.55, 0.05), Vector3(0, 0.3, 0), "b", 2],
		],
	},
	&"zz_bat": {
		"model": "zz_bat.glb", "style": "melee", "length": 0.91, "muzzle": 0.0,
		"view": {"hold": Vector3(0.22, -0.36, -0.46)},
		"parts": [[Vector3(0.06, 0.8, 0.06), Vector3(0, 0.3, 0), "b", 1]],
	},
	&"zz_crowbar": {
		"model": "zz_crowbar.glb", "style": "melee", "length": 0.56, "muzzle": 0.0,
		"view": {"hold": Vector3(0.22, -0.36, -0.46)},
		"parts": [[Vector3(0.03, 0.5, 0.03), Vector3(0, 0.12, 0), "c", 1]],
	},
	&"zz_axe": {
		"model": "zz_axe.glb", "style": "melee", "length": 0.70, "muzzle": 0.0,
		"view": {"hold": Vector3(0.22, -0.36, -0.46)},
		"parts": [
			[Vector3(0.04, 0.55, 0.04), Vector3(0, 0.15, 0), "b", 1],
			[Vector3(0.03, 0.14, 0.18), Vector3(0, 0.5, 0.1), "c", 2],
		],
	},
	&"zz_sledge": {
		"model": "zz_sledge.glb", "style": "melee", "length": 1.0, "muzzle": 0.0,
		"view": {"hold": Vector3(0.24, -0.40, -0.50)},
		"parts": [
			[Vector3(0.04, 0.8, 0.04), Vector3(0, 0.1, 0), "b", 1],
			[Vector3(0.1, 0.1, 0.2), Vector3(0, 0.62, 0), "c", 2],
		],
	},
	&"zz_hunting": {
		"model": "zz_hunting.glb", "style": "sniper", "length": 1.23, "muzzle": 0.83,
		"view": {"hold": Vector3(0.17, -0.17, -0.46), "kick": 3.4, "back": 0.05, "zoom": 0.5},
		"parts": [[Vector3(0.05, 0.1, 1.0), Vector3(0, 0.02, -0.3), "b", 0]],
	},
}

## View-model placement per [code]style[/code], in the weapon's frame (grip origin, -Z forward, metres, degrees): hold, aim,
## support (off hand along the barrel), kick (deg per shot), back (m), zoom (fov scale at full aim), reload (seconds floor).
## A real model changes TABLE's row and at most one entry here.
const STYLES := {
	"rifle": {"hold": Vector3(0.17, -0.20, -0.46), "aim": Vector3(0.0, -0.095, -0.30), "support": -0.24, "kick": 5.0, "back": 0.075, "zoom": 0.8, "rot": Vector3(0, 4, -3), "scale": 0.8},
	"smg": {"hold": Vector3(0.095, -0.145, -0.34), "aim": Vector3(0.0, -0.12, -0.28), "support": -0.20, "kick": 1.6, "back": 0.025, "zoom": 0.85, "rot": Vector3(0, 7, -6), "scale": 0.85},
	"sniper": {"hold": Vector3(0.11, -0.16, -0.42), "aim": Vector3(0.0, -0.14, -0.34), "support": -0.40, "kick": 5.0, "back": 0.08, "zoom": 0.3, "scoped": true, "rot": Vector3(0, 6, -5), "scale": 0.7},
	"pistol": {"hold": Vector3(0.14, -0.13, -0.32), "aim": Vector3(0.0, -0.10, -0.26), "support": 0.0, "kick": 3.5, "back": 0.03, "zoom": 0.9, "rot": Vector3(0, 6, -6), "scale": 1.0},
	"melee": {"hold": Vector3(0.20, -0.20, -0.36), "aim": Vector3(0.20, -0.20, -0.36), "support": 0.0, "kick": 0.0, "back": 0.0, "zoom": 1.0},
	"throw": {"hold": Vector3(0.20, -0.20, -0.36), "aim": Vector3(0.20, -0.20, -0.36), "support": 0.0, "kick": 0.0, "back": 0.0, "zoom": 1.0},
}

## Metres from the camera to the sight when aimed, and from a window's top to its middle.
const SIGHT_RELIEF := 0.22
const SIGHT_DROP := 0.06

const TINTS: Array[Color] = [
	Color(0.18, 0.19, 0.20), Color(0.30, 0.27, 0.22), Color(0.62, 0.64, 0.67), Color(0.25, 0.32, 0.20),
]


## Where a gun's flash is not what its style says (the style only places the model in the hand).
const FLASH_CATEGORY := {
	&"zz_shotgun": "shotgun", &"zz_spas": "shotgun", &"zz_aa12": "shotgun", &"zz_m79": "shotgun", &"zz_rpg": "shotgun",
	&"zz_revolver": "magnum", &"zz_deagle": "magnum", &"zz_lmg": "lmg", &"zz_bren": "lmg", &"zz_dmr": "dmr",
}


## The gs-fx muzzle category (`GSMuzzleFlash.size_for`) for a weapon.
static func flash_category(id: StringName) -> String:
	if FLASH_CATEGORY.has(id):
		return FLASH_CATEGORY[id]
	return String(TABLE[id].get("style", "rifle")) if TABLE.has(id) else "rifle"


## A suppressed gun: its flash is small and dim.
static func is_suppressed(id: StringName) -> bool:
	return bool(TABLE[id].get("suppressed", false)) if TABLE.has(id) else false


## Where a spent case leaves, in the model's frame: the measured ejection port, else the right of the receiver, a third of the way back from the muzzle.
static func ejection_point(id: StringName) -> Vector3:
	var port: Variant = socket_points(id).get("eject")
	if port is Vector3:
		return port
	var tip := muzzle_point(id)
	return Vector3(0.025, tip.y + 0.01, tip.z * 0.35)


## Whether the gun throws a case (not a launcher, not a revolver, which keeps its brass).
static func ejects(id: StringName) -> bool:
	return TABLE.has(id) and motion_of(id) == &"gun" and not String(id).ends_with(("m79")) and not String(id).ends_with("rpg") and not String(id).ends_with("revolver")


static func is_placeholder(id: StringName) -> bool:
	return String(TABLE[id]["model"]) == ""


## The weapon's model, origin at the grip, muzzle toward -Z. Null (with a log line) for an
## unknown id, because there is nothing honest to draw.
static func instantiate(id: StringName) -> Node3D:
	if not TABLE.has(id):
		GSLog.warn(CHANNEL, "no art entry for '%s'" % String(id))
		return null
	var entry: Dictionary = TABLE[id]
	if not is_placeholder(id):
		var path := asset_dir().path_join(String(entry["model"]))
		var packed := load(path) as PackedScene
		if packed != null:
			return packed.instantiate() as Node3D
		GSLog.warn(CHANNEL, "model %s will not load; drawing the placeholder" % path)
	return _placeholder(id)


## Travel of the slide part in metres (0 when the weapon has none).
static func slide_travel(id: StringName) -> float:
	return float((TABLE[id].get("slide", {}) as Dictionary).get("travel", 0.0)) if TABLE.has(id) else 0.0


## Splits a named part off [param model] for the pose to move: every triangle of the first mesh above
## `slide.above` (mesh-local y) becomes a sibling MeshInstance3D. Returns {name: [node, rest, to_local]},
## empty when the weapon has no such part or the model is not one mesh, so a model without one just does not animate.
static func make_parts(model: Node3D, id: StringName) -> Dictionary:
	var out := {}
	if model == null or not TABLE.has(id) or not (TABLE[id] as Dictionary).has("slide"):
		return out
	var inst := _first_mesh(model)
	if inst == null or inst.mesh == null or inst.mesh.get_surface_count() != 1:
		return out
	var arrays := inst.mesh.surface_get_arrays(0)
	var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
	var idx: Variant = arrays[Mesh.ARRAY_INDEX]
	if not (verts is PackedVector3Array) or not (idx is PackedInt32Array):
		return out
	var above := float(TABLE[id]["slide"].get("above", 0.0))
	var top := PackedInt32Array()
	var rest := PackedInt32Array()
	for i in range(0, (idx as PackedInt32Array).size() - 2, 3):
		var a: int = idx[i]
		var b: int = idx[i + 1]
		var c: int = idx[i + 2]
		var target := top if ((verts[a].y + verts[b].y + verts[c].y) / 3.0) > above else rest
		target.append_array(PackedInt32Array([a, b, c]))
	if top.is_empty() or rest.is_empty():
		return out
	var mat := inst.mesh.surface_get_material(0)
	var frame := ArrayMesh.new()
	arrays[Mesh.ARRAY_INDEX] = rest
	frame.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var slide := ArrayMesh.new()
	arrays[Mesh.ARRAY_INDEX] = top
	slide.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if frame.get_surface_count() != 1 or slide.get_surface_count() != 1:
		push_error("ZzWeaponArt.make_parts: %s would not split; left whole" % id)
		return out
	frame.surface_set_material(0, mat)
	slide.surface_set_material(0, mat)
	inst.mesh = frame
	var node := MeshInstance3D.new()
	node.name = "Slide"
	node.mesh = slide
	node.transform = inst.transform
	inst.get_parent().add_child(node)
	# A model-frame offset must be turned into the mesh's own frame (the glb root is rotated).
	var to_local := Basis.IDENTITY
	var n: Node = inst
	while n != null and n != model.get_parent():
		if n is Node3D:
			to_local = (n as Node3D).transform.basis * to_local
		n = n.get_parent()
	out[&"slide"] = [node, node.position, to_local.inverse()]
	return out


## Cuts the detachable magazine out of the model's first mesh into its own `Magazine` node (a sibling of the mesh, the
## same transform), so a reload can pull the real magazine out instead of leaving it seated under a substitute. The
## connected parts whose middle lies in the measured magazine box ([method magazine_of]) go, or, when the magazine is not a
## part of its own, the triangles whose centre does; surface by surface (a glb with a material per part, zz_m4's three,
## cuts like a one-surface one). Null for a gun with no magazine, a mesh with an unindexed surface, or a box that holds nothing.
static func split_magazine(model: Node3D, id: StringName) -> MeshInstance3D:
	var mag := magazine_of(id)
	if model == null or mag.is_empty():
		return null
	var inst := _first_mesh(model)
	if inst == null or inst.mesh == null or inst.mesh.get_surface_count() == 0:
		return null
	# Model-frame numbers (sockets) against mesh-frame vertices: carry each vertex through the glb's own transforms.
	var to_model := Transform3D.IDENTITY
	var n: Node = inst
	while n != null and n != model.get_parent():
		if n is Node3D:
			to_model = (n as Node3D).transform * to_model
		n = n.get_parent()
	var size: Vector3 = mag["size"]
	var foot: Vector3 = socket_points(id).get("magazine", Vector3.ZERO)
	var surfaces: Array[Array] = []
	for s in inst.mesh.get_surface_count():
		var arrays := inst.mesh.surface_get_arrays(s)
		if not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arrays[Mesh.ARRAY_INDEX] is PackedInt32Array):
			return null
		surfaces.append(arrays)
	# Whole parts first: a triangle-by-triangle cut leaves the magazine's edge triangles with the gun and takes the gun's
	# long ones that only end in the box, a spiky shard in the hand and on the floor (judged zz_m4 r16).
	var picks: Array[PackedByteArray] = []
	var any := false
	for arrays in surfaces:
		var pick := _magazine_parts(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX], to_model, foot, size)
		any = any or pick.has(1)
		picks.append(pick)
	if not any:
		picks.clear()
		for arrays in surfaces:
			picks.append(_magazine_triangles(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX], to_model, foot, size))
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
	var node := MeshInstance3D.new()
	node.name = "Magazine"
	node.mesh = clip
	node.transform = inst.transform
	inst.get_parent().add_child(node)
	return node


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


## 1 per triangle of a connected part (vertices welded by position, so a UV seam does not split it) whose middle is in the
## magazine box and which is no bigger than a magazine; all 0 when the magazine is not a part of its own.
static func _magazine_parts(verts: PackedVector3Array, idx: PackedInt32Array, to_model: Transform3D, foot: Vector3,
		size: Vector3) -> PackedByteArray:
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
	var limit := size * Vector3(2.5, 2.5, 3.0)
	var out := PackedByteArray()
	out.resize(idx.size() / 3)
	var tall := false
	for t in out.size():
		var box: AABB = boxes[root[idx[t * 3]]]
		var fits := box.size.x <= limit.x and box.size.y <= limit.y and box.size.z <= limit.z
		if fits and _in_magazine(box.get_center(), foot, size):
			out[t] = 1
			tall = tall or box.size.y >= size.y * 0.4
	# Only crumbs (a rivet, a pin: zz_ak's one pick was 7 mm) are not a magazine; the triangle cut does better.
	if not tall:
		out.fill(0)
	return out


static func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var m := _first_mesh(c)
		if m != null:
			return m
	return null


static var _loose_mags: Dictionary = {}


## The real magazine of [param id] as a loose prop's mesh: cut once from a fresh model ([method split_magazine]), carried
## into the model's frame and centred on its own middle, then cached. Null when the model has none to cut (a box stands in).
static func loose_magazine(id: StringName) -> Mesh:
	if _loose_mags.has(id):
		return _loose_mags[id]
	var out: Mesh = null
	var model := instantiate(id)
	var part := split_magazine(model, id) if model != null else null
	if part != null:
		var to_model := Transform3D.IDENTITY
		var n: Node = part
		while n != null and n != model.get_parent():
			if n is Node3D:
				to_model = (n as Node3D).transform * to_model
			n = n.get_parent()
		out = _centred_mesh(part.mesh, to_model)
	if model != null:
		model.free()
	_loose_mags[id] = out
	return out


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


## Distance from the grip to the bore, metres. For effects only, never a shot's origin.
static func muzzle_distance(id: StringName) -> float:
	return float(TABLE[id]["muzzle"]) if TABLE.has(id) else 0.0


## Where the bore ends, in the model's frame: the middle of the vertices within [constant TIP_DEPTH] of
## the frontmost one (the barrel, a brake or a suppressor, whichever sticks out). Measured so a flash,
## tracer and smoke start at the real tip of every model; the table's `muzzle` is only the fallback.
static func muzzle_point(id: StringName) -> Vector3:
	if TABLE.has(id) and not is_placeholder(id):
		var m: Variant = measures(id).get("tip")
		if m is Vector3:
			return m
	return Vector3(0.0, 0.03, -muzzle_distance(id))


static func _tip_of(verts: PackedVector3Array) -> Variant:
	var front := INF
	for v in verts:
		front = minf(front, v.z)
	if front >= 0.0:
		return null
	var lo := Vector3(INF, INF, front)
	var hi := Vector3(-INF, -INF, front)
	for v in verts:
		if v.z <= front + TIP_DEPTH:
			lo = Vector3(minf(lo.x, v.x), minf(lo.y, v.y), front)
			hi = Vector3(maxf(hi.x, v.x), maxf(hi.y, v.y), front)
	return Vector3((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, front)


## [param id]'s model measured in one load: {"model", "tip" (absent when nothing is ahead of the grip), "sight",
## "sockets" before the TABLE's overrides}, or empty for a placeholder. Startup reads the baked copy instead
## (zz_weapon_measures.gd, rewritten by tools/bake_measures.gd; the selftest fails when it is stale).
static func measure(id: StringName) -> Dictionary:
	if not TABLE.has(id) or is_placeholder(id):
		return {}
	var node := instantiate(id)
	if node == null:
		return {}
	var verts := PackedVector3Array()
	_collect(node, Transform3D.IDENTITY, verts)
	node.free()
	var out := {"model": String(TABLE[id]["model"]), "sight": _sight_of(id, verts), "sockets": _sockets_of(id, verts)}
	var tip: Variant = _tip_of(verts)
	if tip != null:
		out["tip"] = tip
	return out


## [method measure], from the baked table while its row was measured from the same model file, else measured
## now (once per id).
static func measures(id: StringName) -> Dictionary:
	if not _measured.has(id):
		var baked: Dictionary = BAKED.MEASURES.get(id, {})
		var model := String(TABLE[id]["model"]) if TABLE.has(id) else ""
		_measured[id] = baked if not baked.is_empty() and baked.get("model", "") == model else measure(id)
	return _measured[id]


const BAKED := preload("res://addons/zz_modern_weapons/zz_weapon_measures.gd")
static var _measured: Dictionary = {}


## The view numbers for a weapon (a copy: a caller edits its own). A TABLE row may override any
## key of its style with a [code]"view"[/code] dictionary.
static func view_profile(id: StringName) -> Dictionary:
	if not TABLE.has(id):
		return (STYLES["rifle"] as Dictionary).duplicate()
	var row: Dictionary = TABLE[id]
	var out: Dictionary = (STYLES.get(String(row.get("style", "rifle")), STYLES["rifle"]) as Dictionary).duplicate()
	if motion_of(id) == &"gun" and not is_placeholder(id):
		out["aim"] = _aim_cache(id)
	out.merge(row.get("view", {}) as Dictionary, true)
	return out


## Third-person size of a small gun, which a hand hides at life size; the first-person hands keep life size (`hands_life`).
const THIRD_PERSON_SCALE := {&"zz_pistol": 1.3, &"zz_smg": 1.05}
## Third-person size by style where a weapon has no entry: the stock figure is stocky, so a life-size rifle looks a toy in its
## hands (zz_m4 r11-r15, judged at life size: every value here was a no-op until ZzWorldModel kept its host's scale) and 1.45
## is longer than the figure is tall (r16). The rifle sits between; the other styles keep their old ratio to it, unjudged.
const THIRD_PERSON_STYLE_SCALE := {"rifle": 1.15, "sniper": 1.35, "smg": 1.2, "pistol": 1.3, "melee": 1.0, "throw": 1.05}


## The size a host draws [param id] at in a watcher's hand (1.0 when the weapon needs none).
static func third_person_scale(id: StringName) -> float:
	if THIRD_PERSON_SCALE.has(id):
		return THIRD_PERSON_SCALE[id]
	var style := String(TABLE[id].get("style", "rifle")) if TABLE.has(id) else "rifle"
	return float(THIRD_PERSON_STYLE_SCALE.get(style, 1.0))
static var _aims: Dictionary = {}
const TIP_DEPTH := 0.012


static func _aim_cache(id: StringName) -> Vector3:
	if not _aims.has(id):
		_aims[id] = _aim_of(measures(id).get("sight", Vector3.ZERO))
	return _aims[id]


## Which reload a gun plays: the class its handling belongs to (rifle-like `gun` unless listed). A profile may set
## `extra: view: reload: <revolver|smg|tube|bolt|pistol|dmr|gun>` to change it, layered like every other view key.
const RELOAD_CLASS := {
	&"zz_revolver": &"revolver", &"zz_smg": &"smg", &"zz_mp5": &"smg", &"zz_p90": &"smg",
	&"zz_shotgun": &"tube", &"zz_spas": &"tube", &"zz_aa12": &"tube", &"zz_sniper": &"bolt", &"zz_hunting": &"bolt",
	&"zz_pistol": &"pistol", &"zz_glock": &"pistol", &"zz_deagle": &"pistol", &"zz_dmr": &"dmr",
}
static var _reload_classes: Dictionary = {}


static func reload_class_of(id: StringName) -> StringName:
	if not _reload_classes.has(id):
		var over: Variant = ZzWeaponConfig.view_overrides(ZzWeaponIds.short_name(id)).get("reload", null)
		_reload_classes[id] = StringName(over) if over is String and over != "" else RELOAD_CLASS.get(id, &"gun")
	return _reload_classes[id]


## "gun", "melee" or "throw": which motions the weapon has (kick and reload, swing, or lob).
static func motion_of(id: StringName) -> StringName:
	var style := String(TABLE[id].get("style", "rifle")) if TABLE.has(id) else "rifle"
	return &"melee" if style == "melee" else (&"throw" if style == "throw" else &"gun")


## Where the sight line crosses the model: the highest vertex behind the front half of the barrel, lowered by
## [constant SIGHT_DROP] to the window's middle. Measured, never typed; the table's `view.aim` is this plus
## [constant SIGHT_RELIEF] (tools/measure_sights.gd).
static func sight_point(id: StringName) -> Vector3:
	var node := instantiate(id)
	if node == null:
		return Vector3.ZERO
	var verts := PackedVector3Array()
	_collect(node, Transform3D.IDENTITY, verts)
	node.free()
	return _sight_of(id, verts)


static func _sight_of(id: StringName, verts: PackedVector3Array) -> Vector3:
	var front := -float(TABLE[id]["muzzle"]) * 0.5
	var best := Vector3(0.0, -INF, 0.0)
	for v in verts:
		if v.z >= front and v.y > best.y:
			best = v
	return Vector3(best.x, best.y - SIGHT_DROP, best.z)


static var _sockets: Dictionary = {}


## Where each attachment mount sits on [param id]'s model, in the model's frame ({mount name: Vector3}), measured once
## from the mesh: optic on the receiver top, magazine under the well, underbarrel and side on the handguard.
## A TABLE row's `sockets` map overrides a point. Empty for a weapon with no model.
static func socket_points(id: StringName) -> Dictionary:
	if _sockets.has(id):
		return _sockets[id]
	var out := {}
	var measured := measures(id) if TABLE.has(id) and not is_placeholder(id) else {}
	if not measured.is_empty():
		out = (measured.get("sockets", {}) as Dictionary).duplicate()
		out["muzzle"] = muzzle_point(id)
	out.merge(TABLE.get(id, {}).get("sockets", {}) as Dictionary, true)
	_sockets[id] = out
	return out


## Where along the model (z, grip at 0, rearward positive) the pistol grip's foot is looked for, and the palm's height above it.
const GRIP_BAND := Vector2(-0.03, 0.07)
const GRIP_PALM_ABOVE_FOOT := 0.045


static func _sockets_of(id: StringName, verts: PackedVector3Array) -> Dictionary:
	var out := {}
	var m := muzzle_distance(id)
	var sidearm := String(TABLE[id].get("style", "")) == "pistol"
	var top := -INF
	var mag := Vector3(0.0, INF, 0.0)
	var under := INF
	var grip_lo := INF
	var side := Vector3(-INF, INF, -INF)
	var mag_lo := -0.04 if sidearm else -0.3 * m
	var mag_hi := 0.04 if sidearm else -0.08 * m
	for v in verts:
		if v.z >= -0.35 * m and v.z <= 0.0:
			top = maxf(top, v.y)
		if v.z >= mag_lo and v.z <= mag_hi and v.y < mag.y:
			mag = v
		if v.z >= GRIP_BAND.x and v.z <= GRIP_BAND.y:
			grip_lo = minf(grip_lo, v.y)
		if absf(v.z + 0.6 * m) < 0.03:
			under = minf(under, v.y)
		if absf(v.z + 0.55 * m) < 0.03:
			side = Vector3(maxf(side.x, v.x), minf(side.y, v.y), maxf(side.z, v.y))
	if is_finite(grip_lo):
		# The firing hand's palm: just above the bottom of the grip, at the middle of its lowest verts.
		var sum := 0.0
		var count := 0
		for v in verts:
			if v.z >= GRIP_BAND.x and v.z <= GRIP_BAND.y and v.y < grip_lo + 0.02:
				sum += v.z
				count += 1
		out["grip"] = Vector3(0.0, grip_lo + GRIP_PALM_ABOVE_FOOT, sum / maxf(count, 1.0))
	if is_finite(top):
		out["optic"] = Vector3(0.0, top, -0.15 * m)
	if is_finite(mag.y):
		out["magazine"] = Vector3(0.0, mag.y, mag.z)
	if is_finite(under):
		out["underbarrel"] = Vector3(0.0, under, -0.6 * m)
	if is_finite(side.x):
		out["side"] = Vector3(side.x, (side.y + side.z) * 0.5, -0.55 * m)
	var port := _eject_of(verts, m)
	if port != null:
		out["eject"] = port
	return out


## The ejection port: on the receiver's right face (its widest verts between the magwell and the handguard), at the height of
## those verts, so a case starts on the gun and not beside it. Null when the model has no verts there.
static func _eject_of(verts: PackedVector3Array, m: float) -> Variant:
	var wide := -INF
	for v in verts:
		if v.z >= -0.32 * m and v.z <= -0.12 * m:
			wide = maxf(wide, v.x)
	if not is_finite(wide):
		return null
	var sum := 0.0
	var count := 0
	for v in verts:
		if v.z >= -0.32 * m and v.z <= -0.12 * m and v.x >= wide - 0.004:
			sum += v.y
			count += 1
	return Vector3(wide, sum / maxf(count, 1.0), -0.22 * m)


## The detachable magazine a reload swaps: `{well: where its top seats, size: its box}` in the model frame, measured from the
## mesh (the socket is the magazine's lowest point, so the top is one length above it); empty for a gun with none (revolver, tube, bolt).
static func magazine_of(id: StringName) -> Dictionary:
	if not TABLE.has(id) or reload_class_of(id) in [&"revolver", &"tube", &"bolt"]:
		return {}
	var foot: Vector3 = socket_points(id).get("magazine", Vector3.ZERO)
	if foot == Vector3.ZERO:
		return {}
	var big := motion_of(id) == &"gun" and String(TABLE[id].get("style", "")) != "pistol"
	var size := Vector3(0.026, 0.11, 0.04) if big else Vector3(0.022, 0.08, 0.03)
	return {"well": foot + Vector3(0.0, size.y, 0.0), "size": size}


## The aim offset that puts [method sight_point] on the camera's axis, [constant SIGHT_RELIEF] ahead of it.
static func aim_for(id: StringName) -> Vector3:
	return _aim_of(sight_point(id))


static func _aim_of(s: Vector3) -> Vector3:
	return Vector3(-s.x, -s.y, -SIGHT_RELIEF - s.z)


static func _collect(n: Node, parent: Transform3D, out: PackedVector3Array) -> void:
	var t := parent
	if n is Node3D:
		t = parent * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mesh := (n as MeshInstance3D).mesh
		for surface in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(surface)
			for v: Vector3 in (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array):
				out.append(t * v)
	for c in n.get_children():
		_collect(c, t, out)


static func _placeholder(id: StringName) -> Node3D:
	var root := Node3D.new()
	root.name = "Placeholder_%s" % ZzWeaponIds.short_name(id)
	var n := 0
	for part: Array in TABLE[id]["parts"]:
		var mi := MeshInstance3D.new()
		mi.name = "Part%d" % n
		n += 1
		var s: Vector3 = part[0]
		if part[2] == "c":
			var cyl := CylinderMesh.new()
			cyl.top_radius = s.x * 0.5
			cyl.bottom_radius = s.x * 0.5
			# A CylinderMesh stands on Y; a barrel lies on Z, so turn it. The grenade stands.
			cyl.height = s.y if id == ZzWeaponIds.FRAG else s.z
			mi.mesh = cyl
			if id != ZzWeaponIds.FRAG:
				mi.rotation_degrees = Vector3(90, 0, 0)
		else:
			var box := BoxMesh.new()
			box.size = s
			mi.mesh = box
		mi.position = part[1]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = TINTS[int(part[3])]
		mat.roughness = 0.6
		mi.material_override = mat
		root.add_child(mi)
	return root
