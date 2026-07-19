# .doom.d

My personal config for Doom Emacs

- persistent workspace tabs across top
- custom modeline with window numbers and better state colours
- `SPC n` to switch windows
- treemacs with following and `SPC 0` to focus
- modeline in vterms

## Install

``` shellsession
$ git clone --depth 1 https://github.com/doomemacs/core ~/.config/emacs
$ git clone https://github.com/joshiggins/doom.d.git ~/.doom.d
$ ~/.config/emacs/bin/doom install
```

## Cheats

- `SPC f f` find file
- `SPC f s` save file
- `SPC b b` switch buffer
- `SPC b d` delete buffer
- `SPC o p` open project in treemacs
- `SPC <n>` switch to window
- `SPC w s` split horizontal
- `SPC w v` split vertical
- `SPC w d` delete window
- `SPC o T` open a vterm here
- `SPC TAB n` create a new workspace
- `SPC TAB r` rename workspace
- `SPC TAB <n>` switch to workspace
- `SPC g g` magit status
  - `p` push
  - `F` pull
  - `c` commit
  - `q` quit
  - `?` help

