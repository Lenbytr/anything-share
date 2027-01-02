# Builds every part of anything-share, stages it in build\stage, and makes
# build\anything-share-<version>-setup.exe with Inno Setup 6 (or a zip without it).
#   radio\    nekodrop-radio.exe (Intel) + Intel firmware, nekodrop-radio-iwm.exe (Intel 8265/9260/9560),
#             nekodrop-radio-rtl.exe (RTL8852CE), nekodrop-radio-rtw89.exe (RTL8922AE) + Realtek firmware,
#             nekodrop-radio-mt.exe (MT7902) + nekodrop-radio-mtk.exe (MT7922/MT7921/MT7920) + MediaTek firmware
#   awdl\     awdld.exe (winawdl's AWDL daemon, OWL) + wintun.dll
#   anything-share-airdrop.exe, anything-share-localsend.exe, anything-share-mta.exe, anything-share-quickshare.exe,
#   anything-share-huaweishare.exe, anything-share-xiaomi.exe  native Rust protocol workers
#   driver\   the register-proxy UMDF driver package (signed on the target PC)
#   anything-share.exe (client), anything-share-service-rs.exe (service), install/uninstall scripts
# -Offline skips the downloads (TAP-Windows) and uses what
# build\downloads already holds.
# -ClientBackend wpf is only for Phase 4 rollback. Never publish its output as Rust.
param([switch]$Offline, [switch]$BundleFirmware, [string]$TapVersion = '9.24.7-I601',
      [ValidateSet('rust','wpf')][string]$ClientBackend = 'rust', [switch]$CiRust)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\toolchain.ps1"
$repo = Split-Path $PSScriptRoot -Parent
$wpf = $ClientBackend -eq 'wpf'
# Only the workflow may supply binaries from its parallel prerequisite jobs.
if ($CiRust -and ($wpf -or $env:GITHUB_ACTIONS -ne 'true' -or !$env:GITHUB_RUN_ID)) {
  throw '-CiRust requires a GitHub Actions native build'
}
if ($CiRust -and ($Offline -or $BundleFirmware)) { throw '-CiRust does not carry the radio firmware' }
$stageName = if ($wpf) { 'stage-wpf' } else { 'stage' }
$stage = Join-Path "$repo\build" $stageName
if ($wpf -and -not (Test-Path -LiteralPath "$repo\app\client\AnythingShare.csproj" -PathType Leaf)) {
  throw 'This checkout does not contain the Phase 4 WPF rollback client.'
}
$downloads = "$repo\build\downloads"
$tools = Initialize-Toolchain
foreach ($dir in "$repo\build", $stage) {
  if (Test-Path -LiteralPath $dir) {
    $entry = Get-Item -Force -LiteralPath $dir
    if (!$entry.PSIsContainer -or ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        $entry.FullName -ne [IO.Path]::GetFullPath($dir)) { throw "Unsafe build directory: $dir" }
  }
}
if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
New-Item -ItemType Directory -Force $stage, $downloads | Out-Null

# The workflow builds these in a job of its own, next to the client, and puts them in place.
if (!$CiRust) { & "$PSScriptRoot\build-radios.ps1" }
foreach ($built in & "$PSScriptRoot\build-radios.ps1" -List) {
  if (!(Test-Path -LiteralPath "$repo\$built" -PathType Leaf)) { throw "Missing radio build output: $built" }
}

'radio'
New-Item -ItemType Directory -Force "$stage\radio\firmware" | Out-Null
Copy-Item "$repo\build\iwxradio\winawdl_radio.exe" "$stage\radio\nekodrop-radio.exe"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$repo\build\iwxradio\firmware\*" "$stage\radio\firmware\"
}

'radio (Realtek RTL8852BE/RTL8852CE)'
$rtlRadio = "$repo\build\rtlradio\winawdl_radio.exe"
if (-not (Test-Path $rtlRadio)) { throw "RTL radio binary missing: $rtlRadio" }
Copy-Item $rtlRadio "$stage\radio\nekodrop-radio-rtl.exe"

'radio (Realtek RTL8922AE)'
$rtw89Build = "$repo\build\rtw89radio"
Copy-Item "$rtw89Build\nekodrop-radio-rtw89.exe" "$stage\radio\"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$rtw89Build\firmware\rtw8922a_fw*.bin" "$stage\radio\firmware\"
}

'radio (Intel Wireless-AC 8265 / 9260 / 9560)'
$iwmBuild = "$repo\build\iwmradio"
Copy-Item "$iwmBuild\nekodrop-radio-iwm.exe" "$stage\radio\"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$iwmBuild\firmware\iwlwifi-*.ucode" "$stage\radio\firmware\"
  Copy-Item "$iwmBuild\firmware\LICENCE.iwlwifi_firmware" "$stage\radio\firmware\"
}

