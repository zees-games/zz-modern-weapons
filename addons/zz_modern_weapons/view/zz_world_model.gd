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
## The model's own transform under this node (the art's), which the sling moves it away from.
var _model_rest := Transform3D.IDENTITY
## The figure that owns [member carry], found up the tree on first need (null: none, the gun is hidden for a switch instead).
var _figure: Node3D = null
## Seconds into a carried reload (-1 for none), on the same clock as the body's hand path, and the magazine held in the hand.
var _reload_clock: float = -1.0
var _held_mag: MeshInstance3D = null
## The strap shown whenever a figure carries a long gun (made on first use): grown in only as the gun settled on the back,
## the gun sat there with no strap for half a second (judged zz_m4 r19 f30).
var _strap: ZzSlingStrap = null
## How far the gun hand has let go of the strap with the gun slung (0 holding, 1 hanging).
var _relax := 0.0
## How far the gun has gone over the shoulder onto the back (0 in the hand, 1 slung), on its own clock
## (), and whether this model is holding the carry's swap up for it during a draw.
var _sling := 0.0
var _holding := false
## What the step reads of the weapon in hand, set by [method set_weapon]: whether it has a sling, the sling's two swivels
## (model space), whether it feeds from a box magazine, and the support hand's reach (0 for none).
var _slings := false
var _swivels := PackedVector3Array([Vector3.ZERO, Vector3.ZERO])
var _boxed := false
var _support_z := 0.0

## How far the carry must have raised the gun before a shot's flash and tracer show, and the longest they wait for it:
## from the low ready the muzzle points at the floor, and a tracer from there would leave the barrel sideways.
const SHOT_RAISED_AT := 0.85
const SHOT_WAIT_SECONDS := 0.25
## The dropped magazine's throw (m/s), forward and out to the gun side, so it falls clear of the legs.
const MAG_THROW_SPEED := 1.2
const UNSLUNG := [&"pistol"]
## A slung gun's change of weapon, for the gun hand: up to the strap at the front of the gun-side shoulder (a 1.8 m figure's frame, metres), muzzle up, so the hand lifts the gun beside the body and stays on the strap while it is on the back.
## The stock swap drops the hand to the hip, so the gun rose to the shoulder in no hand (judged zz_m4 holster D1, D2); 0.88 up held the hand at the chin (r6 holster D1).
## The gun now stays in this hand for the whole swap, in front of the gun-side shoulder.
const SLING_HAND_GRIP := Vector3(0.24, 0.80, -0.10)
const SLING_HAND_TURN := Vector3(70.0, -15.0, 0.0)

static var _x_world: Object = GSNativeHooks.make(&"GSSimModernWorld", "carried weapons do not move")


func _init() -> void:
	name = "ZzWorldModel"
	pose.scale_factor = motion_scale
	_muzzle.name = "Muzzle"
	add_child(_muzzle)


func _ready() -> void:
	set_process(true)
	if ClassDB.class_exists(&"GSSimModernFrame"):
		add_child(ClassDB.class_call_static(&"GSSimModernFrame", &"of_world"))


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
	_slings = carry_class(id) not in UNSLUNG
	_swivels = PackedVector3Array(ZzSlingStrap.swivels(id))
	_boxed = _box_magazine()
	_support_z = float(ZzWeaponArt.view_profile(id).get("support", 0.0)) if ZzWeaponArt.TABLE.has(id) else 0.0
	if carry != null:
		carry.set_class(carry_style(id))
	_model = ZzWeaponArt.instantiate(id)
	if _model == null:
		return
	add_child(_model)
	_model_rest = _model.transform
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


## [method carry_class]'s stance, with a slung gun's change of weapon ([constant SLING_HAND_GRIP]); null as there.
static func carry_style(id: StringName) -> GSHumanoidCarry:
	var kind: Variant = carry_class(id)
	if kind == null:
		return null
	var style := GSHumanoidCarry.for_class(kind)
	if style != null and kind not in UNSLUNG:
		style.swap_grip = SLING_HAND_GRIP
		style.swap_turn = SLING_HAND_TURN
	return style


## Drives [param c] (a figure's carry) from this model's state from now on.
func bind_carry(c: GSHumanoidCarryPose) -> void:
	carry = c
	_figure = null
	pose.body_keys = carry != null
	if carry != null:
		carry.set_class(carry_style(weapon_id))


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
		carry.switching = switching or _holding


