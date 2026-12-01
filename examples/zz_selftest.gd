extends "zz_selftest_audit.gd"

## The headless suite. Counts sections entered against finished and a total of checks, because a script error
## aborts a section after it announced itself. It cannot see how the weapons look: tools/screenshot.sh does.

const CHECKS := 882


func _ready() -> void:
	print("zz-modern-weapons self-test")
	print("===========================")
	_ids_and_pack()
	_numbers()
	_config()
	_profiles()
	_spawn_provider()
	_packs()
	_art()
	_weapon_art_hook()
	_arsenal_spread()
	_fire_bloom()
	_pose()
	_recoil_and_muzzle()
	_view_model()
	_animation_sets()
	_net_and_world()
	_workshop()
	_pack_cfg()
	_attachments()
	_attachment_view()
	await _finish()


func _weapon_art_hook() -> void:
	_begin("weapon_art hook")
	var paths := ZzSpawnProvider.model_paths()
	_check("model_paths names every weapon id", paths.size() == ZzWeaponIds.all().size())
	for id in ZzWeaponIds.all():
		var scene := load(String(paths.get(id, ""))) as PackedScene
		var node := scene.instantiate() if scene != null else null
		_check_quiet("%s: its model path loads as a scene with a mesh" % id, node != null and not node.find_children("*", "MeshInstance3D", true, false).is_empty())
		if node != null:
			node.free()
	var art := ZzSpawnProvider.weapon_art()
	# zee-gs-weapons is not a dependency: without it the hook answers nothing, with it one art per id on this pack's models.
	var zee := ProjectSettings.get_global_class_list().any(func(e: Dictionary) -> bool: return e.get("class", "") == "ZeeWeaponArt")
	_check("without zee the hook is empty, with it one art per weapon id", art.size() == (ZzWeaponIds.all().size() if zee else 0))
	var ids_ok := true
	for a: Resource in art:
		ids_ok = ids_ok and paths.get(a.get(&"id"), "") == a.get(&"model_path")
	_check("every art carries the pack's model for its id", ids_ok)
	_end()


func _recoil_and_muzzle() -> void:
	_begin("recoil rows and muzzle points")
	var m4 := ZzWeaponPack.m4()
	var b := m4.tuning as GSWeaponBallistics
	_check("a rifle builds on a burst and recovers slower than a pistol", b.recoil_build > 0.0 and b.recoil_recovery < (ZzWeaponPack.pistol().tuning as GSWeaponBallistics).recoil_recovery)
	_check("a sniper does not build", (ZzWeaponPack.sniper().tuning as GSWeaponBallistics).recoil_build == 0.0)
	var near := true
	for id in ZzWeaponArt.TABLE:
		if ZzWeaponArt.motion_of(id) == &"gun" and not ZzWeaponArt.is_placeholder(id):
			near = near and absf(-ZzWeaponArt.muzzle_point(id).z - ZzWeaponArt.muzzle_distance(id)) < 0.02
	_check("every model's measured barrel tip matches the table's muzzle distance", near)
	_check("the VSS is suppressed and the M4 is not", ZzWeaponArt.is_suppressed(ZzWeaponIds.VSS) and not ZzWeaponArt.is_suppressed(ZzWeaponIds.M4))
	var pose := ZzModernWeaponPose.new()
	pose.set_weapon(ZzWeaponIds.M4)
	pose.follow_weapon(0.075, 4.5)
	_check("a fast gun's spring is stiffer than the default", pose.settle > 1.0)
	_end()


func _ids_and_pack() -> void:
	_begin("ids and the catalogue")
	var ids := ZzWeaponIds.all()
	_check("twenty-eight weapons are named", ids.size() == 28)
	var defs := ZzWeaponPack.weapons()
	_check("twenty-eight rows are built", defs.size() == 28)
	var cat := ZzWeaponPack.catalogue()
	var res := cat.validate()
	_check("the catalogue validates (%s)" % ("" if res.ok else res.error.message), res.ok)
	var seen := {}
	for def in defs:
		seen[def.id] = true
		_check_quiet("%s: validates alone" % def.id, def.validate().ok)
		_check_quiet("%s: authored at the pack's tick rate" % def.id, def.authored_tick_rate == ZzWeaponPack.TICK_RATE)
		_check_quiet("%s: has a name" % def.id, def.display_name != "")
		_check_quiet("%s: id is in the id list" % def.id, ids.has(def.id))
		_check_quiet("%s: has a tuning" % def.id, def.tuning != null)
	_check("no id appears twice", seen.size() == 28)
	_check("short name drops the prefix", ZzWeaponIds.short_name(ZzWeaponIds.M4) == "m4")
	_end()


func _numbers() -> void:
	_begin("default numbers")
	var by := {}
	for def in ZzWeaponPack.weapons():
		by[def.id] = def
	var m4: GSWeaponDef = by[ZzWeaponIds.M4]
	_check("m4 is automatic", m4.fire_mode == GSWeaponDef.Fire.AUTO)
	_check("m4 magazine is 30", m4.magazine == 30)
	_check("a box-fed gun reports a magazine well for the reload cue; a tube-fed one does not",
			not ZzWeaponArt.magazine_of(ZzWeaponIds.M4).is_empty() and ZzWeaponArt.magazine_of(ZzWeaponIds.SHOTGUN).is_empty())
	_check("the reported magazine hangs below its well", (ZzWeaponArt.magazine_of(ZzWeaponIds.M4).get("size", Vector3.ZERO) as Vector3).y > 0.0)
	_check("m4 interval is 800 rpm in ticks", m4.use_interval_ticks == ZzWeaponPack.rpm_ticks(800.0))
	var sniper: GSWeaponDef = by[ZzWeaponIds.SNIPER]
	_check("sniper is semi and scoped", sniper.fire_mode == GSWeaponDef.Fire.SEMI and sniper.has_tag(&"scoped"))
	_check("sniper hits harder than the m4", (sniper.tuning as GSWeaponBallistics).damage > (m4.tuning as GSWeaponBallistics).damage * 3.0)
	var sg: GSWeaponDef = by[ZzWeaponIds.SHOTGUN]
	_check("shotgun fires nine pellets", (sg.tuning as GSWeaponBallistics).pellets == 9)
	_check("shotgun reloads per round", sg.reload_per_round)
	var rows := ZzSpawnProvider.art_rows()
	_check("a shell-by-shell shotgun asks a host's rig for a tube reload, the box-fed AA-12 and the M4 do not",
		str((rows[ZzWeaponIds.SHOTGUN].get("reload", {}) as Dictionary).get("style", "")) == "tube"
		and not rows[ZzWeaponIds.AA12].has("reload") and not rows[ZzWeaponIds.M4].has("reload"))
	var knife: GSWeaponDef = by[ZzWeaponIds.KNIFE]
	_check("knife is melee with no magazine", knife.behaviour_path == ZzWeaponPack.MELEE and knife.magazine == 0 and not knife.uses_ammo())
	var frag: GSWeaponDef = by[ZzWeaponIds.FRAG]
	_check("frag is thrown and has a splash", frag.behaviour_path == ZzWeaponPack.THROWN and (frag.tuning as GSWeaponBallistics).splash_radius > 0.0)
	_check("frag fuse matches the cook", int(frag.params[&"fuse_ticks"]) == frag.charge_ticks)
	_check("rpm_ticks never returns zero", ZzWeaponPack.rpm_ticks(100000.0) >= 1)
	_check("rpm_ticks survives a zero rate", ZzWeaponPack.rpm_ticks(0.0) >= 1)
	_check("sec_ticks rounds", ZzWeaponPack.sec_ticks(1.0) == ZzWeaponPack.TICK_RATE)
	_end()


