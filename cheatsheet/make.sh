#!/bin/sh
# make.sh - print the PDF and the README's picture again from
# mac-cheat-sheet.html. Run it after editing the HTML. Needs Google Chrome.
#
#   sh cheatsheet/make.sh
set -eu

HERE=$(cd "$(dirname "$0")" && pwd -P)
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -x "$CHROME" ] || { echo "Google Chrome is not in /Applications" >&2; exit 1; }

# Chrome gets a profile folder of its own, so the one you browse with is not touched
WORK=$(mktemp -d "${TMPDIR:-/tmp}/work-mac-sheet.XXXXXX")
chrome() {
	"$CHROME" --headless --disable-gpu --no-first-run --user-data-dir="$WORK/profile" "$@" >/dev/null 2>&1
}

# the PDF: the page's own print styles put it on one Letter page
chrome --no-pdf-header-footer --print-to-pdf="$HERE/mac-cheat-sheet.pdf" "file://$HERE/mac-cheat-sheet.html"

# the picture: the light theme whatever this Mac is set to, in the 1440 by
# 800 window the sheet is laid out to fill, at twice the pixels
sed 's/<html lang="en">/<html lang="en" data-theme="light">/' "$HERE/mac-cheat-sheet.html" > "$WORK/light.html"
chrome --window-size=1440,800 --force-device-scale-factor=2 --hide-scrollbars \
	--screenshot="$HERE/mac-cheat-sheet.png" "file://$WORK/light.html"

case "$WORK" in */work-mac-sheet.*) rm -rf "$WORK" ;; esac
ls -l "$HERE/mac-cheat-sheet.pdf" "$HERE/mac-cheat-sheet.png"
