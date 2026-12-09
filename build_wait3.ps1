$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'
$token=$env:GH_TOKEN; $owner='a13620572978-lang'; $repo='WatchQQ'
$h=@{Authorization="Bearer $token";Accept='application/vnd.github+json';'User-Agent'='dsh-agent';'X-GitHub-Api-Version'='2022-11-28'}
$root="https://api.github.com/repos/$owner/$repo"
$latest=Invoke-RestMethod -Uri "$root/commits/main" -Headers $h
$sha=$latest.sha
"target sha $($sha.Substring(0,7))"
for($i=0;$i -lt 90;$i++){
  $runs=Invoke-RestMethod -Uri "$root/actions/runs?per_page=8" -Headers $h
  $run=$runs.workflow_runs | Where-Object { $_.head_sha -eq $sha } | Select-Object -First 1
  if($run){
    "run #$($run.run_number) status=$($run.status) conclusion=$($run.conclusion)"
    if($run.status -eq 'completed'){ break }
  } else { "waiting run for $($sha.Substring(0,7))" }
  Start-Sleep -Seconds 10
}
if($run.status -ne 'completed'){ "TIMEOUT"; exit 2 }
if($run.conclusion -ne 'success'){
  $jobs=Invoke-RestMethod -Uri "$root/actions/runs/$($run.id)/jobs" -Headers $h
  foreach($j in $jobs.jobs){ "job $($j.name): $($j.conclusion)"; foreach($st in $j.steps){ if($st.conclusion -eq 'failure'){ "  FAILED: $($st.name)" } } }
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
