#!/bin/bash

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

CHAT_NAME="$1"

function echoerr {
  printf "%s\n" "$*" >&2;
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=100
  fi

  echoerr "Usage: $SCRIPT_NAME CHAT_NAME"
  exit $EXIT_CODE
}

if [[ -z "$CHAT_NAME" ]]; then
  help_exit
fi

$SCRIPT_DIR/firefox-telegram-switch-to-chat.sh "$CHAT_NAME"

# The userscript searches the chat and clicks its row
sleep 2.5

# shift+Insert pastes the clipboard without touching it, and unlike ctrl+v it is layout-independent
xdotool key shift+Insert

sleep 0.2
xdotool key Return
