# foxautogit.ps1 - Tu dong luu git (add + commit + push) cho du an Fox AI mod.
# Dung lai lenh Foxgit trong tools\foxsc.ps1. Chi commit khi co file thay doi.
#
#   Dang ky chay moi 1 tieng :  powershell -ExecutionPolicy Bypass -File <repo>\tools\foxautogit.ps1 -DangKy
#   Huy tac vu               :  powershell -ExecutionPolicy Bypass -File <repo>\tools\foxautogit.ps1 -Huy
#   Chay thu 1 lan ngay      :  powershell -ExecutionPolicy Bypass -File <repo>\tools\foxautogit.ps1
#   Nhat ky                  :  %LOCALAPPDATA%\FoxAI\foxautogit.log
param([switch]$DangKy, [switch]$Huy)

$TaskName = 'FoxAI tu dong luu git'
$logDir = Join-Path $env:LOCALAPPDATA 'FoxAI'
$logFile = Join-Path $logDir 'foxautogit.log'

function Write-FoxAutoLog([string]$text) {
    if (-not (Test-Path -LiteralPath $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
    # Giu nhat ky gon: qua 1 MB thi bat dau lai
    if ((Test-Path -LiteralPath $logFile) -and (Get-Item -LiteralPath $logFile).Length -gt 1MB) {
        Remove-Item -LiteralPath $logFile -Force
    }
    Add-Content -LiteralPath $logFile -Value ("[{0}] {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $text) -Encoding UTF8
}

# ------------------------------------------------------------
# Dang ky / huy tac vu Windows Task Scheduler (khong can quyen admin)
# ------------------------------------------------------------
if ($Huy) {
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host "Da huy tac vu '$TaskName'." -ForegroundColor Green
    return
}

if ($DangKy) {
    $self = $MyInvocation.MyCommand.Path
    # conhost --headless: chay an hoan toan, khong nhay cua so (khong lam vang game toan man hinh)
    $psArgs = "--headless powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File `"$self`""
    $action = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument $psArgs
    $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(5) -RepetitionInterval (New-TimeSpan -Hours 1)
    $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
        -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 10)
    $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
    Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings `
        -Principal $principal -Description 'Moi 1 tieng: Foxgit (add + commit + push) neu repo fox-ai-mod co thay doi.' -Force | Out-Null
    $next = (Get-Date).AddMinutes(5).ToString('HH:mm')
    Write-Host "Da dang ky '$TaskName': lan dau luc $next, sau do moi 1 tieng." -ForegroundColor Green
    Write-Host "Nhat ky: $logFile"
    return
}

# ------------------------------------------------------------
# Mot lan chay: commit + push neu co thay doi
# ------------------------------------------------------------
$env:FOX_NO_BANNER = '1'
# Chay nen: git khong duoc hoi mat khau (neu can dang nhap thi bao loi vao nhat ky, khong treo)
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'

try {
    . (Join-Path $PSScriptRoot 'foxsc.ps1')
    $root = Get-FoxRoot
    $gitDir = Join-Path $root '.git'

    # Dang merge / rebase / co tien trinh git khac -> bo qua lan nay
    foreach ($busy in 'MERGE_HEAD', 'rebase-merge', 'rebase-apply', 'index.lock') {
        if (Test-Path -LiteralPath (Join-Path $gitDir $busy)) {
            Write-FoxAutoLog "Bo qua: git dang ban ($busy)."
            return
        }
    }

    $changes = @(git -C $root status --porcelain --untracked-files=all 2>&1)
    if ($LASTEXITCODE -ne 0) { Write-FoxAutoLog "Loi git status: $($changes -join ' ')"; return }

    if ($changes.Count -gt 0) {
        $files = @($changes | ForEach-Object { $_.Substring(3).Trim('"') })
        $shown = @($files | Select-Object -First 20)
        $body = ($shown | ForEach-Object { "- $_" }) -join "`n"
        if ($files.Count -gt 20) { $body += "`n- ... va $($files.Count - 20) file khac" }
        $message = "Tu dong luu {0} ({1} file)`n`n{2}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'), $files.Count, $body
        $out = Foxgit $message 2>&1 | Out-String
        Write-FoxAutoLog ("Commit {0} file. Ket qua:`n{1}" -f $files.Count, $out.Trim())
        return
    }

    # Khong co thay doi, nhung co commit chua push (vd lan truoc mat mang) -> push lai
    $ahead = (git -C $root rev-list --count '@{u}..HEAD' 2>$null)
    if ($LASTEXITCODE -eq 0 -and [int]$ahead -gt 0) {
        $out = git -C $root push 2>&1 | Out-String
        Write-FoxAutoLog ("Push lai $ahead commit cu. Ket qua:`n" + $out.Trim())
        return
    }
    Write-FoxAutoLog 'Khong co thay doi.'
} catch {
    Write-FoxAutoLog "Loi: $($_.Exception.Message)"
}
