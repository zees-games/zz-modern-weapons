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


## Lets the arms go (no weapon).
func release() -> void:
	_grip = null
	rig.set_held(null)
