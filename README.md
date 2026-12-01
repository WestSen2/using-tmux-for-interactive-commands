# Interactive Commands with tmux

A skill-only Kimi plugin for controlling terminal programs that require interactive input. It uses detached tmux sessions to start REPLs, editors, interactive Git commands, and terminal interfaces, send keystrokes, capture visible output, and clean up the session afterward.

## Requirements

- A Unix-like host such as macOS or Linux
- Bash
- `tmux` installed and available on `PATH`

Check the dependency with `tmux -V`. This package does not install or bundle tmux. Native Windows is not supported.

## Manual installation for Kimi Code

From this plugin's root directory, copy the skill into Kimi Code's user skill directory:

```bash
mkdir -p ~/.kimi-code/skills
cp -R skills/using-tmux-for-interactive-commands ~/.kimi-code/skills/
```

The resulting skill definition should be at `~/.kimi-code/skills/using-tmux-for-interactive-commands/SKILL.md`, with the wrapper beside it under `scripts/`.

Kimi Code also supports `~/.agents/skills/` for portable user skills and `.kimi-code/skills/` or `.agents/skills/` for project skills. Invoke the installed skill manually with `/skill:using-tmux-for-interactive-commands`.

## Usage examples

Ask Kimi naturally:

- “Use tmux to start a Python REPL, calculate `math.pi`, show the output, and clean up the session.”
- “Control this interactive terminal program without blocking my terminal. Inspect each screen before sending the next input.”
- “Help me with this interactive Git command, but ask before any history-changing or destructive step.”

The agent uses `scripts/tmux-wrapper.sh` from the installed skill. For direct use, run from the skill directory and give the task a unique label:

```bash
set -euo pipefail
LABEL="python-repl-$(date +%s)-$$-$RANDOM"
cleanup() {
  bash scripts/tmux-wrapper.sh stop "$LABEL" >/dev/null 2>&1 || true
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

bash scripts/tmux-wrapper.sh start "$LABEL" python3 -i
bash scripts/tmux-wrapper.sh send "$LABEL" 'import math' Enter
bash scripts/tmux-wrapper.sh send "$LABEL" 'print(math.pi)' Enter
bash scripts/tmux-wrapper.sh capture "$LABEL"

cleanup
trap - EXIT HUP INT TERM
```

The wrapper also supports `list`. Its `stop` action is idempotent and only targets the named session on the skill's private socket.

## Safety

- Sessions use a dedicated per-user tmux socket and a `kimi-` name prefix. Unique labels and exact target matching prevent accidental reuse or prefix matches.
- Always use the cleanup pattern in `SKILL.md`: an `EXIT` trap plus handlers for common catchable signals. Do not leave owned sessions running after success or failure.
- Ask for confirmation before input that deletes or overwrites data, rewrites Git history, changes software installations, or makes other destructive changes. An explicit request for the exact operation is sufficient confirmation.
- Save authorized changes before stopping a session. Terminating tmux can discard unsaved state.
- Never use `tmux kill-server` or target unrelated sessions on the user's default socket.
- Captured panes can expose sensitive data. Avoid passwords, tokens, and unnecessary reproduction of private output.

## Limitations

The wrapper captures the visible pane as text, not complete scrollback, graphics, or a faithful recording of terminal control sequences. Program behavior can vary with terminal dimensions, environment variables, tmux version, and user tmux configuration. A detached session is not automatically visible in the user's terminal.

Cleanup traps handle normal exits, failures, and common catchable signals. They cannot run after `SIGKILL`, power loss, or a system crash. In those cases, run `bash scripts/tmux-wrapper.sh list` from the skill directory and stop only stale sessions owned by this skill.

## License and attribution

The original skill and wrapper are by Jesse Vincent and licensed under the MIT License. See `LICENSE` for the full license and `ATTRIBUTION.md` for the exact upstream revision and porting changes.
