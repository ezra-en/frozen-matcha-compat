#requires -Version 7.0
# Zips the datapack into build/libs/frozen-matcha-farmers-delight-compat-<version>.zip
param([string]$Version = "0.1.0")
$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$dist = Join-Path $root "build/libs"
Remove-Item $dist -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $dist | Out-Null
$stage = Join-Path $root "build/stage"
Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item (Join-Path $root "pack.mcmeta") $stage
Copy-Item (Join-Path $root "data") $stage -Recurse
$target = Join-Path $dist "frozen-matcha-farmers-delight-compat-$Version.zip"
Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $target -Force
Write-Host "Built $target"
