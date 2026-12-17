#!/bin/bash

set -euo pipefail

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

function echoerr {
  printf "%s\n" "$*" >&2;
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=1
  fi

  echoerr "Usage: ${SCRIPT_NAME} [-y|--yes]"
  exit "$EXIT_CODE"
}

AUTO_YES=0

while [[ $# > 0 ]]; do
    OPTION="$1"

    case "$OPTION" in
        -y|--yes)
            AUTO_YES=1
        ;;
        -h|--help)
            help_exit
        ;;
        *)
          if [[ "${OPTION:0:1}" == "-" ]]; then
            echoerr "Error: unknown option \"$OPTION\""
            help_exit
          else
            break
          fi
        ;;
    esac
    shift
done

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

TEMPLATE="$SCRIPT_DIR/test-data.md.template"
OUT="$SCRIPT_DIR/out.md"

cp "$TEMPLATE" "$OUT"

if [[ "$AUTO_YES" -eq 1 ]]; then
  printf 'y\n' | python3 "$REPO_ROOT/markdown-tables-format.py" "$OUT"
else
  python3 "$REPO_ROOT/markdown-tables-format.py" "$OUT"
fi

echo "---"
echo "Result written to: $OUT"
cat "$OUT"
