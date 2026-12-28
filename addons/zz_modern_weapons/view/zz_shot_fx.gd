class_name ZzShotFx
extends RefCounted

## Muzzle flash, tracer and impact, built in code (no art file to vendor) and gone in a fraction of a second. All presentation: a shot's real origin and hit are the server's.
## Each function adds a self-freeing node to [param world] and returns it so a test can look at it. Pass the model that fired as [param world]: the node is top-level there, so it moves in world space but shares the
## model's visibility and layers (the owner's view-model tracer is not drawn to watchers, and back).

const FLASH_SECONDS := 0.05
## The tracer streak's length (m) and flight speed (m/s); a close hit still shows for TRACER_MIN_SECONDS.
const TRACER_LENGTH := 1.5
const TRACER_SPEED := 400.0
const TRACER_MIN_SECONDS := 0.03
const SMOKE_SECONDS := 0.25
const SHELL_SECONDS := 0.5
## A spent case's throw, metres a second: out of the port's side, and up.
const SHELL_SIDE := 1.4
const SHELL_UP := 0.7
## A case thrown from the first-person gun, against life size: the port is a hand's length from the eye.
const SHELL_VIEW_SIZE := 0.7
const MAG_SECONDS := 1.2
## How long a watcher's dropped magazine lies on the floor before it is freed: a dropped magazine stays a while, as in
## shooters; shrinking it away read as a prop scaling to a speck (judged zz_m4 reload f84-f92).
const MAG_REST_SECONDS := 8.0
const MAG_INSERT_SECONDS := 0.3
const IMPACT_SECONDS := 0.25
const TRACER_COLOR := Color(1.0, 0.85, 0.45)
const POOLED_META := "zz_pooled_flash_"

## Moves cases, dropped magazines and tracers; without it none is shown.
static var _x_flight: Object = GSNativeHooks.make(&"GSSimModernFlight", "no cases, dropped magazines or tracers")
static var _case_mesh: CylinderMesh = null
static var _case_material: StandardMaterial3D = null


## Flash, smoke and light at [param muzzle] (a Node3D at the barrel tip, so it follows the kick), pointing along -Z. [param size] scales it; a suppressed gun passes about a third.
## [param quiet] marks a fitted suppressor on a gun whose own art has none. [param aimed] (down the sights) gives gs-weapon's flash its aimed form, larger and lifted, so the optic does not hide it.
static func flash(
	muzzle: Node3D, size: float = 1.0, weapon_id: StringName = &"", first_person: bool = false, quiet: bool = false,
	aimed: bool = false
) -> Node3D:
	if muzzle == null or not muzzle.is_inside_tree():
		return null
	quiet = quiet or (weapon_id != &"" and ZzWeaponArt.is_suppressed(weapon_id))
	if weapon_id != &"" and _pooled_flash(muzzle, weapon_id, first_person, quiet, aimed):
		return _pooled_for(muzzle, weapon_id, quiet)
	var root := Node3D.new()
	root.name = "MuzzleFlash"
	var burst := Node3D.new()
	burst.name = "Burst"
	root.add_child(burst)
	for roll in [0.0, PI * 0.5]:
		var blade := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.07, 0.16) * size
		blade.mesh = quad
		blade.material_override = _glow(Color(1.0, 0.8, 0.35), true)
		blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# A quad faces +Z; turned a quarter about X its long side runs down the barrel, rolled about it for the cross.
		blade.transform = Transform3D(Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.0, -0.08 * size))
		burst.add_child(blade)
	var core := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.02 * size
	sphere.height = 0.04 * size
	core.mesh = sphere
	core.material_override = _glow(Color(1.0, 0.95, 0.7))
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.add_child(core)
	var smoke := MeshInstance3D.new()
	smoke.name = "Smoke"
	var puff := SphereMesh.new()
	puff.radius = 0.025 * size
	puff.height = 0.05 * size
	smoke.mesh = puff
	smoke.material_override = _glow(Color(0.7, 0.7, 0.72, 0.35), true)
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smoke.position = Vector3(0.0, 0.0, -0.05 * size)
	root.add_child(smoke)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.75, 0.4)
	light.light_energy = 2.0 * size
	light.omni_range = 3.0 * minf(size, 1.0)
	light.shadow_enabled = false
	burst.add_child(light)
	muzzle.add_child(root)
	_expire(burst, FLASH_SECONDS)
	_expire(root, SMOKE_SECONDS)
	if smoke.is_inside_tree():
		var tw := smoke.create_tween()
		tw.tween_property(smoke, "scale", Vector3.ONE * 3.0, SMOKE_SECONDS)
	return root


static func _pooled_key(id: StringName, quiet: bool) -> String:
	return POOLED_META + str(quiet) + ZzWeaponArt.flash_category(id)


static func _pooled_for(muzzle: Node3D, id: StringName, quiet: bool) -> Node3D:
	return muzzle.get_meta(_pooled_key(id, quiet), null)


