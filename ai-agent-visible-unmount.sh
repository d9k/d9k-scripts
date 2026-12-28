#!/usr/bin/env bash

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
AI_AGENT_VISIBLE_PATH="$HOME/ai-agent-visible"

function echoerr {
  printf "%s\n" "$*" >&2;
}

function list_exit { EXIT_CODE="$1";
  echoerr
  ( set -x; "$SCRIPT_DIR/ai-agent-visible-list.sh" )
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=0
  fi
  exit "$EXIT_CODE"
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=100
  fi

  echoerr "Usage: $SCRIPT_NAME TARGET"
  exit "$EXIT_CODE"
}

if [[ "$#" -ne 1 ]]; then
  help_exit 100
fi

TARGET="$1"
if [[ "$TARGET" != /* ]]; then
  TARGET="$PWD/$TARGET"
fi

if [[ "$TARGET" != "$AI_AGENT_VISIBLE_PATH"* ]]; then
  echoerr "Error: target must be under $AI_AGENT_VISIBLE_PATH"
  exit 200
fi

if [[ -L "$TARGET" ]]; then
  if ! rm "$TARGET"; then
    echoerr "Error: failed to remove symlink: $TARGET"
    exit 300
  fi
elif mountpoint -q "$TARGET"; then
  if ! sudo umount "$TARGET"; then
    echoerr "Error: failed to unmount: $TARGET"
    exit 400
  fi

  if [[ -d "$TARGET" ]]; then
    rmdir "$TARGET"
  elif [[ -f "$TARGET" ]] && [[ ! -s "$TARGET" ]]; then
    rm "$TARGET"
  fi
else
  echoerr "Error: target is not a mount or symlink: $TARGET"
  list_exit 500
fi

PARENT_DIR="$(dirname "$(realpath "$TARGET")")"
echoerr "PARENT_DIR: $PARENT_DIR"
if [[ "$PARENT_DIR" != "$AI_AGENT_VISIBLE_PATH" && "$PARENT_DIR" == "$AI_AGENT_VISIBLE_PATH"/* ]]; then
  rmdir "$PARENT_DIR" 2>/dev/null
fi

list_exit
