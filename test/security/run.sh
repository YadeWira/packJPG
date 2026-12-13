#!/bin/bash
# Crafted inputs from past reports. Each must be rejected with exit 1 and no
# sanitizer report.
#  evil_*.pjg      decoded with `x`: JPEG-LS recipes that disagree with their
#                  template or pixels (v5.0h), and a progressive arithmetic scan
#                  with Ss=0, Se=63 (v5.0j)
#  jpeg/*.jpg      compressed with `a`: a JPEG relabelled SOF10 with Ss=0/Se=63,
#                  and baseline/progressive files whose damaged DHT gives a DC
#                  category above 16 (v5.0j) Usage: test/security/run.sh path/to/packJPG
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
for f in "$DIR"/jpeg/*.jpg; do
  cp "$f" "$TMP/t.jpg"
  out=$(ASAN_OPTIONS=detect_leaks=0 "$BIN" a -np -o "$TMP/t.jpg" 2>&1); rc=$?
  if [ $rc -ne 1 ] || grep -qE 'AddressSanitizer|runtime error' <<<"$out"; then
    echo "FAIL jpeg/$(basename "$f") rc=$rc"; fail=1
  else echo "ok   jpeg/$(basename "$f")"; fi
  rm -f "$TMP"/t.pjg
done
exit $fail
