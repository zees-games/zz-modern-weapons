class_name ZzWorldModel
extends Node3D

## The third-person weapon a watcher sees in the carrier's hand, fed by the replicated fields ([ZzWeaponNet]),
## moving with the same [ZzModernWeaponPose] at world scale. It casts a shadow and never reads the arsenal;
## [method apply_net] takes the replicated object and the weapon id the game resolved from the slot.

signal sound_requested(kind: StringName, weapon_id: StringName, at: Vector3)

## The world model hangs off a hand, and a hand is smaller in the picture than a view model is in
## the camera's: the same motion at this fraction of the distance.
@export var motion_scale: float = 0.6
@export var reload_seconds: float = 1.6
@export var deploy_seconds: float = 0.4

var pose := ZzModernWeaponPose.new()
var weapon_id: StringName = &""
## The carrier's [GSHumanoidCarryPose] (its figure's `carry`), when the game gives it: this model tells it what the gun is doing
## (raised, reloading, swapping, fired) so the body shoulders, reloads and swaps with the gun instead of holding the low ready.
var carry: GSHumanoidCarryPose = null

var _model: Node3D = null
var _muzzle := Node3D.new()
var _last_seq: int = -1
var _was_reloading: bool = false
var _was_switching: bool = false
var _was_pose: int = 0
var _quiet: bool = false
var _reload_seen: float = -1.0
## Outside shot effects waiting for the carrier's body to bring the gun up (seconds left, or -1 for none).
var _shot_wait: float = -1.0

## How far the carry must have raised the gun before a shot's flash and tracer show, and the longest they wait for it:
## from the low ready the muzzle points at the floor, and a tracer from there would leave the barrel sideways.
const SHOT_RAISED_AT := 0.5
const SHOT_WAIT_SECONDS := 0.08
## How far a bound carry's weapon-change stance must have gone before the gun leaves the hand (it is put away), and back.
const STOWED_AT := 0.95


func _init() -> void:
	name = "ZzWorldModel"
	pose.scale_factor = motion_scale
	_muzzle.name = "Muzzle"
	add_child(_muzzle)


