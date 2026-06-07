/* ================================================================
   MOCK INTERVIEW APP — app.js
   순수 Vanilla JS | localStorage 연동 | 외부 API 없음
   ================================================================ */

'use strict';

/* ================================================================
   1. 데이터 정의
   ================================================================ */

const QUESTIONS = [
  {
    id: 'T1',
    category: 'tech',
    categoryLabel: '기술',
    question: 'React의 useEffect 훅에서 의존성 배열(dependency array)의 역할을 설명하고, 빈 배열([])을 전달할 때와 아예 생략할 때의 동작 차이를 말해주세요.',
    intent: '리액트 렌더링 사이클과 사이드 이펙트 관리에 대한 이해도를 확인합니다. 실제 사용 경험을 바탕으로 설명할 수 있는지 봅니다.',
    keyPoints: [
      '의존성 배열이 변경될 때마다 effect가 실행됨',
      '빈 배열: 컴포넌트 마운트 시 1회만 실행 (componentDidMount 유사)',
      '생략: 매 렌더링마다 실행됨 (무한 루프 위험)',
      'cleanup 함수의 역할 (언마운트 시 정리)',
      '실제 프로젝트에서 겪은 의존성 관련 이슈 경험'
    ]
  },
  {
    id: 'T2',
    category: 'tech',
    categoryLabel: '기술',
    question: 'JavaScript 이벤트 루프(Event Loop)가 어떻게 동작하는지 설명하고, async/await와 Promise.then()을 실제로 어떻게 구분해서 사용하는지 말해주세요.',
    intent: 'JS 비동기 처리의 근본 원리를 이해하고 있는지, 그리고 실무에서 어떻게 적용하는지 파악합니다.',
    keyPoints: [
      'Call Stack, Microtask Queue, Macrotask Queue 구분',
      'Promise.then()은 microtask 큐에 등록됨',
      'async/await는 Promise의 문법적 설탕(syntactic sugar)',
      '가독성: async/await가 더 직관적인 경우',
      '병렬 처리: Promise.all() 활용 사례'
    ]
  },
  {
    id: 'T3',
    category: 'tech',
    categoryLabel: '기술',
    question: 'CSS Flexbox와 Grid의 차이를 설명하고, 각각 어떤 상황에서 사용하는 것이 적합한지 실제 예시와 함께 말해주세요.',
    intent: 'CSS 레이아웃에 대한 실용적 이해와 상황에 맞는 기술 선택 능력을 봅니다.',
    keyPoints: [
      'Flexbox: 1차원(행 또는 열) 레이아웃에 적합',
      'Grid: 2차원(행과 열 모두) 레이아웃에 적합',
      'Flexbox 실사용: 내비게이션 바, 버튼 그룹, 카드 내부 정렬',
      'Grid 실사용: 대시보드 레이아웃, 갤러리, 복잡한 페이지 구조',
      '혼용 전략: Grid로 큰 레이아웃, Flexbox로 세부 요소'
    ]
  },
  {
    id: 'T4',
    category: 'tech',
    categoryLabel: '기술',
    question: 'REST API 연동 시 에러 핸들링 전략에 대해 설명해주세요. 네트워크 오류, 4xx, 5xx 에러를 어떻게 구분하고 처리하나요?',
    intent: '실무에서 API 통신 시 발생하는 다양한 에러 상황에 대한 대처 능력과 사용자 경험 고려 여부를 확인합니다.',
    keyPoints: [
      'try-catch + response.ok 또는 상태코드 체크',
      '4xx: 클라이언트 오류 (401 인증, 403 권한, 404 없음, 422 유효성)',
      '5xx: 서버 오류 → 재시도 로직 또는 사용자 안내',
      '네트워크 오류: fetch 자체가 reject되는 경우 (오프라인 등)',
      '전역 에러 핸들러(인터셉터) 패턴',
      '사용자 친화적 에러 메시지 표시'
    ]
  },
  {
    id: 'T5',
    category: 'tech',
    categoryLabel: '기술',
    question: 'Git에서 merge와 rebase의 차이를 설명하고, 팀 프로젝트에서 어떤 브랜치 전략을 선택했고 그 이유는 무엇인지 말해주세요.',
    intent: '협업 도구에 대한 실용적 이해와 팀 상황에 맞는 전략 선택 능력, 의사결정 근거를 확인합니다.',
    keyPoints: [
      'merge: 히스토리 보존, 병합 커밋 생성 → 추적 용이',
      'rebase: 히스토리 선형화, 깔끔한 로그 → 공유 브랜치에서는 위험',
      'Git Flow / GitHub Flow / trunk-based 각 특징',
      '팀 규모와 배포 주기에 따른 전략 선택',
      '실제 경험: 충돌 해결, rebase 실수 복구 등'
    ]
  },
  {
    id: 'T6',
    category: 'tech',
    categoryLabel: '기술',
    question: 'TypeScript에서 interface와 type alias의 차이를 설명하고, 실제로 사용해본 경험이 있다면 어떤 상황에서 각각을 선택했는지 말해주세요. 경험이 없다면 알고 있는 내용과 학습 계획을 말해주세요.',
    intent: 'TypeScript에 대한 이해도와 학습 의지를 확인합니다. 경험 여부보다 정확한 개념 이해와 솔직한 태도를 봅니다.',
    keyPoints: [
      'interface: 선언 병합(declaration merging) 가능, 클래스 implements에 적합',
      'type alias: union/intersection 타입, 유틸리티 타입 표현에 유리',
      '실용적 구분: 객체 형태 → interface, 복잡한 타입 조합 → type',
      '경험이 없을 경우: 솔직히 인정 + 개념 설명 + 학습 계획',
      'JD의 TypeScript 우대 → 적극적 학습 의지 표현'
    ]
  },
  {
    id: 'P1',
    category: 'project',
    categoryLabel: '프로젝트',
    question: '가장 기억에 남는 React 프로젝트를 소개해주세요. 어떤 문제를 해결했고, 본인의 역할과 기여, 그리고 결과는 어떠했나요?',
    intent: 'STAR 구조(상황-과제-행동-결과)로 구체적인 경험을 끌어내려 합니다. 팀 기여도와 기술 역량을 함께 파악합니다.',
    keyPoints: [
      'S(Situation): 프로젝트 배경, 팀 구성, 기간',
      'T(Task): 본인이 담당한 구체적인 기능/문제',
      'A(Action): 어떤 기술을, 왜 그렇게 구현했는지',
      'R(Result): 정량적 성과(사용자 수, 성능 개선 %, 처리 시간 등)',
      '배운 점과 더 잘할 수 있었던 부분도 포함'
    ]
  },
  {
    id: 'P2',
    category: 'project',
    categoryLabel: '프로젝트',
    question: '컴포넌트를 설계할 때 재사용성과 유지보수성을 위해 어떤 점을 고민하나요? 실제 경험을 바탕으로 설명해주세요.',
    intent: '컴포넌트 설계 철학과 실용적 판단 능력을 확인합니다. 과도한 추상화 vs 필요한 분리를 어떻게 균형 잡는지 봅니다.',
    keyPoints: [
      'Single Responsibility: 하나의 컴포넌트가 하나의 역할',
      'Props 인터페이스 설계: 너무 많은 props는 리팩토링 신호',
      'Presentational vs Container 컴포넌트 분리',
      'Compound Component 패턴 또는 Custom Hook 분리',
      '실제 리팩토링 경험: 어떤 문제가 생겼고 어떻게 개선했는지'
    ]
  },
  {
    id: 'P3',
    category: 'project',
    categoryLabel: '프로젝트',
    question: '프로젝트에서 예상치 못한 버그나 성능 문제를 겪은 경험이 있나요? 어떤 과정으로 원인을 찾고 해결했는지 말해주세요.',
    intent: '디버깅 능력, 문제 해결 과정, 그리고 어려움에 대한 대처 방식을 확인합니다.',
    keyPoints: [
      '증상 재현 → 원인 가설 → 검증 → 수정 순서',
      'DevTools: Performance 탭, Network 탭, Profiler',
      '불필요한 리렌더링: React.memo, useMemo, useCallback 활용',
      '메모리 누수: 이벤트 리스너, 타이머 cleanup 누락',
      '해결 과정을 팀과 어떻게 공유했는지 (문서화, 코드 리뷰)'
    ]
  },
  {
    id: 'P4',
    category: 'project',
    categoryLabel: '프로젝트',
    question: 'REST API와 연동하면서 로딩 상태와 에러 상태 UI를 처리한 경험을 설명해주세요. 어떤 방식으로 구현했나요?',
    intent: 'API 연동 실무 경험과 UX에 대한 배려를 확인합니다. Loading skeleton, Error boundary, 재시도 UI 등의 패턴 인지도를 봅니다.',
    keyPoints: [
      '로딩 상태: spinner, skeleton UI, 버튼 비활성화',
      '에러 상태: 사용자 친화적 메시지 + 재시도 버튼',
      '커스텀 훅으로 로딩/에러 상태 추상화 (useFetch, useAsync)',
      'React Query / SWR 사용 경험 (있다면)',
      'Optimistic UI 패턴 인지 여부'
    ]
  },
  {
    id: 'C1',
    category: 'collab',
    categoryLabel: '협업/태도',
    question: '팀 프로젝트에서 기술적인 의견 충돌이 있었던 경험이 있나요? 어떻게 해결했는지 말해주세요.',
    intent: '협업 능력, 의사소통 방식, 갈등 해결 성숙도를 확인합니다. 자신의 주장을 관철하는 방식과 타협 능력을 봅니다.',
    keyPoints: [
      '구체적인 상황: 어떤 기술적 의견이 충돌했는지',
      '본인의 입장과 상대방의 입장을 균형 있게 서술',
      '해결 방법: 데이터/근거 기반 설득, 프로토타입 제작, 상위자 의견',
      '결과와 배운 점: 기술적 결정 + 관계 측면 모두',
      '겸손함: 내가 틀렸을 때도 솔직하게 인정'
    ]
  },
  {
    id: 'C2',
    category: 'collab',
    categoryLabel: '협업/태도',
    question: '쓰리빌리언은 희귀 유전 질환 진단을 위한 헬스케어 서비스를 만듭니다. 헬스케어 도메인에 얼마나 관심이 있고, 생소한 도메인을 어떻게 빠르게 학습하나요?',
    intent: '지원 동기의 진정성과 낯선 도메인에 대한 학습 능력 및 태도를 확인합니다.',
    keyPoints: [
      '3billion의 핵심 가치: 희귀병 환자에게 진단 기회 제공',
      '헬스케어 데이터의 특수성: 정확성, 보안, 사용자(의사/환자) 이해',
      '도메인 학습 방법: 도메인 전문가 인터뷰, 기존 제품 사용, 논문/문서 읽기',
      '개발자로서 의료 데이터 시각화에 기여할 수 있는 부분',
      '왜 이 회사의 미션이 개인적으로 의미 있는지'
    ]
  },
  {
    id: 'C3',
    category: 'collab',
    categoryLabel: '협업/태도',
    question: '스타트업 특성상 요구사항이 자주 바뀔 수 있습니다. 개발 중에 요구사항이 크게 변경된 경험이 있나요? 어떻게 대응했나요?',
    intent: '변화에 대한 유연성, 스트레스 대처 능력, 그리고 스타트업 문화 적합성을 확인합니다.',
    keyPoints: [
      '변경 사항을 어떻게 수용하고 재설계했는지 과정 설명',
      '사전 예방: 유연한 컴포넌트 설계, 추상화로 변경 비용 최소화',
      '우선순위 조율: PM/기획자와 커뮤니케이션',
      '스타트업의 빠른 변화를 기회로 보는 시각',
      '번아웃 없이 지속하기 위한 본인의 방법'
    ]
  },
  {
    id: 'R1',
    category: 'reverse',
    categoryLabel: '역질문',
    question: '[역질문] 신입 개발자의 온보딩은 어떻게 이루어지나요? 초기에 어떤 방식으로 성장을 지원해주시나요?',
    intent: '이 질문은 면접관에게 하는 역질문입니다. 회사의 온보딩 프로세스, 멘토링 제도, 초기 업무 배정 방식 등을 파악하세요.',
    keyPoints: [
      '온보딩 기간과 담당 멘토 존재 여부',
      '초기 태스크: 간단한 버그픽스 → 점진적 기능 개발 방식인지',
      '코드 리뷰 문화와 피드백 주기',
      '기술 스터디, 세미나, 컨퍼런스 지원 여부',
      '성장 지표와 승진/연봉 검토 주기'
    ]
  },
  {
    id: 'R2',
    category: 'reverse',
    categoryLabel: '역질문',
    question: '[역질문] 현재 프론트엔드 팀이 가장 크게 집중하고 있는 기술적 과제나 개선하려는 부분이 있다면 무엇인가요?',
    intent: '이 질문은 면접관에게 하는 역질문입니다. 팀의 현재 기술 수준, 도전 과제, 그리고 본인이 기여할 수 있는 포인트를 파악하세요.',
    keyPoints: [
      '성능 최적화 (번들 사이즈, 렌더링 성능)',
      '테스트 커버리지 확대 계획',
      '디자인 시스템 구축 또는 리팩토링',
      'TypeScript 마이그레이션 진행 상황',
      '모노레포, 마이크로 프론트엔드 도입 검토 여부'
    ]
  },
  {
    id: 'R3',
    category: 'reverse',
    categoryLabel: '역질문',
    question: '[역질문] 유전체 분석을 하는 개발팀과 의료 전문가(유전 상담사, 의사) 사이의 협업은 어떻게 이루어지나요?',
    intent: '이 질문은 면접관에게 하는 역질문입니다. 도메인 전문가와 개발자의 협업 구조, 요구사항 도출 방식, 의사결정 프로세스를 파악하세요.',
    keyPoints: [
      '기획/디자인 단계에서 의료 전문가 참여 방식',
      '의학 용어와 도메인 지식을 개발자가 어떻게 습득하는지',
      '프로토타입 검증 사이클',
      '의료 규제(개인정보보호, 의료기기 법규) 관련 개발 제약',
      '환자 데이터 시각화 UI에 대한 피드백 루프'
    ]
  }
];

