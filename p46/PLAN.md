# 학습자 할 일 정리 웹앱 구현 계획

> **에이전트 실행 시:** `superpowers:subagent-driven-development` 또는 `superpowers:executing-plans` 스킬을 사용해 태스크 단위로 구현한다.

**Goal:** 학습자가 오늘 할 일을 입력하면 우선순위와 소요 시간을 함께 저장하고, 우선순위 순으로 정렬해서 보여주는 단일 HTML 파일 웹앱을 만든다.

**Architecture:** HTML·CSS·JS를 하나의 `index.html` 파일에 담는다. 데이터는 브라우저 `localStorage`에 JSON으로 저장해 새로고침 후에도 유지된다. 서버·빌드 도구 없이 파일을 더블클릭하면 바로 실행된다.

**Tech Stack:** HTML5, CSS3, Vanilla JavaScript (ES6), localStorage API

---

## 1. 목표

브라우저에서 파일을 직접 열어 사용할 수 있는 할 일 정리 도구를 만든다.
- 할 일 이름, 우선순위(높음/보통/낮음), 예상 소요 시간을 입력한다.
- 입력하면 목록이 우선순위 순으로 자동 정렬된다.
- 새로고침해도 목록이 사라지지 않는다.
- 항목을 개별 삭제하거나 전체 초기화할 수 있다.

---

## 2. 만들 파일

| 파일 | 역할 |
|------|------|
| `index.html` | 앱 전체 (HTML 구조 + CSS 스타일 + JS 동작) |
| `README.md` | 실행 방법, 사용법 안내 |

`index.html` 내부 구조:
```
<head>
  <style> ... </style>   ← CSS 전체
</head>
<body>
  입력 폼
  할 일 목록
  <script> ... </script> ← JS 전체
</body>
```

---

## 3. 구현 순서

### Task 1: HTML 뼈대 만들기 (~10분)

**파일:** `index.html` 새로 만들기

- [ ] `index.html` 파일을 만들고 아래 구조를 작성한다.

```html
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>오늘의 할 일</title>
</head>
<body>
  <h1>오늘의 할 일</h1>

  <form id="todo-form">
    <input type="text" id="task-input" placeholder="할 일을 입력하세요" maxlength="100" required>
    <select id="priority-select">
      <option value="high">높음</option>
      <option value="medium" selected>보통</option>
      <option value="low">낮음</option>
    </select>
    <input type="number" id="time-input" placeholder="소요 시간(분)" min="1" max="480">
    <button type="submit">추가</button>
  </form>

  <button id="clear-btn">전체 초기화</button>

  <ul id="todo-list"></ul>
</body>
</html>
```

- [ ] 브라우저에서 `index.html`을 열어 입력 폼과 버튼이 보이는지 확인한다.

---

### Task 2: CSS 스타일 입히기 (~10분)

**파일:** `index.html` — `<head>` 안에 `<style>` 추가

- [ ] `</head>` 바로 위에 아래 CSS를 붙여 넣는다.

```html
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }

  body {
    font-family: sans-serif;
    max-width: 600px;
    margin: 40px auto;
    padding: 0 16px;
  }

  h1 { margin-bottom: 24px; }

  #todo-form {
    display: flex;
    flex-wrap: wrap;
    gap: 8px;
    margin-bottom: 12px;
  }

  #task-input { flex: 1 1 200px; padding: 8px; font-size: 16px; }
  #priority-select, #time-input { padding: 8px; font-size: 16px; }
  #time-input { width: 120px; }
  button { padding: 8px 16px; font-size: 16px; cursor: pointer; }

  #clear-btn { margin-bottom: 24px; background: none; border: 1px solid #ccc; }

  #todo-list { list-style: none; }

  #todo-list li {
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 12px;
    margin-bottom: 8px;
    border-radius: 6px;
    background: #f5f5f5;
  }

  .badge {
    font-size: 12px;
    padding: 2px 8px;
    border-radius: 12px;
    white-space: nowrap;
  }
  .badge-high   { background: #ffcccc; color: #900; }
  .badge-medium { background: #fff3cc; color: #760; }
  .badge-low    { background: #d4edda; color: #155724; }

  .task-text { flex: 1; word-break: break-all; }

  .delete-btn {
    background: none;
    border: none;
    font-size: 18px;
    cursor: pointer;
    color: #999;
    padding: 0;
  }
</style>
```

