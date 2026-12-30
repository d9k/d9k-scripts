#!/bin/bash

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

function echoerr {
  printf "%s\n" "$*" >&2
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=1
  fi

  echoerr "Usage: $SCRIPT_NAME PID_OR_PROCESS_NAME"
  exit "$EXIT_CODE"
}

PID_OR_PROCESS_NAME="$1"

if [[ -z "$PID_OR_PROCESS_NAME" ]]; then
  help_exit 100
fi

if [[ "$PID_OR_PROCESS_NAME" =~ ^[0-9]+$ ]]; then
  PID="$PID_OR_PROCESS_NAME"
  pstree -aps "$PID"
  exit 0
fi

FOUND_PIDS=$(ps -eo pid=,comm= | grep -F -- "$PID_OR_PROCESS_NAME" | awk '{print $1}')

if [[ -z "$FOUND_PIDS" ]]; then
  echoerr "Error: no processes matching \"$PID_OR_PROCESS_NAME\""
  exit 150
fi

while IFS= read -r PID; do
  [[ -n "$PID" ]] || continue
  pstree -aps "$PID"
done <<< "$FOUND_PIDS"