const JOB_SITES = [
  {
    name: '원티드',
    url: 'https://www.wanted.co.kr/',
    tags: ['React', '신입', '프론트엔드'],
    icon: '원'
  },
  {
    name: '점핏',
    url: 'https://jumpit.saramin.co.kr/',
    tags: ['TypeScript', '신입', '프론트엔드'],
    icon: '점'
  },
  {
    name: '랠릿',
    url: 'https://www.rallit.com/',
    tags: ['신입 개발자', '프론트엔드 신입'],
    icon: '랠'
  },
  {
    name: '로켓펀치',
    url: 'https://www.rocketpunch.com/jobs',
    tags: ['풀스택', 'Node.js'],
    icon: '로'
  },
  {
    name: '프로그래머스',
    url: 'https://career.programmers.co.kr/job',
    tags: ['백엔드', '프론트엔드'],
    icon: '프'
  },
  {
    name: '사람인',
    url: 'https://www.saramin.co.kr/',
    tags: ['웹개발', 'Java 개발자'],
    icon: '사'
  },
  {
    name: '잡코리아',
    url: 'https://www.jobkorea.co.kr/',
    tags: ['IT 대기업', '게임 개발자'],
    icon: '잡'
  }
];

const JD_DATA = {
  company: '쓰리빌리언 (3billion)',
  position: '[신입/주니어급] 프론트엔드 개발자',
  meta: ['신입~5년', '정규직 (수습 3개월)', '서울 강남 선릉역'],
  url: 'https://jumpit.saramin.co.kr/position/41687627',
  required: ['React', 'JavaScript(ES6+)', 'HTML5/CSS3', 'Git'],
  preferred: ['TypeScript', 'Node.js', 'AWS', '상태관리 라이브러리', '테스트 코드'],
  tasks: [
    'React 기반 웹 애플리케이션 개발 및 유지보수',
    'REST API 설계 및 연동',
    '반응형 UI 구현 및 크로스브라우저 대응',
    'Git을 활용한 팀 협업 및 코드 리뷰',
    '헬스케어 데이터 시각화 기능 개발'
  ]
};

