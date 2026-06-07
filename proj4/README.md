# 프로젝트 점검 보고 흐름

Day 5 · 프로젝트 4 실습

---

## 목표

큰 프로젝트 작업이 끝났을 때 점검 요청을 자동으로 기록하고, Subagent 팀이 상태를 조사해 리포트를 생성하며, Telegram으로 완료 알림만 전송한다. 실제 파일 수정은 사람이 승인한 항목만 반영한다.

---

## 전체 흐름

```
[작업 완료]
     │
     ▼
[PostToolUse Hook]
  · Claude가 특정 작업(예: 파일 저장, 빌드 완료)을 마치면 Hook이 실행됨
  · Hook은 점검 요청 메타데이터(타임스탬프, 작업 종류)를 reports/ 폴더에 JSON으로 기록만 함
  · 소스 파일 직접 수정 금지 / Claude Code 재귀 실행 금지
     │
     ▼
[Subagent — 상태 조사]
  · 사람이 직접 실행하거나 Claude에게 "점검 보고서 만들어줘"라고 요청
  · 여러 Subagent가 병렬로 코드·의존성·보안·테스트 상태를 조사
  · 각 Subagent의 결과를 취합해 reports/report-{timestamp}.md 생성
     │
     ▼
[Telegram 알림]
  · "리포트가 생성됨 + 파일 경로 + 요약 한 줄"만 전송
  · 토큰, 비밀번호, .env 값, 사용자 입력 전문 전송 금지
     │
     ▼
[사람의 승인]
  · 리포트를 보고 수정이 필요한 항목을 직접 선택
  · 승인된 항목만 실제 파일에 반영
```

---

## 구성 요소 (예정)

| 구성 요소 | 역할 | 파일 위치 |
|---|---|---|
| PostToolUse Hook | 작업 완료 시 점검 요청 기록 | `.claude/hooks/` |
| Subagent 조사단 | 코드·의존성·보안·테스트 병렬 조사 | `agents/` |
| 리포트 생성기 | 조사 결과 취합 → Markdown 리포트 | `agents/` |
| Telegram 알림 스크립트 | 리포트 생성 완료 알림 전송 | `scripts/` |
| 승인 워크플로 | 사람이 수정 항목 선택 후 적용 | 수동 또는 `scripts/` |

---

## 설계 원칙

1. **Hook은 기록만 한다** — 소스 파일 수정이나 Claude Code 재귀 실행 없이 JSON 로그만 남긴다.
2. **Telegram은 요약만 전달한다** — 민감 정보(토큰, 비밀번호, .env 값, 사용자 입력 전문)는 절대 포함하지 않는다.
3. **수정은 사람이 결정한다** — 자동 수정 없이, 승인된 항목만 반영한다.
4. **Subagent는 독립적으로 조사한다** — 각 Subagent는 서로 간섭 없이 병렬로 작동하며, 취합은 별도 단계에서 수행한다.

---

## 디렉터리 구조

```
proj4/
├── README.md              # 이 파일
├── AGENTS.md              # Claude Code 행동 규칙
├── .claude/
│   ├── agents/            # Subagent 정의 파일 5개
│   │   ├── project-pm.md
│   │   ├── code-research-staff.md
│   │   ├── security-reviewer.md
│   │   ├── report-writer.md
│   │   └── qa-reviewer.md
│   └── hooks/             # PostToolUse Hook 스크립트 (예정)
├── scripts/               # Telegram 알림, 승인 적용 스크립트 (예정)
└── reports/               # 생성된 점검 리포트 저장 위치 (예정)
```

---

## Stop Hook — 점검 요청 자동 기록

### 이 Hook이 하는 일

Claude Code 대화가 끝날 때마다 아래 두 파일에 기록을 남깁니다.

| 파일 | 내용 |
|---|---|
| `.claude/review-request.json` | 가장 최근 종료 이벤트 1건 (덮어쓰기) |
| `.claude/logs/review-request.jsonl` | 모든 이벤트 누적 이력 (줄당 JSON 1개) |

기록되는 항목은 4가지입니다.

```json
{
  "timestamp":    "2026-05-30T10:00:00Z",
  "project_name": "proj4",
  "hook_event":   "Stop",
  "status":       "queued"
}
```

### 이 Hook이 하지 않는 일

