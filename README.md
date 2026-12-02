# work-mac

A one-page cheat sheet for someone new to the Mac, and a small Terminal setup for a work Mac: a zsh file, a vimrc and a notes command. Nothing to install, no admin rights, one command to put it in and one to take it out.

<p align="center">
  <img src="cheatsheet/mac-cheat-sheet.png" alt="The cheat sheet: everyday keys, moving windows on one screen, Finder, apps, the Terminal and notes, on one page" width="860">
</p>

| | |
|---|---|
| `cheatsheet/` | the sheet as a PDF to print and as HTML for the screen, its sources, and the script that prints it again |
| `zsh/zshrc` | the prompt, history, Tab completion, and the `n` and `days` notes commands |
| `vim/vimrc` | Vim's defaults switched back on, the mode named in words, and the Space keys from vis-kit |
| `install.sh` | puts the two files in place, and takes them out again |
| `test/` | runs all of it in a throwaway home folder and checks what it does |

## The cheat sheet

Print `cheatsheet/mac-cheat-sheet.pdf`: it is one Letter page. `cheatsheet/mac-cheat-sheet.html` is the same sheet for the screen. It follows the Mac's light or dark setting and shows whole in a 1440 by 800 window.

Its keys and steps are from Apple's guides and support pages for macOS 27. Its commands were run on macOS 27.2, all but `open`, which is from its man page. `cheatsheet/SOURCES.md` lists the sources, with what was run and what was not.

The Notes box on the sheet uses `n` and `days`. Those two come with the Terminal setup below, or with the four lines under Notes only.

To change the sheet, edit the HTML, then print the PDF and the picture above again (needs Google Chrome):

```sh
sh cheatsheet/make.sh
```

## The Terminal setup

```sh
./install.sh
```

It copies the two files to `~/.config/work-mac`, adds one line to `~/.zshrc` and one to `~/.vimrc` that read them, makes `~/notes`, and checks that this Mac's zsh and vim take the files. It asks for no password and changes no system setting. Running it again changes nothing.

Clone the repo onto the Mac, or copy the folder over any way the Mac allows. git is not needed to run it.

A new Terminal window then has:

| | |
|---|---|
| the prompt | the folder you are in, then `%`: green after a command that worked, red after one that failed |
| `ll` | the long list of a folder, hidden files and readable sizes included |
| `..` and `...` | up one folder, up two |
| Up and Down | type the start of an earlier command first, and they step through the commands that began that way |
| Tab | finishes a name typed in the wrong case: `cd doc`, Tab, `cd Documents/` |
| history | 10,000 commands, shared by every window |
| a pasted `# comment` | ignored, the command in front of it runs |
| `n` | today's note in vim, at its last line, ready to type. Esc then `ZZ` saves and closes it |
| `days` | every line of every note, each with the date of its file. Blank lines are left out |

Notes are plain text, one file per day, in `~/notes`.

In vim:

| | |
|---|---|
| the bar at the bottom | the mode in words (NORMAL, INSERT, VISUAL), the file, `[+]` while it has changes not saved yet, the line and column |
| `Space ?` | lists the keys below |
| `Space w` | save now |
| `Space d` | delete without copying, then a motion, or on a selection (`x` does not copy either) |
| `Space r` | replace the word under the cursor everywhere: type the new one, Return |
| `Space s v`, `Space s h`, `Space s x` | split side by side, split stacked, close the split |
| `Space` and an arrow, `Ctrl j`, `Ctrl k` | the next or the previous split |
| `Space e e`, `Space e f` | pick a file from the folder you are in, or from the folder of this file |
| `Space f b`, `Space f r` | switch to an open file, or to a recent one, by its number |
| `Space f p` | copy the path of this file |
| `Space c y` | copy the line, or the selection, to the Mac clipboard |
| `Space c p`, `Space c P` | paste the Mac clipboard after or before the cursor |
| `J`, `K` on selected lines | move them down, up |
| `Ctrl d`, `Ctrl u`, `n`, `N` | half a page down or up, the next or previous match, each landing mid screen |

The mouse stays with the Terminal: drag to select, cmd+C to copy, as in any other window.

Settings of your own go in `~/.zshrc` and `~/.vimrc` below the line the installer added. They are read after these files, so they win.

```sh
./install.sh --uninstall
```

takes the two lines and the files out again. Your notes stay. An rc file that held nothing but the line is removed with it.

```sh
./install.sh --link
```

links the two files to this folder instead of copying them, for a clone you keep and edit: a change here is live in the next Terminal window.

## Notes only

For the notes and nothing else, these four lines typed once in the Terminal do it, with no file from this repo:

```sh
mkdir ~/notes
echo 'n() { vim -n + +star! ~/notes/$(date +%F).txt; }' >> ~/.zshrc
echo 'days() (cd ~/notes && grep -H . *)' >> ~/.zshrc
source ~/.zshrc
```

## vis-kit

[vis-kit](https://github.com/jeffctl/vis-kit) is my config for the [vis](https://github.com/martanne/vis) editor: the same Space keys, plus an org-mode agenda, file pickers, autosave and a cheat sheet that finds any key. It is a private repo: its link and the clone below need a GitHub login that can read it. Without one, `--vis` says the clone failed and exits 1, and the zsh and vim files are installed all the same.

```sh
./install.sh --vis
```

does everything above, then clones vis-kit to `~/.config/vis` and runs its installer, which installs vis with Homebrew when it is missing, places the kit and checks it. On a Mac with neither vis nor Homebrew it says so, leaves vis-kit alone and exits 1. The zsh and vim files are installed either way.

Homebrew names the editor `vise`, because macOS has an unrelated `vis` of its own. Where `vise` is installed, the zsh file makes `vis` run it.

A copy of vis-kit you carried over, for a Mac that cannot reach GitHub or has no git:

```sh
VIS_KIT=/path/to/vis-kit ./install.sh --vis
```

`VIS_KIT_URL` changes where vis-kit is cloned from.

The vimrc carries the vis-kit keys that plain vim can do with no plugin. The agenda, the org keys, the fuzzy pickers, autosave, the Alt keys and the QR export stay vis-kit's own.

## Tests

```sh
sh test/run.sh
```

runs the installer and both files in throwaway home folders, with only what macOS ships on PATH (sh, zsh, vim, expect), and prints one line per check. It installs, installs again, uninstalls, and does the same in a home folder that already has rc files. It types a Terminal session for real: the prompt colors, Tab, Up, and a note written with `n`, read back with `days` and left unsaved with `:q!`. It presses every vim key in the table above. The clipboard keys go through the real pbcopy and pbpaste, on the ruler pasteboard instead of the general one, and the run leaves it with no text on it. Your own home folder, your rc files and what you have copied are not touched.

```sh
VIS_KIT=/path/to/vis-kit sh test/run.sh
```

adds the real vis-kit installer, on a Mac that has `vise`.

Checked on macOS 27.2 with zsh 5.9 and vim 9.1.

## On a work Mac

- Everything it leaves behind is in your home folder: `~/.config/work-mac`, `~/.cache/work-mac`, `~/notes`, and the one line in each rc file.
- When zsh reads its files from `ZDOTDIR`, the line goes into the `.zshrc` there. When vim already reads `~/.vim/vimrc`, the line goes there, and no `~/.vimrc` is made that would hide it.
- An rc file that cannot be written to is left as it is: the installer says which file and exits 1.
- `--vis` is the one part that reaches the network and installs software, and only when asked.

## License

MIT.