func _config() -> void:
	_begin("config")
	var d := ZzWeaponConfig.defaults()
	_check("defaults cover every weapon", d.size() == 28)

	# A temp directory with TWO files: both must be read, and the later name wins.
	var dir := OS.get_user_data_dir().path_join("zz_selftest_cfg")
	DirAccess.make_dir_recursive_absolute(dir)
	_write(dir.path_join("a.yml"), "m4:\n  damage: 41\n  magazine: 20\nsniper:\n  damage: 200\n")
	_write(dir.path_join("b.yaml"), "m4:\n  damage: 55\n  bogus_key: 1\nnot_a_gun:\n  damage: 1\nsmg:\n  damage: wrong\n")
	_write(dir.path_join("notes.txt"), "m4:\n  damage: 999\n")
	var loaded := ZzWeaponConfig.load_all(dir)
	_check("a later file wins a shared key", is_equal_approx(loaded["m4"]["damage"], 55.0))
	_check("a key only the earlier file sets survives", loaded["m4"]["magazine"] == 20)
	_check("a second weapon from the first file is read", is_equal_approx(loaded["sniper"]["damage"], 200.0))
	_check("a non-yml file is ignored", not is_equal_approx(loaded["m4"]["damage"], 999.0))
	_check("an unknown key is dropped", not (loaded["m4"] as Dictionary).has("bogus_key"))
	_check("an unknown weapon is dropped", not loaded.has("not_a_gun"))
	_check("a wrong type keeps the default", is_equal_approx(loaded["smg"]["damage"], float(d["smg"]["damage"])))
	_check("an untouched weapon keeps its defaults", loaded["pistol"] == d["pistol"])
	_check("magazine stays an int", typeof(loaded["m4"]["magazine"]) == TYPE_INT)

	var tuned := ZzWeaponPack.m4({}, loaded)
	_check("the pack builds from the loaded table: damage", is_equal_approx((tuned.tuning as GSWeaponBallistics).damage, 55.0))
	_check("the pack builds from the loaded table: magazine", tuned.magazine == 20)
	_check("a tuned row still validates", tuned.validate().ok)
	var partial := ZzWeaponPack.pistol({}, {"pistol": {"damage": 31.0}})
	_check("a partial table is filled from defaults", partial.magazine == 15 and is_equal_approx((partial.tuning as GSWeaponBallistics).damage, 31.0))

	_check("an empty directory is the defaults", ZzWeaponConfig.load_all(dir.path_join("missing")) == d)
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	DirAccess.remove_absolute(dir)

	_check("the shipped profiles build exactly the defaults", str(ZzWeaponConfig.load_all("", PackedStringArray(["res://cfg"]))) == str(d))
	_end()


func _root(name: String) -> String:
	return OS.get_temp_dir().path_join("zz_prof_%s_%d" % [name, Time.get_ticks_usec()])


func _profiles() -> void:
	_begin("weapon profiles")
	var d := ZzWeaponConfig.defaults()
	var roots := PackedStringArray(["res://cfg"])
	var set := ZzWeaponConfig.profile_set(roots)
	var ids := Array(GSWeaponProfiles.list_ids(set))
	var want: Array = ZzWeaponConfig.IDS.duplicate()
	want.sort()
	_check("list_ids finds the twenty-eight shipped profiles (%s)" % [ids], ids == want)
	var menu := ZzWeaponConfig.menu_entries(roots)
	_check("menu entries are in menu order", menu.size() == 28 and menu[0]["id"] == "m4" and menu[27]["id"] == "hunting")
	var cats := {}
	for m in menu:
		cats[m["id"]] = m["category"]
	_check("menu categories come from menu: keys", cats["knife"] == "melee" and cats["frag"] == "thrown" and cats["m4"] == "ranged")
	var same := 0
	for id in ZzWeaponConfig.IDS:
		var res := set.load_profile(id)
		if res.ok and _covers(GSWeaponProfiles.flat(res.value), d[id]):
			same += 1
	_check("every profile carries exactly the default row", same == 28)
	_check("profiles build exactly the default rows", str(ZzWeaponConfig.load_all("", roots)) == str(d))
	_check("no shipped profile fails", ZzWeaponConfig.errors.is_empty())
	var rebuilt := ZzWeaponPack.weapons({}, ZzWeaponConfig.load_all("", roots))
	var builtin := ZzWeaponPack.weapons({}, d)
	var identical := rebuilt.size() == builtin.size()
	for i in mini(rebuilt.size(), builtin.size()):
		identical = identical and rebuilt[i].describe() == builtin[i].describe()
	_check("the shipped profiles build the same eight definitions", identical)
	var in_sync := 0
	for id in ZzWeaponConfig.IDS:
		if FileAccess.get_file_as_string(ZzWeaponConfig.profile_path(id)) == ZzWeaponConfig.to_yaml(id):
			in_sync += 1
	_check("every shipped yml matches the defaults", in_sync == 28)
	_check("the old default.yml is migrated away", not FileAccess.file_exists("res://cfg/addons/zz_modern_weapons/default.yml"))
	var def_res := GSWeaponProfiles.load_def(set, "m4")
	_check("load_def fills the common fields", def_res.ok and def_res.value.magazine == 30 and def_res.value.reserve_max == 240)
	_check("load_def keeps the pack keys as params", def_res.ok and is_equal_approx(float(def_res.value.params["damage"]), 29.0))
	set.clear_cache()
	_profile_tiers(roots)
	_end()


