# Changelog

All notable changes to this project are documented in this file. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-02

### Added

- `git reword <commit>` edits a commit message in the history leading to `HEAD` and rebuilds the affected commits from their existing trees, preserving merge topology and past conflict resolutions.
- The editor opens with the current message; comment lines are stripped from the edit, and an unchanged message rewrites nothing.
- `--update-refs=branches` (the default) also moves local branches whose tip was rewritten, skipping branches checked out in another worktree and symbolic refs; `--update-refs=head` moves only the current branch. Refs are updated atomically in one transaction.
- `--dry-run` prints the refs that would move without updating them.
- Works with staged or unstaged changes in the working tree.
- Refuses to run while a merge, rebase, cherry-pick, revert, or bisect is in progress.
- Preserves authors, dates, and commit encodings, and verifies the rewritten metadata. Signatures are re-signed when `commit.gpgsign` is set and dropped with a warning otherwise.
- `make install` symlinks `git-reword` into `~/bin` (or `BINDIR`); `make test` runs the integration tests in disposable repositories; `make help` lists the targets.

[Unreleased]: https://github.com/DivineDominion/git-reword/compare/0.1.0...HEAD
[0.1.0]: https://github.com/DivineDominion/git-reword/releases/tag/0.1.0
