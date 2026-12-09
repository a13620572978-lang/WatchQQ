$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$token = $env:GH_TOKEN
$owner = 'a13620572978-lang'
$repo  = 'WatchQQ'
$api   = "https://api.github.com/repos/$owner/$repo"
$h = @{ Authorization = "Bearer $token"; Accept = 'application/vnd.github+json'; 'User-Agent' = 'dsh' }

# 1. public (macOS runner is free for public repos)
Invoke-RestMethod $api -Method Patch -Headers $h -ContentType 'application/json' -Body '{"private":false}' | Out-Null
Write-Host "repo public"

# 2. push all project files
Set-Location $PSScriptRoot
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'push.ps1')

# 3. wait for the run triggered by the push
Start-Sleep -Seconds 5
$run = (Invoke-RestMethod "$api/actions/runs?per_page=1" -Headers $h).workflow_runs[0]
$id = $run.id
Write-Host "run $id status $($run.status)"
for ($i = 0; $i -lt 120; $i++) {
    Start-Sleep -Seconds 10
    $r = Invoke-RestMethod "$api/actions/runs/$id" -Headers $h
    if ($r.status -eq 'completed') {
        Write-Host "run $id completed: $($r.conclusion)"
        if ($r.conclusion -ne 'success') { exit 1 }
        break
    }
}

# 4. download artifact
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
$dst = Join-Path $dist ("WatchQQ-v1.2.4-lan-" + (Get-Date -Format 'yyyyMMdd-HHmm') + ".ipa")
Move-Item $ipa.FullName $dst -Force
Write-Host "IPA: $dst"
Write-Host "size: $((Get-Item $dst).Length)"
Write-Host "sha256: $((Get-FileHash $dst -Algorithm SHA256).Hash)"

# 5. private again
Invoke-RestMethod $api -Method Patch -Headers $h -ContentType 'application/json' -Body '{"private":true}' | Out-Null
Write-Host "repo private"
