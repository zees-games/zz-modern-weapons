class_name ZzMagazineCut
extends RefCounted

## The detachable magazine cut out of a weapon model: [method split_magazine] for the view model's reload, and
## [method loose_magazine] for a magazine dropped, carried or inserted on its own. Split from [ZzWeaponArt], which
## measures where the magazine is ([method ZzWeaponArt.magazine_of], the `magazine` socket).

## Cuts the detachable magazine out of the model's first mesh into its own `Magazine` node (a sibling of the mesh, the same transform), so a reload can pull the real magazine out instead of leaving it seated under a substitute.
## The connected parts whose middle lies in the measured magazine box ([method ZzWeaponArt.magazine_of]) go, or, when the magazine is not a part of its own, the triangles whose centre does; surface by surface (a glb with a material per part cuts like a one-surface one).
## Null for a gun with no magazine, a mesh with an unindexed surface, a box that holds nothing, or a cut that is no magazine's shape ([method plausible]).
static func split_magazine(model: Node3D, id: StringName) -> MeshInstance3D:
	return GSSimModernPose.split_magazine(model, id)


static var _loose_mags: Dictionary = {}


## The real magazine of [param id] as a loose prop's mesh: cut once from a fresh model ([method split_magazine]), carried
## into the model's frame and centred on its own middle, then cached. Null when the model has none to cut, or the cut is
## no magazine's shape ([method plausible]); a box stands in.
static func loose_magazine(id: StringName) -> Mesh:
	return GSSimModernPose.loose_magazine(id)


## Whether a cut of [param size] can be [param id]'s magazine: within a few times the measured box on every side. A cut
## that took a stock or a receiver with it (the MP5's 23 cm deep one, the LMG's 11 cm wide one, judged zz_m4 r18) is not.
static func plausible(id: StringName, size: Vector3) -> bool:
	var mag := ZzWeaponArt.magazine_of(id)
	if mag.is_empty():
		return false
	var limit: Vector3 = mag["size"] * PLAUSIBLE_SIDES
	return size.x <= limit.x and size.y <= limit.y and size.z <= limit.z


## How many times the measured magazine box ([method ZzWeaponArt.magazine_of]) a loose cut may be, per side: a curved
## or drum magazine is deeper than the box, never three times as wide.
const PLAUSIBLE_SIDES := Vector3(3.0, 2.5, 4.0)
