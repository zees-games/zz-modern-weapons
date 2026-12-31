![Modern Weapons banner](https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/banner.png)

Twenty-eight modern weapons for [gs-weapon](https://github.com/gamespice-platform/weapon), each with a real PBR model and its own tuned profile: rifles, carbines, SMGs, pistols, shotguns, snipers, a machine gun, launchers, a frag grenade and six melee weapons (knife, machete, bat, crowbar, axe, sledgehammer). Every number below is a default read straight from the pack's data, and every one can be changed per game or per server without touching the pack. Made for Zombie Zone, usable in any game or server through Dot (`provides.json`, kind `weapon`, games `*`). The addon is `addons/zz_modern_weapons`.

<!-- gen_readme:toc -->
**Contents**

- [Weapons](#weapons)
- [Download / Getting started](#download--getting-started)
- [What's in it](#whats-in-it)
- [Using it](#using-it)
- [Settings](#settings)
- [Testing](#testing)
- [Quality and ongoing improvement](#quality-and-ongoing-improvement)
- [Documentation](#documentation)
- [Status](#status)
- [Credits](#credits)
- Weapon pages: [M4 Carbine](docs/weapons/zz_m4.md), [Assault Rifle](docs/weapons/zz_ak.md), [Carbine](docs/weapons/zz_bren.md), [Battle Rifle](docs/weapons/zz_scar.md), [VSS Vintorez](docs/weapons/zz_vss.md), [SMG](docs/weapons/zz_smg.md), [MP5](docs/weapons/zz_mp5.md), [Compact SMG](docs/weapons/zz_p90.md), [Shotgun](docs/weapons/zz_shotgun.md), [Combat Shotgun](docs/weapons/zz_spas.md), [Auto Shotgun](docs/weapons/zz_aa12.md), [Pistol](docs/weapons/zz_pistol.md), [Service Pistol](docs/weapons/zz_glock.md), [Hand Cannon](docs/weapons/zz_deagle.md), [Magnum Revolver](docs/weapons/zz_revolver.md), [Marksman Rifle](docs/weapons/zz_dmr.md), [Hunting Rifle](docs/weapons/zz_hunting.md), [Sniper Rifle](docs/weapons/zz_sniper.md), [Light Machine Gun](docs/weapons/zz_lmg.md), [Grenade Launcher](docs/weapons/zz_m79.md), [Rocket Launcher](docs/weapons/zz_rpg.md), [Frag Grenade](docs/weapons/zz_frag.md), [Combat Knife](docs/weapons/zz_knife.md), [Machete](docs/weapons/zz_machete.md), [Baseball Bat](docs/weapons/zz_bat.md), [Crowbar](docs/weapons/zz_crowbar.md), [Axe](docs/weapons/zz_axe.md), [Sledgehammer](docs/weapons/zz_sledge.md)
- [What a game must give the weapon viewmodel](docs/lighting.md)
<!-- /gen_readme:toc -->

### In GameSpice

- **[GameSpice](https://gamespice.net)**: the pack is published to the Workshop as `zz-modern-weapons`. Add it to a server's or game's pack list and its weapons appear in the spawn menu under Melee, Sidearms, Primary, Heavy and Thrown; players get it with the server's pack overlay, so there is nothing to install.
- **Playlot:** Playlot automatically places the pack's items into its spawn menu so you can test them there, or use the [Workbench](https://github.com/gamespice-platform/workbench) tool.
- **Your own Godot game:** link or copy `addons/zz_modern_weapons` beside gs-weapon and use the code in [Using it](#using-it).

Every weapon has a decimated PBR model. Metal keeps its authored values, so the view that draws it must give it something to reflect: see [docs/lighting.md](docs/lighting.md). Each weapon also has a `weight` in kg in its profile.

<!-- gen_readme:summary -->
## Weapons

Each weapon has its own page with full specifications, screenshots and animations.

| | Weapon | Class | Damage | Fire rate |
| --- | --- | --- | --- | --- |
| <a href="docs/weapons/zz_m4.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_m4_thumb.webp" width="160" alt="M4 Carbine"></a> | [M4 Carbine](docs/weapons/zz_m4.md) | Assault rifle | 29 | 800 rpm |
| <a href="docs/weapons/zz_ak.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_ak_thumb.webp" width="160" alt="Assault Rifle"></a> | [Assault Rifle](docs/weapons/zz_ak.md) | Assault rifle | 34 | 600 rpm |
| <a href="docs/weapons/zz_bren.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_bren_thumb.webp" width="160" alt="Carbine"></a> | [Carbine](docs/weapons/zz_bren.md) | Assault rifle | 26 | 700 rpm |
| <a href="docs/weapons/zz_scar.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_scar_thumb.webp" width="160" alt="Battle Rifle"></a> | [Battle Rifle](docs/weapons/zz_scar.md) | Battle rifle | 46 | 420 rpm |
| <a href="docs/weapons/zz_vss.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_vss_thumb.webp" width="160" alt="VSS Vintorez"></a> | [VSS Vintorez](docs/weapons/zz_vss.md) | Suppressed rifle | 38 | 780 rpm |
| <a href="docs/weapons/zz_smg.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_smg_thumb.webp" width="160" alt="SMG"></a> | [SMG](docs/weapons/zz_smg.md) | SMG | 18 | 900 rpm |
| <a href="docs/weapons/zz_mp5.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_mp5_thumb.webp" width="160" alt="MP5"></a> | [MP5](docs/weapons/zz_mp5.md) | SMG | 22 | 750 rpm |
| <a href="docs/weapons/zz_p90.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_p90_thumb.webp" width="160" alt="Compact SMG"></a> | [Compact SMG](docs/weapons/zz_p90.md) | SMG | 19 | 880 rpm |
| <a href="docs/weapons/zz_shotgun.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_shotgun_thumb.webp" width="160" alt="Shotgun"></a> | [Shotgun](docs/weapons/zz_shotgun.md) | Shotgun | 12 x 9 | one shot every 0.86 s |
| <a href="docs/weapons/zz_spas.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_spas_thumb.webp" width="160" alt="Combat Shotgun"></a> | [Combat Shotgun](docs/weapons/zz_spas.md) | Shotgun | 10 x 8 | one shot every 0.32 s |
| <a href="docs/weapons/zz_aa12.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_aa12_thumb.webp" width="160" alt="Auto Shotgun"></a> | [Auto Shotgun](docs/weapons/zz_aa12.md) | Shotgun | 8 x 8 | 300 rpm |
| <a href="docs/weapons/zz_pistol.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_pistol_thumb.webp" width="160" alt="Pistol"></a> | [Pistol](docs/weapons/zz_pistol.md) | Pistol | 24 | 330 rpm |
| <a href="docs/weapons/zz_glock.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_glock_thumb.webp" width="160" alt="Service Pistol"></a> | [Service Pistol](docs/weapons/zz_glock.md) | Pistol | 20 | 420 rpm |
| <a href="docs/weapons/zz_deagle.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_deagle_thumb.webp" width="160" alt="Hand Cannon"></a> | [Hand Cannon](docs/weapons/zz_deagle.md) | Pistol | 78 | one shot every 0.46 s |
| <a href="docs/weapons/zz_revolver.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_revolver_thumb.webp" width="160" alt="Magnum Revolver"></a> | [Magnum Revolver](docs/weapons/zz_revolver.md) | Pistol | 62 | one shot every 0.4 s |
| <a href="docs/weapons/zz_dmr.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_dmr_thumb.webp" width="160" alt="Marksman Rifle"></a> | [Marksman Rifle](docs/weapons/zz_dmr.md) | Marksman rifle | 58 | one shot every 0.25 s |
| <a href="docs/weapons/zz_hunting.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_hunting_thumb.webp" width="160" alt="Hunting Rifle"></a> | [Hunting Rifle](docs/weapons/zz_hunting.md) | Marksman rifle | 95 | one shot every 1.09 s |
| <a href="docs/weapons/zz_sniper.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_sniper_thumb.webp" width="160" alt="Sniper Rifle"></a> | [Sniper Rifle](docs/weapons/zz_sniper.md) | Sniper rifle | 125 | one shot every 1.33 s |
| <a href="docs/weapons/zz_lmg.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_lmg_thumb.webp" width="160" alt="Light Machine Gun"></a> | [Light Machine Gun](docs/weapons/zz_lmg.md) | Machine gun | 26 | 700 rpm |
| <a href="docs/weapons/zz_m79.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_m79_thumb.webp" width="160" alt="Grenade Launcher"></a> | [Grenade Launcher](docs/weapons/zz_m79.md) | Launcher | 30 | one shot every 1 s |
| <a href="docs/weapons/zz_rpg.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_rpg_thumb.webp" width="160" alt="Rocket Launcher"></a> | [Rocket Launcher](docs/weapons/zz_rpg.md) | Launcher | 60 | one shot every 2 s |
| <a href="docs/weapons/zz_frag.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_frag_thumb.webp" width="160" alt="Frag Grenade"></a> | [Frag Grenade](docs/weapons/zz_frag.md) | Grenade | 120 splash | one throw every 1 s |
| <a href="docs/weapons/zz_knife.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_knife_thumb.webp" width="160" alt="Combat Knife"></a> | [Combat Knife](docs/weapons/zz_knife.md) | Melee | 50 | one swing every 0.43 s |
| <a href="docs/weapons/zz_machete.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_machete_thumb.webp" width="160" alt="Machete"></a> | [Machete](docs/weapons/zz_machete.md) | Melee | 62 | one swing every 0.6 s |
| <a href="docs/weapons/zz_bat.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_bat_thumb.webp" width="160" alt="Baseball Bat"></a> | [Baseball Bat](docs/weapons/zz_bat.md) | Melee | 45 | one swing every 0.5 s |
| <a href="docs/weapons/zz_crowbar.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_crowbar_thumb.webp" width="160" alt="Crowbar"></a> | [Crowbar](docs/weapons/zz_crowbar.md) | Melee | 55 | one swing every 0.46 s |
| <a href="docs/weapons/zz_axe.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_axe_thumb.webp" width="160" alt="Axe"></a> | [Axe](docs/weapons/zz_axe.md) | Melee | 85 | one swing every 0.8 s |
| <a href="docs/weapons/zz_sledge.md"><img src="https://raw.githubusercontent.com/zees-games/zz-modern-weapons/main/docs/img/zz_sledge_thumb.webp" width="160" alt="Sledgehammer"></a> | [Sledgehammer](docs/weapons/zz_sledge.md) | Melee | 140 | one swing every 1.5 s |

*Rates are the time between shots and ignore reloading; rpm is the cyclic rate of an automatic weapon.*
<!-- /gen_readme:summary -->

## Download / Getting started

This is a content pack for a GameSpice game, not a standalone download. Install [Godot 4.7+](https://godotengine.org/download), then let [gs-bootstrap](https://github.com/gamespice-platform/bootstrap) clone the game and link this pack into it:

```bash
git clone https://github.com/gamespice-platform/bootstrap.git
cd bootstrap
./bootstrap.sh
```

The large content files are not in git: `./fetch-content.sh` here (or bootstrap) fetches them as pinned in `content.lock.json`.

A ready-to-play bundle is not available yet; it is planned with the games' next release.

## What's in it

| What | Count | Which |
| --- | --- | --- |
| Weapons (`provides.json`) | 28 |  |

## Using it

```gdscript
var catalogue := ZzWeaponPack.catalogue()      # a GSWeaponCatalogue
var model := ZzWeaponArt.instantiate(ZzWeaponIds.M4)
```

A game's spawn menu calls `ZzSpawnProvider.spawn_entries()` (in `addons/zz_modern_weapons/spawn_provider.gd`) and gets one `{category, id, name, icon, kind: "weapon", spawn, cfg_hint}` row per weapon. The Workshop form (`weapons/*.tres` and `provides.json`) is generated by `tools/export-defs.sh`.

## Settings

Every number is in a weapon profile, `cfg/addon/zz_modern_weapons/weapon/<id>.yml`: common keys at the top (damage, rate, recoil, spread, magazine, reload, range), the pack's own under `extra:`, and a `menu:` block. A weapon with upgrades has a folder with `upgrades/<id>.yml` (the rifle and the shotgun do).

```yaml
m4:
  damage: 35
  rpm: 700
  magazine: 20
```

Put your own changes in `cfg/game/<game>/weapon/` or `cfg/server/weapon/` and leave the shipped files alone. A key you do not list keeps its default; an unknown key is logged and ignored.

## Testing

`./game.sh test` parses every script and runs the pack's suite. `tools/screenshot.sh [--all|<weapon>]` renders the rack to `screenshots/`.

The weapon gallery and tables in this README are generated; edit the words in [docs/readme/weapons.yml](docs/readme/weapons.yml), never the tables:

- `tools/gen_readme.sh` renders every weapon in a studio scene (`tools/readme_shot.tscn`, light and pose in `tools/readme.cfg`) on a GPU box through `heavy`, writes `docs/img/<id>.webp` and `<id>_thumb.webp`, and rewrites the generated parts of this file and the weapon pages. `--ids zz_ak,zz_m4` re-renders only those.
- `tools/gen_readme.sh --text` rewrites the summary table and the [weapon pages](docs/weapons/) from `weapons/*.tres` and the profiles; run it after any tuning change. `--check` exits 1 when this file or a page is out of date.
- The GIFs and stills on the weapon pages are first-person frames in the Zombie Zone chapel yard: `heavy -- tools/media_shot.sh` on a GPU box, then `tools/gen_media.py` (ffmpeg and ImageMagick) writes `docs/media/`.
- The scripts are pack-agnostic: another pack copies `tools/readme_shot.*`, `tools/readme.cfg` (its art call or a model glob), `tools/gen_readme.*` and its own `docs/readme/weapons.yml`.

<!-- gen_readme:quality -->
## Quality and ongoing improvement

The models, textures, animations, sounds and maps in this pack are improved automatically and recursively by AI agents. [Nightly](https://github.com/gamemann/nightly) keeps a board of improvement items. Agents pick up an item, make the change, render fresh frames and check them with a visual judge. Judge findings become new items, and the loop repeats until the result is production quality. Improvements ship as new pack versions, and the screenshots in this README are re-shot each time. Some assets are still low quality today. A reviewed asset audit (RSI, the repeated scoring of every weapon's model, textures, animations and sockets) ranks the weakest first: its latest pass re-baked the textures of 18 weapons from the authors' original maps (colour up to 2048 px), taking the pack from 2 to 20 of 28 weapons passing the high tier; the vss, scar, hunting rifle and four melee weapons are still on the list.
<!-- /gen_readme:quality -->

## Documentation

- [`docs/lighting.md`](docs/lighting.md): The weapon models keep their authored PBR values, metal included (steel barrels and receivers are metallic near 1).

## Status

- This pack is still a big work in progress and in development. A lot of it works, but it is not ready for general release or use yet.
- [GameSpice](https://gamespice.net) and the games together are now over 1.5 million lines of code as a whole. There is a lot to it, and that is a big part of why things take time.
- It is developed by one person right now, [gamemann](https://github.com/gamemann).
- Expect rough edges, crashes and breaking changes.
- Report problems on the [issue tracker](https://github.com/zees-games/zz-modern-weapons/issues).

## Credits

Only CC0 and CC BY models are used. Each was decimated and re-textured for this pack. Full change notes are in [CREDITS.md](CREDITS.md); a game can show `ZzSpawnProvider.credits_line()`. The attachment models are built from Godot primitives in this repository. The code is MIT, see [LICENSE](LICENSE).

| Weapon | Model | Author | Licence | Source |
| --- | --- | --- | --- | --- |
| `zz_vss` | Special Sniper Rifle VSS Vintorez | Arms Museum | CC0 1.0 | [link](https://sketchfab.com/3d-models/special-sniper-rifle-vss-vintorez-4d5d8c1b7b79429abfa4816f18330089) |
| `zz_m4` | Classic M4 | SpatialNeglect (Mateusz Woliński) | CC BY 4.0 | [link](https://sketchfab.com/3d-models/classic-m4-a747ebdbb3d941ecb09b459c62865a75) |
| `zz_sniper` | Sniper | DJMaesen | CC BY 4.0 | [link](https://sketchfab.com/3d-models/sniper-cdefd833b4b5407ba32c53c9e7f50cae) |
| `zz_knife` | Fighting Ka-Bar knifes | vitvitskyi | CC BY 4.0 | [link](https://sketchfab.com/3d-models/fighting-ka-bar-knifes-b3c3a8c7c28349268f6631567cf01d8a) |
| `zz_pistol` | Vis P35(p) pistol | Virtual Museums of Małopolska | CC0 1.0 | [link](https://sketchfab.com/3d-models/vis-p35p-pistol-babe98e5485241f1971c10544f2ff796) |
| `zz_shotgun` | Shotgun | Virtual Museums of Małopolska | CC0 1.0 | [link](https://sketchfab.com/3d-models/shotgun-3c3ed272927c4f3d83d607b2acbf7aab) |
| `zz_smg` | SMG-M32 | Frostoise | CC BY 4.0 | [link](https://sketchfab.com/3d-models/smg-m32-3a5f98f75e804e5888379cbe640cc883) |
| `zz_frag` | M69 Frag Grenade | Riley Lewand | CC BY 4.0 | [link](https://sketchfab.com/3d-models/m69-frag-grenade-e94d90f68bdb4fd68d7a0aac6d9c5dd0) |
| `zz_revolver` | GameReady: Colt Python Revolver | HYQQM | CC BY 4.0 | [link](https://sketchfab.com/3d-models/gameready-colt-python-revolver-3def6e3980e64dfa832f298004ce1b94) |
| `zz_mp5` | HK MP5 (9mm submachine gun) | quick_loop | CC BY 4.0 | [link](https://sketchfab.com/3d-models/hk-mp5-9mm-submachine-gun-c503d96157614fb78b5953d49e643b78) |
| `zz_spas` | SPAS 12 shotgun | quick_loop | CC BY 4.0 | [link](https://sketchfab.com/3d-models/spas-12-shotgun-a0f118ec8a984f09b602fb3a54f56a9e) |
| `zz_lmg` | M249 Machine Gun | Kendrick Russell | CC BY 4.0 | [link](https://sketchfab.com/3d-models/m249-machine-gun-bf0105376a2d4c37926f3ce95316460d) |
| `zz_dmr` | M14 RIFLE | Ecler | CC BY 4.0 | [link](https://sketchfab.com/3d-models/m14-rifle-94920332fc7a4d63939b88a8a54baead) |
| `zz_m79` | M79 Grenade Launcher | denis1.eremin | CC BY 4.0 | [link](https://sketchfab.com/3d-models/m79-grenade-launcher-f1309916894a45e3ae6eb24f17f728d4) |
| `zz_ak` | AK-47 (Assault rifle) | quick_loop | CC BY 4.0 | [link](https://sketchfab.com/3d-models/ak-47-assault-rifle-46a36e92379341d495fdcd7750a7ebc3) |
| `zz_scar` | Low-Poly FN SCAR-H, SF inspired attachments | notcplkerry | CC BY 4.0 | [link](https://sketchfab.com/3d-models/low-poly-fn-scar-h-sf-inspired-attachments-6687ac94f30d4d8abd0fb3df6924c650) |
| `zz_bren` | low-poly CZ Bren 2 | D_U | CC BY 4.0 | [link](https://sketchfab.com/3d-models/low-poly-cz-bren-2-90b2de2d55e9458f9c7d8ffeac9003af) |
| `zz_glock` | glock 17 | Friendly | CC BY 4.0 | [link](https://sketchfab.com/3d-models/glock-17-ccf58223a7804de8b15d1d35b7d0b587) |
| `zz_deagle` | Desert Eagle | ELIZION | CC BY 4.0 | [link](https://sketchfab.com/3d-models/desert-eagle-cabde59f5cf24effaf80536e35d04e95) |
| `zz_p90` | Low-Poly FN P90 | TastyTony | CC BY 4.0 | [link](https://sketchfab.com/3d-models/low-poly-fn-p90-96b61ebbbf154843b621ebf7f48647fc) |
| `zz_aa12` | AA-12 (Low Poly) | Jawa | CC BY 4.0 | [link](https://sketchfab.com/3d-models/aa-12-low-poly-3200bd6ec351461bae6853ba8c47e3ff) |
| `zz_rpg` | RPG-7 | Tactical_Beard | CC BY 4.0 | [link](https://sketchfab.com/3d-models/rpg-7-01c0fa7bb9e0439cac27264b3119a3fd) |
| `zz_machete` | Machete | Ulan Cabanilla | CC0 1.0 | [link](https://polyhaven.com/a/machete) |
| `zz_bat` | Baseball Bat | Enrique Martín | CC0 1.0 | [link](https://polyhaven.com/a/baseball_bat) |
| `zz_crowbar` | Crowbar 01 | Alexander Otterbeck | CC0 1.0 | [link](https://polyhaven.com/a/crowbar_01) |
| `zz_axe` | Wooden Axe 02 | Ulan Cabanilla | CC0 1.0 | [link](https://polyhaven.com/a/wooden_axe_02) |
| `zz_sledge` | Sledgehammer 01 | Dylan Guzman | CC0 1.0 | [link](https://polyhaven.com/a/sledgehammer_01) |
| `zz_hunting` | Bolt Action Rifle 7.62 | Mateusz Sadek | CC0 1.0 | [link](https://polyhaven.com/a/bolt_action_rifle_7_62) |
