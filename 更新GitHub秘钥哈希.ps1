param([Parameter(Mandatory=$true)][ValidatePattern('^[0-9]{4}$')][string]$Key)
$ErrorActionPreference='Stop'
$root=Split-Path -Parent $MyInvocation.MyCommand.Path
$salt=New-Object byte[] 16
$rng=[Security.Cryptography.RandomNumberGenerator]::Create();$rng.GetBytes($salt);$rng.Dispose()
$kdf=[Security.Cryptography.Rfc2898DeriveBytes]::new($Key,$salt,600000,[Security.Cryptography.HashAlgorithmName]::SHA256)
$digest=$kdf.GetBytes(32);$kdf.Dispose()
$record=[ordered]@{v=2;alg='PBKDF2-HMAC-SHA256';iterations=600000;salt=[Convert]::ToBase64String($salt);hash=[Convert]::ToBase64String($digest);updated=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()}
$path=Join-Path $root 'key.json'
[IO.File]::WriteAllText($path,($record|ConvertTo-Json),[Text.UTF8Encoding]::new($false))
$gh=Get-Command gh -ErrorAction SilentlyContinue
if($gh){$exe=$gh.Source}else{$exe=Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter gh.exe -ErrorAction SilentlyContinue | Where-Object {$_.FullName -match 'GitHub'} | Select-Object -First 1 -ExpandProperty FullName}
if(!$exe){throw '找不到 GitHub CLI，请先运行 winget install --id GitHub.cli -e --scope user'}
$repo='MIST-RetroBNS/RetroKit-KeyGate';$api="repos/$repo/contents/key.json"
$meta=& $exe api $api | ConvertFrom-Json
$b64=[Convert]::ToBase64String([IO.File]::ReadAllBytes($path))
& $exe api -X PUT $api -f 'message=Rotate startup key hash record' -f "content=$b64" -f 'branch=main' -f "sha=$($meta.sha)" --jq '.content.path' | Out-Null
Write-Host '已生成新的随机盐与 PBKDF2 摘要并更新公网。key.json 与上传内容均不含明文秘钥。'
Write-Host '地址：https://mist-retrobns.github.io/RetroKit-KeyGate/key.json'
