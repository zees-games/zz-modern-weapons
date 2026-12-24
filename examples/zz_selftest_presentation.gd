extends "zz_selftest_audit.gd"

## The presentation sections of the headless suite: the carry pose, the animation sets, the view
## model and what the world model shows from the net. zz_selftest.gd extends this and has the rest.


class FakeNet:
	extends RefCounted
	var net_fire_seq := 0
	var net_fire_kind := 0
	var net_reloading := false
	var net_switching := false
	var net_pose := 0


## A figure as the world model sees one: a `carry` and a `height`, with the skeleton the hand hangs off.
class FakeFigure:
	extends Node3D
	var carry := GSHumanoidCarryPose.new()
	var height := 1.8


## The magazine-fed guns that are not sidearms.
const LONG_MAGAZINE_GUNS: Array[StringName] = [&"zz_m4", &"zz_smg", &"zz_vss", &"zz_mp5", &"zz_lmg", &"zz_dmr", &"zz_ak", &"zz_scar",
		&"zz_bren", &"zz_p90", &"zz_aa12"]

func _pose() -> void:
	_begin("procedural pose")
	for id in ZzWeaponIds.all():
		var prof := ZzWeaponArt.view_profile(id)
		for key in ["hold", "aim", "support", "kick", "back", "zoom"]:
			_check_quiet("%s: view profile has %s" % [id, key], prof.has(key))
	_pose_sights()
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
	_pose_reload(rifle)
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


## The aim half of the pose section: iron sights, unless the gun looks through a scope.
## gs-sim's pose and strap maths and the script's are the same to the bit, for every weapon through every move.
func _pose_kernel() -> void:
	_begin("pose kernel")
	var wrong := 0
	for id in ZzWeaponIds.all():
		for body: bool in [false, true]:
			var pose := ZzModernWeaponPose.new()
			pose.body_keys = body
			pose.set_weapon(id)
			for f in 700:
				match f:
					5: pose.draw(0.5)
					60, 66, 72: pose.fire(1.0, 0.3)
					120: pose.set_aim(true)
					170: pose.fire(1.4)
					220: pose.set_aim(false)
					250: pose.start_reload(2.0)
					420: pose.inspect()
				pose.advance(1.0 / 61.0, 3.0 if f > 90 else 0.0)
				if pose.offset() != pose.offset_script():
					wrong += 1
	print("  pose kernel: %s" % ("gs-sim" if ZzSlingStrap._kernel != null else "absent, script only"))
	_check("gs-sim's pose is the script's (%d frames differ)" % wrong, wrong == 0)
	var laid := ZzSlingStrap.new()
	var plain := ZzSlingStrap.new()
	add_child(laid)
	add_child(plain)
	var off := 0
	for f in 200:
		var fig := Transform3D(Basis(Vector3.UP, f * 0.1), Vector3(f, 0.5, -f) * 0.3)
		var front := fig * Vector3(0.2, 1.0 + sin(f * 0.2) * 0.4, -0.5)
		var rear := fig * Vector3(0.1, 1.1, 0.3 - f * 0.002)
		laid.place(fig, 1.8, front, rear, f / 199.0, 1.0 - f / 250.0)
		plain.visible = f > 0
		if plain.visible:
			plain._place_script(fig, 1.8, front, rear, f / 199.0, 1.0 - f / 250.0)
		for i in laid._links.size():
			var a := laid._links[i]
			var b := plain._links[i]
			if laid.visible and (a.visible != b.visible or a.visible and a.global_transform != b.global_transform):
				off += 1
	_check("gs-sim lays the strap where the script does (%d links differ)" % off, off == 0)
	laid.free()
	plain.free()
	_end()


