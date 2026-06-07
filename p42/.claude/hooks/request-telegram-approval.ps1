# =============================================================================
# request-telegram-approval.ps1
# Claude Code PreToolUse Hook — Telegram 승인 버튼 실습 (P42)
#
# [동작 흐름]
#   1. Claude Code가 도구(Bash/PowerShell 등)를 실행하려 할 때 이 스크립트 호출
#   2. stdin으로 넘어온 JSON에서 실행 명령어를 꺼냄
#   3. 위험한 패턴이 포함된 명령이면 Telegram 승인 메시지 전송
#   4. getUpdates 폴링으로 최대 45초간 버튼 클릭 대기
#   5. 승인 → {"permissionDecision":"allow"}  반환
#      거절·시간 초과·chat_id 불일치 → {"permissionDecision":"deny"} 반환
# =============================================================================

param()   # 매개변수 없음 — 입력은 모두 stdin JSON으로 받음

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 0. 헬퍼 함수
# ─────────────────────────────────────────────────────────────────────────────

# Claude Code가 읽는 stdout에 "허용" JSON을 출력하고 스크립트를 종료합니다.
function Send-Allow {
    [Console]::Out.WriteLine('{"permissionDecision":"allow"}')
    exit 0
}

# Claude Code가 읽는 stdout에 "거절" JSON을 출력하고 스크립트를 종료합니다.
# $Reason 은 VS Code 터미널에 표시될 사유 문자열입니다.
function Send-Deny {
    param([string]$Reason)
    $obj = [ordered]@{
        permissionDecision       = "deny"
        permissionDecisionReason = $Reason
    }
    [Console]::Out.WriteLine(($obj | ConvertTo-Json -Compress))
    exit 0
}

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 1. 설정 파일 읽기
# ─────────────────────────────────────────────────────────────────────────────

# Bot Token 파일 경로: %USERPROFILE%\.claude\tg_token.txt
# 예) C:\Users\Administrator\.claude\tg_token.txt
$tokenFile  = Join-Path $env:USERPROFILE ".claude\tg_token.txt"

# Chat ID 파일 경로: %USERPROFILE%\.claude\tg_chat_id.txt
# 숫자만 저장 (예: 123456789)
$chatIdFile = Join-Path $env:USERPROFILE ".claude\tg_chat_id.txt"

if (-not (Test-Path $tokenFile)) {
    Send-Deny "[Hook 오류] Bot Token 파일 없음: $tokenFile"
}
if (-not (Test-Path $chatIdFile)) {
    Send-Deny "[Hook 오류] Chat ID 파일 없음: $chatIdFile"
}

$BOT_TOKEN      = (Get-Content $tokenFile  -Encoding UTF8 -Raw).Trim()
$ALLOWED_CHATID = (Get-Content $chatIdFile -Encoding UTF8 -Raw).Trim()

# 빈 값 방어
if ([string]::IsNullOrWhiteSpace($BOT_TOKEN))      { Send-Deny "[Hook 오류] tg_token.txt 가 비어 있습니다." }
if ([string]::IsNullOrWhiteSpace($ALLOWED_CHATID)) { Send-Deny "[Hook 오류] tg_chat_id.txt 가 비어 있습니다." }

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 2. stdin에서 Hook 입력 JSON 파싱
# ─────────────────────────────────────────────────────────────────────────────
# Claude Code 는 PreToolUse Hook 실행 시 아래 형식의 JSON을 stdin으로 전달합니다.
#
#   {
#     "tool_name": "Bash",
#     "tool_input": {
#       "command": "rm -rf /tmp/old_data"
#     }
#   }
#
# 이 JSON을 파싱해서 실행하려는 명령어(command)를 꺼냅니다.

$rawStdin = [Console]::In.ReadToEnd()

if ([string]::IsNullOrWhiteSpace($rawStdin)) {
    # stdin 이 없으면 도구 정보가 없는 상태이므로 허용 (방어적 처리)
    Send-Allow
}

try {
    $hookInput = $rawStdin | ConvertFrom-Json
} catch {
    Send-Deny "[Hook 오류] stdin JSON 파싱 실패: $_"
}

# tool_name 과 실행 명령 추출
$toolName    = if ($hookInput.tool_name) { $hookInput.tool_name } else { "Unknown" }
$toolInput   = $hookInput.tool_input

