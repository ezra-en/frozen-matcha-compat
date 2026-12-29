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

$version = [regex]::Match($props, '(?m)^mod_version\s*=\s*(.+)$').Groups[1].Value.Trim()
$target  = Join-Path $dist "frozen-matcha-companion-compat-$version.jar"
& $jarTool --create --file $target -C $out .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }
Write-Host "Built $target ($([math]::Round((Get-Item $target).Length / 1kb, 1)) KiB)"

if ($Deploy) {
    $mods = Join-Path $env:APPDATA "ModrinthApp\profiles\$Profile\mods"
    if (-not (Test-Path $mods)) { throw "Profile mods folder not found: $mods" }
    Copy-Item $target $mods -Force
    Write-Host "Deployed to $mods"
}