/* ================================================================
   2. 상태 관리
   ================================================================ */

const STATE = {
  currentView: 'jobs',      // 'jobs' | 'jd' | 'interview' | 'result'
  currentIndex: 0,           // 현재 질문 인덱스
  answers: {},               // { [questionId]: { text, timeElapsed } }
  timerSeconds: 0,
  timerInterval: null
};

const LS_KEY = 'mockInterview_answers';

/* ================================================================
   3. localStorage 연동
   ================================================================ */

function saveToStorage() {
  try {
    localStorage.setItem(LS_KEY, JSON.stringify(STATE.answers));
  } catch (e) {
    console.warn('localStorage 저장 실패:', e);
  }
}

function loadFromStorage() {
  try {
    const raw = localStorage.getItem(LS_KEY);
    if (raw) {
      STATE.answers = JSON.parse(raw);
    }
  } catch (e) {
    console.warn('localStorage 로드 실패:', e);
  }
}

function clearStorage() {
  try {
    localStorage.removeItem(LS_KEY);
  } catch (e) {
    console.warn('localStorage 삭제 실패:', e);
  }
}

/* ================================================================
   4. 화면 렌더링 유틸리티
   ================================================================ */

function getCategoryClass(category) {
  const map = {
    tech: 'badge-tech',
    project: 'badge-project',
    collab: 'badge-collab',
    reverse: 'badge-reverse'
  };
  return map[category] || 'badge-tech';
}

