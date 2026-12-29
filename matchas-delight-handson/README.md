# FMF: Matcha's Delight + Hands-On Delight Compat

[Modrinth](https://modrinth.com/mod/fmf-matchas-delight-handson-compat) · [Source & issues](https://github.com/ezra-en/frozen-matcha-compat) · [Frozen Matcha](https://modrinth.com/mod/frozen-matcha)

Frozen Matcha (FMF) compatibility mod for **Matcha's Delight 1.8.5** and **Hands-On Delight 1.10.0+26.3** (with Diegesis 1.0.0-beta.36+26.3 and Farmer's Delight Refabricated 3.6.32) on Minecraft 26.3 Fabric.

## What it does

1. **Matcha dough for Hands-On Delight slicing (data pack)** — Matcha's Delight converts FD dough recipes to Matcha dough (`minecraft:shulker_spawn_egg` with the `matcha:dough` model) and ships `matchafd:tag_dough` (FD cutting: Matcha dough → 4 raw pasta with `#c:tools/knife`). Hands-On Delight's `handson_delight:cut_in_strips` tag only checks `#c:dough`, `#c:foods/dough`, `farmersdelight:wheat_dough` (optional entries). This mod registers an always-enabled embedded data pack adding Matcha dough to `#c:dough` and `#c:foods/dough`.
2. **Hands-On Delight cooking-pot preview fix (client mixin)** — HoD's right-side `preview` node is set with `Visual.ofItem(preview.getItem())`, discarding data components, so component-modelled Matcha dishes (latke, meads, etc. — 38 of 75 `farmersdelight:cooking` recipes in Matcha's Delight) show as their vanilla base item (e.g. poisonous potato). The mixin injects at the tail of `PotBehavior.refresh` and, when the preview stack's `item_model` differs from its base item's default, renders the full stack through Diegesis `SceneDraw.item(..., ItemDisplayContext.FIXED, ...)`. The real cooked item and tooltip were already correct. (0.3.2: the painter class was moved out of the mixin package — Mixin refuses to load non-mixin classes from a declared mixin package, which made component-modelled previews invisible in 0.3.1.)

## Install

Drop `fmf-26.3-compat-MatchaDelights+HandsonDelights-<version>+mod.jar` into `mods/` (client + server). Requires Fabric API, Matcha's Delight >=1.8.5 <2.0.0, Hands-On Delight >=1.10.0 <1.11.0, Diegesis >=1.0.0-beta.36 <1.1.0, Farmer's Delight Refabricated 3.6.32. No datapack download.

## Notes

- The client mixin targets HoD 1.10.x internals (`PotBehavior.refresh`) and Diegesis beta.36 APIs; version ranges are pinned. If HoD changes, update the mixin/module.
- Build: `./build.ps1` (compile-only HoD/Diegesis/FD jars default to the audit copies under `%TEMP%\opencode\...`; override via parameters).
