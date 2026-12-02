#!/bin/sh
# install.sh - set up the Terminal on a work Mac. Needs nothing installed,
# no admin rights, and is safe to run again.
#
#   ./install.sh               copy the zsh and vim files to ~/.config/work-mac,
#                              add one line to ~/.zshrc and one to ~/.vimrc,
#                              make ~/notes
#   ./install.sh --link        link the files to this folder instead of copying
#                              (for a clone you keep and edit)
#   ./install.sh --vis         all of the above, then vis-kit, the config for
#                              the vis editor (needs vis, or Homebrew to get it)
#   ./install.sh --uninstall   take the two lines and the files out again
#                              (your notes and vis-kit stay)
#
# VIS_KIT=/path/to/vis-kit makes --vis use a copy of vis-kit you carried over.
# VIS_KIT_URL changes where --vis clones vis-kit from.
set -eu

say() { printf '%s\n' "$*"; }

[ -n "${HOME:-}" ] || { say 'HOME is not set' >&2; exit 1; }
# Everything here belongs to your own account. Under sudo it would land in
# root's home, or leave files in yours that you cannot change.
[ "$(id -u)" -ne 0 ] || { say 'run this as yourself, without sudo' >&2; exit 1; }

CONF="$HOME/.config/work-mac"
CACHE="$HOME/.cache/work-mac"
NOTES="$HOME/notes"
VIS_DEST="$HOME/.config/vis"
VIS_KIT_URL="${VIS_KIT_URL:-https://github.com/jeffctl/vis-kit}"

# The one line each rc file gets. The same text finds it again for
# --uninstall and keeps a second run from adding it twice.
ZLINE='if [ -r ~/.config/work-mac/zshrc ]; then . ~/.config/work-mac/zshrc; fi'
VLINE="if filereadable(expand('~/.config/work-mac/vimrc')) | source ~/.config/work-mac/vimrc | endif"

LINK=0
VIS=0
UNINSTALL=0
while [ $# -gt 0 ]; do
	case "$1" in
	--link) LINK=1 ;;
	--vis) VIS=1 ;;
	--uninstall) UNINSTALL=1 ;;
	-h|--help) sed -n '2,16p' "$0"; exit 0 ;;
	*) say "unknown option: $1" >&2; exit 2 ;;
	esac
	shift
done

# zsh reads .zshrc from ZDOTDIR when that is set, from the home folder otherwise
ZRC="${ZDOTDIR:-$HOME}/.zshrc"

# vim reads the first of these that exists and ignores the rest, so the line
# goes into the one already there. A new ~/.vimrc would hide the others.
V1="$HOME/.vimrc"
V2="$HOME/.vim/vimrc"
V3="${XDG_CONFIG_HOME:-$HOME/.config}/vim/vimrc"
VRC=$V1
for f in "$V1" "$V2" "$V3"; do
	if [ -f "$f" ]; then VRC=$f; break; fi
done

# ---- the one line in an rc file -------------------------------------------
has_line() { [ -f "$1" ] && grep -qxF -- "$2" "$1"; }

add_line() {
	if has_line "$1" "$2"; then
		say "$1 already reads it"
		return 0
	fi
	mkdir -p "$(dirname "$1")"
	if [ -e "$1" ] && [ ! -w "$1" ]; then
		say "FAIL: $1 cannot be written to (is it managed by IT?). Nothing was added to it."
		return 1
	fi
	# a last line with no newline at its end would get this one glued to it
	if [ -s "$1" ] && [ -n "$(tail -c 1 "$1")" ]; then printf '\n' >> "$1"; fi
	printf '%s\n' "$2" >> "$1"
	say "added one line to $1"
}

remove_line() {
	has_line "$1" "$2" || return 0
	tmp=$(mktemp "${TMPDIR:-/tmp}/work-mac.XXXXXX")
	grep -vxF -- "$2" "$1" > "$tmp" || true
	# written back in place, so a linked rc file stays a link
	cat "$tmp" > "$1"
	rm -f "$tmp"
	if [ -s "$1" ]; then
		say "took the line out of $1"
	else
		rm -f "$1"
		say "removed $1 (the line was all it held)"
	fi
}

# ---- uninstall --------------------------------------------------------------
if [ "$UNINSTALL" -eq 1 ]; then
	remove_line "$ZRC" "$ZLINE"
	for f in "$V1" "$V2" "$V3"; do remove_line "$f" "$VLINE"; done
	# only the files this script put there, then the folders if that empties them
	rm -f "$CONF/zshrc" "$CONF/vimrc" "$CACHE/zcompdump" "$CACHE/zcompdump.zwc"
	rmdir "$CONF" "$CACHE" 2>/dev/null || true
	rmdir "$HOME/.config" "$HOME/.cache" 2>/dev/null || true
	say ""
	say "Removed. Open a new Terminal window."
	if [ -d "$NOTES" ]; then say "Your notes are still in $NOTES."; fi
	if [ -e "$VIS_DEST" ]; then say "vis-kit is still at $VIS_DEST. Its README says how to remove it."; fi
	exit 0
fi

# ---- 1. place the files ---------------------------------------------------
SRC=$(cd "$(dirname "$0")" 2>/dev/null && pwd -P)
if [ ! -f "$SRC/zsh/zshrc" ] || [ ! -f "$SRC/vim/vimrc" ]; then
	say "run this from the work-mac folder: zsh/zshrc and vim/vimrc belong next to it" >&2
	exit 1
fi