function formatTime(seconds) {
  const m = Math.floor(seconds / 60).toString().padStart(2, '0');
  const s = (seconds % 60).toString().padStart(2, '0');
  return `${m}:${s}`;
}

function getTimerClass(seconds) {
  if (seconds >= 300) return 'timer-danger';
  if (seconds >= 120) return 'timer-warn';
  return 'timer-normal';
}

function getAnsweredCount() {
  return QUESTIONS.filter(q => STATE.answers[q.id] && STATE.answers[q.id].text.trim()).length;
}

/* ================================================================
   5. 화면 전환
   ================================================================ */

function showView(viewName) {
  document.querySelectorAll('.view').forEach(v => v.classList.remove('active'));
  document.querySelectorAll('.nav-tab').forEach(t => t.classList.remove('active'));

  const viewEl = document.getElementById(`view-${viewName}`);
  const tabEl  = document.querySelector(`.nav-tab[data-view="${viewName}"]`);

  if (viewEl) viewEl.classList.add('active');
  if (tabEl)  tabEl.classList.add('active');

  STATE.currentView = viewName;

  // 뷰별 진입 처리
  if (viewName === 'interview') {
    renderInterviewView();
    startTimer();
    updateHeaderProgress();
  } else if (viewName === 'result') {
    stopTimer();
    renderResultView();
  } else {
    stopTimer();
  }

  // 스크롤 상단으로
  window.scrollTo({ top: 0, behavior: 'smooth' });
}

