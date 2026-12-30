#!/bin/bash

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

HIGH_USAGE_THRESHOLD="${1:-70}"
CHECK_COUNT=5
CHECK_INTERVAL=1

function echoerr {
  printf "%s\n" "$*" >&2
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=1
  fi

  echoerr "Usage: $SCRIPT_NAME [HIGH_USAGE_THRESHOLD]"
  exit "$EXIT_CODE"
}

function ask_continue {
  local ACTION_NAME=$1
  if [[ -z "${ACTION_NAME}" ]]; then
    ACTION_NAME="continue"
  fi

  read -n 1 -r -p "Press \"y\" to ${ACTION_NAME}: " input
  echo >&2

  if [ "$input" != "Y" ] && [ "$input" != "y" ]; then
    exit 1
  fi
}

if [[ -n "${1}" && ! "${1}" =~ ^[0-9]+$ ]]; then
  help_exit 100
fi

function join_by_comma_to_string {
  local IFS=,
  echo "$*"
}

printf "Gathering process usage info" >&2

HIGH_USAGE_PIDS=$(ps -eo pid=,pcpu= --sort=-pcpu | awk -v threshold="$HIGH_USAGE_THRESHOLD" '$2 >= threshold {print $1}')

NEW_HIGH_USAGE_PIDS=()
while IFS= read -r pid; do
  [[ -n "$pid" ]] && NEW_HIGH_USAGE_PIDS+=("$pid")
done <<< "$HIGH_USAGE_PIDS"

printf "." >&2

for i in $(seq 2 "$CHECK_COUNT"); do
  [[ -z "${NEW_HIGH_USAGE_PIDS[*]}" ]] && break

  sleep "$CHECK_INTERVAL"

  PIDS_STRING_COMMA_SEPARATED=$(join_by_comma_to_string "${NEW_HIGH_USAGE_PIDS[@]}")
  CURRENT_PIDS=$(ps -p "$PIDS_STRING_COMMA_SEPARATED" -eo pid=,pcpu= 2>/dev/null | awk -v threshold="$HIGH_USAGE_THRESHOLD" '$2 >= threshold {print $1}')

  NEW_PIDS=()
  while IFS= read -r pid; do
    [[ -n "$pid" ]] && NEW_PIDS+=("$pid")
  done <<< "$CURRENT_PIDS"

  NEW_HIGH_USAGE_PIDS=("${NEW_PIDS[@]}")

  printf "." >&2
done

echoerr

if [[ -z "${NEW_HIGH_USAGE_PIDS[*]}" ]]; then
  echo "No processes above ${HIGH_USAGE_THRESHOLD}% CPU usage"
  exit 0
fi

PIDS_STRING_COMMA_SEPARATED=$(join_by_comma_to_string "${NEW_HIGH_USAGE_PIDS[@]}")
PS_OUTPUT=$(ps -p "$PIDS_STRING_COMMA_SEPARATED" -o pid,pcpu,comm 2>/dev/null)
echo "$PS_OUTPUT"

ask_continue "kill these processes with sudo kill -9"

for pid in "${NEW_HIGH_USAGE_PIDS[@]}"; do
  sudo kill -9 "$pid"
done
