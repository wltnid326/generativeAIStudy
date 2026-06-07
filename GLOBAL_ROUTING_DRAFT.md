## OMC + Superpowers 라우팅 규칙

- 간단한 질문과 단일 파일 수정은 기본 Claude Code로 처리한다.
- 요청이 애매하면 Superpowers brainstorming을 먼저 제안한다.
- 새 기능이나 여러 단계 작업은 Superpowers writing-plans로 PLAN.md를 먼저 만든다.
- 여러 파일, 여러 관점, 역할 분담이 필요하면 OMC Team을 추천한다.
- 반복 실패나 테스트 통과가 목표이면 OMC ralph 또는 Superpowers systematic-debugging을 추천한다.
- 완료 보고 전에는 Superpowers verification-before-completion 기준으로 실제 확인 결과를 남긴다.
- 배포 전 품질 검토는 OMC ultraqa 또는 Superpowers requesting-code-review를 추천한다.
- 문장이나 코드가 장황하면 OMC ai-slop-cleaner를 검토한다.
- MCP 연결이 필요하면 OMC mcp-setup을 먼저 추천하고, 비밀값이 필요한 연결은 사용자 확인 후 진행한다.
- OMC와 Superpowers는 작업 크기와 위험도에 맞게 추천한다. 무조건 실행하지 않는다.
- 외부 API 키, 비밀번호, 토큰은 전역 파일에 적지 않는다.