/* ================================================================
   6. 타이머
   ================================================================ */

function startTimer() {
  stopTimer();
  STATE.timerSeconds = 0;
  updateTimerDisplay();
  STATE.timerInterval = setInterval(() => {
    STATE.timerSeconds++;
    updateTimerDisplay();
  }, 1000);
}

function stopTimer() {
  if (STATE.timerInterval) {
    clearInterval(STATE.timerInterval);
    STATE.timerInterval = null;
  }
}

function updateTimerDisplay() {
  const el = document.getElementById('timer-display');
  if (!el) return;
  el.textContent = formatTime(STATE.timerSeconds);
  el.className = 'timer-display ' + getTimerClass(STATE.timerSeconds);
}

/* ================================================================
   7. 면접 진행 화면 렌더링
   ================================================================ */

function renderInterviewView() {
  const q = QUESTIONS[STATE.currentIndex];
  if (!q) return;

  // 진행률
  const total = QUESTIONS.length;
  const current = STATE.currentIndex + 1;
  const pct = Math.round((current / total) * 100);

  document.getElementById('progress-label').textContent = `${current} / ${total}`;
  document.getElementById('progress-fill').style.width = `${pct}%`;
  document.getElementById('progress-percent').textContent = `${pct}%`;

  // 카테고리 배지
  const catBadge = document.getElementById('question-category');
  catBadge.textContent = q.categoryLabel;
  catBadge.className = `badge badge-category ${getCategoryClass(q.category)}`;

  // 질문 ID
  document.getElementById('question-id').textContent = q.id;

  // 질문 본문
  document.getElementById('question-text').textContent = q.question;

  // 의도 내용
  document.getElementById('intent-content-text').textContent = q.intent;

  // 핵심 포인트
  const kpList = document.getElementById('keypoints-list');
  kpList.innerHTML = q.keyPoints.map(kp => `<li>${kp}</li>`).join('');

  // 토글 초기화 (닫힌 상태)
  ['intent-toggle', 'keypoints-toggle'].forEach(id => {
    const btn = document.getElementById(id);
    if (btn) btn.classList.remove('open');
  });
  ['intent-content', 'keypoints-content'].forEach(id => {
    const el = document.getElementById(id);
    if (el) el.classList.remove('open');
  });

  // 저장된 답변 복원
  const saved = STATE.answers[q.id];
  const textarea = document.getElementById('answer-textarea');
  textarea.value = saved ? saved.text : '';
  updateCharCount();

  // 저장 상태 숨기기
  hideSaveStatus();

  // 이전/다음 버튼 상태
  document.getElementById('btn-prev').disabled = false;
  document.getElementById('btn-next').textContent =
    STATE.currentIndex === QUESTIONS.length - 1 ? '결과 보기 →' : '다음 →';

  updateHeaderProgress();
}

