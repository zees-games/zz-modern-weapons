class_name ZzWeaponArt
extends RefCounted

## The one file with a filename in it: a model is `addons/zz_modern_weapons/assets/<id>.glb`, else a labelled
## PLACEHOLDER of boxes and cylinders. A model's contract: origin at the grip, muzzle toward -Z, length in metres.
## CREDITS.md lists the candidate models for the rest.

const CHANNEL := "zz.art"
const DEFAULT_ASSET_DIR := "res://addons/zz_modern_weapons/assets"

## Where the models are. A delivered pack mounts under `res://gs_cloud/<author>/<id>/<version>/`, and the publisher rewrites paths in scenes but not a directory held in a string, so a game that mounts the pack calls
## [method set_pack_root] with the mount (the manifest's `meta.asset_root` is "." for exactly that). Empty means [constant DEFAULT_ASSET_DIR], the addon linked into the project.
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
		"model": "zz_m4.glb", "style": "rifle", "length": 0.84, "muzzle": 0.50, "finish": {"normal_scale": 0.2, "roughness": 0.62, "metallic": 0.45},
		"view": {"sight": "red_dot", "window": 1.6},  # Solid lenses: a window with a dot is cut through, small enough to leave the scope whole.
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
		"view": {"scale": 0.61},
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
		"view": {"scale": 0.92},
		"magazine": {"foot": Vector3(0.0, -0.053, 0.006), "size": Vector3(0.022, 0.095, 0.033), "rake": 16.0},
		# Flat metal and roughness: the dark slide mirrored the ground and read brown.
		"finish": {"metallic": 0.2, "roughness": 0.6},
		"parts": [
			[Vector3(0.03, 0.035, 0.19), Vector3(0, 0.04, -0.03), "b", 0],
			[Vector3(0.032, 0.11, 0.04), Vector3(0, -0.04, 0.025), "b", 1],
		],
	},
	&"zz_shotgun": {
		"model": "zz_shotgun_level.tscn", "style": "rifle", "length": 1.05, "muzzle": 0.68,
		"view": {"scale": 0.58},
		"parts": [
			[Vector3(0.035, 0.035, 0.62), Vector3(0, 0.04, -0.28), "c", 0],
			[Vector3(0.04, 0.035, 0.30), Vector3(0, 0.0, -0.20), "c", 1],
			[Vector3(0.05, 0.08, 0.24), Vector3(0, 0.02, 0.10), "b", 0],
			[Vector3(0.05, 0.12, 0.26), Vector3(0, -0.02, 0.34), "b", 1],
		],
	},
	&"zz_smg": {
		"model": "zz_smg.glb", "style": "smg", "length": 0.62, "muzzle": 0.45,
		"view": {"scale": 0.78},
		"magazine": {"surface": "Cartridge", "foot": Vector3(-0.003, -0.092, -0.104), "size": Vector3(0.028, 0.15, 0.182)},
		"parts": [
			[Vector3(0.045, 0.08, 0.30), Vector3(0, 0.02, -0.02), "b", 0],
			[Vector3(0.02, 0.02, 0.14), Vector3(0, 0.03, -0.24), "c", 0],
			[Vector3(0.04, 0.16, 0.04), Vector3(0, -0.12, -0.04), "b", 1],
			[Vector3(0.04, 0.10, 0.04), Vector3(0, -0.08, 0.08), "b", 1],
		],
	},
	&"zz_frag": {
		"model": "zz_frag.glb", "style": "throw", "length": 0.11, "muzzle": 0.0,
		"view": {"scale": 0.62, "hold": Vector3(0.21, -0.22, -0.40)},
		"parts": [
			[Vector3(0.058, 0.075, 0.058), Vector3(0, 0, 0), "c", 3],
			[Vector3(0.02, 0.02, 0.02), Vector3(0, 0.05, 0), "b", 0],
		],
	},
	&"zz_revolver": {
		"model": "zz_revolver_level.tscn", "style": "pistol", "length": 0.28, "muzzle": 0.24,
		"view": {"scale": 0.84, "hold": Vector3(0.14, -0.15, -0.34)},
		"parts": [[Vector3(0.03, 0.04, 0.26), Vector3(0, 0.04, -0.08), "b", 2]],
	},
	&"zz_mp5": {
		"model": "zz_mp5.glb", "style": "smg", "length": 0.66, "muzzle": 0.34,
		"view": {"scale": 0.67},
		"parts": [[Vector3(0.045, 0.08, 0.5), Vector3(0, 0.02, -0.1), "b", 0]],
		"magazine": {"box": AABB(Vector3(-0.012, -0.13, -0.235), Vector3(0.024, 0.19, 0.098))},
		"sockets": {"magazine": Vector3(0.0, -0.124, -0.186)},
	},
	&"zz_spas": {
		"model": "zz_spas.glb", "style": "rifle", "length": 1.0, "muzzle": 0.90,
		"view": {"scale": 0.74, "hold": Vector3(0.16, -0.17, -0.40)},
		"parts": [[Vector3(0.05, 0.08, 0.9), Vector3(0, 0.02, -0.4), "b", 0]],
	},
	&"zz_lmg": {
		"model": "zz_lmg.glb", "style": "rifle", "length": 1.0, "muzzle": 0.68,
		"view": {"scale": 0.62, "hold": Vector3(0.18, -0.20, -0.55), "support": -0.35, "kick": 2.8, "back": 0.045},
		"parts": [[Vector3(0.06, 0.1, 0.9), Vector3(0, 0.02, -0.3), "b", 0]],
		"magazine": {"box": AABB(Vector3(-0.06, -0.065, -0.188), Vector3(0.12, 0.092, 0.084))},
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
		"magazine": {"box": AABB(Vector3(-0.03, -0.175, -0.13), Vector3(0.06, 0.19, 0.167))},
	},
	&"zz_scar": {
		"model": "zz_scar.glb", "style": "rifle", "length": 0.96, "muzzle": 0.56,
		"view": {"scale": 0.76, "hold": Vector3(0.17, -0.17, -0.52), "kick": 2.8, "back": 0.04},
		"parts": [[Vector3(0.05, 0.09, 0.9), Vector3(0, 0.02, -0.2), "b", 0]],
		"magazine": {"box": AABB(Vector3(-0.025, -0.21, -0.024), Vector3(0.045, 0.14, 0.075))},
		"sockets": {"magazine": Vector3(0.0, -0.2, 0.014)},
	},
	&"zz_bren": {
		"model": "zz_bren.glb", "style": "rifle", "length": 0.78, "muzzle": 0.487,
		"view": {"scale": 0.71, "hold": Vector3(0.16, -0.16, -0.46)},
		"parts": [[Vector3(0.05, 0.09, 0.7), Vector3(0, 0.02, -0.15), "b", 0]],
		"magazine": {"box": AABB(Vector3(-0.032, -0.19, -0.222), Vector3(0.047, 0.256, 0.122))},
	},
	&"zz_glock": {
		"model": "zz_glock.glb", "style": "pistol", "length": 0.19, "muzzle": 0.133,
		"slide": {"above": 0.019, "travel": 0.03},
		"magazine": {"foot": Vector3(0.0, -0.0727, 0.027), "size": Vector3(0.017, 0.095, 0.031), "rake": 20.0, "plate": 0.0115},
		"parts": [[Vector3(0.03, 0.035, 0.18), Vector3(0, 0.04, -0.03), "b", 0]],
	},
	&"zz_deagle": {
		"model": "zz_deagle.glb", "style": "pistol", "length": 0.27, "muzzle": 0.189,
		"view": {"scale": 0.87, "kick": 5.0, "back": 0.04},
		"magazine": {"surface": "Magazine", "size": Vector3(0.025, 0.12, 0.045)},
		"parts": [[Vector3(0.035, 0.05, 0.26), Vector3(0, 0.04, -0.06), "b", 2]],
		# The slide's base colour is near white against a dark frame: aimed, a pale slab covered the view.
		"finish": {"tint": {"Slide": 0.45}},
	},
	&"zz_p90": {
		"model": "zz_p90.glb", "style": "smg", "length": 0.50, "muzzle": 0.20, "bullpup": true,
		"parts": [[Vector3(0.05, 0.1, 0.45), Vector3(0, 0.02, -0.0), "b", 0]],
		"magazine": {"box": AABB(Vector3(-0.026, 0.06, -0.125), Vector3(0.052, 0.035, 0.278))},
		"sockets": {"magazine": Vector3(0.0, 0.064, 0.0)},
		# One untextured blue-grey island filled the aimed view as a blue slab, and the half-metal body mirrored the sky.
		"finish": {"metallic": 0.2, "roughness": 0.6, "paint": [{"uv": Rect2(0.787, 0.0, 0.082, 0.2168), "fill": Color(0.17, 0.168, 0.18)}]},
	},
	&"zz_aa12": {
		"model": "zz_aa12.glb", "style": "rifle", "length": 0.97, "muzzle": 0.669,
		"view": {"hold": Vector3(0.17, -0.18, -0.52), "kick": 2.4, "back": 0.05},
		"parts": [[Vector3(0.06, 0.1, 0.9), Vector3(0, 0.02, -0.2), "b", 0]],
		"magazine": {"surface": "Magazine", "foot": Vector3(0.0, -0.232, -0.202), "size": Vector3(0.028, 0.264, 0.181)},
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

## Where the eye looks along each gun's own sights: x and y in the model's frame, over the notch or through the aperture (or
## the window of an optic modelled into the mesh). Typed, because the highest vertex ([method sight_point]) is as often a rail,
## a hammer or a carry handle. The two scoped rifles have none: their aim is the overlay.
const SIGHTS := {
	&"zz_m4": Vector2(-0.0055, 0.105), &"zz_vss": Vector2(0.006, 0.08), &"zz_pistol": Vector2(0.001, 0.0778),
	&"zz_shotgun": Vector2(0.002, 0.051), &"zz_smg": Vector2(-0.003, 0.1655), &"zz_revolver": Vector2(-0.0005, 0.0775),
	&"zz_mp5": Vector2(0.0, 0.17), &"zz_spas": Vector2(0.004, 0.1715), &"zz_lmg": Vector2(0.0, 0.212),
	&"zz_dmr": Vector2(-0.0085, 0.106), &"zz_m79": Vector2(0.0025, 0.13), &"zz_ak": Vector2(0.011, 0.09),
	&"zz_scar": Vector2(-0.007, 0.007), &"zz_bren": Vector2(-0.009, 0.192), &"zz_glock": Vector2(0.003, 0.048),
	&"zz_deagle": Vector2(0.0, 0.0605), &"zz_p90": Vector2(0.0, 0.132), &"zz_aa12": Vector2(-0.013, 0.092),
	&"zz_rpg": Vector2(-0.01, 0.07),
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
			var model := packed.instantiate() as Node3D
			_filter_anisotropic(model, entry.get("finish", {}) as Dictionary)
			return model
		GSLog.warn(CHANNEL, "model %s will not load; drawing the placeholder" % path)
	return _placeholder(id)


## Samples every textured surface of [param model] anisotropically. A handguard seen edge-on from the shoulder
## speckled under plain mipmapping (its normal and metal maps alias at that angle; judged zz_m4 inspect). A row's
## `finish` softens a fine normal map (`normal_scale`): still read as grey speckle at full depth (zz_m4 r6 inspect D7). `tint` darkens a named material's base colour (1 is as authored).
## `paint` repaints UV rects of the base colour texture, `on` one named material or all (see [method _painted]).
static func _filter_anisotropic(model: Node3D, finish: Dictionary) -> void:
	var bumps := float(finish.get("normal_scale", 1.0))
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat != null:
				mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
				if mat.normal_enabled:
					mat.normal_scale = bumps
				# A flat roughness and metal on a busy handguard: its per-texel maps glittered at range (zz_m4 r7 inspect D5).
				if finish.has("roughness"):
					mat.roughness_texture = null
					mat.roughness = float(finish["roughness"])
				if finish.has("metallic"):
					mat.metallic_texture = null
					mat.metallic = float(finish["metallic"])
				# Set, not multiplied: the material is shared by every instance of the model.
				var tint: Dictionary = finish.get("tint", {})
				if tint.has(mat.resource_name):
					var v := float(tint[mat.resource_name])
					mat.albedo_color = Color(v, v, v)
				# Once per material: the decompress and the pixel loop are a load cost, not one per instance.
				if finish.has("paint") and mat.albedo_texture != null and not mat.has_meta(&"zz_painted"):
					var painted := _painted(mat.albedo_texture, mat.resource_name, finish["paint"] as Array)
					if painted != null:
						mat.albedo_texture = painted
						mat.set_meta(&"zz_painted", true)


## A copy of [param texture] with each `uv` rect of [param paint] repainted: `fill` replaces the colour, `cap` scales any
## brighter texel down to that luminance and leaves the darker ones. Null when nothing is meant for [param material] or the
## pixels cannot be read.
static func _painted(texture: Texture2D, material: String, paint: Array) -> ImageTexture:
	var wanted := paint.filter(func(e: Dictionary) -> bool: return String(e.get("on", material)) == material)
	if wanted.is_empty():
		return null
	var image := texture.get_image()
	if image == null or (image.is_compressed() and image.decompress() != OK):
		GSLog.warn(CHANNEL, "cannot repaint %s; left as authored" % texture.resource_path)
		return null
	image.clear_mipmaps()
	var size := Vector2(image.get_size())
	for entry: Dictionary in wanted:
		var uv: Rect2 = entry["uv"]
		var rect := Rect2i(Vector2i((uv.position * size).floor()), Vector2i((uv.size * size).ceil()))
		rect = rect.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
		if entry.has("fill"):
			image.fill_rect(rect, entry["fill"] as Color)
			continue
		var cap := float(entry["cap"])
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				var texel := image.get_pixel(x, y)
				var light := texel.get_luminance()
				if light > cap:
					var k := cap / light
					image.set_pixel(x, y, Color(texel.r * k, texel.g * k, texel.b * k, texel.a))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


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
	var inst := first_mesh(model)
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
	out[&"slide"] = [node, node.position, to_model(inst, model).basis.inverse()]
	return out


## [param node]'s transform in [param model]'s frame (the glb's own nodes between them, often a rotated root).
static func to_model(node: Node, model: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != model.get_parent():
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf


## The model's first MeshInstance3D, depth first (the glb's one mesh).
static func first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D:
		return n
	for c in n.get_children():
		var m := first_mesh(c)
		if m != null:
			return m
	return null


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
		if SIGHTS.has(id):
			out["sight_at"] = SIGHTS[id]
	out.merge(row.get("view", {}) as Dictionary, true)
	return out


## Third-person size of a small gun, which a hand hides at life size; the first-person hands keep life size (`hands_life`).
const THIRD_PERSON_SCALE := {&"zz_pistol": 1.3, &"zz_smg": 1.05}
## Third-person size by style where a weapon has no entry, on top of the figure's hand (the stock figure's is 1.7): a life-size rifle looked a toy in its hands (zz_m4 r11-r15), 1.45 is longer than the figure is tall (r16),
## and 1.15 dragged its butt at the boots when slung (r19). 0.9 read as giant (70% of the figure's height, r6 inspect D3); 0.7 read as a stub from behind (r7 inspect D2): 0.8 makes it 1.15 m.
## Sniper and smg keep their old ratio to it, unjudged.
const THIRD_PERSON_STYLE_SCALE := {"rifle": 0.8, "sniper": 0.93, "smg": 0.83, "pistol": 1.3, "melee": 1.0, "throw": 1.05}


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
		var sight: Vector3 = measures(id).get("sight", Vector3.ZERO)
		var at: Vector2 = SIGHTS.get(id, Vector2(sight.x, sight.y))
		_aims[id] = _aim_of(Vector3(at.x, at.y, sight.z))
	return _aims[id]


## Which reload a gun plays: the class its handling belongs to (rifle-like `gun` unless listed). A profile may set
## `extra: view: reload: <revolver|smg|tube|bolt|pistol|dmr|breech|gun>` to change it, layered like every other view key.
## `breech` (a launcher loaded a round at a time) plays the gun's keys but has no magazine to drop.
const RELOAD_CLASS := {
	&"zz_revolver": &"revolver", &"zz_smg": &"smg", &"zz_mp5": &"smg", &"zz_p90": &"smg",
	&"zz_shotgun": &"tube", &"zz_spas": &"tube", &"zz_sniper": &"bolt", &"zz_hunting": &"bolt",
	&"zz_pistol": &"pistol", &"zz_glock": &"pistol", &"zz_deagle": &"pistol", &"zz_dmr": &"dmr",
	&"zz_m79": &"breech", &"zz_rpg": &"breech",
}
## The reload classes fed without a detachable magazine: no cut-out, no dropped or inserted magazine (judged zz_m4 r18:
## the M79 dropped a box magazine it never had).
const NO_MAGAZINE: Array[StringName] = [&"revolver", &"tube", &"bolt", &"breech"]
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
## [constant SIGHT_DROP] to the window's middle. The aim takes its depth, and its x and y only for a gun
## [constant SIGHTS] leaves out (tools/measure_sights.gd).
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
## mesh (the socket is the magazine's lowest point, so the top is one length above it); empty for a gun with none ([constant NO_MAGAZINE]).
static func magazine_of(id: StringName) -> Dictionary:
	if not TABLE.has(id) or reload_class_of(id) in NO_MAGAZINE:
		return {}
	var foot: Vector3 = socket_points(id).get("magazine", Vector3.ZERO)
	if foot == Vector3.ZERO:
		return {}
	var big := motion_of(id) == &"gun" and String(TABLE[id].get("style", "")) != "pistol"
	var size := Vector3(0.026, 0.11, 0.04) if big else Vector3(0.022, 0.08, 0.03)
	var spec: Dictionary = TABLE[id].get("magazine", {})
	if spec.has("box"):
		var box: AABB = spec["box"]
		return {"well": Vector3(0.0, box.end.y, box.get_center().z), "size": box.size}
	size = spec.get("size", size)
	# A built magazine stands on its own foot, raked with the grip: its mouth is up and forward of that.
	var lean := Basis(Vector3.RIGHT, -deg_to_rad(float(spec.get("rake", 0.0))))
	return {"well": spec.get("foot", foot) + lean * Vector3(0.0, size.y, 0.0), "size": size}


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
