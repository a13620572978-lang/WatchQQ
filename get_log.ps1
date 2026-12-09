$token=$env:GH_TOKEN; $h=@{Authorization="Bearer $token";Accept='application/vnd.github+json';'User-Agent'='dsh-agent'}
$root='https://api.github.com/repos/a13620572978-lang/WatchQQ'
$run=(Invoke-RestMethod -Uri "$root/actions/runs?per_page=1" -Headers $h).workflow_runs[0]
$jobs=Invoke-RestMethod -Uri "$root/actions/runs/$($run.id)/jobs" -Headers $h
$job=$jobs.jobs[0]
"job $($job.name) $($job.conclusion)"
$log=Invoke-WebRequest -Uri "$root/actions/jobs/$($job.id)/logs" -Headers $h
$lines=($log.Content -split "`n")
$lines | Where-Object { $_ -match 'error:|warning: .*NetCheck|cannot find|Compiling|SwiftCompile.*failed' } | Select-Object -Last 25
