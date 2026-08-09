$secureKey = Read-Host '请输入新建的火山方舟 ARK_API_KEY（输入内容不会显示）' -AsSecureString
$credential = [System.Net.NetworkCredential]::new('', $secureKey)
$env:ARK_API_KEY = $credential.Password
$env:AI_PROVIDER = 'volcengine'
$env:ARK_TEXT_MODEL = 'doubao-seed-2-0-lite-260215'
$env:ARK_IMAGE_MODEL = 'doubao-seedream-5-0-lite-260128'
$env:ARK_VIDEO_MODEL = 'doubao-seedance-2-0-fast-260128'
$env:PORT = '8787'
try {
  node server.mjs
} finally {
  Remove-Item Env:ARK_API_KEY -ErrorAction SilentlyContinue
  $credential.Password = ''
}
