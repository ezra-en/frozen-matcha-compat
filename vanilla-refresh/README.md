# FMF: Vanilla Refresh Compat

[Modrinth](https://modrinth.com/mod/fmf-vanilla-refresh-compat) · [Source & issues](https://github.com/ezra-en/frozen-matcha-compat) · [Frozen Matcha](https://modrinth.com/mod/frozen-matcha)

Compatibility mod for **Frozen Matcha (FMF)** + **Vanilla Refresh 1.4.33** on Minecraft 26.3 (Fabric).

## Why

Vanilla Refresh's 26.3 overlay craft advancements (`vanilla_refresh:advancement/craft/any.json`, `any_stacks.json`, ~14 `specific/*.json`) use `minecraft:recipe_crafted` criteria referencing 361 vanilla recipe ids that Matcha's `pack.mcmeta` filter removes. On 26.3 this crashes startup with `Unbound values in registry minecraft:recipe`. VR 1.4.33 did not change these files.

## What it does

Registers an always-enabled built-in data pack (id `mr_vanilla_refresh:vanilla_refresh_compat`, deliberately sorted right after VR's pack so it wins in both pack-ordering schemes) that:

- overrides 9 VR craft advancements with copies where blocked recipe refs/criteria (and their `requirements` entries) are removed;
- hides 5 advancements that would be left with no criteria (`conduit`, `disc_5`, `enchanting_table`, `ender_eye`, `mace`) via our pack's `filter`;
- leaves the 2 untouched files (`anvil`, `beacon`) to VR.

Result: 3,662 criteria/refs → 2,823; 0 blocked recipe refs remain. Runtime-tested on a 26.3 dedicated server with Frozen Matcha + VR 1.4.33: boots to `Done` and `/reload` succeeds.

## Install

Drop `fmf-26.3-compat-VanillaRefresh-<version>+mod.jar` into `mods/` (client + server) alongside Vanilla Refresh 1.4.33 and Frozen Matcha. Depends on `mr_vanilla_refresh >=1.4.33` and Fabric API. No datapack download.

## Regenerate

`bun tools/generate.ts --vr <path-to-vanilla-refresh.jar>` rebuilds `pack/` from Matcha's `pack.mcmeta` + the VR jar and self-validates. `./build.ps1` builds the jar.
