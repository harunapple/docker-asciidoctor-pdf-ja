#!/usr/bin/env bash
set -euo pipefail

BUNDLE_EXEC_COMMANDS="asciidoctor asciidoctor-pdf"
USE_BUNDLE_EXEC=false
for cmd in $BUNDLE_EXEC_COMMANDS; do
  if [ "$1" = "$cmd" ]; then
    USE_BUNDLE_EXEC=true
    break
  fi
done

if [ "$USE_BUNDLE_EXEC" = "true" ]; then
  exec bundle exec "$@"
else
  exec "$@"
fi
