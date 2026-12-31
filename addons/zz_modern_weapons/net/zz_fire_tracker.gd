class_name ZzFireTracker
extends RefCounted

## Counts an arsenal's uses for [ZzWeaponNet]: the arsenal knows a use happened (its [signal
## GSWeaponArsenal.used]) but keeps no count a snapshot could carry. Attach once; read [member
## seq] and [member kind] when pulling.

static var _x_world: Object = GSNativeHooks.make(&"GSSimModernWorld", "modern fire counters do not advance")

var seq: int = 0
var kind: int = 0


func attach(arsenal: GSWeaponArsenal) -> void:
	if arsenal != null and _x_world != null:
		var callback := Callable(_x_world, &"track").bind(self)
		if not arsenal.used.is_connected(callback):
			arsenal.used.connect(callback)


func detach(arsenal: GSWeaponArsenal) -> void:
	if arsenal != null and _x_world != null:
		var callback := Callable(_x_world, &"track").bind(self)
		if arsenal.used.is_connected(callback):
			arsenal.used.disconnect(callback)