| 금지 행동 | 이유 |
|---|---|
| 소스 파일 수정 | Hook은 기록 전용, 코드 변경은 사람이 승인 후 반영 |
| Claude Code 재실행 | 무한 루프 방지 |
| `.env` · 토큰 파일 읽기 | 민감 정보 유출 방지 |
| 오류 시 종료 코드 1 반환 | `exit 0` 고정으로 Claude Code 흐름을 막지 않음 |

### 동작 원리 (초보자용)

```
1. 여러분이 Claude Code와 대화를 마침
          │
          ▼
2. Claude Code가 "Stop" 이벤트를 감지
          │
          ▼
3. settings.json 에 등록된 Hook 스크립트 실행
   → create-review-request.ps1 이 자동으로 실행됨
          │
          ▼
4. 스크립트가 .claude/ 폴더 안에 JSON 파일 2개를 기록
   → .claude/review-request.json     (최신 1건)
   → .claude/logs/review-request.jsonl  (전체 이력)
          │
          ▼
5. 스크립트가 exit 0 으로 종료
   → Claude Code 는 정상적으로 계속 작동
```

### 파일이 생겼는지 확인하는 방법

Claude Code 대화를 한 번 끝낸 뒤 VS Code 탐색기에서 아래 경로를 확인합니다.

```
proj4/
└── .claude/
    ├── review-request.json       ← 이 파일이 생기면 성공
    └── logs/
        └── review-request.jsonl  ← 이 파일에 한 줄이 추가되면 성공
```

파일이 생기지 않을 때는 VS Code 터미널에서 아래 명령어로 직접 실행해 오류를 확인합니다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .claude\hooks\create-review-request.ps1
```

---

## SubagentStop Hook — Telegram 완료 알림

### 이 Hook이 하는 일

Subagent가 작업을 마칠 때마다 Telegram 으로 짧은 알림을 전송합니다.

**전송되는 내용 (3가지만)**

```
[점검 완료] proj4
완료 시각: 2026-05-31 10:00:00 (현지) / 2026-05-31T01:00:00Z (UTC)
확인할 파일:
  - reports/PROJECT_HEALTH_REPORT.md
  - reports/ACTION_ITEMS.md
```

**절대 전송하지 않는 것**

| 전송 금지 항목 | 이유 |
|---|---|
| 리포트 전문 | 메시지 길이 초과 및 정보 과다 |
| Bot Token | 토큰 탈취 방지 |
| chat_id 값 | 개인 식별 정보 보호 |
| `.env` 값 | 민감 정보 유출 방지 |

### 사전 준비 — 토큰 파일 2개 만들기

Claude Code 를 실행하는 Windows 사용자 계정의 홈 폴더에 파일 2개를 만듭니다.

```
%USERPROFILE%\
└── .claude\
    ├── tg_token.txt    ← Bot Token 한 줄 (예: 123456789:AABBcc...)
    └── tg_chat_id.txt  ← chat_id 한 줄   (예: -100123456789)
```

PowerShell 에서 파일을 만드는 방법입니다.

```powershell
# .claude 폴더 만들기 (이미 있으면 건너뜀)
New-Item -ItemType Directory -Path "$env:USERPROFILE\.claude" -Force | Out-Null

# Bot Token 저장 — 실제 토큰 값으로 교체하세요
"여기에_Bot_Token_붙여넣기" | Set-Content "$env:USERPROFILE\.claude\tg_token.txt" -Encoding UTF8

# chat_id 저장 — 실제 chat_id 값으로 교체하세요
"여기에_chat_id_붙여넣기" | Set-Content "$env:USERPROFILE\.claude\tg_chat_id.txt" -Encoding UTF8
```

> **주의**: 두 파일에는 값을 한 줄만 넣어야 합니다. 공백이나 줄바꿈이 있으면 API 호출이 실패합니다.

### Telegram 알림 동작 원리 (초보자용)

```
1. Subagent(예: report-writer)가 작업을 마침
          │
          ▼
2. Claude Code 가 "SubagentStop" 이벤트를 감지
          │
          ▼
3. settings.json 에 등록된 Hook 스크립트 실행
   → notify-review-complete.ps1 이 자동으로 실행됨
          │
          ▼
4. 스크립트가 %USERPROFILE%\.claude\ 에서 토큰과 chat_id 읽기
   → 파일이 없거나 비어 있으면 .claude/logs/notify-errors.log 에 오류 기록 후 종료
          │
          ▼