func _pose_sights() -> void:
	var unsighted: Array[String] = []
	for id in ZzWeaponIds.all():
		var prof := ZzWeaponArt.view_profile(id)
		if ZzWeaponArt.motion_of(id) != &"gun" or bool(prof.get("scoped", false)):
			continue
		var at: Vector2 = prof.get("sight_at", Vector2.INF)
		var aim: Vector3 = prof["aim"]
		if not at.is_equal_approx(Vector2(-aim.x, -aim.y)):
			unsighted.append(String(id))
	_check("every unscoped gun aims through its own sight point (not: %s)" % ", ".join(unsighted), unsighted.is_empty())
	var m4: Dictionary = ZzWeaponArt.view_profile(ZzWeaponIds.M4)
	var window := float(m4.get("window", 0.0))
	_check("the m4's solid scope is opened by a red-dot window its housing holds (%s deg)" % window,
		String(m4.get("sight", "")) == "red_dot" and window > 0.0 and window < 2.0)


## The reload half of the pose section: the rifle rolls and settles, every gun resolves keys.
func _pose_reload(rifle: ZzModernWeaponPose) -> void:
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
	_check("the revolver reloads its cylinder, not a box magazine", ZzSpawnProvider.reload_style(&"zz_revolver") == &"revolver")
	var rpg_reload: Dictionary = ZzSpawnProvider.art_rows()[&"zz_rpg"].get("reload", {})
	_check("the RPG's reload hand carries a rocket to a launcher, not a shotgun shell", rpg_reload.get("style") == "launcher" and rpg_reload.get("round") == "rocket" and rpg_reload.get("eject") == "none")
	_check("the M79 is a launcher reload too", ZzSpawnProvider.reload_style(&"zz_m79") == &"launcher")
	_check("pistol and dmr classes resolve", ZzWeaponArt.reload_class_of(&"zz_deagle") == &"pistol" and ZzWeaponArt.reload_class_of(&"zz_dmr") == &"dmr")
	ZzWeaponArt._reload_classes[&"zz_ak"] = &"pistol"
	_check("a reload class override picks the pistol keys", ZzModernWeaponPose.reload_keys_for(&"zz_ak") == kp)
	ZzWeaponArt._reload_classes.erase(&"zz_ak")
	_shipped_art()
	_pose_watched_inspect()


## What the shipped files carry: the fetch pins and the repainted surfaces.
func _shipped_art() -> void:
	var fetch := FileAccess.get_file_as_string("res://fetch-source.sh")
	var lock: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://source.lock.json"))
	var stale_hash := false
	for pack: Dictionary in lock.get("packs", []):
		stale_hash = stale_hash or pack.has("manifest_sha256_by_origin")
	_check("fetch-source pins one manifest hash for every origin and never overwrites tracked files", not stale_hash and fetch.contains("--keep-existing"))
	var slide_tinted := 0
	var deagle := ZzWeaponArt.instantiate(&"zz_deagle")
	for mi: MeshInstance3D in deagle.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat != null and mat.resource_name == "Slide" and is_equal_approx(mat.albedo_color.r, 0.45):
				slide_tinted += 1
	deagle.free()
	_check("the Deagle's pale slide is darkened", slide_tinted > 0)
	var pistol := ZzWeaponArt.instantiate(&"zz_pistol")
	var mirrored := 0
	for mi: MeshInstance3D in pistol.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat != null and mat.metallic > 0.25:
				mirrored += 1
	pistol.free()
	_check("the pistol's slide is not a brown mirror", mirrored == 0)
	# Middle of the blue-grey island on the P90.
	var slab := _albedo_texel(&"zz_p90", Vector2(0.828, 0.1))
	_check("the P90 has no blue slab (blue over red %.2f)" % (slab.b - slab.r), slab.a > 0.0 and absf(slab.b - slab.r) < 0.03)


