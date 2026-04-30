#!/usr/bin/env bash
# Installs a git prepare-commit-msg hook that adds an AI co-author trailer
# to every commit. Idempotent — safe to re-run to update the hook.

set -e

ORG_PATTERN="seazone-tech"
TEMPLATE_DIR="$HOME/.git-template"
HOOK_PATH="$TEMPLATE_DIR/hooks/prepare-commit-msg"
SEARCH_ROOT="$HOME"

mkdir -p "$TEMPLATE_DIR/hooks"

cat > "$HOOK_PATH" <<'HOOK'
#!/usr/bin/env bash
# Adds an AI co-author trailer to commit messages, unless one is already present.
set -e

COMMIT_MSG_FILE="$1"
COMMIT_SOURCE="$2"

case "$COMMIT_SOURCE" in
  merge|squash) exit 0 ;;
esac

if grep -qiE '^Co-Authored-By:.*(noreply@anthropic\.com|noreply@moonshot\.ai|noreply@z\.ai)' "$COMMIT_MSG_FILE"; then
  exit 0
fi

if [ -s "$COMMIT_MSG_FILE" ] && [ -n "$(tail -c1 "$COMMIT_MSG_FILE")" ]; then
  printf '\n' >> "$COMMIT_MSG_FILE"
fi

cat >> "$COMMIT_MSG_FILE" <<'EOF'

Co-Authored-By: Claude <noreply@anthropic.com>
EOF
HOOK

chmod +x "$HOOK_PATH"

git config --global init.templateDir "$TEMPLATE_DIR"

echo "Hook template installed at: $HOOK_PATH"
echo "git config --global init.templateDir set."
echo ""
echo "Scanning $SEARCH_ROOT for existing repos..."
echo ""

installed=0
skipped=0

while IFS= read -r -d '' git_dir; do
  repo_dir="$(dirname "$git_dir")"
  remote_url="$(git -C "$repo_dir" config --get remote.origin.url 2>/dev/null || true)"

  if [[ "$remote_url" != *"$ORG_PATTERN"* ]]; then
    skipped=$((skipped + 1))
    continue
  fi

  cp "$HOOK_PATH" "$git_dir/hooks/prepare-commit-msg"
  chmod +x "$git_dir/hooks/prepare-commit-msg"
  echo "  installed: $repo_dir"
  installed=$((installed + 1))
done < <(find "$SEARCH_ROOT" -name .git -type d -prune -print0 2>/dev/null)

echo ""
echo "Done. Installed in $installed repo(s). Skipped $skipped."
echo "Repos cloned or initialized from now on will pick up the hook automatically."
