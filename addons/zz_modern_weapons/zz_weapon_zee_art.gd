class_name ZzWeaponZeeArt
extends RefCounted

## The pack's own art as zee-gs-weapons' `ZeeWeaponArt` resources, for a host (game-zombie-zone) that draws its weapons with zee's rig: [method build] backs `ZzSpawnProvider.weapon_art()`.
## This pack may not require zee, so no zee class is named here: each is looked up by its global name when called, and without zee the answer is empty (the pack draws itself with [ZzViewModel] / [ZzWorldModel]).
## The model, muzzle, third-person size and hold come from [method ZzSpawnProvider.art_rows]; zee's table only lends the arm pose and the reload keys of a similar weapon.

## The sprint carry of every weapon, as an offset from the hip hold: in, up and away from the eye. zee's own carries
## lower the weapon and pull it closer, which puts most of these models under the screen.
const SPRINT_CARRY := Vector3(-0.08, 0.025, -0.30)
## A weapon whose own bulk still fills the view from [constant SPRINT_CARRY] is carried lower.
const SPRINT_CARRY_OF := {&"zz_m79": Vector3(-0.08, -0.04, -0.30)}
## Weapon ids that carry a heavy launcher's pose; every other gun is picked by its art style.
const LAUNCHERS: Array[StringName] = [&"zz_m79", &"zz_rpg"]

## style -> the zee table factory whose pose and reload the weapon borrows.
const BASE_BY_STYLE := {
	"pistol": &"pistol", "smg": &"smg", "rifle": &"rifle", "sniper": &"marksman", "melee": &"knife", "throw": &"frag",
}

## How much of zee's launcher reload swing (lift and turn) ours play: at full swing the tube covered over a third of the view.
const LAUNCHER_RELOAD_SWING := 0.4

## How far ahead of the eye an aimed gun's back end stays (metres). Zee holds a gun off the near plane only when it finds
## the model's own sight; the others put their stock through the eye and filled the screen.
const AIM_CLEAR := 0.20
## Guns that need more room than that: a rear cone or an open drum right behind the sight.
const AIM_CLEAR_OF := {&"zz_rpg": 0.60, &"zz_revolver": 0.34, &"zz_shotgun": 0.36}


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
			art.set(&"sprint_offset", SPRINT_CARRY_OF.get(id, SPRINT_CARRY))
			if ZzWeaponArt.motion_of(id) == &"gun":
				_clear_the_eye(art, id)
			if LAUNCHERS.has(id):
				# zee's launcher pose holds the tube at head height, inside these survivors' heads.
				art.set(&"pose", &"rifle")
				var swing: Dictionary = (art.get(&"reload") as Dictionary).duplicate()
				swing["gun_scale"] = LAUNCHER_RELOAD_SWING
				art.set(&"reload", swing)
		out.append(art)

	return out


## Moves [param art]'s aim hold straight out until the gun's back end is [constant AIM_CLEAR] (or its own
## [constant AIM_CLEAR_OF]) ahead of the eye. The eye
## relief grows by the same amount, so the sight stays on the axis and zee reads the same rear point.
static func _clear_the_eye(art: Resource, id: StringName) -> void:
	var row: Dictionary = ZzWeaponArt.TABLE[id]
	var hold: Vector3 = art.get(&"aim_offset")
	var back := (float(row["length"]) - float(row["muzzle"])) * float(art.get(&"view_scale"))
	var push := maxf(0.0, hold.z + back + float(AIM_CLEAR_OF.get(id, AIM_CLEAR)))
	art.set(&"aim_offset", hold + Vector3(0.0, 0.0, -push))
	art.set(&"aim_eye_relief", float(art.get(&"aim_eye_relief")) + push)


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
