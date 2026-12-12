# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A 100% restoration of the classic **[TiGservers.com] CS1.6 #11 喪屍場** (ZM|biohazard) server, as shown in the reference trailer. Built on **AMXX 1.9.0** + **Zombie Plague 5.0 (patched)**. README and TODO are in English; **all code, comments, identifiers, and config stay in English** — match the surrounding file.

Status: planning / partial. Most gameplay is unwritten — `TODO.md` is the source of truth for what exists vs. what's planned.

## Scope of this repo

This repo does **not** contain a full HLDS/AMXX/ZP install. It holds **only the TIG-specific customizations** meant to drop on top of an existing install:

- 6 custom `.sma` plugins + 1 shared `.inc` (everything else in `plugins-zp50_ammopacks.ini` comes from the stock ZP 5.0 patched install).
- Custom player/zombie models and sounds under `cstrike/models/` and `cstrike/sound/`.
- Tuned config in `cstrike/addons/amxmodx/configs/` (notably `zombieplague.cfg` / `.ini`).

`.gitignore` excludes stock AMXX/ZP binaries, stock configs, and HLDS runtime files. When adding files, confirm they're TIG-specific, not stock — stock files belong in the base install, not here.

## Build / run

Plugins are Pawn (`.sma`) compiled with the **AMXX 1.9.0 compiler** (`amxxpc` / `compile.exe`). No in-repo build script.

1. Compile each `cstrike/addons/amxmodx/scripting/*.sma` → `.amxx`.
2. Place outputs in `cstrike/addons/amxmodx/plugins/`.
3. Plugins must be listed in `cstrike/addons/amxmodx/configs/plugins-zp50_ammopacks.ini` to load (the two custom plugins — `WeaponDynamicLight` and the `zp50_*` overrides — are already wired in).
4. Run server: `./hlds_run -game cstrike +map de_dust2 +maxplayers 32 -insecure`.

To compile a single plugin: `amxxpc <file.sma> -i<include dir>`. The shared include is `scripting/include/screenfade_util.inc`.

## Architecture

**Plugin model:** each `.sma` is a standalone AMXX plugin that hooks Zombie Plague 5.0 via its forward/API layer (`zp50_items`, `zp50_core`, etc.), not via hardcoded patches. New gameplay features = new plugin + register via `plugins-zp50_ammopacks.ini`.

**Extra items pattern** (see `zp50_item_armor.sma`, `zp50_item_healthkit.sma`): `zp_items_register(name, cost)` in `plugin_init` → gate availability in `zp_fw_items_select_pre` (hide for zombies) → apply effect + feedback in `zp_fw_items_select_post`. Screen feedback goes through the shared `UTIL_ScreenFade` stock.

**Shared include — `screenfade_util.inc`:** the only custom include. Provides `UTIL_ScreenFade(id, color[RGB], fxtime, holdtime, alpha)` for the colored screen-fade feedback convention used across items:
- Green `{0,255,0}` = armor (AP)
- Blue = health (HP)

Reuse this instead of hand-rolling `ScreenFade` messages.

**Grenade overrides** (`zp50_grenade_fire.sma`, `zp50_grenade_frost.sma`): replace stock ZP grenades, adding Dynamic Light effects.

**Game modes (planned, RE-flavored):** RE2 = G-Virus line (Leon/Claire/Ada leaders); RE3 = Nemesis line. Differs from original TiG "NG MODE" by splitting N (RE3) and G (RE2) per the source games. See `TODO.md` for the N-1/N-2, G-1/G-2/G-3 progression and per-leader stat tuning — none of this is implemented yet.

**Tuning lives in config, not code.** Class health/speed/gravity/aura, nemesis/survivor multipliers, and item costs are in `configs/zombieplague.cfg` and `zombieplague.ini` — edit there before touching a plugin.
