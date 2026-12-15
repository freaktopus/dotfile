#!/usr/bin/env sh
# Install the ponytail plugin (github.com/DietrichGebert/ponytail) in every agent CLI on PATH.
# Re-runnable: steps that are already done just report so and move on.
has() { command -v "$1" >/dev/null 2>&1; }
REPO=DietrichGebert/ponytail

if has codex; then
  codex plugin marketplace add "$REPO" || true
  codex plugin add ponytail@ponytail || true
  echo "codex: open codex, run /hooks and trust ponytail's two hooks"
fi

has opencode && { opencode plugin add @dietrichgebert/ponytail || true; }

# agy gets the skills and /ponytail commands; it has no always-on hook.
has agy && { agy plugin install "https://github.com/$REPO" || true; }

# Cursor hooks run node from this checkout, so it must stay where it is.
if has cursor-agent || has cursor; then
  D="$HOME/.local/share/ponytail"
  if [ -d "$D/.git" ]; then git -C "$D" pull -q --ff-only; else git clone -q --depth 1 "https://github.com/$REPO" "$D"; fi
  node "$D/scripts/cursor-hooks.js" install
fi

# Claude Code installs plugins only from inside a session.
has claude && printf 'claude: inside Claude Code send these as two separate prompts:\n  /plugin marketplace add %s\n  /plugin install ponytail@ponytail\n' "$REPO"
