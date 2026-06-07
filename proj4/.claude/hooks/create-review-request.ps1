# ==============================================================
# create-review-request.ps1
# Claude Code Stop Hook — 점검 요청 기록 전용
#
# [하는 일]
#   · .claude/review-request.json  : 최신 Stop 이벤트 1건 저장
#   · .claude/logs/review-request.jsonl : 누적 이력 한 줄씩 추가
#
# [하지 않는 일]
#   · 소스 파일 수정 없음
#   · Claude Code 재실행 없음
#   · .env / 토큰 파일 읽기 없음
#
# 오류가 생겨도 Claude Code 종료를 막지 않도록 항상 exit 0 으로 끝냄
# ==============================================================

# ── 예상치 못한 오류가 나도 exit 0 으로 빠져나온다 ─────────────
trap { exit 0 }

# ── 1. 표준 입력에서 Hook JSON 읽기 ──────────────────────────
# Claude Code 는 Hook 실행 시 이벤트 정보를 표준 입력(stdin)으로 전달한다
$rawInput = $null
try {
    $rawInput  = [Console]::In.ReadToEnd()
    $hookData  = $rawInput | ConvertFrom-Json
} catch {
    # JSON 파싱 실패 시 빈 객체로 대체해 이후 처리를 계속한다
    $hookData = [PSCustomObject]@{}
}

# ── 2. 프로젝트 폴더명 결정 ───────────────────────────────────
# CLAUDE_PROJECT_DIR 환경 변수가 있으면 우선 사용, 없으면 현재 디렉터리
$projectDir  = if ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } `
               else { (Get-Location).Path }
$projectName = Split-Path -Leaf $projectDir

# ── 3. Hook 이벤트명 결정 ─────────────────────────────────────
# stdin JSON 에 hook_event_name 필드가 있으면 사용, 없으면 "Stop" 으로 고정
$hookEventName = if ($hookData.PSObject.Properties['hook_event_name']) {
    $hookData.hook_event_name
} else {
    "Stop"
}

# ── 4. 현재 시간 (UTC, ISO 8601) ─────────────────────────────
$timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

# ── 5. 저장 경로 설정 ─────────────────────────────────────────
$dotClaudeDir = Join-Path $projectDir ".claude"
$logsDir      = Join-Path $dotClaudeDir "logs"
$requestFile  = Join-Path $dotClaudeDir "review-request.json"
$logFile      = Join-Path $logsDir      "review-request.jsonl"

# ── 6. .claude/logs 폴더가 없으면 만든다 ─────────────────────
if (-not (Test-Path $logsDir)) {
    New-Item -ItemType Directory -Path $logsDir -Force | Out-Null
}

# ── 7. 기록할 데이터 구성 ─────────────────────────────────────
# 토큰, 비밀번호, .env 값은 절대 포함하지 않는다
$record = [ordered]@{
    timestamp    = $timestamp
    project_name = $projectName
    hook_event   = $hookEventName
    status       = "queued"
}

# ── 8. review-request.json 덮어쓰기 ──────────────────────────
# 항상 가장 최근 이벤트 1건만 유지한다
$record | ConvertTo-Json -Depth 3 |
    Set-Content -Path $requestFile -Encoding UTF8

# ── 9. review-request.jsonl 에 한 줄 추가 ────────────────────
# 줄당 JSON 1개 형식으로 전체 이력을 누적한다
($record | ConvertTo-Json -Compress) |
    Add-Content -Path $logFile -Encoding UTF8

# ── 10. 정상 종료 — Claude Code 흐름을 막지 않는다 ──────────
exit 0
