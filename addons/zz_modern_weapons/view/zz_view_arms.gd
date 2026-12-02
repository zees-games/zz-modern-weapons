class_name ZzViewArms
extends Node3D

## The first-person arms and hands: gs-player-char's life-size [GSPlayerViewArms] (a rigged arm with real fingers) posed on the
## weapon by a [GSViewGrip]. This node only decides which hand pose a weapon closes into and where its two hands sit on the model;
## the solving, the elbow and the fingers are the shared rig's. Presentation only.

## The [GSViewHandPoses] kind each weapon style closes its hands into.
const KIND_OF_STYLE := {
	"rifle": &"rifle", "smg": &"rifle", "sniper": &"sniper", "pistol": &"pistol", "melee": &"knife", "throw": &"grenade",
}
## Per weapon, where the style's kind is not the weapon's.
const KIND_OF_WEAPON := {
	&"zz_shotgun": &"shotgun", &"zz_spas": &"shotgun", &"zz_aa12": &"shotgun", &"zz_m79": &"launcher", &"zz_rpg": &"launcher",
}
## Hand pose kinds held with one hand (a blade, a thrown grenade).
const ONE_HAND := [&"knife", &"grenade", &"fists"]

## The support elbow's direction (the arms' frame, left arm), the support forearm's girth, and the nearest a wrist comes to the eye.
const SUPPORT_ELBOW_POLE := Vector3(0.25, -1.5, -0.1)
const SUPPORT_FOREARM_GIRTH := 0.5
## A longer forearm takes the elbow below the view: at 1.0 its flat end hung in the corner as a disc (judged, zz_m4).
const FOREARM_SCALE := 1.5
const HAND_MIN_DEPTH := 0.1
## The forearm's girth at the wrist against the elbow's: an even sleeve drew the support arm as a flat tube ending in a mitten (judged zz_m4).
const FOREARM_TAPER := 0.7
## Where the eye sits on the held body (from the head bone): 5 cm higher than the rig's default, so the body sits lower. The
## figure's idle lifts the shoulder about 3 cm and at the default the upper arm rose into the bottom-left as a dark dome
## (judged zz_m4 r6 holster D3, inspect D3).
const HELD_EYE := Vector3(0.0, 0.23, 0.06)

## The support palm under the handguard's underside ([method support_point]), and its offset to the left of the bore.
const SUPPORT_BELOW := 0.022
const SUPPORT_SIDE := -0.02
## Where the swapped magazine goes, from the well (the anchor's space): the shared reach (0.3 down) took the hand and both
## magazines off the bottom of the screen, so the reload never showed one (judged zz_m4 r11-r15).
const RELOAD_AWAY := Vector3(-0.08, -0.14, 0.05)

var rig := GSPlayerViewArms.new()
var _grip: GSViewGrip = null
var _reload: GSViewReload = null
var _reload_for: StringName = &""
var _real_mag := false


func _init() -> void:
	name = "ViewArms"
	rig.name = "Rig"
	add_child(rig)
	# Hidden until the rig has fitted its first pose, so frame 0 never shows the unposed figure.
	rig.hide_until_fitted = true
	# Sleeves to the glove, cloth not bare skin: the short sleeve left a flat orange forearm across the view (judged zz_m4).
	# The dark sleeve and tan glove are gs-player-char's defaults (API 57: sleeve_colour, glove_colour).
	rig.long_sleeves = true
	rig.forearm_taper = FOREARM_TAPER
	rig.build(GSHumanoidLook.stock(0), 1.8)
	# Fatal Contact's tuned values for a two-hand gun held near the eye: the support elbow down under the fore-end and the
	# support forearm slimmed, or its sleeve fills a corner of the view and hides the handguard.
	rig.support_elbow_pole = SUPPORT_ELBOW_POLE
	rig.support_forearm_girth = SUPPORT_FOREARM_GIRTH
	rig.hand_min_depth = HAND_MIN_DEPTH
	rig.forearm_scale = FOREARM_SCALE
	rig.held_eye_from_head = HELD_EYE


