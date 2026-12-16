---
description: Regras de engenharia, proteção pcall, estrutura FHS em Lua e startup headless para o NeoVim.
globs: "**/*"
always_on: true
---

# NeoVim — Regras de Engenharia

Diretrizes de desenvolvimento para a configuração modular em Lua do NeoVim (`${HOME}/.config/nvim`).

## Invariantes de Código Lua

1. **Carregamento protegido:** todo `require()` em módulos opcionais ou de terceiros (`mason`, `cmp`, `telescope`, `treesitter`) deve rodar via `pcall` com valores padrão seguros.
2. **Separação FHS:**
    - `lua/etc/`: apenas opções, atalhos e autocmds de core.
    - `lua/lib/`: apenas funções puras e utilitários reutilizáveis.
    - `lua/opt/`: apenas setups de plugins externos.
3. **Comentários em 3 camadas:** topo com 64 `-` (`-- ----...`), seções com 32 `=` (`-- ====...`) e subseções com 32 `-` (`-- ----...`). Não inclua comentários redundantes.
4. **Performance e validação:** startup em headless (`nvim --headless -u init.lua -c "quit"`), `make test` e `git diff --check` devem encerrar com código `0` e sem erros no `stderr`.
