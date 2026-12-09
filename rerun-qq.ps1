$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$token = $env:GH_TOKEN
$owner = 'a13620572978-lang'; $repo = 'WatchQQ'
$api = "https://api.github.com/repos/$owner/$repo"
$h = @{ Authorization = "Bearer $token"; Accept = 'application/vnd.github+json'; 'User-Agent' = 'dsh' }
# 仓库保持 public（上次失败时没执行回 private）
Invoke-RestMethod $api -Method Patch -Headers $h -ContentType 'application/json' -Body '{"private":false}' | Out-Null
Write-Host "repo public"
$id = 48092912178
try { Invoke-RestMethod "$api/actions/runs/$id/rerun" -Method Post -Headers $h -Body '{}' -ContentType 'application/json' | Out-Null; Write-Host "rerun ok" } catch { Write-Host ("rerun ERR " + $_.Exception.Message); exit 1 }
for ($i = 0; $i -lt 120; $i++) {
    Start-Sleep -Seconds 10
    $r = Invoke-RestMethod "$api/actions/runs/$id" -Headers $h
    if ($r.status -eq 'completed') { Write-Host ("run " + $id + " completed: " + $r.conclusion); break }
    if ($i % 6 -eq 0) { Write-Host ("poll " + $i + " : " + $r.status) }
}
if ($r.status -ne 'completed' -or $r.conclusion -ne 'success') { Write-Host "build failed/not done"; exit 1 }
$arts = (Invoke-RestMethod "$api/actions/runs/$id/artifacts" -Headers $h).artifacts
$art = $arts | Where-Object { $_.name -like 'WatchQQ*' } | Select-Object -First 1
if (-not $art) { $art = $arts[0] }
Write-Host "artifact: $($art.name) $($art.size_in_bytes)"
$tmpZip = Join-Path $env:TEMP ("wqart-" + [guid]::NewGuid().ToString('N').Substring(0,8) + ".zip")
curl.exe -L -s -H "Authorization: Bearer $token" -o $tmpZip "$api/actions/artifacts/$($art.id)/zip"
$work = Join-Path $env:TEMP ("wqunzip-" + [guid]::NewGuid().ToString('N').Substring(0,8))
Expand-Archive $tmpZip -DestinationPath $work -Force
$ipa = Get-ChildItem $work -Recurse -Filter *.ipa | Select-Object -First 1
if (-not $ipa) { throw "no ipa in artifact" }
$dist = Join-Path $PSScriptRoot 'dist'
if (-not (Test-Path $dist)) { New-Item -ItemType Directory -Path $dist | Out-Null }
$dst = Join-Path $dist ("WatchQQ-v1.2.4-poll-" + (Get-Date -Format 'yyyyMMdd-HHmm') + ".ipa")
Move-Item $ipa.FullName $dst -Force
Write-Host "IPA: $dst"
Write-Host "size: $((Get-Item $dst).Length)"
Write-Host "sha256: $((Get-FileHash $dst -Algorithm SHA256).Hash)"
Invoke-RestMethod $api -Method Patch -Headers $h -ContentType 'application/json' -Body '{"private":true}' | Out-Null
Write-Host "repo private"
