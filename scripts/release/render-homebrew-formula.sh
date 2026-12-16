#!/usr/bin/env bash
# Writes the Homebrew formula that installs seek's release archives.
#
# Usage: render-homebrew-formula.sh RELEASE FILES_DIRECTORY OUTPUT
#
# RELEASE is the GitHub Release's tag, which names the archives' download
# addresses. FILES_DIRECTORY holds the four release archives, whose SHA-256
# digests the formula carries. OUTPUT is the formula file to write.
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "::error::Usage: render-homebrew-formula.sh RELEASE FILES_DIRECTORY OUTPUT" >&2
  exit 2
fi
release="$1"
files="$2"
output="$3"

repository="${REPOSITORY:-${GITHUB_REPOSITORY:-wyrd-company/seek-cli}}"
app="seek"

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

archive_sha256() {
  local archive="$files/$app-$1.tar.gz"
  if [[ ! -f "$archive" ]]; then
    echo "::error::The release's files hold no $app-$1.tar.gz, which the formula needs." >&2
    exit 1
  fi
  sha256_file "$archive"
}

macos_arm64="$(archive_sha256 macos-arm64)"
macos_x86_64="$(archive_sha256 macos-x86_64)"
linux_arm64="$(archive_sha256 linux-arm64)"
linux_x86_64="$(archive_sha256 linux-x86_64)"

mkdir -p "$(dirname "$output")"
cat >"$output" <<FORMULA
class SeekCli < Formula
  desc "Agent-friendly CLI for web search, deep research, and scraping"
  homepage "https://github.com/${repository}"

  on_macos do
    on_arm do
      url "https://github.com/${repository}/releases/download/${release}/${app}-macos-arm64.tar.gz"
      sha256 "${macos_arm64}"
    end

    on_intel do
      url "https://github.com/${repository}/releases/download/${release}/${app}-macos-x86_64.tar.gz"
      sha256 "${macos_x86_64}"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/${repository}/releases/download/${release}/${app}-linux-arm64.tar.gz"
      sha256 "${linux_arm64}"
    end

    on_intel do
      url "https://github.com/${repository}/releases/download/${release}/${app}-linux-x86_64.tar.gz"
      sha256 "${linux_x86_64}"
    end
  end

  def install
    bin.install "${app}"
    prefix.install_metafiles
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/${app} --version")
  end
end
FORMULA
echo "Wrote $output"