## One use seen from outside: the kick or swing, the flash, the sound. With a bound carry still at the low ready, the
## kick, tracer and case wait (up to [constant SHOT_WAIT_SECONDS]) while it snaps the gun up; the sound and the flash do
## not (a held flash showed 7 frames after the shooter's own, judged zz_m4 r18). Uses seen during the wait are one shot.
func play_use() -> void:
	if carry != null:
		carry.fired()
	if pose.motion != &"gun" or not is_inside_tree():
		pose.fire(1.0)
		return
	sound_requested.emit(ZzWeaponSound.FIRE, weapon_id, _muzzle.global_position)
	if carry != null and carry.aim < SHOT_RAISED_AT:
		if _shot_wait < 0.0:
			_shot_wait = SHOT_WAIT_SECONDS
			_flash()
		return
	_flash()
	_shot_effects()


func _flash() -> void:
	ZzShotFx.flash(_muzzle, 0.15 if _quiet or ZzWeaponArt.is_suppressed(weapon_id) else 0.35, weapon_id, false, _quiet)


## The kick, tracer and case of a shot (its flash is [method _flash], shown when the use is seen).
func _shot_effects() -> void:
	_shot_wait = -1.0
	pose.fire(1.0)
	if carry != null:
		carry.fired()
	if is_inside_tree():
		var from := _muzzle.global_position
		var axis := -_muzzle.global_basis.z
		var far := from + axis * 60.0
		var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, far))
		var _t := ZzShotFx.tracer(self, from, hit["position"] if not hit.is_empty() else far)
		if ZzWeaponArt.ejects(weapon_id):
			var _s := ZzShotFx.shell(self, to_global(ZzWeaponArt.ejection_point(weapon_id)), global_basis.x)


## One frame: the pose, the gun over the shoulder and back with its strap, the magazine in the hand and a held-back shot.
## gs-sim's; it calls [method _make_strap], [method _make_held_mag], [method _magazine_cue] and [method _shot_effects].
func step(delta: float) -> void:
	if _x_world != null:
		_x_world.step(self, delta)  # perf-lint: allow dynamic_call optional native class, one call per frame


## The strap, made on first use.
func _make_strap() -> void:
	_strap = ZzSlingStrap.new()
	add_child(_strap)


## The magazine the off hand carries through a reload, made on first use.
func _make_held_mag() -> void:
	_held_mag = ZzShotFx.magazine_prop(_mag_size(), ZzMagazineCut.loose_magazine(weapon_id))
	add_child(_held_mag)


## The figure whose `carry` is [member carry]: the first ancestor holding it.
func _carrier() -> Node3D:
	if _figure != null and is_instance_valid(_figure) and _figure.is_ancestor_of(self):
		return _figure
	_figure = null
	var n := get_parent()
	while n != null:
		if n is Node3D and n.get(&"carry") == carry:
			_figure = n as Node3D
			break
		n = n.get_parent()
	return _figure


## Where the off hand goes, in world space, for [method GSPlayerFigure.set_support_grip] (call it every frame after [method step]):
## the foregrip, or Vector3.INF for a one-handed weapon. Without it the figure's off arm hangs at its side.
func support_grip() -> Vector3:
	return _x_world.support_grip(self) if _x_world != null else Vector3.INF  # perf-lint: allow dynamic_call optional native class, one call per frame


func _box_magazine() -> bool:
	return not ZzWeaponArt.magazine_of(weapon_id).is_empty()


func _mag_size() -> Vector3:
	var pistol := String(ZzWeaponArt.TABLE.get(weapon_id, {}).get("style", "")) == "pistol"
	return Vector3(0.026, 0.11, 0.04) if ZzWeaponArt.motion_of(weapon_id) == &"gun" and not pistol else Vector3(0.022, 0.08, 0.03)


func _magazine_cue(drop: bool) -> void:
	if _model == null or not is_inside_tree() or not _box_magazine():
		return
	var well: Vector3 = ZzWeaponArt.socket_points(weapon_id).get("magazine", Vector3.ZERO)
	var look := ZzMagazineCut.loose_magazine(weapon_id)
	var size := look.get_aabb().size if look != null else _mag_size()
	if drop:
		# The dropped magazine is top-level, so it takes the world model's size itself.
		var grow := global_basis.get_scale().x
		var out := -global_basis.z.slide(Vector3.UP).normalized() + global_basis.x.slide(Vector3.UP).normalized()
		var mag := ZzShotFx.magazine(self, to_global(well), size * grow,
				out.normalized() * MAG_THROW_SPEED if out.is_finite() else Vector3.ZERO,
				_carrier().global_position.y if _carrier() != null else -INF, look)
		# The box is already built at size * grow; only the model-space cut-out needs the scale (else the box grew twice).
		if mag != null and look != null:
			mag.scale = Vector3.ONE * grow
	else:
		ZzShotFx.magazine_insert(self, well, 0.24, size, look)
