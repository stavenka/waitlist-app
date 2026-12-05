#!/usr/bin/env bash
# Publishes the current main branch to arbitrica.com.
# How it works: Render rebuilds the site whenever the 'arbitrica' branch of
# stavenka/waitlist-app changes. This script takes main from GitHub as it is
# (server.js hides the paths in .deployignore) and pushes it to that branch as one
# "Deploy <commit>" commit. It never force-pushes.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

DEPLOY_URL="${DEPLOY_URL:-https://github.com/stavenka/waitlist-app.git}"
DEPLOY_BRANCH="${DEPLOY_BRANCH:-arbitrica}"
SITE_URL="${SITE_URL:-https://arbitrica.com}"

fail() { echo "STOP: $*" >&2; exit 1; }

[ "$(git branch --show-current)" = main ] || fail "switch to main first (git switch main)."
[ -z "$(git status --porcelain)" ] || fail "there are uncommitted changes. Commit and push them first."
git fetch -q origin main
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/main)" ] || fail "your main differs from GitHub. Run git pull and git push first."

git fetch -q "$DEPLOY_URL" "$DEPLOY_BRANCH"
LIVE=$(git rev-parse FETCH_HEAD)

# Safety: refuse if someone changed the live branch directly, so nothing is overwritten.
LIVE_MSG=$(git log -1 --format=%s "$LIVE")
if [[ "$LIVE_MSG" =~ ^Deploy\ ([0-9a-f]{7,40}) ]]; then
  SRC="${BASH_REMATCH[1]}"
  git merge-base --is-ancestor "$SRC" HEAD 2>/dev/null || fail "the live branch was deployed from a commit that is not in main ($SRC)."
elif ! git merge-base --is-ancestor "$LIVE" HEAD; then
  fail "the live branch ($DEPLOY_BRANCH) has changes that are not in main: \"$LIVE_MSG\". Bring them into main first."
fi

# The tree to publish: main exactly as it is. Render needs server.js, package.json and .deployignore to run the site,
# and server.js itself answers 404 for every path in .deployignore (05-12-2026: stripping them would have taken the
# site down).
TREE=$(git rev-parse "HEAD^{tree}")

if [ "$TREE" = "$(git rev-parse "$LIVE^{tree}")" ]; then
  echo "Nothing to deploy: arbitrica.com already has this version."
  exit 0
fi

SHORT=$(git rev-parse --short=12 HEAD)
MSG="Deploy $SHORT: $(git log -1 --format=%s HEAD)"
COMMIT=$(git commit-tree "$TREE" -p "$LIVE" -m "$MSG")
git push "$DEPLOY_URL" "$COMMIT:refs/heads/$DEPLOY_BRANCH"
echo "Pushed $SHORT. Render now rebuilds the site (usually 1-3 minutes)."

# Wait for the new version to answer.
for i in $(seq 1 30); do
  sleep 10
  code=$(curl -s -o /dev/null -w '%{http_code}' "$SITE_URL/" || true)
  if [ "$code" = 200 ] && [ "$i" -ge 6 ]; then echo "$SITE_URL answers 200. Check the change in your browser."; exit 0; fi
done
echo "$SITE_URL did not answer 200 within 5 minutes. Check the Render dashboard."
