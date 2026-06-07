# P41 — Telegram Stop Hook

Claude Code가 응답을 완료할 때마다 Telegram으로 알림을 보내는 Stop Hook 구성입니다.

---

## 파일 구조

```
p41/
├── .claude/
│   ├── settings.json                   # Stop Hook 등록
│   └── hooks/
│       └── send-telegram-on-stop.ps1   # 알림 전송 스크립트
└── README.md
```

---

## 사전 준비 — 인증 파일 저장

토큰과 chat_id는 **프로젝트 폴더 밖**의 개인 폴더에 저장합니다.

### 1. Bot Token 저장

```powershell
"여기에_실제_토큰_붙여넣기" | Out-File "$env:USERPROFILE\.claude\tg_token.txt" -Encoding utf8 -NoNewline
```

### 2. chat_id 저장

chat_id 확인 방법을 모른다면 아래 절차를 따르세요.

```powershell
# 1) webhook 제거 (getUpdates 사용 전 필수)
$TOKEN = (Get-Content "$env:USERPROFILE\.claude\tg_token.txt" -Raw).Trim()
Invoke-RestMethod -Uri "https://api.telegram.org/bot$TOKEN/deleteWebhook"

# 2) 봇에게 아무 메시지나 전송 (Telegram 앱에서 직접)

# 3) chat_id 확인
$r = Invoke-RestMethod -Uri "https://api.telegram.org/bot$TOKEN/getUpdates"
$r.result | ForEach-Object { Write-Host "chat_id: $($_.message.chat.id)" }
```

확인한 chat_id를 저장합니다.

```powershell
"여기에_chat_id_붙여넣기" | Out-File "$env:USERPROFILE\.claude\tg_chat_id.txt" -Encoding utf8 -NoNewline
```

### 3. 저장 확인

```powershell
(Get-Content "$env:USERPROFILE\.claude\tg_token.txt" -Raw).Trim()
(Get-Content "$env:USERPROFILE\.claude\tg_chat_id.txt" -Raw).Trim()
```

---

## 동작 방식

1. Claude Code가 응답을 완료하면 `Stop` 이벤트가 발생합니다.
2. `.claude/settings.json`에 등록된 hook 명령이 실행됩니다.
3. `send-telegram-on-stop.ps1`이 토큰과 chat_id를 개인 폴더에서 읽습니다.
4. Telegram Bot API의 `sendMessage`를 호출해 아래 형식의 메시지를 전송합니다.

```
Claude 작업 완료

프로젝트 : p41
완료 시간 : 2026-05-30 14:23:05
```

---

## 오류 처리

| 상황 | 동작 |
|------|------|
| 토큰 파일 없음 | 안내 메시지 출력 후 `exit 0` |
| chat_id 파일 없음 | 안내 메시지 출력 후 `exit 0` |
| 네트워크 오류 | 오류 내용 출력 후 `exit 0` |
| Telegram API 오류 | 응답 내용 출력 후 `exit 0` |

> 어떤 오류가 발생해도 `exit 0`으로 종료하므로 Claude Code 동작에 영향을 주지 않습니다.

---

## 보안 주의사항

### 절대 Git에 올리면 안 되는 파일

```
tg_token.txt
tg_chat_id.txt
*.env
.env
.env.*
secrets.json
```

### 이 프로젝트의 인증 파일 저장 위치

```
%USERPROFILE%\.claude\tg_token.txt       ← Git 추적 범위 밖
%USERPROFILE%\.claude\tg_chat_id.txt     ← Git 추적 범위 밖
```

`.claude/` 디렉터리(프로젝트 안)에는 `settings.json`만 있으며, **토큰이나 chat_id는 포함되지 않습니다.**

### .gitignore 권장 항목

프로젝트 루트에 `.gitignore` 파일을 만들고 아래 내용을 추가하세요.
실수로 인증 파일을 프로젝트 폴더에 복사했을 때를 대비한 안전망입니다.

```gitignore
tg_token.txt
tg_chat_id.txt
*.env
.env
.env.*
secrets.json
*.pem
*.key
credentials.json
token.json
```

### Bot Token이 유출됐다면

1. [@BotFather](https://t.me/BotFather) 에서 `/revoke` 명령으로 즉시 토큰을 무효화합니다.
2. 새 토큰을 발급받아 `tg_token.txt`를 업데이트합니다.
3. GitHub에 이미 올라간 경우 커밋 히스토리에도 토큰이 남으므로 리포지토리 관리자에게 연락하세요.

---

## 참고

- [Telegram Bot API 공식 문서](https://core.telegram.org/bots/api)
- [Claude Code Hooks 문서](https://docs.anthropic.com/en/docs/claude-code/hooks)