place() {  # $1 = file in this folder, $2 = its name under ~/.config/work-mac
	rm -f "$CONF/$2"
	if [ "$LINK" -eq 1 ]; then ln -s "$SRC/$1" "$CONF/$2"; else cp "$SRC/$1" "$CONF/$2"; fi
}

FAIL=0
mkdir -p "$CONF" "$NOTES"
place zsh/zshrc zshrc
place vim/vimrc vimrc
if [ "$LINK" -eq 1 ]; then say "linked $CONF to $SRC"; else say "copied the files into $CONF"; fi

add_line "$ZRC" "$ZLINE" || FAIL=1
add_line "$VRC" "$VLINE" || FAIL=1

# ---- 2. check that this Mac's zsh and vim take them -------------------------
if command -v zsh >/dev/null 2>&1; then
	if ERR=$(zsh -f -c '. "$1"' zsh "$CONF/zshrc" 2>&1 >/dev/null) && [ -z "$ERR" ]; then
		say "zsh: $(zsh --version | cut -d' ' -f1-2) reads the zsh file"
	else
		say "FAIL: zsh reports a problem in $CONF/zshrc:"; say "$ERR"; FAIL=1
	fi
else
	say "FAIL: zsh is not on PATH"; FAIL=1
fi
case "${SHELL:-}" in
*/zsh | '') ;;
*) say "note: your login shell is $SHELL, and only zsh reads ~/.zshrc" ;;
esac

if command -v vim >/dev/null 2>&1; then
	OUT=$(mktemp "${TMPDIR:-/tmp}/work-mac.XXXXXX")
	# a start-up as on any day, without a terminal (--not-a-term), that leaves
	# no viminfo or swap file. v:errmsg holds the last error of that start-up.
	vim --not-a-term -i NONE -n \
		-c "call writefile([v:errmsg], '$OUT')" -c 'qa!' </dev/null >/dev/null 2>&1 || true
	ERR=$(cat "$OUT"); rm -f "$OUT"
	if [ -z "$ERR" ]; then
		say "vim: $(vim --version | head -1 | sed 's/^VIM - Vi IMproved //; s/ (.*//') reads the vimrc"
	else
		say "FAIL: vim reports a problem at start-up: $ERR"; FAIL=1
	fi
else
	say "FAIL: vim is not on PATH"; FAIL=1
fi

# ---- 3. vis-kit, when asked -------------------------------------------------
# The vis editor answers -v with "vis 0.9 ...". macOS ships an unrelated
# /usr/bin/vis, so Homebrew installs the editor as vise.
have_vis_editor() {
	for name in vis vise; do
		cmd=$(command -v "$name" 2>/dev/null) || continue
		case "$("$cmd" -v </dev/null 2>&1 | head -1)" in
		"vis "*) return 0 ;;
		esac
	done
	return 1
}

# /usr/bin/git is Apple's stub for the developer tools (xcode-select(1)).
# Ask xcode-select whether a developer directory is selected before calling it.
have_git() {
	g=$(command -v git 2>/dev/null) || return 1
	[ "$g" != /usr/bin/git ] || xcode-select -p >/dev/null 2>&1
}

install_vis_kit() {
	if ! have_vis_editor && ! command -v brew >/dev/null 2>&1; then
		say "FAIL: vis-kit needs the vis editor, and on a Mac that comes from Homebrew"
		say "  (brew install vis). Neither is on this Mac, so vis-kit was left alone."
		say "  The zsh and vim files above do not need it."
		return 1
	fi
	if [ -n "${VIS_KIT:-}" ]; then
		[ -f "$VIS_KIT/install.sh" ] || { say "FAIL: VIS_KIT=$VIS_KIT holds no install.sh"; return 1; }
		say "vis-kit: running the installer in $VIS_KIT"
		if [ "$LINK" -eq 1 ]; then sh "$VIS_KIT/install.sh" --link; else sh "$VIS_KIT/install.sh"; fi
		return
	fi
	if [ ! -f "$VIS_DEST/install.sh" ]; then
		if [ -e "$VIS_DEST" ]; then
			say "FAIL: $VIS_DEST is there and is not vis-kit. Move it away and run this again."
			return 1
		fi
		have_git || {
			say "FAIL: git is not set up on this Mac. Carry a copy of vis-kit over and run:"
			say "  VIS_KIT=/path/to/vis-kit ./install.sh --vis"
			return 1
		}
		say "vis-kit: cloning $VIS_KIT_URL to $VIS_DEST"
		mkdir -p "$(dirname "$VIS_DEST")"
		# no prompt for a name and password in the middle of this: fail and say why
		GIT_TERMINAL_PROMPT=0 git clone -q "$VIS_KIT_URL" "$VIS_DEST" </dev/null || {
			say "FAIL: could not clone $VIS_KIT_URL. If the repo is private, sign in to"
			say "  GitHub on this Mac first, or carry a copy over and run:"
			say "  VIS_KIT=/path/to/vis-kit ./install.sh --vis"
			return 1
		}
	fi
	say "vis-kit: running the installer in $VIS_DEST"
	sh "$VIS_DEST/install.sh"
}

if [ "$VIS" -eq 1 ]; then
	say ""
	install_vis_kit || FAIL=1
fi

# ---- 4. the verdict -----------------------------------------------------------
say ""
if [ "$FAIL" -eq 0 ]; then
	say "PASS. Open a new Terminal window, then:"
	say "  n      today's note, ready to type (Esc then ZZ saves and closes)"
	say "  days   every line you wrote, with its date"
	say "  ll     everything in this folder, hidden files and sizes too"
	say "In vim, Space ? lists the Space keys."
else
	say "Something is off above. Fix the FAIL line(s) and run this again."
	exit 1
fi
