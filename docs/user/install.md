---
title: Install seek
product: seek
order: 2
install: true
---

Install the native `seek` binary with Homebrew or a release archive, or run
it from source with Bun.

![Terminal recording: seek --version prints the installed version, and seek --help lists the commands skill, web, research, scrape, config and serve.](assets/install.gif)

## With Homebrew

On macOS or Linux:

```sh
brew install wyrd-company/tools/seek-cli
```

This installs a single-file `seek` binary on your `PATH`. It needs no Bun
runtime.

## From a release archive

Each release attaches a `seek` binary for macOS and Linux, on arm64 and
x86_64, as `seek-<os>-<arch>.tar.gz`, where `<os>` is `macos` or `linux` and
`<arch>` is `arm64` or `x86_64`. For Linux on x86_64, download the archive, check it, then install it. Use one
release tag for both files; replace `X.Y.Z` with the version you want (macOS has
`shasum -a 256 --check` in place of `sha256sum --check`):

```sh
tag=X.Y.Z
base=https://github.com/wyrd-company/seek-cli/releases/download/$tag
curl -LO $base/seek-linux-x86_64.tar.gz
curl -LO $base/SHA256SUMS
grep seek-linux-x86_64.tar.gz SHA256SUMS | sha256sum --check \
  && tar -xzf seek-linux-x86_64.tar.gz \
  && sudo install seek /usr/local/bin/seek
```

Each release attaches `SHA256SUMS`, which lists the SHA-256 digest of every
archive, so the check above confirms the download is the file the release
published. Releases before the one that introduced `SHA256SUMS` have no such file.

## From source

Running from source needs [Bun](https://bun.sh) 1.4.4 or later and Git.

```sh
git clone https://github.com/wyrd-company/seek-cli
cd seek-cli
bun install
bun link
```

`bun link` puts the `seek` command from the clone on your `PATH`. To build a
single-file binary instead, run `bun run build`, which writes `dist/seek`.

## Check the installation

```sh
seek --version
seek --help
```

`seek --version` prints the version, and `seek --help` lists the commands
`skill`, `web`, `research`, `scrape`, `config` and `serve`.

Next, [set up provider keys](config.md), or try seek without any key in
[Run your first search](first-search.md).
If you already use seek 0.3, follow [Upgrade from seek 0.3](upgrade-from-0-3.md)
before replacing your installation.
