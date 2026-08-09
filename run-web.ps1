param(
  [switch]$Demo
)

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendRoot = Join-Path $projectRoot 'backend'
$pythonPath = Join-Path $backendRoot '.venv\Scripts\python.exe'

if (-not (Test-Path -LiteralPath $pythonPath)) {
  Write-Error '未找到后端虚拟环境，请先按照 README 安装依赖。'
  exit 1
}

$listener = Get-NetTCPConnection -LocalPort 8787 -State Listen -ErrorAction SilentlyContinue
if (-not $listener) {
  Start-Process `
    -FilePath $pythonPath `
    -ArgumentList '-m', 'uvicorn', 'app.main:app', '--host', '127.0.0.1', '--port', '8787' `
    -WorkingDirectory $backendRoot `
    -WindowStyle Hidden
}

$ready = $false
for ($attempt = 0; $attempt -lt 20; $attempt++) {
  try {
    $health = Invoke-RestMethod -Uri 'http://127.0.0.1:8787/health' -TimeoutSec 2
    if ($health.ok) {
      $ready = $true
      break
    }
  } catch {
    Start-Sleep -Milliseconds 500
  }
}

if (-not $ready) {
  Write-Error '网页服务启动失败，请检查 8787 端口和 backend/.env 配置。'
  exit 1
}

$webUrl = if ($Demo) {
  'http://127.0.0.1:8787/web/?demo=1'
} else {
  'http://127.0.0.1:8787/web/'
}
Start-Process $webUrl
Write-Output "AI鸿蒙创意工坊网页端已启动：$webUrl"
