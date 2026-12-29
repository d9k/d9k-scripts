#!/usr/bin/env bash

SKILL_SOURCE_ABS_PATH="$(realpath ".ai-private/skills")"
SKILL_TARGET_ABS_PATH="$PWD/.roo/skills"

function echoerr {
  printf "%s\n" "$*" >&2;
}

if [[ ! -d "$SKILL_SOURCE_ABS_PATH" ]]; then
  echoerr "Error: source directory does not exist: $SKILL_SOURCE_ABS_PATH"
  exit 200
fi

mkdir -p "$PWD/.roo"

if [[ -L "$SKILL_TARGET_ABS_PATH" ]]; then
  echoerr "Symlink already exists:"
  echoerr $(ls -l "$SKILL_TARGET_ABS_PATH")
  echoerr "Deleting existing symlink..."
  ( set -x; rm "$SKILL_TARGET_ABS_PATH" )
elif [[ -e "$SKILL_TARGET_ABS_PATH" ]]; then
  echoerr "Error: target already exists and is not a symlink: $SKILL_TARGET_ABS_PATH"
  exit 300
fi

( set -x; ln -s "$SKILL_SOURCE_ABS_PATH" "$SKILL_TARGET_ABS_PATH" ) || {
  echoerr "Error: failed to create symlink: $SKILL_TARGET_ABS_PATH"
  exit 400
}

echo "Created symlink: $SKILL_TARGET_ABS_PATH -> $SKILL_SOURCE_ABS_PATH"
