#!/usr/bin/env bash
# Removes the hook, the 🔊 rule and the voice command. Leaves this folder (delete it yourself).
set -euo pipefail
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
PY="$(command -v python3)"
[ -f "$CLAUDE_DIR/settings.json" ] && "$PY" - "$CLAUDE_DIR/settings.json" <<'P'
import json, sys
p = sys.argv[1]; c = json.load(open(p)); stop = c.get("hooks", {}).get("Stop", [])
for g in stop: g["hooks"] = [h for h in g.get("hooks", []) if not h.get("command", "").endswith("claude-voice/hook.py")]
stop[:] = [g for g in stop if g.get("hooks")]
if not stop: c.get("hooks", {}).pop("Stop", None)
if not c.get("hooks"): c.pop("hooks", None)
json.dump(c, open(p, "w"), indent=2)
P
[ -f "$CLAUDE_DIR/CLAUDE.md" ] && "$PY" - "$CLAUDE_DIR/CLAUDE.md" <<'P'
import re, sys
p = sys.argv[1]; t = open(p).read()
open(p, "w").write(re.sub(r"\n*<!-- claude-voice:start -->.*?<!-- claude-voice:end -->\n?", "\n", t, flags=re.S).strip() + "\n")
P
for bin in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do [ -L "$bin/voice" ] && rm "$bin/voice"; done
echo "claude-voice removed. Restart Claude Code sessions."
