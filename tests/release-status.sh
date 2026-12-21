#!/usr/bin/env bash
# SPDX-FileCopyrightText: Cyberismo Ltd and contributors
# SPDX-License-Identifier: AGPL-3.0-only
#
# Tests for the CI/CD command on the release status page
# (secdeva/reports/releaseStatus).
#
# Run from the project root:
#
#     tests/release-status.sh
#
# Set CYBERISMO to the command to use, if it is not "cyberismo". The report
# needs a Cyberismo version with the shellEscape helper.
#
# The test copies the project to a temporary folder, makes a release a Draft
# with a version that has shell characters, and renders the release status
# page. A shell must read the instance in the command as the version itself,
# and run nothing in it.
#
# The test passes when it prints "PASS" and exits with 0.

set -uo pipefail

CYBERISMO="${CYBERISMO:-cyberismo}"
ROOT="$(pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

PROJECT="$WORK/project"
mkdir -p "$PROJECT"
cp -R "$ROOT/.cards" "$ROOT/cardRoot" "$PROJECT/"

RELEASE=secdeva_eu8q20ff
VERSION="\$(touch $WORK/marker) \`touch $WORK/marker\` \"a\" 'b' \\ ; & | *"
INDEX=$(find "$PROJECT/cardRoot" -path "*/$RELEASE/index.json")
VERSION="$VERSION" node -e '
  const fs = require("node:fs");
  const card = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
  card.workflowState = "Draft";
  card["secdeva/fieldTypes/version"] = process.env.VERSION;
  fs.writeFileSync(process.argv[1], JSON.stringify(card, null, 4));
' "$INDEX"

OUT="$WORK/status.adoc"
if ! (cd "$PROJECT" && "$CYBERISMO" report secdeva/reports/releaseStatus \
  --card "$RELEASE" "$OUT" >"$WORK/log.txt" 2>&1); then
  echo "FAIL: the report did not render: $(cat "$WORK/log.txt")"
  exit 1
fi

COMMAND=$(grep -F 'cyberismo report base/reports/gateCheck' "$OUT" | grep -F -- '--param format=junit')
if [ -z "$COMMAND" ]; then
  echo "FAIL: the page has no command for the JUnit report"
  exit 1
fi
if ! grep -F 'cyberismo report base/reports/gateCheck' "$OUT" | grep -qF -- '--param format=markdown'; then
  echo "FAIL: the page has no command for the Markdown report"
  exit 1
fi
if ! grep -qF '.Running this release check on the command line' "$OUT"; then
  echo "FAIL: the page has no block \"Running this release check on the command line\""
  exit 1
fi

# The arguments after "--param instance=" and before " --param format".
QUOTED=${COMMAND#*--param instance=}
QUOTED=${QUOTED% --param format=junit*}
READ=$(cd "$WORK" && sh -c "printf %s $QUOTED")

failed=0
if [ "$READ" != "$VERSION" ]; then
  echo "FAIL: the shell reads the instance as \"$READ\", expected \"$VERSION\""
  failed=1
fi
if [ -e "$WORK/marker" ]; then
  echo "FAIL: the shell ran a command in the version"
  failed=1
fi

if [ "$failed" -eq 0 ]; then
  echo "PASS"
else
  exit 1
fi