func _pose_watched_inspect() -> void:
	var watched := ZzModernWeaponPose.new()
	watched.set_weapon(ZzWeaponIds.M4)
	watched.body_keys = true
	watched.inspect()
	var turned := 0.0
	var rolled_w := 0.0
	var pulled_in := 0.0
	var step_w := 0.0
	var crossed := false
	var was := watched.offset().basis
	for i in 140:
		watched.advance(1.0 / 60.0)
		var e := watched.offset().basis.get_euler()
		step_w = maxf(step_w, rad_to_deg((was.inverse() * watched.offset().basis).get_rotation_quaternion().get_angle()))
		was = watched.offset().basis
		crossed = crossed or e.y < -0.05
		turned = maxf(turned, absf(e.y))
		rolled_w = maxf(rolled_w, absf(e.z))
		pulled_in = maxf(pulled_in, watched.offset().origin.z)
	_check("a watched inspect turns the gun broadside without rolling it edge-on or pulling it into the chest",
		turned > 0.5 and rolled_w < 0.1 and pulled_in < 0.01)
	_check("a watched inspect turns under 2.5 degrees a frame at 60 fps and never swings through the watcher's line (%.2f)" % step_w,
		step_w < 2.5 and not crossed)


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
	var reticle := vm._model.find_child("Reticle", false, false) as Node3D
	var glassed := false
	for inst in ZzOpticGlass._meshes(vm._model):
		for s in inst.mesh.get_surface_count():
			var mat := inst.mesh.surface_get_material(s)
			glassed = glassed or (mat != null and mat.resource_name == "glass")
	_check("the built-in optic's lens is its own glass surface with a reticle on the sight line",
			glassed and reticle != null and absf(-reticle.position.y - (vm.pose.profile["aim"] as Vector3).y) < 0.001)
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
	_check("the tracer is a short streak that flies, not a beam drawn the whole way", beam.length() <= ZzShotFx.TRACER_LENGTH + 0.01)
	wm.scale = Vector3.ONE * 1.5
	wm.step(0.02)
	_check("a host's world-model scale survives the pose step (the third-person size)", wm.scale.is_equal_approx(Vector3.ONE * 1.5))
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
	_check("a shot from the low ready flashes at once, in step with the shooter's own view", held.muzzle().get_node_or_null("MuzzleFlash") != null)
	_check("but holds its kick until the body raises the gun, so it does not jump at the floor", held.pose.kick_amount() == 0.0)
	held.step(0.02)
	_check("and snaps the gun up faster than the body's own ease", low.aim >= 0.02 * ZzWorldModel.SHOT_RAISE_RATE)
	low.aim = 1.0
	held.step(0.02)
	_check("and lets the kick and tracer go once raised", held._shot_wait < 0.0)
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


