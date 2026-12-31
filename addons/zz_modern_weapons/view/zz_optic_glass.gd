class_name ZzOpticGlass
extends RefCounted

## See-through glass for a model's built-in optic, and a reticle dot on its sight line. A downloaded model paints its lenses into the optic's texture, so aimed down sights the eye looks into an opaque disc (judged zz_m4).
## Generic, measured from the mesh: in every surface whose material or surface name names an optic ([constant WORDS]), the faces that look along the bore (normal within [constant FACING] of Z) and sit within [constant LENS_RADIUS] of the sight line move to a tinted transparent surface.
## A dot then marks the sight line at the front glass. Presentation only; a model with no such faces is left as it was.

const WORDS: Array[String] = ["scope", "lens", "glass", "optic", "sight"]
## |normal.z| at or above this is a face looking along the bore.
const FACING := 0.7
## Metres from the sight line that count as glass: a rifle optic's clear aperture, not its tube or hood.
const LENS_RADIUS := 0.018
## Next to clear, unlit-dim: a tinted reflective lens read as a milky disc with concentric rings, the scene barely
## seen through it (judged zz_m4 twice, at alpha 0.08 and 0.05). The stacked lens faces each add their tint.
const GLASS_TINT := Color(0.30, 0.42, 0.40, 0.015)
const GLASS_SPECULAR := 0.0
const DOT_SIZE := 0.005
const DOT_COLOR := Color(1.0, 0.12, 0.08)
## The dot sits this far behind the front glass, toward the eye, so the glass never hides it.
const DOT_INSET := 0.002


## Splits [param model]'s optic glass off and adds the reticle; returns the reticle node, or null when nothing on the
## sight line ([param sight], the model-frame point the aim goes through) looks like glass.
static func dress(model: Node3D, sight: Vector3) -> Node3D:
	return GSSimModernPose.optic_glass(model, sight)
