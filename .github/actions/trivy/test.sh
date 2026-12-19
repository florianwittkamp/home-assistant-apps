#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
echo '{"Results":[{"Vulnerabilities":[{"Severity":"CRITICAL"},{"Severity":"HIGH","FixedVersion":"1"}]}]}' | bash gate.sh -
for report in '' '{}' '{"Results":[]}' '{"Results":[{"Vulnerabilities":[{"Severity":"CRITICAL","FixedVersion":"1"}]}]}'; do
  if echo "$report" | bash gate.sh - >/dev/null 2>&1; then
    echo "Unexpected release approval" >&2
    exit 1
  fi
done
