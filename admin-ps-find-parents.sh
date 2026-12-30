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

PIDS_CSV=$(echo "$FOUND_PIDS" | tr '\n' ',' | sed 's/,$//')
FOREST_PIDS=$(ps -eo pid=,ppid= | awk -v list="$PIDS_CSV" '
  BEGIN { split(list, a, ","); for (i in a) target[a[i]]=1 }
  { ppid[$1]=$2 }
  END {
    for (p in target) {
      while (p > 0 && !(p in seen)) {
        seen[p]=1; print p; p=ppid[p]
      }
    }
  }' | tr '\n' ',' | sed 's/,$//')

ps -o pid,ppid,user,args --forest -p "$FOREST_PIDS"
