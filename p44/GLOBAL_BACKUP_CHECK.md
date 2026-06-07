# Claude Code 전역 설정 백업 보고서

## 1. 원본 경로
`C:\Users\Administrator\.claude`

## 2. 백업 경로
`C:\Users\Administrator\.claude-backup-20260531-1331`

## 3. 백업 성공 여부
성공 (백업 일시: 2026-05-31 13:31)

## 4. 복구 안내
백업 폴더를 원본 위치에 덮어쓰면 됩니다.

```powershell
# 복구 명령 예시
Copy-Item -Path "C:\Users\Administrator\.claude-backup-20260531-1331" `
          -Destination "C:\Users\Administrator\.claude" `
          -Recurse -Force
```

> 복구 전 현재 `.claude` 폴더를 별도로 저장해두는 것을 권장합니다.