- [ ] 브라우저를 새로고침해서 폼 스타일과 버튼 모양이 바뀌었는지 확인한다.
- [ ] 화면을 좁게 줄여봐서 입력 폼이 세로로 쌓이는지 확인한다. (모바일 대비)

---

### Task 3: 할 일 추가 기능 (~10분)

**파일:** `index.html` — `</body>` 바로 위에 `<script>` 추가

- [ ] `</body>` 바로 위에 아래 JS를 붙여 넣는다.

```html
<script>
  const PRIORITY_ORDER = { high: 1, medium: 2, low: 3 };
  const PRIORITY_LABEL = { high: '높음', medium: '보통', low: '낮음' };

  let todos = [];

  function renderList() {
    const list = document.getElementById('todo-list');
    const sorted = [...todos].sort(
      (a, b) => PRIORITY_ORDER[a.priority] - PRIORITY_ORDER[b.priority]
    );
    list.innerHTML = '';
    sorted.forEach((todo, idx) => {
      const li = document.createElement('li');
      li.innerHTML = `
        <span class="badge badge-${todo.priority}">${PRIORITY_LABEL[todo.priority]}</span>
        <span class="task-text">${escapeHtml(todo.task)}</span>
        <span>${todo.time ? todo.time + '분' : '-'}</span>
        <button class="delete-btn" data-id="${todo.id}" aria-label="삭제">✕</button>
      `;
      list.appendChild(li);
    });
  }

  function escapeHtml(str) {
    return str.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
  }

  document.getElementById('todo-form').addEventListener('submit', function(e) {
    e.preventDefault();
    const task = document.getElementById('task-input').value.trim();
    if (!task) return;
    const priority = document.getElementById('priority-select').value;
    const time = parseInt(document.getElementById('time-input').value) || 0;
    todos.push({ id: Date.now(), task, priority, time });
    saveTodos();
    renderList();
    this.reset();
    document.getElementById('task-input').focus();
  });

  document.getElementById('todo-list').addEventListener('click', function(e) {
    const btn = e.target.closest('.delete-btn');
    if (!btn) return;
    const id = Number(btn.dataset.id);
    todos = todos.filter(t => t.id !== id);
    saveTodos();
    renderList();
  });

  document.getElementById('clear-btn').addEventListener('click', function() {
    if (!confirm('전체 초기화할까요?')) return;
    todos = [];
    saveTodos();
    renderList();
  });

  function saveTodos() {
    localStorage.setItem('p46-todos', JSON.stringify(todos));
  }

  function loadTodos() {
    const data = localStorage.getItem('p46-todos');
    todos = data ? JSON.parse(data) : [];
  }

  loadTodos();
  renderList();
</script>
```

- [ ] 브라우저를 새로고침한다.
- [ ] 할 일을 입력하고 추가 버튼을 눌러 목록에 나타나는지 확인한다.
- [ ] 우선순위가 다른 항목을 2~3개 추가하고, 높음이 위에 오는지 확인한다.
- [ ] ✕ 버튼을 눌러 해당 항목만 삭제되는지 확인한다.

---

### Task 4: localStorage 저장 확인 (~5분)

**파일:** 코드 변경 없음 — 동작 검증만

- [ ] 할 일을 2~3개 추가한다.
- [ ] 브라우저 탭을 닫았다가 `index.html`을 다시 연다.
- [ ] 추가했던 항목이 그대로 남아 있는지 확인한다.
- [ ] 전체 초기화 버튼을 눌러 목록이 비워지는지 확인한다.

