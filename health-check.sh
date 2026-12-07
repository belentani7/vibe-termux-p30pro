#!/bin/bash
# Vibe-Termux P30 Pro — Health check completo del entorno
# Ejecuta: health-check.sh [--fix]

set -euo pipefail

FIX_MODE=false
[[ "${1:-}" == "--fix" ]] && FIX_MODE=true

log() { printf '\033[1;32m[✓]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[✗]\033[0m %s\n' "$*"; }
info() { printf '\033[1;34m[i]\033[0m %s\n' "$*"; }

PASS=0
WARN=0
FAIL=0

check() {
    local name="$1"
    local cmd="$2"
    local fix_cmd="${3:-}"
    
    if eval "${cmd}" &>/dev/null; then
        log "${name}"
        ((PASS++))
        return 0
    else
        if [[ -n "${fix_cmd}" && "${FIX_MODE}" == "true" ]]; then
            warn "${name} — intentando arreglar..."
            if eval "${fix_cmd}"; then
                log "${name} (arreglado)"
                ((PASS++))
                return 0
            fi
        fi
        err "${name}"
        ((FAIL++))
        return 1
    fi
}

info "🏥 Health Check — Vibe-Termux P30 Pro"
echo "=================================================="

# Sistema base
check "Termux instalado" "command -v termux-info"
check "Ubuntu (proot-distro)" "proot-distro list | grep -q ubuntu"
check "Almacenamiento configurado" "[ -d /sdcard ] || [ -d /storage/emulated/0 ]"

# Paquetes Termux
for pkg in proot-distro git curl wget nano termux-api; do
    check "pkg: ${pkg}" "pkg list-installed | grep -q \"^${pkg}/\"" "pkg install -y ${pkg}"
done

# Teclado
check "termux.properties existe" "[ -f ~/.termux/termux.properties ]"
check "extra-keys configurado" "grep -q 'extra-keys' ~/.termux/termux.properties"
