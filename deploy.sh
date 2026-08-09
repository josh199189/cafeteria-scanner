#!/bin/bash
set -e
cd ~/Projects/bs-scanner
USER=$(gh api user --jq .login)
REPO="cafeteria-scanner"
echo "계정: $USER"

git init -q 2>/dev/null || true
git checkout -q -B main
git add -A
git -c user.email="${USER}@users.noreply.github.com" -c user.name="$USER" \
    commit -q -m "구내식당 배식 QR 스캐너" || echo "  (변경 없음)"

if gh repo view "$USER/$REPO" >/dev/null 2>&1; then
  echo "저장소 이미 있음 → 갱신"
  git remote remove origin 2>/dev/null || true
  git remote add origin "https://github.com/$USER/$REPO.git"
  git push -q -u origin main --force
else
  echo "저장소 생성 중…"
  gh repo create "$REPO" --public --source=. --remote=origin --push \
     --description "구내식당 배식 QR 스캐너 (단일 HTML)"
fi

echo "Pages 활성화 중…"
gh api -X POST "repos/$USER/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || gh api -X PUT "repos/$USER/$REPO/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1 \
  || echo "  (Pages 이미 설정됨)"

echo ""
echo "=================================================="
echo " 스캐너 주소:  https://$USER.github.io/$REPO/"
echo "=================================================="
