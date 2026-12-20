#!/bin/bash

# Extract user prompts from a Zoo Code UI debug log (JSON).
#
# Usage:
#   ai-get-user-prompts-from-zoo-code-ui-log.sh <log-file.json>
#
# Prints each user prompt (say="text" and say="user_feedback"), one per line,
# in the order they appear in the log.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
SCRIPT_NAME="$(basename "$0")"

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=1
  fi
  echo "Usage: $SCRIPT_NAME <log-file.json>" >&2
  exit "$EXIT_CODE"
}

if [[ $# -ne 1 ]]; then
  help_exit
fi

LOG_FILE="$1"

if [[ ! -f "$LOG_FILE" ]]; then
  echo "Error: file not found: $LOG_FILE" >&2
  exit 1
fi

command -v jq >/dev/null 2>&1 || {
  echo "Error: jq is required but not found in PATH" >&2
  exit 1
}

# Validate JSON
if ! jq -e . "$LOG_FILE" >/dev/null 2>&1; then
  echo "Error: not valid JSON: $LOG_FILE" >&2
  exit 1
fi

jq -r '[.[] | select(.type == "say" and (.say == "text" or .say == "user_feedback")) | .text] | join("\n\n") + "\n"' "$LOG_FILE"
