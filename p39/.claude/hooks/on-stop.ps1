# =============================================================================
# on-stop.ps1 - Claude Code Stop Hook
# =============================================================================
# 역할:
#   Claude Code가 응답을 완료할 때마다 자동으로 실행되는 훅 스크립트입니다.
#   stdin으로 전달된 Hook 페이로드(JSON)를 읽고, 완료 시각과 메시지를
#   stop-events.log 파일에 기록합니다.
#
# 동작 순서:
#   1. Claude Code가 응답을 끝내면 이 스크립트를 실행합니다.
#   2. stdin에서 JSON 페이로드를 읽습니다 (session_id, stop_hook_active 등 포함).
#   3. 로그 파일에 타임스탬프와 완료 메시지를 추가합니다.
#
# 주의:
#   - exit 0으로 끝내야 Claude Code 종료를 막지 않습니다.
#   - 오류가 발생해도 Claude Code 실행에 영향을 주지 않습니다.
# =============================================================================

# --- 로그 파일 경로 계산 ---
# $PSScriptRoot : 이 스크립트가 위치한 폴더의 절대 경로
# 예) C:\Users\...\p39\.claude\hooks
# 로그는 .claude\logs\stop-events.log 에 저장합니다.
$logDir  = Join-Path $PSScriptRoot "..\logs"
$logFile = Join-Path $logDir "stop-events.log"

# logs 폴더가 없으면 자동 생성 (안전 장치)
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
}

# --- stdin에서 Hook 페이로드 읽기 ---
# Claude Code는 JSON 형식으로 훅 정보를 stdin에 전달합니다.
# 읽지 않아도 동작하지만, 향후 session_id 등을 활용할 수 있습니다.
try {
    $inputLines = @()
    while ($null -ne ($line = [Console]::In.ReadLine())) {
        $inputLines += $line
    }
    $payload = $inputLines -join "`n"
} catch {
    $payload = ""
}

# --- 타임스탬프 생성 ---
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# --- 로그 항목 작성 ---
# 기본 완료 메시지를 기록합니다.
$logEntry = "[$timestamp] Claude 작업 완료"

# 페이로드에서 session_id 추출 (있을 경우에만 추가)
if ($payload -ne "") {
    try {
        $json = $payload | ConvertFrom-Json
        if ($json.session_id) {
            $logEntry += " | session_id=$($json.session_id)"
        }
    } catch {
        # JSON 파싱 실패 시 무시하고 기본 메시지만 기록
    }
}

# --- 로그 파일에 추가 (Append) ---
# -Encoding utf8 : 한글이 깨지지 않도록 UTF-8로 저장
Add-Content -Path $logFile -Value $logEntry -Encoding utf8

# --- 항상 exit 0으로 종료 ---
# Stop Hook은 알림/기록용이므로 오류가 있어도 Claude Code를 막으면 안 됩니다.
exit 0
