# 김지수 / Jisu Kim — Portfolio

의료 AI에 관심있는 가천대학교 소프트웨어 전공 학부생 포트폴리오 사이트.

## 기술 스택 선택 이유

빌드 도구 없이 순수 HTML/CSS/JS로 구성했습니다.

- 5개 섹션 단일 페이지로 컴포넌트 재사용이 필요하지 않음
- GitHub Pages에서 파일 그대로 서빙 가능, 빌드 단계 불필요
- `package.json`은 GitHub Pages 배포(`gh-pages`) 스크립트 전용

---

## 로컬 확인 방법

빌드 도구가 없으므로 브라우저에서 바로 열 수 있습니다.

**방법 1 — 파일 직접 열기**
```
index.html 파일을 브라우저로 드래그하거나 더블클릭
```

**방법 2 — VS Code Live Server 확장**
1. VS Code에서 `Live Server` 확장 설치
2. `index.html` 열기 → 우하단 `Go Live` 클릭
3. `http://127.0.0.1:5500` 자동 열림

**방법 3 — Python 간이 서버**
```bash
cd p32
python -m http.server 3000
# http://localhost:3000 접속
```

---

## GitHub Pages 배포

### 1단계 — 의존성 설치

```bash
npm install
```

### 2단계 — .env 작성

`.env` 파일을 VS Code에서 열고 값을 입력합니다.

```env
GH_TOKEN=여기에_GitHub_Personal_Access_Token_입력
GITHUB_USERNAME=wltnid326
GITHUB_REPO=저장소_이름
```

GitHub Personal Access Token 발급:
`GitHub → Settings → Developer settings → Personal access tokens → Fine-grained tokens`
필요 권한: `Contents` (Read and write)

### 3단계 — 배포 실행

```bash
npm run deploy
```

`gh-pages` 브랜치에 사이트 파일을 자동 푸시합니다.

### 4단계 — GitHub Pages 활성화

`GitHub 저장소 → Settings → Pages → Branch: gh-pages` 선택 후 Save.

배포 URL: `https://wltnid326.github.io/저장소_이름`

---

## 환경 변수 정책

| 변수 | 설명 |
|------|------|
| `GH_TOKEN` | GitHub Personal Access Token. 배포 스크립트(Node.js)에서만 사용. `VITE_` 접두사 없음 → 브라우저 코드에 절대 노출되지 않음. |
| `GITHUB_USERNAME` | GitHub 사용자명 |
| `GITHUB_REPO` | 배포 대상 저장소 이름 |

### 주의사항

- `.env` 파일을 Git에 커밋하지 마세요 (`.gitignore`에 이미 포함됨)
- 토큰 값을 채팅창, 커밋 메시지, 코드 주석에 붙여넣지 마세요
- 토큰이 유출됐다면 즉시 GitHub에서 해당 토큰을 폐기(revoke)하고 재발급하세요

---

## 파일 구조

```
p32/
├── index.html        사이트 본문
├── style.css         스타일 (CSS 변수 기반 디자인 시스템)
├── script.js         최소 JS (네비게이션, 스크롤 애니메이션)
├── deploy.js         GitHub Pages 배포 스크립트 (Node.js 전용)
├── package.json      배포 의존성만 포함
├── .nojekyll         GitHub Pages Jekyll 비활성화
├── .env              로컬 전용 키 (Git 제외)
├── .env.example      키 이름만 포함하는 샘플
├── .gitignore
└── CLAUDE.md
```

---

## 커밋 전 체크리스트

- [ ] `git log --all -- .env` 결과가 비어 있는지 확인
- [ ] 코드 어디에도 실제 토큰 값이 없는지 확인
- [ ] 데스크톱(1280px)·모바일(375px) 레이아웃 확인
- [ ] GitHub/이메일 링크 클릭 테스트
