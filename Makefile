.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: NeoVim Modal Editor
# ----------------------------------------------------------------

.PHONY: actions actions-audit actions-logs actions-logs-all actions-rerun actions-cancel help hooks test headless bench format prettier ci clean

ACTIONS_REPOS = .
UI            = sh .scripts/ui.sh

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	. ./.scripts/ui.sh; \
	_ui_help_header "NeoVim — Configuração Modular FHS em Lua & LSP"; \
	_ui_help_sec "Setup & Ganchos:"; \
	_ui_help_cmd "hooks"            "Configura e aplica permissões canônicas em .githooks"; \
	_ui_help_sec "Qualidade & Validação:"; \
	_ui_help_cmd "test"             "Valida inicialização em modo headless"; \
	_ui_help_cmd "headless"         "Executa boot limpo headless do Neovim"; \
	_ui_help_cmd "bench"            "Mede tempo de inicialização headless (< 25ms)"; \
	_ui_help_cmd "format"           "Formata documentações Markdown com Prettier"; \
	_ui_help_cmd "prettier"         "Formata documentações Markdown com Prettier"; \
	_ui_help_cmd "clean"            "Remove artefatos temporários e cache local"; \
	_ui_help_cmd "ci"               "Executa suíte de validação local do NeoVim"; \
	_ui_help_sec "CI/CD & GitHub Actions:"; \
	_ui_help_cmd "actions"          "Resumo enxuto dos últimos runs de CI/CD (via gh)"; \
	_ui_help_cmd "actions-audit"    "Auditoria estruturada de CI/CD (jobs, falhas e sinais)"; \
	_ui_help_cmd "actions-logs"     "Exibe logs de falha dos últimos runs (via gh)"; \
	_ui_help_cmd "actions-logs-all" "Exibe log completo de todos os últimos runs (via gh)"; \
	_ui_help_cmd "actions-rerun"    "Re-executa apenas jobs falhos/cancelados"; \
	_ui_help_cmd "actions-cancel"   "Cancela todos os runs ativos/travados"; \
	printf '\n'

### ================================
### GIT HOOKS & PERMISSIONS
### ================================
hooks:
	$(UI) step "Configurando ganchos Git (.githooks)..."
	chmod 0755 .githooks/pre-commit .githooks/commit-msg 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	$(UI) ok "NeoVim: core.hooksPath -> .githooks"

### ================================
### TESTING & VALIDATION
### ================================
test: headless

headless:
	$(UI) step "Validando inicialização headless do NeoVim..."
	if command -v nvim > "/dev/null" 2>&1; then \
		nvim --headless -u init.lua -c "quit" > "/dev/null" 2>&1 && $(UI) ok "NeoVim: headless OK"; \
	else \
		$(UI) info "nvim não encontrado no PATH; ignorando teste headless."; \
	fi

bench:
	$(UI) step "Medindo tempo de inicialização do NeoVim..."
	if command -v nvim > "/dev/null" 2>&1; then \
		rm -f /tmp/nvim-bench.log; \
		nvim --headless -u init.lua --startuptime /tmp/nvim-bench.log -c "quit" > "/dev/null" 2>&1; \
		_ms=$$(awk '/--- NVIM STARTED ---/ { print $$1 }' /tmp/nvim-bench.log | tail -n 1); \
		$(UI) ok "NeoVim startup: $${_ms} ms"; \
	else \
		$(UI) info "nvim não encontrado no PATH; ignorando benchmark."; \
	fi

format: prettier
	$(UI) ok "Formatação concluída"

prettier:
	$(UI) step "Formatando documentações e configurações com Prettier..."
	if command -v prettier > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/OSS/*" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec prettier --write {} + 2> "/dev/null" || true; \
	elif command -v npx > "/dev/null" 2>&1; then \
		find . -type f \( -name "*.md" -o -name "*.json" -o -name "*.jsonc" -o -name "*.yml" -o -name "*.yaml" -o -name "*.html" -o -name "*.css" \) \
			-not -path "*/OSS/*" -not -path "*/.git/*" -not -path "*/.venv/*" -not -path "*/node_modules/*" \
			-not -path "*/var/*" -not -path "*/tmp/*" -not -path "*/build/*" -not -path "*/dist/*" \
			-not -path "*/target/*" -not -path "*/.cache/*" \
			-exec npx --yes prettier --write {} + 2> "/dev/null" || true; \
	else \
		$(UI) warn "Prettier não encontrado no PATH."; \
	fi

clean:
	$(UI) step "Limpando artefatos temporários e cache local..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2> "/dev/null" || true
	find . -type f \( -name "*.pyc" -o -name "*.pyo" -o -name "*~" -o -name ".DS_Store" \) -delete 2> "/dev/null" || true
	$(UI) ok "Artefatos temporários removidos"

ci: test
	$(UI) ok "NeoVim 100% pronto para produção"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py summary $(ACTIONS_REPOS)

actions-audit:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py audit $(ACTIONS_REPOS)

actions-logs:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-failed $(ACTIONS_REPOS)

actions-logs-all:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py logs-all $(ACTIONS_REPOS)

actions-rerun:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py rerun $(ACTIONS_REPOS)

actions-cancel:
	PYTHONDONTWRITEBYTECODE=1 python3 .scripts/actions.py cancel $(ACTIONS_REPOS)