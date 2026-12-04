# AGENTS.md

## Repository layout

- `.config/nvim/` contains the Neovim 0.11.5 configuration. `init.lua` loads core options and keymaps, lazy.nvim, then core LSP. Under `lua/`, `config/core/` holds editor defaults and LSP setup, `config/lazy.lua` bootstraps lazy.nvim, `config/plugins/` holds plugin specs, and `utils.lua` holds shared helpers. Filetype overrides live in `ftplugin/`.
- `shell/` contains Bash aliases, exports, and completion settings. `install.sh` manages a source block in `~/.bashrc`, uses GNU Stow to link dotfiles into the home directory, and offers to install packages and tools. `.stow-local-ignore` controls Stow exclusions.
- `.tmux.conf` configures tmux and TPM. Keep pane navigation coordinated with Neovim's `vim-tmux-navigator` spec when changing shared bindings.
- `.vimrc` configures Vim. `.gdbinit` is the GDB entry point, with supporting scripts in `.gdb.d/`.

## Neovim conventions

- Use two spaces for new Lua code and aim for lines of 120 characters or fewer. Keep existing indentation in surrounding code and avoid unrelated reformatting. Use snake_case names and uppercase constants.
- Use single-quoted strings by default. Keep variables and functions local unless the module exports them. Use an explicit module table for utilities and return spec tables from plugin files.
- Keep eager `require()` calls near the top of the file. Load plugin modules inside their config or callbacks when needed for lazy loading. Prefer Neovim APIs where available and use `vim.fn.stdpath()` for standard Neovim directories.
- Use the helpers in `utils.lua` for keymaps. Mode-specific helpers such as `nmap(lhs, rhs, desc, opts)` take the description third. The generic `map(mode, lhs, rhs, desc, opts)` takes it fourth. Always provide a clear description. Omitting `opts` defaults to `{ silent = true }`.
- Use `vim.api.nvim_create_autocmd()` for autocommands. Keep callbacks focused and use `pcall()` when an optional dependency may be absent.
- Put plugin specs in `lua/config/plugins/` with minimal dependencies. Use `opts` for simple setup and a `config` function for custom setup. Choose load events based on when the feature is needed, such as `VeryLazy` for noncritical plugins. Set priority when startup order matters.

## LSP and completion

Paths in this section are relative to `.config/nvim/`.

- `lua/config/plugins/lsp.lua` configures Mason to install `bashls`, `clangd`, `lua_ls`, `perlnavigator`, `pylsp`, and `ts_ls`.
- `lua/config/core/lsp.lua` configures and enables servers with `vim.lsp.config()` and `vim.lsp.enable()`. Register buffer-local LSP keymaps in `LspAttach`. Use `cmp_nvim_lsp.default_capabilities()` when available.
- `lua/config/plugins/cmp.lua` owns the completion menu, sources, and LuaSnip expansion. `lua/config/plugins/lsp_signature.lua` owns automatic signature help.

## Validation

The repo has no automated test suite. Run the relevant syntax checks from the repository root. These commands do not load the dotfiles or install plugins.

```bash
bash -n install.sh
(for file in shell/*.sh; do bash -n "$file" || exit; done)
nvim --headless -u NONE -i NONE \
  '+lua for _, file in ipairs(vim.fn.glob(".config/nvim/**/*.lua", false, true)) do assert(loadfile(file)) end' +qa
```

For a Neovim startup check, run this from the repository root:

```bash
nvim --clean --cmd 'set runtimepath^=.config/nvim' -u .config/nvim/init.lua
```

Startup can bootstrap lazy.nvim and install missing plugins or language servers. Check `:messages` and `:Lazy`, then exercise the changed feature in a relevant buffer. For LSP changes, run `:checkhealth vim.lsp` and verify server attachment and the affected mappings. `<Space>e` opens diagnostic details and `<Space>ft` requests formatting in an LSP-attached buffer.

Running `install.sh` changes the home directory and can install packages. Use Bash syntax checks for routine installer edits and exercise behavior with a disposable home directory.
