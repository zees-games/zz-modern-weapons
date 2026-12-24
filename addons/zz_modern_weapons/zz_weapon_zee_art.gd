class_name ZzWeaponZeeArt
extends RefCounted

## The pack's own art as zee-gs-weapons' `ZeeWeaponArt` resources, for a host (game-zombie-zone) that draws its weapons with zee's rig: [method build] backs `ZzSpawnProvider.weapon_art()`.
## This pack may not require zee, so no zee class is named here: each is looked up by its global name when called, and without zee the answer is empty (the pack draws itself with [ZzViewModel] / [ZzWorldModel]).
## The model, muzzle, third-person size and hold come from [method ZzSpawnProvider.art_rows]; zee's table only lends the arm pose and the reload keys of a similar weapon.

## Weapon ids that carry a heavy launcher's pose; every other gun is picked by its art style.
## The sprint carry of a long gun and of a thrown thing, as an offset from the hip hold. zee's own carries drop a
## rifle 16 cm and pull it 16 cm toward the eye, which puts most of these models under the screen.
const GUN_SPRINT := Vector3(-0.04, -0.03, 0.02)
const THROWN_SPRINT := Vector3(0.0, -0.03, 0.02)
const LAUNCHERS: Array[StringName] = [&"zz_m79", &"zz_rpg"]

## style -> the zee table factory whose pose and reload the weapon borrows.
const BASE_BY_STYLE := {
	"pistol": &"pistol", "smg": &"smg", "rifle": &"rifle", "sniper": &"marksman", "melee": &"knife", "throw": &"frag",
}


## Where a melee weapon's grip sits in the first person, the way its blade points from there (up, leaning in toward the
## crosshair and away from the eye) and the length it is drawn at. zee's own melee carry leans the blade up and to the
## right, which put every one of ours off the screen with only the hand left in view.
const MELEE_GRIP := Vector3(0.15, -0.21, -0.55)
const MELEE_BLADE := Vector3(-0.26, 0.76, -0.60)
const MELEE_DRAWN_LENGTH := 0.55
const MELEE_SCALES := Vector2(0.55, 1.4)


## The first-person hold of a melee weapon [param length] metres long: `{offset, rotation, scale}` for zee's
## `view_offset`, `view_rotation` (degrees) and `view_scale`. [param orientation] is the art's, [param lean] its rotation
## now: the model is turned the shortest way onto [constant MELEE_BLADE], so its flat stays toward the eye.
static func melee_hold(orientation: Basis, lean: Vector3, length: float) -> Dictionary:
	var own := Basis.from_euler(lean * (PI / 180.0))
	var now := (orientation * own * Vector3.UP).normalized()
	var turn := Basis(Quaternion(now, MELEE_BLADE.normalized()))
	var rotation := (orientation.inverse() * turn * orientation * own).get_euler() * (180.0 / PI)
	var scale := clampf(MELEE_DRAWN_LENGTH / maxf(length, 0.01), MELEE_SCALES.x, MELEE_SCALES.y)
	return {"offset": MELEE_GRIP, "rotation": rotation, "scale": scale}


## One art per weapon id ([param dressed] false leaves zee's own gun under the id, which is what a bare stand-in shows), typed `Array[ZeeWeaponArt]` (zee's art source is typed), or an empty untyped array without zee.
static func build(dressed: bool = true) -> Array:
	var art_script := _global_script(&"ZeeWeaponArt")
	var table := _global_script(&"ZeeWeaponArtTable")
	var dress := _global_script(&"ZeeArtDress")
	var out: Array = []

	if art_script == null or table == null or dress == null:
		return out

	out = Array([], TYPE_OBJECT, &"Resource", art_script)
	var rows := ZzSpawnProvider.art_rows()

	for id: StringName in ZzWeaponIds.all():
		var art: Resource = table.call(_base_of(id))
		art.set(&"id", id)
		if dressed:
			dress.call(&"apply", art, rows.get(id, {}))
			art.set(&"sockets", sockets_of(id))
			_own_magazine(art, id)
			if str(rows.get(id, {}).get("motion", "")) == "melee":
				var hold := melee_hold(art.call(&"orientation"), art.get(&"view_rotation"), float(ZzWeaponArt.TABLE[id]["length"]))
				art.set(&"view_offset", hold["offset"])
				art.set(&"view_rotation", hold["rotation"])
				art.set(&"view_scale", hold["scale"])
			elif _base_of(id) != &"pistol":
				art.set(&"sprint_offset", THROWN_SPRINT if _base_of(id) == &"frag" else GUN_SPRINT)
		out.append(art)

	return out


