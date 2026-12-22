#!/usr/bin/env bash
# The matrix is generated only from constant lists, never from branch text.
set -euo pipefail
build=false
targets='[]'
if [[ "$GITHUB_EVENT_NAME" != push || "$GITHUB_REF_TYPE" == tag || "$BEFORE" =~ ^0+$ ]]; then
  build=true
else
  if ! git cat-file -e "$BEFORE^{commit}" 2>/dev/null; then
    build=true
  elif git diff --quiet "$BEFORE" "$GITHUB_SHA" -- '*.go' go.mod go.sum Dockerfile .dockerignore compose.yaml scripts .github; then
    echo "No application or pipeline changes"
  else
    build=true
  fi
fi
if [[ "$build" == true && "$DEPLOY_ENABLED" == true && "$GITHUB_EVENT_NAME" != pull_request ]]; then
  case "$GITHUB_REF" in
    refs/heads/feature/*|refs/heads/fix/*) targets='["dev"]' ;;
    refs/heads/develop) targets='["dev","test"]' ;;
    refs/heads/master) targets='["test"]' ;;
    refs/tags/v*)
      [[ "$GITHUB_REF_NAME" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
      git merge-base --is-ancestor "$GITHUB_SHA" origin/master
      targets='["dev","test","prod"]'
      ;;
  esac
fi
echo "build=$build" >> "$GITHUB_OUTPUT"
echo "targets=$targets" >> "$GITHUB_OUTPUT"
printf '### Deployment plan\n\nBuild · %s  \nMatrix · `%s`\n' "$build" "$targets" >> "$GITHUB_STEP_SUMMARY"
