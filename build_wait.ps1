$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$token = $env:GH_TOKEN
$owner = 'a13620572978-lang'; $repo = 'WatchQQ'
$h = @{ Authorization = "Bearer $token"; Accept = 'application/vnd.github+json'; 'User-Agent' = 'dsh-agent'; 'X-GitHub-Api-Version' = '2022-11-28' }
$root = 'https://api.github.com/repos/' + $owner + '/' + $repo

for ($i = 0; $i -lt 60; $i++) {
  $runs = Invoke-RestMethod -Uri "$root/actions/runs?per_page=1" -Headers $h
  $run = $runs.workflow_runs[0]
  "run #$($run.run_number) status=$($run.status) conclusion=$($run.conclusion) sha=$($run.head_sha.Substring(0,7))"
  if ($run.status -eq 'completed') { break }
  Start-Sleep -Seconds 10
}
if ($run.status -ne 'completed') { "TIMEOUT"; exit 2 }
if ($run.conclusion -ne 'success') {
  $jobs = Invoke-RestMethod -Uri "$root/actions/runs/$($run.id)/jobs" -Headers $h
  foreach ($j in $jobs.jobs) { "job: $($j.name) $($j.conclusion)" }
  exit 3
}
$arts = Invoke-RestMethod -Uri "$root/actions/runs/$($run.id)/artifacts" -Headers $h
foreach ($a in $arts.artifacts) {
  "artifact: $($a.name) $([math]::Round($a.size_in_bytes/1MB,2))MB"
  $zip = Join-Path $env:TEMP ($a.name + '.zip')
  Invoke-WebRequest -Uri "$root/actions/artifacts/$($a.id)/zip" -Headers $h -OutFile $zip
  $out = Join-Path 'E:\文档\deepseek-harness\default-workspace\WatchQQ\dist' $a.name
  Remove-Item $out -Recurse -Force -ErrorAction SilentlyContinue
  Expand-Archive -Path $zip -DestinationPath $out -Force
  Get-ChildItem $out -Recurse | Select-Object FullName,Length | Format-Table -AutoSize
}
