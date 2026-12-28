#!/usr/bin/env bash

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"
AI_AGENT_VISIBLE_PATH="$HOME/ai-agent-visible"

WRITABLE=

function echoerr {
  printf "%s\n" "$*" >&2;
}

function list_exit { EXIT_CODE="$1";
  echoerr
  ( set -x; "$SCRIPT_DIR/ai-agent-visible-list.sh" )
  if [[ -n "$EXIT_CODE" ]]; then
    exit "$EXIT_CODE"
  fi
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=100
  fi

  echoerr "Usage: $SCRIPT_NAME [--writable] SRC [DEST_SUBPATH]"
  exit "$EXIT_CODE"
}

while [[ $# > 0 ]]; do
    OPTION="$1"

    case "$OPTION" in
        --writable)
            WRITABLE=1
            ;;
        -h|--help)
            help_exit 100
            ;;
        -*)
            echoerr "Error: unknown option \"$OPTION\""
            help_exit 100
            ;;
        *)
            break
            ;;
    esac
    shift
done

if [[ "$#" -lt 1 ]]; then
    help_exit 100
fi

SRC_PATH="$1"
DEST_SUBPATH="$2"

if [[ ! -e "$SRC_PATH" && ! -L "$SRC_PATH" ]]; then
  echoerr "Error: source does not exist: $SRC_PATH"
  exit 200
fi

SRC_ABS_PATH="$(realpath "$SRC_PATH")"
SRC_BASENAME="$(basename "$SRC_ABS_PATH")"

DEST_ABS_PATH="$AI_AGENT_VISIBLE_PATH"
if [[ -z "$DEST_SUBPATH" ]]; then
  DEST_ABS_PATH="$DEST_ABS_PATH/$SRC_BASENAME"
else
  DEST_ABS_PATH="$DEST_ABS_PATH/$DEST_SUBPATH"
fi
# if [[ -d "$SRC_ABS_PATH" ]]; then
DEST_ABS_PATH="$DEST_ABS_PATH/$SRC_BASENAME"
# fi

mkdir -p "$(dirname "$DEST_ABS_PATH")"

if [[ -n "$WRITABLE" ]]; then
  if [[ -L "$DEST_ABS_PATH" ]]; then
    rm "$DEST_ABS_PATH"
  fi

  ln -s "$SRC_ABS_PATH" "$DEST_ABS_PATH" || exit 300

  list_exit 0
fi

if [[ -d "$SRC_ABS_PATH" ]]; then
  mkdir -p "$DEST_ABS_PATH"
else
  touch "$DEST_ABS_PATH"
fi

mountpoint -q "$DEST_ABS_PATH" && sudo umount "$DEST_ABS_PATH"

( set -x; sudo mount --bind "$SRC_ABS_PATH" "$DEST_ABS_PATH" ) || exit 300

( set -x; sudo mount -o remount,ro,bind "$DEST_ABS_PATH" ) || exit 400

list_exit