# command 필드를 우선 사용, 없으면 전체 input 을 문자열로 변환
$commandText = if ($toolInput -and $toolInput.command) {
    [string]$toolInput.command
} elseif ($toolInput) {
    $toolInput | ConvertTo-Json -Compress -Depth 3
} else {
    "(no input)"
}

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 3. 위험한 명령어 패턴 감지
# ─────────────────────────────────────────────────────────────────────────────
# 아래 정규식 패턴 중 하나라도 명령어에 포함되면 Telegram 승인을 요청합니다.
# 패턴에 해당하지 않으면 즉시 허용하여 불필요한 승인 요청을 줄입니다.

$dangerPatterns = @(
    # ── Linux / macOS 삭제 ──────────────────────────────────────────────────
    'rm\s+.*-[rRfF]',           # rm -rf, rm -fr, rm -r -f ...
    'rm\s+-[rRfF]',             # rm -r, rm -f

    # ── Windows CMD 삭제 ────────────────────────────────────────────────────
    'del\s+.*/[fFqQsS]',        # del /f, del /q, del /s
    'rd\s+.*/[sS]',             # rd /s
    'rmdir\s+.*/[sS]',          # rmdir /s

    # ── PowerShell 삭제 ─────────────────────────────────────────────────────
    'Remove-Item.*-Recurse',    # Remove-Item -Recurse
    'Remove-Item.*-Force',      # Remove-Item -Force
    'ri\s+.*-r',                # ri 별칭

    # ── 디스크 / 볼륨 초기화 ────────────────────────────────────────────────
    'Format-Volume',
    'Clear-Disk',
    'diskpart',

    # ── SQL 위험 쿼리 ────────────────────────────────────────────────────────
    'DROP\s+TABLE',
    'DROP\s+DATABASE',
    'TRUNCATE\s+TABLE',

    # ── Git 위험 작업 ────────────────────────────────────────────────────────
    'git\s+push.*--force',      # 강제 푸시
    'git\s+reset.*--hard',      # 하드 리셋
    'git\s+clean.*-f',          # 추적되지 않은 파일 삭제

    # ── 원격 스크립트 실행 ───────────────────────────────────────────────────
    '(curl|wget).*\|\s*(ba)?sh',
    'iwr.*\|\s*iex',            # PowerShell Invoke-WebRequest | Invoke-Expression

    # ── 프로세스 강제 종료 ───────────────────────────────────────────────────
    'Stop-Process.*-Force',
    'taskkill\s+.*/[fF]'
)

$isDangerous = $false
$matchedPattern = ""
foreach ($pat in $dangerPatterns) {
    if ($commandText -match $pat) {
        $isDangerous   = $true
        $matchedPattern = $pat
        break
    }
}

# 위험하지 않으면 즉시 허용 — Telegram 메시지를 보내지 않습니다.
if (-not $isDangerous) {
    Send-Allow
}

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 4. Telegram 승인 메시지 전송 (Inline Keyboard 포함)
# ─────────────────────────────────────────────────────────────────────────────

# nonce: 여러 승인 요청이 동시에 있을 때 콜백을 구분하기 위한 5자리 난수
# 예) "approve_04827", "deny_04827"
$nonce       = (Get-Random -Minimum 10000 -Maximum 99999).ToString()
$approveData = "approve_$nonce"
$denyData    = "deny_$nonce"

# 메시지에 표시할 명령어 (너무 길면 앞 300자만 표시)
$displayCmd = if ($commandText.Length -gt 300) {
    $commandText.Substring(0, 300) + "`n...(이하 생략)"
} else {
    $commandText
}

# Telegram MarkdownV2 특수문자 이스케이프 (필요 시 사용)
# 여기서는 코드 블록(```)으로 감싸므로 간단히 처리합니다.

$msgText = @"
⚠️ *Claude Code — 위험 명령 승인 요청*

🔧 *도구:* $toolName
📋 *감지 패턴:* ``$matchedPattern``

*실행 예정 명령:*
```
$displayCmd
```

👇 아래 버튼으로 결정해 주세요.
승인하면 명령이 *즉시 실행*됩니다.
"@

