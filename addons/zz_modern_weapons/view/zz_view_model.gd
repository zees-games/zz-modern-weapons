class_name ZzViewModel
extends Node3D

## The first-person weapon with arms, a camera child driven by a [GSWeaponArsenal]'s signals; presentation only.
## The art is [ZzWeaponArt]'s alone (origin at the grip, muzzle toward -Z) and this node never asks which it got.
## Not zee's ZeeViewModel: that names its own art table, and this pack may not require another optional addon.

## A sound is wanted. [param kind] is a [ZzWeaponSound] kind; [param at] is the muzzle in world
## space. A game with an audio engine connects this; [member play_builtin_sounds] covers the rest.
signal sound_requested(kind: StringName, weapon_id: StringName, at: Vector3)
## A shot's flash left the muzzle (for a test, or a HUD's hit-marker logic).
signal flashed(weapon_id: StringName)

@export var show_arms: bool = true
@export var show_tracers: bool = true
## Render-frame processing. Off, a caller drives [method step] (a test, a contact sheet).
@export var auto_process: bool = true
@export var play_builtin_sounds: bool = true
## Hang a reflection probe on the view model, for a world whose environment has no sky to mirror.
## A game with a sky leaves it off; docs/lighting.md says why.
@export var provide_reflections: bool = false

var pose := ZzModernWeaponPose.new()
var weapon_id: StringName = &""
var arsenal: GSWeaponArsenal = null
## Ground speed of the carrier, m/s, set by the host each frame; drives the bob.
var carrier_speed: float = 0.0
## Where a fitting's attachments are read from; [method bind] takes the arsenal's when it has one.
var attachments: GSWeaponAttachments = null
## What is fitted to the gun in hand (a fitting for another weapon id is ignored).
var fitting := GSWeaponFitting.make(&"")
## The scope overlay's mode while a magnifying optic is fitted (2: the overlay covers the screen).
var scope_mode: int = 2

## Aim fraction from which a scope is up to the eye: the weapon is hidden and the overlay drawn.
const SCOPED_AT := 0.95
## Where in the reload motion the old magazine leaves the gun and the new one seats (fractions of its length), so the
## foley lands on the hands: the keys in [ZzModernWeaponPose] drop the magazine near a quarter and seat it near two thirds.
const RELOAD_OUT_AT := 0.28
const RELOAD_IN_AT := 0.68

var _animated := Node3D.new()
var _holder := Node3D.new()
var _muzzle := Node3D.new()
var _model: Node3D = null
## Named parts split off the model ({name: [node, rest position, model-to-mesh basis]}); empty for most guns.
var _parts: Dictionary = {}
var _arms := ZzViewArms.new()
var _audio := AudioStreamPlayer3D.new()
var _quiet: bool = false
var _cues: Array = []  # [seconds left, kind] pairs, run by [method step]
var _scope_zoom: float = 0.0
var _reload_seen: float = -1.0


func _init() -> void:
	name = "ZzViewModel"
	_animated.name = "Animated"
	_holder.name = "Holder"
	_muzzle.name = "Muzzle"
	add_child(_arms)
	add_child(_animated)
	_animated.add_child(_holder)
	_holder.add_child(_muzzle)
	_audio.name = "Audio"
	add_child(_audio)


func _ready() -> void:
	set_process(auto_process)
	if provide_reflections:
		ZzReflectionSource.attach_probe(self)


## Listens to an arsenal. Call once; [method unbind] first to move to another.
func bind(source: GSWeaponArsenal) -> void:
	unbind()
	arsenal = source
	if arsenal == null:
		return
	arsenal.used.connect(_on_used)
	arsenal.dry_used.connect(_on_dry)
	arsenal.reload_started.connect(_on_reload_started)
	arsenal.switched.connect(_on_switched)
	arsenal.carried_changed.connect(_on_carried_changed)
	if arsenal.attachments != null:
		attachments = arsenal.attachments
	var def := arsenal.current_def()
	if def != null:
		fitting = arsenal.fitting_at(arsenal.current_slot())
		show_weapon(def.id, false)


func unbind() -> void:
	if arsenal != null and is_instance_valid(arsenal):
		arsenal.used.disconnect(_on_used)
		arsenal.dry_used.disconnect(_on_dry)
		arsenal.reload_started.disconnect(_on_reload_started)
		arsenal.switched.disconnect(_on_switched)
		arsenal.carried_changed.disconnect(_on_carried_changed)
	arsenal = null


