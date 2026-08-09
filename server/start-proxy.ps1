$secureKey = Read-Host '请输入新建的 DeepSeek API Key（输入内容不会显示）' -AsSecureString
$credential = [System.Net.NetworkCredential]::new('', $secureKey)
$env:DEEPSEEK_API_KEY = $credential.Password
$env:PORT = '8787'
try {
  $lanAddress = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254*' -and $_.InterfaceAlias -like '*WLAN*' } |
    Select-Object -First 1 -ExpandProperty IPAddress
  if ($lanAddress) {
    Write-Host "电脑局域网访问地址：http://${lanAddress}:8787"
    Write-Host '真机或模拟器请执行：hdc rport tcp:8787 tcp:8787'
  }
  node server.mjs
} finally {
  Remove-Item Env:DEEPSEEK_API_KEY -ErrorAction SilentlyContinue
  $credential.Password = ''
}
