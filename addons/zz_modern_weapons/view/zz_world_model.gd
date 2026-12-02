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
## How far the gun hand has let go of the strap with the gun slung (0 holding, 1 hanging; [constant RELAXED_GRIP]).
var _relax := 0.0
## How far the gun has gone over the shoulder onto the back (0 in the hand, 1 slung), on its own clock
## ([constant SLING_OVER_SECONDS]), and whether this model is holding the carry's swap up for it during a draw.
var _sling := 0.0
var _holding := false

## How far the carry must have raised the gun before a shot's flash and tracer show, and the longest they wait for it:
## from the low ready the muzzle points at the floor, and a tracer from there would leave the barrel sideways.
const SHOT_RAISED_AT := 0.85
const SHOT_WAIT_SECONDS := 0.25
## How fast (aim per second, on top of the body's own ease) a shot from the low ready snaps the gun up to fire.
const SHOT_RAISE_RATE := 2.5
## How far a bound carry's weapon-change stance must have gone before a gun with no sling leaves the hand, and back.
const STOWED_AT := 0.95
## A carried long gun is slung on the back for a weapon change instead of vanishing from the hand: over the body's
## swap the gun hand lifts it muzzle-up in front of the gun-side shoulder ([constant SLING_HAND_GRIP]); then
## ([constant SLING_OVER_SECONDS]) it goes over that shoulder (a curve [constant SLING_SWING] of the height out past the hand) to the back,
## [constant SLING_UP] of the height up and [constant SLING_OUT] behind (on a backpack's face, not in it), muzzle up over the
## gun-side shoulder and leaning [constant SLING_TILT_DEG] out from the head, carried side-on (the receiver's flat against the
## pack, [constant SLING_ACROSS] toward the gun side), with a [ZzSlingStrap] from its swivels around the body; the raise brings
## it back the same way. Lying flat (the sights to the back), its magazine, grip and stock went 25 cm into the bedroll at any
## distance that kept the optic out (judged zz_m4 holster; 930 sampled rifle points inside the body, 0 side-on). Leaning
## toward the off shoulder, it crossed behind the head on the way and its grip sank into the pack (judged zz_m4 f28/f64).
## The off hand lets go from [constant SLING_FROM] of the swap. A pistol is holstered, which is not drawn: it is hidden.
const SLING_FROM := 0.05
const SLING_UP := 0.44
## 0.28 left the receiver and stock inside the pack with only the optic on its face (judged zz_m4 holster); side-on, 0.40 is
## the least that clears the bedroll; 0.43 still read as lying in it, the bedroll vanishing under it (r20).
const SLING_OUT := 0.47
## Toward the gun side, so the muzzle clears the head: 0.05 left it over the cap and the stock out left of the waist (r20).
const SLING_ACROSS := 0.14
## 35 deg at 0.5 up stood the muzzle beside the cap, read as over the head from the front (judged zz_m4 holster).
const SLING_TILT_DEG := 50.0
## 0.15 brought the barrel across the cheek mid-swing (judged zz_m4 r20 f14-16).
const SLING_SWING := 0.22
## The swing over the shoulder, after the hand has lifted the gun there: on the body's 0.35 s swap it took four
## frames, read as a teleport both ways (judged zz_m4 r6 holster f24-28, f62-63).
const SLING_OVER_SECONDS := 0.45
## Off the back on a draw: quicker, so the watcher's draw ends near the first person's 0.4 s one (zz_m4 r7 holster D1).
const SLING_OFF_SECONDS := 0.25
## The slung gun's turn before its tilt: muzzle up, sights to the off side, its flat against the back.
const SIDE_ON := Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, -1, 0))
## The dropped magazine's throw (m/s), forward and out to the gun side, so it falls clear of the legs.
const MAG_THROW_SPEED := 1.2
const UNSLUNG := [&"pistol"]
## A slung gun's change of weapon, for the gun hand: up to the strap at the front of the gun-side shoulder (a 1.8 m
## figure's frame, metres), muzzle up, so the hand lifts the gun beside the body and stays on the strap while it is on
## the back. The stock swap drops the hand to the hip, so the gun rose to the shoulder in no hand and the empty hands
## stayed in a carry pose round no gun (judged zz_m4 holster D1, D2).
## 0.88 up held the hand at the chin, and the gun swung out to the shoulder away from it (judged zz_m4 r6 holster D1):
## the gun now stays in this hand for the whole swap, in front of the gun-side shoulder.
const SLING_HAND_GRIP := Vector3(0.24, 0.80, -0.10)
const SLING_HAND_TURN := Vector3(70.0, -15.0, 0.0)
## Once the gun is on the back the gun hand lets go of the strap and hangs by the side over [constant RELAX_SECONDS],
## and is back at the strap [constant REACH_SECONDS] into the draw: held at the strap the whole time, the empty hand
## stayed at the chin in a carry pose round no gun (judged zz_m4 r6 holster D2).
const RELAXED_GRIP := Vector3(0.24, 0.56, -0.04)
const RELAXED_TURN := Vector3(-70.0, 0.0, 0.0)
const RELAX_SECONDS := 0.3
const REACH_SECONDS := 0.12
## Where in a carried reload (shares of [constant GSHumanoidCarryPose.RELOAD_PATH], the body's hand path) the old magazine
## drops from the magwell, the hand takes the new one at the belt, and seats it in the magwell.
const MAG_DROP_AT := 0.15
const MAG_TAKEN_AT := 0.4
const MAG_SEATED_AT := 0.72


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


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	pose.advance(delta, 0.0)
	# Keep the host's scale (ZzWeaponArt.third_person_scale): replacing the whole transform reset every
	# world model to 1.0, so no third-person size ever reached the screen (judged toy-sized, zz_m4).
	var off := pose.offset()
	transform = Transform3D(off.basis * Basis.from_scale(scale), off.origin)
	if _model != null:
		_sling_step(delta)
		_relax_hand(delta)
		_stow()
	if not _carried_reload(delta):
		_watch_magazine()
	if _shot_wait >= 0.0:
		_shot_wait -= delta
		if carry != null:
			carry.aim = move_toward(carry.aim, 1.0, delta * SHOT_RAISE_RATE)
		if _shot_wait < 0.0 or carry == null or carry.aim >= SHOT_RAISED_AT:
			_shot_effects()


