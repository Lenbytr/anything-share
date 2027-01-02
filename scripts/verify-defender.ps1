# Read-only verification for Windows GitHub Actions runners.
# Never change Defender settings: fail the job if normal protection cannot be verified.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$status = Get-MpComputerStatus -ErrorAction Stop
if ($status.AMServiceEnabled -ne $true -or
    $status.AntivirusEnabled -ne $true -or
    $status.RealTimeProtectionEnabled -ne $true) {
    throw 'Microsoft Defender service, antivirus, and real-time protection must be active for this build.'
}

$preferences = Get-MpPreference -ErrorAction Stop
if ($preferences.DisableRealtimeMonitoring -eq $true) {
    throw 'Microsoft Defender real-time monitoring must not be disabled.'
}

# Check the exact build roots used by the workflows, including nested paths and
# ancestor exclusions. Leave unrelated runner policies untouched.
function Normalize-BuildPath([string] $Path) {
    return [Environment]::ExpandEnvironmentVariables($Path.Trim()).Replace('/', '\').TrimEnd('\')
}

$roots = @($env:GITHUB_WORKSPACE, (Join-Path $env:USERPROFILE '.cargo'), $env:RUNNER_TEMP)
foreach ($root in $roots) {
    if ([string]::IsNullOrWhiteSpace($root)) {
        throw 'A required Windows CI build root is missing.'
    }
}
$roots = @($roots | ForEach-Object { Normalize-BuildPath $_ })

foreach ($raw in @($preferences.ExclusionPath)) {
    if ([string]::IsNullOrWhiteSpace($raw)) { continue }
    $excluded = Normalize-BuildPath $raw
    # When an exclusion contains wildcard characters, conservatively compare
    # its literal prefix to the build roots rather than allowing an ambiguous overlap.
    $wildcard = $excluded.IndexOfAny([char[]]'*?')
    if ($wildcard -ge 0) {
        $excluded = $excluded.Substring(0, $wildcard).TrimEnd('\')
    }
    if ([string]::IsNullOrWhiteSpace($excluded)) {
        throw 'A broad Microsoft Defender path exclusion prevents verification of the build roots.'
    }
    foreach ($root in $roots) {
        if ($root.Equals($excluded, [StringComparison]::OrdinalIgnoreCase) -or
            $root.StartsWith("$excluded\", [StringComparison]::OrdinalIgnoreCase) -or
            $excluded.StartsWith("$root\", [StringComparison]::OrdinalIgnoreCase)) {
            throw 'A Microsoft Defender path exclusion overlaps a required CI build root.'
        }
    }
}
Write-Output 'Verified Microsoft Defender service, antivirus and real-time protection are active, and no configured path exclusion overlaps the CI build roots.'