## Plays gs-fx's pooled flash on [param muzzle], built once and kept on it. False when gs-fx draws
## nothing here (not linked, headless, suppressed), and the procedural flash below is used.
static func _pooled_flash(muzzle: Node3D, id: StringName, first_person: bool, quiet: bool, aimed: bool) -> bool:
	var key := _pooled_key(id, quiet)
	# set_meta(key, null) removes the key, so a muzzle gs-fx does not draw on stores false and is not asked again.
	if not muzzle.has_meta(key):
		var made: Variant = GSWeaponMuzzle.attach(muzzle, ZzWeaponArt.flash_category(id), null, first_person, quiet)
		muzzle.set_meta(key, made if made != null else false)
	var pooled: Variant = muzzle.get_meta(key, null)
	if not pooled is Object:
		return false
	if pooled == null or not is_instance_valid(pooled):
		return false
	GSWeaponMuzzle.set_aimed(pooled, aimed)
	return GSWeaponMuzzle.fire(pooled)


## A spent case thrown from [param from] along [param right] and up, falling under gravity.
static func shell(world: Node, from: Vector3, right: Vector3, size: float = 1.0) -> Node3D:
	if _x_flight == null or world == null or not world.is_inside_tree():
		return null
	var mi := MeshInstance3D.new()
	mi.name = "Shell"
	mi.mesh = _shell_mesh()
	mi.material_override = _brass()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(mi)
	mi.top_level = true
	mi.global_position = from
	# The cylinder's axis is its Y: laid along the barrel, as a case leaves the port.
	mi.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	mi.scale = Vector3.ONE * size
	# Out to the side and only a little up: thrown at 1.8 m/s up it rose above the horizon in first person (judged zz_m4).
	var v := right.normalized() * SHELL_SIDE + Vector3.UP * SHELL_UP
	var tw := mi.create_tween()
	var fall: Callable = _x_flight.fall(mi, from, v, 4.9, -INF)  # perf-lint: allow dynamic_call optional native class, once per effect
	tw.tween_method(fall, 0.0, SHELL_SECONDS, SHELL_SECONDS)
	tw.parallel().tween_property(mi, "rotation", Vector3(PI * 0.5 + 9.0, 4.0, 0.0), SHELL_SECONDS)
	_expire(mi, SHELL_SECONDS)
	return mi


## A rifle case: a 9.5 mm by 45 mm brass cylinder, shared by every shell (one mesh, one material for the process).
static func _shell_mesh() -> CylinderMesh:
	if _case_mesh == null:
		_case_mesh = CylinderMesh.new()
		_case_mesh.top_radius = 0.0048
		_case_mesh.bottom_radius = 0.0048
		_case_mesh.height = 0.045
		_case_mesh.radial_segments = 8
		_case_mesh.rings = 1
	return _case_mesh


## Lit brass: an unshaded colour read as a flat orange card, and metallic 0.9 tinted the case by what it reflected (the
## grass), so it read olive (judged zz_m4 r18). Half metallic, a warmer base and a faint warm glow keep it brass anywhere.
static func _brass() -> StandardMaterial3D:
	if _case_material == null:
		_case_material = StandardMaterial3D.new()
		_case_material.albedo_color = Color(0.88, 0.66, 0.28)
		_case_material.metallic = 0.55
		_case_material.roughness = 0.35
		_case_material.emission_enabled = true
		_case_material.emission = Color(0.88, 0.62, 0.22)
		_case_material.emission_energy_multiplier = 0.18
	return _case_material


## A spent magazine let go at [param from]: it falls under gravity, tumbling, lands and lies there until [constant MAG_REST_SECONDS].
## [param throw] is its starting velocity (m/s): a watcher's magazine thrown clear of the body falls beside the legs instead of sliding down the thigh (judged zz_m4).
static func magazine(world: Node, from: Vector3, size: Vector3 = Vector3(0.026, 0.11, 0.04), throw: Vector3 = Vector3.ZERO,
		floor_y: float = -INF, look: Mesh = null) -> Node3D:
	if _x_flight == null or world == null or not world.is_inside_tree():
		return null
	var mi := _mag_mesh(size, look)
	mi.name = "DroppedMag"
	world.add_child(mi)
	mi.top_level = true
	mi.global_position = from
	# It lands on [param floor_y] (the figure's feet) lying flat and rests there, instead of falling through the floor or
	# vanishing whole (judged zz_m4: a pop on landing).
	var rest := floor_y + minf(size.x, size.z) * 0.5
	var fall: Callable = _x_flight.fall(mi, from, throw, 4.9, rest)  # perf-lint: allow dynamic_call optional native class, once per effect
	var tw := mi.create_tween()
	tw.tween_method(fall, 0.0, MAG_SECONDS, MAG_SECONDS)
	tw.parallel().tween_property(mi, "rotation", Vector3(PI * 0.5, 0.0, 0.4), MAG_SECONDS * 0.5)
	_expire(mi, MAG_REST_SECONDS)
	return mi


