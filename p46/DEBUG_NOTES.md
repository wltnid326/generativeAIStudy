# DEBUG_NOTES.md — 예상 오류 체크리스트

> 실제 오류가 발생하기 전에 읽는 사전 점검표입니다.
> 오류가 생기면 **수정부터 하지 말고** 아래 순서를 따르세요.
> 근거 없는 수정은 새로운 버그를 만듭니다.

---

## 오류 1. 빈 칸인데 목록에 추가됨

### 증상
할 일 입력란을 비운 채 추가 버튼을 누르면 빈 항목이 목록에 생긴다.

### 재현 방법
1. `index.html`을 브라우저에서 연다.
2. 입력란을 비운 채 추가 버튼을 클릭한다.
3. (또는 스페이스만 입력하고 추가를 클릭한다.)

### 먼저 확인할 곳
- `index.html` 내 `<script>` — `submit` 이벤트 핸들러

### 수정 전 확인할 증거

- [ ] `const task = document.getElementById('task-input').value.trim();` 줄이 있는가?
- [ ] 그 바로 아래 `if (!task) return;` 가드가 있는가?
- [ ] `<input type="text" ... required>` 속성이 있는가?

증거가 모두 있는데도 빈 항목이 추가된다면 → `e.preventDefault()` 가 `submit` 핸들러 맨 앞에 있는지 확인한다.

### 그래도 안 되면
빈 입력 방어를 포기하는 대신, 목록에 빈 항목이 보여도 전체 초기화로 지울 수 있음을 README에 명시하고 넘어간다.

---

## 오류 2. 새로고침하면 목록이 사라짐

### 증상
할 일을 추가한 뒤 F5(새로고침)를 누르면 목록이 비어 있다.

### 재현 방법
1. 할 일을 2개 추가한다.
2. F5 또는 브라우저 새로고침 버튼을 누른다.
3. 목록이 비어 있는지 확인한다.

### 먼저 확인할 곳
1. 브라우저 개발자 도구(F12) → Application 탭 → Local Storage → 파일 경로 항목
2. `index.html` 내 `saveTodos()` 함수와 `loadTodos()` 함수

### 수정 전 확인할 증거

- [ ] 개발자 도구 Local Storage에 `p46-todos` 키가 있는가?
- [ ] 값이 `[]` 또는 `null`이 아닌 JSON 배열인가?
- [ ] `saveTodos()` 함수 안에 `localStorage.setItem('p46-todos', JSON.stringify(todos))` 가 있는가?
- [ ] `loadTodos()` 가 페이지 맨 아래에서 `renderList()` 보다 먼저 호출되는가?

저장은 됐는데 불러오기가 안 되면 → `JSON.parse` 오류를 의심한다. 개발자 도구 Console 탭에 빨간 오류가 있는지 확인한다.

### 그래도 안 되면
localStorage를 제거하고 새로고침 시 초기화되는 것으로 허용한다. PLAN.md 6단계 "1단계 줄이기"를 적용한다.

---

## 오류 3. `<script>` 를 입력하면 화면이 이상해짐

### 증상
할 일 입력란에 `<script>alert(1)</script>` 를 입력하고 추가하면 팝업이 뜨거나 목록 레이아웃이 깨진다.

### 재현 방법
1. 입력란에 `<b>굵게</b>` 를 입력하고 추가한다.
2. 목록에 굵은 글씨로 표시되면 XSS 취약점이 있는 것이다.
3. `<script>alert(1)</script>` 를 입력하고 추가한다.

### 먼저 확인할 곳
- `index.html` 내 `renderList()` 함수 — 항목을 화면에 그리는 부분

### 수정 전 확인할 증거

- [ ] `escapeHtml()` 함수가 정의되어 있는가?
- [ ] `renderList()` 안에서 `todo.task` 를 출력할 때 `escapeHtml(todo.task)` 를 거치는가?
- [ ] `innerHTML` 에 사용자 입력을 **직접** 넣는 줄이 있는가? (있으면 위험)

`escapeHtml` 이 없다면 `&lt;` `&gt;` 변환을 추가하거나, `textContent` 로 교체한다.

