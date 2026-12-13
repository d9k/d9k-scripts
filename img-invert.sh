#!/bin/bash

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

function echoerr {
  printf "%s\n" "$*" >&2;
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=1
  fi

  echoerr "Usage: $SCRIPT_NAME FILE_PATH"
  exit $EXIT_CODE
}

FILE_REL_PATH="$1"

if [[ -z "$FILE_REL_PATH" ]]; then
  help_exit 100
fi

FILE_ABS_PATH=$(readlink -f "$FILE_REL_PATH")

if [[ ! -f "$FILE_ABS_PATH" ]]; then
  echoerr "Error: file \"$FILE_ABS_PATH\" not found!"
  exit 150
fi

FILE_DIR_PATH=$(dirname "$FILE_ABS_PATH")
FILE_NAME_WITH_EXT=$(basename "$FILE_ABS_PATH")

FILE_EXTENSION=$(echo "$FILE_NAME_WITH_EXT" | rev | cut -f 1 -d '.' | rev)
FILE_NAME_NO_EXT=$(echo "$FILE_NAME_WITH_EXT" | sed -e "s/\.${FILE_EXTENSION}$//g")

INVERTED_ABS_PATH="$FILE_DIR_PATH/$FILE_NAME_NO_EXT.invert.$FILE_EXTENSION"

if ! command -v convert &> /dev/null ;then
  echoerr "Error: convert (ImageMagick) command could not be found!"
  exit 200
fi

convert "$FILE_ABS_PATH" -negate "$INVERTED_ABS_PATH"

echo "$INVERTED_ABS_PATH"