'radio (Qualcomm WCN7850)'
$qcaBuild = "$repo\build\qcaradio"
Copy-Item "$qcaBuild\nekodrop-radio-qca.exe" "$stage\radio\"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$qcaBuild\firmware\amss.bin", "$qcaBuild\firmware\m3.bin", "$qcaBuild\firmware\board-2.bin" "$stage\radio\firmware\"
}

'radio (AICSemi / UGREEN AIC8800DC USB)'
$aicBuild = "$repo\build\aicradio"
Copy-Item "$aicBuild\nekodrop-radio-aic.exe" "$stage\radio\"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$aicBuild\firmware\fmacfw_patch_8800dc_u02.bin", "$aicBuild\firmware\fmacfw_patch_tbl_8800dc_u02.bin",
          "$aicBuild\firmware\fmacfw_calib_8800dc_u02.bin" "$stage\radio\firmware\"
}

'radio (MediaTek MT7902)'
$mtBuild = "$repo\build\mtradio"
Copy-Item "$mtBuild\nekodrop-radio-mt.exe" "$stage\radio\"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$mtBuild\firmware\WIFI_RAM_CODE_MT7902_1.bin", "$mtBuild\firmware\WIFI_MT7902_patch_mcu_1_1_hdr.bin" "$stage\radio\firmware\"
}
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$mtBuild\firmware\WIFI_RAM_CODE_MT7925_1_1.bin", "$mtBuild\firmware\WIFI_MT7925_PATCH_MCU_1_1_hdr.bin" "$stage\radio\firmware\"
}
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$mtBuild\firmware\WIFI_RAM_CODE_MT6639_2_1.bin", "$mtBuild\firmware\WIFI_MT6639_PATCH_MCU_2_1_hdr.bin" "$stage\radio\firmware\"
}

'radio (MediaTek MT7922/MT7921/MT7920)'
$mtkBuild = "$repo\build\mtkradio"
Copy-Item "$mtkBuild\nekodrop-radio-mtk.exe" "$stage\radio\"
if ($Offline -or $wpf -or $BundleFirmware) {
  Copy-Item "$mtkBuild\firmware\WIFI_MT7922_patch_mcu_1_1_hdr.bin", "$mtkBuild\firmware\WIFI_RAM_CODE_MT7922_1.bin",
          "$mtkBuild\firmware\WIFI_MT7961_patch_mcu_1a_2_hdr.bin", "$mtkBuild\firmware\WIFI_RAM_CODE_MT7961_1a.bin",
          "$mtkBuild\firmware\WIFI_MT7961_patch_mcu_1_2_hdr.bin", "$mtkBuild\firmware\WIFI_RAM_CODE_MT7961_1.bin" "$stage\radio\firmware\"
}

'awdl'
New-Item -ItemType Directory -Force "$stage\awdl" | Out-Null
Copy-Item "$repo\third_party\winawdl\build\awdl\awdld.exe", "$repo\third_party\winawdl\deps\wintun\wintun.dll" "$stage\awdl\"

'driver'
& "$repo\driver\regproxy\build.ps1" | Out-Null
New-Item -ItemType Directory -Force "$stage\driver" | Out-Null
Copy-Item "$repo\driver\regproxy\build\winawdl_regproxy.inf", "$repo\driver\regproxy\build\winawdl_regproxy.dll" "$stage\driver\"
# WinUSB proxy for the USB Realtek cards (RTL8832CU): static INF, system winusb.sys.
Copy-Item "$repo\driver\winusb\anything_share_winusb.inf" "$stage\driver\"
$now = Get-Date
& $tools.StampInf -f "$stage\driver\winawdl_regproxy.inf" -d * -v "0.1.$(($now - [datetime]'2026-01-01').Days).$($now.Hour * 60 + $now.Minute)" | Out-Null
& $tools.StampInf -f "$stage\driver\anything_share_winusb.inf" -d * -v "0.1.$(($now - [datetime]'2026-01-01').Days).$($now.Hour * 60 + $now.Minute)" | Out-Null
& $tools.Inf2Cat "/driver:$stage\driver" /os:10_X64 /uselocaltime | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Inf2Cat failed ($LASTEXITCODE)" }

