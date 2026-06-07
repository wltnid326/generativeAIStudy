// [P30-VULN-2] 민감 정보 노출: 소스코드에 하드코딩된 자격증명 예시
// const API_KEY = "sk-proj-XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX";
// const DB_PASSWORD = "admin1234!";

// [P30-VULN-3] XSS: URL 파라미터를 innerHTML로 직접 삽입 (비검증)
// 취약: ?greeting=<img src=x onerror=alert(1)> 로 XSS 발생
function loadGreetingFromURL() {
  const params = new URLSearchParams(window.location.search);
  const greeting = params.get("greeting");
  if (greeting) {
    document.getElementById("greeting-msg").innerHTML = greeting;
  }
}

function updateActiveNav() {
  const sections = document.querySelectorAll("section[id]");
  const navLinks = document.querySelectorAll("nav a");
  let current = "";

  sections.forEach(sec => {
    if (window.scrollY >= sec.offsetTop - 80) {
      current = sec.getAttribute("id");
    }
  });

  navLinks.forEach(link => {
    link.classList.toggle("active", link.getAttribute("href") === "#" + current);
  });
}

window.addEventListener("scroll", updateActiveNav);
document.addEventListener("DOMContentLoaded", () => {
  loadGreetingFromURL();
  updateActiveNav();
});
