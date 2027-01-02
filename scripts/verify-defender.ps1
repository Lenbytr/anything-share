# Read-only verification for Windows GitHub Actions runners.
# Never change Defender settings: fail the job if normal protection cannot be verified.
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$status = Get-MpComputerStatus -ErrorAction Stop
Write-Output ("Defender status: AMServiceEnabled={0}; AntivirusEnabled={1}; RealTimeProtectionEnabled={2}" -f
    $status.AMServiceEnabled, $status.AntivirusEnabled, $status.RealTimeProtectionEnabled)
$active = $status.AMServiceEnabled -eq $true -and
    $status.AntivirusEnabled -eq $true -and
    $status.RealTimeProtectionEnabled -eq $true

$preferences = Get-MpPreference -ErrorAction Stop
Write-Output ("Defender preference: DisableRealtimeMonitoring={0}" -f $preferences.DisableRealtimeMonitoring)

# Check the build roots used by the workflows, including nested paths and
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
# An explicit Cargo home or target override can move an actual build root.
foreach ($optionalRoot in @($env:CARGO_HOME, $env:CARGO_TARGET_DIR, $env:TEMP)) {
    if ([string]::IsNullOrWhiteSpace($optionalRoot)) { continue }
    if (-not [IO.Path]::IsPathRooted($optionalRoot)) {
        $optionalRoot = Join-Path $env:GITHUB_WORKSPACE $optionalRoot
    }
    $roots += $optionalRoot
}
$roots = @($roots | ForEach-Object { Normalize-BuildPath $_ } | Select-Object -Unique)

$overlaps = $false
foreach ($raw in @($preferences.ExclusionPath)) {
    if ([string]::IsNullOrWhiteSpace($raw)) { continue }
    $excluded = Normalize-BuildPath $raw
    $wildcard = $excluded.IndexOfAny([char[]]'*?')
    if ($wildcard -ge 0) {
        # A wildcard in a path segment may overlap a build root or a child;
        # compare the literal prefix conservatively without treating a disjoint
        # prefix as an exclusion of the workspace.
        $prefix = $excluded.Substring(0, $wildcard)
        foreach ($root in $roots) {
            if ($root.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase) -or
                $prefix.StartsWith("$root\", [StringComparison]::OrdinalIgnoreCase) -or
                $prefix.Equals($root, [StringComparison]::OrdinalIgnoreCase)) {
                $overlaps = $true
            }
        }
        continue
    }
    foreach ($root in $roots) {
        if ($root.Equals($excluded, [StringComparison]::OrdinalIgnoreCase) -or
            $root.StartsWith("$excluded\", [StringComparison]::OrdinalIgnoreCase) -or
            $excluded.StartsWith("$root\", [StringComparison]::OrdinalIgnoreCase)) {
            $overlaps = $true
        }
    }
}
Write-Output ("Defender path exclusion overlaps a CI build root: {0}" -f $overlaps)

if (-not $active -or $preferences.DisableRealtimeMonitoring -eq $true) {
    throw 'Microsoft Defender service, antivirus, and real-time protection must be active for this build.'
}
if ($overlaps) {
    throw 'A Microsoft Defender path exclusion overlaps a required CI build root.'
}
Write-Output 'Verified Microsoft Defender service, antivirus and real-time protection are active, and no configured path exclusion overlaps the CI build roots.'
