#!/bin/bash
# Crafted JPEG-LS .pjg files (recipe fields that disagree with the template or
# the decoded pixels). Before v5.0h they made the decoder read past heap buffers
# and copy that memory into the output. Each must now be rejected, with exit 1
# and no sanitizer report. Usage: test/security/run.sh path/to/packJPG
# (build with JLS=1 and, ideally, -fsanitize=address,undefined).
BIN=${1:?usage: run.sh path/to/packJPG}
DIR=$(cd "$(dirname "$0")" && pwd)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
fail=0
for f in "$DIR"/evil_*.pjg; do
  cp "$f" "$TMP/t.pjg"
  out=$(ASAN_OPTIONS=detect_leaks=0 "$BIN" x -np -o "$TMP/t.pjg" 2>&1); rc=$?
  if [ $rc -ne 1 ] || grep -qE 'AddressSanitizer|runtime error' <<<"$out"; then
    echo "FAIL $(basename "$f") rc=$rc"; fail=1
  else echo "ok   $(basename "$f")"; fi
  rm -f "$TMP"/t.jpg "$TMP"/t.jls
done
exit $fail
