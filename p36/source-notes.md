# Claude Code 자동화 수업 핵심 정리

## Subagent는 역할을 분리한다

- Subagent는 하나의 큰 작업을 역할별로 나누어 독립적으로 처리하는 전문 에이전트다.
- 각 Subagent는 정해진 도구(tools)와 책임 범위만 가진다.
- 역할 분리 덕분에 한 Subagent의 실수가 전체 흐름에 미치는 영향을 줄일 수 있다.
- 예: 조사 전담 → 작성 전담 → 검토 전담으로 분리하면 각자의 역할이 명확해진다.

## Hook은 특정 이벤트 때 자동으로 실행된다

- Hook은 Claude Code 내부에서 특정 이벤트(도구 실행 전후, 세션 시작/종료 등)가 발생할 때 자동으로 실행되는 쉘 명령이다.
- 사람이 개입하지 않아도 반복 작업을 처리할 수 있다.
- 주요 이벤트 유형: `PreToolUse`, `PostToolUse`, `Stop`, `Notification`
- 설정 위치: `.claude/settings.json` 의 `hooks` 항목

## Telegram은 Hook 결과를 외부로 알릴 때 쓸 수 있다

- Hook에서 Telegram Bot API를 호출하면, Claude의 작업 완료 알림을 스마트폰으로 받을 수 있다.
- 흐름: 이벤트 발생 → Hook 실행 → curl로 Telegram API 호출 → 메시지 수신
- 활용 예: 긴 작업 완료 시 "REPORT.md 작성 완료" 메시지를 Telegram으로 전송

## 회사 구조로 보는 역할 분리

| 역할 | 담당 | 설명 |
|------|------|------|
| 팀장 | Claude (오케스트레이터) | 전체 흐름을 설계하고 Subagent에게 작업을 지시한다 |
| 실무 담당자 | research-staff, document-writer | 조사와 문서 작성 등 실제 작업을 수행한다 |
| QA 검토자 | qa-reviewer | 완성된 결과물을 검토하고 피드백을 제공한다 |

역할을 나누면 각자의 책임이 명확해지고, 품질 검증 단계를 자연스럽게 포함할 수 있다.
