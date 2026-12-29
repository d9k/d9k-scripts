#!/usr/bin/env bash

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"
AI_AGENT_VISIBLE_PATH="$HOME/ai-agent-visible"

function echoerr {
  printf "%s\n" "$*" >&2;
}

echo "## Writable symlinks under $AI_AGENT_VISIBLE_PATH:"
echo
SYMLINKS="$(find "$AI_AGENT_VISIBLE_PATH" -type l 2>/dev/null || true)"
if [[ -z "$SYMLINKS" ]]; then
  echo -e "(None)\n"
else
  while IFS= read -r LINK; do
    echo "- $LINK ->\n\n    $(readlink -f "$LINK")"
  done <<< "$SYMLINKS"
fi

# echo
echo "## Read-only mounts under $AI_AGENT_VISIBLE_PATH:"
echo
MOUNTS="$(findmnt -rn -o TARGET,SOURCE 2>/dev/null | grep -F "$AI_AGENT_VISIBLE_PATH" || true)"
if [[ -z "$MOUNTS" ]]; then
  echo "  (none)"
else
  while IFS= read -r LINE; do
    TARGET="$(printf "%s" "$LINE" | cut -d' ' -f1)"
    SOURCE="$(printf "%s" "$LINE" | cut -d' ' -f2-)"
    DEVICE="$(printf "%s" "$SOURCE" | sed 's/\[.*\]//')"
    BRACKET_PATH="$(printf "%s" "$SOURCE" | sed -n 's/^.*\[\(.*\)\].*$/\1/p')"
    if [[ -n "$BRACKET_PATH" ]]; then
      echo -e "- $TARGET\n    -> $BRACKET_PATH from $DEVICE\n"
    else
      echo -e "- $TARGET\n    -> $SOURCE\n"
    fi
  done <<< "$MOUNTS"
fi

