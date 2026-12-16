# claude-voice 🔊

**Hear Claude Code instead of reading it.** Every reply ends with a one- or two-sentence summary, and a natural-sounding voice reads it aloud on your computer. You can be across the room and still hear *"Done, the tests pass"* or *"I need a decision from you."*

- **Free and private.** The voice ([Kokoro](https://huggingface.co/hexgrad/Kokoro-82M)) runs on your own computer. No API keys, no accounts, nothing you write is sent anywhere.
- **Light.** About 0.5 GB of memory, and only while it's talking. Nothing runs in the background between replies. It speaks about one second after Claude finishes.
- **Works in every project** once installed, because it lives in your personal Claude Code settings.
- **28 voices**, American and British English.

## How it works

```
Claude Code finishes a reply
   └─ reply ends with:  🔊 Done. The login bug is fixed and the tests pass.
        └─ Stop hook (hook.py) finds that 🔊 line
             └─ speak.py turns it into speech with Kokoro and plays it
```

Three small pieces:

1. **A rule in your personal `CLAUDE.md`** (`~/.claude/CLAUDE.md`) asks Claude to end every reply with a `🔊` summary line, written to be heard: no code or file paths.
2. **A [Stop hook](https://code.claude.com/docs/en/hooks)** in `~/.claude/settings.json`. Claude Code runs it every time it finishes a reply. It picks out the `🔊` line and starts the voice in the background, so Claude Code never waits for it.
3. **The voice** (`speak.py`) uses [kokoro-onnx](https://github.com/thewh1teagle/kokoro-onnx), a small, fast version of Kokoro. If a new reply comes in while it's still talking, it cuts off the old one.

You don't need another AI to write the summary: Claude writes it itself as part of its reply.

## Where it works

| Where you use Claude Code | Works? |
|---|---|
| **Terminal** (`claude` on macOS) | ✅ Yes. This is what it's built and tested for |
| **Terminal on Linux** | ✅ Should work (needs `paplay`, `aplay` or `ffplay`) |
| **VS Code / JetBrains extensions**, Claude Code in the **Claude desktop app** (local sessions) | ✅ Should work: these run Claude Code on your computer with the same `~/.claude` settings. Not tested yet |
| **Cloud sessions** (claude.ai/code in the browser, cloud sessions started from the desktop or phone app) | ❌ No. Those run on a machine in the cloud, which has no speakers |
| **Regular Claude chat** (claude.ai, the Claude desktop or phone chat) | ❌ Not needed: it isn't Claude Code, and it already has its own voice mode |
| **Windows** | ❌ Not yet (no audio player support) |

## Setup

You need **macOS or Linux**, **[uv](https://docs.astral.sh/uv/)** (`brew install uv` on a Mac), and about **300 MB of disk** space.

```bash
git clone https://github.com/IanXCode/claude-voice.git ~/claude-voice
cd ~/claude-voice
./install.sh
```

The installer:
1. installs the Python packages into the folder (`.venv`),
2. downloads the voice model once (about 120 MB),
3. adds the Stop hook to `~/.claude/settings.json` (it backs up the old file as `settings.json.bak-claude-voice`),
4. adds the 🔊 rule to `~/.claude/CLAUDE.md` (your own notes there are kept),
5. adds a `voice` command,
6. says hello so you know the sound works.

Then **start a new Claude Code session**. Sessions that were already open keep their old settings until restarted. If you can't restart one (for example it has long-running background tasks), just tell it: *"From now on, end every reply with a 🔊 line holding a one or two sentence spoken summary."*

You can run `./install.sh` again at any time (for example after moving the folder). It updates instead of adding duplicates.

## Using it

```bash
voice list             # all 28 voices
voice use bf_emma      # switch voice (it says hi so you can hear it)
voice speed 1.2        # talk faster (0.8 – 1.4)
voice off / voice on   # mute or unmute, e.g. for meetings (all projects at once)
voice stop             # stop talking right now
voice say "hello"      # say anything
voice log              # what the hook did recently
```

Good voices to try first: `af_heart` (the default), `am_michael`, `bf_emma` and `bm_george`.

**Using Claude Code from your own scripts?** Set `CLAUDE_VOICE_OFF=1` for those runs (for example `CLAUDE_VOICE_OFF=1 claude -p "..."`), and the voice stays quiet for them.

## Troubleshooting

| Problem | Fix |
|---|---|
| Nothing is said | Is your sound on and going to the right speaker? Try `voice say "test"`. |
| `voice say` works, but replies are silent | That session was started before the install: restart it. Then run `voice log`. *"no 🔊 line"* means Claude didn't add the summary line; *"spoke"* means it did. |
| Says nothing in one project | That project's own `CLAUDE.md` may ask for a different reply format. Add the 🔊 rule there too. |
| It's too chatty | `voice off`, or edit the rule in `~/.claude/CLAUDE.md`, e.g. "only when you finish a task or need my decision". |
| Want to see the hook | Type `/hooks` inside Claude Code. |

## Uninstall

```bash
~/claude-voice/uninstall.sh   # removes the hook, the 🔊 rule and the voice command
rm -rf ~/claude-voice          # then delete the folder
```

## Ideas for later

- **Your own voice.** Swap Kokoro for a voice-cloning model such as [Chatterbox](https://github.com/resemble-ai/chatterbox) (a ~10-second clip of you talking). It needs a lot more memory (2–3 GB) and disk.
- **Other languages.** Kokoro also has Spanish, French, Hindi, Italian, Japanese, Brazilian Portuguese and Chinese voices; `speak.py` would need the matching language code. Indonesian isn't available yet.

## Credits

- [Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M) by hexgrad (Apache-2.0): the voice.
- [kokoro-onnx](https://github.com/thewh1teagle/kokoro-onnx) by thewh1teagle (MIT): the fast runtime and model files.

This is a personal project, not made by or affiliated with Anthropic. MIT licence.
