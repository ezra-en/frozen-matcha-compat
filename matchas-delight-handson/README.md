# FMF: Matcha's Delight + Hands-On Delight

Frozen Matcha (FMF) compatibility mod for **Matcha's Delight 1.8.5** and **Hands-On Delight 1.10.0+26.3** (with Farmer's Delight Refabricated 3.6.32) on Minecraft 26.3 Fabric.

## Why

Matcha's Delight re-adds Farmer's Delight recipes under `matchafd:` / `matcha:` and converts FD dough recipes to Matcha's dough item — which is `minecraft:shulker_spawn_egg` with the `matcha:dough` model. It also ships `matchafd:tag_dough`, a `farmersdelight:cutting` recipe turning Matcha dough into `farmersdelight:raw_pasta` ×4 with `#c:tools/knife`.

Hands-On Delight's `handson_delight:cut_in_strips` item tag only lists `#forge:dough`, `#c:dough`, `farmersdelight:wheat_dough` and `#c:foods/dough` (all `required: false`), and FD's own `wheat_dough` recipes are filtered out by Matcha's Delight. So Matcha dough wasn't recognised as dough by Handson's slicing behaviour.

This mod registers an embedded, always-enabled data pack that adds Matcha dough's item id (`minecraft:shulker_spawn_egg`) to `#c:dough` and `#c:foods/dough`, so Hands-On Delight treats Matcha dough as dough.

## Install

Drop `FMF-MatchaDelights+HandsonDelights-<version>.jar` into `mods/` (client + server). Requires Fabric API, Matcha's Delight 1.8.5, Farmer's Delight Refabricated 3.6.32 and Hands-On Delight 1.10.0+26.3. No datapack download.

## Note

`minecraft:shulker_spawn_egg` is Matcha's dough item id (Matcha retextures/relabels that base item). The tag matches that item id; in a Matcha world it is dough.
