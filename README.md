# ⚡ Universal NeoVim Configuration

> Configuração modular, declarativa e resiliente do NeoVim com arquitetura FHS em Lua, Lazy.nvim, Mason LSP e tema Kanagawa.

[![Environment](https://img.shields.io/badge/🏛️_Environment-Hub-blue)](https://github.com/GabrielFrigo4/environment)
[![NeoVim](https://img.shields.io/badge/NeoVim-0.10%2B-green?logo=neovim&logoColor=white)](https://neovim.io/)
[![Lua](https://img.shields.io/badge/Lua-5.1_%2F_LuaJIT-blue?logo=lua&logoColor=white)](init.lua)
[![License](https://img.shields.io/badge/License-MIT-green?logo=open-source-initiative&logoColor=white)](LICENSE)
[![Roadmap](https://img.shields.io/badge/🗺️_Roadmap-TODO.md-teal)](TODO.md)
[![Contributing](https://img.shields.io/badge/🤝_Contributing-CONTRIBUTING.md-orange)](CONTRIBUTING.md)

---

## 🧭 Visão Geral

Este repositório contém a configuração oficial do **NeoVim** de Gabriel Frigo, integrando a **Suíte de Editores** do [Universal Environment](https://github.com/GabrielFrigo4/environment). A estrutura adota a convenção de hierarquia UNIX FHS (`etc/`, `lib/`, `opt/`) para clareza e manutenção desacoplada.

- **Modularidade & Resiliência:** Carregamento protegido com `pcall` em `lua/opt/init.lua` para garantir inicialização sem falhas.
- **Ecossistema Lazy.nvim:** Instalação e gestão declarativa e assíncrona de plugins.
- **Mason LSP:** Gestão e autoconfiguração de Language Servers com fallback de capabilities.
- **Tema Kanagawa:** Visual relaxante e tema com fallback silencioso para `habamax` / `default`.
- **Tipografia Homologada:** Projetado e calibrado para **`JetBrainsMono Nerd Font`** (versão 3.x+), garantindo ícones nítidos em file trees, statuslines, diagnósticos LSP e buffers.
- **Ergonomia de Cursor Multi-Modo:** Suporte a `guicursor` em PTYs gráficos e módulo reativo (`ModeChanged`) nos 5 modos de hardware em consoles Linux TTY (`\27[?2c` a `\27[?6c`) com auto-cura estática no encerramento (`\27%G\27[?16;238;0c`).

---

## 📁 Catálogo da Estrutura

| Diretório / Arquivo                  | Descrição                                                                       |
| :----------------------------------- | :------------------------------------------------------------------------------ |
| [`TODO.md`](TODO.md)                 | Roadmap estratégico, matriz de status e backlog de evolução                     |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Guia de contribuição, configuração de ganchos Git e quality gates               |
| [`neovim.sh`](neovim.sh)             | Interface unificada de componente (CLI para test, doctor, help)                 |
| [`init.lua`](init.lua)               | Ponto de entrada que carrega em ordem `lib`, `etc` e `opt`                      |
| [`lua/etc/`](lua/etc/)               | Opções do editor (`options.lua`), atalhos (`keymaps.lua`), autocmds e clipboard |
| [`lua/lib/`](lua/lib/)               | Bibliotecas auxiliares e utilitários (`nvim.lua`)                               |
| [`lua/opt/`](lua/opt/)               | Plugins: `lazy.lua`, `mason.lua` (Mason), `treesitter.lua`                      |
| [`AGENTS.md`](AGENTS.md)             | Briefing arquitetural para agentes de inteligência artificial                   |
| [`PRINCIPLES.md`](PRINCIPLES.md)     | Os 22 Princípios de Engenharia UNIX + Clean Code                                |
| [`ENVIRONMENT.md`](ENVIRONMENT.md)   | Manifesto do ecossistema Universal Environment                                  |

---

## 🚀 Instalação e Uso Rápido

### Opção A — Modo Versionado (Recomendado para Manutenção)

Clona o repositório diretamente no destino canônico com controle de versão Git ativo, permitindo atualizações automáticas contínuas via `uped` ou `git pull`.

#### 🐧 Unix (Linux, FreeBSD, OpenBSD, NetBSD, macOS)

```sh
git clone "https://github.com/GabrielFrigo4/neovim.git" "${HOME}/.config/nvim"
```

#### 🪟 Windows (PowerShell Nativo)

```powershell
git clone "https://github.com/GabrielFrigo4/neovim.git" "$env:LOCALAPPDATA\nvim"
```

#### 🪟 Windows (MSYS2 / Git Bash)

```sh
git clone "https://github.com/GabrielFrigo4/neovim.git" "${HOME}/.config/nvim"
```

---

### Opção B — Modo Standalone Limpo (Zero-Bloat / Produção)

> [!TIP]
> **Filosofia Zero-Bloat:** Ideal para servidores, contêineres ou computadores de terceiros onde o controle de versão Git e artefatos de desenvolvimento não são necessários. Clona a árvore rasa (`--depth=1`) e remove metadados (`.git*`, `.agents`, `*.md`), deixando apenas a configuração estritamente executável.

#### 🐧 Unix (Linux, FreeBSD, OpenBSD, NetBSD, macOS & MSYS2)

```sh
git clone --depth=1 "https://github.com/GabrielFrigo4/neovim.git" "${HOME}/.config/nvim" && \
  rm -rf "${HOME}/.config/nvim/.git"* "${HOME}/.config/nvim/.agents" "${HOME}/.config/nvim/"*.md
```

#### 🪟 Windows (PowerShell)

```powershell
git clone --depth=1 "https://github.com/GabrielFrigo4/neovim.git" "$env:LOCALAPPDATA\nvim"
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\nvim\.git*", "$env:LOCALAPPDATA\nvim\.agents", "$env:LOCALAPPDATA\nvim\*.md" -ErrorAction SilentlyContinue
```

---

### ⚙️ Integração com o Universal Environment

Quando operado a partir do [Universal Environment](https://github.com/GabrielFrigo4/environment):

Atualizar a suíte de editores com o upstream:

```sh
make uped
```

Implantar o repositório no destino canônico (~/.config/nvim):

```sh
make deploy
```

---

### 🔍 Validação Headless

```sh
nvim --headless -c "quit"
```

---

## 🚀 Setup do Projeto & Ganchos Git

Para configurar o ambiente de desenvolvimento local, ativar os quality gates automáticos e validar a integridade do repositório:

```sh
make hooks   # Configura .githooks e permissões canônicas
make test    # Valida inicialização em modo headless (nvim --headless)
make ci      # Bateria completa de validação local
```

> 🤝 **Instruções Detalhadas:** Consulte o [CONTRIBUTING.md](CONTRIBUTING.md) para convenções de commits, arquitetura FHS em Lua, regras de plugins e quality gates.

---

## 🌐 Plataformas Suportadas (Out-of-the-Box)

- **7 SOs Cidadãos de Primeira Classe:** `Linux`, `FreeBSD`, `Windows`, `macOS`, `OpenBSD`, `NetBSD` e `illumos` — projetado para operar _out-of-the-box_ imediatamente após `git clone`.
