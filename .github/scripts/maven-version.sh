#!/usr/bin/env bash
# Prints the version of the only dependency in a CI Maven POM.
# Usage: maven-version.sh <pom>
set -euo pipefail

readonly pom="${1:?Usage: maven-version.sh <pom>}"

versions="$(sed -n '/<dependency>/,/<\/dependency>/s/.*<version>\(.*\)<\/version>.*/\1/p' "$pom")"
readonly versions

if [[ ! "$versions" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-(alpha|beta|rc)-[0-9]+)?$ ]]; then
  echo "Expected exactly one valid Maven version in '$pom', found: '$versions'" >&2
  exit 1
fi

echo "$versions"
