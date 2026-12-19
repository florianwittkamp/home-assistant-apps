#!/usr/bin/env bash
set -euo pipefail
count=$(jq -ers '
  if length != 1 or (.[0].Results | type != "array" or length == 0) then
    error("Missing Trivy results")
  else
    [.[0].Results[].Vulnerabilities[]? |
      select(.Severity == "CRITICAL" and ((.FixedVersion // "") | length > 0))] | length
  end' "$1")
echo "Fixable critical findings: $count"
if (( count > 0 )); then
  echo '::error::Release blocked by fixable critical vulnerabilities'
  exit 1
fi
