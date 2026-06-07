# P42 · Telegram 승인 버튼 실습

Claude Code가 위험한 명령을 실행하기 전에 Telegram 메시지로 **승인 / 거절** 버튼을 보내고, 사용자의 선택 결과에 따라 명령 실행 여부를 결정하는 PreToolUse Hook 실습입니다.

---

## 동작 흐름

```
Claude Code가 Bash 명령 실행 시도
        │
        ▼
request-telegram-approval.ps1 실행 (stdin으로 JSON 수신)
        │
        ├─ 위험하지 않은 명령 → 즉시 {"permissionDecision":"allow"} 반환
        │
        └─ 위험한 명령 감지
                │
                ▼
        Telegram 승인 메시지 전송 (Inline Keyboard 포함)
                │
                ▼
        getUpdates 폴링 (최대 45초)
                │
                ├─ ✅ 승인 버튼 클릭 → {"permissionDecision":"allow"}
                ├─ ❌ 거절 버튼 클릭 → {"permissionDecision":"deny"}
                └─ 45초 타임아웃   → {"permissionDecision":"deny"}
```

---

## 파일 구조

```
p42/
├── .claude/
│   ├── hooks/
│   │   └── request-telegram-approval.ps1   # PreToolUse Hook 스크립트
│   └── settings.json                       # Hook 연결 설정
└── README.md
```

---

## 사전 준비

### 1. Telegram Bot 토큰 발급

1. Telegram에서 **@BotFather** 에게 `/newbot` 명령 전송
2. 봇 이름과 사용자명 설정 후 `HTTP API Token` 수령
3. 토큰을 아래 파일에 저장 (줄바꿈 없이 토큰만):

```powershell
# PowerShell 에서 실행
"123456789:ABCDefGhIJKlmNoPQRsTUVwxyz" | Set-Content "$env:USERPROFILE\.claude\tg_token.txt" -Encoding UTF8 -NoNewline
```

### 2. Chat ID 확인 및 저장

1. 발급한 봇과 Telegram에서 대화 시작 (`/start` 전송)
2. 아래 URL을 브라우저에서 열어 `result[0].message.from.id` 값 확인:
   ```
   https://api.telegram.org/bot<여기에_토큰>/getUpdates
   ```
3. Chat ID를 파일에 저장:

```powershell
"123456789" | Set-Content "$env:USERPROFILE\.claude\tg_chat_id.txt" -Encoding UTF8 -NoNewline
```

---

## 실제 삭제 없이 Hook 검증하는 방법

> **수업 안전 주의**: 실제 `rm -rf` 나 `del /f` 를 Claude에게 실행시키지 마세요.  
> 아래 두 가지 방법으로 실제 파일 삭제 없이 Hook 동작을 검증할 수 있습니다.

---

### 방법 A: stdin JSON 직접 파이프 (가장 안전 — 추천)

PowerShell 터미널에서 아래 명령을 실행합니다.  
실제 명령은 전혀 실행되지 않고 Hook 스크립트만 테스트됩니다.

```powershell
# p42 폴더로 이동
cd C:\Users\Administrator\Downloads\claude\p42

# 위험한 명령어 JSON을 stdin 으로 전달
'{"tool_name":"Bash","tool_input":{"command":"rm -rf /tmp/test_dir"}}' |
    powershell.exe -NoProfile -ExecutionPolicy Bypass `
        -File .\.claude\hooks\request-telegram-approval.ps1