## Where the support hand holds a gun with [param sockets] ([method ZzWeaponArt.socket_points]): under the handguard's measured
## underside ("underbarrel"), at the style's reach [param support_z]; INF (one hand) when the style has no support reach.
static func support_point(sockets: Dictionary, support_z: float) -> Vector3:
	if support_z == 0.0:
		return Vector3.INF
	var under: Variant = sockets.get("underbarrel")
	var y := (under as Vector3).y - SUPPORT_BELOW if under is Vector3 else -0.03
	return Vector3(SUPPORT_SIDE, y, support_z)


## The hand pose kind for [param id].
static func kind_of(id: StringName) -> StringName:
	if KIND_OF_WEAPON.has(id):
		return KIND_OF_WEAPON[id]
	var style := String(ZzWeaponArt.TABLE[id].get("style", "rifle")) if ZzWeaponArt.TABLE.has(id) else "rifle"
	return KIND_OF_STYLE.get(style, &"rifle")


## Hands on [param anchor]'s weapon (the node that moves with it): the firing hand at [param grip], the support hand at
## [param support] (both in the anchor's space; Vector3.INF for a one-handed weapon).
func hold(anchor: Node3D, id: StringName, grip: Vector3, support: Vector3) -> void:
	var kind := kind_of(id)
	var one := kind in ONE_HAND or not support.is_finite()
	if _grip == null or _grip.anchor != anchor or _grip.is_two_hand() == one or _grip.kind != kind:
		_grip = GSViewGrip.one_hand(anchor, grip) if one else GSViewGrip.two_hand(anchor, grip, support)
		_grip.kind = kind
		_grip.forward = Vector3.FORWARD
		rig.set_held(_grip)
	_grip.grip = grip
	if not one and not (_reload != null and _reload.is_running()):
		_grip.support = support


## Draws the magazine change at [param progress] (0..1, negative or past 1 when none runs): the support hand takes the weapon's
## magazine out of its well and a fresh one in, from the measured well ([method ZzWeaponArt.magazine_of]); a gun with no
## detachable magazine does nothing. [param mag_part] is the real magazine cut from the model ([method ZzMagazineCut.split_magazine]),
## moved as the reload's prop; without it a box stands in while the reload runs. Call after [method hold].
func reload(id: StringName, progress: float, mag_part: MeshInstance3D = null) -> void:
	if id != _reload_for:
		forget_reload()
		_reload_for = id
		var mag := ZzWeaponArt.magazine_of(id)
		if not mag.is_empty() and _grip != null:
			var size: Vector3 = mag["size"]
			var prop: Node3D = mag_part
			if prop != null and is_instance_valid(prop):
				# Into the anchor's space, where the reload moves it, staying where it sits.
				prop.reparent(_grip.anchor, true)
			else:
				prop = ZzShotFx.magazine_prop(size)
				_grip.anchor.add_child(prop)
				prop.position = (mag["well"] as Vector3) - Vector3(0.0, size.y * 0.5, 0.0)
			_reload = GSViewReload.for_magazine(mag["well"], size.y, prop)
			_reload.away = RELOAD_AWAY
			_real_mag = prop == mag_part
	if _reload != null:
		_reload.apply(_grip, progress)
		if not _real_mag:
			_reload.prop.visible = _reload.is_running()


## Drops the reload and its prop (the weapon changed), the real magazine too: the model it was cut from is going.
func forget_reload() -> void:
	if _reload != null:
		_reload.finish(_grip)
		if _reload.prop != null and is_instance_valid(_reload.prop):
			_reload.prop.queue_free()
	_reload = null
	_reload_for = &""
	_real_mag = false


## Lets the arms go (no weapon).
func release() -> void:
	_grip = null
	rig.set_held(null)


## One step of the arms: [param speed] is the carrier's ground speed.
func step(speed: float, delta: float) -> void:
	rig.tick(speed, delta)
