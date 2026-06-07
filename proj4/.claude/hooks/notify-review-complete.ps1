# ==============================================================
# notify-review-complete.ps1
# Claude Code SubagentStop Hook — Telegram 알림 전용
#
# [하는 일]
#   · Telegram Bot API 로 짧은 완료 알림 전송
#   · 메시지에 포함되는 것: 프로젝트 폴더명, 완료 시각, 확인할 파일명
#
# [절대 하지 않는 일]
#   · 리포트 전문 전송 금지
#   · 토큰 · chat_id · .env 값 전송 및 로그 출력 금지
#   · Subagent 종료 차단 금지 (항상 exit 0)
# ==============================================================

# ── 예상치 못한 오류가 나도 exit 0 으로 빠져나온다 ─────────────
trap { exit 0 }

# ── 1. TLS 1.2 강제 설정 ─────────────────────────────────────
# Windows Server / PowerShell 5.1 환경에서는 기본 TLS 버전이
# Telegram HTTPS 엔드포인트 요구사항을 충족하지 못할 수 있다
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# ── 2. 표준 입력에서 Hook JSON 읽기 ──────────────────────────
# Claude Code 는 SubagentStop 이벤트 정보를 표준 입력(stdin)으로 전달한다
$rawInput = $null
try {
    $rawInput = [Console]::In.ReadToEnd()
    $hookData = $rawInput | ConvertFrom-Json
} catch {
    # JSON 파싱 실패 시 빈 객체로 대체해 이후 처리를 계속한다
    $hookData = [PSCustomObject]@{}
}

# ── 3. 프로젝트 폴더명 결정 ───────────────────────────────────
# CLAUDE_PROJECT_DIR 환경 변수 우선, 없으면 현재 디렉터리
$projectDir  = if ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } `
               else { (Get-Location).Path }
$projectName = Split-Path -Leaf $projectDir

# ── 4. 타임스탬프 생성 ────────────────────────────────────────
# UTC 기준 ISO 8601: 로그 파일 기록용
$utcTimestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
# 로컬 시각: Telegram 메시지에 사람이 읽기 쉬운 형식으로 표시
$localTime    = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")

# ── 5. 로그 파일 경로 설정 ────────────────────────────────────
# Join-Path 를 사용해 경로 구분자를 OS 에 맞게 자동 처리한다
$dotClaudeDir = Join-Path $projectDir ".claude"
$logsDir      = Join-Path $dotClaudeDir "logs"
$errorLogFile = Join-Path $logsDir "notify-errors.log"

# ── 6. logs 폴더가 없으면 만든다 ─────────────────────────────
if (-not (Test-Path $logsDir)) {
    New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
}

# ── 7. 오류를 로그에 기록하는 내부 함수 ──────────────────────
# 토큰 · chat_id 값은 이 함수로도 절대 기록하지 않는다
function Write-NotifyLog {
    param([string]$Message)
    $line = "[$utcTimestamp] [notify-review-complete] $Message"
    Add-Content -Path $errorLogFile -Value $line -Encoding UTF8
}

# ── 8. Bot Token 읽기 ─────────────────────────────────────────
# 경로: %USERPROFILE%\.claude\tg_token.txt
# Join-Path 로 구성해 공백이 포함된 사용자 폴더명도 안전하게 처리
$tokenPath = Join-Path $env:USERPROFILE ".claude" "tg_token.txt"

if (-not (Test-Path $tokenPath)) {
    Write-NotifyLog ("tg_token.txt 파일을 찾을 수 없습니다. " +
        "파일을 만들고 Bot Token 을 한 줄로 저장해 주세요. " +
        "예상 경로: $tokenPath")
    exit 0
}

$botToken = (Get-Content -Path $tokenPath -Encoding UTF8 -Raw).Trim()
if ([string]::IsNullOrWhiteSpace($botToken)) {
    Write-NotifyLog "tg_token.txt 파일이 비어 있습니다. Bot Token 을 입력해 주세요."
    exit 0
}

# ── 9. Chat ID 읽기 ───────────────────────────────────────────
# 경로: %USERPROFILE%\.claude\tg_chat_id.txt
$chatIdPath = Join-Path $env:USERPROFILE ".claude" "tg_chat_id.txt"

if (-not (Test-Path $chatIdPath)) {
    Write-NotifyLog ("tg_chat_id.txt 파일을 찾을 수 없습니다. " +
        "파일을 만들고 Telegram chat_id 를 한 줄로 저장해 주세요. " +
        "예상 경로: $chatIdPath")
    exit 0
}

$chatId = (Get-Content -Path $chatIdPath -Encoding UTF8 -Raw).Trim()
if ([string]::IsNullOrWhiteSpace($chatId)) {
    Write-NotifyLog "tg_chat_id.txt 파일이 비어 있습니다. chat_id 를 입력해 주세요."
    exit 0
}

# ── 10. 전송 메시지 구성 ─────────────────────────────────────
# 포함 항목: 프로젝트 폴더명, 완료 시각, 확인할 파일명
# 제외 항목: 리포트 전문, 토큰, chat_id, .env 값, 사용자 입력 전문
$reportFile1 = "reports/PROJECT_HEALTH_REPORT.md"
$reportFile2 = "reports/ACTION_ITEMS.md"

# here-string(@"..."@) 을 사용해 개행이 포함된 메시지를 깔끔하게 작성
$messageText = @"
[점검 완료] $projectName
완료 시각: $localTime (현지) / $utcTimestamp (UTC)
확인할 파일:
  - $reportFile1
  - $reportFile2
"@

# ── 11. Telegram sendMessage API 호출 ────────────────────────
# Bot API URL: 토큰이 URL 에 포함되므로 로그에 URL 자체를 출력하지 않는다
$apiUrl = "https://api.telegram.org/bot$botToken/sendMessage"

# 요청 본문: form-encoded 방식 (PowerShell 5.1 해시테이블 → 자동 변환)
$requestBody = @{
    chat_id = $chatId
    text    = $messageText
}

try {
    # -ErrorAction Stop: HTTP 오류(4xx/5xx)도 catch 로 넘긴다
    $null = Invoke-RestMethod `
        -Uri         $apiUrl `
        -Method      Post `
        -Body        $requestBody `
        -ErrorAction Stop

    # 성공 로그 — URL, 토큰, chat_id 값은 기록하지 않는다
    Write-NotifyLog "Telegram 전송 성공. project=$projectName"
} catch {
    # 전송 실패 — Subagent 종료를 막지 않고 오류 내용만 로그에 남긴다
    # $_.Exception.Message 에는 토큰이 포함될 수 있으므로
    # URL 부분을 제거한 메시지만 기록한다
    $safeError = ($_.Exception.Message) -replace "bot[^/]+/", "bot[MASKED]/"
    Write-NotifyLog "Telegram 전송 실패: $safeError"
}

# ── 12. 정상 종료 — Subagent 흐름을 막지 않는다 ─────────────
exit 0
