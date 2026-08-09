$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$envPath = Join-Path $projectRoot 'backend\.env'

if (-not (Test-Path -LiteralPath $envPath)) {
  Copy-Item -LiteralPath (Join-Path $projectRoot 'backend\.env.example') -Destination $envPath
}

$values = [ordered]@{}
foreach ($line in Get-Content -LiteralPath $envPath -Encoding UTF8) {
  if ($line -match '^\s*([^#][A-Za-z0-9_]+)\s*=\s*(.*)$') {
    $values[$matches[1]] = $matches[2]
  }
}

$legacyKey = [string]$values['AI_API_KEY']
if (-not $values['VOLCENGINE_API_KEY'] -and $legacyKey.StartsWith('ark-')) {
  $values['VOLCENGINE_API_KEY'] = $legacyKey
}

Write-Host 'AI Harmony Creative Studio - secure provider setup' -ForegroundColor Cyan
Write-Host 'DeepSeek: chat, copywriting, and PPT content'
Write-Host 'Volcengine: image and 5-second video generation'
$secureKey = Read-Host 'Paste the DeepSeek API key (input is hidden)' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureKey)

try {
  $deepSeekKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
  if (-not $deepSeekKey.StartsWith('sk-')) {
    throw 'Invalid DeepSeek key. It must start with sk-.'
  }
  if (-not [string]$values['VOLCENGINE_API_KEY'] -or
      -not [string]$values['VOLCENGINE_API_KEY'].StartsWith('ark-')) {
    throw 'No Volcengine ark- key was found in backend\.env.'
  }

  $values['AI_PROVIDER'] = 'hybrid'
  $values['AI_API_KEY'] = ''
  $values['DEEPSEEK_API_KEY'] = $deepSeekKey
  $values['AI_TEXT_MODEL'] = 'deepseek-chat'

  $orderedNames = @(
    'APP_ENV', 'HOST', 'PORT', 'DATABASE_URL', 'REDIS_URL',
    'AI_PROVIDER', 'AI_API_KEY', 'DEEPSEEK_API_KEY', 'VOLCENGINE_API_KEY',
    'AI_TEXT_MODEL', 'AI_VISION_MODEL', 'AI_IMAGE_MODEL', 'AI_VIDEO_MODEL',
    'PUBLIC_BASE_URL', 'PDFTOPPM_PATH', 'POSTGRES_PASSWORD'
  )
  $lines = foreach ($name in $orderedNames) {
    if ($values.Contains($name)) {
      "$name=$($values[$name])"
    }
  }
  foreach ($name in $values.Keys) {
    if ($name -notin $orderedNames) {
      "$name=$($values[$name])"
    }
  }

  Set-Content -LiteralPath $envPath -Value $lines -Encoding UTF8
  Write-Host ''
  Write-Host 'Provider configuration saved. You can close this window.' -ForegroundColor Green
} finally {
  if ($bstr -ne [IntPtr]::Zero) {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
  $deepSeekKey = $null
}

Start-Sleep -Seconds 3
