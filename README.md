# Frozen Matcha — compat mods

Small, separate compatibility shims for **Frozen Matcha** (the unofficial compatibility + bug-fix continuation of Matcha Flavoured for Minecraft 26.3 / 1.12.10).

Each subfolder is an independent Fabric mod with its own jar and release tags. Nothing here is part of the Frozen Matcha datapack/mod itself; install a shim only alongside the third-party addon it targets.

| Folder | Mod id | Targets | What it does |
|---|---|---|---|
| `companion/` | `frozen-matcha-companion-compat` | Matcha Flavoured Companion 1.5.6 (client-side) | Mixes into Companion's `MatchaDetectionRules.select` so a world with Frozen Matcha content selects Companion's `current` (26.3) profile even though stock Companion only accepts Matcha 1.12.7-beta / 36 legacy enchantments |
| `vanilla-refresh/` | *(planned)* | Vanilla Refresh 1.4.33 | Compat overlay so VR's craft advancements stop referencing the 361 vanilla recipes Matcha filters out |
| `matchas-delight-handson/` | `fmf-matchas-delight-handson` | Matcha's Delight 1.8.5 + Hands-On Delight 1.10.0 + Farmer's Delight Refabricated 3.6.32 | Tiny Fabric mod registering an embedded data pack that adds Matcha dough (`minecraft:shulker_spawn_egg`) to `#c:dough` / `#c:foods/dough` so Hands-On Delight's `cut_in_strips` recognises Matcha dough. Jar: `FMF-MatchaDelights+HandsonDelights-<version>.jar`. No datapack builds. |

## Building

Requires the same local setup as `studious-keybinds-companion`: Windows + PowerShell 7, Modrinth App's metadata/libraries for MC 26.3 + Fabric 0.19.5, and a JDK 25.

```powershell
cd companion
./build.ps1
# optionally deploy into the Modrinth profile:
./build.ps1 -Deploy
```

Output: `companion/build/libs/frozen-matcha-companion-compat-<version>.jar`.

## Releases

Tag format: `<module>-v<version>` (e.g. `companion-v0.1.0`). Each release attaches that module's jar. No shim jar bundles or modifies the original addon; Mixin patches its classes at load time.

## Disclosures / license

Unofficial; not affiliated with or endorsed by the original Matcha Flavoured author or the addon authors. AI-assisted code (see the main Frozen Matcha repo). Licensed CC-BY-NC-SA-4.0.
