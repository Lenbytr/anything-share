#Requires -RunAsAdministrator
# Development: puts a freshly built radio and service from build\stage into an
# installed anything-share and restarts the service. Logs to build\deploy.log.
param([string]$Target = "$env:ProgramFiles\anything-share")
$repo = Split-Path $PSScriptRoot -Parent
Start-Transcript "$repo\build\deploy.log" -Force | Out-Null
try {
  Stop-Service AnythingShareService -Force -ErrorAction SilentlyContinue
  Get-Process anything-share-service-rs, AnythingShareService, nekodrop-radio, awdld -ErrorAction SilentlyContinue | Stop-Process -Force
  Start-Sleep 2
  Copy-Item "$repo\build\stage\radio\nekodrop-radio.exe" "$Target\radio\" -Force
  Copy-Item "$repo\build\stage\anything-share-service-rs.exe" "$Target\" -Force
  if (Test-Path "$repo\build\stage\AnythingShareService.exe") { Copy-Item "$repo\build\stage\AnythingShareService.exe" "$Target\" -Force }
  # The client and the AirDrop engine too; the user's client is started again afterwards.
  Get-Process anything-share -ErrorAction SilentlyContinue | Stop-Process -Force
  Get-CimInstance Win32_Process -Filter "Name='anything-share-airdrop.exe'" | Where-Object { $_.ExecutablePath -like "$Target*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
  Start-Sleep 1
  Copy-Item "$repo\build\stage\anything-share.exe" "$Target\" -Force
  Copy-Item "$repo\build\stage\anything-share-airdrop.exe" "$Target\" -Force
  # The receiver's spare ports (8772-8779) beside 8771.
  Get-NetFirewallRule -DisplayName 'anything-share AirDrop receiver' -ErrorAction SilentlyContinue |
    Set-NetFirewallRule -LocalPort 8771-8779
  Set-Service AnythingShareService -StartupType Automatic
  Start-Service AnythingShareService
  Get-Item "$Target\radio\nekodrop-radio.exe", "$Target\anything-share-service-rs.exe" | Select-Object Name, LastWriteTime
  'deployed'
} catch { $_ | Out-String }
Stop-Transcript | Out-Null
