#!/usr/bin/env bash
# Exercises the seek executable the release chain extracted from one target's
# archive, on a runner of that target's own platform.
#
# Usage: smoke-archive.sh TARGET VERSION ARCHIVE_DIRECTORY
#
# VERSION is the release unit's version. The archive's executable must report
# it, as the version in package.json at the tagged commit, which the build
# embedded.
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "::error::Usage: smoke-archive.sh TARGET VERSION ARCHIVE_DIRECTORY" >&2
  exit 2
fi
target="$1"
version="$2"
archive="$3"

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
# shellcheck source=scripts/release/targets.sh
source scripts/release/targets.sh
pattern="$(file_pattern_for "$target")"

executable="$archive/$APP_NAME"
test -x "$executable"

# The archive is for this target: a runner of another platform would have run
# the wrong build or none.
description="$(file "$executable")"
if ! grep -Eq "$pattern" <<<"$description"; then
  echo "::error::The $target archive holds $description, which is not a $target executable."
  exit 1
fi

actual="$("$executable" --version)"
if [[ "$actual" != "$version" ]]; then
  echo "::error::The $target executable reports version $actual, not $version."
  exit 1
fi
"$executable" --help >/dev/null
# The bundled agent skill the executable prints is the one in the repository.
"$executable" skill | cmp - skills/seek/SKILL.md
echo "seek $actual for $target works."
