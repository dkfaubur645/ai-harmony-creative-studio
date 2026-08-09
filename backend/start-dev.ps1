$ErrorActionPreference = 'Stop'
$backendRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $backendRoot

$pythonPath = Join-Path $backendRoot '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $pythonPath)) {
  throw '未找到 backend\.venv，请先按 README 安装依赖。'
}

& $pythonPath -m uvicorn app.main:app --host 0.0.0.0 --port 8787 --reload
