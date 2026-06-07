# Mock Interview Subagents — 운영 가이드

## 파일 구조

```
.claude/agents/
├── README.md                   ← 이 파일
├── job-market-researcher.md    ← JD 후보 검색·비교
├── jd-analyst.md               ← JD 구조화 분석
├── interview-coach.md          ← 면접 질문·루브릭 생성
└── mock-interview-designer.md  ← Q&A 웹 앱 설계·구현
```

---

## Subagent 목록 확인 방법

Claude Code CLI에서 아래 명령으로 로드된 에이전트를 확인합니다:

```
/agents
```

에이전트 이름(예: `job-market-researcher`)을 직접 호출하려면:

```
use job-market-researcher to find backend JD from wanted.co.kr
```

또는 메인 Claude 세션에서 Agent 도구를 사용할 때 `subagent_type` 필드에 이름을 지정합니다.

---

## MCP 도구 확인 방법

현재 연결된 MCP 서버와 도구 목록을 보려면:

```
/mcp
```

MCP 서버가 없으면 `No MCP servers configured` 메시지가 표시됩니다.
MCP 추가 방법은 [공식 문서](https://code.claude.com/docs/en/mcp)를 참조하세요.

### MCP가 연결되면 할 수 있는 것

| MCP 서버 유형 | job-market-researcher에서 활용 방법 |
|--------------|--------------------------------------|
| Fetch MCP | 채용 사이트 URL 직접 크롤링 |
| Brave Search / Tavily | 키워드 기반 실시간 JD 검색 |
| Puppeteer | 동적 렌더링 페이지 스크래핑 |

MCP 서버가 추가되면 각 에이전트 파일의 frontmatter에 아래와 같이 추가하세요:

```yaml
mcpServers:
  - 서버이름   # /mcp 출력에서 확인한 이름 그대로 입력
```

---

## `skills` 필드에 대하여

### 현재 환경에서 지원되는 skills

| Skill 이름 | 지원 여부 | 사용 에이전트 |
|-----------|----------|--------------|
| `frontend-design` | **지원됨** | mock-interview-designer |
| `prompt-upgrade` | **미지원** (이 환경에 없음) | — |

### `prompt-upgrade` 미지원 — 본문 지침으로 대체하는 방법

`skills: [prompt-upgrade]` 필드는 인식되지 않으므로 **해당 줄을 삭제**하고,
에이전트 본문에 아래 섹션을 추가하면 동일한 효과를 얻을 수 있습니다:

```markdown
### 프롬프트 개선 지침
사용자의 요청이 모호하거나 정보가 부족하면:
1. 명확화 질문을 1~3개 먼저 던진 뒤 작업을 시작합니다.
2. 답변 초안을 작성한 후 "더 구체적으로 개선하려면 어떤 정보가 필요한가?"를
   스스로 자문하고 후속 질문을 제안합니다.
3. 최종 출력 전에 목적·대상·제약조건이 반영되었는지 점검합니다.
```

이 방식은 `prompt-upgrade` skill이 없어도 동일한 반복 개선 루프를 수행합니다.

---

## 권장 사용 순서 (파이프라인)

```
[1] job-market-researcher  →  JD_candidates.md
         ↓
[2] jd-analyst             →  JD_analysis.md
         ↓
[3] interview-coach        →  interview_questions.md
         ↓
[4] mock-interview-designer →  mock_interview_app.html
```

각 단계의 출력 파일이 다음 단계의 입력이 됩니다.
파일이 없으면 직접 내용을 붙여넣어도 됩니다.
