# Waris's Neovim Setup (Solarized Osaka · Agentic Coding)

A clean, modular, cross-platform (**Windows**, **macOS**, **Linux**) Neovim configuration built for **Neovim 0.11+** and `lazy.nvim`, inspired by [`craftzdog/dotfiles`](https://github.com/craftzdog/dotfiles) and Takuya Matsuyama's [agentic coding workflow](https://www.devas.life/effective-neovim-setup-for-agentic-coding-towards-2027/).

- **Theme:** `craftzdog/solarized-osaka.nvim` (`vivid` + transparent)
- **Plugin Manager:** `lazy.nvim` (with locked plugin versions in `lazy-lock.json`)
- **Completion:** `blink.cmp` + `copilot.lua` inline suggestions
- **Picker & UI:** `snacks.nvim`, `noice.nvim` (floating cmdline), `lualine.nvim`, `incline.nvim`, `mini.icons`, custom Solarized Osaka tabline, `which-key.nvim`
- **Git & Diff Review:** `codediff.nvim`, `mini.diff`, `gitsigns.nvim`, `gitlinker.nvim`, `lazygit` + `git-delta`
- **File Explorer:** `oil.nvim` (floating directory editor with preview)
- **Formatting & LSP:** `conform.nvim`, `mason.nvim`, `mason-tool-installer.nvim`, native `vim.lsp.config` / `vim.lsp.enable`

---

## Supported Coding Languages

| Language / Stack | LSP Server | Formatter / Linter | Treesitter Parsers | Indent |
| :--- | :--- | :--- | :--- | :--- |
| **TypeScript / JavaScript** (React, Next.js, Node, NestJS, Fastify, Express, Angular, React Native) | `vtsls`, `eslint` | `prettierd` / `prettier` *(falls back to `oxfmt` if `.oxfmtrc*` exists)* | `javascript`, `typescript`, `tsx`, `jsdoc`, `graphql` | 2 spaces |
| **HTML / CSS / SCSS / Tailwind** | `html`, `cssls`, `tailwindcss` | `prettierd` / `prettier` | `html`, `css`, `scss` | 2 spaces |
| **C / C++** | `clangd` | `clang-format` | `c`, `cpp`, `cmake` | 4 spaces |
| **Python** | `pyright` | `ruff` *(fallback `black`)* | `python` | 4 spaces |
| **Go** | `gopls` | `goimports`, `gofumpt` | `go`, `gomod` | 4 tabs |
| **Rust** | `rust_analyzer` | `rustfmt` | `rust`, `toml` | 2 spaces |
| **Zig** | `zls` | `zigfmt` | `zig` | 2 spaces |
| **Java** | `jdtls` | LSP fallback | `java` | 4 spaces |
| **Lua** (Neovim config) | `lua_ls` | `stylua`, `selene` | `lua`, `luadoc`, `vim`, `vimdoc` | 2 spaces |
| **Config / Data / DevOps** | `jsonls`, `yamlls`, `dockerls` | `prettierd` / `shfmt` | `json`, `jsonc`, `yaml`, `toml`, `sql`, `xml`, `dockerfile`, `bash`, `gitignore`, `diff`, `http`, `markdown`, `markdown_inline`, `query`, `regex` | 2 spaces |

> **Language toolchain notes:** `mason.nvim` installs the LSP servers and formatters automatically, while the language runtimes themselves (`node`, `python`, `go`, `rustc`/`cargo`, `zig`, JDK 21+ for `jdtls`) should be installed on the machine.

---

## Requirements

- **Neovim** `>= 0.11`
- **Git**
- **A C compiler** for Treesitter parsers (`gcc` / `clang` / `zig`)
- **CLI tools:** `ripgrep` (`rg`), `fd`, `lazygit`, `git-delta`, `gh` (optional)
- **A Nerd Font** (this setup uses **JetBrainsMono Nerd Font**)
- **Optional:** [WezTerm](https://wezfurlong.org/wezterm/) for matching Solarized Osaka transparency, font ligatures, and pane splits
- **Optional:** [Antigravity CLI (`agy`)](https://antigravity.google/docs/getting-started) for integrated terminal agentic coding (`<leader>aa` / `<leader>af`)

---

## Installation

### 1. Windows (PowerShell + `winget`)

```powershell
# Install prerequisites
winget install --exact --id Neovim.Neovim
winget install --exact --id BurntSushi.ripgrep.MSVC
winget install --exact --id sharkdp.fd
winget install --exact --id JesseDuffield.lazygit
winget install --exact --id dandavison.delta
winget install --exact --id GitHub.cli
winget install --exact --id DEVCOM.JetBrainsMonoNerdFont
winget install --exact --id wez.wezterm

# Back up any existing config, then clone
if (Test-Path "$env:LOCALAPPDATA\nvim") {
  Move-Item "$env:LOCALAPPDATA\nvim" "$env:LOCALAPPDATA\nvim.bak"
}
git clone https://github.com/warissayed/nvim_setup.git "$env:LOCALAPPDATA\nvim"

# (Optional) Matching WezTerm config
Copy-Item "$env:LOCALAPPDATA\nvim\extras\wezterm.lua" "$env:USERPROFILE\.wezterm.lua"

# (Optional) Matching Windows Terminal theme:
# Import extras\windows-terminal-solarized-osaka.json into Windows Terminal settings.json "schemes"
# and set profiles.defaults.colorScheme = "Solarized Osaka Vivid", useAcrylic = true, opacity = 85

# (Optional) Matching Solarized Osaka git-delta config
Get-Content "$env:LOCALAPPDATA\nvim\extras\delta.gitconfig" | Add-Content "$env:USERPROFILE\.gitconfig"

# (Optional) Install Antigravity CLI (agy)
irm https://antigravity.google/cli/install.ps1 | iex
```

### 2. macOS (Homebrew)

```bash
# Install prerequisites
brew install neovim ripgrep fd lazygit git-delta gh zig
brew install --cask font-jetbrains-mono-nerd-font wezterm

# Back up any existing config, then clone
[ -d ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak
git clone https://github.com/warissayed/nvim_setup.git ~/.config/nvim

# (Optional) Matching WezTerm config
cp ~/.config/nvim/extras/wezterm.lua ~/.wezterm.lua

# (Optional) Matching Solarized Osaka git-delta config
cat ~/.config/nvim/extras/delta.gitconfig >> ~/.gitconfig

# (Optional) Install Antigravity CLI (agy)
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

### 3. Linux

```bash
# Ubuntu / Debian
sudo apt update && sudo apt install -y git ripgrep fd-find build-essential curl unzip
# Note: install latest Neovim (>= 0.11), lazygit, and git-delta from their GitHub releases (or brew/snap)
# Make sure `fd` is on PATH (on Debian/Ubuntu the binary is `fdfind`):
#   mkdir -p ~/.local/bin && ln -s "$(which fdfind)" ~/.local/bin/fd

# Arch Linux
sudo pacman -S neovim git ripgrep fd lazygit git-delta github-cli gcc ttf-jetbrains-mono-nerd

# Fedora
sudo dnf install neovim git ripgrep fd-find lazygit git-delta gh gcc

# Back up any existing config, then clone
[ -d ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.bak
git clone https://github.com/warissayed/nvim_setup.git ~/.config/nvim

# (Optional) Matching WezTerm config
cp ~/.config/nvim/extras/wezterm.lua ~/.wezterm.lua

# (Optional) Matching Solarized Osaka git-delta config
cat ~/.config/nvim/extras/delta.gitconfig >> ~/.gitconfig

# (Optional) Install Antigravity CLI (agy)
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

---

## First Launch

1. Open a **fresh WezTerm window** (or terminal configured with `JetBrainsMono Nerd Font`) and run:
   ```bash
   nvim
   ```
2. Wait briefly while:
   - `lazy.nvim` installs all plugins from `lazy-lock.json`
   - `mason-tool-installer` installs LSPs & formatters in the background (check progress with `:Mason`)
   - `nvim-treesitter` compiles syntax parsers
3. Run `:Copilot auth` once inside Neovim to sign in to GitHub Copilot (skip if you don't use Copilot).
4. Run `:checkhealth` if anything looks off.

---

## Keymaps Cheat Sheet

Leader key is `Space`. Pause briefly after pressing `<leader>`, `;`, or `s` to see `which-key` popups.

### Finding, Pickers & Explorer
| Key | Action |
| :--- | :--- |
| `;f` | Find files (includes hidden files) |
| `;r` | Live grep across project |
| `;;` | Resume last picker |
| `\\` | Switch open buffers (jumps to existing split/tab if open) |
| `;e` | Search diagnostics |
| `;t` | Search `TODO` / `FIXME` / `NOTE` comments |
| `;n` | Notifications history |
| `<leader>e` / `Ctrl+b` | Toggle **sidebar file tree** (`snacks.explorer`, VS Code style) |
| `sf` | Open floating `oil.nvim` file explorer (`h` parent, `Enter` open, `q` close) |
| `<leader>j` | Open `package.json` in a floating window |

### Splits, Tabs & Navigation
| Key | Action |
| :--- | :--- |
| `sv` / `ss` | Split vertically / horizontally |
| `sh` / `sj` / `sk` / `sl` | Move between splits |
| `te` | New tab |
| `Tab` / `Shift+Tab` | Next / previous tab |
| `<leader>w` / `<leader>q` | Save file / quit window |
| `<leader>bd` | Delete hidden buffers |
| `Esc` | Clear search highlight |

### Code, LSP & Formatting
| Key | Action |
| :--- | :--- |
| `gd` / `gD` / `gy` | Goto definition / declaration / type definition |
| `gr` | References picker |
| `gI` | Source definition (TS via `vtsls`) or implementation |
| `K` / `gK` | Hover docs / signature help |
| `Ctrl+k` *(insert)* | Signature help |
| `<leader>ca` | Code action / quick fix |
| `<leader>cr` | Rename symbol |
| `<leader>cR` | Rename file (updates imports) |
| `<leader>f` | Format file (`conform.nvim`, also runs on save) |
| `:ToggleFormatter` | Toggle format-on-save for current buffer |
| `<leader>i` | Toggle inlay hints |
| `]d` / `[d` / `Ctrl+j` | Jump next / previous diagnostic |
| `<leader>xx` / `<leader>xX` | Diagnostics panel (workspace / current buffer, Trouble) |
| `]]` / `[[` | Jump to next / previous word reference |
| `<leader>cl` | LSP info |

### Git & Diff Review
| Key | Action |
| :--- | :--- |
| `;g` | Open `lazygit` |
| `;h` | Git diff hunks picker |
| `<leader>dv` | Toggle `codediff.nvim` visual diff view |
| `<leader>dh` / `<leader>dH` | File history (current file / repo) |
| `<leader>gd` | Toggle `mini.diff` overlay |
| `]c` / `[c` | Jump next / previous git hunk |
| `<leader>gp` / `<leader>gh` / `<leader>gs` | Preview hunk / stage hunk / stage buffer |
| `<leader>gb` / `<leader>gB` | Blame line / blame buffer |

### Agentic Coding (Antigravity CLI `agy`) & Copilot
| Key | Action |
| :--- | :--- |
| `<leader>aa` | Toggle **Antigravity CLI (`agy`)** in a right-side split |
| `<leader>af` | Toggle **Antigravity CLI (`agy`)** in a floating window |
| `<leader>ap` | Send current `file:line` reference into `agy` |
| `<leader>as` *(visual)* | Send selected codeblock into `agy` |
| `<leader>aq` *(visual)* | Prompt for a question and send it + selected codeblock to `agy` |
| `<leader>ar` | Reload buffers changed on disk *(also runs automatically via `autoread`)* |
| `<leader>yf` | Copy relative path + line number (e.g. `src/app.ts#L42`) |
| `<leader>yp` | Copy absolute path + line number |
| `<leader>cc` *(visual)* | Copy selection as fenced Markdown codeblock with filename & line |
| `Ctrl+l` *(insert)* | Accept Copilot suggestion |
| `Alt+l` / `Alt+Shift+l` *(insert)* | Accept Copilot word / line |
| `Alt+]` / `Alt+[` *(insert)* | Next / previous Copilot suggestion |
| `Ctrl+]` *(insert)* | Dismiss Copilot suggestion |

### WezTerm Panes (`extras/wezterm.lua`)
| Key | Action |
| :--- | :--- |
| `Ctrl+Shift+D` / `Ctrl+Shift+E` | Split pane right / down |
| `Alt+Shift+H/J/K/L` | Switch active terminal pane |
| `Ctrl+Shift+Z` | Zoom / unzoom active pane |

---

## Repository Structure

```text
.
├── init.lua                 # Bootstrap entry point
├── lazy-lock.json           # Pinned plugin versions
├── extras/
│   ├── wezterm.lua                          # Cross-platform Solarized Osaka Vivid WezTerm config
│   ├── delta.gitconfig                      # Solarized Osaka git-delta config
│   └── windows-terminal-solarized-osaka.json # Windows Terminal color scheme
├── after/lsp/
│   ├── clangd.lua           # C/C++ overrides
│   ├── cssls.lua            # CSS/SCSS/LESS overrides
│   ├── lua_ls.lua           # Lua/Neovim overrides
│   └── vtsls.lua            # TypeScript inlay hints & move-to-file
└── lua/
    ├── config/
    │   ├── autocmds.lua     # Per-language indent, yank highlight, cursorline
    │   ├── commands.lua     # :ToggleFormatter
    │   ├── keymaps.lua      # Core motions, splits, agent yank helpers
    │   └── options.lua      # Editor defaults & persistent undo
    ├── plugins/
    │   ├── init.lua         # lazy.nvim bootstrap & plugin specs
    │   ├── ui.lua           # Theme, snacks, noice, lualine, incline, codediff
    │   ├── editor.lua       # blink.cmp, conform, mini.pairs/diff, gitsigns, colors
    │   ├── lsp.lua          # mason + mason-tool-installer + vim.lsp.enable
    │   ├── treesitter.lua   # Parsers & highlighting (Zig compiler on Windows)
    │   ├── util.lua         # oil.nvim & copilot.lua
    │   └── keymaps.lua      # Plugin keymaps
    └── utils/
        ├── antigravity.lua  # Antigravity CLI (agy) split/float & code senders
        ├── editor.lua       # Yank ref, copy codeblock, package.json float
        ├── icons.lua        # Nerd Font icons
        ├── lazygit.lua      # Lazygit launcher
        ├── lualine.lua      # Pretty path, root dir, macro indicator
        └── tabline.lua      # Minimal Solarized Osaka tabline
```

---

## Updating

```bash
# Pull latest config on any machine
git -C ~/.config/nvim pull             # macOS / Linux
git -C "$env:LOCALAPPDATA\nvim" pull   # Windows PowerShell
```

Inside Neovim:
- `:Lazy sync` — sync/update plugins
- `:MasonToolsUpdate` — update LSP servers & formatters
- `:TSUpdate` — update Treesitter parsers

> **Note:** On this setup, `mouse = "a"` is enabled to ease the transition from VS Code. To switch to strict keyboard-only mode, change it to `vim.opt.mouse = ""` in `lua/config/options.lua`.
