# Builds the Anything Share native Rust client (GPUI) and unified engine.
param([switch]$Wpf)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$cargo = (Get-Command cargo -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
if (-not $cargo -and (Test-Path "$env:USERPROFILE\.cargo\bin\cargo.exe")) { $cargo = "$env:USERPROFILE\.cargo\bin\cargo.exe" }
if (-not $cargo) { throw 'cargo not found: Rust toolchain is required to build the Rust backend workspace' }
Push-Location "$repo\rust"
try {
  $buildArgs = @('build', '--release', '-p', 'anything-share-gpui', '-p', 'anything-share-engine')
  & $cargo @buildArgs
  if ($LASTEXITCODE -ne 0) { throw 'Rust backend workspace build failed' }
} finally { Pop-Location }