### 그래도 안 되면
목록 렌더링 방식을 `innerHTML` 에서 `document.createElement` + `textContent` 방식으로 바꾼다. 코드가 길어지지만 XSS 걱정이 없어진다.

---

## 오류 4. 모바일 화면에서 폼이 잘리거나 버튼이 겹침

### 증상
개발자 도구에서 화면 너비를 375px(모바일)로 줄이면 입력란과 버튼이 겹치거나 화면 밖으로 나간다.

### 재현 방법
1. 브라우저에서 F12 → 개발자 도구를 연다.
2. 상단 툴바의 기기 아이콘(📱)을 클릭한다.
3. 기기를 "iPhone SE" 또는 너비 375px로 설정한다.
4. 폼 영역이 화면 안에 잘 들어오는지 확인한다.

### 먼저 확인할 곳
- `index.html` 내 `<style>` — `#todo-form` 과 `body` 관련 CSS

### 수정 전 확인할 증거

- [ ] `<meta name="viewport" content="width=device-width, initial-scale=1.0">` 가 `<head>` 에 있는가?
- [ ] `#todo-form` 에 `flex-wrap: wrap` 이 있는가?
- [ ] `body` 에 `padding: 0 16px` 또는 좌우 여백이 있는가?
- [ ] `.task-text` 에 `word-break: break-all` 이 있는가?

viewport 메타 태그가 없으면 모바일에서 글씨가 작게 축소된 채 표시된다. 이것이 가장 흔한 원인이다.

### 그래도 안 되면
`time-input` 너비를 제거하고 `width: 100%` 로 변경한다. 폼을 `display: block` 으로 바꿔 입력란이 세로로 쌓이게 한다.

---

## 오류 5. 삭제 버튼을 눌렀는데 다른 항목이 지워짐

### 증상
3개 항목 중 2번째 항목의 ✕ 버튼을 누르면 다른 항목이 사라진다.

### 재현 방법
1. 할 일을 3개 추가한다 (이름이 서로 다르게).
2. 2번째 항목의 ✕ 버튼을 클릭한다.
3. 남은 항목이 원래 1번·3번이 맞는지 확인한다.

### 먼저 확인할 곳
- `index.html` 내 `renderList()` — `data-id` 설정 부분
- 삭제 이벤트 핸들러 — `todos.filter(t => t.id !== id)` 부분

### 수정 전 확인할 증거

- [ ] 각 항목의 `id` 가 `Date.now()` 로 부여되는가?
- [ ] 삭제 버튼에 `data-id="${todo.id}"` 가 있는가?
- [ ] 클릭 핸들러에서 `Number(btn.dataset.id)` 로 숫자 변환을 하는가?
- [ ] `todos.filter(t => t.id !== id)` 로 필터링하는가?

개발자 도구 Console 탭에서 삭제 버튼 클릭 시 id 값을 `console.log(id)` 로 찍어본다. id 가 `NaN` 이면 `Number()` 변환 오류다.

같은 밀리초에 항목을 여러 개 추가하면 `Date.now()` 가 겹칠 수 있다. 그런 경우 `Date.now() + Math.random()` 으로 id 를 바꾼다.

### 그래도 안 되면
id 방식을 버리고 배열 인덱스로 삭제한다. 다만 인덱스 삭제는 정렬 후 순서가 바뀌면 오작동할 수 있으므로, 정렬 기능을 끄고 입력 순서 그대로 표시하는 방식으로 범위를 줄인다.

---

## 공통 원칙 (systematic-debugging 요약)

1. **먼저 재현한다** — 오류를 직접 눈으로 확인하기 전에 수정하지 않는다.
2. **증거를 모은다** — 개발자 도구 Console·Network·Application 탭을 먼저 연다.
3. **하나씩 바꾼다** — 한 번에 여러 곳을 고치면 무엇이 원인인지 알 수 없다.
4. **3번 시도해도 안 되면 범위를 줄인다** — PLAN.md 6단계 "실패하면 줄일 범위"를 따른다.
