# FMF: Matcha Flavoured Companion Compat

[Modrinth](https://modrinth.com/mod/fmf-companion-compat) · [Source & issues](https://github.com/ezra-en/frozen-matcha-compat) · [Frozen Matcha](https://modrinth.com/mod/frozen-matcha)

Client-only Fabric mod for **Frozen Matcha (FMF)** + **Matcha Flavoured Companion 1.5.6** on Minecraft 26.3.

- Mixin into Companion's `MatchaDetectionRules.select` so worlds with Frozen Matcha 1.12.10 content select Companion's `current` 26.3 profile (stock Companion only accepts Matcha 1.12.7-beta / its 36-enchantment signature).
- Overlay assets added in Matcha 1.12.8–1.12.10 that Companion's 26.3 profile (built from 1.12.7-beta) lacks: shelf-mushroom foods and other new items/textures, missing lang keys (key-merge only), and the removed-XP-orb sound event. Paths Companion already defines still win.
- Mixin into `PackSelectionModel.getSelected` / `getUnselected` to hide Companion's ~520 built-in `matcha_flavoured_companion:profile_*` visual layers from the vanilla resource-pack selection screen. They stay in the model's selected list, so they remain active and are kept selected when the screen is committed; use Companion's own settings to toggle them.
- Optional **Packed Packs** 2.5.0 integration (separate non-required mixin config): Packed Packs replaces the vanilla pack screen and builds its own node list, so `PackedPacksPackListStateMixin` also filters Companion's layers out of Packed Packs' `PackListState` visible list (while leaving the underlying enabled packs list intact).
- Jar: `fmf-26.3-compat-MatchaFlavouredCompanion-<version>+mod.jar`. Depends on `matcha_flavoured_companion >=1.5.6 <1.6.0`.

Build with `./build.ps1` (overlay source defaults to `..\..\frozen-matcha\MF_resourcepack\assets`, override with `-OverlaySource`). Deploy with `-Deploy`.
