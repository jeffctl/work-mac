#!/bin/sh
# test/run.sh - run install.sh and the two files in throwaway home folders
# and check what they do, with the tools macOS ships (sh, zsh, vim, expect)
# and nothing from Homebrew on PATH. Your own home folder, your rc files and
# what you have copied are not touched: the vimrc's clipboard keys run on the
# ruler pasteboard, which is left with no text on it. Run one at a time: two
# runs at once would share that pasteboard.
#
#   sh test/run.sh                             every check that needs only macOS
#   VIS_KIT=/path/to/vis-kit sh test/run.sh    also the real vis-kit installer
#                                              (needs vise, Homebrew's vis)
#   KEEP=1 sh test/run.sh                      leave the throwaway folder for a look
#
# shellcheck disable=SC2016,SC2088  # $ and ~ in single quotes are meant for the shells under test
set -u

REPO=$(cd "$(dirname "$0")/.." && pwd -P)
SYS=/usr/bin:/bin:/usr/sbin:/sbin
T=$(mktemp -d "${TMPDIR:-/tmp}/work-mac-test.XXXXXX") || exit 1
# its real path: on a Mac the temp folder is reached through a link (/var,
# /tmp), and the checks compare folder names as zsh and vim print them
T=$(cd "$T" && pwd -P) || exit 1
mkdir -p "$T/tmp" "$T/bin" "$T/visbin" "$T/stubkit"
VIMOUT="$T/vim-out"

N=0
BAD=0
ok() { N=$((N + 1)); printf 'ok   %s\n' "$1"; }
bad() { N=$((N + 1)); BAD=$((BAD + 1)); printf 'FAIL %s\n' "$1"; }
# it "what must hold" command...   ok when the command succeeds
it() { DESC=$1; shift; if "$@"; then ok "$DESC"; else bad "$DESC"; fi; }
has() { case "$1" in *"$2"*) return 0 ;; esac; return 1; }
section() { printf '\n%s\n' "$1"; }

# a command in the throwaway home H, with a bare environment
run() { env -i HOME="$H" TMPDIR="$T/tmp" SHELL=/bin/zsh PATH="$RUNPATH" TERM=xterm-256color \
	WORKMAC_TEST_OUT="$VIMOUT" "$@"; }
newhome() { H="$T/$1"; mkdir -p "$H"; RUNPATH=$SYS; }
# what a new Terminal window would print for a command
zsh_i() { run zsh -i -c "$1" 2>/dev/null; }
# vim started the usual way, one expression written out
vim_expr() { rm -f "$VIMOUT"; (cd "$H" && run vim --not-a-term -i NONE -n \
	-c "call writefile([$1], \$WORKMAC_TEST_OUT)" -c 'qa!' </dev/null >/dev/null 2>&1); cat "$VIMOUT" 2>/dev/null; }

ZLINE='if [ -r ~/.config/work-mac/zshrc ]; then . ~/.config/work-mac/zshrc; fi'
VLINE="if filereadable(expand('~/.config/work-mac/vimrc')) | source ~/.config/work-mac/vimrc | endif"
count_line() { grep -cxF -- "$2" "$1" 2>/dev/null; }

# The vimrc's clipboard keys call pbcopy and pbpaste by name. For the key
# test those two names run the real /usr/bin/pbcopy and /usr/bin/pbpaste on
# the ruler pasteboard (-pboard ruler) instead of the general one, so the
# keys go through the real tools and what you have copied stays as it was.
# Each refuses an argument: the vimrc has to call it bare, and a bare call
# is the one that uses the general pasteboard (pbcopy's manual page).
printf '#!/bin/sh\n[ $# -eq 0 ] || exit 64\nexec /usr/bin/pbcopy -pboard ruler\n' > "$T/bin/pbcopy"
printf '#!/bin/sh\n[ $# -eq 0 ] || exit 64\nexec /usr/bin/pbpaste -pboard ruler\n' > "$T/bin/pbpaste"
# stand-ins: a vise that answers -v, and a vis-kit whose installer only
# records that it ran
printf '#!/bin/sh\necho "vis 0.9 +curses +lua"\n' > "$T/visbin/vise"
chmod +x "$T/bin/pbcopy" "$T/bin/pbpaste" "$T/visbin/vise"
printf '#!/bin/sh\nprintf "ran [%%s]\\n" "$*" > "$HOME/vis-kit-ran"\n' > "$T/stubkit/install.sh"

