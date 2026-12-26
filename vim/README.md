# ArteonTools for Vim

A plugin for Vim 8.2 or newer and Neovim 0.9 or newer. It converts px to rem and back, checks the contrast of two colors and inserts widgets from [ArteonTools](https://arteontools.com).

| Command | What it does |
| --- | --- |
| `:ArteonRem` | converts the px value under the cursor to rem, or every value in a range such as `:%ArteonRem` |
| `:ArteonPx` | converts rem to px in the same way |
| `:ArteonContrast #1d4ed8 #fff` | shows the contrast ratio and the WCAG level. Without colors it reads them from the current line |
| `:ArteonWidget px-to-rem lang=de theme=dark` | puts the embed code of one of more than 300 [free tools](https://arteontools.com/widgets) below the cursor. The Tab key completes names and options |

Set the root font size with `let g:arteontools_root_size = 10`. The default is 16. All options are described in `:help arteontools`.

The plugin makes no network requests. A widget loads from arteontools.com when somebody opens your page. The link to the tool page is off by default.

## Installation

With [vim-plug](https://github.com/junegunn/vim-plug):

```vim
Plug 'OskarWiktor/arteontools', { 'rtp': 'vim' }
```

Without a plugin manager:

download [arteontools-vim-1.0.0.zip](https://github.com/OskarWiktor/arteontools/raw/main/downloads/arteontools-vim-1.0.0.zip) and unpack it in `~/.vim/pack/arteontools/start/`, or in `~/.local/share/nvim/site/pack/arteontools/start/` for Neovim. Then run `:helptags ALL`.

## Tests

```
cd vim
vim -Nu NONE -es -S test/run.vim
```