func _world_carry() -> void:
	_begin("a carried world model on a figure: the sling and the reload's magazine")
	var fig := FakeFigure.new()
	var skeleton := Skeleton3D.new()
	fig.add_child(skeleton)
	add_child(fig)
	var wm := ZzWorldModel.new()
	skeleton.add_child(wm)
	wm.position = Vector3(0.25, 1.0, -0.2)
	var net := FakeNet.new()
	wm.apply_net(net, ZzWeaponIds.M4)
	wm.bind_carry(fig.carry)
	fig.carry.switching = true
	fig.carry.swap = 0.5
	wm.step(0.02)
	var in_hand: Vector3 = wm._model.global_position
	_check("half way through the swap it is still in the hand, which lifts it to the shoulder", wm._model.transform.is_equal_approx(wm._model_rest))
	fig.carry.swap = 1.0
	wm.step(0.02)
	_check("then it starts over the shoulder on its own clock, not in the swap's last frames",
		wm._sling > 0.0 and wm._sling < 0.1)
	for _i in 30:
		wm.step(0.02)
	var on_back: Vector3 = wm._model.global_position
	_check("a long gun put away for a switch is slung on the back, not hidden", wm._model.visible and on_back.z > 0.1 \
		and absf(on_back.y - ZzWorldModel.SLING_UP * fig.height) < 0.05)
	var leans := cos(deg_to_rad(ZzWorldModel.SLING_TILT_DEG)) - 0.1
	_check("muzzle up, leaning only by the sling's tilt", -wm._model.global_basis.z.normalized().y > leans)
	_check("and the off hand lets go of it", not wm.support_grip().is_finite())
	_check("side-on, its sights to the off side, so the receiver lies flat on the pack instead of in it",
		wm._model.global_basis.y.normalized().x < -leans)
	var strap := wm.get_node_or_null("SlingStrap") as ZzSlingStrap
	var ends := ZzSlingStrap.swivels(wm.weapon_id)
	_check("on a strap from its front swivel around the body to its rear one", strap != null and strap.visible
		and (strap.get_child(0) as Node3D).global_position.distance_to(wm._model.global_transform * wm._model_rest.affine_inverse() * ends[0]) < 0.3)
	for _i in 30:
		wm.step(0.02)
	_check("slung, the gun hand lets go of the strap and hangs by the side",
		fig.carry.style.swap_grip.is_equal_approx(ZzWorldModel.RELAXED_GRIP))
	fig.carry.switching = false
	wm.step(0.2)
	_check("and is back at the strap early in the draw", fig.carry.style.swap_grip.is_equal_approx(ZzWorldModel.SLING_HAND_GRIP))
	wm.step(0.02)
	_check("the body holds the gun hand at the shoulder while the gun comes off the back", fig.carry.switching and wm._sling < 1.0)
	while wm._sling > 0.5:
		wm.step(0.02)
	var mid_x: float = lerpf(in_hand.x, on_back.x, smoothstep(0.0, 1.0, wm._sling))
	_check("it swings out to the gun side over the shoulder", wm._model.global_position.x - mid_x > 0.25 * ZzWorldModel.SLING_SWING * fig.height)
	for _i in 30:
		wm.step(0.02)
	_check("and lets the body lower it once it is in the hand", not fig.carry.switching)
	fig.carry.swap = 0.0
	wm.step(0.02)
	_check("and is back in the hand when the raise ends", wm._model.transform.is_equal_approx(wm._model_rest))
	var over := fig.global_transform.affine_inverse() * (strap.get_child(2) as Node3D).global_position
	_check("in the hands its strap goes over the off shoulder, not to the pack behind the gun side", over.x < -0.05 * fig.height)
	var link := strap.get_child(0) as Node3D if strap != null else null
	_check("still on its strap from the front swivel, which never pops off in the hand", link != null and strap.visible
		and (link.global_position - 0.5 * link.global_basis.z).distance_to(wm._model.global_transform * wm._model_rest.affine_inverse() * ends[0]) < 0.01)
	_world_carry_reload(fig, wm, skeleton)
	fig.free()
	_end()


## A sidearm's magazine is a magazine, not a slab of its grip as an oversized box in the hand:
## no wider than one, as long as one, and the view model pulls that same part out of the gun.
func _sidearm_magazines() -> void:
	for id: StringName in [ZzWeaponIds.PISTOL, ZzWeaponIds.GLOCK, ZzWeaponIds.DEAGLE]:
		var loose := ZzMagazineCut.loose_magazine(id)
		var size := loose.get_aabb().size if loose != null else Vector3.ZERO
		_check("%s's magazine is magazine sized, not a slab of grip: %s" % [id, size],
				size.x > 0.015 and size.x <= 0.027 and size.y >= 0.09 and size.y <= 0.13 and size.z <= 0.072)
		var model := ZzWeaponArt.instantiate(id)
		var gun := ZzWeaponArt.first_mesh(model)
		var whole := ZzWeaponArt.to_model(gun, model) * gun.mesh.get_aabb()
		var part := ZzMagazineCut.split_magazine(model, id)
		var metal := part != null
		for s in (part.mesh.get_surface_count() if part != null else 0):
			var mat := part.mesh.surface_get_material(s) as BaseMaterial3D
			metal = metal and mat != null and mat.metallic >= 0.5
		var kept := ZzWeaponArt.to_model(gun, model) * gun.mesh.get_aabb()
		_check("%s's magazine is metal and leaves the gun its whole grip" % id, metal and kept.size.z >= whole.size.z - 0.001)
		model.free()
	_long_gun_magazines()
	_smg_magazine()
	_reload_parts()