## Whether the gun is wanted on the back: the carry's switch, or while this model holds that up, the replicated one.
func _asked_back() -> bool:
	return _was_switching if _holding else carry.switching


## The swing over the shoulder ([member _sling]): onto the back once the hand has the gun at the shoulder, off it once the
## hand is back at the strap. A draw holds the carry's swap at the shoulder until the gun is in the hand again, or the
## hand came down to the carry while the gun rose off the back by itself (judged zz_m4 r6 holster f62-66).
func _sling_step(delta: float) -> void:
	if carry == null:
		return
	if carry_class(weapon_id) in UNSLUNG or _carrier() == null:
		_sling = 0.0
	var back := _asked_back()
	if back and carry.swap >= 1.0:
		_sling = move_toward(_sling, 1.0, delta / SLING_OVER_SECONDS)
	elif not back and _relax <= 0.0:
		_sling = move_toward(_sling, 0.0, delta / SLING_OFF_SECONDS)
	if _sling > 0.0 and not back:
		_holding = true
		carry.switching = true
	elif _holding:
		_holding = false
		carry.switching = _was_switching


## The gun hand's change-of-weapon grip: at the strap while the gun goes onto the back or comes off it, hanging by the
## side while it is there ([member _relax]). Rewrites the carry's style only while it moves.
func _relax_hand(delta: float) -> void:
	if carry == null or carry.style == null or not carry.explicit or carry_class(weapon_id) in UNSLUNG:
		return
	var slung := _asked_back() and _sling >= 1.0
	var r := move_toward(_relax, 1.0 if slung else 0.0, delta / (RELAX_SECONDS if slung else REACH_SECONDS))
	if r == _relax:
		return
	_relax = r
	var e := smoothstep(0.0, 1.0, r)
	carry.style.swap_grip = SLING_HAND_GRIP.lerp(RELAXED_GRIP, e)
	carry.style.swap_turn = SLING_HAND_TURN.lerp(RELAXED_TURN, e)
	carry.set_class(carry.style)


## A switch seen from outside: a long gun goes onto the back and comes off it again ([member _sling]); a gun with
## no sling, or one whose figure is not found, is put away at the end of the body's lowering and taken out as the raise starts.
func _stow() -> void:
	var s := _sling if carry != null else 0.0
	var holder := _carrier() if carry != null and carry_class(weapon_id) not in UNSLUNG else null
	var fig := holder if s > 0.0 else null
	if fig == null:
		_model.transform = _model_rest
		_model.visible = carry == null or not (carry.switching and carry.swap >= STOWED_AT)
		if holder != null and _model.visible:
			_place_strap(holder, _height_of(holder), 0.0)
		elif _strap != null:
			_strap.visible = false
		return
	_model.visible = true
	var h := _height_of(fig)
	# Side-on: muzzle up (model -Z to the figure's +Y), sights to the off side (+Y to -X), the receiver flat on the pack.
	var turn := Basis(Vector3.BACK, -deg_to_rad(SLING_TILT_DEG)) * SIDE_ON
	var back := fig.global_transform * Transform3D(turn, Vector3(SLING_ACROSS * h, SLING_UP * h, SLING_OUT * h))
	back.basis = back.basis.orthonormalized() * Basis.from_scale(global_basis.get_scale())
	var from := global_transform * _model_rest
	var to := back * _model_rest
	# In the hand (which lifts it muzzle-up to the gun-side shoulder, SLING_HAND_GRIP) for the whole swap, then over that
	# shoulder onto the back: moved on its own from the lowering's start, it rose beside the body in no hand while the hands
	# stayed on the chest (judged zz_m4 r6 holster D1).
	var xf := from
	var u := smoothstep(0.0, 1.0, s)
	if u > 0.0:
		xf.basis = _blend(from.basis, to.basis, u)
		var into := fig.global_transform.affine_inverse()
		var a := into * from.origin
		var b := into * to.origin
		var side := Vector3(maxf(a.x, b.x) + SLING_SWING * h, maxf(a.y, b.y), 0.5 * (a.z + b.z))
		xf.origin = fig.global_transform * a.lerp(side, u).lerp(side.lerp(b, u), u)
	_model.global_transform = xf
	_place_strap(fig, h, u)


