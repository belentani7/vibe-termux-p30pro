#!/data/data/com.termux/files/usr/bin/bash
# Vibe-Termux P30 Pro — Instalador base para Termux (Android 10+)
# Ejecutar en Termux: curl -fsSL <raw_url> | bash
set -euo pipefail

REPO_OWNER="belentani7"  # ⚠️ CAMBIA ESTO A TU USUARIO DE GITHUB
REPO_NAME="vibe-termux-p30pro"
RAW_BASE="https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/main"

log() { printf '\033[1;32m[✓]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[✗]\033[0m %s\n' "$*" >&2; }
info() { printf '\033[1;34m[i]\033[0m %s\n' "$*"; }

info "🚀 Instalando Vibe-Termux P30 Pro en Termux (Android 10+)"

# 1. Permisos de almacenamiento y actualización base
log "Configurando almacenamiento y actualizando paquetes..."
termux-setup-storage || true
pkg update -y && pkg upgrade -y -o Dpkg::Options::="--force-confnew"
pkg install -y proot-distro git curl wget nano termux-api

# 2. Teclado móvil optimizado para CLIs (2 filas, teclas esenciales)
log "Configurando teclado móvil optimizado..."
mkdir -p ~/.termux
cat > ~/.termux/termux.properties << 'EOF'
extra-keys = [ \
 ['ESC','|','/','HOME','UP','END','PGUP','DEL'], \
 ['TAB','CTRL','ALT','LEFT','DOWN','RIGHT','PGDN','BKSP'] \
]
EOF
termux-reload-settings || true

# 3. Instalar Ubuntu solo si no existe (evita error 'container already exists')
UBUNTU_ROOTFS="$PREFIX/var/lib/proot-distro/installed-rootfs/ubuntu"
if [ ! -d "$UBUNTU_ROOTFS" ]; then
    log "Descargando Ubuntu (puede tardar varios minutos)..."
    proot-distro install ubuntu
else
    log "Ubuntu ya instalado. Saltando descarga."
fi

# 4. Descargar y ejecutar setup-ubuntu.sh dentro de Ubuntu
log "Configurando entorno Ubuntu con agentes IA..."
proot-distro login ubuntu -- bash -c "curl -fsSL ${RAW_BASE}/setup-ubuntu.sh | bash"

# 5. Auto-arranque en Ubuntu al abrir Termux + wake-lock
if ! grep -q "proot-distro login ubuntu" ~/.bashrc 2>/dev/null; then
    cat >> ~/.bashrc << 'EOF'

# >>> Vibe-Termux P30 Pro auto-start >>>
# Evita que Android mate procesos en segundo plano
termux-wake-lock 2>/dev/null || true
# Entra directo a Ubuntu con shared-tmp para sockets
proot-distro login ubuntu --shared-tmp
# <<< Vibe-Termux P30 Pro auto-start <<<
EOF
    log "Auto-arranque configurado en ~/.bashrc"
fi

# 6. Crear acceso directo opcional en Termux:Widget (si se usa)
mkdir -p ~/.shortcuts
cat > ~/.shortcuts/vibe << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
proot-distro login ubuntu --shared-tmp -c "vibe"
EOF
chmod +x ~/.shortcuts/vibe

log "✅ ¡Instalación completada!"
info ""
info "📋 PRÓXIMOS PASOS:"
info "1. Cierra Termux COMPLETAMENTE (swipe away de recent apps)"
info "2. Vuelve a abrir Termux → entrarás directo a Ubuntu"
info "3. Ejecuta: vibe"
info "4. Añade tus API keys en ~/.aider.env y exporta OPENROUTER_API_KEY"
info ""
info "🔗 Repositorio: https://github.com/${REPO_OWNER}/${REPO_NAME}"
