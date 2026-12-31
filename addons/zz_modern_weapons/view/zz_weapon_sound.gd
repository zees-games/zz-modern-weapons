class_name ZzWeaponSound
extends RefCounted

## The sound hook: [method stream_for] takes an id and a kind ([constant FIRE], [constant RELOAD], [constant DRAW], [constant DRY]).
## It gives gs-audio's stock sound for the weapon's class when linked, else null; the pack ships no audio. The view model
## plays the same picks natively (gs-sim zz_modern/sound.rs).
## A game with its own audio connects [signal ZzViewModel.sound_requested] instead.

const FIRE := &"fire"
## The reload is two cues: [constant RELOAD] when the magazine comes out, [constant RELOAD_IN] when the new one seats.
const RELOAD := &"reload"
const RELOAD_IN := &"reload_in"
const DRAW := &"draw"
const DRY := &"dry"

## id -> sound class, a name in [constant GSWeaponSound.FIRE] (melee swings use "swing"/"bash").
const CLASSES := {
	&"zz_aa12": &"shotgun", &"zz_spas": &"shotgun", &"zz_shotgun": &"shotgun",
	&"zz_ak": &"rifle", &"zz_m4": &"rifle", &"zz_scar": &"rifle",
	&"zz_bren": &"heavy", &"zz_lmg": &"heavy", &"zz_dmr": &"heavy",
	&"zz_hunting": &"sniper", &"zz_sniper": &"sniper", &"zz_vss": &"sniper",
	&"zz_deagle": &"magnum", &"zz_revolver": &"magnum",
	&"zz_glock": &"light", &"zz_pistol": &"light",
	&"zz_mp5": &"smg", &"zz_p90": &"smg", &"zz_smg": &"smg",
	&"zz_m79": &"launcher", &"zz_rpg": &"launcher",
	&"zz_frag": &"throw",
	&"zz_axe": &"swing", &"zz_machete": &"swing", &"zz_knife": &"swing",
	&"zz_bat": &"bash", &"zz_crowbar": &"bash", &"zz_sledge": &"bash",
}

const _BLADES := [&"zz_axe", &"zz_machete", &"zz_knife"]


static func stream_for(id: StringName, kind: StringName) -> AudioStream:
	return GSSimModernView.stock_sound(id, kind)
