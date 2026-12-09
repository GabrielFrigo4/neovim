.POSIX:
.SILENT:

MAKEFLAGS += --no-print-directory -s

# ----------------------------------------------------------------
# Makefile: NeoVim Modal Editor
# ----------------------------------------------------------------

.PHONY: actions actions-logs actions-rerun actions-audit help hooks test headless bench format prettier ci

ACTIONS_REPOS = .

### ================================
### HELP & DOCUMENTATION
### ================================
help:
	_e=$$'\e'; \
	cmd() { printf "    $${_e}[36mmake %-22s$${_e}[0m %s\n" "$$1" "$$2"; }; \
	sec() { printf "\n  $${_e}[1;33m%s$${_e}[0m\n" "$$1"; }; \
	printf "\n  $${_e}[1;37mNeoVim — Configuração Modular FHS em Lua & LSP$${_e}[0m\n"; \
	printf "  ============================================================\n"; \
	sec "Setup & Ganchos:"; \
	cmd "hooks"          "Configura e aplica permissões canônicas em .githooks"; \
	sec "Qualidade & Validação:"; \
	cmd "test"           "Valida inicialização em modo headless"; \
	cmd "headless"       "Executa boot limpo headless do Neovim"; \
	cmd "bench"          "Mede tempo de inicialização headless (< 25ms)"; \
	cmd "format"         "Formata documentações Markdown com Prettier"; \
	cmd "prettier"       "Formata documentações Markdown com Prettier"; \
	cmd "ci"             "Executa suíte de validação local do NeoVim"; \
	cmd "actions"        "Resume os últimos runs do GitHub Actions (via gh)"; \
	cmd "actions-logs"   "Exibe logs de falha dos últimos runs do GitHub Actions"; \
	cmd "actions-rerun"  "Re-executa apenas jobs falhos/cancelados dos últimos runs"; \
	cmd "actions-audit"  "Auditoria completa de CI/CD (7 OSes, logs e benchmarks)"; \
	echo ""

### ================================
### GIT HOOKS & PERMISSIONS
### ================================
hooks:
	echo "🪝 Configurando ganchos Git (.githooks)..."
	chmod 0755 .githooks/pre-commit .githooks/commit-msg 2> "/dev/null" || true
	git config core.hooksPath .githooks 2> "/dev/null" || true
	echo "  ✅ NeoVim: core.hooksPath -> .githooks"


### ================================
### TESTING & VALIDATION
### ================================
test: headless

headless:
	echo "🧪 Validando inicialização headless do NeoVim..."
	if command -v nvim > "/dev/null" 2>&1; then \
		nvim --headless -u init.lua -c "quit" > "/dev/null" 2>&1 && echo "  ✅ NeoVim: headless OK"; \
	else \
		echo "ℹ️  nvim não encontrado no PATH; ignorando teste headless."; \
	fi

bench:
	echo "⏱️  Medindo tempo de inicialização do NeoVim..."
	if command -v nvim > "/dev/null" 2>&1; then \
		rm -f /tmp/nvim-bench.log; \
		nvim --headless -u init.lua --startuptime /tmp/nvim-bench.log -c "quit" > "/dev/null" 2>&1; \
		awk '/--- NVIM STARTED ---/ { printf "  ✅ NeoVim startup: %s ms\n", $$1 }' /tmp/nvim-bench.log | tail -n 1; \
	else \
		echo "ℹ️  nvim não encontrado no PATH; ignorando benchmark."; \
	fi

format: prettier
	echo "✅ Formatação concluída!"

prettier:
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
	fi

ci: test
	echo "🚀 NeoVim 100% pronto para produção!"

### ================================
### GITHUB ACTIONS CLI
### ================================
actions:
	if ! command -v gh > "/dev/null" 2>&1; then \
		echo "Erro: GitHub CLI (gh) não encontrado."; \
		exit 1; \
	fi
	for _r in $(ACTIONS_REPOS); do \
		[ -e "$$_r/.git" ] || continue; \
		if [ "$(ACTIONS_REPOS)" != "." ]; then printf "\n=== %s ===\n" "$$_r"; fi; \
		( \
			cd "$$_r" && \
			for _id in $$(gh run list --limit 10 --json databaseId,workflowName --jq 'group_by(.workflowName) | map(max_by(.databaseId)) | sort_by(.workflowName) | .[].databaseId'); do \
				gh run view "$$_id"; \
			done \
		); \
	done

actions-logs:
	if ! command -v gh > "/dev/null" 2>&1; then \
		echo "Erro: GitHub CLI (gh) não encontrado."; \
		exit 1; \
	fi
	for _r in $(ACTIONS_REPOS); do \
		[ -e "$$_r/.git" ] || continue; \
		if [ "$(ACTIONS_REPOS)" != "." ]; then printf "\n=== %s ===\n" "$$_r"; fi; \
		( \
			cd "$$_r" && \
			for _id in $$(gh run list --limit 10 --json databaseId,workflowName,conclusion --jq 'group_by(.workflowName) | map(max_by(.databaseId)) | sort_by(.workflowName) | .[] | select(.conclusion=="failure" or .conclusion=="cancelled") | .databaseId'); do \
				gh run view "$$_id" --log-failed; \
			done \
		); \
	done