'Explorer context menu (Windows 11 first level)'
$shellBuild = "$repo\build\shellext"
New-Item -ItemType Directory -Force "$shellBuild\pkg\Assets" | Out-Null
& $tools.Cl /nologo /utf-8 /O2 /EHsc /W4 /WX /LD /MT "$repo\app\shellext\shell.cpp" "/Fo$shellBuild\\" "/Fe$shellBuild\anything-share-shell.dll" `
  /link /DEF:"$repo\app\shellext\shell.def" shell32.lib ole32.lib shlwapi.lib advapi32.lib user32.lib | Out-Null
if ($LASTEXITCODE -ne 0) { throw "context menu DLL build failed ($LASTEXITCODE)" }
Copy-Item "$shellBuild\anything-share-shell.dll" $stage
Copy-Item "$repo\installer\sparse\AppxManifest.xml" "$shellBuild\pkg\"
Copy-Item "$repo\app\assets\logo150.png" "$shellBuild\pkg\Assets\logo.png"
# Windows resolves the manifest's images against the external location (the install folder).
New-Item -ItemType Directory -Force "$stage\Assets" | Out-Null
Copy-Item "$repo\app\assets\logo150.png" "$stage\Assets\logo.png"
$makeAppx = Join-Path (Split-Path $tools.SignTool) 'makeappx.exe'
New-Item -ItemType Directory -Force "$stage\shell" | Out-Null
& $makeAppx pack /o /nv /d "$shellBuild\pkg" /p "$stage\shell\anything-share-shell.msix" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "makeappx failed ($LASTEXITCODE)" }
# install.ps1 signs the package on the target PC with the certificate it makes there.
# signtool loads its signing and APPX libraries as side-by-side assemblies from its own folder.
$sdkBin = Split-Path $tools.SignTool
foreach ($f in 'signtool.exe', 'signtool.exe.manifest', 'mssign32.dll', 'wintrust.dll', 'wintrust.dll.ini',
               'appxsip.dll', 'appxpackaging.dll', 'opcservices.dll',
               'Microsoft.Windows.Build.Signing.mssign32.dll.manifest', 'Microsoft.Windows.Build.Signing.wintrust.dll.manifest',
               'Microsoft.Windows.Build.Appx.AppxSip.dll.manifest', 'Microsoft.Windows.Build.Appx.AppxPackaging.dll.manifest',
               'Microsoft.Windows.Build.Appx.OpcServices.dll.manifest') {
  Copy-Item "$sdkBin\$f" "$stage\shell\"
}


'Rust service and protocol workers'
if (!$CiRust) { & "$PSScriptRoot\build-rust-client.ps1" }
$release = if ($CiRust) { "$repo\build\ci-client" } else { "$repo\rust\target\release" }
Copy-Item -LiteralPath "$release\anything-share-engine.exe" -Destination $stage -Force
Copy-Item -LiteralPath "$release\anything-share-gpui.exe" -Destination "$stage\anything-share.exe" -Force
& "$stage\anything-share-engine.exe" --selftest
if ($LASTEXITCODE) { throw 'anything-share-engine.exe self-test failed' }
& "$stage\anything-share-engine.exe" cli verify-manifests "$repo"
if ($LASTEXITCODE) { throw 'Manifest verification failed' }
foreach ($managed in 'coreclr.dll','hostfxr.dll','PresentationFramework.dll','NekoDrop.dll','NekoDrop.PluginHost.dll','anything-share.dll','anything-share-plugin-host.dll') {
  if (Test-Path -LiteralPath "$stage\$managed") { throw "Managed desktop artifact in staging: $managed" }
}
Copy-Item "$repo\installer\install.ps1", "$repo\installer\uninstall.ps1", "$repo\installer\setup-tap.ps1",
          "$repo\installer\appleid-plus-trust.ps1",
          "$repo\installer\restore.ps1", "$repo\installer\restore.cmd",
          "$repo\installer\report.ps1", "$repo\installer\report.cmd" $stage
# uninstall.ps1 and setup-tap.ps1 have no self-test: parse them (and the rest)
# under Windows PowerShell 5.1 so a syntax error fails the build (#22).
foreach ($script in 'install.ps1', 'uninstall.ps1', 'setup-tap.ps1', 'restore.ps1', 'report.ps1', 'appleid-plus-trust.ps1') {
  & powershell.exe -NoProfile -Command "`$e = `$null; [void][Management.Automation.Language.Parser]::ParseFile('$stage\$script', [ref]`$null, [ref]`$e); if (`$e) { `$e | ForEach-Object { `$_.ToString() }; exit 1 }"
  if ($LASTEXITCODE -ne 0) { throw "$script does not parse" }
}
# Offline installer/rollback/report/uninstall self-tests under Windows PowerShell 5.1
# (no card or admin rights needed).
foreach ($script in 'install.ps1', 'uninstall.ps1', 'restore.ps1', 'report.ps1') {
  & powershell.exe -NoProfile -File "$stage\$script" -SelfTest
  if ($LASTEXITCODE -ne 0) { throw "$script self-test failed ($LASTEXITCODE)" }
}