## The same drop in [param holder]'s own space (first person: the camera-attached holder moves with the view, so the magazine
## falls down the screen from the magwell instead of being left behind in the world), grown by [param grow] to read at arm's length.
static func magazine_local(holder: Node3D, from: Vector3, size: Vector3 = Vector3(0.026, 0.11, 0.04), grow: float = 1.6) -> Node3D:
	if _x_flight == null or holder == null or not holder.is_inside_tree():
		return null
	var mi := _mag_mesh(size * grow)
	mi.name = "DroppedMag"
	holder.add_child(mi)
	mi.position = from
	var tw := mi.create_tween()
	var fall: Callable = _x_flight.fall(mi, from, Vector3(0.05, -0.9, 0.0), 2.0, -INF)  # perf-lint: allow dynamic_call optional native class, once per effect
	tw.tween_method(fall, 0.0, MAG_SECONDS, MAG_SECONDS)
	tw.parallel().tween_property(mi, "rotation", Vector3(0.3, 0.0, 1.2), MAG_SECONDS)
	_expire(mi, MAG_SECONDS)
	return mi


## A magazine of [param size] for a reload to carry (not parented): [param look] when given, else a box.
static func magazine_prop(size: Vector3, look: Mesh = null) -> MeshInstance3D:
	var mi := _mag_mesh(size, look)
	mi.name = "ReloadMag"
	return mi


## A magazine to drop, carry or insert: the weapon's own cut-out magazine [param look] ([method ZzMagazineCut.loose_magazine]),
## or a grey box of [param size] for a model with none (a box on the floor was judged primitive, zz_m4).
static func _mag_mesh(size: Vector3, look: Mesh = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if look != null:
		mi.mesh = look
		return mi
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.24, 0.25, 0.27)
	m.roughness = 0.55
	m.metallic = 0.4
	mi.material_override = m
	return mi


## The magazine of the reload's insert, parented to [param holder] and sliding into [param well] (the weapon's magazine point): it starts [param rise] metres
## below and slides up into the well over [constant MAG_INSERT_SECONDS], then is gone (the model's own magazine is there).
static func magazine_insert(holder: Node3D, well: Vector3, rise: float = 0.24, size: Vector3 = Vector3(0.026, 0.11, 0.04),
		look: Mesh = null) -> Node3D:
	if holder == null or not holder.is_inside_tree():
		return null
	var mi := _mag_mesh(size, look)
	mi.name = "InsertMag"
	holder.add_child(mi)
	mi.position = well + Vector3(0.0, -rise, 0.0)
	var tw := mi.create_tween()
	tw.tween_property(mi, "position", well, MAG_INSERT_SECONDS)
	_expire(mi, MAG_INSERT_SECONDS)
	return mi


## A streak flying from [param from] to [param to] in world space: a short unshaded box of [constant TRACER_LENGTH] that travels
## at [constant TRACER_SPEED] and is gone on arrival. Drawn whole from muzzle to target it hung as a still beam (judged zz_m4).
static func tracer(world: Node, from: Vector3, to: Vector3) -> Node3D:
	var dist := from.distance_to(to)
	if _x_flight == null or world == null or not world.is_inside_tree() or dist < 0.05:
		return null
	var mi := MeshInstance3D.new()
	mi.name = "Tracer"
	var box := BoxMesh.new()
	box.size = Vector3(0.012, 0.012, 1.0)
	mi.mesh = box
	mi.material_override = _glow(TRACER_COLOR)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	world.add_child(mi)
	mi.top_level = true
	var dir := (to - from) / dist
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var look := Basis.looking_at(dir, up)
	var seconds := maxf(dist / TRACER_SPEED, TRACER_MIN_SECONDS)
	var fly: Callable = _x_flight.streak(mi, look, from, dist, TRACER_LENGTH)  # perf-lint: allow dynamic_call optional native class, once per effect
	fly.call(minf(TRACER_LENGTH / dist, 1.0))
	mi.create_tween().tween_method(fly, minf(TRACER_LENGTH / dist, 1.0), 1.0, seconds)
	_expire(mi, seconds)
	return mi


## A puff and a spark where a shot landed, facing out of the surface.
static func impact(world: Node, point: Vector3, normal: Vector3) -> Node3D:
	if world == null or not world.is_inside_tree():
		return null
	var root := Node3D.new()
	root.name = "Impact"
	var puff := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.05
	s.height = 0.1
	puff.mesh = s
	puff.material_override = _glow(Color(0.75, 0.7, 0.62))
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(puff)
	world.add_child(root)
	root.global_position = point + normal * 0.02
	var tw := root.create_tween()
	tw.tween_property(puff, "scale", Vector3.ONE * 2.5, IMPACT_SECONDS)
	_expire(root, IMPACT_SECONDS)
	return root


static func _expire(node: Node, seconds: float) -> void:
	node.get_tree().create_timer(seconds).timeout.connect(node.queue_free)


static func _glow(c: Color, blend: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	if blend:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m
