#!/usr/bin/env bash
# Tests for maven-version.sh
set -euo pipefail

script="$(cd "$(dirname "$0")" && pwd)/maven-version.sh"
pom="$(mktemp)"
trap 'rm -f "$pom"' EXIT
failures=0

write_pom() {
  {
    echo '<project>'
    echo '    <version>1.0.0-SNAPSHOT</version>'
    for version in "$@"; do
      echo '    <dependency>'
      echo "        <version>$version</version>"
      echo '    </dependency>'
    done
    echo '</project>'
  } > "$pom"
}

report() {
  if [[ "$2" == "$3" ]]; then
    echo "PASS: $1"
  else
    echo "FAIL: $1 (expected '$2', found '$3')"
    failures=$((failures + 1))
  fi
}

result() {
  "$script" "$pom" 2>/dev/null || echo 'error'
}

write_pom 3.10.3
report 'stable version' '3.10.3' "$(result)"
write_pom 4.0.0-rc-7
report 'release candidate' '4.0.0-rc-7' "$(result)"
write_pom
report 'no version' 'error' "$(result)"
write_pom 3.10.3 4.0.0-rc-7
report 'two versions' 'error' "$(result)"
write_pom '${maven.version}'
report 'invalid version' 'error' "$(result)"
rm "$pom"
report 'missing file' 'error' "$(result)"

[[ "$failures" -eq 0 ]]