## Swaps the model. [param play_draw] starts the draw keys.
func show_weapon(id: StringName, play_draw: bool = true) -> void:
	if _model != null:
		_holder.remove_child(_model)
		_model.free()
		_model = null
	_parts = {}
	weapon_id = id
	pose.set_weapon(id)
	_model = ZzWeaponArt.instantiate(id)
	if _model == null:
		return
	_holder.add_child(_model)
	_parts = ZzWeaponArt.make_parts(_model, id)
	_dress()
	if play_draw:
		pose.draw(_seconds_for_ticks(arsenal.current_def().deploy_ticks) if _has_def() else 0.4)
		sound_requested.emit(ZzWeaponSound.DRAW, id, _muzzle.global_position)
	_apply()


func muzzle() -> Node3D:
	return _muzzle


## The weapon's transform in this node's frame (hold and pose offset applied): what the arms hold and what tools/export_anim_tracks.gd bakes.
func weapon_transform() -> Transform3D:
	return _animated.transform


## The drawn node of a named part split off the model (the pistol's slide), or null when the weapon has none.
func part_node(part: StringName) -> Node3D:
	if _parts.has(part) and is_instance_valid((_parts[part] as Array)[0]):
		return (_parts[part] as Array)[0] as Node3D
	return null


## Fits [param with] from [param catalogue] to the gun in hand and redresses it; a bound arsenal does this itself.
func show_fitting(catalogue: GSWeaponAttachments, with: GSWeaponFitting) -> void:
	attachments = catalogue
	fitting = with.duplicate_fitting() if with != null else GSWeaponFitting.make(weapon_id)
	_dress()
	_apply()


## The models, muzzle, eye line and zoom of [member fitting]. The view profile is rebuilt, not the pose's state.
func _dress() -> void:
	_quiet = false
	_scope_zoom = 0.0
	if _model == null:
		return
	pose.profile = ZzWeaponArt.view_profile(weapon_id)
	var fitted := fitting if fitting != null and fitting.weapon_id == weapon_id else null
	ZzAttachmentDress.dress(_model, weapon_id, attachments, fitted)
	_muzzle.position = ZzWeaponArt.muzzle_point(weapon_id)
	var tip := ZzAttachmentDress.marker(_model, GSWeaponAttachment.MOUNT_MUZZLE, "Tip")
	if tip != null:
		_muzzle.position = ZzAttachmentDress.point_in(_model, tip)
	var sight := ZzAttachmentDress.marker(_model, GSWeaponAttachment.MOUNT_OPTIC, "Sight")
	if sight != null:
		var p := ZzAttachmentDress.point_in(_model, sight)
		pose.profile["aim"] = Vector3(-p.x, -p.y, -float(sight.get_meta(&"relief", ZzWeaponArt.SIGHT_RELIEF)) - p.z)
	_quiet = bool(ZzAttachmentDress.fitted_param(attachments, fitted, GSWeaponAttachment.PARAM_SUPPRESSED, false))
	var zoom := float(ZzAttachmentDress.fitted_param(attachments, fitted, GSWeaponAttachment.PARAM_ZOOM, 0.0))
	if zoom > 0.0:
		_scope_zoom = zoom
		pose.profile["zoom"] = zoom
		pose.profile["scoped"] = true


## Whether the gun in hand fires quietly, by its own art or a fitted suppressor.
func is_quiet() -> bool:
	return _quiet or ZzWeaponArt.is_suppressed(weapon_id)


## Scope overlay contract ([code]gs_weapon_scope_overlay.gd[/code] follows these): a fitted magnifying optic.
func has_scope() -> bool:
	return _scope_zoom > 0.0


func is_scoped() -> bool:
	return has_scope() and pose.aim_amount() >= SCOPED_AT


func scope_fraction() -> float:
	return smoothstep(0.6, 1.0, pose.aim_amount()) if has_scope() else 0.0


func scope_lens_scale() -> float:
	return lerpf(0.3, 1.0, ease(pose.aim_amount(), 0.4))


func scope_style() -> Dictionary:
	return {}


func has_model() -> bool:
	return _model != null


func aim(held: bool) -> void:
	pose.set_aim(held)


func aim_fov_scale() -> float:
	return pose.fov_scale()


## The holster plays the draw backwards; the host calls it when a switch begins.
func holster() -> void:
	pose.holster(_seconds_for_ticks(arsenal.current_def().holster_ticks) if _has_def() else 0.3)


## Turns the weapon over in the hand (a host binds it to an inspect key); a no-op mid draw, reload or swing.
func inspect() -> void:
	pose.inspect()


