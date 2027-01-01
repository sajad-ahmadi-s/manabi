#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
if [ ! -f ../ui_kit/pubspec.yaml ]; then
  echo "Missing sibling ui_kit checkout. See README.md." >&2
  exit 1
fi
flutter pub get --enforce-lockfile
flutter analyze
flutter test
