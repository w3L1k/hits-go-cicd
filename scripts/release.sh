#!/usr/bin/env bash
set -euo pipefail
tag=$GITHUB_REF_NAME
previous=$(git describe --tags --match 'v[0-9]*' --abbrev=0 "$tag^" 2>/dev/null || true)
range=$tag
if [[ -n "$previous" ]]; then range="$previous..$tag"; fi
{
  echo "## Notes API · $tag"
  echo
  echo 'Сборка Linux amd64. На временных машинах dev, test и prod проверены версия и операции с заметками в PostgreSQL.'
  echo
  echo '### Изменения'
  git log --no-merges --format='- %s (%h)' "$range"
  echo
  echo "[Проверки и протоколы](https://github.com/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID)"
} > release.md
(cd dist && sha256sum -c SHA256SUMS)
gh release create "$tag" --verify-tag --title "Notes API $tag" --notes-file release.md dist/{notes,VERSION,SHA256SUMS,sbom.cdx.json}
