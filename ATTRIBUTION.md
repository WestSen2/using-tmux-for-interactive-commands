# Attribution

## Upstream source

- Project: `superpowers-lab`
- Original author: Jesse Vincent
- Copyright: Copyright (c) 2025 Jesse Vincent
- Repository: https://github.com/obra/superpowers-lab
- Exact source directory: https://github.com/obra/superpowers-lab/tree/51111f74f24058117752d9aa917cb19859f8ec86/skills/using-tmux-for-interactive-commands
- Upstream commit: `51111f74f24058117752d9aa917cb19859f8ec86`
- Original `SKILL.md`: https://github.com/obra/superpowers-lab/blob/51111f74f24058117752d9aa917cb19859f8ec86/skills/using-tmux-for-interactive-commands/SKILL.md
- Original `tmux-wrapper.sh`: https://github.com/obra/superpowers-lab/blob/51111f74f24058117752d9aa917cb19859f8ec86/skills/using-tmux-for-interactive-commands/tmux-wrapper.sh
- License: MIT License. The complete upstream license and copyright notice are preserved in this package's root `LICENSE` file.

## Modifications for Kimi

- Generated the skill-only plugin scaffold and localization structure with Kimi's official plugin generator.
- Rewrote the generated skill stub as a Kimi workflow while retaining the upstream detached-session, `send-keys`, and `capture-pane` approach.
- Bundled `tmux-wrapper.sh` at `skills/using-tmux-for-interactive-commands/scripts/tmux-wrapper.sh` and replaced the stale author-machine path with paths relative to the installed skill.
- Removed source-platform-specific wording and retained only the portable Kimi skill frontmatter.
- Added tmux dependency checks, strict action and label validation, safe argument quoting without `eval`, exact session targeting, and clearer errors.
- Added a dedicated per-user tmux socket, a `kimi-` session prefix, unique-label guidance, collision checks, filtered listing, and idempotent cleanup limited to owned sessions.
- Added mandatory `EXIT` and common-signal cleanup patterns, explicit stale-session recovery for uncatchable failures, and confirmation requirements for destructive operations.
- Added usage, safety, dependency, installation, and runtime limitation documentation in `README.md`.
- Fully translated `locales/zh-CN.json`, including `tryPrompts` and `skillOverrides`, without changing its keys.

The upstream source snapshot was used read-only and is not modified by this port.
