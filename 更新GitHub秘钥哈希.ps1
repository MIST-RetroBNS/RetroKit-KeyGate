$ErrorActionPreference='Stop'
$root=Split-Path -Parent $MyInvocation.MyCommand.Path
$publisher=Join-Path (Split-Path -Parent $root) 'ReleasePublisher\publish.py'
if(!(Test-Path -LiteralPath $publisher)){throw '找不到 ReleasePublisher\publish.py；轮换必须有离线发布私钥，不能只改公开哈希。'}
$python=(Get-Command python -ErrorAction SilentlyContinue).Source
if(!$python){throw '缺少 Python（需要 cryptography 包）'}
Write-Host '秘钥将在隐藏提示中输入，不会出现在命令行参数或脚本历史里。'
& $python -X utf8 $publisher rotate-key --upload
if($LASTEXITCODE -ne 0){exit $LASTEXITCODE}
Write-Host '已生成新随机盐、PBKDF2摘要、单调generation并用离线RSA-3072签名上传。'
