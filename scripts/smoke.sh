#!/usr/bin/env bash
set -euo pipefail
url="http://127.0.0.1:${API_PORT:-8080}"
api() { curl --fail-with-body --silent --show-error --max-time 10 -H 'Content-Type: application/json' "$@"; }
actual=$(api --retry 12 --retry-connrefused --retry-delay 1 "$url/version")
[[ "$actual" == "$(cat dist/VERSION)" ]]
echo "PASS version $actual"
id=$(api -d '{"title":"check","content":"first"}' "$url/notes" | jq -er 'select(.title=="check") | .id')
echo "PASS create id=$id"
api "$url/notes/$id" | jq -e '.content=="first"'
api "$url/notes?query=check" | jq -e --argjson id "$id" 'any(.[]; .id==$id)'
echo "PASS read and search"
api -X PUT -d '{"title":"updated","content":"second"}' "$url/notes/$id" | jq -e '.status'
api "$url/notes/$id" | jq -e '.title=="updated" and .content=="second"'
echo "PASS update"
api -X DELETE "$url/notes/$id" | jq -e '.status'
[[ "$(curl -sS -o /dev/null -w '%{http_code}' "$url/notes/$id")" == 404 ]]
echo "PASS delete and 404"
