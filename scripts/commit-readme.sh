#!/usr/bin/env bash
set -euo pipefail

if git diff --quiet -- README.md; then
  echo 'README.md is up to date.'
  exit 0
fi

git add -- README.md
git -c user.name='github-actions[bot]' \
    -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
    commit -m "$1" -- README.md
git push