# ---- 1. a fresh home, and back --------------------------------------------------
section "install.sh in a fresh home, then --uninstall"
newhome pristine
OUT=$(run sh "$REPO/install.sh" 2>&1); RC=$?
it "install exits 0" [ "$RC" -eq 0 ]
it "and says PASS" has "$OUT" "
PASS. Open a new Terminal window"
it "the zsh file is in ~/.config/work-mac" cmp -s "$REPO/zsh/zshrc" "$H/.config/work-mac/zshrc"
it "the vimrc is in ~/.config/work-mac" cmp -s "$REPO/vim/vimrc" "$H/.config/work-mac/vimrc"
it "~/.zshrc holds the one line" [ "$(cat "$H/.zshrc")" = "$ZLINE" ]
it "~/.vimrc holds the one line" [ "$(cat "$H/.vimrc")" = "$VLINE" ]
it "~/notes is there" [ -d "$H/notes" ]
it "nothing is left in the temp folder" [ -z "$(ls -A "$T/tmp")" ]
run sh "$REPO/install.sh" >/dev/null 2>&1; RC=$?
it "a second run exits 0" [ "$RC" -eq 0 ]
it "and adds no second line to ~/.zshrc" [ "$(count_line "$H/.zshrc" "$ZLINE")" = 1 ]
it "nor to ~/.vimrc" [ "$(count_line "$H/.vimrc" "$VLINE")" = 1 ]
printf 'keep me\n' > "$H/notes/keep.txt"
OUT=$(run sh "$REPO/install.sh" --uninstall 2>&1); RC=$?
it "--uninstall exits 0" [ "$RC" -eq 0 ]
it "the home folder holds the notes and nothing else" [ "$(cd "$H" && find . | sort | tr '\n' ' ')" = ". ./notes ./notes/keep.txt " ]
it "it says the notes are still there" has "$OUT" "Your notes are still in"
run sh "$REPO/install.sh" --uninstall >/dev/null 2>&1; RC=$?
it "a second --uninstall exits 0" [ "$RC" -eq 0 ]

# ---- 2. the zsh file, as a new Terminal window reads it -------------------------
section "zsh at start-up (zsh -i)"
newhome fresh
run sh "$REPO/install.sh" >/dev/null 2>&1
ERR=$(run zsh -i -c 'true' 2>&1 >/dev/null)
it "start-up prints no error" [ -z "$ERR" ]
it "start-up ends on status 0, so the first % is green" [ "$(zsh_i 'echo $?')" = 0 ]
it "n and days are functions" [ "$(zsh_i 'whence -w n days' | tr '\n' ' ')" = "n: function days: function " ]
it "ll, .. and ... are aliases" [ "$(zsh_i 'whence -w ll .. ...' | tr '\n' ' ')" = "ll: alias ..: alias ...: alias " ]
OPTS=" $(zsh_i 'setopt' | tr '\n' ' ')"
for o in sharehistory histignoredups interactivecomments nobeep; do
	it "option $o is set" has "$OPTS" " $o "
done
it "history keeps 10,000 commands" [ "$(zsh_i 'echo $HISTSIZE $SAVEHIST')" = "10000 10000" ]
it "emacs keys: Ctrl A is start of line" [ "$(zsh_i 'bindkey "^A"')" = '"^A" beginning-of-line' ]
it "and they stay when EDITOR names vim" [ "$(run env EDITOR=vim zsh -i -c 'bindkey "^A"; bindkey "^R"' 2>/dev/null | tr '\n' ' ')" = '"^A" beginning-of-line "^R" history-incremental-search-backward ' ]
it "the completion cache is in ~/.cache/work-mac" [ -f "$H/.cache/work-mac/zcompdump" ]
it "no .zcompdump lands in the home folder" [ ! -e "$H/.zcompdump" ]
it "vis stays macOS's own where vise is not installed" [ "$(zsh_i 'whence vis')" = /usr/bin/vis ]
RUNPATH="$T/visbin:$SYS"
it "vis runs vise where vise is installed" [ "$(zsh_i 'whence vis')" = vise ]
RUNPATH=$SYS

# days, away from the keyboard: what it prints and what it skips
printf 'first day\n' > "$H/notes/2026-11-30.txt"
printf 'second day\n\nwith two lines\n' > "$H/notes/2026-12-01.txt"
printf 'not a note\n' > "$H/notes/scan.pdf"
WANT='2026-11-30.txt:first day
2026-12-01.txt:second day
2026-12-01.txt:with two lines'
it "days prints every line of every note with its file's date, blank lines left out" [ "$(zsh_i 'days')" = "$WANT" ]
rm -f "$H/notes/2026-11-30.txt" "$H/notes/2026-12-01.txt" "$H/notes/scan.pdf"

