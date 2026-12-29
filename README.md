# 방배 입주 자금계획

[GitHub Pages에서 보기](https://kmkwak.github.io/bangbae13-plan/)

페이지는 기존 비밀번호로 보호됩니다. 새 화면 하단의 **이전 시뮬레이션 보기**에서 기존 시뮬레이션을 열 수 있습니다.

## 로컬 수정 및 배포

개인 금융정보가 포함된 원본은 `.local-finance/`에만 보관하며 커밋하지 않습니다.

- 화면: `.local-finance/plan.html`, `style.css`, `plan.js`
- 계산: `.local-finance/calculator.js`, `snapshot.js`
- 배포 기본 입력값: `.local-finance/deployment-state.json`
- 상담 기록: `.local-finance/bank-consultation.md`

`node build-page.mjs`로 원본을 단일 HTML로 묶습니다. `./redeploy.sh --build-only`로 암호화 및 복호화 검증까지 수행하고, `./redeploy.sh`로 검증 후 커밋·푸시합니다. macOS Keychain의 기존 `bangbae13-plan` 항목을 사용합니다.

공개 산출물은 `docs/index.html`과 `docs/previous.html`이며 둘 다 암호화되어 있습니다. 브라우저 입력 변경은 해당 브라우저에 저장되고, 다른 기기로 자동 동기화되지 않습니다.