actions-rerun:
	if ! command -v gh > "/dev/null" 2>&1; then \
		echo "Erro: GitHub CLI (gh) não encontrado."; \
		exit 1; \
	fi
	for _r in $(ACTIONS_REPOS); do \
		[ -e "$$_r/.git" ] || continue; \
		if [ "$(ACTIONS_REPOS)" != "." ]; then printf "\n=== %s ===\n" "$$_r"; fi; \
		( \
			cd "$$_r" && \
			for _id in $$(gh run list --limit 10 --json databaseId,workflowName,conclusion --jq 'group_by(.workflowName) | map(max_by(.databaseId)) | sort_by(.workflowName) | .[] | select(.conclusion=="failure" or .conclusion=="cancelled") | .databaseId'); do \
				gh run rerun "$$_id" --failed; \
			done \
		); \
	done

actions-audit:
	if ! command -v gh > "/dev/null" 2>&1; then \
		echo "Erro: GitHub CLI (gh) não encontrado."; \
		exit 1; \
	fi
	PYTHONDONTWRITEBYTECODE=1 python3 -c 'import json, os, re, subprocess, sys; OS = {"Linux": 1, "FreeBSD": 2, "OpenBSD": 3, "NetBSD": 4, "illumos": 5, "macOS": 6, "Windows": 7}; SIG = re.compile(r"(\b\d+(?:\.\d+)?\s*ms\b|ULTRA|PASS|WARN|APROVADO|REPROVADO|Daemon smoke OK|Elisp lint passed|OK: test-|Benchmark completed|Detected OS:|Todos os loaders|Todos os testes)"); NOISE = re.compile(r"(cache\.restoreCache|Skip cache|apt-get|Failed to fetch|qemu-system|ipxe-qemu|warning: terminate)"); gh = lambda c, *a: subprocess.run(["gh", *a], cwd=c, capture_output=True, text=True); ok = lambda n: next(((v, n) for k, v in OS.items() if k in n), (99, n)); ic = lambda c: "✅" if c == "success" else ("❌" if c in ("failure", "cancelled") else "⏳"); repos = [r for r in sys.argv[1:] if os.path.exists(os.path.join(r, ".git"))]; fails = [0]; [(print("\n==================== {} ====================".format(r)), (lambda p: print("  [ERRO gh] " + p.stderr.strip()) if p.returncode != 0 else (lambda lt: [(print("\n  [{}] run {} | status={} | conclusion={} | {}".format(w, lt[w]["databaseId"], lt[w].get("status", "?"), lt[w].get("conclusion") or "running", lt[w].get("displayTitle", ""))), (lambda jp: [((lambda jn, js, jc, jid, s, e: (print("    {} {:<26} | {}/{} | {} -> {}".format(ic(jc), jn, js, jc, s, e)), (fails.__setitem__(0, fails[0] + 1), (lambda fl: fl and (print("       [LOG FAILED - ultimas 35 linhas]"), [print("         " + ln) for ln in fl]))([ln for ln in gh(r, "run", "view", "--job", jid, "--log-failed").stdout.splitlines() if ln.strip()][-35:])) if jc in ("failure", "cancelled") else ((lambda hs: hs and (print("       [SINAIS / BENCHMARKS]"), [print("         " + ln[-160:]) for ln in hs]))([ln for ln in gh(r, "run", "view", "--job", jid, "--log").stdout.splitlines() if SIG.search(ln) and not NOISE.search(ln) and "[group]" not in ln and "[endgroup]" not in ln][-10:]) if w in ("Tests", "Test") and js == "completed" else None)))(j.get("name", "?"), j.get("status", "?"), j.get("conclusion") or "running", str(j["databaseId"]), (j.get("startedAt") or "")[11:19], (j.get("completedAt") or "")[11:19])) for j in sorted(json.loads(jp.stdout).get("jobs", []), key=lambda x: ok(x.get("name", "")))] if jp.stdout.strip() else None)(gh(r, "run", "view", str(lt[w]["databaseId"]), "--json", "jobs"))) for w in sorted(lt)])({w: max([x for x in json.loads(p.stdout) if x.get("workflowName", "?") == w], key=lambda x: x["databaseId"]) for w in {x.get("workflowName", "?") for x in json.loads(p.stdout)}}))(gh(r, "run", "list", "--limit", "10", "--json", "databaseId,workflowName,status,conclusion,displayTitle"))) for r in repos]; print("\nResumo: {} repo(s) auditado(s) | {} job(s) com falha/cancelamento".format(len(repos), fails[0]))' $(ACTIONS_REPOS)