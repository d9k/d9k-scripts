#!/bin/bash

function ask_continue {
  local ACTION_NAME=$1
  if [[ -z "${ACTION_NAME}" ]]; then
    ACTION_NAME="continue"
  fi

  read -n 1 -r -p "Press \"y\" to ${ACTION_NAME}: " input

  echo >&2

  if [ "$input" != "Y" ] && [ "$input" != "y" ] && [ "$input" != "д" ] && [ "$input" != "Д" ]; then
    exit
  fi
}

command -v pdf2img >/dev/null || {
  ask_continue "install pdf-to-img (npm install -g pdf-to-img)"
  npm install -g pdf-to-img
}

if [[ $# -eq 0 ]]; then
  pdf2img -h
  exit
fi

set -x
pdf2img --format jpg "$@"