---

### Task 5: README.md 작성 (~10분)

**파일:** `README.md` 새로 만들기

- [ ] `README.md` 파일을 만들고 아래 내용을 작성한다.

```markdown
# 오늘의 할 일

학습자가 오늘 할 일을 입력하면 우선순위와 소요 시간을 정리해 주는 웹앱입니다.

## 실행 방법

1. 이 폴더에서 `index.html` 파일을 더블클릭한다.
2. 브라우저가 열리면 바로 사용할 수 있다.
3. 서버나 설치가 필요 없다.

## 사용 방법

1. 할 일 이름을 입력한다.
2. 우선순위를 고른다 (높음 / 보통 / 낮음).
3. 예상 소요 시간을 분 단위로 입력한다 (선택).
4. 추가 버튼을 누른다.
5. 목록이 우선순위 순으로 자동 정렬된다.
6. 새로고침해도 목록이 사라지지 않는다.
7. ✕ 버튼으로 항목을 삭제하거나, 전체 초기화 버튼으로 모두 지울 수 있다.

## 제약

- 로그인 없음
- 서버 없음
- 데이터는 이 브라우저에만 저장됨 (다른 기기와 공유 불가)
```

- [ ] `index.html`을 열어 README에 적힌 순서대로 직접 따라 해본다.

---

## 4. 제외할 기능

아래 기능은 이번 실습 범위에 포함하지 않는다.

| 기능 | 제외 이유 |
|------|-----------|
| 로그인 | 인증 구현이 복잡하고 실습 목표와 무관 |
| 외부 API | 제약 조건 위반, 네트워크 없이 실행 불가 |
| 데이터베이스 | 서버 없이 브라우저만으로 실행하는 앱에서 불필요 |
| 서버 배포 | 파일 열기만으로 실행되므로 불필요 |
| 음성 입력 | 브라우저 API 호환성 불안정, 실습 범위 초과 |
| 항목 편집(Edit) | 삭제 후 재입력으로 대체 가능 |
| 자동 우선순위 추론 | 외부 AI 없이 신뢰할 수 있는 품질 불가 |

---

## 5. 검증 방법

구현이 끝나면 아래 순서대로 직접 확인한다.

| # | 확인 항목 | 방법 |
|---|-----------|------|
| 1 | 입력한 항목이 목록에 보이는가 | 항목 추가 후 목록에 바로 나타나는지 확인 |
| 2 | 새로고침 후에도 유지되는가 | 추가 후 F5 → 항목이 남아 있어야 함 |
| 3 | 삭제·초기화가 되는가 | ✕ 버튼과 전체 초기화 버튼 각각 테스트 |
| 4 | 모바일에서 글자가 겹치지 않는가 | 개발자 도구(F12) → 모바일 아이콘 → 화면 너비 375px로 확인 |
| 5 | README에 실행 방법이 있는가 | README.md를 열어 직접 읽고 따라 해보기 |
| 6 | `<script>` 입력해도 화면이 깨지지 않는가 | 할 일 입력란에 `<script>alert(1)</script>` 입력 후 추가 → 텍스트로 표시되어야 함 |

---

## 6. 실패하면 줄일 범위

구현 중 막히면 아래 순서로 기능을 줄인다.

| 단계 | 줄이는 항목 | 대신 하는 것 |
|------|------------|-------------|
| 1단계 | localStorage 저장 제거 | 새로고침하면 초기화되는 것으로 허용 |
| 2단계 | 소요 시간 입력 제거 | 할 일 이름 + 우선순위 선택만 남김 |
| 3단계 | 우선순위 정렬 제거 | 입력 순서대로 단순 목록만 표시 |
| 최소 MVP | 할 일 입력 + 목록 표시 + 삭제만 | 스타일도 최소화 |
