"""Claude Code Stop hook: find the reply's '🔊' line and say it in the background."""
import json, os, re, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__))

def last_reply(data):
    if data.get("last_assistant_message"):
        return data["last_assistant_message"]
    texts = []
    try:
        for line in open(data["transcript_path"]):
            e = json.loads(line)
            if e.get("type") == "user" and not e.get("toolUseResult") and isinstance(e.get("message", {}).get("content"), str):
                texts = []          # a new human turn starts
            if e.get("type") == "assistant":
                for c in e.get("message", {}).get("content", []):
                    if c.get("type") == "text":
                        texts.append(c["text"])
    except Exception:
        return ""
    return "\n".join(texts)

def log(data, what, text):
    try:
        import time
        with open(os.path.join(HERE, "hook.log"), "a") as f:
            f.write(f"{time.strftime('%m-%d %H:%M:%S')} {os.path.basename(data.get('cwd', '?'))}: {what}: {text!r}\n")
    except Exception:
        pass

def main():
    try:
        data = json.load(sys.stdin)
    except Exception:
        return
    if data.get("stop_hook_active") or os.environ.get("CLAUDE_VOICE_OFF"):
        return
    reply = last_reply(data)
    found = re.findall(r"^\s*🔊\s*(.+)$", reply, re.M)
    log(data, "spoke" if found else "no 🔊 line", found[-1] if found else reply[:80])
    if not found:
        return
    text = re.sub(r"[`*_#>]", "", found[-1]).strip()
    subprocess.Popen([os.path.join(HERE, ".venv/bin/python"), os.path.join(HERE, "speak.py"), text],
                     stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                     start_new_session=True)

if __name__ == "__main__":
    main()
