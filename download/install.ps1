<#
  TokenQuota installer: copies TokenQuota.exe to %LOCALAPPDATA%\TokenQuota,
  stops the installed TokenQuota.exe first, creates shortcuts, turns on
  "start with Windows" in the HKCU Run key, and registers TokenQuota in
  Windows Apps & features.
  Usage:  powershell -ExecutionPolicy Bypass -File .\install.ps1            (install / update)
          powershell -ExecutionPolicy Bypass -File .\install.ps1 -Uninstall
          powershell -ExecutionPolicy Bypass -File .\install.ps1 -Silent
          powershell -ExecutionPolicy Bypass -File .\install.ps1 -Test
          powershell -ExecutionPolicy Bypass -File .\install.ps1 -Autostart on|off|status
  The exe is looked for next to this script, then in .\dist, then target\release.
  -Silent suppresses progress output for unattended runs. -Test checks the exe
  and user folders without changing installed files, shortcuts, autostart, or
  registry entries. -Autostart writes, removes or reports the HKCU Run value
  directly and does not install or change any files. Only the TokenQuota.exe in
  the target install folder is stopped; portable copies and copies in other
  folders stay open.
  Uninstall is also available from Settings > Apps > Installed apps.
#>
param(
  [switch]$Uninstall,
  [switch]$Silent,
  [switch]$Test,
  [ValidateSet('on', 'off', 'status')][string]$Autostart = '',
  [string]$ExePath = ''
)

$ErrorActionPreference = 'Stop'
$installDir   = Join-Path $env:LOCALAPPDATA 'TokenQuota'
$exeDest      = Join-Path $installDir 'TokenQuota.exe'
$scriptDest   = Join-Path $installDir 'install.ps1'
$uninstallKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\TokenQuota'
$startMenuDir = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs'
$desktopDir   = ([Environment]::GetFolderPath('Desktop'))
$startMenu    = Join-Path $startMenuDir 'TokenQuota.lnk'
$desktop      = Join-Path $desktopDir 'TokenQuota.lnk'
$runKey       = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
$urlAbout     = 'https://tokenquota-va28jw.freebuff.site'

function Write-Info([string]$Message) {
  # Silent installs stay quiet, but test mode still prints its result so a
  # captured setup log shows what was checked.
  if (-not $Silent -or $Test) { Write-Host $Message }
}

