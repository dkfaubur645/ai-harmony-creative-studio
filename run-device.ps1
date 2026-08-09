$ErrorActionPreference = 'Stop'

$devEcoRoot = 'D:\huawei\devecostudio-windows-26.0.0.461\DevEco Studio'
$hdc = Join-Path $devEcoRoot 'sdk\default\openharmony\toolchains\hdc.exe'
$outputDir = Join-Path $PSScriptRoot 'entry\build\default\outputs\default'
$bundleName = 'com.jiaweikang.aiharmonycreative'
$abilityName = 'EntryAbility'
$deviceApiPort = 8790
$backendPort = 8787

if (-not (Test-Path -LiteralPath $hdc)) {
  throw "HDC not found: $hdc"
}

try {
  $health = Invoke-RestMethod -Uri "http://127.0.0.1:$backendPort/health" -TimeoutSec 5
  if (-not $health.ok) {
    throw 'Backend health check returned an unhealthy state.'
  }
} catch {
  throw "AI backend is not available on port $backendPort. Start backend first."
}

$targets = (& $hdc list targets -v).Trim()
if (-not $targets -or $targets -match '\[Empty\]' -or $targets -notmatch '\bConnected\b') {
  throw 'No online device. Connect a phone or start an emulator in DevEco Studio.'
}

$hap = Get-ChildItem -LiteralPath $outputDir -Filter '*.hap' -File |
  Where-Object { $_.Name -notmatch 'unsigned' } |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1

if (-not $hap) {
  throw 'No signed HAP found. Enable automatic signing in DevEco Studio and rebuild.'
}

Write-Host "Device: $targets"
Write-Host "Installing: $($hap.Name)"
$installResult = (& $hdc install -r $hap.FullName 2>&1) -join "`n"
Write-Host $installResult
if ($installResult -notmatch 'install bundle successfully') {
  throw 'HAP installation failed.'
}

# Installing a HAP clears reverse-port mappings on some real devices, so the
# mapping must be created after every install.
Write-Host "Forwarding device port $deviceApiPort to backend port $backendPort..."
$forwardList = (& $hdc fport ls 2>&1) -join "`n"
if ($forwardList -notmatch "tcp:$deviceApiPort\s+tcp:$backendPort.*\[Reverse\]") {
  $forwardResult = (& $hdc rport "tcp:$deviceApiPort" "tcp:$backendPort" 2>&1) -join "`n"
  if ($forwardResult -notmatch 'Forwardport result:OK') {
    throw "HDC reverse port forwarding failed: $forwardResult"
  }
}

$verifiedForwardList = (& $hdc fport ls 2>&1) -join "`n"
if ($verifiedForwardList -notmatch "tcp:$deviceApiPort\s+tcp:$backendPort.*\[Reverse\]") {
  throw 'HDC reverse port forwarding was not persisted.'
}

Write-Host 'Starting AI Harmony Creative Studio...'
$startResult = (& $hdc shell aa start -a $abilityName -b $bundleName 2>&1) -join "`n"
Write-Host $startResult
if ($startResult -notmatch 'start ability successfully') {
  throw 'Application launch failed.'
}

Write-Host 'Application installed and started.'
