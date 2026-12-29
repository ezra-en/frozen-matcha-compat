#requires -Version 7.0
<#
  Builds the Frozen Matcha x Companion compat shim with plain javac (no Gradle / Loom).
  Modeled on studious-keybinds-companion/build.ps1.

  MC 26.3 ships a deobfuscated client jar (official names) and the mixin config
  has no refmap, so nothing needs remapping. Companion's runtime classes are
  only needed as compile-time stubs (see stubs/) and are targeted by name.

  Examples:
    ./build.ps1
    ./build.ps1 -Deploy
#>
param(
    [string]$MetaRoot  = "$env:APPDATA\ModrinthApp\meta",
    [string]$McVersion = "26.3-0.19.5",
    [string]$Loader    = "0.19.5",
    [string]$Mixin     = "0.17.4+mixin.0.8.7",
    [string]$Profile   = "Flavoured My Matcha (v2)",
    [string]$OverlaySource = (Join-Path (Split-Path $PSScriptRoot -Parent) "..\frozen-matcha\MF_resourcepack\assets"),
    [switch]$Deploy
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$libs = Join-Path $MetaRoot "libraries"
$ver  = Join-Path $MetaRoot "versions\$McVersion"
$json = Join-Path $ver "$McVersion.json"
$mcJar = Join-Path $ver "$McVersion.jar"

foreach ($p in @($json, $mcJar, $libs)) {
    if (-not (Test-Path $p)) { throw "Missing: $p" }
}

$props = Get-Content (Join-Path $root "gradle.properties") -Raw
$javaVersion = [regex]::Match($props, '(?m)^java_version\s*=\s*(.+)$').Groups[1].Value.Trim()

$candidates = @()
if ($env:JAVA_HOME) { $candidates += $env:JAVA_HOME }
try { $candidates += (& mise where "java@$javaVersion" 2>$null) } catch { }
$candidates += (Join-Path $env:USERPROFILE ".gradle\jdks\eclipse_adoptium-25-amd64-windows.2")
$candidates += ""
$javac = $null
foreach ($candidate in $candidates) {
    $exe = if ($candidate) { Join-Path $candidate "bin\javac.exe" } else { "javac" }
    try { $line = (& $exe -version 2>&1) -join " " } catch { continue }
    if ($line -match 'javac (\d+)' -and [int]$Matches[1] -ge [int]$javaVersion) {
        $javac   = $exe
        $jarTool = if ($candidate) { Join-Path $candidate "bin\jar.exe" } else { "jar" }
        Write-Host "Using $line"
        break
    }
}
if (-not $javac) { throw "No JDK $javaVersion or newer found (set JAVA_HOME or install via mise)." }

$cp = [System.Collections.Generic.List[string]]::new()
$cp.Add($mcJar)
$cp.Add((Join-Path $libs "net\fabricmc\fabric-loader\$Loader\fabric-loader-$Loader.jar"))
$cp.Add((Join-Path $libs "net\fabricmc\sponge-mixin\$Mixin\sponge-mixin-$Mixin.jar"))

$meta = Get-Content $json -Raw | ConvertFrom-Json
foreach ($lib in $meta.libraries) {
    $rel = $lib.downloads.artifact.path
    if (-not $rel) { continue }
    $abs = Join-Path $libs $rel
    if (Test-Path $abs) { $cp.Add($abs) }
}

$out   = Join-Path $root "build\classes"
$stubOut = Join-Path $root "build\stubs"
$dist  = Join-Path $root "build\libs"
Remove-Item $out, $stubOut, $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $out, $stubOut, $dist | Out-Null

# 1) compile Companion stubs (compile-time only, never packaged)
$stubSources = @(Get-ChildItem (Join-Path $root "stubs") -Recurse -Filter *.java | ForEach-Object { $_.FullName })
& $javac -nowarn -encoding UTF-8 -d $stubOut @stubSources
if ($LASTEXITCODE -ne 0) { throw "javac (stubs) failed" }
$cp.Add($stubOut)

# 2) compile the shim
$sources = @(Get-ChildItem (Join-Path $root "src\main\java") -Recurse -Filter *.java | ForEach-Object { $_.FullName })
if (-not $sources) { throw "No sources found." }
& $javac -nowarn -encoding UTF-8 -cp ($cp -join ";") -d $out @sources
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Copy-Item (Join-Path $root "src\main\resources\*") $out -Recurse -Force

# 3) Overlay assets added in Matcha 1.12.8-1.12.10 that Companion 1.5.6's 26.3 profile packs
#    (profile_current_base / profile_current__override_*) do not ship. Companion hides the
#    mr_matcha_flavoured mod resource pack and enables its own builtin packs above normal mod
#    packs, so the compat mod's own mod resource pack (pack id frozen-matcha-companion-compat)
#    acts as a fallback below Companion's packs: it only fills gaps, while Companion's profile
#    packs still win wherever they define the same path (lang files are merged key-by-key
#    lowest-to-highest priority, so Companion's terminology overrides still take precedence).
#    The list below is exactly assets/ in the main repo that are absent from the union of
#    Companion 1.5.6's profile_current* packs, minus matcha/textures/unused/*.
if (-not (Test-Path $OverlaySource)) { throw "Missing overlay asset source: $OverlaySource" }
$overlayRoot = (Resolve-Path $OverlaySource).Path
$overlayFiles = @(
    # 1.12.10 shelf mushroom update: 4 new foods + the shelf_mushroom item
    'matcha/items/braised_shelf_mushroom.json',
    'matcha/items/pickled_shelf_mushrooms.json',
    'matcha/items/shelf_mushroom_kombucha.json',
    'matcha/items/springy_stroganoff.json',
    'matcha/models/item/braised_shelf_mushroom.json',
    'matcha/models/item/pickled_shelf_mushrooms.json',
    'matcha/models/item/shelf_mushroom_kombucha.json',
    'matcha/models/item/springy_stroganoff.json',
    'matcha/textures/item/braised_shelf_mushroom.png',
    'matcha/textures/item/pickled_shelf_mushrooms.png',
    'matcha/textures/item/shelf_mushroom_kombucha.png',
    'matcha/textures/item/springy_stroganoff.png',
    'matcha/sounds/random/orb.ogg',
    'minecraft/items/shelf_mushroom.json',
    'minecraft/models/item/shelf_mushroom.json',
    'minecraft/textures/item/shelf_mushroom.png',
    # 1.12.10 block variants (deepslate redstone ore, sunflower variants)
    'minecraft/blockstates/deepslate_redstone_ore.json',
    'minecraft/blockstates/sunflower.json',
    'minecraft/models/block/deepslate_redstone_ore.json',
    'minecraft/models/block/deepslate_redstone_ore_1.json',
    'minecraft/models/block/deepslate_redstone_ore_2.json',
    'minecraft/models/block/sunflower_top.json',
    'minecraft/models/block/sunflower_top_1.json',
    'minecraft/models/block/sunflower_top_2.json',
    'minecraft/textures/block/deepslate_redstone_ore_1.png',
    'minecraft/textures/block/deepslate_redstone_ore_2.png',
    'minecraft/textures/block/sunflower_stem_1.png',
    'minecraft/textures/block/sunflower_stem_2.png',
    'minecraft/textures/block/sunflower_top_1.png',
    'minecraft/textures/block/sunflower_top_2.png',
    # 1.12.10 visuals (colormaps, invisible xp orb, horse UI, container slot)
    'minecraft/textures/colormap/Dry_foliage.png',
    'minecraft/textures/colormap/foliage_klei.png',
    'minecraft/textures/colormap/grass_klei.png',
    'minecraft/textures/entity/experience/experience_orb.png',
    'minecraft/textures/gui/container/horse.png',
    'minecraft/textures/gui/sprites/container/horse/chest_slots.png',
    'minecraft/textures/gui/sprites/container/slot.png'
)
# Whole directories copied as-is (40 translation files: 1.12.10 keys are missing from Companion's
# lang files; Minecraft merges lang per key, so our lower-priority pack only fills in absent keys).
$overlayDirs = @('minecraft/lang')

$assetsOut = Join-Path $out "assets"
foreach ($rel in $overlayFiles) {
    $src = Join-Path $overlayRoot $rel
    if (-not (Test-Path $src -PathType Leaf)) { throw "Missing overlay source file: $src" }
    $dst = Join-Path $assetsOut $rel
    New-Item -ItemType Directory -Force (Split-Path $dst -Parent) | Out-Null
    Copy-Item $src $dst -Force
}
$dirFileCount = 0
foreach ($relDir in $overlayDirs) {
    $srcDir = Join-Path $overlayRoot $relDir
    if (-not (Test-Path $srcDir)) { throw "Missing overlay source directory: $srcDir" }
    Get-ChildItem $srcDir -Recurse -File | ForEach-Object {
        $rel = [System.IO.Path]::GetRelativePath($overlayRoot, $_.FullName)
        $dst = Join-Path $assetsOut $rel
        New-Item -ItemType Directory -Force (Split-Path $dst -Parent) | Out-Null
        Copy-Item $_.FullName $dst -Force
        $dirFileCount++
    }
}

# sounds.json is merged per sound event across packs (SoundManager iterates the pack stack
# lowest -> highest priority), unlike single-file resources. Emit only the events added in
# 1.12.10 so we do not duplicate Companion's own entries.
$overlaySoundEvents = @{
    'matcha/sounds.json'    = 'entity.experience_orb.pickup'
    'minecraft/sounds.json' = 'entity.experience_orb.pickup'
}
foreach ($rel in $overlaySoundEvents.Keys) {
    $src = Join-Path $overlayRoot $rel
    if (-not (Test-Path $src -PathType Leaf)) { throw "Missing overlay source file: $src" }
    $all = Get-Content $src -Raw | ConvertFrom-Json -AsHashtable
    $event = $overlaySoundEvents[$rel]
    if (-not $all.ContainsKey($event)) { throw "Overlay sound event '$event' not found in $src" }
    $dst = Join-Path $assetsOut $rel
    New-Item -ItemType Directory -Force (Split-Path $dst -Parent) | Out-Null
    $partial = [ordered]@{}
    $partial[$event] = $all[$event]
    $partial | ConvertTo-Json -Depth 20 | Set-Content -Path $dst -Encoding utf8NoBOM
}
Write-Host "Overlay: $($overlayFiles.Count + $dirFileCount + $overlaySoundEvents.Count) assets from $overlayRoot"

$version = [regex]::Match($props, '(?m)^mod_version\s*=\s*(.+)$').Groups[1].Value.Trim()
$mc = [regex]::Match($props, '(?m)^minecraft_version\s*=\s*(.+)$').Groups[1].Value.Trim()
$target  = Join-Path $dist "fmf-$mc-compat-MatchaFlavouredCompanion-$version+mod.jar"
& $jarTool --create --file $target -C $out .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }
Write-Host "Built $target ($([math]::Round((Get-Item $target).Length / 1kb, 1)) KiB)"

if ($Deploy) {
    $mods = Join-Path $env:APPDATA "ModrinthApp\profiles\$Profile\mods"
    if (-not (Test-Path $mods)) { throw "Profile mods folder not found: $mods" }
    Copy-Item $target $mods -Force
    Write-Host "Deployed to $mods"
}
