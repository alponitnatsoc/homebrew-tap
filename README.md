<p align="center"><img src="https://raw.githubusercontent.com/alponitnatsoc/lbo/main/assets/logo.svg" alt="lbo" width="420"></p>

# homebrew-tap

[![brew test](https://github.com/alponitnatsoc/homebrew-tap/actions/workflows/tests.yml/badge.svg)](https://github.com/alponitnatsoc/homebrew-tap/actions/workflows/tests.yml)
[![lbo version](https://img.shields.io/github/v/tag/alponitnatsoc/lbo?label=lbo&sort=semver)](https://github.com/alponitnatsoc/lbo/releases)
[![License](https://img.shields.io/badge/formulae-BSD--2--Clause-blue.svg)](LICENSE)

Homebrew formulae by alponitnatsoc.

| Formula | What it is |
|---|---|
| `lbo` | [lbo](https://github.com/alponitnatsoc/lbo) (loop-budgeted orchestration): quota-aware agent loops for Claude Code and Codex. Installs the `lbo` and `lbo-loop` commands. Licensed under PolyForm Noncommercial 1.0.0; commercial use needs a [commercial license](https://github.com/alponitnatsoc/lbo/blob/main/COMMERCIAL.md). |

## Install

```bash
brew install alponitnatsoc/tap/lbo
lbo setup --settings
```

Update with `brew upgrade lbo`, then run `lbo setup` again so Claude Code and Codex use the new version.

`lbo` itself also tells you, at most once a day, when a newer release is out.

Every push is checked by `brew style`, `brew audit --strict --online`, a source install and `brew test`
on Linux and macOS. Each formula pins the SHA-256 checksum of its release download, so Homebrew refuses code that does not match. Formulae are written by `packaging/homebrew/bump.sh` in the project's repository.

The formula files in this tap are under the BSD 2-Clause license (as Homebrew's own are). Each
packaged project keeps its own license.
