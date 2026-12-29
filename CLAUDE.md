# 프로젝트 작업 지침

## 개인정보와 원본 보관

이 저장소는 public GitHub Pages 저장소입니다. **개인 금융정보가 포함된 평문 원본은 절대 커밋하지 않습니다.**

- 현재 원본: `.local-finance/` 하위 HTML, CSS, JS, JSON, 상담 메모
- 이전 원본: `simulation-v1.html` 및 `.local-finance/backups/`
- 공개 대상: `docs/index.html`과 `docs/previous.html`의 StatiCrypt 암호화본
- `.gitignore`의 원본·개인정보 제외 규칙을 약화하지 않습니다.
- 비밀번호·인증정보는 출력, 파일 기록, 커밋하지 않습니다.
- 암호화한 결과물도 사용자 요청 없이 배포·푸시하지 않습니다.

## 화면 표시

화면은 항상 라이트 모드입니다. 시스템 다크모드에 따라 색상을 바꾸거나 다크 테마를 추가하지 않습니다.

## 현재 페이지 구조

- `.local-finance/plan.html`: 자산 입력 및 계약금·전세보증금·입주 전략 카드
- `.local-finance/style.css`: 반응형 스타일
- `.local-finance/plan.js`: 입력 생성, 전략 전환, 렌더링, 브라우저 저장
- `.local-finance/calculator.js`: 현금 흐름, 기존 주담대 잔액 예측, 대환·임대 계산
- `.local-finance/snapshot.js`: 최초 입력값 및 금액 표기 도우미
- `.local-finance/deployment-state.json`: 배포 시 초기값. 브라우저 수정값은 자동 반영되지 않으므로 배포 전 사용자가 보고 있는 값을 확인합니다.
- `.local-finance/bank-consultation.md`: 상담 내용 및 계획 전제

## 빌드와 배포

- `node build-page.mjs`: CSS/JS와 배포 입력값을 `.local-finance/build/index.html` 한 파일로 묶습니다. 개인정보를 담은 값은 빌드 스크립트 자체에 쓰지 않습니다.
- `./redeploy.sh --build-only`: 기존 Keychain 비밀번호로 암호화하고, 동일 비밀번호를 사용한 정상 복호화와 원본 일치를 검증합니다. 커밋·푸시는 하지 않습니다.
- `./redeploy.sh`: 위 검증 후 공개 대상과 배포 도구만 명시적으로 커밋하고 푸시합니다.
- 비밀번호는 macOS Keychain의 `bangbae13-plan` 항목에서 읽어 프로세스 환경변수로만 전달합니다.
- StatiCrypt 3.5.4는 `.local-finance/build-tools/`에 설치하며 `.staticrypt.json`의 기존 salt를 유지합니다.
- 빌드·암호화 실패 시 배포를 중단합니다. 검증 성공 전 `docs/index.html`을 교체하지 않습니다.
- `.deploy-state`는 원본 변경 감지용 로컬 해시입니다.

## 이전 시뮬레이션

`docs/previous.html`은 새 페이지 교체 직전의 암호화본 백업입니다. 후속 배포 때 덮어쓰지 않습니다. 새 화면 하단에 상대 링크 `previous.html`로 연결합니다. 이전 평문 `simulation-v1.html`은 그대로 보존합니다.

## 검증

계산 변경은 의미 있는 수치·경계 사례를 확인하고, UI 변경은 실제 브라우저에서 확인합니다. 배포 전 공개 파일에 평문 데이터가 없는지 확인하고, 배포 후 GitHub Pages의 새 암호화본과 백업 경로가 정상 제공되는지 확인합니다. `git add .` 대신 공개할 파일을 명시합니다.
