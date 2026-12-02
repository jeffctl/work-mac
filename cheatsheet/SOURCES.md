# Sources and checks

Read 2026-12-01. The Apple guide pages were the macOS 27 versions.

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
- The Space keys and what each is called: visrc.lua in vis-kit.

## What was run

- test/run.sh on macOS 27.2.1: every check it prints. With VIS_KIT set it also ran vis-kit's own installer against Homebrew's vis 0.9.
- The same script against a copy of the repo with seven things broken on purpose (Tab completion, the Up search, the start-up status, the days command, the mouse setting, the x key, the uninstall): it failed on each.
- Two zsh windows on one history file: with history shared, Up in one window recalls the command typed in the other, and !! still reruns the window's own last command.
- From the sheet: pwd, ls -lah, cd .., cd ~, cd -, mkdir, cp -R and mv, with the system tools in /bin and /usr/bin.
- /Applications is drwxrwxr-x root admin on the Mac this was written on.
- The PDF is one Letter page (pdfinfo). The HTML shows whole in a 1440 by 800 window and has no sideways overflow at 400 wide (headless Chrome screenshots).

## Not run

- open, pbcopy, mdfind, trash, rm, less and man are on the sheet from their man pages. Running them would have opened windows, changed the clipboard or put a file in the Trash.
- The vimrc's clipboard keys ran against stand-ins for pbcopy and pbpaste, not the real clipboard.
- Nothing here was run on a Mac that an IT department manages, or on a macOS older than 27.2.
- install.sh --vis on a Mac without Homebrew's vis was run only as far as its refusal. The clone from GitHub was run against a local copy of the repo, not over the network.
