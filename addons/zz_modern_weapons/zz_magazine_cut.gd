class_name ZzMagazineCut
extends RefCounted

## The detachable magazine cut out of a weapon model: [method split_magazine] for the view model's reload, and
## [method loose_magazine] for a magazine dropped, carried or inserted on its own. Split from [ZzWeaponArt], which
## measures where the magazine is ([method ZzWeaponArt.magazine_of], the `magazine` socket).

## Cuts the detachable magazine out of the model's first mesh into its own `Magazine` node (a sibling of the mesh, the same transform), so a reload can pull the real magazine out instead of leaving it seated under a substitute.
## The connected parts whose middle lies in the measured magazine box ([method ZzWeaponArt.magazine_of]) go, or, when the magazine is not a part of its own, the triangles whose centre does; surface by surface (a glb with a material per part cuts like a one-surface one).
## Null for a gun with no magazine, a mesh with an unindexed surface, a box that holds nothing, or a cut that is no magazine's shape.
static func split_magazine(model: Node3D, id: StringName) -> MeshInstance3D:
	return GSSimModernPose.split_magazine(model, id)


static var _loose_mags: Dictionary = {}


## The real magazine of [param id] as a loose prop's mesh: cut once from a fresh model ([method split_magazine]), carried
## into the model's frame and centred on its own middle, then cached. Null when the model has none to cut, or the cut is
## no magazine's shape; a box stands in.
static func loose_magazine(id: StringName) -> Mesh:
	return GSSimModernPose.loose_magazine(id)
