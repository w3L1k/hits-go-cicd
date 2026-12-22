#!/usr/bin/env bash
set -euo pipefail
version=${1:-local}
mkdir -p dist
CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags "-s -w -X main.version=$version" -o dist/notes .
printf '%s\n' "$version" > dist/VERSION
(cd dist && shasum -a 256 notes VERSION > SHA256SUMS)
