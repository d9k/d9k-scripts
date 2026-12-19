#!/bin/bash

set -euo pipefail

function echoerr {
  printf "%s\n" "$*" >&2;
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "${SCRIPT_DIR}/../.." && pwd)"
TEST_SUBJECT="${REPO_ROOT}/rename-add-date"

echoerr "# Test subject:"
echoerr "${TEST_SUBJECT}"

TEMPLATE="${SCRIPT_DIR}/test-file.txt.template"
TEST_FILE="${SCRIPT_DIR}/test-file.txt"
TEST_FILE_BASENAME="$(basename -- "${TEST_FILE}")"

echoerr
echoerr "# Preparing test:"
( set -x; cp "${TEMPLATE}" "${TEST_FILE}" )

TEST_COMMAND="${TEST_SUBJECT} ${TEST_FILE}"

echoerr
echoerr "# Actual test:"
echoerr "+ ${TEST_COMMAND}"

RENAMED="$(eval "${TEST_COMMAND}")"

echoerr
echoerr "# Output:"
echoerr "${RENAMED}"

echoerr
echoerr "# State after test:"
( set -x; ls -l "${SCRIPT_DIR}" >&2 )

RENAMED_BASENAME="$(basename -- "${RENAMED}")"

if [[ ! -f "${RENAMED}" ]]; then
  echoerr "FAIL: renamed file not found: ${RENAMED}"
  exit 100
fi

if [[ -e "${TEST_FILE}" ]]; then
  echoerr "FAIL: old file still exists: ${TEST_FILE}"
  exit 200
fi

if [[ "${RENAMED_BASENAME}" != test-file_*.txt ]]; then
  echoerr "FAIL: unexpected filename ${RENAMED_BASENAME}"
  exit 300
fi

echoerr
echoerr "# Test result:"
echo "OK: renamed to ${RENAMED_BASENAME} from ${TEST_FILE_BASENAME}."

echoerr
echoerr "# Cleaning:"
echoerr "Deleting test file..."

( set -x; rm -- "${RENAMED}" )

exit 0