## Magazines that really are under 10 cm on their long side, or under the selection box's height: each is one whole
## connected part of its model (the VSS's ten rounds, the M249's pouch, the P90's flat top one), measured off the glb.
const SHORT_MAGAZINES := {
	ZzWeaponIds.VSS: Vector3(0.029, 0.088, 0.072),
	ZzWeaponIds.LMG: Vector3(0.105, 0.083, 0.074),
	ZzWeaponIds.P90: Vector3(0.047, 0.027, 0.267),
}


## Every other magazine-fed gun drops and reloads its own magazine, whole: the measured cut took a crumb, a ring of the
## body or nothing on several, so each must be as long as a magazine and fill the one its row names.
func _long_gun_magazines() -> void:
	for id: StringName in LONG_MAGAZINE_GUNS:
		var loose := ZzMagazineCut.loose_magazine(id)
		var size := loose.get_aabb().size if loose != null else Vector3.ZERO
		var whole := maxf(size.y, size.z) >= 0.1
		var spec: Dictionary = ZzWeaponArt.TABLE[id].get("magazine", {})
		if SHORT_MAGAZINES.has(id):
			var measured: Vector3 = SHORT_MAGAZINES[id]
			whole = size.x >= measured.x * 0.95 and size.x <= measured.x * 1.05 \
					and size.y >= measured.y * 0.95 and size.y <= measured.y * 1.05 \
					and size.z >= measured.z * 0.95 and size.z <= measured.z * 1.05
		elif spec.has("box"):
			var want := (spec["box"] as AABB).size
			whole = size.y >= want.y * 0.85 and size.z >= want.z * 0.85 and whole
		_check("%s has its own whole magazine: %s" % [id, size], whole and ZzMagazineCut.plausible(id, size))
		var model := ZzWeaponArt.instantiate(id)
		var part := ZzMagazineCut.split_magazine(model, id)
		_check("%s's gun gives that magazine up" % id, part != null and part.mesh.get_surface_count() > 0)
		model.free()


## The SMG's magazine is its whole "Cartridge" surface: the measured cut left shards of it floating on the gun.
func _smg_magazine() -> void:
	var model := ZzWeaponArt.instantiate(ZzWeaponIds.SMG)
	var part := ZzMagazineCut.split_magazine(model, ZzWeaponIds.SMG)
	var left := PackedStringArray()
	var gun := ZzWeaponArt.first_mesh(model).mesh
	for s in gun.get_surface_count():
		var mat := gun.surface_get_material(s)
		left.append(mat.resource_name if mat != null else "")
	_check("the smg gives up its whole magazine, none of it staying on the gun: %s" % left, part != null and not left.has("Cartridge"))
	model.free()


## zee's first-person reload draws a registered part for these, not its grey box: the part is the cut magazine standing
## on its foot, and (with zee in the project) each gun's art names it and zee builds it.
func _reload_parts() -> void:
	var arts := {}
	for art: Resource in ZzSpawnProvider.weapon_art():
		arts[art.get(&"id")] = art
	var parts: Script = null
	for entry: Dictionary in ProjectSettings.get_global_class_list():
		if entry.get("class", "") == "ZeeViewModel":
			parts = load(str(entry["path"]).get_base_dir() + "/zee_reload_parts.gd")
	var guns: Array[StringName] = [ZzWeaponIds.PISTOL, ZzWeaponIds.GLOCK, ZzWeaponIds.DEAGLE]
	guns.append_array(LONG_MAGAZINE_GUNS)
	for id: StringName in guns:
		var part := ZzWeaponZeeArt.magazine_part_of(id)
		var node := ZzWeaponZeeArt.reload_part(part)
		var body := node.get_child(0) as MeshInstance3D if node != null else null
		var box := body.transform * body.mesh.get_aabb() if body != null else AABB()
		_check("%s's reload part is its own magazine standing on its foot: %s" % [id, box],
				body != null and body.mesh == ZzMagazineCut.loose_magazine(id) and absf(box.position.y) < 0.001)
		if node != null:
			node.free()
		var named := parts == null
		if parts != null and arts.has(id):
			var built := parts.call(&"build", part) as Node3D
			named = str((arts[id].get(&"reload") as Dictionary).get("part", "")) == String(part) \
					and built != null and built.get_meta(&"part", &"") == part
			if built != null:
				built.free()
		_check("%s's zee art reloads with it, not zee's box (zee %s)" % [id, "here" if parts != null else "absent"], named)