function updateCharCount() {
  const textarea = document.getElementById('answer-textarea');
  const counter  = document.getElementById('char-count');
  if (textarea && counter) {
    counter.textContent = `${textarea.value.length}자`;
  }
}

function hideSaveStatus() {
  const el = document.getElementById('save-status');
  if (el) el.classList.remove('visible');
}

function showSaveStatus() {
  const el = document.getElementById('save-status');
  if (el) {
    el.classList.add('visible');
    setTimeout(() => el.classList.remove('visible'), 3000);
  }
}

function updateHeaderProgress() {
  const el = document.getElementById('header-progress');
  if (el && STATE.currentView === 'interview') {
    el.textContent = `${STATE.currentIndex + 1} / ${QUESTIONS.length}`;
  } else if (el) {
    el.textContent = '';
  }
}

/* ================================================================
   8. 토글 처리
   ================================================================ */

function setupToggle(btnId, contentId) {
  const btn     = document.getElementById(btnId);
  const content = document.getElementById(contentId);
  if (!btn || !content) return;

  btn.addEventListener('click', () => {
    const isOpen = btn.classList.contains('open');
    btn.classList.toggle('open', !isOpen);
    content.classList.toggle('open', !isOpen);
  });
}

/* ================================================================
   9. 답변 저장
   ================================================================ */

function saveCurrentAnswer() {
  const q = QUESTIONS[STATE.currentIndex];
  const text = document.getElementById('answer-textarea').value;

  STATE.answers[q.id] = {
    text: text,
    timeElapsed: STATE.timerSeconds
  };

  saveToStorage();
  showSaveStatus();
}

/* ================================================================
   10. 결과 화면 렌더링
   ================================================================ */

function renderResultView() {
  const answered = getAnsweredCount();
  const total    = QUESTIONS.length;

  // 통계
  document.getElementById('result-answered').textContent = answered;
  document.getElementById('result-total').textContent = total;

  // 완료 메시지
  const headline = document.getElementById('result-headline');
  if (answered === total) {
    headline.textContent = '모든 질문에 답변했습니다!';
  } else {
    headline.textContent = `${answered}개 질문에 답변했습니다`;
  }

  // 답변 리뷰 목록 렌더링
  const listEl = document.getElementById('review-list');
  listEl.innerHTML = QUESTIONS.map((q, i) => {
    const ans      = STATE.answers[q.id];
    const hasText  = ans && ans.text.trim();
    const catClass = getCategoryClass(q.category);

    return `
      <div class="review-item">
        <div class="review-item-header">
          <span class="review-item-id">${q.id}</span>
          <span class="badge badge-category ${catClass}" style="font-size:0.7rem;padding:2px 8px;">${q.categoryLabel}</span>
          <span class="review-item-q">${q.question}</span>
        </div>
        <div class="review-item-body">
          <div class="review-answer-label">내 답변</div>
          ${hasText
            ? `<div class="review-answer-text">${escapeHtml(ans.text)}</div>
               <div class="review-time">경과 시간: ${formatTime(ans.timeElapsed || 0)}</div>`
            : `<div class="review-answer-empty">(답변 없음)</div>`
          }
        </div>
      </div>
    `;
  }).join('');

  // 프롬프트 영역 초기화
  document.getElementById('prompt-output').classList.remove('visible');
  document.getElementById('copy-status').classList.remove('visible');
}

