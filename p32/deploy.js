// 배포 스크립트 — Node.js에서만 실행, 브라우저에 절대 포함되지 않음
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '.env') });
const ghpages = require('gh-pages');

const { GH_TOKEN, GITHUB_USERNAME, GITHUB_REPO } = process.env;

if (!GH_TOKEN || !GITHUB_USERNAME || !GITHUB_REPO) {
  console.error('[deploy] 오류: .env 파일에 GH_TOKEN, GITHUB_USERNAME, GITHUB_REPO를 모두 입력하세요.');
  process.exit(1);
}

const repoUrl = `https://${GH_TOKEN}@github.com/${GITHUB_USERNAME}/${GITHUB_REPO}.git`;

ghpages.publish(
  '.',
  {
    branch: 'gh-pages',
    repo: repoUrl,
    src: ['index.html', 'style.css', 'script.js', '.nojekyll'],
    message: 'chore: deploy portfolio',
    silent: true,
    user: { name: GITHUB_USERNAME, email: '' }
  },
  (err) => {
    if (err) {
      console.error('[deploy] 실패:', err.message);
      process.exit(1);
    }
    const url = `https://${GITHUB_USERNAME}.github.io/${GITHUB_REPO}`;
    console.log(`[deploy] 완료: ${url}`);
  }
);
