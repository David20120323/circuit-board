# 把「物理电磁学实验室」主文件打成可发布的 PWA（生成 index.html）
# 用法：在本文件夹里执行  pwsh -File .\build.ps1
#     或指定源文件          pwsh -File .\build.ps1 -Source "D:\某处\电路实验室.html"
param(
  [string]$Source = ""
)

$root = $PSScriptRoot
if (-not $Source) { $Source = Join-Path (Split-Path $root -Parent) "电路实验室.html" }
if (-not (Test-Path -LiteralPath $Source)) {
  Write-Error "找不到源文件：$Source"
  exit 1
}

$html = Get-Content -LiteralPath $Source -Raw

$inject = @'
<link rel="manifest" href="./manifest.webmanifest">
<meta name="theme-color" content="#3a56d4">
<meta name="application-name" content="物理电磁学实验室">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="电磁学实验室">
<link rel="apple-touch-icon" href="./apple-touch-icon.png">
<script>
if ('serviceWorker' in navigator && location.protocol.indexOf('http') === 0) {
  addEventListener('load', function () {
    navigator.serviceWorker.register('./sw.js').catch(function () {});
  });
}
</script>
'@

$i = $html.ToLower().LastIndexOf('</head>')
if ($i -lt 0) { Write-Error "源文件里没有 </head>，无法注入"; exit 1 }

$out = $html.Substring(0, $i) + $inject + "`n" + $html.Substring($i)
$target = Join-Path $root "index.html"
Set-Content -LiteralPath $target -Value $out -Encoding utf8 -NoNewline

$kb = [math]::Round((Get-Item -LiteralPath $target).Length / 1KB)
Write-Host "已生成 index.html（$kb KB）：$target"
