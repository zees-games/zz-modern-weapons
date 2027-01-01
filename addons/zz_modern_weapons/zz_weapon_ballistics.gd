extends RefCounted

## Bullet flight for every gun that fires bullets, from real cartridges, trimmed for small maps (the same columns and
## conventions as Fatal Contact's table). Read by the game only with [code]sv_ballistics_enabled[/code] on; hitscan reads
## none of these. [ZzWeaponConfig] merges a gun's row into its defaults, so the weapon profile yml tunes every number.
## The launchers fly as projectiles already; melee and thrown have no row.

const FIELDS: Array[String] = ["muzzle_velocity", "drag", "bullet_gravity", "falloff_start", "falloff_min",
	"penetration", "bullet_mass", "tracer_interval", "tracer_width", "tracer_length"]

## Muzzle velocity (m/s), quadratic drag (per m), gravity scale, falloff start (m), damage left at max range,
## soft-material penetration (m), bullet mass (kg), every Nth bullet a tracer, tracer width and length (m).
const ROWS: Dictionary = {
	"pistol": [360.0, 0.0015, 1.0, 30.0, 0.8, 0.15, 0.008, 3, 0.03, 0.9],
	"glock": [375.0, 0.0015, 1.0, 30.0, 0.8, 0.15, 0.008, 3, 0.03, 0.9],
	"revolver": [430.0, 0.0014, 1.0, 40.0, 0.82, 0.3, 0.0102, 3, 0.038, 1.1],
	"deagle": [470.0, 0.0018, 1.0, 35.0, 0.8, 0.35, 0.0195, 2, 0.045, 1.2],
	"smg": [400.0, 0.0014, 1.0, 35.0, 0.78, 0.2, 0.008, 3, 0.033, 1.2],
	"mp5": [400.0, 0.0014, 1.0, 35.0, 0.78, 0.2, 0.008, 3, 0.033, 1.2],
	"p90": [715.0, 0.0022, 1.0, 40.0, 0.75, 0.35, 0.002, 3, 0.03, 1.3],
	"m4": [880.0, 0.0009, 1.0, 70.0, 0.85, 0.5, 0.004, 3, 0.044, 1.9],
	"ak": [715.0, 0.0011, 1.0, 60.0, 0.85, 0.65, 0.0079, 3, 0.048, 1.9],
	"scar": [790.0, 0.0007, 1.0, 90.0, 0.87, 0.8, 0.0095, 3, 0.055, 2.2],
	# Subsonic and heavy: slow enough to watch, and it drops.
	"vss": [290.0, 0.0006, 1.0, 60.0, 0.85, 0.6, 0.0166, 1, 0.045, 1.0],
	"lmg": [915.0, 0.0009, 1.0, 90.0, 0.87, 0.6, 0.004, 4, 0.05, 2.4],
	"bren": [745.0, 0.0006, 1.0, 100.0, 0.87, 0.75, 0.0113, 4, 0.058, 2.5],
	# 00 buck: each pellet a round ball that sheds speed fast.
	"shotgun": [380.0, 0.006, 1.0, 12.0, 0.7, 0.08, 0.0035, 3, 0.022, 0.6],
	"spas": [400.0, 0.006, 1.0, 12.0, 0.7, 0.08, 0.0035, 3, 0.022, 0.6],
	"aa12": [360.0, 0.006, 1.0, 12.0, 0.7, 0.08, 0.0035, 3, 0.022, 0.6],
	# Heavy, slow for their kind: flight time and drop show at range. A tracer on every shot.
	"dmr": [550.0, 0.0004, 1.0, 120.0, 0.9, 1.1, 0.0113, 1, 0.07, 3.0],
	"hunting": [500.0, 0.0004, 1.0, 130.0, 0.9, 1.2, 0.0117, 1, 0.075, 3.0],
	"sniper": [390.0, 0.00025, 1.0, 200.0, 0.92, 1.8, 0.043, 1, 0.095, 3.6],
}


## Adds each gun's flight keys to its row of [param defs].
# hot-script: rules runs at load, on an event or for tools. Per-tick work here: WRITE IT IN RUST.
static func merge_into(defs: Dictionary) -> void:
	for id: String in ROWS:
		if not defs.has(id):
			continue
		var row: Array = ROWS[id]
		for column in FIELDS.size():
			defs[id][FIELDS[column]] = row[column]


## Copies [param row]'s flight keys onto [param b]; an older gs-weapon without a field keeps its own.
# hot-script: rules runs at load, on an event or for tools. Per-tick work here: WRITE IT IN RUST.
static func apply(b: GSWeaponBallistics, row: Dictionary) -> void:
	for field in FIELDS:
		if row.has(field) and b.get(field) != null:
			b.set(field, row[field])
