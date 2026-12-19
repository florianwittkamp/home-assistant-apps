#!/usr/bin/env bash
set -euo pipefail
jq -e '(.Results | type == "array") and (.Results | length > 0)' "$1" >/dev/null
count=$(jq '[.Results[].Vulnerabilities[]? | select(.Severity == "CRITICAL" and ((.FixedVersion // "") | length > 0))] | length' "$1")
echo "Fixable critical findings: $count"
if (( count > 0 )); then
  echo '::error::Release blocked by fixable critical vulnerabilities'
  exit 1
fi
