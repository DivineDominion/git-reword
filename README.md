# git-reword

`git reword` changes one commit message in the history reachable from `HEAD`. It uses `git commit-tree` to recreate the target and its descendants with their original trees and parent order, remapping any recreated parents. That preserves merge topology and the recorded contents of hand-resolved merges.

Git documents a merge-history limitation for its built-in `git history reword`. This tool covers the case where a merge sits between the target and `HEAD`. [Git history documentation](https://git-scm.com/docs/git-history)

## Install

From a checkout of this repository, run:

```sh
make install
```

This symlinks `git-reword` into `~/bin`, so updates to the checkout take effect automatically. Add `~/bin` to your `PATH` if needed, or choose another directory with `make install BINDIR="$HOME/.local/bin"`.

## Use

```text
git reword <commit> [--update-refs=(branches|head)] [--dry-run]
```

The target must be reachable from `HEAD`. Git's configured editor opens the current message. Save a changed, non-empty message to apply the rewrite. An unchanged message exits successfully. An empty message or failed editor exits with an error. The editor hint uses Git's comment character. Message cleanup removes lines that start with that character. The index and worktree are preserved, including staged and unstaged changes.

- The default `--update-refs=branches` moves `HEAD` and eligible local branches whose tips are recreated by the rewrite. Branches checked out in another worktree are excluded.
- `--update-refs=head` limits the update to the current branch or detached `HEAD`.
- `--dry-run` opens the editor and prints the proposed ref moves. It leaves refs in place and can create unreachable commit objects.

The command reports remote-tracking refs that contain the target before opening the editor. Successful updates print the old and new IDs for `HEAD` and any additional branches moved. Git applies the updates in one guarded ref transaction. The reflog records the old tip and the new message's subject.

## Magit

Magit can run the command with `magit-run-git-with-editor "reword" <commit>`. The message opens in Emacs with `git-commit-mode`. This also works for repositories opened over TRAMP when `git-reword` is installed on the remote host. A root-owned remote repository can stall on TRAMP's prompt about saving auto-save files to a local temporary directory.

## Limits

- Start with an existing `HEAD` and finish any rebase, merge, cherry-pick, revert, or bisect before rewording.
- Each recreated commit retains its author and its encoding. Descendant messages retain their exact bytes. Git supplies the committer identity and timestamp for the rewrite. For a target with a legacy encoding, save the edited message in that encoding.
- If Git normalizes an author header, encoding, or message bytes during reconstruction, the command aborts before updating refs. One example is an author timezone stored as `-0000`, which Git writes as `+0000`.
- Recreated commits lose embedded signed-tag metadata. Old commit signatures are dropped or replaced according to `commit.gpgsign`. The command reports these changes.
- Each worktree has one `git reword` editor at a time. After a forced termination, a stale directory at `git rev-parse --git-path reword-edit.lock` can be removed once the editor and command have exited.
- A Git alias named `reword` can shadow the executable.

## Project tasks

Run `make` or `make help` to list the available targets. Run `make test` to test in disposable Git repositories under `/tmp`. The suite uses `git history reword` as an additional linear-history check when available.
