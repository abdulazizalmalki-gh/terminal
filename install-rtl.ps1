<#
.SYNOPSIS
    Install or update Windows Terminal RTL (portable, no admin).
.DESCRIPTION
    Downloads the latest GitHub Release, verifies SHA256, extracts to
    %LOCALAPPDATA%\Programs\WindowsTerminal-RTL and adds Start menu +
    desktop shortcuts. Re-running updates in place. Store terminal and
    settings.json are never touched (portable build reads the same file).
.PARAMETER InstallDir
    Default %LOCALAPPDATA%\Programs\WindowsTerminal-RTL
.PARAMETER NoDesktopShortcut
.PARAMETER Force
    Re-download even if same/latest already installed.
.EXAMPLE
    irm https://raw.githubusercontent.com/abdulazizalmalki-gh/terminal/main/install-rtl.ps1 | iex
#>
[CmdletBinding()]
param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "Programs\WindowsTerminal-RTL"),
    [switch]$NoDesktopShortcut,
    [switch]$Force
)
$ErrorActionPreference = 'Stop'
$Owner = 'abdulazizalmalki-gh'; $Repo = 'terminal'; $AppName = 'Windows Terminal RTL'
function Step($m){ Write-Host "  $m" }

$arch = if ([Environment]::Is64BitOperatingSystem) { 'x64' } else { throw "64-bit Windows required" }
Step "architecture: $arch"

$rel = Invoke-RestMethod "https://api.github.com/repos/$Owner/$Repo/releases/latest" -Headers @{ 'User-Agent' = 'wt-rtl-installer' }
$tag = $rel.tag_name
$zipAsset = $rel.assets | Where-Object { $_.name -like "WindowsTerminal-RTL-*-$arch.zip" } | Select-Object -First 1
if (-not $zipAsset) { throw "No portable $arch zip asset on release $tag" }
Step "latest: $tag  asset: $($zipAsset.name)"

$stampFile = Join-Path $InstallDir ".wt-rtl-version.txt"
$installed = if (Test-Path $stampFile) { (Get-Content $stampFile -Raw).Trim() } else { $null }
if ($installed -eq $tag -and -not $Force) {
    Step "already at $tag (use -Force to reinstall)"; return
}

$tmp = Join-Path $env:TEMP "wt-rtl-$tag"
New-Item -ItemType Directory -Force $tmp | Out-Null
$zipPath = Join-Path $tmp $zipAsset.name
Step "downloading $($zipAsset.name) ..."
Invoke-WebRequest $zipAsset.browser_download_url -OutFile $zipPath

# Verify SHA256SUMS.txt if present
try {
    $sums = Invoke-RestMethod "https://api.github.com/repos/$Owner/$Repo/releases/latest/assets" -Headers @{ 'User-Agent'='wt-rtl-installer' }
    $sumsAsset = $rel.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' } | Select-Object -First 1
    if ($sumsAsset) {
        $sumTxt = Join-Path $tmp "SHA256SUMS.txt"
        Invoke-WebRequest $sumsAsset.browser_download_url -OutFile $sumTxt
        $expected = ((Get-Content $sumTxt) | Where-Object { $_ -like "*$($zipAsset.name)*" }) -replace '\s.*$',''
        $actual = (Get-FileHash $zipPath -Algorithm SHA256).Hash.ToLower()
        if ($expected -and $actual -ne $expected.ToLower()) { throw "SHA256 mismatch! expected $expected got $actual" }
        Step "SHA256 verified"
    }
} catch { if ($_.Exception.Message -like "SHA256 mismatch*") { throw } ; Step "checksum file unavailable, continuing" }

Step "extracting to $InstallDir ..."
if (Test-Path $InstallDir) { Remove-Item $InstallDir -Recurse -Force }
New-Item -ItemType Directory -Force $InstallDir | Out-Null
Expand-Archive $zipPath -DestinationPath $InstallDir -Force
# Portable zip may nest a folder; flatten single-child dir containing the exe
$exe = Get-ChildItem $InstallDir -Recurse -Filter WindowsTerminal.exe | Select-Object -First 1
if (-not $exe) { throw "WindowsTerminal.exe not found after extract" }
if ($exe.Directory.FullName -ne $InstallDir) {
    Get-ChildItem $exe.Directory.FullName | Move-Item -Destination $InstallDir -Force
}
$exePath = Join-Path $InstallDir "WindowsTerminal.exe"
Set-Content $stampFile $tag -Encoding ascii

$shell = New-Object -ComObject WScript.Shell
$startDir = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
foreach ($loc in @($startDir)) {
    $lnk = $shell.CreateShortcut((Join-Path $loc "$AppName.lnk"))
    $lnk.TargetPath = $exePath; $lnk.WorkingDirectory = $InstallDir; $lnk.Save()
}
if (-not $NoDesktopShortcut) {
    $lnk = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) "$AppName.lnk"))
    $lnk.TargetPath = $exePath; $lnk.WorkingDirectory = $InstallDir; $lnk.Save()
}
Step "done: $AppName $tag -> $exePath"
Step "Your existing settings.json is picked up automatically. Store terminal untouched."
