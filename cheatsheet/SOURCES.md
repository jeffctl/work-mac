# Sources and checks

Read and run 2026-12-01 and 2026-12-02. The Apple guide pages were the macOS 27 versions.

## The cheat sheet

- Every day, Files in Finder: Mac keyboard shortcuts (published 2026-09-14) https://support.apple.com/en-us/102650
- Windows names, right click, rename, preview: Mac tips for Windows switchers (published 2026-04-06) https://support.apple.com/en-us/102323
- Screenshots: https://support.apple.com/en-us/102646
- When it is stuck: https://support.apple.com/en-us/102586
- Window buttons, and closing a window does not quit the app: https://support.apple.com/guide/mac-help/work-with-app-windows-mchlp2469/mac
- Tiling keys: https://support.apple.com/guide/mac-help/mac-window-tiling-icons-keyboard-shortcuts-mchl9674d0b0/mac
- Desktops and swipes: https://support.apple.com/guide/mac-help/work-in-multiple-spaces-mh14112/mac
- Full screen: https://support.apple.com/guide/mac-help/use-apps-in-full-screen-mchl9c21d2be/mac
- Mission Control: https://support.apple.com/guide/mac-help/view-open-windows-spaces-mission-control-mh35798/mac
- Spotlight: https://support.apple.com/guide/mac-help/find-what-you-need-with-spotlight-mchlp1008/mac
- Dock: https://support.apple.com/guide/mac-help/open-apps-from-the-dock-mh35859/mac
- Installing and removing apps: https://support.apple.com/guide/mac-help/install-and-uninstall-other-apps-mh35835/mac
- Open Anyway: https://support.apple.com/en-us/102445 and https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unknown-developer-mh40616/mac
- Applications folder in the home folder ("Contains user-specific apps"): https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html
- Terminal keys: https://support.apple.com/guide/terminal/keyboard-shortcuts-trmlshtcts/mac
- zsh is the default shell and .zshrc runs for each new Terminal session: https://support.apple.com/en-us/102360
- Terminal commands: the man pages on macOS 27.2 for open, pbcopy, mdfind, trash, rm, ls, less, man and vim, and zsh's own key list (bindkey -M emacs)

## The zsh file and the vimrc

Read on macOS 27.2, which ships zsh 5.9 and vim 9.1.

- Each option, the prompt codes, compinit's -i and -d, the matcher-list line and the Up and Down search: the zsh manual pages zshoptions, zshmisc, zshcompsys, zshcontrib and zshzle.
- History shared between windows, and Apple's own history per window standing down when it is: the comments in /etc/zshrc_Apple_Terminal.
- ls in color: CLICOLOR in the ls manual page.
- macOS switches Vim's defaults off: /usr/share/vim/vimrc sets skip_defaults_vim. The two lines that switch them back on are the ones Vim's help gives under defaults.vim.
- Those defaults turn the mouse on in a terminal that names itself xterm: defaults.vim in Vim's runtime folder.
- Which vimrc vim reads, the first of ~/.vimrc, ~/.vim/vimrc and $XDG_CONFIG_HOME/vim/vimrc: Vim's help under vimrc.
- /usr/bin/git is a stub for the developer tools: the xcode-select manual page.
- A pbcopy or pbpaste with no -pboard uses the general pasteboard. Both take their encoding from the locale variables, and the Terminal app sets a UTF-8 one by default: the pbcopy manual page.
- The Space keys and what each is called: visrc.lua in vis-kit.

## What was run

- test/run.sh on macOS 27.2.1, started with only /usr/bin, /bin, /usr/sbin and /sbin on PATH and the Mac's own temp folder: every check it prints. With VIS_KIT set and Homebrew on PATH it also ran vis-kit's own installer against Homebrew's vis 0.9.
- The vimrc's clipboard keys against the real pbcopy and pbpaste. test/run.sh puts the two on the ruler pasteboard (-pboard ruler), so the general one, which holds what you have copied, is left alone: its change count was the same before and after the runs. Accented and non-Latin letters come through both ways unchanged. The same keys passed in a vim started with no LANG in its environment.
- The same script against copies of the repo with ten things broken on purpose (Tab completion, the Up search, the start-up status, the days command, the mouse setting, the x key, the uninstall and three of the clipboard keys): each break failed the check that covers it.
- Two zsh windows on one history file: with history shared, Up in one window recalls the command typed in the other, and !! still reruns the window's own last command.
- From the sheet: pwd, ls -lah, cd .., cd ~, cd -, mkdir, cp -R, mv and rm, with the system tools in /bin and /usr/bin. less plan.txt in a terminal of its own: Space pages down, q quits. man ls the same way: the manual opens, q quits. mdfind -name with the name of a file in this repo: it found the file. pwd | pbcopy with -pboard ruler added: pbpaste gave the folder back. trash, on a file in a scratch disk image: the file left its folder and a .Trashes folder appeared on that volume.
- /Applications is drwxrwxr-x root admin on the Mac this was written on.
- The PDF is one Letter page (pdfinfo). The HTML shows whole in a 1440 by 800 window and has no sideways overflow at 400 wide (headless Chrome screenshots).

## Not run

- open is on the sheet from its man page. A run opens a window on the desktop of the Mac under test.
- The clipboard keys, and pwd | pbcopy from the sheet, on the general pasteboard itself. A run there replaces what is copied on the Mac under test. The keys call pbcopy and pbpaste with no argument (the test fails if they pass one), and the manual page says such a call uses the general pasteboard.
- Nothing here was run on a Mac that an IT department manages, or on a macOS older than 27.2.
- install.sh --vis on a Mac without Homebrew's vis was run only as far as its refusal. The clone was run against a local copy of the repo, and over the network once with no GitHub login, as far as its refusal. A clone with a login that can read vis-kit was not run.
