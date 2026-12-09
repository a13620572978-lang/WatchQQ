$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$token=$env:GH_TOKEN; $owner='a13620572978-lang'; $repo='WatchQQ'
$h=@{Authorization="Bearer $token";Accept='application/vnd.github+json';'User-Agent'='dsh-agent';'X-GitHub-Api-Version'='2022-11-28'}
$root="https://api.github.com/repos/$owner/$repo"
$sha='e48c52dbf906f4e72763187e1169f6bf627be13f'
for($i=0;$i -lt 90;$i++){
  $runs=Invoke-RestMethod -Uri "$root/actions/runs?per_page=5" -Headers $h
  $run=$runs.workflow_runs | Where-Object { $_.head_sha -eq $sha } | Select-Object -First 1
  if($run){
    "run #$($run.run_number) status=$($run.status) conclusion=$($run.conclusion)"
    if($run.status -eq 'completed'){ break }
  } else { "waiting for run of $($sha.Substring(0,7))..." }
  Start-Sleep -Seconds 10
}
if($run.status -ne 'completed'){ "TIMEOUT"; exit 2 }
if($run.conclusion -ne 'success'){
  $jobs=Invoke-RestMethod -Uri "$root/actions/runs/$($run.id)/jobs" -Headers $h
  foreach($j in $jobs.jobs){ "job $($j.name): $($j.conclusion)"; foreach($s in $j.steps){ if($s.conclusion -eq 'failure'){ "  FAILED step: $($s.name)" } } }
  exit 3
}
$arts=Invoke-RestMethod -Uri "$root/actions/runs/$($run.id)/artifacts" -Headers $h
foreach($a in $arts.artifacts){
  $zip=Join-Path $env:TEMP ($a.name+'.zip')
  Invoke-WebRequest -Uri "$root/actions/artifacts/$($a.id)/zip" -Headers $h -OutFile $zip
  $out='E:\文档\deepseek-harness\default-workspace\WatchQQ\dist\'+$a.name
  Remove-Item $out -Recurse -Force -ErrorAction SilentlyContinue
  Expand-Archive -Path $zip -DestinationPath $out -Force
  Get-ChildItem $out -Recurse -File | Select-Object FullName,Length | Format-Table -AutoSize
}
