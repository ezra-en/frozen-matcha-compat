# FMF: Icy's Better Horses Compat

[Source & issues](https://github.com/ezra-en/frozen-matcha-compat) · [Frozen Matcha](https://modrinth.com/mod/frozen-matcha)

Compatibility mod for **Frozen Matcha (FMF)** + **Icy's Better Horses 2.5.1** on Minecraft 26.3 (Fabric).

## Why

Icy's Better Horses' **Horse Medkit** recipe requires a Potion of Regeneration in the center slot. In Frozen Matcha, Raw Estus (blaze powder) cannot be kept in survival inventory: Matcha's Estus mechanic consumes it on pickup and converts it into Estus Ash (`minecraft:glowstone_dust`), and blazes drop Fire Charges instead of blaze rods/powder. That makes brewing regeneration potions effectively unobtainable in normal survival, which blocks the medkit recipe.

## What it does

Registers an always-enabled built-in data pack (id `icys-better-horses:icys_better_horses_compat`, sorted after Icy's own mod data pack) that overrides `data/icys-better-horses/recipe/horse_medkit_gear.json`.

The only change is the center ingredient: Potion of Regeneration -> Matcha's **Baked Golden Apple** (`minecraft:glistering_melon_slice`, the Matcha-renamed glistering melon slice).

```
Wool            Wool               Wool
Golden Carrot   Baked Golden Apple Golden Carrot
Golden Apple    Golden Apple       Golden Apple
```

Bake a Golden Apple in the **Oven** (or on a campfire) to get a Baked Golden Apple. All other ingredients and the result are unchanged.

## Install

Drop `fmf-26.3-compat-IcysBetterHorses-<version>+mod.jar` into `mods/` (client + server) alongside Icy's Better Horses >=2.5.1 and Frozen Matcha. Depends on Fabric API. No datapack download.

## Notes

- Targets Icy's Better Horses `>=2.5.1` on MC 26.3 / Fabric Loader >=0.19.5 / Java 25.
- The override is intentionally minimal (one recipe file). If Icy's Better Horses changes the medkit recipe id/path in a future version, this compat will need updating.
- Build: `./build.ps1` (uses the local ModrinthApp 26.3 metadata + profile Fabric API jar).

Unofficial; not affiliated with Icy's Better Horses or Matcha Flavoured authors. AI-assisted. CC-BY-NC-SA-4.0.
