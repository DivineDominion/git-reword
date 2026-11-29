# Handoff

The Git subcommand, its disposable-repository tests, and installation notes are complete. The README describes the interface the Magit wrapper can call.

## Magit integration in the dotfiles repository

Add `ct/magit-reword-commit` to the existing `use-package magit :config` block in `~/.dotfiles/emacs.d/00-main.org`, near `ct/magit-diff-branch`. The command should use the commit at point or invoke `magit-log-select`, confirm published commits using `magit-list-publishing-branches` and `magit-confirm 'rebase-published`, then invoke `magit-run-git-with-editor "reword" <commit>` with `git-reword` on Emacs's `exec-path`.

Bind the new command to `r w` and `c R`, make `c R` visible, and move Magit's original reword action to `r W`. The Org file tangles into `00-main.el`. Inspect the dotfiles working diff before staging the integration because that file contained unrelated edits at handoff.

Verify in the running Emacs against a disposable repository. The editor should open `COMMIT_EDITMSG` in `git-commit-mode`. Exercise `C-c C-c` to finish the rewrite and `C-c C-k` to abort it, then inspect the commit graph and refs.