# ---- 3. a Terminal session, typed -------------------------------------------------
section "a Terminal session, typed (expect)"
mkdir -p "$H/Documents" "$H/Desktop" "$H/Downloads"
if command -v expect >/dev/null 2>&1; then
	SESSION=$(expect "$REPO/test/session.exp" "$H" "$T/tmp" "$SYS" 2>&1); RC=$?
	printf '%s\n' "$SESSION"
	N=$((N + $(printf '%s\n' "$SESSION" | grep -c -E '^(ok  |FAIL) ')))
	BAD=$((BAD + $(printf '%s\n' "$SESSION" | grep -c '^FAIL ')))
	it "the session ran to its end with no failure" [ "$RC" -eq 0 ]
else
	bad "expect is not on this Mac, so the typed session did not run"
fi

# ---- 4. the vimrc's settings and keys -----------------------------------------------
section "vim settings and keys (test/keys.vim, in a terminal of its own)"
RUNPATH="$T/bin:$SYS"
rm -f "$VIMOUT"
if command -v expect >/dev/null 2>&1; then
	printf '%s\n' 'set timeout 60' 'log_user 0' 'spawn vim -i NONE -n -S [lindex $argv 0]' 'expect eof' > "$T/vim.exp"
	# LANG names a UTF-8 locale, as the Terminal app sets one (pbcopy's manual page)
	(cd "$H" && run env LANG=en_US.UTF-8 expect "$T/vim.exp" "$REPO/test/keys.vim" >/dev/null 2>&1)
	printf '' | /usr/bin/pbcopy -pboard ruler
	it "the ruler pasteboard is left with no text on it" [ -z "$(/usr/bin/pbpaste -pboard ruler)" ]
fi
if [ ! -f "$VIMOUT" ]; then
	bad "keys.vim did not run to its end"
elif [ -s "$VIMOUT" ]; then
	bad "vim settings and keys:"; sed 's/^/     /' "$VIMOUT"
else
	ok "every setting and key checked in test/keys.vim holds"
fi
RUNPATH=$SYS
run sh "$REPO/install.sh" --uninstall >/dev/null 2>&1
LEFT=
for f in .config .cache .zshrc .vimrc; do if [ -e "$H/$f" ]; then LEFT="$LEFT $f"; fi; done
it "--uninstall after real use removes what install.sh added" [ -z "$LEFT" ]
it "and leaves the notes written in the session" [ -n "$(ls "$H/notes")" ]

