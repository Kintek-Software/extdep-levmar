<#
Initialize a PowerShell environment for MSYS2 UCRT64 (ucrt64) MinGW.

Usage:
  # Start a new interactive pwsh with the environment set
  .\cmake\init-ucrt64.ps1 -NoNewWindow:$false

  # Apply environment to the current session (dot-source the script):
  . .\cmake\init-ucrt64.ps1 -NoNewWindow:$true

This script mirrors the logic of the Python helper that set PATH and
PKG_CONFIG_PATH so tools like pkg-config and the MinGW toolchain are
reachable from PowerShell.
#>

param(
    [switch]$NoNewWindow = $false,
    [string]$MSYS2Root
)

function Get-Msys2Root {
    param([string]$override)
    if ($override) {
        return (Resolve-Path -Path $override).Path
    }
    if ($env:MSYS2_ROOT) { return $env:MSYS2_ROOT }
    if ($env:MSYS2_DIR) { return $env:MSYS2_DIR }
    return 'C:\msys64'
}

$msys2Root = Get-Msys2Root -override $MSYS2Root
$ucrtBin = Join-Path $msys2Root 'ucrt64\bin'
$usrBin = Join-Path $msys2Root 'usr\bin'

# Virtualenv Scripts folder if present
$venvScripts = Join-Path $PSScriptRoot '..\venv' -Resolve | ForEach-Object { $_ } 2>$null
if (-not $venvScripts) { $venvScripts = Join-Path $msys2Root 'venv\Scripts' }

# Build PATH entries - prefer an existing virtualenv Scripts if present
$pathEntries = @()
if (Test-Path -Path $venvScripts) { $pathEntries += $venvScripts }
$pathEntries += $ucrtBin
$pathEntries += $usrBin
$pathEntries += (Join-Path $env:SystemRoot 'System32')
$pathEntries += $env:SystemRoot

$newPath = ($pathEntries -join ';')

# PKG_CONFIG_PATH points to MSYS2 ucrt64 pkgconfig dir
$pkgConfigPath = Join-Path $msys2Root 'ucrt64\lib\pkgconfig'

if (-not (Test-Path -Path $ucrtBin)) {
    Write-Warning "UCRT64 toolchain not found at $ucrtBin. Ensure MSYS2 UCRT64 is installed."
}

if ($NoNewWindow) {
    # Apply to current session
    $env:PATH = $newPath
    $env:PKG_CONFIG_PATH = $pkgConfigPath
    Write-Host "Applied UCRT64 environment to the current session:`n PATH=$env:PATH`n PKG_CONFIG_PATH=$env:PKG_CONFIG_PATH"
} else {
    # Launch a new pwsh process with the modified environment
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $PSHome + '\pwsh.exe'
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $false
    $psi.RedirectStandardError = $false
    $psi.EnvironmentVariables['PATH'] = $newPath
    $psi.EnvironmentVariables['PKG_CONFIG_PATH'] = $pkgConfigPath
    $psi.Arguments = '-NoExit -Command "Write-Host ''Entered MSYS2 UCRT64 environment (PATH and PKG_CONFIG_PATH set).''"'

    Write-Host "Starting new PowerShell with MSYS2 UCRT64 environment..."
    [System.Diagnostics.Process]::Start($psi) | Out-Null
}
