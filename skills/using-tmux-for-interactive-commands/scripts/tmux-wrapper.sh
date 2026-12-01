#!/usr/bin/env bash
# Control isolated interactive tmux sessions for Kimi.
# Adapted from Jesse Vincent's tmux-wrapper.sh.
# Copyright (c) 2025 Jesse Vincent. MIT License; see LICENSE at the plugin root.

set -euo pipefail

PROGRAM="${0##*/}"
SOCKET_NAME="kimi-work-$(id -u)"
SESSION_PREFIX="kimi-"
ACTION="${1:-}"
LABEL="${2:-}"

usage() {
  cat <<EOF
Usage: $PROGRAM <action> [label] [args...]

Actions:
  start <label> [command] [args...]  Start an isolated detached session
  send <label> <input> [keys...]     Send text and tmux key names
  capture <label>                    Print the visible pane
  stop <label>                       Stop the owned session; safe to repeat
  list                               List sessions owned by this wrapper

Labels must start with a letter or digit and contain at most 48 letters,
digits, underscores, or hyphens. Use a unique label for every task.

Examples:
  $PROGRAM start python-repl-1700000000-1234 python3 -i
  $PROGRAM send python-repl-1700000000-1234 'print("hello")' Enter
  $PROGRAM capture python-repl-1700000000-1234
  $PROGRAM stop python-repl-1700000000-1234
EOF
}

fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

if [[ "$ACTION" == "-h" || "$ACTION" == "--help" || "$ACTION" == "help" ]]; then
  usage
  exit 0
fi

if ! command -v tmux >/dev/null 2>&1; then
  printf 'Error: tmux is required on this Unix-like host and must be on PATH.\n' >&2
  exit 127
fi

tmux_cmd() {
  tmux -L "$SOCKET_NAME" "$@"
}

validate_label() {
  local label="$1"
  if [[ ! "$label" =~ ^[A-Za-z0-9][A-Za-z0-9_-]{0,47}$ ]]; then
    fail "invalid label '$label'; use 1-48 letters, digits, underscores, or hyphens and start with a letter or digit"
  fi
}

session_exists() {
  local session="$1"
  tmux_cmd has-session -t "=$session" 2>/dev/null
}

require_session() {
  local session="$1"
  if ! session_exists "$session"; then
    fail "owned session '$session' is not running"
  fi
}

capture_session() {
  local session="$1"
  printf 'Session: %s\n---\n' "$session"
  tmux_cmd capture-pane -p -t "=$session"
}

case "$ACTION" in
  start)
    validate_label "$LABEL"
    shift 2
    if (( $# == 0 )); then
      set -- "${SHELL:-/bin/sh}"
    fi

    SESSION="$SESSION_PREFIX$LABEL"
    if session_exists "$SESSION"; then
      fail "owned session '$SESSION' already exists; choose a new unique label"
    fi

    # tmux accepts one shell command. Quote each original argument separately.
    printf -v COMMAND_LINE '%q ' "$@"
    COMMAND_LINE="${COMMAND_LINE% }"
    if ! tmux_cmd new-session -d -s "$SESSION" "$COMMAND_LINE"; then
      fail "could not start owned session '$SESSION'"
    fi

    sleep 0.3
    if ! session_exists "$SESSION"; then
      fail "command exited during startup; session '$SESSION' is no longer running"
    fi
    capture_session "$SESSION"
    ;;

  send)
    validate_label "$LABEL"
    shift 2
    if (( $# == 0 )); then
      fail "send requires text or at least one tmux key name"
    fi

    SESSION="$SESSION_PREFIX$LABEL"
    require_session "$SESSION"
    tmux_cmd send-keys -t "=$SESSION" -- "$@"
    sleep 0.2
    capture_session "$SESSION"
    ;;

  capture)
    if (( $# != 2 )); then
      fail "capture requires exactly one label"
    fi
    validate_label "$LABEL"
    SESSION="$SESSION_PREFIX$LABEL"
    require_session "$SESSION"
    capture_session "$SESSION"
    ;;

  stop)
    if (( $# != 2 )); then
      fail "stop requires exactly one label"
    fi
    validate_label "$LABEL"
    SESSION="$SESSION_PREFIX$LABEL"
    if session_exists "$SESSION"; then
      tmux_cmd kill-session -t "=$SESSION"
      printf 'Stopped owned session: %s\n' "$SESSION"
    else
      printf 'Owned session is already stopped: %s\n' "$SESSION"
    fi
    ;;

  list)
    if (( $# != 1 )); then
      fail "list does not accept a label or other arguments"
    fi

    FOUND=0
    if SESSIONS="$(tmux_cmd list-sessions -F '#{session_name}' 2>/dev/null)"; then
      while IFS= read -r SESSION; do
        case "$SESSION" in
          "$SESSION_PREFIX"*)
            printf 'Session: %s\n' "$SESSION"
            FOUND=1
            ;;
        esac
      done <<< "$SESSIONS"
    fi
    if (( FOUND == 0 )); then
      printf 'No active sessions owned by this wrapper.\n'
    fi
    ;;

  *)
    usage >&2
    exit 2
    ;;
esac
