# git-hooks-ai-coauthor

A small git hook that adds an AI co-author trailer to every commit message,
so commits assisted by AI tools are consistently attributed.

## What it does

Installs a `prepare-commit-msg` hook that appends:

```
Co-Authored-By: Claude <noreply@anthropic.com>
```

to your commit messages, unless an AI co-author trailer is already present
(for example, because the AI tool you used already added one).

The hook:

- Skips merge and squash commits.
- Detects existing AI co-author trailers and does not duplicate them.
- Adds a blank line before the trailer when needed.

## Install

Run once per machine:

```bash
curl -sSL https://raw.githubusercontent.com/seazone-tech/git-hooks-ai-coauthor/v1.0.0/setup.sh | bash
```

What this does:

1. Writes the hook to `~/.git-template/hooks/prepare-commit-msg`.
2. Sets `git config --global init.templateDir ~/.git-template`, so any
   repository you clone or initialize from now on inherits the hook.
3. Scans your home directory for existing repositories and installs the
   hook into each one.

The script is idempotent: re-running it updates the hook to the latest
version everywhere.

## Updating

To update to a new version, re-run the install command pointing to the new
tag. All repositories where the hook is installed will be refreshed.

## Uninstall

Remove the global template config:

```bash
git config --global --unset init.templateDir
rm -rf ~/.git-template
```

To remove the hook from an individual repository:

```bash
rm .git/hooks/prepare-commit-msg
```

## Notes

- The hook runs locally only. It does not affect commits made through a
  web UI (for example, edits made directly on a hosting provider's site).
- The hook can be bypassed for a single commit with `git commit --no-verify`.
- The hook does not run for `git merge` or `git commit --squash` commits;
  the original commit messages are preserved.

## License

MIT.
