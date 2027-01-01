extends RefCounted

## Zombie Zone Modern Weapons's API level. The rule for bumping it is on [GSAddonApi].
##
## LEVEL rises for anything new a game could call; OLDEST rises to LEVEL when a callable
## is removed or changes meaning.

# 1: everything before this file existed.
# 2: Gone with the move into GameSpice Sim (needs 1129): zz_pistol_magazine; ZzViewArms.support_point, kind_of, hold, reload
#    and forget_reload, ZzModernWeaponPose.cancel_reload and aim_eased, ZzWeaponSound.path_for and stock_for,
#    ZzMagazineCut.plausible, ZzWeaponArt.ejection_point, ejects, to_model, first_mesh and measures. New:
#    ZzWorldModel.attachments and fitting.
const LEVEL := 2
const OLDEST := 2
