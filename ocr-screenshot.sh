#!/bin/bash

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

LIB_DIR="$SCRIPT_DIR/lib"

source "$LIB_DIR/ask_continue.inc.sh"

SCREENSHOT_OCR_ABS_PATH="$HOME/screenshots/ocr"
DATE_STR="$(date +%Y-%m-%d_%H-%M-%S)"
SCREENSHOT_ABS_PATH="$SCREENSHOT_OCR_ABS_PATH/${DATE_STR}.png"
OCR_SCRIPT_ABS_PATH="$SCRIPT_DIR/ocr"
IMG_INVERT_SCRIPT_ABS_PATH="$SCRIPT_DIR/img-invert.sh"
INVERTED_ABS_PATH="$SCREENSHOT_OCR_ABS_PATH/${DATE_STR}.invert.png"
SCREENSHOT_DIR_PATH=$(dirname "$SCREENSHOT_ABS_PATH")
SCREENSHOT_NAME_WITH_EXT=$(basename "$SCREENSHOT_ABS_PATH")
SCREENSHOT_EXTENSION=$(echo "$SCREENSHOT_NAME_WITH_EXT" | rev | cut -f 1 -d '.' | rev)
SCREENSHOT_NAME_NO_EXT=$(echo "$SCREENSHOT_NAME_WITH_EXT" | sed -e "s/\.${SCREENSHOT_EXTENSION}$//g")
NORMAL_TXT_ABS_PATH="$SCREENSHOT_DIR_PATH/$SCREENSHOT_NAME_NO_EXT.txt"
INVERTED_TXT_ABS_PATH="$SCREENSHOT_DIR_PATH/$SCREENSHOT_NAME_NO_EXT.invert.txt"
COMBINED_TXT_ABS_PATH="$SCREENSHOT_DIR_PATH/$SCREENSHOT_NAME_NO_EXT.combined.txt"

function echoerr {
  printf "%s\n" "$*" >&2;
}

if ! command -v shutter &> /dev/null ;then
  echoerr "Error: shutter command could not be found!"
  exit 100
fi

mkdir -p "$SCREENSHOT_OCR_ABS_PATH"

killall shutter &> /dev/null
sleep 1

shutter \
  --select \
  --delay=0 \
  --exit_after_capture \
  --output="$SCREENSHOT_ABS_PATH"

if [[ ! -f "$SCREENSHOT_ABS_PATH" ]]; then
  echoerr "Error: screenshot file \"$SCREENSHOT_ABS_PATH\" was not created!"
  exit 200
fi

EDITOR="" bash "$OCR_SCRIPT_ABS_PATH" "$SCREENSHOT_ABS_PATH"

if [[ ! -f "$NORMAL_TXT_ABS_PATH" ]]; then
  echoerr "Error: normal OCR output \"$NORMAL_TXT_ABS_PATH\" not found!"
  exit 250
fi

echo "## OCR result:"
cat "$NORMAL_TXT_ABS_PATH"

PLAN_INVERTED_OCR_RESULT=$(ask_continue "do inverted OCR")

if [[ "$PLAN_INVERTED_OCR_RESULT" != "1" ]]; then
  if [[ -n "$EDITOR" ]]; then
    $EDITOR "$NORMAL_TXT_ABS_PATH"
  fi
  exit
fi

echo
echo "Doing inverted OCR..."

bash "$IMG_INVERT_SCRIPT_ABS_PATH" "$SCREENSHOT_ABS_PATH"

EDITOR="" bash "$OCR_SCRIPT_ABS_PATH" "$INVERTED_ABS_PATH"

if [[ ! -f "$INVERTED_TXT_ABS_PATH" ]]; then
  echoerr "Error: inverted OCR output \"$INVERTED_TXT_ABS_PATH\" not found!"
  exit 300
fi

echo "## Inverted OCR result:"
cat "$INVERTED_TXT_ABS_PATH"

{
  cat "$NORMAL_TXT_ABS_PATH"
  echo
  echo "---------------------------------------------"
  echo "--           I N V E R T E D :             --"
  echo "---------------------------------------------"
  cat "$INVERTED_TXT_ABS_PATH"
} > "$COMBINED_TXT_ABS_PATH"

echo "Combined output:"
echo "$COMBINED_TXT_ABS_PATH"

if [[ -n "$EDITOR" ]]; then
  $EDITOR "$COMBINED_TXT_ABS_PATH"
fi