func _process(delta: float) -> void:
	step(delta)


## One presentation step (seconds). Public so a test or a sheet can run a fixed time.
func step(delta: float) -> void:
	pose.advance(delta, carrier_speed)
	_run_cues(delta)
	_watch_magazine()
	_apply()
	_arms.step(carrier_speed, delta)


func _run_cues(delta: float) -> void:
	if _cues.is_empty():
		return
	if not pose.is_reloading():  # a switch or an end cut the reload short: its remaining cues are void
		_cues.clear()
		return
	var i := _cues.size() - 1
	while i >= 0:  # backwards, so a due cue can leave the list without a scratch array
		var cue: Array = _cues[i]
		cue[0] -= delta
		if cue[0] <= 0.0:
			_cues.remove_at(i)
			_sound(cue[1])
		i -= 1


## Fires the magazine cues as the reload's progress crosses them (whoever started the reload: the arsenal or a test).
func _watch_magazine() -> void:
	var now := pose.reload_progress()
	if now >= 0.0 and _reload_seen >= 0.0:
		if _reload_seen < RELOAD_OUT_AT and now >= RELOAD_OUT_AT:
			_magazine_cue(ZzWeaponSound.RELOAD)
		if _reload_seen < RELOAD_IN_AT and now >= RELOAD_IN_AT:
			_magazine_cue(ZzWeaponSound.RELOAD_IN)
	_reload_seen = now


## The reload's magazine, seen: the old one drops on the first cue, the new one slides in on the second. Only a gun that has one.
func _magazine_cue(kind: StringName) -> void:
	if ZzWeaponArt.reload_class_of(weapon_id) in [&"revolver", &"tube", &"bolt"] or _model == null:
		return
	var well: Vector3 = ZzWeaponArt.socket_points(weapon_id).get("magazine", Vector3.ZERO)
	if well == Vector3.ZERO or not _holder.is_inside_tree():
		return
	var size := Vector3(0.026, 0.11, 0.04) if ZzWeaponArt.motion_of(weapon_id) == &"gun" and ZzWeaponArt.TABLE[weapon_id].get("style", "") != "pistol" else Vector3(0.022, 0.08, 0.03)
	if kind == ZzWeaponSound.RELOAD:
		ZzShotFx.magazine_local(_holder, well, size)
	elif kind == ZzWeaponSound.RELOAD_IN:
		ZzShotFx.magazine_insert(_holder, well, 0.24, size)


func _apply() -> void:
	if pose.profile.is_empty():
		return
	var off := pose.offset()
	# The gun rests turned a little in and canted (the style's "rot", degrees yaw and roll) so the firing hand and the
	# fore-end are not hidden behind the receiver; aiming squares it up.
	var rot: Vector3 = pose.profile.get("rot", Vector3.ZERO) * (1.0 - pose.aim_amount())
	var rest := Transform3D(Basis.from_euler(Vector3(deg_to_rad(rot.x), deg_to_rad(rot.y), deg_to_rad(rot.z))), pose.hold())
	# A rotation about the grip, not about the camera: the origin is the grip, so applying the
	# offset in the weapon's own frame turns the gun in the hand instead of swinging it across the
	# screen.
	_animated.transform = rest * off
	_apply_parts()
	var scoped := is_scoped()
	_animated.visible = not scoped
	_arms.visible = show_arms and not scoped
	var support_z := float(pose.profile["support"])
	_arms.hold(_animated, weapon_id, Vector3(0.0, -0.05, 0.03), Vector3(-0.02, -0.03, support_z) if support_z != 0.0 else Vector3.INF)


## Offsets a named part along the model's own axes (+Z is rearward); false when the model has no such part.
func set_part_offset(part: StringName, offset: Vector3) -> bool:
	if not _parts.has(part):
		return false
	var p: Array = _parts[part]
	if is_instance_valid(p[0]):
		(p[0] as Node3D).position = (p[1] as Vector3) + (p[2] as Basis) * offset
	return true


func _apply_parts() -> void:
	if not _parts.is_empty():
		set_part_offset(&"slide", Vector3(0.0, 0.0, ZzWeaponArt.slide_travel(weapon_id) * pose.slide_back()))


func _has_def() -> bool:
	return arsenal != null and arsenal.current_def() != null


func _interval_seconds() -> float:
	return _seconds_for_ticks(arsenal.current_def().use_interval_ticks) if _has_def() else 0.14


