#!/bin/bash
# Vibe-Termux P30 Pro — Backup/sync automático a GitHub
# Uso: sync-projects.sh [push|pull|status]
# Configura en crontab para auto-sync cada X minutos

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECTS_DIR="${HOME}/proyectos"
LOG_FILE="${HOME}/.vibe-sync.log"

log() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "${LOG_FILE}"; }
err() { printf '[%s] ERROR: %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "${LOG_FILE}" >&2; }

# Verificar que estamos en un repo git
if [ ! -d "${REPO_DIR}/.git" ]; then
    err "No es un repositorio git: ${REPO_DIR}"
    exit 1
fi

cd "${REPO_DIR}"

case "${1:-push}" in
    push)
        log "🔄 Iniciando backup push..."
        
        # Verificar cambios
        if git diff --quiet && git diff --cached --quiet; then
            log "✅ Sin cambios locales para commitear"
        else
            log "📝 Cambios detectados, commiteando..."
            git add -A
            git commit -m "🤖 Auto-sync: $(date '+%Y-%m-%d %H:%M')" || true
        fi
        
        # Push
        if git push origin main 2>/dev/null; then
            log "✅ Push completado"
        else
            err "❌ Push falló (¿credenciales? ¿conexión?)"
            exit 1
        fi
        ;;
    
    pull)
        log "🔄 Iniciando pull..."
        if git pull --rebase origin main 2>/dev/null; then
            log "✅ Pull completado"
        else
            err "❌ Pull falló (¿conflictos?)"
            exit 1
        fi
        ;;
    
    status)
        log "📊 Estado del repositorio:"
        git status --short
        echo ""
        git log --oneline -5
        ;;
    
    setup-cron)
        log "⏰ Configurando auto-sync cada 30 min..."
        (crontab -l 2>/dev/null | grep -v 'sync-projects.sh'; echo "*/30 * * * * ${REPO_DIR}/sync-projects.sh push") | crontab -
        log "✅ Crontab configurado. Ver con: crontab -l"
        ;;
    
    remove-cron)
        crontab -l 2>/dev/null | grep -v 'sync-projects.sh' | crontab -
        log "✅ Auto-sync removido de crontab"
        ;;
    
    *)
        echo "Uso: $0 {push|pull|status|setup-cron|remove-cron}"
        exit 1
        ;;
esac
