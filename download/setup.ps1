<#
  TokenQuota 1.10.0 web installer for Windows.
  Run it from PowerShell:
      irm https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main/download/setup.ps1 | iex
  It downloads TokenQuota.exe and install.ps1, checks the exe's SHA-256, then
  runs install.ps1. That copies the app to %LOCALAPPDATA%\TokenQuota, creates
  Desktop and Start menu shortcuts and turns on "start with Windows".
  Downloads use the independent release mirror first. If the mirror fails
  (including an HTTP 429 allowance block), the same download is tried on the
  fallback download host configured for this release.
  To remove the app later, use "install.ps1 -Uninstall" from the zip bundle or
  run the installed copy at %LOCALAPPDATA%\TokenQuota\install.ps1 -Uninstall.
#>
param(
  [string]$BaseUrl = 'https://raw.githubusercontent.com/daniel-dev-lab/TokenQuota-mirror/main',
  [string]$FallbackBaseUrl = 'https://tokenquota.freebuff.site'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

$expected = '3b1f5fd7e3e5155edec1e1f0f0388abf5688c6a648e28728b0a8298e2c04f5bf'
$hosts = @()
foreach ($candidate in @($BaseUrl, $FallbackBaseUrl)) {
  $clean = "$candidate".Trim().TrimEnd('/')
  if ($clean -and ($hosts -notcontains $clean)) { $hosts += $clean }
}
if ($hosts.Count -eq 0) { throw 'No download host is configured.' }

$tmp = Join-Path $env:TEMP ('TokenQuota-setup-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $tmp | Out-Null

function Get-ReleaseFile {
  param([string]$Name, [string]$Query, [string]$Dest)
  $lastError = $null
  for ($i = 0; $i -lt $hosts.Count; $i++) {
    $hostUrl = $hosts[$i]
    Write-Host "Downloading $Name from $hostUrl ..."
    try {
      Invoke-WebRequest -Uri "$hostUrl/download/$Name$Query" -OutFile $Dest -UseBasicParsing
      return
    } catch {
      $lastError = $_.Exception.Message
      if ($i -lt ($hosts.Count - 1)) {
        Write-Host "Download failed from $hostUrl; trying $($hosts[$i + 1]) ..."
      }
    }
  }
  throw "Could not download $Name from $($hosts -join ', '): $lastError"
}

function Get-VerifiedExe {
  param([string]$Dest)
  $lastError = $null
  for ($i = 0; $i -lt $hosts.Count; $i++) {
    $hostUrl = $hosts[$i]
    Write-Host "Downloading TokenQuota.exe from $hostUrl ..."
    try {
      Invoke-WebRequest -Uri "$hostUrl/download/TokenQuota.exe?v=$expected" -OutFile $Dest -UseBasicParsing
    } catch {
      $lastError = $_.Exception.Message
      if ($i -lt ($hosts.Count - 1)) {
        Write-Host "Download failed from $hostUrl; trying $($hosts[$i + 1]) ..."
      }
      continue
    }
    $actual = (Get-FileHash -Path $Dest -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -eq $expected) { return }
    $lastError = "SHA-256 mismatch from $hostUrl. Expected $expected, got $actual."
    if ($i -lt ($hosts.Count - 1)) {
      Write-Host "Download from $hostUrl did not match the expected SHA-256; trying $($hosts[$i + 1]) ..."
    }
  }
  throw "Could not download TokenQuota.exe from $($hosts -join ', '): $lastError"
}

try {
  $exe = Join-Path $tmp 'TokenQuota.exe'
  Get-VerifiedExe -Dest $exe
  Write-Host 'SHA-256 verified.'

  Write-Host 'Downloading installer ...'
  $installer = Join-Path $tmp 'install.ps1'
  Get-ReleaseFile -Name 'install.ps1' -Query '' -Dest $installer

  # install.ps1 finds TokenQuota.exe next to itself, installs it, writes the
  # default config, creates shortcuts and enables autostart.
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $installer
  if ($LASTEXITCODE -ne 0) { throw "install.ps1 failed with exit code $LASTEXITCODE." }
} finally {
  Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
