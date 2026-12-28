class_name ZzSlingStrap
extends Node3D

## The strap of a long gun slung on a figure's back ([ZzWorldModel]): flat webbing from the front swivel, around the gun-side
## flank, across the chest to the off hip and back to the rear swivel. Without it the slung gun hung on nothing (judged zz_m4
## holster). A chain of flat boxes moved every frame it shows; no mesh is rebuilt; gs-sim places them.

## The swivels on the gun, in the model's frame: the front one under the handguard, [constant FRONT_ALONG] of the way from the
## grip to the [code]underbarrel[/code] socket and a little below it (at the socket itself, high on the slung gun, the strap ran
## from it past the cheek into the air, judged zz_m4 r20), the rear one this far toward the butt from the grip.
const FRONT_ALONG := 0.4
const FRONT_DROP := 0.03
const REAR_FROM_GRIP := 0.25
const REAR_DROP := 0.06
const COLOUR := Color(0.11, 0.11, 0.09)
## The strap's links: swivel to swivel over the seven points of its path. gs-sim lays them.
const LINKS := 8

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
	for i in LINKS:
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