func _seconds_for_ticks(ticks: int) -> float:
	var rate := float(arsenal.tick_rate) if arsenal != null else 64.0
	return float(arsenal.ticks_for(arsenal.current_def(), ticks)) / rate if arsenal != null and arsenal.current_def() != null else float(ticks) / rate


func _on_used(outcome: GSWeaponOutcome) -> void:
	if outcome == null or not outcome.used:
		return
	var b := arsenal.current_def().tuning as GSWeaponBallistics if _has_def() else null
	if outcome.recoil_signed and b != null:
		pose.follow_weapon(_interval_seconds(), outcome.recoil_recovery)
		play_shot(outcome.recoil.x / maxf(b.recoil_pitch, 0.01), outcome.recoil.y / maxf(b.recoil_yaw, 0.01))
	else:
		play_shot(float(outcome.recoil.length()) if outcome.recoil != Vector2.ZERO else 1.0)
	var slot := arsenal.current()
	pose.slide_locked = slot != null and slot.magazine <= 0 and not _parts.is_empty()


## A use happened: kick, flash, tracer and impact, sound. Also what a test calls.
func play_shot(strength: float = 1.0, yaw_dir: float = NAN) -> void:
	pose.fire(strength, yaw_dir)
	_apply()
	if pose.motion != &"gun":
		return
	ZzShotFx.flash(_muzzle, (0.35 if is_quiet() else 1.0) + 0.3 * pose.kick_amount(), weapon_id, true, _quiet)
	if is_inside_tree() and ZzWeaponArt.ejects(weapon_id):
		ZzShotFx.shell(get_tree().current_scene if get_tree().current_scene != null else get_tree().root, _holder.to_global(ZzWeaponArt.ejection_point(weapon_id)), _holder.global_basis.x)
	flashed.emit(weapon_id)
	_sound(ZzWeaponSound.FIRE)
	if not show_tracers or not is_inside_tree():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var from := _muzzle.global_position
	var origin := cam.global_position
	var far := origin + (-cam.global_basis.z) * 80.0
	var query := PhysicsRayQueryParameters3D.create(origin, far)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var end: Vector3 = hit["position"] if not hit.is_empty() else far
	ZzShotFx.tracer(get_tree().current_scene if get_tree().current_scene != null else get_tree().root, from, end)
	if not hit.is_empty():
		ZzShotFx.impact(get_tree().current_scene if get_tree().current_scene != null else get_tree().root, end, hit["normal"])


func _on_dry(_slot: int) -> void:
	_sound(ZzWeaponSound.DRY)


## How long the reload really runs: a per-round reload is the start plus one round time per missing
## round, so the motion must span all of it, not just the first round.
func reload_seconds_for(def: GSWeaponDef, space: int) -> float:
	var ticks := def.reload_ticks
	if def.reload_per_round:
		ticks = def.reload_start_ticks + def.reload_ticks * maxi(space, 1)
	return _seconds_for_ticks(ticks)


func _on_reload_started(_slot: int) -> void:
	var seconds := 1.6
	if _has_def():
		seconds = reload_seconds_for(arsenal.current_def(), arsenal.current().magazine_space())
	var slot := arsenal.current() if arsenal != null else null
	pose.start_reload(seconds, slot != null and slot.magazine <= 0)
	_cues.clear()
	if _has_def() and arsenal.current_def().reload_per_round:
		_sound(ZzWeaponSound.RELOAD)  # a tube is fed shell by shell: one cue as the loading starts
		return
	_cues.append([seconds * RELOAD_OUT_AT, ZzWeaponSound.RELOAD])
	_cues.append([seconds * RELOAD_IN_AT, ZzWeaponSound.RELOAD_IN])


func _on_switched(_from: int, _to: int) -> void:
	if _has_def():
		fitting = arsenal.fitting_at(arsenal.current_slot())
		show_weapon(arsenal.current_def().id, true)


## A fit, a pickup or a drop: redress when the fitting in hand changed.
func _on_carried_changed() -> void:
	if not _has_def() or arsenal.current_def().id != weapon_id:
		return
	var now := arsenal.fitting_at(arsenal.current_slot())
	if now.key() != fitting.key() or now.weapon_id != fitting.weapon_id:
		fitting = now
		_dress()
		_apply()


func _sound(kind: StringName) -> void:
	var at := _muzzle.global_position if _muzzle.is_inside_tree() else Vector3.ZERO
	sound_requested.emit(kind, weapon_id, at)
	if play_builtin_sounds and is_inside_tree():
		var stream := ZzWeaponSound.stream_for(weapon_id, kind)
		if stream != null:
			_audio.stream = stream
			_audio.play()