func set_weapon(id: StringName) -> void:
	if id == weapon_id and _model != null:
		return
	if _model != null:
		remove_child(_model)
		_model.free()
		_model = null
	weapon_id = id
	_quiet = false
	pose.scale_factor = motion_scale
	pose.set_weapon(id)
	if carry != null:
		carry.set_class(carry_class(id))
	_model = ZzWeaponArt.instantiate(id)
	if _model == null:
		return
	add_child(_model)
	_muzzle.position = ZzWeaponArt.muzzle_point(id)
	for n in _model.find_children("*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func muzzle() -> Node3D:
	return _muzzle


## The stance a weapon is carried in ([GSHumanoidCarry] class), from its hand pose; null for a blade or a thrown weapon.
static func carry_class(id: StringName) -> Variant:
	var kind := ZzViewArms.kind_of(id)
	if kind in ZzViewArms.ONE_HAND:
		return null
	if kind == &"launcher":
		return &"heavy"
	if kind == &"rifle" and String(ZzWeaponArt.TABLE.get(id, {}).get("style", "")) == "smg":
		return &"smg"
	return kind


## Drives [param c] (a figure's carry) from this model's state from now on.
func bind_carry(c: GSHumanoidCarryPose) -> void:
	carry = c
	pose.body_keys = carry != null
	if carry != null:
		carry.set_class(carry_class(weapon_id))


## Shows [param with]'s attachments from [param catalogue] on the model (a fitting for another weapon shows none).
func set_fitting(catalogue: GSWeaponAttachments, with: GSWeaponFitting) -> void:
	if _model == null:
		return
	var fitted := with if with != null and with.weapon_id == weapon_id else null
	ZzAttachmentDress.dress(_model, weapon_id, catalogue, fitted)
	var tip := ZzAttachmentDress.marker(_model, GSWeaponAttachment.MOUNT_MUZZLE, "Tip")
	_muzzle.position = ZzAttachmentDress.point_in(_model, tip) if tip != null else ZzWeaponArt.muzzle_point(weapon_id)
	_quiet = bool(ZzAttachmentDress.fitted_param(catalogue, fitted, GSWeaponAttachment.PARAM_SUPPRESSED, false))


## Feed it every snapshot. The first call only learns the counter, so a player who walks into
## view does not appear to fire the shots they fired before.
func apply_net(source: Object, id: StringName) -> void:
	if source == null:
		return
	set_weapon(id)
	var state := ZzWeaponNet.read(source)
	var seq: int = state["seq"]
	if _last_seq >= 0:
		var uses := ZzWeaponNet.uses_between(_last_seq, seq)
		if uses > 0:
			play_use()
	_last_seq = seq
	var reloading: bool = state["reloading"]
	if reloading and not _was_reloading:
		pose.start_reload(reload_seconds)
		sound_requested.emit(ZzWeaponSound.RELOAD, weapon_id, global_position)
	elif _was_reloading and not reloading:
		pose.cancel_reload()
	_was_reloading = reloading
	var switching: bool = state["switching"]
	if switching and not _was_switching:
		pose.holster(0.3)
	elif _was_switching and not switching:
		pose.draw(deploy_seconds)
		sound_requested.emit(ZzWeaponSound.DRAW, weapon_id, global_position)
	_was_switching = switching
	var pose_now: int = state["pose"]
	if pose_now != _was_pose:
		pose.set_aim(pose_now == ZzWeaponNet.POSE_AIM)
		if pose_now == ZzWeaponNet.POSE_INSPECT:
			pose.inspect()
	_was_pose = pose_now
	if carry != null:
		carry.raised = pose_now == ZzWeaponNet.POSE_AIM
		carry.reloading = reloading
		carry.switching = switching


## One use seen from outside: the kick or swing, the flash, the sound. With a bound carry still at the low ready, the
## flash, tracer and case wait (up to [constant SHOT_WAIT_SECONDS]) until it has brought the gun up; the sound does not.
func play_use() -> void:
	pose.fire(1.0)
	if carry != null:
		carry.fired()
	if pose.motion != &"gun" or not is_inside_tree():
		return
	sound_requested.emit(ZzWeaponSound.FIRE, weapon_id, _muzzle.global_position)
	if carry != null and carry.aim < SHOT_RAISED_AT:
		_shot_wait = SHOT_WAIT_SECONDS
		return
	_shot_effects()


func _shot_effects() -> void:
	_shot_wait = -1.0
	if is_inside_tree():
		ZzShotFx.flash(_muzzle, 0.15 if _quiet or ZzWeaponArt.is_suppressed(weapon_id) else 0.35, weapon_id, false, _quiet)
		var from := _muzzle.global_position
		var axis := -_muzzle.global_basis.z
		var far := from + axis * 60.0
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, far))
		var _t := ZzShotFx.tracer(self, from, hit["position"] if not hit.is_empty() else far)
		if ZzWeaponArt.ejects(weapon_id):
			var _s := ZzShotFx.shell(self, to_global(ZzWeaponArt.ejection_point(weapon_id)), global_basis.x)


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	pose.advance(delta, 0.0)
	_watch_magazine()
	transform = Transform3D(Basis.IDENTITY, Vector3.ZERO) * pose.offset()
	if _model != null:
		# A carried gun is put away at the end of the body's lowering and taken out at the start of the raise.
		_model.visible = carry == null or not (carry.switching and carry.swap >= STOWED_AT)
	if _shot_wait >= 0.0:
		_shot_wait -= delta
		if _shot_wait < 0.0 or carry == null or carry.aim >= SHOT_RAISED_AT:
			_shot_effects()


## Where the off hand goes, in world space, for [method GSPlayerFigure.set_support_grip] (call it every frame after [method step]):
## the foregrip, or Vector3.INF for a one-handed weapon. Without it the figure's off arm hangs at its side.
func support_grip() -> Vector3:
	if _model == null or not ZzWeaponArt.TABLE.has(weapon_id) or not is_inside_tree():
		return Vector3.INF
	var z := float(ZzWeaponArt.view_profile(weapon_id).get("support", 0.0))
	if z == 0.0:
		return Vector3.INF
	return to_global(Vector3(-0.02, -0.03, z))


## The reload's magazine seen from outside: the old one leaves the magwell, the new one slides in.
func _watch_magazine() -> void:
	var now := pose.reload_progress()
	if now >= 0.0 and _reload_seen >= 0.0:
		if _reload_seen < ZzViewModel.RELOAD_OUT_AT and now >= ZzViewModel.RELOAD_OUT_AT:
			_magazine_cue(true)
		if _reload_seen < ZzViewModel.RELOAD_IN_AT and now >= ZzViewModel.RELOAD_IN_AT:
			_magazine_cue(false)
	_reload_seen = now


func _magazine_cue(drop: bool) -> void:
	if _model == null or not is_inside_tree() or ZzWeaponArt.reload_class_of(weapon_id) in [&"revolver", &"tube", &"bolt"]:
		return
	var well: Vector3 = ZzWeaponArt.socket_points(weapon_id).get("magazine", Vector3.ZERO)
	if well == Vector3.ZERO:
		return
	var pistol := String(ZzWeaponArt.TABLE[weapon_id].get("style", "")) == "pistol"
	var size := Vector3(0.026, 0.11, 0.04) if ZzWeaponArt.motion_of(weapon_id) == &"gun" and not pistol else Vector3(0.022, 0.08, 0.03)
	if drop:
		ZzShotFx.magazine(self, to_global(well), size)
	else:
		ZzShotFx.magazine_insert(self, well, 0.24, size)
