class_name ZzSlingStrap
extends Node3D

## The strap of a long gun slung on a figure's back ([ZzWorldModel]): flat webbing from the front swivel, around the gun-side
## flank, across the chest to the off hip and back to the rear swivel. Without it the slung gun hung on nothing (judged zz_m4
## holster). A chain of flat boxes moved every frame it shows; no mesh is rebuilt. Hidden whenever the gun is not on the back.

## The strap's path between the swivels, in the figure's frame for a figure [constant PATH_HEIGHT] tall (scaled to the figure's height): behind the gun-side shoulder, over it, down across the chest, under the off arm, up the back.
## The first two hug the shoulder top (at chin height the strap ended in the air beside the jaw, judged zz_m4 r21). The first lies on the bedroll: straight from the swivel to the shoulder
## the strap stood out in the air behind the pack (judged zz_m4 holster).
const PATH := [
	Vector3(0.30, 1.00, 0.62), Vector3(0.28, 1.02, 0.40), Vector3(0.27, 1.02, 0.15), Vector3(0.25, 0.98, -0.10),
	Vector3(0.02, 0.76, -0.10), Vector3(-0.25, 0.55, -0.07), Vector3(-0.33, 0.50, 0.20),
]
## The same strap while the gun is in the hands: from the front swivel to the chest, over the off shoulder, across the back
## (under the pack), under the gun arm and to the rear swivel at the chest. Laid on [constant PATH] in hand, it ran straight from
## the bedroll behind the gun-side shoulder to the gun in front, a rigid band in the air (judged zz_m4 r6 inspect D4).
const PATH_HELD := [
	Vector3(0.02, 0.80, -0.15), Vector3(-0.16, 0.93, -0.12), Vector3(-0.24, 1.02, 0.0), Vector3(-0.20, 1.00, 0.17),
	Vector3(0.05, 0.85, 0.20), Vector3(0.28, 0.74, 0.08), Vector3(0.22, 0.84, -0.13),
]
const PATH_HEIGHT := 1.8
## Webbing width and thickness (m, at [constant PATH_HEIGHT]).
const WIDTH := 0.032
const THICKNESS := 0.006
## The swivels on the gun, in the model's frame: the front one under the handguard, [constant FRONT_ALONG] of the way from the
## grip to the [code]underbarrel[/code] socket and a little below it (at the socket itself, high on the slung gun, the strap ran
## from it past the cheek into the air, judged zz_m4 r20), the rear one this far toward the butt from the grip.
const FRONT_ALONG := 0.4
const FRONT_DROP := 0.03
const REAR_FROM_GRIP := 0.25
const REAR_DROP := 0.06
const COLOUR := Color(0.11, 0.11, 0.09)

static var _kernel: Object = _make_kernel()

var _links: Array[MeshInstance3D] = []


func _init() -> void:
	name = "SlingStrap"
	top_level = true
	visible = false
	var box := BoxMesh.new()
	box.size = Vector3.ONE
	var mat := StandardMaterial3D.new()
	mat.albedo_color = COLOUR
	mat.roughness = 0.9
	box.material = mat
	for i in PATH.size() + 1:
		var link := MeshInstance3D.new()
		link.mesh = box
		add_child(link)
		_links.append(link)


## The front and rear swivels of [param id] in its model's frame.
static func swivels(id: StringName) -> PackedVector3Array:
	var sockets := ZzWeaponArt.socket_points(id)
	var front: Vector3 = sockets.get("underbarrel", ZzWeaponArt.muzzle_point(id) * 0.6)
	var grip: Vector3 = sockets.get("grip", Vector3.ZERO)
	front = Vector3(0.0, front.y - FRONT_DROP, lerpf(grip.z, front.z, FRONT_ALONG))
	return PackedVector3Array([front,
		Vector3(0.0, grip.y + REAR_DROP, grip.z + REAR_FROM_GRIP)])


## Lays the strap from [param front] to [param rear] (world space) around [param fig] ([param height] tall); [param amount]
## (0..1) is how far it has come out, scaling its width, 0 hides it; [param slung] (0..1) blends the path in the hands
## ([constant PATH_HELD]) to the one on the back ([constant PATH]).
func place(fig: Transform3D, height: float, front: Vector3, rear: Vector3, amount: float, slung: float = 1.0) -> void:
	visible = amount > 0.0
	if not visible:
		return
	if _kernel == null:
		_place_script(fig, height, front, rear, amount, slung)
		return
	var laid: Array[Transform3D] = _kernel.call(&"strap_links", fig, height, front, rear, amount, slung)
	for i in _links.size():
		var link := _links[i]
		var shown := laid[i].basis.z != Vector3.ZERO
		link.visible = shown
		if shown:
			link.global_transform = laid[i]


## gs-sim's kernel holding the two paths, shared by every strap; null when the library lacks it.
static func _make_kernel() -> Object:
	if not ClassDB.class_exists(&"GSSimPackPose"):
		return null
	var kernel: Object = ClassDB.instantiate(&"GSSimPackPose")
	kernel.call(&"set_strap", PackedVector3Array(PATH_HELD), PackedVector3Array(PATH), PATH_HEIGHT, WIDTH, THICKNESS)
	return kernel


## The links laid in script: the fallback, and what the kernel is checked against.
func _place_script(fig: Transform3D, height: float, front: Vector3, rear: Vector3, amount: float, slung: float) -> void:
	var k := height / PATH_HEIGHT
	var points := PackedVector3Array([front])
	for i in PATH.size():
		var held: Vector3 = PATH_HELD[i]
		var back: Vector3 = PATH[i]
		points.append(fig * (held.lerp(back, slung) * k))
	points.append(rear)
	var wide := WIDTH * k * amount
	var thick := THICKNESS * k
	for i in _links.size():
		var a := points[i]
		var b := points[i + 1]
		var along := b - a
		var length := along.length()
		if length < 0.0001:
			_links[i].visible = false
			continue
		_links[i].visible = true
		# Flat against the body: the wide side faces away from the figure's spine.
		var out := (0.5 * (a + b) - fig.origin)
		out.y = 0.0
		var dir := along / length
		var side := dir.cross(out).normalized() if dir.cross(out).length_squared() > 1e-8 else dir.cross(Vector3.UP).normalized()
		var normal := side.cross(dir).normalized()
		_links[i].global_transform = Transform3D(Basis(side * wide, normal * thick, dir * length), 0.5 * (a + b))
