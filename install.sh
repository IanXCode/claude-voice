#!/usr/bin/env bash
# claude-voice installer: safe to run again (it updates instead of duplicating).
set -euo pipefail
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
MODELS="https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0"
step() { printf '\033[36m▸\033[0m %s\n' "$1"; }

command -v uv >/dev/null || { echo "Needs uv (Python manager): https://docs.astral.sh/uv/  e.g. brew install uv"; exit 1; }
if [ "$(uname)" != "Darwin" ] && ! command -v paplay >/dev/null && ! command -v aplay >/dev/null && ! command -v ffplay >/dev/null; then
  echo "Needs an audio player: paplay, aplay or ffplay"; exit 1; fi

step "Installing Python packages (about 130 MB)"
(cd "$D" && uv sync --quiet)

step "Downloading the Kokoro voice model (about 120 MB, once)"
mkdir -p "$D/models"
for f in kokoro-v1.0.int8.onnx voices-v1.0.bin; do
  [ -s "$D/models/$f" ] || curl -fL --progress-bar -o "$D/models/$f" "$MODELS/$f"
done
[ -f "$D/config.json" ] || echo '{"enabled": true, "voice": "af_heart", "speed": 1.0}' > "$D/config.json"

step "Adding the Stop hook to $CLAUDE_DIR/settings.json"
mkdir -p "$CLAUDE_DIR"
[ -f "$CLAUDE_DIR/settings.json" ] && cp "$CLAUDE_DIR/settings.json" "$CLAUDE_DIR/settings.json.bak-claude-voice"
"$D/.venv/bin/python" - "$CLAUDE_DIR/settings.json" "$D/.venv/bin/python $D/hook.py" <<'PY'
import json, os, sys
path, cmd = sys.argv[1], sys.argv[2]
cfg = json.load(open(path)) if os.path.exists(path) and os.path.getsize(path) else {}
stop = cfg.setdefault("hooks", {}).setdefault("Stop", [])
for group in stop:   # drop an older claude-voice hook (e.g. moved folder)
    group["hooks"] = [h for h in group.get("hooks", []) if "claude-voice" not in h.get("command", "") or not h.get("command", "").endswith("hook.py")]
stop[:] = [g for g in stop if g.get("hooks")]
stop.append({"hooks": [{"type": "command", "command": cmd, "timeout": 10}]})
json.dump(cfg, open(path, "w"), indent=2)
PY

step "Adding the 🔊 rule to $CLAUDE_DIR/CLAUDE.md"
"$D/.venv/bin/python" - "$CLAUDE_DIR/CLAUDE.md" "$D/rule.md" <<'PY'
import os, re, sys
path, rule = sys.argv[1], open(sys.argv[2]).read().strip()
text = open(path).read() if os.path.exists(path) else ""
text = re.sub(r"<!-- claude-voice:start -->.*?<!-- claude-voice:end -->", "", text, flags=re.S).strip()
open(path, "w").write((text + "\n\n" if text else "") + rule + "\n")
PY

step "Adding the 'voice' command"
for bin in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do
  if [ -d "$bin" ] && [ -w "$bin" ]; then ln -sf "$D/voice" "$bin/voice"; echo "  $bin/voice"; break; fi
done

step "Saying hello"
"$D/.venv/bin/python" "$D/speak.py" "Claude voice is installed. New Claude Code sessions will read their summaries to you."
echo
echo "Done. Start a NEW Claude Code session (old ones keep their old settings)."
echo "Change the voice: voice list, then voice use bf_emma"