## The reload seen from outside, on [method _world_carry]'s figure: the off hand takes the old magazine out and the new one in.
func _world_carry_reload(fig: FakeFigure, wm: ZzWorldModel, skeleton: Skeleton3D) -> void:
	fig.carry.reloading = true
	fig.carry.reload = 1.0
	fig.carry.support_grip = Vector3(0.1, 1.1, -0.1)
	_check("reloading, the body's hand path drives the off hand", not wm.support_grip().is_finite())
	for _i in 12:
		wm.step(1.0 / 60.0)
	_check("the old magazine drops once the off hand reaches the magwell", wm.get_node_or_null("DroppedMag") != null)
	var dropped := wm.get_node_or_null("DroppedMag") as MeshInstance3D
	var loose := ZzMagazineCut.loose_magazine(wm.weapon_id)
	_check("and it is the model's own magazine, cut out and centred, not a box", dropped != null and loose != null
			and dropped.mesh == loose and loose.get_aabb().get_center().length() < 0.01 and loose.get_aabb().size.y > 0.05)
	var odd: Array[StringName] = []
	for id in ZzWeaponIds.all():
		var cut := ZzMagazineCut.loose_magazine(id)
		if cut != null and not ZzMagazineCut.plausible(id, cut.get_aabb().size):
			odd.append(id)
	_check("no weapon drops a cut magazine bigger than a magazine (MP5, LMG judged r18): %s" % [odd], odd.is_empty())
	_sidearm_magazines()
	_check("a launcher loaded a round at a time has no magazine to drop", ZzWeaponArt.magazine_of(&"zz_m79").is_empty()
			and ZzWeaponArt.magazine_of(&"zz_rpg").is_empty() and ZzMagazineCut.loose_magazine(&"zz_m79") == null)
	for _i in 22:
		wm.step(1.0 / 60.0)
	var mag := wm.get_node_or_null("ReloadMag") as Node3D
	_check("the new one is in the off hand on its way up, not floating free", mag != null and mag.visible \
		and mag.global_position.is_equal_approx(skeleton.global_transform * fig.carry.support_grip))
	for _i in 20:
		wm.step(1.0 / 60.0)
	_check("and is gone once seated", mag != null and not mag.visible)


## The base colour of [param id]'s first textured surface (of [param material], when named) at [param uv], as the game draws it; clear when there is none.
func _albedo_texel(id: StringName, uv: Vector2, material := "") -> Color:
	var model := ZzWeaponArt.instantiate(id)
	var texel := Color(0, 0, 0, 0)
	var mat: BaseMaterial3D = null
	for mi: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var found := mi.mesh.surface_get_material(s) as BaseMaterial3D
			if mat == null and found != null and found.albedo_texture != null and (material == "" or found.resource_name == material):
				mat = found
		if mat == null:
			continue
		var image := mat.albedo_texture.get_image()
		if image.is_compressed():
			image.decompress()
		texel = image.get_pixelv(Vector2i(uv * Vector2(image.get_size())))
		texel.a = 1.0
		break
	model.free()
	return texel
