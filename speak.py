"""Say text aloud with Kokoro.  Usage: speak.py "text"   (or pipe text on stdin)

Settings live in config.json next to this file: {"enabled": true, "voice": "af_heart", "speed": 1.0}
"""
import json, os, shutil, signal, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = os.path.join(HERE, "config.json")
PID = os.path.join(tempfile.gettempdir(), "claude-voice.pid")
WAV = os.path.join(tempfile.gettempdir(), "claude-voice.wav")


def config():
    try:
        with open(CFG) as f:
            return json.load(f)
    except Exception:
        return {}


def player():
    """A command that plays a WAV file on this computer."""
    if sys.platform == "darwin":
        return ["afplay"]
    for cmd in (["paplay"], ["aplay", "-q"], ["ffplay", "-nodisp", "-autoexit", "-loglevel", "quiet"]):
        if shutil.which(cmd[0]):
            return cmd
    return None


def stop_previous():
    """A new summary cuts off the one still talking, so they never overlap."""
    try:
        with open(PID) as f:
            os.kill(int(f.read()), signal.SIGTERM)
    except Exception:
        pass


def main():
    text = (" ".join(sys.argv[1:]) or sys.stdin.read()).strip()
    cfg = config()
    if not text or not cfg.get("enabled", True):
        return
    play = player()
    if not play:
        sys.exit("claude-voice: no audio player found (macOS: afplay; Linux: paplay, aplay or ffplay)")
    from kokoro_onnx import Kokoro
    import soundfile as sf

    k = Kokoro(os.path.join(HERE, "models/kokoro-v1.0.int8.onnx"), os.path.join(HERE, "models/voices-v1.0.bin"))
    voice = cfg.get("voice", "af_heart")
    samples, rate = k.create(text[:600], voice=voice, speed=float(cfg.get("speed", 1.0)),
                             lang="en-gb" if voice.startswith("b") else "en-us")
    stop_previous()
    sf.write(WAV, samples, rate)
    p = subprocess.Popen(play + [WAV])
    with open(PID, "w") as f:
        f.write(str(p.pid))
    p.wait()


if __name__ == "__main__":
    main()
