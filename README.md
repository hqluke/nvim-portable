# nvim-portable

My Neovim config (LazyVim-based), packaged to drop onto any machine — desktop,
laptop, or a bare Ubuntu box over SSH — without editing tracked files.

Everything machine-specific is resolved at runtime in
[`lua/config/env.lua`](lua/config/env.lua) and overridable with environment
variables, so there are no hardcoded home directories, no Omarchy/Hyprland
assumptions, and no symlinks into a theme manager that only exists on one host.

---

## Install

```bash
git clone git@github.com:hqluke/nvim-portable.git ~/.config/nvim
nvim
```

First launch bootstraps lazy.nvim, installs plugins, compiles treesitter
parsers, and installs LSP servers via Mason. Give it a few minutes and let it
finish before doing anything else.

To try it without touching an existing config:

```bash
git clone git@github.com:hqluke/nvim-portable.git ~/.config/nvim-test
NVIM_APPNAME=nvim-test nvim
```

---

## Requirements

### Neovim 0.11 or newer

Non-negotiable. This config uses `vim.o.winborder` and `vim.lsp.config()`, both
0.11+ APIs. Developed and tested on **0.12.4**.

**This is the most common thing to get wrong on Ubuntu** — `apt install neovim`
ships 0.9.x on 24.04 and older, which will fail at startup. Use one of:

```bash
# Option A: official tarball (recommended, any distro)
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
sudo rm -rf /opt/nvim && sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim

# Option B: unstable PPA
sudo add-apt-repository ppa:neovim-ppa/unstable && sudo apt update && sudo apt install neovim
```

Verify with `nvim --version` before going further.

### A C compiler — required for treesitter

`nvim-treesitter` compiles each language parser from C source **on your
machine** at install time. Without a working `cc`/`gcc` and the standard
toolchain, every parser fails and you lose syntax highlighting, indentation,
and the treesitter-based text objects. This is the single most common cause of
a "why is everything white" fresh install.

### Core tools

| Tool | Why it's needed | Breaks if missing |
|---|---|---|
| `git` | lazy.nvim clones every plugin | Nothing works |
| C compiler + `make` | Compiles treesitter parsers | No highlighting |
| `ripgrep` (`rg`) | Backs the file picker and all live-grep | Picker falls back to `find`, grep dies |
| `fd` / `fdfind` | Preferred file-picker backend; required by the `<leader>aj` / `<leader>ak` directory pickers | Picker falls back to `find` (see note below) |
| `curl` | Mason downloads language servers | No LSP installs |
| `unzip`, `tar`, `gzip` | Mason unpacks releases | No LSP installs |
| `wl-clipboard` / `xclip` | System clipboard integration | Yank doesn't reach other apps |
| A Nerd Font | Icons in the statusline, tabline, and pickers | Boxes and tofu everywhere |

> **The `find` fallback is a trap.** `snacks.nvim` tries `fd`, then `fdfind`,
> then bare `find`. On a machine without `fd` and `rg`, the picker shells out to
> `find` with a long `-not -path` argument list, which fails outright on
> non-GNU `find` (including `bfs`). If the picker throws a "command failed:
> find ..." error, install `fd` and `ripgrep` rather than debugging the config.

### Language runtimes

Mason installs the language *servers*, but they run on toolchains you must
provide yourself:

| Runtime | Powers |
|---|---|
| Node.js + npm | `typescript-language-server`, `eslint`, `prettier`/`prettierd`, `html`/`css`/`emmet` LSPs, `js-debug-adapter` |
| Python 3 + pip | `pyright`, `ruff`, `black`, `djlint`, and the `<leader>rp` run-file binding |
| JDK 21+ | `jdtls`, `java-debug-adapter`, `java-test` |
| .NET SDK | `roslyn`, `omnisharp`, `csharpier` (C# only — skip if you don't write C#) |

Everything is optional except what you actually use — a missing JDK just means
Java support is inert, not that the config breaks.

---

## Per-distro setup

### Ubuntu / Debian

```bash
sudo apt update
sudo apt install -y build-essential git curl unzip ripgrep fd-find \
  python3 python3-pip python3-venv wl-clipboard xclip
```

Then Node (Ubuntu's `apt` Node is too old for several language servers):

```bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
```

Optional, per language:

```bash
sudo apt install -y openjdk-21-jdk    # Java
sudo apt install -y dotnet-sdk-8.0    # C#
```

> **Note on `fd`:** Debian/Ubuntu package it as **`fd-find`** and install the
> binary as **`fdfind`**, not `fd`, to avoid a name collision. This config
> handles that automatically — `snacks.nvim` checks for both names — so no
> symlink is required. If you want a plain `fd` for your own shell use:
> `ln -s $(which fdfind) ~/.local/bin/fd`

### Arch

```bash
sudo pacman -S --needed base-devel git curl unzip ripgrep fd \
  nodejs npm python python-pip wl-clipboard
sudo pacman -S --needed jdk-openjdk       # Java
sudo pacman -S --needed dotnet-sdk        # C#
```

### Fedora / RHEL

```bash
sudo dnf groupinstall -y "Development Tools"
sudo dnf install -y git curl unzip ripgrep fd-find \
  nodejs npm python3 python3-pip wl-clipboard
sudo dnf install -y java-21-openjdk-devel # Java
sudo dnf install -y dotnet-sdk-8.0        # C#
```

### macOS

```bash
xcode-select --install
brew install neovim git ripgrep fd node python openjdk
```

Clipboard works out of the box via `pbcopy`/`pbpaste`. The GUI-spawning
keybinds (`<leader>af`, `<leader>ac`) assume Linux desktop tooling and will
warn instead of firing.

---

## Machine-specific overrides

Set these in your shell profile to adapt one machine without touching tracked
files. All are optional and have sensible auto-detected defaults.

| Variable | Default | Purpose |
|---|---|---|
| `NVIM_TERMINAL` | first of `ghostty`, `kitty`, `alacritty`, `wezterm`, `foot`, `xterm` | Terminal used by the "open in new window" binds |
| `NVIM_FILE_MANAGER` | first of `nautilus`, `thunar`, `dolphin`, `nemo`, `xdg-open` | `<leader>af` target |
| `NVIM_TODOS_REPO` | `~/repos/todos` | Git repo backing the per-project todo float (`<leader>jf`) |
| `NVIM_PROJECT_DIRS` | `~/repos:~/code:~/projects` | Colon-separated dirs the project picker scans. Missing dirs are skipped silently |
| `JAVAFX_LIB` | `~/javaProjects/javafx-sdk-21.0.1/lib` | JavaFX SDK for the jdtls DAP launch config |
| `JAVA_HOME` | newest `/usr/lib/jvm/java-*-openjdk` | JDK for the jdtls runtime setting |

Anything not found degrades to a notification rather than an error. On a
headless SSH box the GUI binds simply say "no terminal emulator found".

---


## What's in here

Built on **LazyVim**, with the `lang.java` extra and the `editor.neo-tree`
extra enabled. ~50 plugins total.

**Editor core**
`lazy.nvim` (plugin manager) · `LazyVim` (base distro) · `snacks.nvim`
(dashboard, terminal, picker, notifier) · `which-key.nvim` · `noice.nvim` +
`nui.nvim` (UI) · `mini.ai` / `mini.pairs` / `mini.surround` / `mini.icons`

**Navigation & search**
`telescope.nvim` + `telescope-project.nvim` · `harpoon` (file marks) ·
`flash.nvim` (jump, bound to `f`/`F`) · `marks.nvim` · `neo-tree.nvim` ·
`aerial.nvim` (symbol outline) · `grug-far.nvim` (find/replace) · `undotree`

> The active file picker is **snacks**, not Telescope, even though Telescope is
> installed. LazyVim auto-selects it since no picker extra is pinned in
> `lazyvim.json`. Confirm at any time with
> `:lua print(LazyVim.pick.picker.name)`.

**Completion**
`blink.cmp` with `friendly-snippets`. Sources are LSP, path, snippets, and
buffer — no AI, no API key, no network calls. This is the fastest and most
capable free completion engine for Neovim; it's written in Rust and ships a
prebuilt binary, so there's nothing to compile.

**LSP & tooling**
`nvim-lspconfig` · `mason.nvim` + `mason-lspconfig` (installs servers) ·
`nvim-navic` (breadcrumbs) · `conform.nvim` (format on save) · `nvim-lint` ·
`trouble.nvim` · `hover.nvim` · `lazydev.nvim`

**Languages**
`nvim-treesitter` (+ textobjects, `nvim-ts-autotag`) · `nvim-jdtls` (Java) ·
`roslyn.nvim` (C#) · plus a custom razor parser and `ejs`/`cshtml`/`axaml`
filetype registration

**Debugging**
`nvim-dap` · `nvim-dap-ui` · `mason-nvim-dap` · `nvim-nio`

**UI**
`bufferline.nvim` · `lualine.nvim` · `gitsigns.nvim` · `todo-comments.nvim` ·
`nvim-web-devicons`

**Sessions**
`resession.nvim` (replaces LazyVim's `persistence.nvim`)

**Themes**
`theme.nvim` (personal vscode.nvim fork) is active. `custom-themes.lua` carries
several alternates installed-but-disabled — flip `enabled` to switch.

---

# Keybindings

Leader is `<Space>`.

Two things to know before the tables:

1. **This config rebinds several core Vim keys.** `f`, `J`, `K`, `H`, `L`, `s`,
   `<`, `>` and `<C-a>` all do something other than what stock Vim does. The
   [Rebound defaults](#rebound-defaults-read-this-first) table covers every one.
2. **You don't have to memorise any of this.** Press `<Space>` and stop —
   which-key pops up a menu of everything available from that prefix, and it
   keeps narrowing as you type. The tables below are for understanding *why*
   things are arranged the way they are.

### Finding a binding you've forgotten

| Key | What it does |
|---|---|
| `<leader>` then wait | which-key menu of every leader binding, grouped |
| `<leader>sk` | Fuzzy-search **all** keymaps by name or key |
| `<leader>?` | Just the bindings active in the current buffer (LSP ones included) |
| `<C-w>` then wait | which-key "hydra" for window management — keep tapping keys without re-pressing `<C-w>` |

### The leader namespace

Leader keys are grouped by first letter. Once the pattern clicks, most bindings
are guessable.

| Prefix | Theme | Examples |
|---|---|---|
| `<leader><leader>` | The file finder you'll use most | — |
| `a` | **A**ctions on files and buffers | create, delete, format-all |
| `b` | **B**uffers | pin, close left/right |
| `c` | **C**ode | Mason, symbols, diagnostics |
| `d` | **D**ebug | breakpoints, stepping |
| `f` | **F**ind | files, config, projects, replace |
| `g` | **G**it | status, blame, diff, lazygit |
| `j` | **J**ump-list: Harpoon + the todo float | pin, cycle, todo |
| `k` | Sessions (the key next to `j`) | save, load, delete |
| `m` | **M**arks | delete marks |
| `r` | **R**un | run this file / project |
| `s` | **S**earch | grep, help, keymaps, registers |
| `t` | **T**est | run test class/method |
| `u` | **U**I toggles | wrap, spell, diagnostics, zen |
| `x` | Diagnostics ("e**x**amine") | Trouble panels |

---

## Rebound defaults (read this first)

| Key | Vim default | Here | Where the original went |
|---|---|---|---|
| `f` | Jump to char on this line | **Flash jump** | Flash supersedes it — see below |
| `F` | Jump to char backwards | **Flash treesitter** | — |
| `s` / `S` | Substitute char / line | **Disabled** — freed for surround | Use `cl` / `cc` |
| `J` | Join lines | **Previous buffer** | `<C-S-K>` |
| `K` | Keyword help | **Next buffer** | `<leader>K` |
| `H` / `L` | Top / bottom of screen | **Move buffer** left / right in the tabline | `gg` / `G` are close enough |
| `<` / `>` | Indent left / right | **Time-travel undo** (`:earlier` / `:later`) | Use `<<` / `>>`, or visual mode |
| `<C-a>` | Increment number | **Select all** (`ggVG`) | — |
| `'` | Jump to mark | **Browse all marks** in a picker | Backtick `` ` `` still jumps |
| `dd` | Delete line | Same — except a **blank** line goes to the black-hole register | — |
| `<C-d>` / `<C-u>` | Half-page scroll | Same, but **recentres the cursor** after | — |
| `<Esc>` | Cancel | **Closes any open floating window** first; otherwise clears search highlight | — |

Why `dd` is special-cased: deleting blank lines to tidy up used to overwrite
whatever you had yanked. Now blank-line deletes are discarded instead, so your
yank survives a cleanup pass.

---

## Flash — the `f` replacement

Flash is the biggest departure from stock Vim, and worth understanding because
it replaces most reasons to count lines or spam `w`.

Press `f`, then type **the two characters you want to jump to**. Every match on
screen gets a highlighted label letter next to it. Press that letter and the
cursor teleports there — anywhere visible, including other windows.

`F` does the same for **syntax nodes** instead of characters: it labels the
enclosing function, block, string and so on, so you can select a whole
construct without knowing its shape.

| Key | Mode | Action |
|---|---|---|
| `f` | normal, visual | Flash jump — 2 chars, then a label |
| `F` | normal, visual | Flash treesitter — jump to / select a syntax node |
| `r` | operator-pending | Remote flash — e.g. `yr` then jump, to yank somewhere else without moving |
| `R` | operator, visual | Treesitter search |
| `<C-s>` | command-line | Toggle flash while typing a `/` search |

Flash's own char mode and search integration are **disabled** here, so `/` and
`;` behave exactly like stock Vim.

---

## Movement & editing

| Key | Mode | Action |
|---|---|---|
| `<A-g>` | insert | Jump to start of line without leaving insert |
| `<A-;>` | insert | Jump to end of line without leaving insert |
| `<C-BS>` | insert | Delete the previous word (Ctrl+Backspace, as in most editors) |
| `<Tab>` / `<S-Tab>` | insert | Next / previous snippet placeholder, else a literal tab |
| `<C-S-K>` | normal | Join the line below, keeping the cursor where it is |
| `<C-a>` | normal | Select the entire file |
| `<C-d>` / `<C-u>` | normal | Half-page down / up, cursor recentred |
| `<C-Space>` | normal | Treesitter incremental selection — press repeatedly to expand the selection outward by syntax node |
| `<` / `>` | normal | Step back / forward through undo history **by time** |
| `gcc` | normal | Toggle comment on this line |
| `gc` | visual | Toggle comment on the selection |
| `gco` / `gcO` | normal | Open a commented line below / above |
| `[<Space>` / `]<Space>` | normal | Insert a blank line above / below without entering insert |

`<` and `>` are not the undo *stack* — they're `:earlier` / `:later`, which
move through the undo **tree** chronologically. That means they can reach edits
that plain `u` has branched away from. `<leader>gu` opens the full tree if you
need to see the branches.

---

## Completion (blink.cmp)

Completion is local only — LSP, filesystem paths, snippets, and words from open
buffers. No AI, no API key, no network.

| Key | Action |
|---|---|
| `<C-\>` | **Accept** the selected item |
| `<C-n>` / `<C-p>` | Next / previous item |
| `<Up>` / `<Down>` | Next / previous item |
| `<C-space>` | Open the menu, or toggle its documentation panel |
| `<C-e>` | Dismiss the menu |
| `<C-b>` / `<C-f>` | Scroll the documentation popup |
| `<C-k>` / `<C-j>` | Scroll the **signature help** popup — the parameter hints that appear after typing `(` |

The menu preselects the first item and auto-inserts as you move, so `<C-n>`
`<C-n>` `<C-\>` is the common rhythm. `<Tab>` is deliberately *not* an accept
key — it belongs to snippet navigation, so it never has to guess which system
you meant.

---

## Files & search

| Key | Action |
|---|---|
| `<leader><leader>` | **The main file finder** — see below |
| `<leader>ff` | Find files from the project root (LazyVim's) |
| `<leader>fF` | Find files from the cwd |
| `<leader>fg` | Find only git-tracked files |
| `<leader>fc` | Find files inside the nvim config |
| `<leader>fn` | New file |
| `<leader>fo` | Open **every** file in the current folder as buffers |
| `<leader>fR` | Recently opened files |
| `<leader>fP` | Project picker (scans the dirs in `$NVIM_PROJECT_DIRS`) |
| `<leader>,` | Switch buffer via picker |
| `<leader>bb` or ``<leader>` `` | Toggle to the previously edited buffer |

### `<leader><leader>` in detail

This is the finder worth knowing well. It differs from `<leader>ff` in four
ways:

- **It always searches from the git repo root**, found by walking up for `.git`.
  In a monorepo, opening a file in `frontend/` still lets you reach `backend/`.
  (`<leader>ff` uses LazyVim's root detection, which stops at the nearest
  project marker such as a `package.json` — a subtly different, narrower scope.)
- **It includes hidden and gitignored files**, so `.github/`, `.env.example`
  and build output are all reachable.
- **It excludes noise directories** — `node_modules`, `dist`, `.next`, `bin`,
  `obj`, `build`, `target`, `__pycache__`, `.venv`, `*.class`, `*.o` and more.
- **`.env` files are listed but never previewed.** Selecting one shows
  `[ preview disabled for .env files ]` instead of your secrets, which matters
  when screen-sharing.

`<Tab>` multi-selects. `<CR>` opens everything selected as buffers at once, so
you can stage four files and land in them all.

### Grep

| Key | Action |
|---|---|
| `<leader>sg` | Live grep in the cwd |
| `<leader>sG` or `<leader>/` | Live grep from the project root |
| `<leader>sw` / `<leader>sW` | Grep the word under the cursor (root / cwd) |
| `<leader>sB` | Grep only open buffers |
| `<leader>sR` | Resume the last picker where you left it |
| `<leader>fa` | Live grep the **entire filesystem** from `/` — slow, but occasionally exactly what you want |
| `<leader>fr` | **Project-wide find & replace** — see below |

`<leader>fr` prompts for a search term and a replacement, sends every match to
the quickfix list, runs `cdo s/…/…/g` across it, then writes every modified
buffer. It's a single irreversible sweep with no preview, so commit first.
For an interactive alternative with live preview, `<leader>sr` opens grug-far.

### Inside any picker

| Key | Action |
|---|---|
| `<Tab>` | Toggle selection on this entry |
| `<CR>` | Open (all selected entries, if any) |
| `<C-h>` or `<A-h>` | Toggle hidden files |
| `<M-j>` / `<M-k>` | Scroll the preview pane down / up |
| `<M-l>` / `<M-h>` | Scroll the preview pane right / left |
| `/` | (normal mode) Refine the current result set |
| `<Esc>` | Close |

---

## Creating and deleting files

| Key | Action |
|---|---|
| `<leader>aj` | Pick a directory starting from the **current file's folder**, then type a filename |
| `<leader>ak` | Same, but the directory picker starts at the **project root** |
| `<leader>al` | Skip the picker — type a full path directly |
| `<leader>ad` | **Delete files** via picker |

All three creators make missing parent directories automatically, so
`components/ui/Button.tsx` works even if `ui/` doesn't exist yet. With
`<leader>al`, a trailing `/` creates a directory instead of a file.

`<leader>ad` opens a picker where `<Tab>` multi-selects; `<CR>` asks for a y/n
confirmation showing how many files, and any open buffer for a deleted file is
wiped so you're not left editing a ghost.

---

## Buffers & windows

Buffer order here is the **visual tabline order**, not Vim's internal buffer
numbers — so `J`/`K` move left/right along the tabs as displayed.

| Key | Mode | Action |
|---|---|---|
| `J` / `K` | normal | Previous / next buffer |
| `H` / `L` | normal | **Move** the current buffer left / right in the tabline |
| `[b` / `]b` | normal | Previous / next buffer (stock aliases) |
| `fm` | normal | Write if modified, then close the buffer |
| `<leader>bD` | normal | Close the buffer *and* its window |
| `<leader>bp` | normal | Pin the buffer (survives "close others") |
| `<leader>bP` | normal | Close every unpinned buffer |
| `<leader>bl` / `<leader>br` | normal | Close all buffers to the left / right |
| `<leader>-` / `<leader>\|` | normal | Split below / right |
| `<leader>wd` | normal | Close the window |
| `<leader>wm` | normal | Zoom the window to fullscreen (toggle) |
| `zj` / `zk` | normal, terminal | Shrink / grow height by 5 |
| `zh` / `zl` | normal, terminal | Shrink / grow width by 20 |

Resizing works from terminal mode too, so you can size a terminal split
without first escaping to normal mode.

---

## Terminal

| Key | Mode | Action |
|---|---|---|
| `fd` | normal | Open the terminal |
| `fd` | terminal | Hide it again |
| `jk` | terminal | Exit terminal mode (instead of `<C-\><C-n>`) |
| `fk` | terminal | Jump to the window above, straight from terminal mode |
| `<leader>ft` / `<leader>fT` | normal | Terminal at the project root / cwd |

Two conveniences worth knowing:

- **`fd` restores your view.** Opening the terminal saves your exact cursor and
  scroll position, and hiding it puts you back — no drift.
- **The shell follows you between projects.** When you open a file belonging to
  a different git repo, the running shell is sent a `cd` to that repo's root and
  cleared. The terminal is therefore always in the project you're looking at.

---

## Harpoon — pinned files

Harpoon is a short, ordered, per-project list of files. When you're cycling
between the same three or four files, it beats a fuzzy finder because the
destination is a fixed key rather than a search.

Typical use: pin your route file, your controller, and your test; then jump
between them with `<leader>1` / `<leader>2` / `<leader>3` without thinking.

| Key | Action |
|---|---|
| `<leader>ja` | Pin the current file to the next free slot |
| `<leader>1`–`<leader>4` | Jump to pinned file 1–4 |
| `<A-l>` / `<A-h>` | Cycle to the next / previous pin |
| `<leader>jl` | Quick menu — reorder or delete pins by editing the list as text |
| `<leader>jk` | Browse pins in Telescope |
| `<leader>jd` | Unpin the current file |
| `<leader>jc` | Clear every pin in this project |

Pins are stored per working directory, so each project keeps its own list.

---

## Marks

Stock Vim marks make you invent a letter and remember it. `ma` here just takes
the next free one.

| Key | Action |
|---|---|
| `ma` | Set the next available mark automatically |
| `'` | Browse every mark in a picker |
| `<C-j>` / `<C-k>` | Jump to the next / previous mark |
| `<leader>ma` | Delete all marks in this buffer |
| `<leader>ml` | Delete marks on the current line |
| `<leader>md` | Delete marks via picker (`<Tab>` multi-selects) |

Vim's automatic marks (`'`, `"`, and `0`–`9`) are protected from `<leader>md` —
it refuses to delete them rather than silently breaking jump history.

---

## LSP

These are buffer-local and appear as soon as a language server attaches, so
they exist in a TypeScript file but not in a plain text one.

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gr` | Find references (excludes the declaration itself) |
| `gi` | Go to implementations |
| `go` | Go to type definition |
| `gh` | **Hover documentation** — see below |
| `gH` | Pick a different hover source (LSP vs man page) |
| `gl` / `<leader>cd` | Line diagnostics in a float |
| `[d` / `]d` | Previous / next diagnostic |
| `[D` | First diagnostic in the buffer |
| `<leader>rn` | Rename the symbol project-wide |
| `<leader>ca` | Code action (quick fixes, imports, refactors) |
| `<leader>fm` | Format this buffer |
| `<leader>xd` | Send diagnostics to the location list |
| `<leader>uh` | Toggle inlay hints |
| `<leader>ud` | Toggle diagnostics display entirely |

`gh` is a three-state toggle, which is unusual and worth internalising: press
once to **open** the hover float, again to **enter** it (so `j`/`k` scroll long
documentation), and again to **close**. `q` or `<Esc>` closes it from inside.
Most hover implementations don't let you get into the window at all, which
makes long docs unreadable.

---

## Diagnostics — Trouble

| Key | Action |
|---|---|
| `<leader>xx` | Every diagnostic in the project |
| `<leader>xX` | Diagnostics for this buffer only |
| `<leader>xl` | LSP definitions / references in a right-hand panel |
| `<leader>xs` | Document symbols |
| `<leader>xL` / `<leader>xQ` | Location list / quickfix list |
| `<leader>xt` / `<leader>xT` | TODO comments (this buffer / project) |
| `[q` / `]q` | Previous / next quickfix item |

The Trouble window takes focus when opened, so you can navigate straight away.

---

## Symbols & outline

| Key | Action |
|---|---|
| `fj` | **Fuzzy-find symbols** in the file — usually the faster of the two |
| `fJ` | Toggle the outline sidebar on the left |

Both are filtered to things worth navigating to — classes, functions, methods,
interfaces, structs, enums, modules — so local variables don't drown the list.

---

## Surround

`mini.surround` operates as `s` + action + motion + character. The `s` prefix is
why stock `s`/`S` are disabled.

| Key | Action |
|---|---|
| `sa{motion}{char}` | **Add** surrounding |
| `sd{char}` | **Delete** surrounding |
| `sr{old}{new}` | **Replace** surrounding |
| `sf` / `sF` | Find surrounding forwards / backwards |
| `sh` | Highlight the surrounding pair |

Worked examples:

| Type this | Result |
|---|---|
| `saiw"` | Wrap the word under the cursor in double quotes |
| `sa$)` | Wrap to end of line in parentheses |
| `sd"` | Remove the surrounding quotes |
| `sr"'` | Change double quotes to single quotes |
| `saiwd` | **Custom:** wrap the word in `<div class="…">`, prompting for the class |
| `sipf` | **Custom:** wrap the paragraph in a ```` ```python ```` fence |

The last two are this config's own additions — `d` for div, `f` for fence.

---

## Formatting

| Key | Action |
|---|---|
| `<leader>fm` | Format the current buffer |
| `<leader>aa` | Format **and save every open buffer** |
| `<leader>ag` | Format **every git-changed file**, open or not |

`<leader>ag` is the pre-commit sweep: it asks git for changed and staged files,
loads each one, formats it, writes it, and unloads any it had to open — then
reports how many were formatted and how many had no formatter. It works on
files you never opened this session.

Format-on-save is already on via `conform.nvim`, and there's an autosave on
leaving insert mode, so these are for catching files that bypassed both.

---

## Running code

| Key | Language | Action |
|---|---|---|
| `<leader>rp` | Python | Run the file; output in a floating window (`q` or `<Esc>` closes) |
| `<leader>rt` | Python | Run in a terminal split, held open until you press Enter |
| `<leader>rt` | C / C++ | Compile with `g++ -std=c++23 -Wall -Wextra`, then run |
| `<leader>rt` | CMake project | `cmake --build -j$(nproc)` then run the binary |
| `<leader>rb` | CMake project | Run the existing binary without rebuilding |
| `<leader>rj` | C# | `dotnet run` from the project root |

`<leader>rt` is deliberately the same key across languages — it's "build and run
this thing" and resolves per filetype. The CMake variants read the binary name
out of the `project(...)` line in `CMakeLists.txt`, so there's nothing to
configure per project.

---

## Java

| Key | Action |
|---|---|
| `<leader>oi` | Organize imports |
| `<leader>ev` | Extract to variable |
| `<leader>em` | Extract to method (works on a visual selection too) |
| `<leader>tc` | Run the test class |
| `<leader>tm` | Run the nearest test method |

Java files also recompile automatically on save.

---

## Debugging

| Key | Action |
|---|---|
| `<F5>` | Start / continue |
| `<F10>` | Step over |
| `<F11>` | Step into |
| `<F12>` | Step out |
| `<leader>db` | Toggle breakpoint |
| `<leader>B` | Conditional breakpoint (prompts for the expression) |
| `<leader>dc` | Clear all breakpoints |

The DAP UI opens automatically when a session starts and closes when it ends.

---

## Sessions

A session is your entire working set — open buffers, window layout, cursor
positions. Sessions here are **named and explicit**, rather than one automatic
session per directory.

| Key | Action |
|---|---|
| `<leader>kk` | **Save.** Reuses the current session's name; prompts if it has none |
| `<leader>kj` | Save under a new name ("save as") |
| `<leader>ks` or `<leader>fp` | Pick a session and load it, most recently used first |
| `<leader>kl` | Restore the auto-saved last session |
| `<leader>kq` | Name, save, and quit in one step (empty name = quit without saving) |
| `<leader>kd` | Delete sessions (`<Tab>` multi-selects, with confirmation) |

Every exit auto-saves to a session called `__last`, which `<leader>kl` restores
— the "I closed the terminal too early" safety net. It only writes when a real
file buffer was open, so quitting from an empty dashboard can't clobber it.

---

## File tree

| Key | Action |
|---|---|
| `<leader>e` | Toggle the tree at the project root |
| `<leader>E` | Toggle the tree at the cwd |
| `e` | (inside the tree) Close it |
| `<Tab>` | (inside the tree) Stage this file |
| `<CR>` | (inside the tree) Open — **all staged files at once**, if any are staged |

The `<Tab>` staging behaviour is a local addition: mark several files, then a
single `<CR>` opens them all as buffers.

---

## Git

| Key | Action |
|---|---|
| `<leader>gg` | Lazygit at the project root |
| `<leader>gs` | Git status |
| `<leader>gb` | Blame the current line |
| `<leader>gd` | Diff hunks |
| `<leader>gf` | History of the current file |
| `<leader>gl` / `<leader>gL` | Git log (root / cwd) |
| `<leader>gS` | Stashes |
| `<leader>gB` | Open the current file on the remote in a browser |
| `<leader>gu` | Undo tree (not git, but lives here by association) |

---

## UI toggles

All under `<leader>u`, all showing a notification of the new state.

| Key | Toggles |
|---|---|
| `<leader>uw` | Line wrap |
| `<leader>us` | Spell check |
| `<leader>ul` / `<leader>uL` | Line numbers / relative numbers |
| `<leader>ud` | Diagnostics |
| `<leader>uh` | Inlay hints |
| `<leader>uc` | Conceal level |
| `<leader>ub` | Dark / light background |
| `<leader>uz` / `<leader>uZ` | Zen mode / zoom |
| `<leader>ug` | Indent guides |
| `<leader>uD` | Dim inactive code |
| `<leader>uC` | Pick a colorscheme |
| `<leader>un` | Dismiss all notifications |

---

## Odds and ends

| Key | Action |
|---|---|
| `<leader>yp` | Copy the current file's absolute path to the system clipboard |
| `<leader>.` | Toggle a scratch buffer |
| `<leader>S` | Pick from existing scratch buffers |
| `<leader>n` | Notification history |
| `<leader>l` | Open Lazy (plugin manager) |
| `<leader>cm` | Open Mason (LSP installer) |
| `<leader>qq` | Quit all |
| `<leader>jf` | Project todo float — see [the section below](#the-project-todo-system) |

---

## Desktop integration

These spawn GUI windows. On a headless VPC they print a warning and do nothing,
so they're harmless over SSH.

| Key | Action |
|---|---|
| `<leader>af` | Open the current file's folder in a file manager |
| `<leader>ac` | New terminal in the cwd running `claude` |
| `<leader>aC` | New terminal in the cwd running `c` |
| `<leader>ai` / `<leader>aI` | New terminal running `~/.wrappers/nvim-term-wrapper` (cwd / buffer dir) |

Which terminal and file manager get used is auto-detected, and overridable with
`$NVIM_TERMINAL` and `$NVIM_FILE_MANAGER`.

---

## Dashboard

The start screen when you open `nvim` with no file:

| Key | Action |
|---|---|
| `f` | Find file |
| `n` | New file |
| `g` | Find text |
| `r` | Recent files |
| `j` | Projects |
| `c` | Config files |
| `k` | Sessions |
| `l` | Restore last session |
| `L` | Lazy |
| `q` | Quit |

---

## The project todo system

`<leader>jf` opens a floating scratchpad of todos **scoped to whichever git
repo you're currently in**. It's backed by a single git repo of markdown files
that syncs itself, so the same notes follow you across machines.

### How it works

1. On `<leader>jf`, it walks up from the cwd to find the enclosing `.git`.
2. It reads that repo's `origin` URL out of `.git/config` and takes the repo
   name from it (falling back to the directory name if there's no remote).
3. It opens `$NVIM_TODOS_REPO/<repo-name>.md` in a centered float, creating the
   file with a `# <repo-name>` heading if it doesn't exist yet.

So working in `~/code/my-api` gives you `todos/my-api.md`, automatically, with
no per-project setup.

### Inside the float

| Key | Action |
|---|---|
| `o` / `O` | New line below/above, pre-filled with `- [ ] ` |
| `L` | Toggle the checkbox on the current line (`[ ]` ↔ `[x]`) |
| `q` / `<Esc>` | Close (saves automatically if modified) |

### Syncing

- **On nvim start:** `git pull --rebase` in the todos repo.
- **On nvim exit:** if anything changed, `git add -A`, commit as
  `auto commit at <timestamp>`, and `git push`.

Because it commits and pushes on exit, the machine needs working git push
credentials for that repo. Conflicts are surfaced as a warning on startup
rather than being resolved automatically — if you see one, fix it by hand in
the todos repo.

### Setup — it's opt-in

The feature disables itself entirely when the repo isn't present, so a fresh
VPC gets no warnings and no background git commands. To turn it on:

```bash
git clone git@github.com:<you>/todos.git ~/repos/todos
```

Or point it somewhere else:

```bash
export NVIM_TODOS_REPO="$HOME/notes/todos"
```

The repo just needs to be a git repo — the markdown files are created as you
go.

---

## Gotchas worth knowing

- **Undo history lives outside the repo.** `undodir` points at
  `stdpath("state")`, not `~/.config/nvim/undodir`. An older version of this
  config wrote undo files into the config directory, which polluted
  `git status` with hundreds of `%home%user%...` entries. Undo files are never
  cleaned up automatically by Neovim — they persist indefinitely.
- **`lazy-lock.json` is tracked.** That's deliberate — it pins every plugin to
  an exact commit so a new machine reproduces a known-good state. Run
  `:Lazy update` to move it forward, and commit the result.
- **Never repeat a package LazyVim already installs.** LazyVim sets
  `opts_extend = { "ensure_installed" }` on `mason.nvim`, so `mason.lua`'s list
  is **appended** to LazyVim's, not merged over it. Listing a package upstream
  already requests puts it in the final list twice, and mason's `refresh()`
  calls `install()` on it twice in one loop — which fails the whole
  `mason.nvim` config with `Package is already installing` on a fresh machine.
  `stylua` and `shfmt` come from LazyVim core; `java-debug-adapter` and
  `java-test` come from the `lang.java` extra. None are repeated in
  `mason.lua`. Check the resolved list for duplicates with:

  ```vim
  :lua =LazyVim.opts("mason.nvim").ensure_installed
  ```

- **Shared LSP keymaps are a module, not a global.** They live in
  `lua/config/lsp_keymaps.lua` and are called as
  `require("config.lsp_keymaps")(bufnr)`. They used to be a global assigned by
  `keymaps.lua`, which only runs on `VeryLazy` — a server attaching before then
  hit a nil global and silently lost every LSP keybind for that buffer.
- **Format on save is on** via `conform.nvim`, and there's an autosave on
  `InsertLeave`/`TextChanged`.