# ---- 5. a home that already has rc files ----------------------------------------------
section "a home with rc files of its own"
newhome lived
mkdir -p "$H/.vim" "$H/.config/other"
printf 'export FOO=1' > "$H/.zshrc"            # no newline at the end
printf 'set ruler\n' > "$H/.vim/vimrc"
cp "$H/.vim/vimrc" "$T/vimrc.before"
run sh "$REPO/install.sh" >/dev/null 2>&1; RC=$?
it "install exits 0" [ "$RC" -eq 0 ]
WANT="export FOO=1
$ZLINE"
it "~/.zshrc keeps its line, ours goes on a line of its own" [ "$(cat "$H/.zshrc")" = "$WANT" ]
it "the vim line goes into ~/.vim/vimrc, the file vim already reads" [ "$(count_line "$H/.vim/vimrc" "$VLINE")" = 1 ]
it "and no ~/.vimrc is made that would hide it" [ ! -e "$H/.vimrc" ]
it "vim has the old setting (ruler) and the new ones (number)" [ "$(vim_expr '&ruler . &number')" = 11 ]
it "FOO from the old ~/.zshrc is still set, and n is defined" [ "$(zsh_i 'echo $FOO; whence -w n')" = "1
n: function" ]
run sh "$REPO/install.sh" --uninstall >/dev/null 2>&1
it "--uninstall leaves ~/.zshrc with its own line" [ "$(cat "$H/.zshrc")" = "export FOO=1" ]
it "and ~/.vim/vimrc byte for byte as it was" cmp -s "$H/.vim/vimrc" "$T/vimrc.before"
it "and other folders in ~/.config alone" [ -d "$H/.config/other" ]

newhome zdot
mkdir -p "$H/zdot"
run env ZDOTDIR="$H/zdot" sh "$REPO/install.sh" >/dev/null 2>&1; RC=$?
it "with ZDOTDIR set, install exits 0" [ "$RC" -eq 0 ]
it "the line goes into the .zshrc in ZDOTDIR, the one zsh reads" [ "$(count_line "$H/zdot/.zshrc" "$ZLINE")" = 1 ]
it "and no ~/.zshrc is made" [ ! -e "$H/.zshrc" ]
it "a new window has n" [ "$(run env ZDOTDIR="$H/zdot" zsh -i -c 'whence -w n' 2>/dev/null)" = "n: function" ]
run env ZDOTDIR="$H/zdot" sh "$REPO/install.sh" --uninstall >/dev/null 2>&1
it "--uninstall takes it out of there again" [ ! -e "$H/zdot/.zshrc" ]

newhome readonly
printf 'export BAR=1\n' > "$H/.zshrc"
chmod a-w "$H/.zshrc"
OUT=$(run sh "$REPO/install.sh" 2>&1); RC=$?
it "a ~/.zshrc that cannot be written to: exits 1" [ "$RC" -eq 1 ]
it "and says which file" has "$OUT" "$H/.zshrc cannot be written to"
it "and the file is untouched" [ "$(cat "$H/.zshrc")" = "export BAR=1" ]
chmod u+w "$H/.zshrc"

# ---- 6. --link ----------------------------------------------------------------------------
section "install.sh --link"
newhome linked
run sh "$REPO/install.sh" --link >/dev/null 2>&1; RC=$?
it "exits 0" [ "$RC" -eq 0 ]
it "the zsh file is a link into this folder" [ "$(readlink "$H/.config/work-mac/zshrc")" = "$REPO/zsh/zshrc" ]
it "the vimrc is a link into this folder" [ "$(readlink "$H/.config/work-mac/vimrc")" = "$REPO/vim/vimrc" ]
it "zsh reads through the link" [ "$(zsh_i 'whence -w n')" = "n: function" ]
run sh "$REPO/install.sh" >/dev/null 2>&1
it "a plain run afterwards swaps the link for a file" [ ! -L "$H/.config/work-mac/zshrc" ]
it "with the same content" cmp -s "$REPO/zsh/zshrc" "$H/.config/work-mac/zshrc"
run sh "$REPO/install.sh" --link >/dev/null 2>&1
run sh "$REPO/install.sh" --uninstall >/dev/null 2>&1
it "--uninstall removes the links" [ ! -e "$H/.config/work-mac" ]
it "and not the zsh file it pointed to" [ -s "$REPO/zsh/zshrc" ]
it "nor the vimrc" [ -s "$REPO/vim/vimrc" ]

# ---- 7. --vis -----------------------------------------------------------------------------
section "install.sh --vis"
newhome novis
OUT=$(run sh "$REPO/install.sh" --vis 2>&1); RC=$?
it "with no vis and no Homebrew it exits 1" [ "$RC" -eq 1 ]
it "says what vis-kit needs" has "$OUT" "vis-kit needs the vis editor"
it "leaves ~/.config/vis alone" [ ! -e "$H/.config/vis" ]
it "and the zsh and vim files are installed all the same" [ "$(count_line "$H/.zshrc" "$ZLINE")" = 1 ]

newhome carried
RUNPATH="$T/visbin:$SYS"
OUT=$(run env VIS_KIT="$T/stubkit" sh "$REPO/install.sh" --vis 2>&1); RC=$?
it "VIS_KIT: runs the installer of the copy you carried" [ "$(cat "$H/vis-kit-ran" 2>/dev/null)" = "ran []" ]
it "and exits 0" [ "$RC" -eq 0 ]
run env VIS_KIT="$T/stubkit" sh "$REPO/install.sh" --link --vis >/dev/null 2>&1
it "with --link it passes --link on to vis-kit" [ "$(cat "$H/vis-kit-ran" 2>/dev/null)" = "ran [--link]" ]
OUT=$(run env VIS_KIT="$T/nowhere" sh "$REPO/install.sh" --vis 2>&1); RC=$?
it "VIS_KIT pointing at nothing exits 1" [ "$RC" -eq 1 ]
it "and names the folder" has "$OUT" "VIS_KIT=$T/nowhere holds no install.sh"

newhome cloned
RUNPATH="$T/visbin:$SYS"
if run sh -c 'g=$(command -v git) && { [ "$g" != /usr/bin/git ] || xcode-select -p >/dev/null 2>&1; }'; then
	mkdir -p "$T/kitrepo" && cp "$T/stubkit/install.sh" "$T/kitrepo/install.sh"
	(cd "$T/kitrepo" && run git init -q . && run git add install.sh &&
		run git -c user.name=test -c user.email=test@example.invalid commit -q -m kit) >/dev/null 2>&1
	OUT=$(run env VIS_KIT_URL="$T/kitrepo" sh "$REPO/install.sh" --vis 2>&1); RC=$?
	it "without VIS_KIT it clones VIS_KIT_URL to ~/.config/vis" [ -f "$H/.config/vis/install.sh" ]
	it "runs the installer it cloned" [ "$(cat "$H/vis-kit-ran" 2>/dev/null)" = "ran []" ]
	it "and exits 0" [ "$RC" -eq 0 ]
	rm -f "$H/vis-kit-ran"
	run env VIS_KIT_URL="$T/gone" sh "$REPO/install.sh" --vis >/dev/null 2>&1
	it "a second run uses the clone already there" [ "$(cat "$H/vis-kit-ran" 2>/dev/null)" = "ran []" ]
	newhome noclone
	RUNPATH="$T/visbin:$SYS"
	OUT=$(run env VIS_KIT_URL="$T/gone" sh "$REPO/install.sh" --vis 2>&1); RC=$?
	it "a clone that fails exits 1" [ "$RC" -eq 1 ]
	it "says how to carry a copy over" has "$OUT" "VIS_KIT=/path/to/vis-kit ./install.sh --vis"
	it "and leaves no half-made ~/.config/vis" [ ! -e "$H/.config/vis" ]
	newhome inuse
	RUNPATH="$T/visbin:$SYS"
	mkdir -p "$H/.config/vis" && printf 'mine\n' > "$H/.config/vis/visrc.lua"
	OUT=$(run env VIS_KIT_URL="$T/kitrepo" sh "$REPO/install.sh" --vis 2>&1); RC=$?
	it "a ~/.config/vis that is not vis-kit: exits 1" [ "$RC" -eq 1 ]
	it "and leaves it as it was" [ "$(cat "$H/.config/vis/visrc.lua")" = mine ]
else
	printf 'skip the clone checks: git is not set up on this Mac\n'
fi

if [ -n "${VIS_KIT:-}" ]; then
	section "the real vis-kit, from $VIS_KIT"
	VISE=$(command -v vise 2>/dev/null) || VISE=
	if [ -n "$VISE" ] && [ -f "$VIS_KIT/install.sh" ]; then
		newhome realkit
		RUNPATH="$(dirname "$VISE"):$SYS"
		OUT=$(run env VIS_KIT="$VIS_KIT" sh "$REPO/install.sh" --vis 2>&1); RC=$?
		printf '%s\n' "$OUT" | sed 's/^/     /'
		it "install.sh --vis exits 0" [ "$RC" -eq 0 ]
		it "vis-kit is at ~/.config/vis" [ -f "$H/.config/vis/visrc.lua" ]
		it "vis-kit's own installer said PASS" has "$OUT" "
PASS. Run:"
		it "vis runs vise in a new window" [ "$(zsh_i 'whence vis')" = vise ]
	else
		bad "VIS_KIT is set, but vise or $VIS_KIT/install.sh is missing"
	fi
fi

# ---- 8. the rest ------------------------------------------------------------------------------
section "the rest"
newhome odd
run sh "$REPO/install.sh" --nope >/dev/null 2>&1; RC=$?
it "an unknown option exits 2" [ "$RC" -eq 2 ]
it "and changes nothing" [ -z "$(ls -A "$H")" ]
it "--help prints the usage" has "$(run sh "$REPO/install.sh" --help 2>&1)" "./install.sh --uninstall"

# the four lines the README gives for notes alone, run as written
newhome notesonly
cat > "$T/notes-only.txt" <<'EOF'
mkdir ~/notes
echo 'n() { vim -n + +star! ~/notes/$(date +%F).txt; }' >> ~/.zshrc
echo 'days() (cd ~/notes && grep -H . *)' >> ~/.zshrc
source ~/.zshrc
EOF
MISSING=0
while IFS= read -r line; do
	grep -qxF -- "$line" "$REPO/README.md" || MISSING=$((MISSING + 1))
done < "$T/notes-only.txt"
it "the README's notes-only lines are the four run here" [ "$MISSING" -eq 0 ]
run zsh -f "$T/notes-only.txt" >/dev/null 2>&1
it "run as written, they define n and days" [ "$(zsh_i 'whence -w n days' | tr '\n' ' ')" = "n: function days: function " ]
printf 'typed by hand\n' > "$H/notes/2026-12-01.txt"
it "and that days prints a note with its date" [ "$(zsh_i 'days')" = "2026-12-01.txt:typed by hand" ]

# ---- verdict ------------------------------------------------------------------------------------
printf '\n'
if [ "${KEEP:-0}" = 1 ]; then
	printf 'left for a look: %s\n' "$T"
else
	case "$T" in */work-mac-test.*) rm -rf "$T" ;; esac
fi
if [ "$BAD" -eq 0 ]; then
	printf 'PASS: %d checks\n' "$N"
else
	printf 'FAIL: %d of %d checks\n' "$BAD" "$N"
	exit 1
fi
