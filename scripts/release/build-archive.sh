#!/usr/bin/env bash
# Builds seek for one release target and archives it as
# <output-directory>/seek-<target>.tar.gz, with the executable `seek` at the
# root of the archive.
#
# Usage: build-archive.sh TARGET OUTPUT_DIRECTORY
#
# The binary reports the version in package.json, which Bun embeds when it
# compiles. The release chain's version commit writes that version before it
# tags the release, so the tagged commit's package.json is the release's
# version.
#
# Environment: REHEARSAL=true builds a commit that carries no version tag and
# skips the check that the tag names the package version. GITHUB_REF_TYPE and
# GITHUB_REF_NAME name the tag otherwise.
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "::error::Usage: build-archive.sh TARGET OUTPUT_DIRECTORY" >&2
  exit 2
fi
target="$1"
output="$2"

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
# shellcheck source=scripts/release/targets.sh
source scripts/release/targets.sh
bun_target="$(bun_target_for "$target")"

version="$(bun -p "require('./package.json').version")"
case "${REHEARSAL:-false}" in
  false)
    if [[ "${GITHUB_REF_TYPE:-}" != tag ]]; then
      echo "::error::A release builds from a version tag, not ${GITHUB_REF_TYPE:-no ref}."
      exit 1
    fi
    if [[ "$GITHUB_REF_NAME" != "$version" ]]; then
      echo "::error::The release tag $GITHUB_REF_NAME does not match the package version $version."
      exit 1
    fi
    ;;
  true) echo "A rehearsal has no version tag; skipping the release tag check." ;;
  *)
    echo "::error::REHEARSAL must be true or false, not '${REHEARSAL}'."
    exit 1
    ;;
esac

staging="$(mktemp -d "${RUNNER_TEMP:-${TMPDIR:-/tmp}}/seek-build.XXXXXXXX")"
trap 'rm -rf "$staging"' EXIT

echo "Building seek $version for $target..."
bun build src/index.ts --production --compile --target="$bun_target" --outfile "$staging/$APP_NAME"
chmod 755 "$staging/$APP_NAME"

mkdir -p "$output"
tar -C "$staging" -czf "$output/$APP_NAME-$target.tar.gz" "$APP_NAME"
echo "Wrote $output/$APP_NAME-$target.tar.gz"
