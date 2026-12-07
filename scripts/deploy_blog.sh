#!/usr/bin/env bash
# 서브도메인 블로그 빌드 → deploy-blog 브랜치:  bash scripts/deploy_blog.sh https://xn--zb0b83vh1b30ce7elxk.com https://blog.xn--zb0b83vh1b30ce7elxk.com
# 글은 content/webblog/*.md (date 가 오늘(KST, env BUILD_DATE 우선) 이하인 것만 나간다). 올리지 않고 보기만: NO_PUSH=1
# 서버 갱신: cd /var/www/<폴더>_blog && git fetch -q --depth 1 origin deploy-blog && git reset -q --hard origin/deploy-blog
set -euo pipefail
MAIN=${1:?본 도메인 주소}; BLOG=${2:?블로그 주소}
cd "$(dirname "$0")/.."
WEBBLOG=1 python -I scripts/make_og.py > /dev/null   # public/og/blog-home·blog·blog-<글>.jpg 없는 것만
rm -rf ./out
WEBBLOG=1 OPEN_WAVE=4 SITE_URL=$BLOG npx next build
rm -rf out/blog/_none   # 글 0편일 때 자리표시 (app/blog/[slug]/page.tsx)
python -I scripts/webblog_out.py out "$MAIN" "$BLOG"
python -I scripts/rss_posts.py out
grep -q "$BLOG/blog/" out/sitemap.xml || { echo "sitemap에 블로그 주소가 없음"; exit 1; }
[ "${NO_PUSH:-}" = 1 ] && { echo "NO_PUSH=1 — 올리지 않음"; exit 0; }
REMOTE=$(git remote get-url origin)
cd out
git init -q -b deploy-blog && git add -A
git -c user.name="$(git -C .. config user.name)" -c user.email="$(git -C .. config user.email)" commit -q -m "deploy-blog: $(date +%F)"
git push -q -f "$REMOTE" deploy-blog
rm -rf ./.git
echo "deploy-blog 브랜치 갱신 완료: 글 $(ls blog | wc -l)편"
