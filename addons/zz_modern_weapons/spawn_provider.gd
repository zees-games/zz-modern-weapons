class_name ZzSpawnProvider
extends RefCounted

## What a host's spawn menu lists for this pack: [method spawn_entries] returns one dictionary per row,
## [code]{category, id, name, icon, kind, spawn, cfg_hint}[/code]. [code]spawn[/code] is data for the host's
## weapon-giving path; the pack puts nothing in the world itself.

const CATEGORY := "Weapons"


## The contract game-zombie-zone's zz_packs.gd reads by path: a "weapon" row is handed out only if its
## spawn.weapon (or weapon_id, or the row id) is one of these ids. [param types] replaces this pack's own
## damage entry per id.
# hot-script: rules runs at load, on an event or for tools. Per-tick work here: WRITE IT IN RUST.
static func weapon_defs(types: Dictionary = {}) -> Array[GSWeaponDef]:
	var table := ZzWeaponDamage.table()
	for key in types:
		table[StringName(key)] = types[key]
	return ZzWeaponPack.weapons(table)


## [method weapon_defs] rebuilt over a host's live profile edits ([param layer]: id -> {path: value}).
static func weapon_defs_with(layer: Dictionary, types: Dictionary = {}) -> Array[GSWeaponDef]:
	var table := ZzWeaponDamage.table()
	for key in types:
		table[StringName(key)] = types[key]
	return ZzWeaponPack.weapons(table, ZzWeaponConfig.load_all("", PackedStringArray(), layer))


## The pack's own models as zee's art resources, one per weapon id (the optional hook zz_packs.gd and zee's `ZeePackSource` call).
## Empty when zee-gs-weapons is not installed: this pack names none of its classes, see [ZzWeaponZeeArt].
# hot-script: rules runs once at load or setup: called by the game packs at registration. Per-tick work here: WRITE IT IN RUST.
static func weapon_art() -> Array:
	return ZzWeaponZeeArt.build()


## The attachment catalogue a host hands its arsenal (`GSWeaponArsenal.attachments`): the profiles, else the built-in rows.
static func attachments() -> GSWeaponAttachments:
	return ZzAttachmentPack.catalogue()


## zee's attachment art entry for [param id] (`{path, hides, aim, zoom}`), empty when the id is not this pack's; see [ZzWeaponZeeArt].
static func attachment_art(id: StringName) -> Dictionary:
	return ZzWeaponZeeArt.attachment_art(id)


## A host that mounts the pack calls this with the mount directory ("" when the addon is linked into res://addons).
static func set_pack_root(root: String) -> void:
	ZzWeaponArt.set_pack_root(root)


## Every weapon id's model scene as a path, for a host or a test that wants the glb without a rig.
static func model_paths() -> Dictionary:
	var out := {}
	for id: StringName in ZzWeaponIds.all():
		out[id] = ZzWeaponArt.asset_dir().path_join(String(ZzWeaponArt.TABLE[id]["model"]))
	return out


## What a host needs to draw each weapon with its own rig, as plain data (no class of another addon is named here):
## id -> {model, muzzle, motion, view: {hold, aim, zoom, support, ...}}. `model` is "" for a weapon still on a placeholder;
## the glb has its origin at the grip and its muzzle toward -Z.
# hot-script: rules runs at load, on an event or for tools. Per-tick work here: WRITE IT IN RUST.
static func art_rows() -> Dictionary:
	var out := {}
	for id: StringName in ZzWeaponArt.TABLE:
		var model := "" if ZzWeaponArt.is_placeholder(id) else ZzWeaponArt.asset_dir().path_join(String(ZzWeaponArt.TABLE[id]["model"]))
		out[id] = {"model": model, "muzzle": ZzWeaponArt.muzzle_distance(id), "motion": ZzWeaponArt.motion_of(id), "view": _view(id)}
		if ZzWeaponArt.third_person_scale(id) != 1.0:
			out[id]["world_scale"] = ZzWeaponArt.third_person_scale(id)
			out[id]["hands_life"] = 1.0
		var style := reload_style(id)
		if style != &"":
			out[id]["reload"] = {"style": String(style)}
		if id == &"zz_rpg":
			# A rocket down the muzzle; the host's default for a launcher is a grenade and its case.
			out[id]["reload"].merge({"round": "rocket", "eject": "none"})
	return out


## The reload a host's rig should play, where the borrowed base would play the wrong one, else &"": a shotgun loaded
## a shell at a time is a tube reload (its base, a rifle, swung a magazine out and the arsenal cut it mid-swing), and
## a revolver swings out its cylinder (its base, a pistol, held a box magazine to it), and a breech launcher is loaded a
## round at a time (with no style the host's hand carried a shotgun shell). A tube-class gun fed from a box (the AA-12) keeps the base's magazine reload.
# hot-script: rules runs when a weapon, its art or its effects are built, picked or used. Per-tick work here: WRITE IT IN RUST.
static func reload_style(id: StringName) -> StringName:
	var kind := ZzWeaponArt.reload_class_of(id)
	if kind == &"revolver":
		return &"revolver"
	if kind == &"breech":
		return &"launcher"
	if kind != &"tube":
		return &""
	var row: Dictionary = ZzWeaponConfig.defaults().get(String(ZzWeaponIds.short_name(id)), {})
	return &"tube" if row.has("reload_start_seconds") else &""


# hot-script: rules runs once at load or setup: called by the game packs at registration. Per-tick work here: WRITE IT IN RUST.
static func _view(id: StringName) -> Dictionary:
	var out := ZzWeaponArt.view_profile(id)
	out.merge(ZzWeaponConfig.view_overrides(ZzWeaponIds.short_name(id)), true)
	return out


## Who made each weapon model, as plain rows {id, model, author, licence, url}: a host shows them wherever it credits art.
static func credits() -> Array[Dictionary]:
	return ZzWeaponCredits.rows()


## The one line CC-BY asks a host to show beside the art.
static func credits_line() -> String:
	return ZzWeaponCredits.line()


## The pack's 128px icon for a weapon id, or "" when the pack ships none.
static func _icon_path(id: StringName) -> String:
	var path := ZzWeaponArt.asset_dir().path_join("icons/%s.png" % String(id))
	return path if ResourceLoader.exists(path) else ""


static func spawn_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var defs := ZzWeaponPack.weapons()
	var order := {}
	for e: Dictionary in ZzWeaponConfig.menu_entries():
		order["zz_" + String(e["id"])] = int(e["sort"])
	defs.sort_custom(func(a: GSWeaponDef, b: GSWeaponDef) -> bool: return order.get(String(a.id), 99) < order.get(String(b.id), 99))
	for def in defs:
		var short := ZzWeaponIds.short_name(def.id)
		out.append({
			"category": CATEGORY,
			"id": String(def.id),
			"name": def.name_or_id(),
			"icon": _icon_path(def.id),
			"kind": "weapon",
			"spawn": {"weapon": String(def.id)},
			"cfg_hint": "cfg/addon/%s/weapon/%s.yml" % [ZzWeaponConfig.ADDON, short],
		})
	return out
