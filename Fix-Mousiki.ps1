<#
 Fix-Mousiki.ps1  -  one-time Windows setup for Mousiki
 Run:  right-click > Run with PowerShell
   or: powershell -ExecutionPolicy Bypass -File Fix-Mousiki.ps1 [-Diagnose]

 Does:
   - downloads ffmpeg.exe + ffprobe.exe into .\bin (no PATH problems)
   - updates the bundled yt-dlp.exe
   - writes %APPDATA%\yt-dlp\config (what setup.sh does on Linux)
   - adds your Music folder to Mousiki's config if a config already exists
   - -Diagnose: only writes mousiki-diagnose.txt (send it to get help)
#>
param([switch]$Diagnose)
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$dir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$bin  = Join-Path $dir 'bin'
$ytd  = Join-Path $dir 'yt-dlp.exe'
$cfg  = Join-Path $env:USERPROFILE '.config\mousiki\config.txt'
$log  = Join-Path $dir 'mousiki-diagnose.txt'

function Find-Tool($name) {
    foreach ($p in @((Join-Path $bin "$name.exe"), (Join-Path $dir "$name.exe"))) { if (Test-Path $p) { return $p } }
    $c = Get-Command $name -ErrorAction SilentlyContinue
    if ($c) { return $c.Source }
    return $null
}

function Write-Report {
    $r = @()
    $r += "Mousiki diagnose  $(Get-Date)"
    $r += "Windows: $([Environment]::OSVersion.VersionString)  64bit=$([Environment]::Is64BitOperatingSystem)"
    $r += "Install dir: $dir"
    $r += "mousiki.exe: $(Test-Path (Join-Path $dir 'mousiki.exe'))"
    $r += "Windows Terminal (wt.exe): $([bool](Get-Command wt.exe -ErrorAction SilentlyContinue))"
    foreach ($t in 'ffmpeg','ffprobe','deno') { $r += "${t}: $(Find-Tool $t)" }
    if (Test-Path $ytd) { $r += "yt-dlp: $(& $ytd --version 2>&1)" } else { $r += 'yt-dlp: MISSING' }
    $yc = Join-Path $env:APPDATA 'yt-dlp\config'
    $r += "yt-dlp config ($yc): $(if (Test-Path $yc) { (Get-Content $yc -Raw).Trim() } else { 'MISSING' })"
    $r += "mousiki config ($cfg): $(Test-Path $cfg)"
    if (Test-Path $cfg) { $r += (Select-String -Path $cfg -Pattern '^LocalMusicPath' | ForEach-Object { '  ' + $_.Line }) }
    $logf = Join-Path $env:USERPROFILE '.cache\mousiki\logs\console.log'
    if (Test-Path $logf) { $r += '--- last 40 lines of console.log ---'; $r += (Get-Content $logf -Tail 40) }
    $r | Out-File -Encoding utf8 $log
    Write-Host "Wrote $log"
}

if ($Diagnose) { Write-Report; return }

New-Item -ItemType Directory -Force $bin | Out-Null

# 1. ffmpeg / ffprobe -> .\bin
if (-not (Find-Tool 'ffmpeg') -or -not (Find-Tool 'ffprobe')) {
    $zip = Join-Path $env:TEMP 'mousiki-ffmpeg.zip'
    $urls = @('https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip',
              'https://github.com/BtbN/FFmpeg-Builds/releases/latest/download/ffmpeg-master-latest-win64-gpl.zip')
    foreach ($u in $urls) {
        try {
            Write-Host "Downloading ffmpeg from $u ..."
            Invoke-WebRequest $u -OutFile $zip -UseBasicParsing
            $tmp = Join-Path $env:TEMP 'mousiki-ffmpeg'
            Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
            Expand-Archive $zip $tmp -Force
            Get-ChildItem $tmp -Recurse -Include ffmpeg.exe,ffprobe.exe | Copy-Item -Destination $bin -Force
            break
        } catch { Write-Host "  failed: $($_.Exception.Message)" }
    }
}
Write-Host "ffmpeg : $(Find-Tool 'ffmpeg')"

# 2. update bundled yt-dlp
if (Test-Path $ytd) { Write-Host 'Updating yt-dlp ...'; & $ytd -U 2>&1 | Write-Host }

# 3. yt-dlp config (mirrors setup.sh); deno unlocks the real audio streams
if (-not (Find-Tool 'deno') -and (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'Installing Deno (optional, better YouTube audio) ...'
    winget install --id DenoLand.Deno -e --silent --accept-source-agreements --accept-package-agreements 2>&1 | Out-Null
}
$ydir = Join-Path $env:APPDATA 'yt-dlp'
New-Item -ItemType Directory -Force $ydir | Out-Null
$yc = Join-Path $ydir 'config'
$hasDeno = [bool](Find-Tool 'deno') -or (Test-Path (Join-Path $env:USERPROFILE '.deno\bin\deno.exe')) -or (Test-Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\deno.exe'))
$line = if ($hasDeno) { '--extractor-args "youtube:player_client=default,web"' }
        else          { '--extractor-args "youtube:player_client=android;player_skip=webpage,configs,js"' }
if (-not (Test-Path $yc) -or -not (Select-String -Path $yc -Pattern 'player_client' -Quiet)) {
    Add-Content -Path $yc -Value $line -Encoding ascii
    Write-Host "Wrote yt-dlp config: $line"
}

# 4. music folder (only edits an existing config; mousiki creates defaults itself)
if (Test-Path $cfg) {
    $music = Join-Path $env:USERPROFILE 'Music'
    if (-not (Select-String -Path $cfg -Pattern ([regex]::Escape($music)) -Quiet)) {
        Add-Content -Path $cfg -Value "LocalMusicPath=$music" -Encoding utf8
        Write-Host "Added LocalMusicPath=$music"
    }
} else {
    Write-Host 'Run Mousiki once so it creates its config, then run this script again to add your Music folder.'
}

Write-Report
Write-Host "`nDone. Start Mousiki with Mousiki.bat (or the Start menu shortcut)."
