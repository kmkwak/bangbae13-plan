#!/usr/bin/env bash
# Bundle private sources, encrypt, verify, then publish to GitHub Pages.
# --build-only prepares and verifies docs/ without committing or pushing.
set -euo pipefail
cd "$(dirname "$0")"

node build-page.mjs
SOURCE_HASH=$(shasum -a 256 .local-finance/build/index.html | awk '{print $1}')
if [ "${1:-}" != "--build-only" ] && [ "$SOURCE_HASH" = "$(cat .deploy-state 2>/dev/null || true)" ]; then
  echo 'No source changes. Deployment skipped.'
  exit 0
fi

if [ ! -f docs/previous.html ]; then
  if ! grep -q 'staticryptEncryptedMsgUniqueVariableName' docs/index.html; then
    echo 'Expected an encrypted existing page before creating the backup.' >&2
    exit 1
  fi
  cp -p docs/index.html docs/previous.html
fi

TOOLS=.local-finance/build-tools
if [ ! -x "$TOOLS/node_modules/.bin/staticrypt" ]; then
  npm install --prefix "$TOOLS" --no-save --package-lock=false staticrypt@3.5.4
fi
if ! STATICRYPT_PASSWORD=$(security find-generic-password -a "$USER" -s bangbae13-plan -w 2>/dev/null); then
  echo 'The existing deployment password could not be read from Keychain.' >&2
  exit 1
fi
export STATICRYPT_PASSWORD
trap 'unset STATICRYPT_PASSWORD' EXIT

STAGING=$(mktemp -d .local-finance/deploy.XXXXXX)
trap 'unset STATICRYPT_PASSWORD; rm -rf "$STAGING"' EXIT
CLI="$TOOLS/node_modules/.bin/staticrypt"
"$CLI" .local-finance/build/index.html -d "$STAGING/encrypted" --short \
  --template-title '방배, 입주까지' --template-button '열기' \
  --template-placeholder '비밀번호' --template-error '비밀번호를 확인해 주세요.' \
  --template-remember '이 브라우저에서 기억하기' \
  --template-color-primary '#2657d9' --template-color-secondary '#f4f5fb'

# Verify functional round-trip with the authorized password before replacing docs/.
"$CLI" "$STAGING/encrypted/index.html" --decrypt -d "$STAGING/verified"
cmp .local-finance/build/index.html "$STAGING/verified/index.html"
"$CLI" docs/previous.html --decrypt -d "$STAGING/previous-verified"
test -s "$STAGING/previous-verified/previous.html"
grep -q 'staticryptEncryptedMsgUniqueVariableName' "$STAGING/encrypted/index.html"
cp "$STAGING/encrypted/index.html" docs/index.html
echo 'Encrypted page and existing backup verified.'

if [ "${1:-}" = '--build-only' ]; then
  exit 0
fi
git add docs/index.html docs/previous.html .gitignore build-page.mjs redeploy.sh README.md CLAUDE.md
if ! git diff --cached --quiet; then
  git commit -m 'Publish funding plan and preserve previous simulation'
fi
git push
printf '%s\n' "$SOURCE_HASH" > .deploy-state
echo 'Published: https://kmkwak.github.io/bangbae13-plan/'
