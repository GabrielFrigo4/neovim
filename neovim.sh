#!/usr/bin/env sh
# ----------------------------------------------------------------
# Interface: NeoVim Modal Editor Component
# ----------------------------------------------------------------
set -eu

_NVIM_ROOT="$(cd "$(dirname "$0")" && pwd)"

_self_heal_perms() {
	if [ -e "${_NVIM_ROOT}/.git" ] && command -v git > "/dev/null" 2>&1; then
		git -C "${_NVIM_ROOT}" config core.hooksPath .githooks 2> "/dev/null" || true
	fi
	if [ -d "${_NVIM_ROOT}/.githooks" ]; then
		chmod 0755 "${_NVIM_ROOT}/.githooks/"* 2> "/dev/null" || true
	fi
	[ -f "${_NVIM_ROOT}/neovim.sh" ] && chmod 0755 "${_NVIM_ROOT}/neovim.sh" 2> "/dev/null" || true
}
_self_heal_perms

_nvim_help() {
	cat <<- EOF
		NeoVim — Interface Unificada de Componente

		Uso:
		  neovim.sh [comando]

		Comandos:
		  update    Atualiza o repositório do NeoVim via git
		  test      Valida inicialização limpa do NeoVim em modo headless
		  doctor    Verifica presença do binário nvim e ambiente
		  help      Exibe esta mensagem de ajuda
	EOF
}

_nvim_test() {
	echo "🧪 [NeoVim] Validando inicialização headless..."
	if command -v nvim > "/dev/null" 2>&1; then
		nvim --headless -u "${_NVIM_ROOT}/init.lua" -c "quit" > "/dev/null" 2>&1 && echo "  ✅ NeoVim: headless OK"
	else
		echo "ℹ️  nvim não encontrado no PATH; ignorando teste headless."
	fi
}

_nvim_doctor() {
	echo "🔍 [NeoVim] Diagnóstico do componente..."
	if command -v nvim > "/dev/null" 2>&1; then
		echo "  ✅ nvim detectado: $(command -v nvim)"
		nvim --version | head -n 1 | sed 's/^/     /'
	else
		echo "  ❌ nvim não encontrado no PATH."
	fi
}


_nvim_update() {
	echo "🔄 [NeoVim] Atualizando repositório NeoVim..."
	git -C "${_NVIM_ROOT}" pull --ff-only 2> "/dev/null" || git -C "${_NVIM_ROOT}" pull || true
}

_cmd="${1:-help}"
case "${_cmd}" in
	update)        _nvim_update ;;
	test|headless) _nvim_test ;;
	doctor)        _nvim_doctor ;;
	help|-h|--help) _nvim_help ;;
	*)
		echo "❌ Comando desconhecido: ${_cmd}" >&2
		_nvim_help >&2
		exit 1
		;;
esac