5. Telegram Bot API 로 짧은 메시지 전송
   → 성공하면 notify-errors.log 에 "전송 성공" 기록
   → 실패해도 Subagent 는 정상 종료 (exit 0 고정)
```

### 알림이 도착하는지 검증하는 방법

**방법 1 — PowerShell 에서 직접 실행**

VS Code 터미널에서 아래 명령어를 실행한 뒤 Telegram 을 확인합니다.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .claude\hooks\notify-review-complete.ps1
```

**방법 2 — 로그 파일 확인**

알림 전송 결과는 `.claude/logs/notify-errors.log` 에 기록됩니다.

```powershell
Get-Content ".claude\logs\notify-errors.log" -Tail 10
```

성공 시 아래와 같은 줄이 보입니다.

```
[2026-05-31T01:00:00Z] [notify-review-complete] Telegram 전송 성공. project=proj4
```

### 실패 시 확인할 항목

| 증상 | 원인 | 확인 방법 |
|---|---|---|
| 로그에 `tg_token.txt 파일을 찾을 수 없습니다` | 토큰 파일 미생성 | `Test-Path "$env:USERPROFILE\.claude\tg_token.txt"` 실행 |
| 로그에 `tg_chat_id.txt 파일을 찾을 수 없습니다` | chat_id 파일 미생성 | `Test-Path "$env:USERPROFILE\.claude\tg_chat_id.txt"` 실행 |
| 로그에 `전송 실패: (401)` | Bot Token 이 잘못됨 | BotFather 에서 토큰 재발급 후 `tg_token.txt` 업데이트 |
| 로그에 `전송 실패: (400)` | chat_id 형식 오류 | `@userinfobot` 에서 chat_id 재확인 후 `tg_chat_id.txt` 업데이트 |
| 로그에 아무것도 없음 | Hook 자체가 실행되지 않음 | `settings.json` 의 `SubagentStop` 항목과 파일 경로 확인 |
| 로그에 `전송 실패: TLS` | TLS 1.2 협상 실패 | Windows 업데이트 적용 또는 PowerShell 버전 확인 |

---

## MCP 문서 확인 루틴

Subagent가 라이브러리 사용법을 점검할 때는 아래 순서를 따릅니다.

### 처리 순서

```
[의존성 파일 존재 여부 확인]
  · package.json / requirements.txt / pyproject.toml 등을 먼저 읽어 버전 파악
     │
     ▼
[context7 MCP로 공식 문서 조회]
  · use context7 지시어로 해당 라이브러리의 공식 문서 fetch
  · 조회 결과 기반으로 사용법 판단 — 추측으로 단정 금지
     │
     ▼
[점검 항목 분류]
  · 문서 확인 항목: 공식 문서로 검증한 내용
  · 코드 스타일 점검 항목: 코드 자체 분석 내용
     │
     ▼
[리포트 작성]
  · 미확인 항목은 "추가 확인 필요"로 명시
  · MCP 미연결 시 학생에게 연결 상태 확인 안내 메시지 출력
```

### MCP 미연결 시 동작

context7 MCP가 연결되어 있지 않으면 추측 답변 대신 학생에게 아래를 안내합니다.

> "라이브러리 공식 문서 확인을 위해 context7 MCP 연결이 필요합니다.  
> Claude Code 설정에서 MCP 연결 상태를 확인해 주세요."

미확인 항목은 리포트에 다음 형식으로 표시합니다.

```
- 항목: [확인하지 못한 내용]
- 상태: 추가 확인 필요
- 사유: MCP 미연결 또는 문서 조회 실패
```

---

## Subagent 등록 확인 방법

Subagent 파일을 만든 뒤 `/agents` 명령어로 등록 여부를 확인합니다.

**확인 순서**

1. Claude Code 채팅창에 `/agents` 를 입력합니다.
2. 아래 5개가 목록에 보이면 정상입니다.
   - `project-pm`
   - `code-research-staff`
   - `security-reviewer`
   - `report-writer`
   - `qa-reviewer`

**목록에 보이지 않을 때**

- Claude Code 대화창을 닫고 새 대화를 시작합니다.
- 그래도 안 보이면 VS Code에서 **Ctrl + Shift + P → Developer: Reload Window** 를 실행합니다.
- Reload 후 `/agents` 를 다시 입력해 확인합니다.