func _profile_tiers(roots: PackedStringArray) -> void:
	var tmp := _root("tiers")
	_write(tmp.path_join("game/tg/weapon/m4.yml"), "extra:\n  damage: 41.0\n")
	_write(tmp.path_join("server/weapon/smg.yml"), "magazine: 50\n")
	ZzWeaponConfig.game = "tg"
	var tiered := ZzWeaponConfig.load_all("", PackedStringArray(["res://cfg", tmp]))
	ZzWeaponConfig.game = ""
	_check("the game tier overrides a pack key", is_equal_approx(float(tiered["m4"]["damage"]), 41.0))
	_check("and leaves the others", is_equal_approx(float(tiered["m4"]["rpm"]), 800.0) and tiered["m4"]["magazine"] == 30)
	_check("the server tier overrides a common key", tiered["smg"]["magazine"] == 50 and is_equal_approx(float(tiered["smg"]["damage"]), 18.0))
	var no_game := ZzWeaponConfig.load_all("", PackedStringArray(["res://cfg", tmp]))
	_check("another game does not see the game tier", is_equal_approx(float(no_game["m4"]["damage"]), 29.0))

	var s2 := ZzWeaponConfig.profile_set(roots)
	_check("m4 lists two upgrades", Array(GSWeaponProfiles.list_upgrades(s2, "m4")) == ["extended_mag", "hot_loads"])
	_check("shotgun lists one", Array(GSWeaponProfiles.list_upgrades(s2, "shotgun")) == ["choke"])
	_check("a flat weapon has none", GSWeaponProfiles.list_upgrades(s2, "pistol").is_empty())
	_check("the folder form has an upgrades child", Array(s2.child_kinds("m4")) == ["upgrades"])
	s2.clear_cache()
	var up := ZzWeaponConfig.upgraded("m4", ["extended_mag"], roots)
	_check("extended_mag adds ten rounds and costs 100", up.ok and up.value["values"]["magazine"] == 40 and up.value["cost"] == 100)
	var up2 := ZzWeaponConfig.upgraded("m4", ["extended_mag", "hot_loads"], roots)
	_check("hot_loads multiplies damage and adds kick", up2.ok and is_equal_approx(float(up2.value["values"]["damage"]), 31.9) and is_equal_approx(float(up2.value["values"]["recoil_pitch"]), 0.37))
	_check("costs add up", up2.ok and up2.value["cost"] == 250)
	var choke := ZzWeaponConfig.upgraded("shotgun", ["choke"], roots)
	_check("choke tightens the pattern and keeps pellets an int", choke.ok and choke.value["values"]["pellets"] == 8 and is_equal_approx(float(choke.value["values"]["spread"]), 2.94))
	_check("applying upgrades leaves the row alone", ZzWeaponConfig.load_all("", roots)["m4"]["magazine"] == 30)
	_check("hot_loads without the magazine is refused", not ZzWeaponConfig.upgraded("m4", ["hot_loads"], roots).ok)
	_check("a prerequisite must come first", not ZzWeaponConfig.upgraded("m4", ["hot_loads", "extended_mag"], roots).ok)
	_check("an upgrade applies once", not ZzWeaponConfig.upgraded("m4", ["extended_mag", "extended_mag"], roots).ok)
	_check("an unknown upgrade is refused", not ZzWeaponConfig.upgraded("m4", ["nope"], roots).ok)
	_check("an unknown weapon is refused", not ZzWeaponConfig.upgraded("laser", [], roots).ok)
	var bad_up := _root("badup")
	_write(bad_up.path_join("addons/zz_modern_weapons/weapon/pistol/pistol.yml"), "magazine: 15\n")
	_write(bad_up.path_join("addons/zz_modern_weapons/weapon/pistol/upgrades/ghost.yml"), "add:\n  nokey: 1\n")
	_write(bad_up.path_join("addons/zz_modern_weapons/weapon/pistol/upgrades/wrong.yml"), "set:\n  damage: \"lots\"\n")
	_check("an upgrade naming a missing key fails", not ZzWeaponConfig.upgraded("pistol", ["ghost"], PackedStringArray([bad_up])).ok)
	_check("an upgrade setting the wrong type fails", not ZzWeaponConfig.upgraded("pistol", ["wrong"], PackedStringArray([bad_up])).ok)

	var bad := _root("bad")
	var wd := bad.path_join("addons/zz_modern_weapons/weapon/")
	_write(wd + "pistol.yml", "extra: [unclosed\n  damage: {\n")
	_write(wd + "smg.yml", "bogus_key: 1\n")
	_write(wd + "knife.yml", "slot: 0\n")
	_write(wd + "frag.yml", "fire_mode: \"plasma\"\n")
	_write(wd + "m4.yml", "extra:\n  damage: 12.0\n")
	var broken := ZzWeaponConfig.load_all("", PackedStringArray([bad]))
	_check("four broken profiles are reported (%d)" % ZzWeaponConfig.errors.size(), ZzWeaponConfig.errors.size() == 4)
	_check("a broken profile keeps its default row", is_equal_approx(float(broken["pistol"]["damage"]), 24.0) and is_equal_approx(float(broken["smg"]["damage"]), 18.0))
	_check("and a good one beside it still loads", is_equal_approx(float(broken["m4"]["damage"]), 12.0))
	_write(wd + "ghost.yml", "extra:\n  damage: 1.0\n")
	_write(wd + "sniper.yml", "extra:\n  not_a_key: 1\n  damage: \"loud\"\n")
	var odd := ZzWeaponConfig.load_all("", PackedStringArray([bad]))
	_check("an unknown weapon profile is ignored", not odd.has("ghost"))
	_check("an unknown or mistyped extra key keeps the default", is_equal_approx(float(odd["sniper"]["damage"]), 125.0) and not odd["sniper"].has("not_a_key"))

	var old := _root("old")
	_write(old.path_join("old.yml"), "m4:\n  damage: 99.5\n  magazine: 20\n")
	var mixed_root := _root("mixed")
	_write(mixed_root.path_join("addons/zz_modern_weapons/weapon/m4.yml"), "extra:\n  damage: 70.0\n  rpm: 600.0\n")
	var mixed := ZzWeaponConfig.load_all(old, PackedStringArray([mixed_root]))
	_check("an old file still beats the profile", is_equal_approx(float(mixed["m4"]["damage"]), 99.5))
	_check("an old file's common keys apply", mixed["m4"]["magazine"] == 20)
	_check("and the rest comes from the profiles and defaults", is_equal_approx(float(mixed["m4"]["rpm"]), 600.0) and is_equal_approx(float(mixed["smg"]["damage"]), 18.0))
	_check("with no profiles the old file alone retunes", is_equal_approx(float(ZzWeaponConfig.load_all(old, PackedStringArray([tmp.path_join("none")]))["m4"]["damage"]), 99.5))
	ZzWeaponConfig.fallback_dir = old
	_check("fallback_dir is read when no directory is passed", is_equal_approx(float(ZzWeaponConfig.load_all("", PackedStringArray([tmp.path_join("none")]))["m4"]["damage"]), 99.5))
	ZzWeaponConfig.fallback_dir = ""


