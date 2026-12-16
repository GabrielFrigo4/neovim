---
name: universal-neovim
description: >-
    ATIVE ao manter, auditar ou depurar o repositório Editor/NeoVim: módulos Lua
    (init.lua, lua/etc, lua/lib, lua/opt), Lazy.nvim, Mason LSP, Tree-sitter,
    ergonomia de cursor PTY/TTY ou testes em modo headless.
---

# Universal NeoVim — Runbook Operacional

Este guia orienta a manutenção, auditoria e validação da configuração modular do `NeoVim` moderno em Lua/LuaJIT.

## Diretrizes e Baseline

1. **Baseline (NeoVim moderno e LuaJIT):** usa APIs nativas (`vim.lsp`, `vim.treesitter`, `vim.keymap.set`, `vim.opt`). `init.lua` delega na ordem `lib` → `etc` → `opt`.
2. **Resiliência com `pcall`:** módulos em `lua/opt/init.lua` carregam sob `pcall`, garantindo boot sem falhas mesmo sem plugins instalados.
3. **Clone soberano:** `${HOME}/.config/nvim` (UNIX/MSYS2) ou `%LOCALAPPDATA%\nvim` (Windows nativo), sem symlinks manuais.
4. **Cursor reativo (PTY vs. Linux TTY):**
    - **PTY gráfico:** `guicursor` (`n-v-sm:block,i-ci:ver25,c:ver25,r-cr:hor50,o:hor50,ve:ver35`).
    - **Linux TTY (`vim.env.TERM == 'linux'`):** `autocmd` injeta os 5 formatos do Linux VT: inserção `\x1b[?2c`, comando `\x1b[?3c`, substituição/operator `\x1b[?4c`, visual/select `\x1b[?5c` (`highlight Visual cterm=NONE ctermfg=15 ctermbg=4`, paleta 16 cores) e normal `\x1b[?6c`.
    - Em raw TTY, força `vim.opt.guicursor = ''` e `cursorcolumn = not is_raw_tty` sobre `habamax`. Em `VimLeave`/`VimSuspend`, restaura `\x1b%G\x1b[?16;238;0c`.

## 1. Validação Headless e Diagnóstico

```sh
make test
./neovim.sh test
nvim --headless -u init.lua -c "quit"
./neovim.sh doctor
```

O processo deve encerrar com código `0` e zero tracebacks no `stderr`. Dentro do editor, use `:checkhealth`.

## 2. Lazy.nvim, Mason e Tree-sitter

- **Lazy.nvim:** `:Lazy sync`, `:Lazy`, `:Lazy check`, `:Lazy clean`.
- **LSP e Tree-sitter:** `:Mason`, `:LspInfo`, `:TSUpdate` / `:TreeSitterSetup`, `:LspRestart`.

## 3. Sincronização e Referências

```sh
make uped
make install
git clone "https://github.com/GabrielFrigo4/neovim.git" "${HOME}/.config/nvim"
```

- [NeoVim Docs](https://neovim.io/doc/) | [Lua Guide](https://neovim.io/doc/user/lua-guide.html) | [Lazy.nvim](https://github.com/folke/lazy.nvim) | [Mason.nvim](https://github.com/williamboman/mason.nvim) | [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
