# Frozen Matcha — Farmer's Delight / Matcha's Delight / Hands-On Delight compat

Tiny data-only overlay for **Hands-On Delight 1.10.0 + Matcha's Delight 1.8.5 + Farmer's Delight Refabricated 3.6.32** on Minecraft 26.3 (Fabric), with Frozen Matcha.

## Why

Matcha's Delight re-adds Farmer's Delight recipes under `matchafd:` / `matcha:` and converts FD dough recipes to Matcha's dough item — which is `minecraft:shulker_spawn_egg` with the `matcha:dough` model. But Hands-On Delight's `handson_delight:cut_in_strips` item tag only lists `#forge:dough`, `#c:dough`, `farmersdelight:wheat_dough` and `#c:foods/dough`, so Matcha dough was not recognised as dough by Handson's slicing behaviour (and FD's `wheat_dough` recipes are filtered out by Matcha's Delight anyway).

Handson's tag entries are `required: false` common tags, so adding Matcha dough's item id to `#c:dough` and `#c:foods/dough` makes Handson treat Matcha dough as dough — no mixin or FD recipe re-add needed.

## Install

**As a mod (recommended):** drop `frozen-matcha-farmers-delight-compat-<version>.jar` into `mods/` on server + client. It is a tiny Fabric mod (no mixins) that registers its embedded data pack as an always-enabled built-in pack — same mechanism Matcha's Delight / Natural Matcha use. Requires Fabric API.

**As a datapack:** the release also has `...-datapack.zip`; unzip into `world/datapacks/frozen-matcha-farmers-delight-compat/` (enabled above Matcha's Delight).

Requires Matcha's Delight 1.8.5, Farmer's Delight Refabricated 3.6.32 and Hands-On Delight 1.10.0+26.3.

## Note

`minecraft:shulker_spawn_egg` is Matcha's dough item id (Matcha retextures/relabels that base item). The tag matches that item id; in a Matcha world it is dough. Handson's existing `cut_in_strips` behaviour is what consumes the tag.
