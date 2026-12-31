#!/bin/bash

SCRIPT_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"


function echoerr {
  printf "%s\n" "$*" >&2;
}

function help_exit { EXIT_CODE="$1";
  if [[ -z "$EXIT_CODE" ]]; then
    EXIT_CODE=1
  fi

  echoerr "Usage: cat <file.md> | $SCRIPT_NAME [--debug]"
  exit $EXIT_CODE
}

ARGS_TO_PASS=()
for arg in "$@"; do
  if [[ "$arg" == "--debug" || "$arg" == "--reasoning" ]]; then
    ARGS_TO_PASS+=("$arg")
  else
    echoerr "Error: unknown argument: $arg"
    help_exit 100
  fi
done

INPUT=$(< /dev/stdin)

if [[ -z "$INPUT" ]]; then
  echoerr "Error: no input on stdin"
  help_exit 100
fi

PROMPT=$(cat <<'EOF'
Нужно поправить markdown-текст.
Выдели программный код обратными кавычками. Multiline-код должен быть в тройных обратных кавычках (одинарные убрать, если не нужны по смыслу, внутри тройных).
Поправь синтаксические ошибки (например, лишний пробел перед запятой).
Маркер списка может быть только от markdown: "- ".
Нельзя менять слова!
Без рассуждений!
Верни мне только готовый результат:
EOF
)$(printf '```\n%s\n```' "$INPUT")

exec "$SCRIPT_DIR/ai-polza-request.gorun" "${ARGS_TO_PASS[@]}" <<< "$PROMPT"
