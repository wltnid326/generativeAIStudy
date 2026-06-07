# 조치 항목 목록

사람이 확인하고 적용할 항목입니다.
적용하려면 항목 번호를 말씀해 주세요. (예: "1번 항목 적용해줘")

| 번호 | 항목 | 위험도 | 설명 | 관련 파일 |
|---|---|---|---|---|
| 1 | PowerShell 실행 정책 우회 플래그 제거 | 중간 | `.claude/settings.json` 8행의 `-ExecutionPolicy Bypass` 플래그를 제거하고, 스크립트에 코드 서명을 적용하거나 시스템 실행 정책을 `RemoteSigned` 이상으로 설정합니다. 팀 공유 환경에서는 다른 구성원 시스템에도 동일 플래그가 적용되는지 확인이 필요합니다. | `.claude/settings.json:8` |
| 2 | README.md Hook 이벤트 명칭 수정 | 낮음 | `README.md` 19행의 "PostToolUse Hook" 설명을 실제 구현과 동일한 "Stop Hook"으로 수정합니다. 문서와 구현이 일치해야 신규 기여자가 혼란 없이 프로젝트를 이해할 수 있습니다. | `README.md:19`, `.claude/settings.json:3` |
| 3 | trap 블록에 오류 로깅 추가 | 낮음 | `.claude/hooks/create-review-request.ps1` 18행의 `trap { exit 0 }` 블록이 오류를 무음으로 처리합니다. 오류 내용을 별도 로그 파일에 기록한 후 `exit 0`으로 종료하도록 수정합니다. "오류가 나도 Claude Code를 멈추지 않는다"는 요구사항과 오류 추적 불가 사이의 트레이드오프를 팀이 의도한 것인지 먼저 확인하세요. | `.claude/hooks/create-review-request.ps1:18` |
| 4 | 환경 변수 경로 검증 추가 | 낮음 | `.claude/hooks/create-review-request.ps1` 33행에서 `$env:CLAUDE_PROJECT_DIR` 값을 사용하기 전에 `Test-Path`로 해당 경로가 실제 존재하는 디렉터리인지 검증하는 코드를 추가합니다. 해당 환경 변수가 다른 프로세스나 사용자에 의해 설정될 수 있는 환경인지 먼저 확인하세요. | `.claude/hooks/create-review-request.ps1:33` |
| 5 | 로그 파일 접근 권한 및 보존 정책 설정 | 낮음 | `.claude/logs/review-request.jsonl`의 접근 권한을 최소화하고, 스크립트에 최대 보존 크기 또는 기간 정책을 추가합니다. 이 프로젝트가 Git 저장소로 관리될 경우 `.gitignore`에 `.claude/logs/` 항목을 추가해야 합니다. | `.claude/logs/review-request.jsonl` |
| 6 | README.md 예정 폴더 항목 업데이트 | 낮음 | `README.md`에 `scripts/`, `reports/` 폴더가 "예정"으로 기재되어 있습니다. 실제 생성 여부에 맞게 문서를 갱신합니다. 폴더를 생성할 계획이 없다면 해당 설명을 삭제하거나 수정합니다. | `README.md` |
