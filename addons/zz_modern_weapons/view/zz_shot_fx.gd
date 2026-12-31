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

## Flash, smoke and light at [param muzzle] (a Node3D at the barrel tip, so it follows the kick), pointing along -Z. [param size] scales it; a suppressed gun passes about a third.
## [param quiet] marks a fitted suppressor on a gun whose own art has none. [param aimed] (down the sights) gives gs-weapon's flash its aimed form, larger and lifted, so the optic does not hide it.
static func flash(
	muzzle: Node3D, size: float = 1.0, weapon_id: StringName = &"", first_person: bool = false, quiet: bool = false,
	aimed: bool = false
) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"flash", muzzle, size, weapon_id, first_person, quiet, aimed) as Node3D


## A spent case thrown from [param from] along [param right] and up, falling under gravity.
static func shell(world: Node, from: Vector3, right: Vector3, size: float = 1.0) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"shell", world, from, right, size) as Node3D


## A spent magazine let go at [param from]: it falls under gravity, tumbling, lands and lies there until [constant MAG_REST_SECONDS].
## [param throw] is its starting velocity (m/s): a watcher's magazine thrown clear of the body falls beside the legs instead of sliding down the thigh (judged zz_m4).
static func magazine(world: Node, from: Vector3, size: Vector3 = Vector3(0.026, 0.11, 0.04), throw: Vector3 = Vector3.ZERO,
		floor_y: float = -INF, look: Mesh = null) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"magazine", world, from, size, throw, floor_y, look) as Node3D


## The same drop in [param holder]'s own space (first person: the camera-attached holder moves with the view, so the magazine
## falls down the screen from the magwell instead of being left behind in the world), grown by [param grow] to read at arm's length.
static func magazine_local(holder: Node3D, from: Vector3, size: Vector3 = Vector3(0.026, 0.11, 0.04), grow: float = 1.6) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"magazine_local", holder, from, size, grow) as Node3D


## A magazine of [param size] for a reload to carry (not parented): [param look] when given, else a box.
static func magazine_prop(size: Vector3, look: Mesh = null) -> MeshInstance3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"magazine_prop", size, look) as MeshInstance3D


## The magazine of the reload's insert, parented to [param holder] and sliding into [param well] (the weapon's magazine point): it starts [param rise] metres
## below and slides up into the well over [constant MAG_INSERT_SECONDS], then is gone (the model's own magazine is there).
static func magazine_insert(holder: Node3D, well: Vector3, rise: float = 0.24, size: Vector3 = Vector3(0.026, 0.11, 0.04),
		look: Mesh = null) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"magazine_insert", holder, well, rise, size, look) as Node3D


## A streak flying from [param from] to [param to] in world space: a short unshaded box of [constant TRACER_LENGTH] that travels
## at [constant TRACER_SPEED] and is gone on arrival. Drawn whole from muzzle to target it hung as a still beam (judged zz_m4).
static func tracer(world: Node, from: Vector3, to: Vector3) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"tracer", world, from, to) as Node3D


## A puff and a spark where a shot landed, facing out of the surface.
static func impact(world: Node, point: Vector3, normal: Vector3) -> Node3D:
	return ClassDB.class_call_static(&"GSSimModernFlight", &"impact", world, point, normal) as Node3D