function escapeHtml(text) {
  const div = document.createElement('div');
  div.appendChild(document.createTextNode(text));
  return div.innerHTML;
}

/* ================================================================
   11. 피드백 프롬프트 생성
   ================================================================ */

function generatePrompt() {
  const lines = [];

  lines.push('나는 쓰리빌리언 [신입/주니어급] 프론트엔드 개발자 포지션 면접을 준비하고 있어.');
  lines.push('아래는 내가 모의 면접에서 작성한 답변들이야. 각 답변에 대해:');
  lines.push('1. 잘된 점 (구체적으로)');
  lines.push('2. 개선이 필요한 부분 (왜, 어떻게 고쳐야 하는지)');
  lines.push('3. 더 강력한 답변을 위한 한 줄 팁');
  lines.push('');
  lines.push('--- 답변 목록 ---');
  lines.push('');

  QUESTIONS.forEach(q => {
    const ans = STATE.answers[q.id];
    const ansText = (ans && ans.text.trim()) ? ans.text.trim() : '(답변 없음)';

    lines.push(`[${q.id}] [${q.categoryLabel}] 질문: ${q.question}`);
    lines.push(`내 답변: ${ansText}`);
    lines.push('');
  });

  return lines.join('\n');
}

function handleGeneratePrompt() {
  const prompt = generatePrompt();
  const textarea = document.getElementById('prompt-textarea');
  textarea.value = prompt;

  document.getElementById('prompt-output').classList.add('visible');
  textarea.scrollIntoView({ behavior: 'smooth', block: 'start' });
}

function handleCopyPrompt() {
  const textarea = document.getElementById('prompt-textarea');
  const copyStatus = document.getElementById('copy-status');

  // navigator.clipboard API 시도 (HTTPS / localhost / file://)
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(textarea.value)
      .then(() => {
        showCopySuccess(copyStatus);
      })
      .catch(() => {
        fallbackCopy(textarea, copyStatus);
      });
  } else {
    fallbackCopy(textarea, copyStatus);
  }
}

function fallbackCopy(textarea, statusEl) {
  textarea.select();
  textarea.setSelectionRange(0, 99999); // 모바일 대응
  try {
    document.execCommand('copy');
    showCopySuccess(statusEl);
  } catch (e) {
    alert('복사에 실패했습니다. 텍스트를 직접 선택하여 복사해주세요.');
  }
}

function showCopySuccess(statusEl) {
  statusEl.classList.add('visible');
  setTimeout(() => statusEl.classList.remove('visible'), 3000);
}

/* ================================================================
   12. 채용 사이트 렌더링
   ================================================================ */

function renderJobSites() {
  const container = document.getElementById('job-sites-grid');
  if (!container) return;

  container.innerHTML = JOB_SITES.map(site => `
    <a href="${site.url}" target="_blank" rel="noopener noreferrer" class="job-site-card">
      <div class="job-site-header">
        <span class="job-site-name">${site.name}</span>
        <div class="job-site-icon">${site.icon}</div>
      </div>
      <div class="job-site-url">${site.url}</div>
      <div class="job-site-tags">
        ${site.tags.map(t => `<span class="tag">${t}</span>`).join('')}
      </div>
      <div class="job-site-link-hint">
        <span>새 탭으로 열기</span>
        <span>↗</span>
      </div>
    </a>
  `).join('');
}

/* ================================================================
   13. JD 뷰 렌더링
   ================================================================ */

