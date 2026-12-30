# Frozen Matcha (FMF) - compat mods

Small compatibility mods (and, when appropriate, datapacks) for **[Frozen Matcha (FMF)](https://github.com/ezra-en/frozen-matcha)** — the unofficial compatibility + bug-fix continuation of Matcha Flavoured for Minecraft 26.3 / 1.12.10.

**Supported base:** FMF is the first-party supported Matcha Flavoured version for these compats. They may happen to work with upstream Matcha Flavoured 1.12.10, but FMF is the supported/tested target (and FMF links back here as its compat-mods repo).

Each folder is an independent compat with its own id/version/release tags. Code/mixin compats ship as Fabric mod jars; pure data-override compats may also be shipped as plain datapacks (loader-agnostic) when useful, especially for targets that aren't Fabric-only. Compat jar naming: `fmf-<mc>-compat-<Targets>-<rev>+mod.jar` (our name is shortened to `fmf`; target names are not abbreviated).

| Folder | Mod id | Targets | What it does |
|---|---|---|---|
| `companion/` | `fmf-matcha-flavoured-companion-compat` | Matcha Flavoured Companion 1.5.6 (client-only) | 1) Mixes into Companion's `MatchaDetectionRules.select` so Frozen Matcha 1.12.10 worlds select Companion's `current` 26.3 profile. 2) Overlays 1.12.10 assets missing from Companion's 1.12.7-era profile (new shelf-mushroom foods, lang keys, sounds, etc.). 3) Hides Companion's managed built-in `profile_*` layers from the resource-pack selection screen (vanilla screen + optional Packed Packs integration) while keeping them active. Jar: `fmf-26.3-compat-MatchaFlavouredCompanion-0.2.2+mod.jar`. |
| `matchas-delight-handson/` | `fmf-matchas-delight-handson-compat` | Matcha's Delight 1.8.5 + Hands-On Delight 1.10.0 (+ Diegesis 1.0.0-beta.36, Farmer's Delight Refabricated 3.6.32) | Data: adds Matcha dough (`minecraft:shulker_spawn_egg`) to `#c:dough`/`#c:foods/dough` so HoD's `cut_in_strips` recognises it. Client mixin: fixes HoD's cooking-pot preview rendering component-modelled Matcha results (e.g. latke) as the vanilla base item (poisonous potato). Jar: `fmf-26.3-compat-MatchaDelights+HandsonDelights-0.3.2+mod.jar`. |
| `vanilla-refresh/` | `fmf-vanilla-refresh-compat` | Vanilla Refresh 1.4.33 | Overrides VR's 26.3 craft advancements to strip the 361 recipe references that Matcha's pack filter blocks (which caused `Unbound values in registry minecraft:recipe`), and filters out the 5 advancements left with no criteria. Runtime-tested on a 26.3 dedicated server. Jar: `fmf-26.3-compat-VanillaRefresh-0.1.0+mod.jar`. |
| `icys-better-horses/` | `fmf-icys-better-horses-compat` | Icy's Better Horses 2.5.1 | Overrides Icy's Horse Medkit recipe to use Matcha's Baked Golden Apple (`minecraft:glistering_melon_slice`, baked from a Golden Apple in the Oven) instead of a Potion of Regeneration, which is unobtainable in Frozen Matcha because Raw Estus (blaze powder) is consumed on pickup. Jar: `fmf-26.3-compat-IcysBetterHorses-0.1.0+mod.jar`. |

## Modrinth

- FMF: Matcha Flavoured Companion Compat — <https://modrinth.com/mod/fmf-companion-compat>
- FMF: Matcha's Delight + Hands-On Delight Compat — <https://modrinth.com/mod/fmf-matchas-delight-handson-compat>
- FMF: Vanilla Refresh Compat — <https://modrinth.com/mod/fmf-vanilla-refresh-compat>
- Frozen Matcha (main mod) — <https://modrinth.com/mod/frozen-matcha>

The first three compat projects are currently submitted for Modrinth review (requested public).

## Dependencies

- **Companion compat** (client): `matcha_flavoured_companion >=1.5.6 <1.6.0` (+ Companion's own deps).
- **Matcha's Delight + Hands-On Delight compat**: `matchas-delight >=1.8.5 <2.0.0`, `handson_delight >=1.10.0 <1.11.0`, `diegesis >=1.0.0-beta.36 <1.1.0`, `fabric-api`.
- **Vanilla Refresh compat**: `mr_vanilla_refresh >=1.4.33`, `fabric-api`.
- **Icy's Better Horses compat**: `icys-better-horses >=2.5.1`, `fabric-api`.

## Building

Windows + PowerShell 7, Modrinth App metadata/libraries for MC 26.3 + Fabric 0.19.5, JDK 25. Each module has its own `build.ps1`; output goes to `<module>/build/libs/`.

## Releases

Tag format: `<folder>-v<rev>` (e.g. `companion-v0.2.2`, `matchas-delight-handson-v0.3.2`, `vanilla-refresh-v0.1.0`, `icys-better-horses-v0.1.0`). Each release attaches that module's built artifact(s) (usually `fmf-26.3-compat-…+mod.jar`; data-only compats may also include a plain datapack zip when published).

Unofficial; not affiliated with or endorsed by the original Matcha Flavoured author or the addon authors. AI-assisted code. CC-BY-NC-SA-4.0.