function Find-SourceExe {
  return @(
    (Join-Path $PSScriptRoot 'TokenQuota.exe'),
    (Join-Path $PSScriptRoot 'dist\TokenQuota.exe'),
    (Join-Path $PSScriptRoot 'target\release\TokenQuota.exe')
  ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}

function Assert-UserFolder([string]$Label, [string]$Path) {
  if ([string]::IsNullOrWhiteSpace($Path) -or -not (Test-Path -LiteralPath $Path -PathType Container)) {
    throw "$Label folder is missing: $Path"
  }
  $probe = Join-Path $Path ('tq-setup-path-check-' + [guid]::NewGuid().ToString('N') + '.tmp')
  try {
    Set-Content -LiteralPath $probe -Value 'TokenQuota setup path test' -ErrorAction Stop
  } catch {
    throw "$Label folder is not writable: $Path ($($_.Exception.Message))"
  } finally {
    Remove-Item -LiteralPath $probe -Force -ErrorAction SilentlyContinue
  }
  Write-Info "$Label folder is ready: $Path"
}

function New-Shortcut($Path, $Target, $Arguments = '') {
  $shell = New-Object -ComObject WScript.Shell
  $lnk = $shell.CreateShortcut($Path)
  $lnk.TargetPath = $Target
  $lnk.Arguments = $Arguments
  $lnk.WorkingDirectory = $installDir
  $lnk.Description = 'TokenQuota - LLM token usage tray app'
  $lnk.Save()
}

function Get-AutostartValue {
  try {
    if (-not (Test-Path -LiteralPath $runKey)) { return $null }
    return (Get-ItemProperty -Path $runKey -Name 'TokenQuota' -ErrorAction Stop).TokenQuota
  } catch { return $null }
}

function Get-AutostartExe([string]$RequestedPath) {
  if (-not [string]::IsNullOrWhiteSpace($RequestedPath)) {
    if (-not (Test-Path -LiteralPath $RequestedPath -PathType Leaf)) {
      throw "TokenQuota.exe was not found: $RequestedPath"
    }
    return [IO.Path]::GetFullPath($RequestedPath)
  }
  if (Test-Path -LiteralPath $exeDest -PathType Leaf) {
    return [IO.Path]::GetFullPath($exeDest)
  }
  $src = Find-SourceExe
  if ($src) { return [IO.Path]::GetFullPath($src) }
  throw 'TokenQuota.exe was not found. Run install.ps1 to install TokenQuota first.'
}

function Enable-Autostart([string]$RequestedPath = '') {
  # This is the only place that writes the HKCU Run value.
  $target = Get-AutostartExe $RequestedPath
  if (-not (Test-Path -LiteralPath $runKey)) { New-Item -Path $runKey -Force | Out-Null }
  New-ItemProperty -Path $runKey -Name 'TokenQuota' -Value ('"' + $target + '"') -PropertyType String -Force | Out-Null
}

function Disable-Autostart {
  if (Test-Path -LiteralPath $runKey) {
    Remove-ItemProperty -Path $runKey -Name 'TokenQuota' -ErrorAction SilentlyContinue
  }
}

function Get-InstalledProcesses {
  # Return only processes that run from the target install folder's
  # TokenQuota.exe. Portable copies, other users' apps, and copies in other
  # folders must not be stopped or waited on.
  $target = $exeDest
  try { $target = [IO.Path]::GetFullPath($exeDest) } catch { }
  $target = $target.TrimEnd('\')
  $found = @()
  foreach ($p in @(Get-Process -Name 'TokenQuota' -ErrorAction SilentlyContinue)) {
    $procPath = ''
    try { $procPath = $p.Path } catch { $procPath = '' }
    if ([string]::IsNullOrWhiteSpace($procPath)) { continue }
    try {
      if ([IO.Path]::GetFullPath($procPath).TrimEnd('\') -ieq $target) { $found += $p }
    } catch { }
  }
  return $found
}

function Stop-TokenQuota {
  # Stop the running TokenQuota that belongs to the target install folder so
  # its exe and the install folder can be replaced or removed safely.
  $procs = @(Get-InstalledProcesses)
  if ($procs.Count -eq 0) { return }
  Write-Info 'Closing the running TokenQuota app...'
  foreach ($p in $procs) {
    try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch { }
  }
  for ($i = 0; $i -lt 50; $i++) {
    if (@(Get-InstalledProcesses).Count -eq 0) { return }
    Start-Sleep -Milliseconds 100
  }
  if (@(Get-InstalledProcesses).Count -gt 0) {
    throw 'TokenQuota is still open. Right-click its taskbar icon, choose Quit TokenQuota, then run the installer again.'
  }
}

function Copy-WithRetry($Source, $Dest) {
  for ($i = 0; $i -lt 5; $i++) {
    try {
      Copy-Item -LiteralPath $Source -Destination $Dest -Force
      return
    } catch {
      if ($i -eq 4) { throw }
      Start-Sleep -Milliseconds 300
    }
  }
}

function Install-Exe($Source, $Dest) {
  # Stage next to the installed exe and move it into place, so an interrupted
  # copy cannot leave a half-written TokenQuota.exe behind.
  $staged = $Dest + '.new'
  if (Test-Path -LiteralPath $staged) { Remove-Item -LiteralPath $staged -Force -ErrorAction SilentlyContinue }
  Copy-WithRetry $Source $staged
  for ($i = 0; $i -lt 5; $i++) {
    try {
      Move-Item -LiteralPath $staged -Destination $Dest -Force
      return
    } catch {
      if ($i -eq 4) {
        Remove-Item -LiteralPath $staged -Force -ErrorAction SilentlyContinue
        throw
      }
      Start-Sleep -Milliseconds 300
    }
  }
}

function Get-ExeVersion([string]$ExePath) {
  # TokenQuota.exe is a GUI-subsystem app, so read --version through
  # Start-Process with redirected output (PowerShell does not wait for it
  # when it is captured directly).
  if (-not $ExePath -or -not (Test-Path -LiteralPath $ExePath)) { return '' }
  $tempDir = $env:TEMP
  if ([string]::IsNullOrWhiteSpace($tempDir) -or -not (Test-Path -LiteralPath $tempDir -PathType Container)) {
    $tempDir = [IO.Path]::GetTempPath()
  }
  $out = Join-Path $tempDir ('tq-version-' + [guid]::NewGuid().ToString('N') + '.txt')
  $err = $out + '.err'
  try {
    Start-Process -FilePath $ExePath -ArgumentList '--version' -RedirectStandardOutput $out -RedirectStandardError $err -NoNewWindow -Wait -PassThru | Out-Null
    if (Test-Path -LiteralPath $out) {
      foreach ($line in (Get-Content -LiteralPath $out -ErrorAction SilentlyContinue)) {
        if ("$line" -match 'TokenQuota\s+(\S+)') { return $Matches[1] }
      }
    }
  } catch { }
  finally {
    Remove-Item -LiteralPath $out -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $err -Force -ErrorAction SilentlyContinue
  }
  return ''
}

function Get-AppVersion {
  $version = Get-ExeVersion $exeDest
  if ($version) { return $version }
  return '1.10.0'
}

function Register-UninstallEntry {
  $version = Get-AppVersion
  $sizeKb = 0
  try { $sizeKb = [int][Math]::Ceiling((Get-Item -LiteralPath $exeDest).Length / 1KB) } catch { }
  $psExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
  $uninstallCommand = $psExe + ' -NoProfile -ExecutionPolicy Bypass -File "' + $scriptDest + '" -Uninstall'
  New-Item -Path $uninstallKey -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'DisplayName' -Value 'TokenQuota' -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'DisplayVersion' -Value $version -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'Publisher' -Value 'TokenQuota' -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'InstallLocation' -Value $installDir -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'DisplayIcon' -Value $exeDest -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'UninstallString' -Value $uninstallCommand -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'InstallDate' -Value (Get-Date -Format 'yyyyMMdd') -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'URLInfoAbout' -Value $urlAbout -PropertyType String -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'EstimatedSize' -Value $sizeKb -PropertyType DWord -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'NoModify' -Value 1 -PropertyType DWord -Force | Out-Null
  New-ItemProperty -Path $uninstallKey -Name 'NoRepair' -Value 1 -PropertyType DWord -Force | Out-Null
}

if ($Autostart) {
  if ($Uninstall -or $Silent -or $Test) {
    throw 'Use -Autostart without -Uninstall, -Silent or -Test.'
  }
  switch ($Autostart.ToLowerInvariant()) {
    'on' {
      Enable-Autostart $ExePath
      Write-Output 'Autostart enabled'
    }
    'off' {
      Disable-Autostart
      Write-Output 'Autostart disabled'
    }
    default {
      $state = if (Get-AutostartValue) { 'enabled' } else { 'disabled' }
      Write-Output "Autostart: $state"
    }
  }
  exit 0
}

if ($Test) {
  if ($Uninstall) {
    $exePresent = Test-Path -LiteralPath $exeDest
    $scriptPresent = Test-Path -LiteralPath $scriptDest
    $installedVersion = ''
    if ($exePresent) {
      $installedVersion = Get-ExeVersion $exeDest
      if (-not $installedVersion) { throw "Installed TokenQuota.exe --version failed: $exeDest" }
      if (-not $scriptPresent) { throw "Installed uninstaller script is missing: $scriptDest" }
    }
    $installed = $exePresent -or $scriptPresent
    $versionText = if ($installedVersion) { "; version=$installedVersion" } else { '' }
    Write-Info "Test mode (uninstall): install dir=$installDir; installed=$installed; exe=$exePresent; script=$scriptPresent$versionText; no changes were made."
    return
  }
  Assert-UserFolder 'LOCALAPPDATA' $env:LOCALAPPDATA
  Assert-UserFolder 'APPDATA' $env:APPDATA
  Assert-UserFolder 'TEMP' $env:TEMP
  $src = Find-SourceExe
  if (-not $src) { throw "The TokenQuota.exe file is missing next to this installer. Extract all files from TokenQuota-Setup.zip, or download TokenQuota-Setup.exe again." }
  $testVersion = Get-ExeVersion $src
  if (-not $testVersion) { throw "TokenQuota.exe --version failed for $src." }
  Write-Info "Test mode (install): source=$src; version=$testVersion; install dir=$installDir; no changes were made."
  return
}

if ($Uninstall) {
  Stop-TokenQuota
  # Remove the autostart value directly, even if the exe is gone.
  try { Disable-Autostart } catch { }
  Remove-Item -LiteralPath $startMenu -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $desktop -Force -ErrorAction SilentlyContinue
  if (Test-Path -LiteralPath $uninstallKey) {
    Remove-Item -LiteralPath $uninstallKey -Recurse -Force -ErrorAction SilentlyContinue
  }
  if (Test-Path -LiteralPath $installDir) {
    Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $installDir) {
      Start-Sleep -Milliseconds 300
      Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path -LiteralPath $installDir) {
      # The running uninstall script itself can stay locked briefly; remove the
      # rest from a detached helper after this PowerShell process exits.
      $cmd = 'ping -n 3 127.0.0.1 >nul & rmdir /s /q "' + $installDir + '"'
      Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', $cmd -WindowStyle Hidden -ErrorAction SilentlyContinue | Out-Null
    }
  }
  Write-Info 'TokenQuota uninstalled (config/data kept in %APPDATA%\TokenQuota).'
  return
}

$src = Find-SourceExe
if (-not $src) { throw "TokenQuota.exe not found next to this script. Extract the full TokenQuota-Setup.zip, or build it first with: cargo build --release" }

# Stop the installed copy first so its exe is not locked when we replace it.
Stop-TokenQuota

New-Item -ItemType Directory -Force $installDir | Out-Null
$sameExe = $false
try { $sameExe = ([IO.Path]::GetFullPath($src) -eq [IO.Path]::GetFullPath($exeDest)) } catch { }
if (-not $sameExe) {
  Install-Exe $src $exeDest
  Write-Info "Installed: $exeDest"
} else {
  Write-Info "Already installed: $exeDest"
}

# Keep a copy of this uninstaller in the install folder so the Apps & features
# uninstall entry works after the download/extract folder is gone.
$srcScript = $PSCommandPath
if ($srcScript -and (Test-Path -LiteralPath $srcScript)) {
  $sameScript = $false
  try { $sameScript = ([IO.Path]::GetFullPath($srcScript) -eq [IO.Path]::GetFullPath($scriptDest)) } catch { }
  if (-not $sameScript) { Copy-WithRetry $srcScript $scriptDest }
}

# Create default config on first run (does not overwrite existing settings)
& $exeDest --init | Out-Null
if ($LASTEXITCODE -ne 0) { throw "TokenQuota.exe --init failed with exit code $LASTEXITCODE." }

# Autostart + shortcuts. The installer writes the Run value directly.
try {
  Enable-Autostart
  if (-not $Silent) { Write-Host 'Autostart enabled' }
} catch {
  if (-not $Silent) {
    Write-Warning "Autostart could not be enabled: $($_.Exception.Message). Turn on Start with Windows in TokenQuota Settings or the tray menu."
  }
}
New-Item -ItemType Directory -Force $startMenuDir | Out-Null
New-Item -ItemType Directory -Force $desktopDir | Out-Null
New-Shortcut $startMenu $exeDest
New-Shortcut $desktop $exeDest
Register-UninstallEntry

Write-Info ''
Write-Info 'Done. Launch TokenQuota from the tray (hidden icons ^) or the Desktop shortcut.'
Write-Info 'Uninstall from Settings > Apps > Installed apps (TokenQuota), or run install.ps1 -Uninstall.'
Write-Info 'Dashboard: http://127.0.0.1:7432/   Proxy: http://127.0.0.1:8787/v1 (enable in tray menu)'
