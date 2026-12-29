#requires -Version 7.0
<#
  Builds the Frozen Matcha x Farmer's Delight compat mod (plain javac, no Gradle/Loom)
  and the equivalent standalone datapack zip.
  MC 26.3 ships deobfuscated names, so no remapping is needed.
#>
param(
    [string]$MetaRoot  = "$env:APPDATA\ModrinthApp\meta",
    [string]$Profile   = "Flavoured My Matcha (v2)",
    [string]$McVersion = "26.3-0.19.5",
    [string]$Loader    = "0.19.5",
    [string]$Mixin     = "0.17.4+mixin.0.8.7",
    [switch]$Deploy
)
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$props = Get-Content (Join-Path $root "gradle.properties") -Raw
$version = [regex]::Match($props, '(?m)^mod_version\s*=\s*(.+)$').Groups[1].Value.Trim()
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
        $javac = $exe
        $jarTool = if ($candidate) { Join-Path $candidate "bin\jar.exe" } else { "jar" }
        Write-Host "Using $line"
        break
    }
}
if (-not $javac) { throw "No JDK $javaVersion or newer found." }

$out = Join-Path $root "build\classes"
$dist = Join-Path $root "build\libs"
$fapiExtract = Join-Path $root "build\fabric-api-parts"
Remove-Item $out, $dist, $fapiExtract -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $out, $dist, $fapiExtract | Out-Null

# classpath: MC jar + fabric-loader + Fabric API resource-loader nested jars from the local profile
$libs = Join-Path $MetaRoot "libraries"
$cp = [System.Collections.Generic.List[string]]::new()
$cp.Add((Join-Path $MetaRoot "versions\$McVersion\$McVersion.jar"))
$cp.Add((Join-Path $libs "net\fabricmc\fabric-loader\$Loader\fabric-loader-$Loader.jar"))
$meta = Get-Content (Join-Path $MetaRoot "versions\$McVersion\$McVersion.json") -Raw | ConvertFrom-Json
foreach ($lib in $meta.libraries) {
    $rel = $lib.downloads.artifact.path
    if (-not $rel) { continue }
    $abs = Join-Path $libs $rel
    if (Test-Path $abs) { $cp.Add($abs) }
}
$fapiJar = Get-ChildItem (Join-Path $env:APPDATA "ModrinthApp\profiles\$Profile\mods") -Filter "fabric-api-*.jar" | Select-Object -First 1
if (-not $fapiJar) { throw "fabric-api jar not found in profile $Profile" }
& $jarTool --extract --file $fapiJar.FullName --dir $fapiExtract 2>$null | Out-Null
Get-ChildItem (Join-Path $fapiExtract "META-INF\jars") -Filter "fabric-resource-loader-v*.jar" | ForEach-Object {
    $cp.Add($_.FullName)
}
# also the API's core classes (PackActivationType etc. live in nested jars already extracted above)

$sources = @(Get-ChildItem (Join-Path $root "src\main\java") -Recurse -Filter *.java | ForEach-Object { $_.FullName })
& $javac -nowarn -encoding UTF-8 -cp ($cp -join ";") -d $out @sources
if ($LASTEXITCODE -ne 0) { throw "javac failed" }

Copy-Item (Join-Path $root "src\main\resources\*") $out -Recurse -Force
$packDest = Join-Path $out "resourcepacks\farmers_delight_compat"
New-Item -ItemType Directory -Force $packDest | Out-Null
Copy-Item (Join-Path $root "pack\pack.mcmeta") $packDest -Force
Copy-Item (Join-Path $root "pack\data") $packDest -Recurse -Force

$target = Join-Path $dist "frozen-matcha-farmers-delight-compat-$version.jar"
& $jarTool --create --file $target -C $out .
if ($LASTEXITCODE -ne 0) { throw "jar failed" }
Write-Host "Built $target ($([math]::Round((Get-Item $target).Length / 1kb, 1)) KiB)"

# standalone datapack zip too
$zipTarget = Join-Path $dist "frozen-matcha-farmers-delight-compat-$version-datapack.zip"
Compress-Archive -Path (Join-Path $root "pack\*") -DestinationPath $zipTarget -Force
Write-Host "Built $zipTarget"

if ($Deploy) {
    $mods = Join-Path $env:APPDATA "ModrinthApp\profiles\$Profile\mods"
    if (-not (Test-Path $mods)) { throw "Profile mods folder not found: $mods" }
    Copy-Item $target $mods -Force
    Write-Host "Deployed to $mods"
}