static func _height_of(fig: Node3D) -> float:
	return float(fig.get(&"height")) if fig.get(&"height") != null else 1.8


## The strap from the gun's swivels around [param fig], in the hand as on the back: one that showed only while slung popped
## in and out in a frame (judged zz_m4 r21 f14, f80). [param slung] is how far the gun has gone over the shoulder.
func _place_strap(fig: Node3D, h: float, slung: float) -> void:
	var amount := 1.0
	if _strap == null:
		_strap = ZzSlingStrap.new()
		add_child(_strap)
	var ends := ZzSlingStrap.swivels(weapon_id)
	var at := _model.global_transform * _model_rest.affine_inverse()
	_strap.place(fig.global_transform, h, at * ends[0], at * ends[1], amount, slung)


## A rotation blend that keeps the basis's scale (the world model is scaled to the figure).
static func _blend(a: Basis, b: Basis, w: float) -> Basis:
	var sc := a.get_scale().lerp(b.get_scale(), w)
	return Basis(a.get_rotation_quaternion().slerp(b.get_rotation_quaternion(), w)) * Basis.from_scale(sc)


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
	if _model == null or not ZzWeaponArt.TABLE.has(weapon_id) or not is_inside_tree():
		return Vector3.INF
	var z := float(ZzWeaponArt.view_profile(weapon_id).get("support", 0.0))
	if z == 0.0:
		return Vector3.INF
	# Reloading or slinging, the body's own hand path drives the off hand (to the magwell, the belt and back).
	if carry != null and (carry.reloading or carry.reload > 0.0 or carry.swap >= SLING_FROM):
		return Vector3.INF
	return to_global(Vector3(-0.02, -0.03, z))


## A carried reload seen from outside, on the body's hand-path clock: the old magazine drops from the magwell as the off
## hand reaches it, a new one is in that hand from the belt back up to the magwell, and is gone once seated (the model's
## own is there). False without a carry, a figure or a magazine to show: [method _watch_magazine] cues it instead.
func _carried_reload(delta: float) -> bool:
	if carry == null or not carry.reloading or _model == null or not _box_magazine():
		_reload_clock = -1.0
		_hold_mag(Vector3.INF)
		return false
	var skeleton := _skeleton()
	if skeleton == null:
		return false
	var before := maxf(_reload_clock, 0.0) / GSHumanoidCarryPose.RELOAD_PATH
	_reload_clock = maxf(_reload_clock, 0.0) + delta
	var t := _reload_clock / GSHumanoidCarryPose.RELOAD_PATH
	if before < MAG_DROP_AT and t >= MAG_DROP_AT:
		_magazine_cue(true)
	var in_hand := t >= MAG_TAKEN_AT and t < MAG_SEATED_AT and carry.support_grip.is_finite()
	_hold_mag(skeleton.global_transform * carry.support_grip if in_hand else Vector3.INF)
	return true


## Shows the held magazine at [param at] (world space, oriented and scaled like the gun), or hides it for Vector3.INF.
func _hold_mag(at: Vector3) -> void:
	if not at.is_finite():
		if _held_mag != null:
			_held_mag.visible = false
		return
	if _held_mag == null or not is_instance_valid(_held_mag):
		_held_mag = ZzShotFx.magazine_prop(_mag_size(), ZzMagazineCut.loose_magazine(weapon_id))
		add_child(_held_mag)
	_held_mag.visible = true
	_held_mag.global_position = at


## The figure's skeleton above this model (the hand mount hangs off it), or null.
func _skeleton() -> Skeleton3D:
	var n := get_parent()
	while n != null and not (n is Skeleton3D):
		n = n.get_parent()
	return n as Skeleton3D


func _box_magazine() -> bool:
	return not ZzWeaponArt.magazine_of(weapon_id).is_empty()


func _mag_size() -> Vector3:
	var pistol := String(ZzWeaponArt.TABLE.get(weapon_id, {}).get("style", "")) == "pistol"
	return Vector3(0.026, 0.11, 0.04) if ZzWeaponArt.motion_of(weapon_id) == &"gun" and not pistol else Vector3(0.022, 0.08, 0.03)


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
