# git-reword

`git reword` is a POSIX shell Git subcommand that edits a commit message in the history leading to `HEAD`. It rebuilds the affected commits from their existing trees, preserving merge topology and the results of past conflict resolutions. You can run it with staged or unstaged changes.

Git documents a merge-history limitation for its built-in `git history reword`. This tool covers the case where a merge sits between the target and `HEAD`. It uses standard Git plumbing and does not need `git history`. [Git history documentation](https://git-scm.com/docs/git-history)

## Install

```sh
make install
command -v git-reword
```

`make install` symlinks `git-reword` from this checkout into `~/bin`, creating the directory if needed, so updates to the checkout take effect without reinstalling. Use `make install BINDIR=/path/to/bin` to choose another directory, and make sure that directory is on `PATH`. The install fails with `File exists` if a different `git-reword` already occupies the destination.

There is no man page, so `git reword --help` does not work. This README is the reference.

## Quick start

The synopsis, not a copyable command:

```text
git reword <commit> [--update-refs=(branches|head)] [--dry-run]
```

1. Find the commit whose message you want to change with `git log --oneline --graph`. Use its ID: `HEAD~N` follows first parents, so it can skip the commit you mean when a merge sits in between.
2. Preview the rewrite. The editor opens with the current message. Change it, save, and close the editor.

   ```sh
   git reword <commit> --update-refs=head --dry-run
   ```

   The output starts with `dry-run: no refs updated`, followed by one `<ref> <old> -> <new>` row per ref that would move. The `HEAD` row names the rebuilt tip of your branch, not the commit you edited. An unchanged message prints nothing.
3. Apply it with the same command minus `--dry-run`. The editor opens again with the original message, because the preview does not keep your edit. Commit IDs can differ from the preview, since the rewrite stamps the current committer date.

   ```sh
   git reword <commit> --update-refs=head
   ```

4. Check the result with `git log --oneline --graph`.

Keep the same `--update-refs` value for preview and apply. Without the flag, the default `branches` also moves other local branches (see below). To pick an editor for one run, set `GIT_EDITOR`, for example `GIT_EDITOR=nano git reword <commit>`.

## Editing the message

Choose `HEAD` or any ancestor of `HEAD`, including a root or merge commit. The message opens in Git’s configured editor through `COMMIT_EDITMSG`, which the command overwrites, also on a dry run. An in-progress Git operation such as a merge, rebase, cherry-pick, revert, or bisect blocks the command.

- Closing the editor without changes exits successfully without a rewrite. So does an edit whose cleaned result matches the original message.
- The command strips comment lines and tidies whitespace. An edit that leaves the message empty is an error.
- An editor that exits with an error aborts with `git reword: editor failed`.

With `--dry-run` and a changed message, Git creates the replacement commit objects but leaves every ref in place. Those objects stay unreachable until garbage collection. With `commit.gpgsign=true` the dry run already signs them, so your signer may prompt.

## What the rewrite changes

- The checked-out branch or detached `HEAD` always moves to the rebuilt tip. The default, `--update-refs=branches`, also moves local branches whose tip is one of the replaced commits, skipping symbolic branch refs and branches checked out in other worktrees. A branch that only contains the target further down keeps the old history. `--update-refs=head` limits the update to the checked-out branch or detached `HEAD`.
- Git applies all ref updates in one guarded transaction, which rejects refs that moved while the editor was open. Successful updates print the old and new IDs for each moved ref, and the reflog records `reword: <new subject>`.
- The command leaves tags and remote-tracking refs in place, so a tag on a rewritten commit keeps pointing at the old commit. Before opening the editor, it reports non-symbolic remote-tracking refs that contain the target commit.
- The target and its descendants on ancestry paths to `HEAD` get replacement commit IDs. A merge after the target is recreated with its parents in order. A side parent that is not a descendant of the target keeps its ID. Git reuses every tree, preserves author information including dates, and copies descendant messages byte for byte. The index and working tree stay as they were.
- Recreated commits use Git’s current committer information, so committer identity and any signing setup must work before the first rewrite. With `commit.gpgsign=true`, Git signs the replacements. The command reports dropped or replaced commit signatures and dropped `mergetag` headers.

## Undo and shared history

The command never pushes. To undo a rewrite, move refs back to the old IDs it printed. `HEAD@{1}` holds the old tip of the current branch:

```sh
git reset --keep HEAD@{1}
git branch -f <branch> <old-id>
```

`reset --keep` preserves uncommitted changes, because the old and new tips have the same tree. Use `git branch -f` for each other branch the command moved.

A remote-tracking warning reflects what your clone last fetched. It does not block the rewrite, but it means the old commits may already be shared. Publishing the new history then needs `git push --force-with-lease`, and collaborators have to move their work onto it.

## Limits

- Each recreated commit retains its encoding. For a target with a legacy encoding, save the edited message in that encoding.
- If Git normalizes an author header, encoding, or message bytes during reconstruction, the command aborts before updating refs. One example is an author timezone stored as `-0000`, which Git writes as `+0000`.
- Each worktree has one `git reword` editor at a time. After a forced termination, a stale directory at `git rev-parse --git-path reword-edit.lock` can be removed once the editor and command have exited.
- A Git alias named `reword` can shadow the executable. Running `git-reword` directly bypasses it.

## Tests

Run `make test` to exercise the command in disposable Git repositories. The suite covers a hand-resolved merge, dirty worktrees, editor outcomes, ref policies, legacy encodings, and signature replacement. It uses `git history reword` as an additional linear-history check when available and prints `skip` otherwise. Run `make` or `make help` to list the available targets.

## Magit

The author’s personal Emacs configuration adds this command to Magit’s rebase menu (`w`) and commit menu (`R`). The integration is maintained outside this repository. It works for local repositories and over TRAMP when `git-reword` is installed on the remote host and available on its `PATH`. In root-owned remote repositories, TRAMP can stall at the prompt asking whether to save auto-save files to a local temporary directory.