```

**예상 결과:**
- Telegram에 승인 요청 메시지와 버튼이 도착합니다.
- `✅ 승인` 버튼 클릭 시 터미널에 `{"permissionDecision":"allow"}` 출력
- `❌ 거절` 버튼 클릭 시 터미널에 `{"permissionDecision":"deny","permissionDecisionReason":"..."}` 출력
- 45초 무응답 시 자동으로 `deny` 출력

---

### 방법 B: 무해한 명령에 패턴 키워드 포함 (echo 활용)

Claude Code 채팅창에서 아래처럼 요청합니다.  
`echo` 는 안전하지만 명령 문자열에 위험 패턴이 들어 있어 Hook이 발동됩니다.

```
echo 명령어 테스트: rm -rf /tmp/nothing 처럼 보이는 문자열 출력
```

> Hook은 `rm -rf` 패턴을 감지해 Telegram 승인을 요청하지만,  
> 실제 삭제는 `echo` 가 문자열을 출력할 뿐이므로 파일 시스템에 영향 없습니다.

---

### 방법 C: 위험하지 않은 명령으로 "즉시 허용" 경로 확인

```powershell
'{"tool_name":"Bash","tool_input":{"command":"ls -la"}}' |
    powershell.exe -NoProfile -ExecutionPolicy Bypass `
        -File .\.claude\hooks\request-telegram-approval.ps1
```

Telegram 메시지 없이 즉시 `{"permissionDecision":"allow"}` 가 출력되면 정상입니다.

---

## settings.json 설명

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",          // Bash 도구 호출 시 Hook 발동
        "hooks": [
          {
            "type": "command",
            "command": "powershell.exe -NoProfile -ExecutionPolicy Bypass -File .claude\\hooks\\request-telegram-approval.ps1",
            "timeout": 60           // 60초 후 강제 종료 (스크립트 내 45초 + 여유 15초)
          }
        ]
      }
    ]
  }
}
```

- `timeout: 60` — VS Code에서 Hook이 응답 없이 장시간 멈춘 것처럼 보이지 않도록 60초 제한 설정
- 스크립트 내부 폴링은 최대 45초이므로 timeout 이전에 항상 결과를 반환합니다.

---

## 위험 패턴 목록

스크립트가 감지하는 패턴 카테고리:

| 카테고리 | 예시 |
|---|---|
| Linux/macOS 삭제 | `rm -rf`, `rm -fr` |
| Windows CMD 삭제 | `del /f`, `rd /s`, `rmdir /s` |
| PowerShell 삭제 | `Remove-Item -Recurse`, `Remove-Item -Force` |
| 디스크 초기화 | `Format-Volume`, `Clear-Disk`, `diskpart` |
| SQL 삭제 | `DROP TABLE`, `DROP DATABASE`, `TRUNCATE TABLE` |
| Git 위험 작업 | `git push --force`, `git reset --hard`, `git clean -f` |
| 원격 스크립트 실행 | `curl ... \| sh`, `iwr ... \| iex` |
| 강제 프로세스 종료 | `Stop-Process -Force`, `taskkill /f` |

패턴 추가는 스크립트의 `$dangerPatterns` 배열에 정규식을 추가하면 됩니다.

---

## 보안 고려 사항

- **chat_id 검증**: 버튼을 누른 사용자의 chat_id 가 `tg_chat_id.txt` 와 다르면 거절합니다.
- **nonce**: 5자리 난수를 callback_data 에 포함시켜 오래된 버튼이나 다른 요청의 버튼을 구분합니다.
- **타임아웃 기본값 거절**: 응답이 없으면 거절 처리하여 `fail-safe` 방향으로 동작합니다.
- **버튼 자동 제거**: 결정 후 `editMessageReplyMarkup` 으로 버튼을 제거하여 중복 클릭을 방지합니다.

---

## 트러블슈팅

| 증상 | 원인 | 해결 |
|---|---|---|
| `tg_token.txt 파일을 찾을 수 없습니다` | 파일이 없거나 경로 다름 | `%USERPROFILE%\.claude\` 에 파일 생성 |
| Telegram 메시지가 안 옴 | 봇과 대화를 시작하지 않음 | 봇에게 `/start` 전송 후 재시도 |
| 버튼 클릭해도 응답 없음 | chat_id 불일치 | `getUpdates` 로 정확한 chat_id 재확인 |
| Hook 이 발동 안 됨 | settings.json 위치 오류 | 프로젝트 루트의 `.claude/settings.json` 확인 |
| `ExecutionPolicy` 오류 | 스크립트 실행 차단 | 명령에 `-ExecutionPolicy Bypass` 포함 확인 |