function renderJDView() {
  // JD 데이터는 HTML에 정적으로 포함되어 있으므로
  // 동적으로 배지 렌더링
  const reqContainer  = document.getElementById('jd-required-badges');
  const prefContainer = document.getElementById('jd-preferred-badges');
  const tasksList     = document.getElementById('jd-tasks-list');

  if (reqContainer) {
    reqContainer.innerHTML = JD_DATA.required
      .map(s => `<span class="badge badge-required">${s}</span>`)
      .join('');
  }

  if (prefContainer) {
    prefContainer.innerHTML = JD_DATA.preferred
      .map(s => `<span class="badge badge-preferred">${s}</span>`)
      .join('');
  }

  if (tasksList) {
    tasksList.innerHTML = JD_DATA.tasks
      .map(t => `<li>${t}</li>`)
      .join('');
  }
}

/* ================================================================
   14. 이벤트 바인딩
   ================================================================ */

function bindEvents() {
  // 탭 내비게이션
  document.querySelectorAll('.nav-tab').forEach(tab => {
    tab.addEventListener('click', () => {
      const view = tab.dataset.view;
      showView(view);
    });
  });

  // JD: 면접 시작 버튼
  const startBtn = document.getElementById('btn-start-interview');
  if (startBtn) {
    startBtn.addEventListener('click', () => {
      STATE.currentIndex = 0;
      showView('interview');
    });
  }

  // 면접: 토글
  setupToggle('intent-toggle', 'intent-content');
  setupToggle('keypoints-toggle', 'keypoints-content');

  // 면접: textarea 변경 시 글자 수 업데이트
  const textarea = document.getElementById('answer-textarea');
  if (textarea) {
    textarea.addEventListener('input', updateCharCount);
  }

  // 면접: 답변 저장
  const saveBtn = document.getElementById('btn-save');
  if (saveBtn) {
    saveBtn.addEventListener('click', saveCurrentAnswer);
  }

  // 면접: 이전
  const prevBtn = document.getElementById('btn-prev');
  if (prevBtn) {
    prevBtn.addEventListener('click', () => {
      saveCurrentAnswer();
      if (STATE.currentIndex > 0) {
        STATE.currentIndex--;
        renderInterviewView();
        startTimer();
      } else {
        showView('jd');
      }
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
  }

  // 면접: 다음
  const nextBtn = document.getElementById('btn-next');
  if (nextBtn) {
    nextBtn.addEventListener('click', () => {
      saveCurrentAnswer();
      if (STATE.currentIndex < QUESTIONS.length - 1) {
        STATE.currentIndex++;
        renderInterviewView();
        startTimer();
      } else {
        showView('result');
      }
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });
  }

  // 면접: 전체 초기화
  const resetBtn = document.getElementById('btn-reset');
  if (resetBtn) {
    resetBtn.addEventListener('click', () => {
      const confirmed = confirm(
        '모든 답변을 초기화하시겠습니까?\n이 작업은 되돌릴 수 없습니다.'
      );
      if (confirmed) {
        STATE.answers = {};
        STATE.currentIndex = 0;
        clearStorage();
        renderInterviewView();
        startTimer();
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }
    });
  }

  // 결과: 피드백 프롬프트 생성
  const genBtn = document.getElementById('btn-generate-prompt');
  if (genBtn) {
    genBtn.addEventListener('click', handleGeneratePrompt);
  }

  // 결과: 프롬프트 복사
  const copyBtn = document.getElementById('btn-copy-prompt');
  if (copyBtn) {
    copyBtn.addEventListener('click', handleCopyPrompt);
  }

  // 결과: 처음으로
  const homeBtn = document.getElementById('btn-go-home');
  if (homeBtn) {
    homeBtn.addEventListener('click', () => {
      showView('jobs');
    });
  }

  // 결과: 면접 다시 시작
  const retryBtn = document.getElementById('btn-retry');
  if (retryBtn) {
    retryBtn.addEventListener('click', () => {
      STATE.currentIndex = 0;
      showView('interview');
    });
  }
}

/* ================================================================
   15. 초기화 진입점
   ================================================================ */

function init() {
  loadFromStorage();
  renderJobSites();
  renderJDView();
  bindEvents();

  // 초기 화면
  showView('jobs');
}

document.addEventListener('DOMContentLoaded', init);
