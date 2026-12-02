#!/usr/bin/env bash
set -euo pipefail

if git diff --quiet HEAD -- README.md; then
  echo 'README.md is up to date.'
  exit 0
fi

: "${GH_TOKEN:?Expected a GitHub Actions token}"
original_blob=$(git rev-parse HEAD:README.md)
base64 < README.md | tr -d '\n' |
  gh api --method PUT "repos/$GITHUB_REPOSITORY/contents/README.md" \
    -f branch="$GITHUB_REF_NAME" -f sha="$original_blob" -f message="$1" \
    -F content=@- --silent
