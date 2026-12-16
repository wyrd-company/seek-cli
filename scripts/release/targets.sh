#!/usr/bin/env bash
# The release's build targets, in one place for the build action and the smoke
# action. Source it; it defines the functions below and runs nothing.
#
# A target is the name the release chain's build matrix gives a build, such as
# macos-arm64. Its archive is seek-<target>.tar.gz, the name the Homebrew
# formula and the install guide link to.

# shellcheck disable=SC2034 # The scripts that source this file read it.
APP_NAME="seek"

# Prints the target Bun cross-compiles for.
bun_target_for() {
  case "$1" in
    macos-arm64) echo "bun-darwin-arm64" ;;
    macos-x86_64) echo "bun-darwin-x64" ;;
    linux-arm64) echo "bun-linux-arm64" ;;
    linux-x86_64) echo "bun-linux-x64" ;;
    *)
      echo "::error::No seek release archive for the target $1." >&2
      return 1
      ;;
  esac
}

# Prints the pattern `file` shows for a binary built for the target.
file_pattern_for() {
  case "$1" in
    macos-arm64) echo "Mach-O.*arm64" ;;
    macos-x86_64) echo "Mach-O.*x86_64" ;;
    linux-arm64) echo "ELF.*ARM aarch64" ;;
    linux-x86_64) echo "ELF.*x86-64" ;;
    *)
      echo "::error::No seek release archive for the target $1." >&2
      return 1
      ;;
  esac
}
