# ============================================================
# send-telegram-on-stop.ps1
# Claude Code Stop Hook — 작업 완료 시 Telegram으로 알림을 보냅니다.
# 이 스크립트는 Claude Code가 응답을 마칠 때 자동으로 실행됩니다.
# ============================================================

# ------------------------------------------------------------
# 0. 오류가 발생해도 스크립트 전체가 중단되지 않도록 설정합니다.
#    Claude Code 종료 흐름을 막으면 안 되기 때문입니다.
# ------------------------------------------------------------
$ErrorActionPreference = "SilentlyContinue"

# ------------------------------------------------------------
# 1. 인증 파일 경로를 정의합니다.
#    토큰과 chat_id는 프로젝트 폴더가 아닌 개인 폴더에 저장합니다.
#    (Git에 올라가는 것을 방지하기 위해서입니다.)
# ------------------------------------------------------------
$TokenFile  = Join-Path $env:USERPROFILE ".claude\tg_token.txt"
$ChatIdFile = Join-Path $env:USERPROFILE ".claude\tg_chat_id.txt"

# ------------------------------------------------------------
# 2. 토큰 파일 존재 여부를 확인합니다.
#    파일이 없으면 안내 메시지를 출력하고 정상 종료합니다.
#    (exit 0 = 오류가 아닌 정상 종료 → Claude Code 종료를 막지 않습니다.)
# ------------------------------------------------------------
if (-not (Test-Path $TokenFile)) {
    Write-Host "[Telegram Hook] 토큰 파일을 찾을 수 없습니다."
    Write-Host "  저장 위치: $TokenFile"
    Write-Host "  다음 명령으로 생성하세요:"
    Write-Host '  "여기에_토큰_붙여넣기" | Out-File "$env:USERPROFILE\.claude\tg_token.txt" -Encoding utf8 -NoNewline'
    exit 0
}

# ------------------------------------------------------------
# 3. chat_id 파일 존재 여부를 확인합니다.
# ------------------------------------------------------------
if (-not (Test-Path $ChatIdFile)) {
    Write-Host "[Telegram Hook] chat_id 파일을 찾을 수 없습니다."
    Write-Host "  저장 위치: $ChatIdFile"
    Write-Host "  다음 명령으로 생성하세요:"
    Write-Host '  "여기에_chat_id_붙여넣기" | Out-File "$env:USERPROFILE\.claude\tg_chat_id.txt" -Encoding utf8 -NoNewline'
    exit 0
}

# ------------------------------------------------------------
# 4. 파일에서 토큰과 chat_id를 읽고 앞뒤 공백·줄바꿈을 제거합니다.
#    .Trim() 을 반드시 적용해야 API 호출 오류를 막을 수 있습니다.
# ------------------------------------------------------------
$BotToken = (Get-Content $TokenFile -Raw -Encoding utf8).Trim()
$ChatId   = (Get-Content $ChatIdFile -Raw -Encoding utf8).Trim()

# ------------------------------------------------------------
# 5. 메시지 내용을 구성합니다.
#    - 현재 폴더명: 어느 프로젝트 작업이 끝났는지 알 수 있습니다.
#    - 완료 시간: 언제 끝났는지 기록합니다.
# ------------------------------------------------------------
$ProjectName = Split-Path -Leaf (Get-Location)
$FinishTime  = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

$MessageText = @"
Claude 작업 완료

프로젝트 : $ProjectName
완료 시간 : $FinishTime
"@

# ------------------------------------------------------------
# 6. Telegram sendMessage API를 호출합니다.
#    실패하더라도 Claude Code 종료를 막지 않도록 try/catch로 감쌉니다.
# ------------------------------------------------------------
try {
    $ApiUrl = "https://api.telegram.org/bot$BotToken/sendMessage"

    # 전송할 파라미터를 해시테이블로 정의합니다.
    $Body = @{
        chat_id = $ChatId
        text    = $MessageText
    }

    # Invoke-RestMethod: PowerShell 내장 HTTP 클라이언트로 POST 요청을 보냅니다.
    $Result = Invoke-RestMethod -Uri $ApiUrl -Method Post -Body $Body -ErrorAction Stop

    if ($Result.ok -eq $true) {
        Write-Host "[Telegram Hook] 메시지 전송 성공 (프로젝트: $ProjectName)"
    } else {
        Write-Host "[Telegram Hook] 전송 실패 - API 응답: $($Result | ConvertTo-Json -Compress)"
    }
}
catch {
    # 네트워크 오류, 잘못된 토큰 등 예외가 발생해도 로그만 남기고 계속 진행합니다.
    Write-Host "[Telegram Hook] 오류 발생: $_"
}

# ------------------------------------------------------------
# 7. 항상 exit 0으로 종료합니다.
#    Stop Hook이 0이 아닌 코드로 끝나면 Claude Code가 경고를 표시할 수 있습니다.
# ------------------------------------------------------------
exit 0