# Refuse packages contaminated by legacy bridge or service outputs.
$legacy = Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object {
  $_.Name -match '^(python(w|[0-9]+)?\.(exe|dll|zip)|(NekoDropService|AnythingShareService)\.(exe|dll))$|\.(py|pyc|pyd)$'
}
if ($legacy) { throw "Legacy runtime in payload: $($legacy.FullName -join ', ')" }
'downloads'
$tap = "$downloads\tap-windows-$TapVersion.exe"
if (-not $Offline -and -not (Test-Path $tap)) {
  Invoke-WebRequest "https://build.openvpn.net/downloads/releases/tap-windows-$TapVersion-Win10.exe" -OutFile $tap -UseBasicParsing
}
if (Test-Path $tap) {
  $sig = Get-AuthenticodeSignature $tap
  if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'OpenVPN') {
    throw "tap-windows installer is not validly signed by OpenVPN: $($sig.Status)"
  }
  Copy-Item $tap "$stage\tap-windows.exe"
}

'licenses'
$intel = if ($env:ANYTHING_SHARE_INTEL_FIRMWARE_ROOT) { $env:ANYTHING_SHARE_INTEL_FIRMWARE_ROOT } else { "$repo\third_party\ForbiddenItlwm" }
New-Item -ItemType Directory -Force "$stage\licenses" | Out-Null
Copy-Item "$intel\LICENSE" "$stage\licenses\ForbiddenItlwm-GPL-2.0.txt"
Copy-Item "$intel\iwlwifi-firmware-license" "$stage\licenses\iwlwifi-firmware.txt"
Copy-Item "$repo\third_party\winawdl\LICENSE" "$stage\licenses\winawdl-MIT.txt"
Copy-Item "$repo\third_party\winawdl\awdl\LICENSE" "$stage\licenses\awdld-GPL-3.0.txt"
Copy-Item "$repo\third_party\winawdl\airdrop\LICENSE" "$stage\licenses\airdrop-engine-MIT.txt"
Copy-Item "$repo\LICENSE" "$stage\licenses\anything-share-GPL-2.0.txt"
Copy-Item "$repo\rust\crates\anything-share-airdrop\LICENSE.owly" "$stage\licenses\owly-airdrop-MIT.txt"
if (-not $wpf) {
  # Keep the exception, its versioned inventory and the upstream license together.
  Copy-Item -LiteralPath "$repo\docs\GPUI.md", "$repo\docs\GPUI-dependencies.csv", "$repo\docs\GPUI-LICENSE-APACHE.txt" -Destination "$stage\licenses"
}
Copy-Item "$rtw89Build\firmware\LICENCE.rtlwifi_firmware.txt" "$stage\licenses\rtlwifi-firmware.txt"
if (Test-Path "$qcaBuild\firmware\LICENCE.qca_wcn7850.txt") {
  Copy-Item "$qcaBuild\firmware\LICENCE.qca_wcn7850.txt" "$stage\licenses\qca-wcn7850-firmware.txt"
}
Copy-Item "$repo\qcaradio\third_party\wcn7850\LICENSE" "$stage\licenses\wcn7850-core-ISC.txt"
Copy-Item "$mtBuild\firmware\LICENCE.mediatek" "$stage\licenses\mediatek-firmware.txt"
Copy-Item "$repo\mtkradio\third_party\connac3\LICENSE" "$stage\licenses\mt7925-connac3-BSD-3-Clause-Clear.txt"
Copy-Item "$repo\mtradio\LICENSE.mt76" "$stage\licenses\mt76-BSD-3-Clause.txt"
Copy-Item "$repo\third_party\winawdl\deps\wintun\LICENSE.txt" "$stage\licenses\wintun.txt"
$devourerLicense = @("$repo\third_party\winawdl\upstream\devourer\LICENSE", "$repo\third_party\winawdl\radio\LICENSE") |
  Where-Object { Test-Path $_ } | Select-Object -First 1
if ($devourerLicense) { Copy-Item $devourerLicense "$stage\licenses\devourer-GPL-2.0.txt" }

$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
          (Get-Command ISCC.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)) |
        Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if ($iscc) {
  $defines = @()
  if ($wpf) { $defines += '/DWpfRollback' }
  & $iscc @defines "$repo\installer\anything-share.iss" | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed ($LASTEXITCODE)" }
  $pattern = 'AnythingShare-*-setup.exe'
  Get-ChildItem "$repo\build\$pattern" | Select-Object Name, Length
} else {
  $iss = "$repo\installer\anything-share.iss"
  $definition = Select-String -LiteralPath $iss -Pattern '^\s*#define\s+AppVersion\s+"([^"]+)"' -CaseSensitive |
    Select-Object -First 1
  if (-not $definition) { throw "Could not parse #define AppVersion from $iss" }
  $appVersion = $definition.Matches[0].Groups[1].Value
  $zip = "$repo\build\AnythingShare-$appVersion-windows-x64.zip"
  Compress-Archive "$stage\*" $zip -Force
  "Inno Setup not found: made $zip instead (unzip, then run install.ps1 as administrator)."
}
