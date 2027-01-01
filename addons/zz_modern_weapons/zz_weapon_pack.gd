class_name ZzWeaponPack
extends RefCounted

## Twenty-eight modern weapons as one [GSWeaponCatalogue] a server can validate with no art.
## Every number comes from [ZzWeaponConfig]; pass [param cfg] to a builder to use another table. Durations are
## authored at [constant TICK_RATE] and each row says so, so the arsenal scales them to the running rate.

const CHANNEL := "zz.pack"
const TICK_RATE := 64

const HITSCAN := "res://addons/gs_weapon/behaviour/gs_weapon_hitscan.gd"
const PROJECTILE := "res://addons/gs_weapon/behaviour/gs_weapon_projectile.gd"
const THROWN := "res://addons/gs_weapon/behaviour/gs_weapon_thrown.gd"
const MELEE := "res://addons/gs_weapon/behaviour/gs_weapon_melee.gd"


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func rpm_ticks(rpm: float) -> int:
	return maxi(1, int(round(60.0 / maxf(rpm, 1.0) * float(TICK_RATE))))


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func sec_ticks(seconds: float) -> int:
	return maxi(0, int(round(seconds * float(TICK_RATE))))


static func catalogue(types: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponCatalogue:
	var out := GSWeaponCatalogue.new()
	for def in weapons(types, cfg):
		out.add(def)
	return out


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func weapons(types: Dictionary = {}, cfg: Dictionary = {}) -> Array[GSWeaponDef]:
	var t := types if not types.is_empty() else ZzWeaponDamage.table()
	var c := cfg if not cfg.is_empty() else ZzWeaponConfig.load_all()
	return [m4(t, c), sniper(t, c), knife(t, c), pistol(t, c), shotgun(t, c), smg(t, c), frag(t, c), vss(t, c),
		revolver(t, c), mp5(t, c), spas(t, c), lmg(t, c), dmr(t, c), m79(t, c),
		ak(t, c), scar(t, c), bren(t, c), glock(t, c), deagle(t, c), p90(t, c), aa12(t, c), rpg(t, c), machete(t, c),
		bat(t, c), crowbar(t, c), axe(t, c), sledge(t, c), hunting(t, c)]


## The rifle for every distance that is not extreme.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func m4(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "m4")
	var def := _gun(ZzWeaponIds.M4, "M4 Carbine", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_RIFLE, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	# zee cuts the sight window this wide (half angle, degrees); its default 4 cuts the whole scope away.
	def.params[&"ads"] = {"red_dot_window": float(ZzWeaponArt.TABLE[ZzWeaponIds.M4]["view"]["window"])}
	return def


## One shot, one answer, and a scope the game draws.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func sniper(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "sniper")
	var def := _gun(ZzWeaponIds.SNIPER, "Sniper Rifle", ZzWeaponIds.SLOT_HEAVY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_SNIPER, [&"heavy", &"scoped", &"primary"])
	def.tuning = _bullet(t, r)
	return def


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func pistol(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "pistol")
	var def := _gun(ZzWeaponIds.PISTOL, "Pistol", ZzWeaponIds.SLOT_SIDEARM,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_PISTOL, [&"sidearm"])
	def.tuning = _bullet(t, r)
	return def


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func smg(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "smg")
	var def := _gun(ZzWeaponIds.SMG, "SMG", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_PISTOL, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A suppressed automatic rifle: steady, quiet, and reaches further than the M4.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func vss(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "vss")
	var def := _gun(ZzWeaponIds.VSS, "VSS Vintorez", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_SUBSONIC, [&"primary", &"automatic", &"suppressed"])
	def.tuning = _bullet(t, r)
	return def


## Loaded one shell at a time, so a reload can be cut short and the gun used half full.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func shotgun(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "shotgun")
	var def := _gun(ZzWeaponIds.SHOTGUN, "Shotgun", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_SHELL, [&"primary"])
	def.reload_per_round = true
	def.reload_start_ticks = sec_ticks(float(r.get("reload_start_seconds", 0.3)))
	var b := _bullet(t, r)
	b.pellets = int(r.get("pellets", 9))
	b.fixed_pattern = true
	def.tuning = b
	return def


## Six heavy rounds and a slow hand: the sidearm that kills a common in two.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func revolver(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "revolver")
	var def := _gun(ZzWeaponIds.REVOLVER, "Magnum Revolver", ZzWeaponIds.SLOT_SIDEARM,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_MAGNUM, [&"sidearm"])
	def.tuning = _bullet(t, r)
	return def


## A lighter, steadier submachine gun than the SMG, with a smaller magazine.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func mp5(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "mp5")
	var def := _gun(ZzWeaponIds.MP5, "MP5", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_PISTOL, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A self-loading shotgun: a faster rate than the pump, a looser pattern.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func spas(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "spas")
	var def := _gun(ZzWeaponIds.SPAS, "Combat Shotgun", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_SHELL, [&"primary"])
	def.reload_per_round = true
	def.reload_start_ticks = sec_ticks(float(r.get("reload_start_seconds", 0.3)))
	var b := _bullet(t, r)
	b.pellets = int(r.get("pellets", 8))
	b.fixed_pattern = true
	def.tuning = b
	# Softer view kick: the default throws the muzzle past the fire-pop limit.
	def.params = {&"view_kick_pitch": float(r["view_kick_pitch"]), &"view_kick_min": float(r["view_kick_min"])}
	return def


## A belt-fed hundred rounds that holds a doorway; slow to draw and slower to reload.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func lmg(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "lmg")
	var def := _gun(ZzWeaponIds.LMG, "Light Machine Gun", ZzWeaponIds.SLOT_HEAVY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_RIFLE, [&"heavy", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A self-loading rifle that trades rate for a hit that nearly halves a special.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func dmr(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "dmr")
	var def := _gun(ZzWeaponIds.DMR, "Marksman Rifle", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_SNIPER, [&"primary"])
	def.tuning = _bullet(t, r)
	return def


## One 40 mm round at a time, lobbed; the blast hurts its owner.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func m79(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "m79")
	var def := _gun(ZzWeaponIds.M79, "Grenade Launcher", ZzWeaponIds.SLOT_HEAVY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_LAUNCHER, [&"heavy", &"explosive"])
	_projectile(def, t, r)
	return def


## A worn-in rifle that hits harder than the M4 and climbs more.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func ak(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "ak")
	var def := _gun(ZzWeaponIds.AK, "Assault Rifle", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_SNIPER, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A battle rifle: slow, accurate and heavy, for the specials the M4 only annoys.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func scar(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "scar")
	var def := _gun(ZzWeaponIds.SCAR, "Battle Rifle", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_SNIPER, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A bullpup-sized carbine: lighter and steadier than the M4, a little weaker.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func bren(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "bren")
	var def := _gun(ZzWeaponIds.BREN, "Carbine", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_RIFLE, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A seventeen-round sidearm that out-shoots the pistol on volume.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func glock(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "glock")
	var def := _gun(ZzWeaponIds.GLOCK, "Service Pistol", ZzWeaponIds.SLOT_SIDEARM,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_PISTOL, [&"sidearm"])
	def.tuning = _bullet(t, r)
	return def


## Seven big rounds and a hard kick: the hand cannon above the revolver.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func deagle(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "deagle")
	var def := _gun(ZzWeaponIds.DEAGLE, "Hand Cannon", ZzWeaponIds.SLOT_SIDEARM,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_MAGNUM, [&"sidearm"])
	def.tuning = _bullet(t, r)
	return def


## Fifty rounds that barely climb, each weak: the crowd-thinning submachine gun.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func p90(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "p90")
	var def := _gun(ZzWeaponIds.P90, "Compact SMG", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_PISTOL, [&"primary", &"automatic"])
	def.tuning = _bullet(t, r)
	return def


## A drum-fed automatic shotgun: reloads whole, so it empties fast and refills slowly.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func aa12(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "aa12")
	var def := _gun(ZzWeaponIds.AA12, "Auto Shotgun", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.AUTO, r, ZzWeaponIds.AMMO_SHELL, [&"primary", &"automatic"])
	var b := _bullet(t, r)
	b.pellets = int(r.get("pellets", 8))
	b.fixed_pattern = true
	def.tuning = b
	return def


## One rocket and a long reload; the blast reaches further than the grenade launcher's and hurts its owner.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func rpg(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "rpg")
	var def := _gun(ZzWeaponIds.RPG, "Rocket Launcher", ZzWeaponIds.SLOT_HEAVY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_ROCKET, [&"heavy", &"explosive"])
	_projectile(def, t, r)
	return def


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func knife(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "knife")
	var def := GSWeaponDef.new()
	def.authored_tick_rate = TICK_RATE
	def.id = ZzWeaponIds.KNIFE
	def.display_name = "Combat Knife"
	def.behaviour_path = MELEE
	def.slot = ZzWeaponIds.SLOT_MELEE
	def.fire_mode = GSWeaponDef.Fire.SEMI
	def.use_interval_ticks = rpm_ticks(float(r["rpm"]))
	def.tags = [&"melee"]
	def.ammo_type = &""
	def.magazine = 0
	def.cost_per_use = 0
	def.auto_reload = false
	def.reload_ticks = 0
	def.deploy_ticks = sec_ticks(float(r["deploy_seconds"]))
	def.holster_ticks = sec_ticks(0.1)
	def.params = {&"arc_degrees": float(r["arc_degrees"]), &"rays": int(r["rays"])}
	var b := GSWeaponBallistics.new()
	b.damage = float(r["damage"])
	b.damage_type = _type(t, ZzWeaponIds.DAMAGE_BLADE)
	b.max_range = float(r["reach"])
	b.spread = 0.0
	b.spread_moving = 0.0
	b.spread_airborne = 0.0
	b.recoil_pitch = 0.0
	def.tuning = b
	return def


## A long blade that reaches further and cuts harder than the knife, and swings slower.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func machete(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	return _swung(ZzWeaponIds.MACHETE, "Machete", t, _row(cfg, "machete"))


## A wooden bat: light, quick and blunt, so it only shoves a special.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func bat(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	return _swung(ZzWeaponIds.BAT, "Baseball Bat", t, _row(cfg, "bat"))


## A steel bar with a short, fast swing and little reach.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func crowbar(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	return _swung(ZzWeaponIds.CROWBAR, "Crowbar", t, _row(cfg, "crowbar"))


## A woodcutter's axe: slower than the machete and cuts deeper.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func axe(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	return _swung(ZzWeaponIds.AXE, "Axe", t, _row(cfg, "axe"))


## The slowest swing in the pack and the heaviest hit.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func sledge(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	return _swung(ZzWeaponIds.SLEDGE, "Sledgehammer", t, _row(cfg, "sledge"))


## A scoped bolt-action rifle: five rounds, one hit that nearly kills a special, a slow cycle.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func hunting(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "hunting")
	var def := _gun(ZzWeaponIds.HUNTING, "Hunting Rifle", ZzWeaponIds.SLOT_PRIMARY,
		GSWeaponDef.Fire.SEMI, r, ZzWeaponIds.AMMO_SNIPER, [&"primary", &"scoped"])
	def.tuning = _bullet(t, r)
	return def


## A hand-swung weapon from a row (`reach`, `arc_degrees`, `rays`, `rpm`): no ammunition, no reload.
# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func _swung(id: StringName, name: String, t: Dictionary, r: Dictionary) -> GSWeaponDef:
	var def := GSWeaponDef.new()
	def.authored_tick_rate = TICK_RATE
	def.id = id
	def.display_name = name
	def.behaviour_path = MELEE
	def.slot = ZzWeaponIds.SLOT_MELEE
	def.fire_mode = GSWeaponDef.Fire.SEMI
	def.use_interval_ticks = rpm_ticks(float(r["rpm"]))
	def.tags = [&"melee"]
	def.ammo_type = &""
	def.magazine = 0
	def.cost_per_use = 0
	def.auto_reload = false
	def.reload_ticks = 0
	def.deploy_ticks = sec_ticks(float(r["deploy_seconds"]))
	def.holster_ticks = sec_ticks(0.12)
	def.params = {&"arc_degrees": float(r["arc_degrees"]), &"rays": int(r["rays"])}
	var b := GSWeaponBallistics.new()
	b.damage = float(r["damage"])
	b.damage_type = _type(t, ZzWeaponIds.DAMAGE_BLADE)
	b.max_range = float(r["reach"])
	b.spread = 0.0
	b.spread_moving = 0.0
	b.spread_airborne = 0.0
	b.recoil_pitch = 0.0
	def.tuning = b
	return def


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func frag(t: Dictionary = {}, cfg: Dictionary = {}) -> GSWeaponDef:
	var r := _row(cfg, "frag")
	var def := GSWeaponDef.new()
	def.authored_tick_rate = TICK_RATE
	def.id = ZzWeaponIds.FRAG
	def.display_name = "Frag Grenade"
	def.behaviour_path = THROWN
	def.slot = ZzWeaponIds.SLOT_THROWN
	def.fire_mode = GSWeaponDef.Fire.CHARGE
	def.use_interval_ticks = sec_ticks(1.0)
	def.tags = [&"thrown", &"explosive"]
	def.ammo_type = ZzWeaponIds.AMMO_GRENADE
	def.magazine = 0
	def.reserve = int(r["reserve"])
	def.reserve_max = int(r["reserve_max"])
	def.cost_per_use = 1
	def.auto_reload = false
	def.reload_ticks = 0
	# The cook: held past the fuse and it goes off in the hand.
	var fuse := sec_ticks(float(r["fuse_seconds"]))
	def.charge_ticks = maxi(1, fuse)
	def.charge_requires_min = false
	def.deploy_ticks = sec_ticks(0.35)
	def.holster_ticks = sec_ticks(0.25)
	def.params = {&"fuse_ticks": fuse, &"speed_scales_with_cook": false}
	var b := GSWeaponBallistics.new()
	b.damage = 0.0
	b.damage_type = _type(t, ZzWeaponIds.DAMAGE_BLAST)
	b.radius = 0.12
	b.life_ticks = sec_ticks(12.0)
	b.max_range = 100.0
	b.splash_hurts_owner = true
	b.splash_radius = float(r["splash_radius"])
	b.splash_damage = float(r["splash_damage"])
	b.speed = float(r["speed"])
	b.min_speed = float(r["speed"])
	b.gravity_scale = float(r["gravity_scale"])
	def.tuning = b
	return def


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func _projectile(def: GSWeaponDef, t: Dictionary, r: Dictionary) -> void:
	def.behaviour_path = PROJECTILE
	var b := GSWeaponBallistics.new()
	b.damage = float(r["damage"])
	b.damage_type = _type(t, ZzWeaponIds.DAMAGE_BLAST)
	b.splash_type = b.damage_type
	b.speed = float(r["speed"])
	b.min_speed = float(r["speed"])
	b.min_charge_damage = 1.0
	b.gravity_scale = float(r["gravity_scale"])
	b.radius = 0.15
	b.life_ticks = sec_ticks(5.0)
	b.splash_radius = float(r["splash_radius"])
	b.splash_damage = float(r["splash_damage"])
	b.splash_hurts_owner = true
	b.spread = 0.0
	b.spread_moving = 0.0
	b.spread_airborne = 0.0
	b.recoil_pitch = float(r["recoil_pitch"])
	b.recoil_recovery = float(r.get("recoil_recovery", b.recoil_recovery))
	b.max_range = float(r["max_range"])
	def.tuning = b


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func _row(cfg: Dictionary, key: String) -> Dictionary:
	var c := cfg if not cfg.is_empty() else ZzWeaponConfig.defaults()
	var row: Dictionary = ZzWeaponConfig.defaults()[key].duplicate()
	row.merge(c.get(key, {}), true)
	return row


## Guns that really have a selector, the first entry being how they start. Bolt, pump, revolver,
## launcher and heavy-barrel guns keep their one.
const SELECTABLE := {
	ZzWeaponIds.M4: ["auto", "semi", "burst"], ZzWeaponIds.AK: ["auto", "semi"],
	ZzWeaponIds.SCAR: ["auto", "semi", "burst"], ZzWeaponIds.BREN: ["auto", "semi"],
	ZzWeaponIds.SMG: ["auto", "semi", "burst"], ZzWeaponIds.MP5: ["auto", "semi", "burst"],
	ZzWeaponIds.P90: ["auto", "semi"], ZzWeaponIds.VSS: ["auto", "semi"],
}


const _O := GSWeaponAttachment.MOUNT_OPTIC
const _M := GSWeaponAttachment.MOUNT_MUZZLE
const _U := GSWeaponAttachment.MOUNT_UNDERBARREL
const _S := GSWeaponAttachment.MOUNT_SIDE
const _G := GSWeaponAttachment.MOUNT_MAGAZINE
## Where each gun takes attachments. Absent: built-in suppressor or sight (vss, sniper, hunting),
## or nothing to rail (revolver, launchers, melee, thrown).
const MOUNTS := {
	ZzWeaponIds.M4: [_O, _M, _U, _S, _G], ZzWeaponIds.AK: [_O, _M, _U, _S, _G],
	ZzWeaponIds.SCAR: [_O, _M, _U, _S, _G], ZzWeaponIds.BREN: [_O, _M, _U, _S, _G],
	ZzWeaponIds.MP5: [_O, _M, _U, _S, _G], ZzWeaponIds.SMG: [_O, _M, _U, _S, _G],
	ZzWeaponIds.P90: [_O, _M, _S, _G], ZzWeaponIds.DMR: [_O, _M, _U, _G],
	ZzWeaponIds.LMG: [_O, _M], ZzWeaponIds.PISTOL: [_M, _G], ZzWeaponIds.GLOCK: [_M, _G],
	ZzWeaponIds.DEAGLE: [_G], ZzWeaponIds.SHOTGUN: [_O, _S], ZzWeaponIds.SPAS: [_O, _S],
	ZzWeaponIds.AA12: [_O, _S, _G],
}


# hot-script: rules runs at load, on an event or for tools. Per-tick work here: WRITE IT IN RUST.
static func _gun(
	id: StringName, name: String, slot: int, fire: GSWeaponDef.Fire,
	r: Dictionary, ammo: StringName, tags: Array
) -> GSWeaponDef:
	var def := GSWeaponDef.new()
	def.authored_tick_rate = TICK_RATE
	def.id = id
	def.display_name = name
	def.behaviour_path = HITSCAN
	def.slot = slot
	def.fire_mode = fire
	if SELECTABLE.has(id):
		def.fire_modes = PackedStringArray(SELECTABLE[id])
	def.use_interval_ticks = rpm_ticks(float(r["rpm"]))
	def.cost_per_use = 1
	def.tags = []
	for tag in tags:
		def.tags.append(StringName(tag))
	def.mounts = []
	for mount in MOUNTS.get(id, []):
		def.mounts.append(StringName(mount))
	def.ammo_type = ammo
	def.magazine = int(r["magazine"])
	def.reserve = int(r["reserve"])
	def.reserve_max = int(r["reserve_max"])
	def.reload_ticks = sec_ticks(float(r["reload_seconds"]))
	def.deploy_ticks = sec_ticks(float(r["deploy_seconds"]))
	def.holster_ticks = sec_ticks(float(r["deploy_seconds"]) * 0.7)
	return def


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func _bullet(t: Dictionary, r: Dictionary) -> GSWeaponBallistics:
	var b := GSWeaponBallistics.new()
	b.damage = float(r["damage"])
	b.damage_type = _type(t, ZzWeaponIds.DAMAGE_BULLET)
	b.spread = float(r.get("spread", 0.5))
	b.spread_moving = float(r.get("spread_moving", 2.0))
	b.spread_airborne = float(r.get("spread_airborne", 4.0))
	b.spread_crouched = float(r.get("spread_crouched", b.spread))
	b.bloom = float(r.get("bloom", 0.0))
	b.bloom_max = float(r.get("bloom_max", 5.0))
	b.bloom_recovery = float(r.get("bloom_recovery", 9.0)) / float(TICK_RATE)
	b.recoil_pitch = float(r.get("recoil_pitch", 0.4))
	b.recoil_yaw = float(r.get("recoil_yaw", 0.15))
	b.recoil_recovery = float(r.get("recoil_recovery", b.recoil_recovery))
	b.recoil_build = float(r.get("recoil_build", b.recoil_build))
	b.max_range = float(r.get("max_range", 200.0))
	preload("zz_weapon_ballistics.gd").apply(b, r)
	return b


# hot-script: rules runs once at load or setup: pack registration builds the row. Per-tick work here: WRITE IT IN RUST.
static func _type(t: Dictionary, id: StringName) -> GSDamageType:
	var found: Variant = t.get(id, null)
	if found is GSDamageType:
		return found
	GSLog.warn(CHANNEL, "no damage type '%s' supplied; using the pack's own" % String(id))
	return ZzWeaponDamage.table()[id]