## The reload part that is [param id]'s own magazine ([method reload_part]).
static func magazine_part_of(id: StringName) -> StringName:
	return StringName("%s_magazine" % id)


## zee's reload part builder for a `<id>_magazine`: the gun's cut magazine at real size, standing on its foot (+Y up, the
## way zee's parts stand). Null when the gun has no magazine to cut.
static func reload_part(part: StringName) -> Node3D:
	var mesh := ZzMagazineCut.loose_magazine(StringName(String(part).trim_suffix("_magazine")))
	if mesh == null:
		return null
	var root := Node3D.new()
	var body := MeshInstance3D.new()
	body.mesh = mesh
	body.position.y = -mesh.get_aabb().position.y
	root.add_child(body)
	return root


## Has zee reload [param art] with the gun's own magazine instead of its grey box, for every magazine-fed gun. `reload.part` rather than `magazine_part`, which would also seat a second one in the gun.
## A zee without the registry (API below 23) keeps its box.
static func _own_magazine(art: Resource, id: StringName) -> void:
	var view := _global_script(&"ZeeViewModel")
	if view == null or not view.has_method(&"register_reload_part") or ZzWeaponArt.magazine_of(id).is_empty():
		return
	var part := magazine_part_of(id)
	view.call(&"register_reload_part", part, reload_part)
	var reload: Dictionary = (art.get(&"reload") as Dictionary).duplicate()
	reload["part"] = String(part)
	art.set(&"reload", reload)


## [method ZzWeaponArt.socket_points] as zee's `sockets` (mount -> Transform3D in model space); our attachment models are sized for our guns, so no scale.
static func sockets_of(id: StringName) -> Dictionary:
	var out := {}
	var points := ZzWeaponArt.socket_points(id)
	for mount: String in points:
		if mount == "grip":
			continue
		out[StringName(mount)] = Transform3D(Basis.IDENTITY, points[mount])
	return out


## zee's attachment art entry for one of our attachment ids (`{path, hides, aim, zoom}`), or empty for an id that is not ours.
## A host registers it with `ZeeAttachmentArt.add_source` so zee's rig draws our parts.
static func attachment_art(id: StringName) -> Dictionary:
	var row: Dictionary = ZzAttachmentPack.defaults().get(id, {})
	if row.is_empty():
		return {}
	var out := {"path": str(row["model"]), "hides": []}
	if str(row.get("mount", "")) == "optic":
		var scoped := str(row.get("tags_added", "")).contains("scoped")
		out["aim"] = &"scoped" if scoped else &"glass"
		var params: Dictionary = row.get("params", {})
		if params.has("optic_zoom"):
			out["zoom"] = float(params["optic_zoom"])
	return out


static func _base_of(id: StringName) -> StringName:
	if LAUNCHERS.has(id):
		return &"launcher"

	var style := String(ZzWeaponArt.TABLE[id].get("style", "rifle")) if ZzWeaponArt.TABLE.has(id) else "rifle"
	return BASE_BY_STYLE.get(style, &"rifle")


## A global class's script by name, or null when its addon is not installed.
static func _global_script(name: StringName) -> Script:
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if StringName(entry.get("class", "")) == name:
			return load(str(entry["path"])) as Script

	return null
