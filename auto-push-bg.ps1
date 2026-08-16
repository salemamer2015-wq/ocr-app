$repoPath = "C:\Users\Albayan\Desktop\ocr 2"
$logFile = "$repoPath\auto-push.log"

while ($true) {
    Start-Sleep -Seconds 10
    try {
        Set-Location $repoPath
        $status = & git status --porcelain 2>&1
        if ($status) {
            $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            & git add -A 2>&1 | Out-Null
            & git commit -m "Auto-push $ts" 2>&1 | Out-Null
            $pushResult = & git push 2>&1
            "$ts - Pushed: $pushResult" | Out-File -FilePath $logFile -Append
        }
    } catch {
        "$(Get-Date) - Error: $_" | Out-File -FilePath $logFile -Append
    }
}