## Every key of [param b] is in [param a] with a numerically equal value.
func _covers(a: Dictionary, b: Dictionary) -> bool:
	for k in b:
		if not a.has(k) or not is_equal_approx(float(a[k]), float(b[k])):
			return false
	return true


func _spawn_provider() -> void:
	_begin("spawn provider")
	var entries := ZzSpawnProvider.spawn_entries()
	_check("one entry per weapon", entries.size() == 28)
	_audit_icons(entries)
	var ok := true
	for e in entries:
		for key in ["category", "id", "name", "icon", "kind", "spawn", "cfg_hint"]:
			if not e.has(key):
				ok = false
		if e.get("category") != "Weapons" or e.get("kind") != "weapon":
			ok = false
		if not (e.get("spawn") is Dictionary) or (e["spawn"] as Dictionary).get("weapon") != e.get("id"):
			ok = false
	_check("every entry has the contract's keys, category and kind", ok)
	_check("ids are the pack's ids", entries.map(func(e: Dictionary) -> String: return e["id"]) == ZzWeaponIds.all().map(func(i: StringName) -> String: return String(i)))
	_check("the cfg hint names the weapon's key", String(entries[0]["cfg_hint"]).contains("zz_modern_weapons") and String(entries[0]["cfg_hint"]).contains("m4"))
	_end()


## Loads the provider the way game-zombie-zone's game/zz_packs.gd does (by path, `script.new()`,
## `has_method`, `call`, then a source Callable on the script), so a change that breaks the
## contract fails here and not in a game that lists the weapons and refuses them.
func _packs() -> void:
	_begin("zz_packs contract")
	var path := "res://addons/zz_modern_weapons/spawn_provider.gd"
	_check("provider file found by path", ResourceLoader.exists(path) or FileAccess.file_exists(path))
	var script := load(path) as GDScript
	_check("provider loads and instantiates", script != null and script.can_instantiate())
	var provider: Object = script.new()
	_check("has spawn_entries", provider.has_method(&"spawn_entries"))
	_check("has weapon_defs", provider.has_method(&"weapon_defs"))
	var rows: Array = provider.call(&"spawn_entries")
	var defs: Array = provider.call(&"weapon_defs")
	var ids := PackedStringArray()
	for def: Variant in defs:
		_check_quiet("weapon_defs holds only GSWeaponDef", def is GSWeaponDef)
		if def is GSWeaponDef:
			ids.append(String(def.id))
	_check("one definition per weapon id", ids.size() == ZzWeaponIds.all().size())
	var types := {"zz_bullet": GSDamageType.new()}
	var via: Array = Callable(provider.get_script(), &"weapon_defs").call(types)
	_check("the source Callable returns the same set", via.size() == ids.size())
	var used := false
	for def: GSWeaponDef in via:
		if def.tuning != null and def.tuning.damage_type == types["zz_bullet"]:
			used = true
	_check("the game's damage type replaces the pack's own", used)
	var kept := 0
	for row: Variant in rows:
		var r: Dictionary = row
		var spawn: Dictionary = r.get("spawn", {})
		var wid := str(spawn.get("weapon", spawn.get("weapon_id", r.get("id", ""))))
		if ids.has(wid) or ids.has(str(r.get("id", ""))):
			kept += 1
	_check("every weapon row has a definition behind it", kept == rows.size() and kept == ids.size())
	_end()


