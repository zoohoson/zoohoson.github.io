#!/usr/bin/env bash
# 로컬 미리보기: 초안(_drafts) 포함, 저장 시 자동 새로고침
# 배포와 무관(배포 = master 브랜치를 origin에 push)
# 사용: tools/preview.sh            → http://127.0.0.1:4000 열기
#       PORT=4001 tools/preview.sh  → 포트 변경
#       NO_OPEN=1 tools/preview.sh  → 브라우저 자동 열기 끔
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="/opt/homebrew/opt/ruby@3.4/bin:$PATH"
port="${PORT:-4000}"
bundle check >/dev/null 2>&1 || bundle install
if [ -z "${NO_OPEN:-}" ]; then
  (sleep 5; open "http://127.0.0.1:${port}/") &
fi
exec bundle exec jekyll serve --drafts --livereload --host 127.0.0.1 --port "$port" "$@"