# Inline Keyboard: [✅ 승인] [❌ 거절] 두 버튼
#
# [중요] PowerShell 5.1의 ConvertTo-Json 은 @(@(...)) 을 평탄화(flatten)한다.
# Telegram API는 inline_keyboard 를 반드시 "배열의 배열" [[...]] 형식으로 요구하므로
# 단항 쉼표 연산자(, $btnRow)를 사용해 중첩 배열 구조를 강제 유지한다.
$btnRow = @(
    @{ text = "✅  승인 (Allow)"; callback_data = $approveData },
    @{ text = "❌  거절 (Deny)";  callback_data = $denyData   }
)
$keyboard = @{
    inline_keyboard = (, $btnRow)   # (,x) → x 를 원소로 갖는 배열: [[btn1, btn2]]
}

$sendBody = @{
    chat_id      = $ALLOWED_CHATID
    text         = $msgText
    parse_mode   = "Markdown"   # MarkdownV2 가 아닌 구버전 Markdown 사용
    reply_markup = $keyboard
} | ConvertTo-Json -Depth 6 -Compress

$sendUrl = "https://api.telegram.org/bot$BOT_TOKEN/sendMessage"

try {
    $sendResp = Invoke-RestMethod `
        -Uri         $sendUrl `
        -Method      Post `
        -ContentType "application/json; charset=utf-8" `
        -Body        ([System.Text.Encoding]::UTF8.GetBytes($sendBody))
} catch {
    Send-Deny "[Hook 오류] Telegram 메시지 전송 실패: $_"
}

if (-not $sendResp.ok) {
    Send-Deny "[Hook 오류] Telegram API 응답 오류: $($sendResp.description)"
}

# 전송된 메시지 ID (나중에 버튼 제거 시 사용)
$sentMsgId = $sendResp.result.message_id

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 5. getUpdates 폴링 — 버튼 클릭 대기 (최대 45초)
# ─────────────────────────────────────────────────────────────────────────────
# Webhook 대신 getUpdates 를 반복 호출합니다.
# allowed_updates 에 "callback_query" 만 지정하여 버튼 클릭 이벤트만 수신합니다.
#
# [Long Polling 이란?]
#   timeout 매개변수를 주면 서버가 새 이벤트가 올 때까지 최대 timeout초 대기 후 응답합니다.
#   이를 반복하면 거의 실시간으로 이벤트를 수신할 수 있습니다.

$baseUrl      = "https://api.telegram.org/bot$BOT_TOKEN"
$MAX_WAIT_SEC = 45   # 최대 대기 시간 (초) — 이 시간 내에 버튼 클릭이 없으면 거절 처리
$LONG_POLL    = 5    # 한 번의 long-poll 요청 대기 시간 (초)
$deadline     = (Get-Date).AddSeconds($MAX_WAIT_SEC)

# ── offset 초기화: 이미 쌓여 있는 오래된 update 는 무시합니다. ──────────────
# offset=-1 로 가장 최근 update 1개만 가져온 뒤, 그 update_id+1 을 다음 offset 으로 설정
$initBody = @{
    offset          = -1
    limit           = 1
    allowed_updates = @("callback_query")
} | ConvertTo-Json -Compress

try {
    $initResp = Invoke-RestMethod `
        -Uri         "$baseUrl/getUpdates" `
        -Method      Post `
        -ContentType "application/json; charset=utf-8" `
        -Body        ([System.Text.Encoding]::UTF8.GetBytes($initBody))

    if ($initResp.ok -and $initResp.result.Count -gt 0) {
        # 마지막 update_id + 1 부터 읽으면 이전 클릭은 모두 건너뜁니다.
        $nextOffset = $initResp.result[-1].update_id + 1
    } else {
        $nextOffset = 0
    }
} catch {
    $nextOffset = 0
}

$decision = "timeout"   # 기본값: 시간 초과 시 거절