func _art() -> void:
	_begin("art")
	for id in ZzWeaponIds.all():
		_check_quiet("%s: has an art row" % id, ZzWeaponArt.TABLE.has(id))
		var node := ZzWeaponArt.instantiate(id)
		_check_quiet("%s: builds a model" % id, node != null and node.get_child_count() > 0)
		if node != null:
			node.free()
		var length := float(ZzWeaponArt.TABLE[id]["length"])
		_check_quiet("%s: muzzle is inside the length" % id, ZzWeaponArt.muzzle_distance(id) <= length)
		_check_quiet("%s: the model's tip is toward -Z, at the table's muzzle" % id, _muzzle_forward(id))
	_check("an unknown id draws nothing", ZzWeaponArt.instantiate(&"nope") == null)
	_check("an unknown id has a zero muzzle", ZzWeaponArt.muzzle_distance(&"nope") == 0.0)
	_check("every weapon has a vendored model", ZzWeaponIds.all().all(func(i: StringName) -> bool: return not ZzWeaponArt.is_placeholder(i)))
	var stale_measures: PackedStringArray = []
	for id: StringName in ZzWeaponArt.TABLE:
		if not ZzWeaponArt.is_placeholder(id) and not _same(ZzWeaponArt.measure(id), ZzWeaponArt.BAKED.MEASURES.get(id, {})):
			stale_measures.append(str(id))
	_check("the baked model measurements match the models (else run tools/bake_measures.gd) %s" % stale_measures, stale_measures.is_empty())
	var vss := ZzWeaponArt.instantiate(ZzWeaponIds.VSS)
	var vbox := (vss.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.get_aabb()
	_check("vss: muzzle toward -Z at the declared distance, grip at the origin", absf(-vbox.position.z - 0.57) < 0.02 and vbox.end.z > 0.2 and vbox.position.y < 0 and vbox.end.y > 0)
	_check("vss: a real model, one material, at most 9.5k triangles", vss.find_children("*", "MeshInstance3D", true, false).size() == 1 and (vss.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.surface_get_array_index_len(0) / 3 <= 9500)
	vss.free()
	var credits := FileAccess.get_file_as_string("res://CREDITS.md")
	_check("CREDITS.md exists", credits != "")
	for id in ZzWeaponIds.all():
		_check_quiet("CREDITS.md mentions %s" % id, credits.contains(String(id)))
	for id in ZzWeaponIds.all():
		var row: Array = ZzWeaponCredits.TABLE.get(id, [])
		_check_quiet("%s: credited with an author, a free licence and a url that CREDITS.md repeats" % id,
			row.size() == 4 and String(row[1]) != "" and (String(row[2]).begins_with("CC-BY") or String(row[2]).begins_with("CC0")) and credits.contains(String(row[3])))
	var line := ZzWeaponCredits.line()
	_check("the credits line names the CC-BY authors and the licence", line.contains("CC-BY 4.0") and line.contains("quick_loop") and line.contains("Tactical_Beard") and not line.contains("Ulan"))
	var sky := ZzReflectionSource.sky_environment()
	_check("the pack's sky environment reflects its sky", sky.sky != null and sky.reflected_light_source == Environment.REFLECTION_SOURCE_SKY)
	var host := Node3D.new()
	var probe := ZzReflectionSource.attach_probe(host)
	_check("a reflection probe hangs on the view model host and captures once", probe.get_parent() == host and probe.update_mode == ReflectionProbe.UPDATE_ONCE)
	host.free()
	_end()

class FakeNet:
	extends RefCounted
	var net_fire_seq := 0
	var net_fire_kind := 0
	var net_reloading := false
	var net_switching := false
	var net_pose := 0


func _pose() -> void:
	_begin("procedural pose")
	for id in ZzWeaponIds.all():
		var prof := ZzWeaponArt.view_profile(id)
		for key in ["hold", "aim", "support", "kick", "back", "zoom"]:
			_check_quiet("%s: view profile has %s" % [id, key], prof.has(key))
	var rifle := ZzModernWeaponPose.new()
	rifle.set_weapon(ZzWeaponIds.M4)
	rifle.advance(1.0)
	_check("a rested pose is within a centimetre of the hold", rifle.offset().origin.length() < 0.012)
	rifle.draw(0.4)
	_check("a draw starts well below the hold", rifle.offset().origin.y < -0.2)
	for i in 40:
		rifle.advance(0.02)
	_check("a draw ends at rest", not rifle.is_drawing() and rifle.offset().origin.length() < 0.012)
	rifle.fire(1.0)
	var peak := 0.0
	for i in 12:
		rifle.advance(1.0 / 60.0)
		peak = maxf(peak, rifle.kick_amount())
	_check("a shot kicks the muzzle up", peak > 0.1)
	for i in 120:
		rifle.advance(1.0 / 60.0)
	_check("the kick settles", rifle.kick_amount() < 0.01)
	var held := 0.0
	for i in 60 * 30:
		if i % 5 == 0:
			rifle.fire(1.0)
		rifle.advance(1.0 / 60.0)
		held = maxf(held, rifle.kick_amount())
	_check("thirty seconds of held fire never exceeds the kick limit", held <= 1.0 and rifle.offset().origin.is_finite())
	var slow := ZzModernWeaponPose.new()
	var fast := ZzModernWeaponPose.new()
	slow.set_weapon(ZzWeaponIds.M4)
	fast.set_weapon(ZzWeaponIds.M4)
	slow.advance(1.0)
	fast.advance(1.0)
	slow.fire(1.0)
	fast.fire(1.0)
	var peak_slow := 0.0
	var peak_fast := 0.0
	for i in 30:
		slow.advance(1.0 / 30.0)
		peak_slow = maxf(peak_slow, slow.kick_amount())
	for i in 144:
		fast.advance(1.0 / 144.0)
		peak_fast = maxf(peak_fast, fast.kick_amount())
	_check("the kick is the same size at 30 and at 144 fps", absf(peak_slow - peak_fast) < 0.15 * peak_fast)
	rifle.start_reload(1.0)
	var rolled := 0.0
	for i in 30:
		rifle.advance(1.0 / 60.0)
		rolled = maxf(rolled, absf(rifle.offset().basis.get_euler().z))
	_check("a reload rolls the gun onto its side", rolled > 0.5)
	for i in 80:
		rifle.advance(1.0 / 60.0)
	_check("a reload ends at rest", not rifle.is_reloading() and rifle.offset().origin.length() < 0.012)
	var every_reload := true
	var every_rest := true
	for gid: StringName in ZzWeaponArt.TABLE:
		if ZzWeaponArt.motion_of(gid) != &"gun":
			continue
		var gk := ZzModernWeaponPose.reload_keys_for(gid)
		every_reload = every_reload and gk.size() >= 5
		every_rest = every_rest and (gk[0][1] as Vector3).length() == 0.0 and (gk[-1][1] as Vector3).length() == 0.0 and (gk[-1][2] as Vector3).length() == 0.0
	_check("every gun resolves to a reload animation", every_reload)
	_check("every gun's reload starts and ends at rest", every_rest)
	_check("a revolver, an smg and a shotgun reload differently", ZzModernWeaponPose.reload_keys_for(&"zz_revolver") != ZzModernWeaponPose.reload_keys_for(&"zz_smg") and ZzModernWeaponPose.reload_keys_for(&"zz_shotgun") != ZzModernWeaponPose.reload_keys_for(&"zz_m4"))
	var kp := ZzModernWeaponPose.reload_keys_for(&"zz_glock")
	_check("the pistols share a pistol reload that differs from the rifle's", kp == ZzModernWeaponPose.reload_keys_for(&"zz_deagle") and kp != ZzModernWeaponPose.reload_keys_for(&"zz_m4"))
	_check("the dmr has its own reload", ZzModernWeaponPose.reload_keys_for(&"zz_dmr") != ZzModernWeaponPose.reload_keys_for(&"zz_m4") and ZzModernWeaponPose.reload_keys_for(&"zz_dmr") != kp)
	_check("pistol and dmr classes resolve", ZzWeaponArt.reload_class_of(&"zz_deagle") == &"pistol" and ZzWeaponArt.reload_class_of(&"zz_dmr") == &"dmr")
	ZzWeaponArt._reload_classes[&"zz_ak"] = &"pistol"
	_check("a reload class override picks the pistol keys", ZzModernWeaponPose.reload_keys_for(&"zz_ak") == kp)
	ZzWeaponArt._reload_classes.erase(&"zz_ak")
	var sniper := ZzModernWeaponPose.new()
	sniper.set_weapon(ZzWeaponIds.SNIPER)
	var hip := sniper.hold()
	sniper.set_aim(true)
	for i in 30:
		sniper.advance(1.0 / 60.0)
	_check("aiming moves the weapon to the sight line", sniper.hold().distance_to(hip) > 0.03 and sniper.aim_amount() == 1.0)
	_check("a sniper zooms when aimed", sniper.fov_scale() < 0.5)
	var knife := ZzModernWeaponPose.new()
	knife.set_weapon(ZzWeaponIds.KNIFE)
	knife.set_aim(true)
	knife.advance(1.0)
	_check("a knife does not aim", knife.fov_scale() == 1.0)
	knife.fire(1.0)
	knife.advance(0.12)
	_check("a knife swings instead of kicking", knife.is_acting() and knife.offset().origin.length() > 0.02)
	var nan := ZzModernWeaponPose.new()
	nan.set_weapon(ZzWeaponIds.PISTOL)
	nan.advance(NAN, NAN)
	nan.advance(0.016, INF)
	_check("a NaN delta or speed leaves a finite pose", nan.offset().origin.is_finite() and nan.offset().basis.is_finite())
	_check("malformed keys sample as rest", ZzModernWeaponPose.sample_keys([], 0.5)[0] == Vector3.ZERO and ZzModernWeaponPose.sample_keys([[0.0, Vector3.ONE, Vector3.ONE]], 0.5)[1] == Vector3.ZERO)
	_end()


func _animation_sets() -> void:
	_begin("animation sets")
	var defs := {}
	for d in ZzWeaponPack.weapons():
		defs[d.id] = d
	var broken: PackedStringArray = []
	var flat: PackedStringArray = []
	var unbuilt: PackedStringArray = []
	var no_bolt: PackedStringArray = []
	var stray: PackedStringArray = []
	for id in ZzWeaponIds.all():
		var def: GSWeaponDef = defs.get(id)
		var side := ZzAnimBake.new().bake(self, id, def)
		if side.is_empty():
			unbuilt.append(String(id))
			continue
		var names: PackedStringArray = []
		for c: Dictionary in side.clips:
			names.append(String(c.name))
			var v: Array = (c.tracks[0] as Dictionary).values
			if int(c.frames) < 2 or v.size() != int(c.frames) * 7:
				broken.append("%s/%s" % [id, c.name])
			elif c.name != "idle" and _span(v) < 0.002:
				flat.append("%s/%s" % [id, c.name])
		for c: Dictionary in side.clips:
			if ZzWeaponArt.slide_travel(id) > 0.0 and (c.tracks as Array).size() != 2:
				no_bolt.append("%s/%s" % [id, c.name])
			elif ZzWeaponArt.slide_travel(id) <= 0.0 and (c.tracks as Array).size() != 1:
				stray.append("%s/%s" % [id, c.name])
			elif c.name == "fire" and ZzWeaponArt.slide_travel(id) > 0.0 and _span((c.tracks[1] as Dictionary).values) < 0.01:
				no_bolt.append("%s/fire slide still" % id)
		for need in ["fire", "draw", "inspect", "holster"]:
			if not names.has(need):
				broken.append("%s lacks %s" % [id, need])
		if def != null and def.uses_magazine() and def.reload_ticks > 0 and not names.has("reload"):
			broken.append("%s lacks reload" % id)
	_check("every weapon has a model the view model can bake", unbuilt.is_empty())
	_check("every clip of every weapon has frames and a full transform track: %s" % ", ".join(broken), broken.is_empty())
	_check("every clip of every weapon moves the weapon: %s" % ", ".join(flat), flat.is_empty())
	_check("a weapon with a slide part bakes its bolt track and moves it in fire: %s" % ", ".join(no_bolt), no_bolt.is_empty())
	_check("a weapon without a slide part bakes no bolt track: %s" % ", ".join(stray), stray.is_empty())
	var host_dir: String = ZzWeaponArt.asset_dir()
	ZzWeaponArt.set_pack_root("res://gs_cloud/gamemann/zz-modern-weapons/9.9.9")
	var mounted: String = ZzWeaponArt.asset_dir()
	ZzWeaponArt.set_pack_root("")
	_check("the art dir defaults to the host addon copy", host_dir == "res://addons/zz_modern_weapons/assets")
	_check("a Workshop mount redirects the art dir under the pack root", mounted == "res://gs_cloud/gamemann/zz-modern-weapons/9.9.9/addons/zz_modern_weapons/assets")
	_check("clearing the pack root restores the host dir", ZzWeaponArt.asset_dir() == host_dir)
	_end()


## The largest spread any of the seven channels of a baked transform track covers.
func _span(values: Array) -> float:
	var best := 0.0
	for ch in 7:
		var lo := INF
		var hi := -INF
		for i in range(ch, values.size(), 7):
			lo = minf(lo, float(values[i]))
			hi = maxf(hi, float(values[i]))
		best = maxf(best, hi - lo)
	return best


func _view_model() -> void:
	_begin("view model")
	var ars := _make_arsenal()
	ars.select(ZzWeaponIds.SLOT_PRIMARY, 0)
	var vm := ZzViewModel.new()
	vm.auto_process = false
	add_child(vm)
	vm.bind(ars)
	_check("bound to an arsenal it shows the current weapon", vm.has_model() and vm.weapon_id == ars.current_def().id)
	for id in ZzWeaponIds.all():
		vm.show_weapon(id, false)
		_check_quiet("%s: view model builds" % id, vm.has_model())
		_check_quiet("%s: muzzle is ahead of the grip (-Z)" % id, vm.muzzle().position.z <= 0.0)
	vm.show_weapon(ZzWeaponIds.M4, false)
	var shots := [0]
	vm.flashed.connect(func(_id: StringName) -> void: shots[0] += 1)
	var sounds: Array[StringName] = []
	vm.sound_requested.connect(func(kind: StringName, _id: StringName, _at: Vector3) -> void: sounds.append(kind))
	vm.show_tracers = false
	ars.used.emit(GSWeaponOutcome.of(GSWeaponOutcome.KIND_SHOT))
	_check("a use from the arsenal flashes the muzzle", shots[0] == 1 and vm.muzzle().get_node_or_null("MuzzleFlash") != null)
	_check("a use asks for a fire sound", sounds.has(ZzWeaponSound.FIRE))
	vm.step(0.016)
	_check("the kick moves the weapon", vm.pose.kick_amount() > 0.0)
	var drift: PackedStringArray = []
	var unrested: PackedStringArray = []
	for slot_def in ZzWeaponPack.weapons():
		if not slot_def.uses_magazine() or slot_def.reload_ticks <= 0:
			continue
		var id: StringName = slot_def.id
		var space := slot_def.magazine
		var want := vm.reload_seconds_for(slot_def, space)
		var ticks := slot_def.reload_ticks
		if slot_def.reload_per_round:
			ticks = slot_def.reload_start_ticks + slot_def.reload_ticks * space
		var profile_seconds := float(ticks) / 64.0
		if absf(want - profile_seconds) > 0.05 * profile_seconds + 0.05:
			drift.append("%s %.2f vs %.2f" % [id, want, profile_seconds])
		var p := ZzModernWeaponPose.new()
		p.set_weapon(id)
		p.start_reload(want)
		var t := 0.0
		while p.is_reloading() and t < 30.0:
			p.advance(1.0 / 64.0)
			t += 1.0 / 64.0
		if absf(t - want) > 0.05 * want + 0.05:
			drift.append("%s pose ran %.2f of %.2f" % [id, t, want])
		if p.offset().origin.length() > 0.012 or absf(p.offset().basis.get_euler().z) > 0.02:
			unrested.append(str(id))
	_check("every reload motion lasts the profile's reload time (%s)" % ", ".join(drift), drift.is_empty())
	_check("every reload motion ends at the rest pose (%s)" % ", ".join(unrested), unrested.is_empty())
	ars.reload_started.emit(0)
	_check("reload_started starts the reload motion without sounding early", vm.pose.is_reloading() and not sounds.has(ZzWeaponSound.RELOAD))
	var reload_len := vm.reload_seconds_for(ars.current_def(), ars.current().magazine_space())
	vm.step(reload_len * (vm.RELOAD_OUT_AT + 0.02))
	var out_first := sounds.has(ZzWeaponSound.RELOAD) and not sounds.has(ZzWeaponSound.RELOAD_IN)
	vm.step(reload_len * (vm.RELOAD_IN_AT - vm.RELOAD_OUT_AT))
	_check("the reload sounds the magazine out near a quarter and in near two thirds of the motion", out_first and sounds.has(ZzWeaponSound.RELOAD_IN))
	ars.used.emit(GSWeaponOutcome.nothing("refused"))
	_check("a refused use does nothing", shots[0] == 1)
	vm.aim(true)
	_check("aim reports a zoom of 1 or less", vm.aim_fov_scale() <= 1.0)
	_view_sounds()
	vm.unbind()
	ars.used.emit(GSWeaponOutcome.of(GSWeaponOutcome.KIND_SHOT))
	_check("an unbound view model ignores the arsenal", shots[0] == 1)
	vm.free()
	ars.free()
	_end()


func _net_and_world() -> void:
	_begin("replicated fields and the world model")
	var props := ZzWeaponNet.properties()
	for p in [&"net_fire_seq", &"net_fire_kind", &"net_reloading", &"net_switching", &"net_pose"]:
		_check_quiet("%s is replicated" % p, props.has(p))
	_check("gs-weapon's fields come first", props.size() > 5 and props[props.size() - 5] == &"net_fire_seq")
	for spec in ZzWeaponNet.specs():
		_check_quiet("%s is public" % spec["property"], spec["owner_only"] == false)
	_check("the counter wraps: 15 to 1 is two uses", ZzWeaponNet.uses_between(15, 1) == 2)
	_check("the counter: no change is no use", ZzWeaponNet.uses_between(7, 7) == 0)
	var ars := _make_arsenal()
	var tracker := ZzFireTracker.new()
	tracker.attach(ars)
	ars.used.emit(GSWeaponOutcome.of(GSWeaponOutcome.KIND_SWING))
	ars.used.emit(GSWeaponOutcome.nothing())
	_check("the tracker counts uses, not refusals, and keeps the kind", tracker.seq == 1 and tracker.kind == ZzWeaponNet.KIND_SWING)
	var net := FakeNet.new()
	ZzWeaponNet.pull(ars, tracker, net)
	_check("pull copies the counter and the flags", net.net_fire_seq == 1 and net.net_fire_kind == ZzWeaponNet.KIND_SWING and not net.net_reloading)
	var wm := ZzWorldModel.new()
	add_child(wm)
	wm.apply_net(net, ZzWeaponIds.M4)
	_check("the first snapshot only learns the counter", wm.pose.kick_amount() == 0.0)
	net.net_fire_seq = 2
	wm.apply_net(net, ZzWeaponIds.M4)
	wm.step(0.02)
	_check("a watcher sees the gun kick when the counter advances", wm.pose.kick_amount() > 0.0 and wm.muzzle().get_node_or_null("MuzzleFlash") != null)
	var streak := wm.get_node_or_null("Tracer") as Node3D
	_check("a watcher's tracer is a top-level child of its world model (it shares the model's layers)", streak != null and streak.top_level)
	var beam := streak.global_basis.z if streak != null else Vector3.ZERO
	_check("the tracer is stretched along the shot, not along world z", beam.length() > 1.0 and absf(beam.normalized().dot(wm.muzzle().global_basis.z)) > 0.99)
	var held := ZzWorldModel.new()
	add_child(held)
	held.apply_net(net, ZzWeaponIds.M4)
	var low := GSHumanoidCarryPose.new()
	held.bind_carry(low)
	held.pose.draw(0.4)
	held.step(0.1)
	_check("a carried world model leaves the draw to the body", held.pose.body_keys and held.transform.origin.length() < 0.05)
	net.net_fire_seq = 3
	held.apply_net(net, ZzWeaponIds.M4)
	_check("a shot from the low ready holds its flash until the body raises the gun", held.muzzle().get_node_or_null("MuzzleFlash") == null)
	low.aim = 1.0
	held.step(0.02)
	_check("and shows it once raised", held.muzzle().get_node_or_null("MuzzleFlash") != null)
	low.switching = true
	low.swap = 1.0
	held.step(0.02)
	_check("a carried gun is put away once the body has lowered it for a switch", not held._model.visible)
	low.switching = false
	held.step(0.02)
	_check("and is in the hand again as the raise starts", held._model.visible)
	held.free()
	net.net_reloading = true
	wm.apply_net(net, ZzWeaponIds.M4)
	_check("net_reloading starts the reload motion", wm.pose.is_reloading())
	net.net_reloading = false
	wm.apply_net(net, ZzWeaponIds.M4)
	_check("and its end stops it", not wm.pose.is_reloading())
	net.net_switching = true
	wm.apply_net(net, ZzWeaponIds.M4)
	net.net_switching = false
	wm.apply_net(net, ZzWeaponIds.KNIFE)
	_check("a finished switch draws the new weapon", wm.weapon_id == ZzWeaponIds.KNIFE and wm.pose.is_drawing())
	tracker.detach(ars)
	wm.free()
	ars.free()
	_end()


func _workshop() -> void:
	_begin("workshop files")
	var json: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://provides.json"))
	_check("provides.json parses", json is Dictionary)
	if not json is Dictionary:
		_end()
		return
	_check("kind weapon, games *", json["kinds"] == ["weapon"] and json["games"] == "*")
	var defs := ZzModernDefExport.own_weapons()
	_check("provides.json equals what the code would write", JSON.stringify(json) == JSON.stringify(JSON.parse_string(JSON.stringify(ZzModernDefExport.provides(defs)))))
	for def in defs:
		var path := "res://weapons/%s.tres" % def.id
		var loaded := load(path) as GSWeaponDef
		_check_quiet("%s: .tres loads" % def.id, loaded != null)
		if loaded != null:
			_check_quiet("%s: .tres matches the code row" % def.id, JSON.stringify(loaded.describe()) == JSON.stringify(def.describe()))
	_end()

func _pack_cfg() -> void:
	_begin("delivered pack cfg root")
	var src := "user://pack_cfg_src"
	var rel := "cfg/addons/zz_modern_weapons/weapon"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://cfg/server/addons/zz_modern_weapons/weapon"))
	var exported := ZzModernDefExport.export_to(src)
	_check("export succeeds", exported.ok)
	var yml := src.path_join(rel).path_join("pistol.yml")
	var text := FileAccess.get_file_as_string(yml)
	_check("the export ships the profile", text.contains("damage:"))
	var re := RegEx.create_from_string("(?m)^  damage: .*$")
	var f := FileAccess.open(yml, FileAccess.WRITE)
	f.store_string(re.sub(text, "  damage: 777.0"))
	f.close()
	var pck := PCKPacker.new()
	var pck_path := ProjectSettings.globalize_path("user://pack_cfg_test.pck")
	pck.pck_start(pck_path)
	var stack: Array[String] = [""]
	while not stack.is_empty():
		var sub: String = stack.pop_back()
		for d in DirAccess.get_directories_at(src.path_join(rel).path_join(sub)):
			stack.append(sub.path_join(d))
		for n in DirAccess.get_files_at(src.path_join(rel).path_join(sub)):
			pck.add_file("res://gs_cloud/zzcfg/1".path_join(rel).path_join(sub).path_join(n), ProjectSettings.globalize_path(src.path_join(rel).path_join(sub).path_join(n)))
	pck.flush()
	_check("pack mounts", ProjectSettings.load_resource_pack(pck_path))
	ZzWeaponConfig.pack_cfg_root = "res://gs_cloud/zzcfg/1/cfg"
	ZzWeaponConfig.base_roots = PackedStringArray(["user://cfg"])
	_check("a delivered pack's profile numbers reach weapon_defs()", is_equal_approx(_pack_damage(), 777.0))
	var srv := FileAccess.open("user://cfg/server/addons/zz_modern_weapons/weapon/pistol.yml", FileAccess.WRITE)
	srv.store_string("extra:\n  damage: 555.0\n")
	srv.close()
	_check("cfg/server still overrides the pack", is_equal_approx(_pack_damage(), 555.0))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://cfg/server/addons/zz_modern_weapons/weapon/pistol.yml"))
	ZzWeaponConfig.pack_cfg_root = ""
	ZzWeaponConfig.base_roots = PackedStringArray()
	_end()


func _pack_damage() -> float:
	for d in ZzSpawnProvider.weapon_defs():
		if String(d.id).ends_with("pistol"):
			return float((d.tuning as GSWeaponBallistics).damage)
	return -1.0


## A gun's model reaches the table's muzzle along -Z and no further the other way; a melee or thrown one has no muzzle.
## A measurement against its baked row: the same keys, points within a tenth of a millimetre.
func _same(a: Variant, b: Variant) -> bool:
	if a is Dictionary and b is Dictionary:
		if (a as Dictionary).size() != (b as Dictionary).size():
			return false
		for k: Variant in a:
			if not (b as Dictionary).has(k) or not _same(a[k], b[k]):
				return false
		return true
	if a is Vector3 and b is Vector3:
		return ((a as Vector3) - (b as Vector3)).length() < 0.0001
	return typeof(a) == typeof(b) and a == b


func _muzzle_forward(id: StringName) -> bool:
	if ZzWeaponArt.motion_of(id) != &"gun":
		return true
	var node := ZzWeaponArt.instantiate(id)
	var box := _model_aabb(node, Transform3D.IDENTITY)
	node.free()
	var muzzle := ZzWeaponArt.muzzle_distance(id)
	# A bullpup (magazine behind the grip) is longer behind the grip than in front of it.
	var bullpup := bool((ZzWeaponArt.TABLE[id] as Dictionary).get("bullpup", false))
	return absf(-box.position.z - muzzle) <= 0.03 and (bullpup or box.end.z <= -box.position.z + 0.01)


func _finish() -> void:
	print("")
	print("%d sections entered, %d finished, %d checks, %d failed" % [_entered, _finished, _checks, _failures])
	var passed := _failures == 0 and _entered == _finished and _checks == CHECKS
	if _checks != CHECKS:
		print("!! %d checks ran, %d expected. A section aborted part-way." % [_checks, CHECKS])
	print("RESULT: %s" % ("PASS" if passed else "FAIL"))
	await get_tree().create_timer(0.2).timeout
	get_tree().quit(0 if passed else 1)