:pollLoop while ((Get-Date) -lt $deadline) {

    # 남은 시간 계산
    $remaining = [int](($deadline - (Get-Date)).TotalSeconds)
    if ($remaining -le 0) { break }

    # 한 번의 long-poll 대기 시간이 남은 시간을 초과하지 않도록 조정
    $waitSecs = [Math]::Min($LONG_POLL, $remaining)

    $pollBody = @{
        offset          = $nextOffset
        timeout         = $waitSecs          # 서버 side 대기 시간 (초)
        allowed_updates = @("callback_query") # 버튼 클릭 이벤트만 수신
    } | ConvertTo-Json -Compress

    try {
        # TimeoutSec: 네트워크 레벨 타임아웃 (서버 timeout + 여유 5초)
        $pollResp = Invoke-RestMethod `
            -Uri         "$baseUrl/getUpdates" `
            -Method      Post `
            -ContentType "application/json; charset=utf-8" `
            -Body        ([System.Text.Encoding]::UTF8.GetBytes($pollBody)) `
            -TimeoutSec  ($waitSecs + 5)
    } catch {
        # 네트워크 오류 시 1초 쉬고 재시도
        Start-Sleep -Seconds 1
        continue
    }

    if (-not $pollResp.ok) { continue }

    foreach ($update in $pollResp.result) {
        # 다음 폴링 시 이 update 를 다시 받지 않도록 offset 을 update_id+1 로 설정
        $nextOffset = $update.update_id + 1

        # callback_query 가 없는 update (일반 메시지 등) 는 건너뜀
        $cq = $update.callback_query
        if ($null -eq $cq) { continue }

        $cbData   = $cq.data                    # 버튼의 callback_data
        $cbChatId = "$($cq.message.chat.id)"    # 버튼이 눌린 채팅 ID

        # ── nonce 검사: 이 요청과 관련 없는 다른 버튼 클릭은 무시 ──────────────
        if ($cbData -ne $approveData -and $cbData -ne $denyData) { continue }

        # ── 보안: 허가된 chat_id 와 다른 사람이 누른 경우 거절 메시지 표시 ────
        if ($cbChatId -ne $ALLOWED_CHATID) {
            $unauthorizedBody = @{
                callback_query_id = $cq.id
                text              = "⛔ 이 버튼을 누를 권한이 없습니다."
                show_alert        = $true
            } | ConvertTo-Json -Compress
            try {
                Invoke-RestMethod `
                    -Uri         "$baseUrl/answerCallbackQuery" `
                    -Method      Post `
                    -ContentType "application/json; charset=utf-8" `
                    -Body        ([System.Text.Encoding]::UTF8.GetBytes($unauthorizedBody)) | Out-Null
            } catch {}
            continue   # 이 콜백은 무시하고 계속 대기
        }

        # ── 승인 또는 거절 결정 ───────────────────────────────────────────────
        if ($cbData -eq $approveData) {
            $decision    = "approve"
            $answerText  = "✅ 승인되었습니다. 명령을 실행합니다."
        } else {
            $decision    = "deny"
            $answerText  = "❌ 거절되었습니다. 명령을 차단합니다."
        }

        # answerCallbackQuery: 버튼 클릭 후 Telegram 클라이언트 로딩 스피너 제거 (필수)
        $answerBody = @{
            callback_query_id = $cq.id
            text              = $answerText
            show_alert        = $false
        } | ConvertTo-Json -Compress
        try {
            Invoke-RestMethod `
                -Uri         "$baseUrl/answerCallbackQuery" `
                -Method      Post `
                -ContentType "application/json; charset=utf-8" `
                -Body        ([System.Text.Encoding]::UTF8.GetBytes($answerBody)) | Out-Null
        } catch {}

        break pollLoop   # 결정됐으면 폴링 루프 탈출
    }
}

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 6. 원본 메시지 버튼 제거 (결과 확정 후 클릭 방지)
# ─────────────────────────────────────────────────────────────────────────────
# editMessageReplyMarkup 으로 버튼을 빈 키보드로 교체하여 중복 클릭을 막습니다.

$editBody = @{
    chat_id      = $ALLOWED_CHATID
    message_id   = $sentMsgId
    reply_markup = @{ inline_keyboard = @() }   # 빈 배열 = 버튼 모두 제거
} | ConvertTo-Json -Depth 3 -Compress
try {
    Invoke-RestMethod `
        -Uri         "$baseUrl/editMessageReplyMarkup" `
        -Method      Post `
        -ContentType "application/json; charset=utf-8" `
        -Body        ([System.Text.Encoding]::UTF8.GetBytes($editBody)) | Out-Null
} catch {}

# ─────────────────────────────────────────────────────────────────────────────
# 섹션 7. 최종 결과 반환
# ─────────────────────────────────────────────────────────────────────────────
switch ($decision) {
    "approve" {
        Send-Allow
    }
    "deny" {
        Send-Deny "사용자가 Telegram에서 '거절' 버튼을 눌렀습니다."
    }
    "timeout" {
        Send-Deny "45초 내에 응답이 없어 기본값(거절)으로 처리되었습니다."
    }
    default {
        Send-Deny "알 수 없는 결정 상태: $decision"
    }
}
