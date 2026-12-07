#!/bin/bash
# Vibe-Termux P30 Pro — Setup interno de Ubuntu (agentes IA + gateways free)
# Se ejecuta DENTRO de Ubuntu via: curl -fsSL <url> | bash
set -euo pipefail

log() { printf '\033[1;32m[✓]\033[0m %s\n' "$*"; }
err() { printf '\033[1;31m[✗]\033[0m %s\n' "$*" >&2; }
info() { printf '\033[1;34m[i]\033[0m %s\n' "$*"; }

info "⚙️ Configurando Ubuntu para Vibe Coding en P30 Pro..."

export DEBIAN_FRONTEND=noninteractive
apt update -y && apt upgrade -y
apt install -y curl git gh build-essential ca-certificates python3 python3-pip python3-venv tmux nano ripgrep jq unzip fzf

# Node.js 22 LTS
log "Instalando Node.js 22 LTS..."
curl -fsSL https://deb.nodesource.com/setup_22.x | bash -
apt install -y nodejs
log "Node: $(node --version) | npm: $(npm --version) | Python: $(python3 --version)"

# AGENTES CLI
log "Instalando OpenCode..."
npm install -g opencode-ai
log "Instalando Kilo Code..."
npm install -g @kilocode/cli
log "Instalando Gemini CLI..."
npm install -g @google/gemini-cli
log "Instalando Aider..."
pip3 install --break-system-packages aider-chat
log "Instalando Claude Code..."
npm install -g @anthropic-ai/claude-code

# CONFIGURACIONES GATEWAYS GRATUITOS
log "Configurando gateways de modelos gratuitos..."
mkdir -p ~/.config/opencode ~/.config/kilo

# OpenCode: OpenRouter free models
cat > ~/.config/opencode/opencode.json << 'EOF'
{
  "provider": {
    "openrouter": {
      "npm": "@openrouter/ai-sdk-provider",
      "options": {
        "apiKey": "{env:OPENROUTER_API_KEY}"
      },
      "models": {
        "qwen/qwen3-coder:free": {},
        "deepseek/deepseek-chat-v3-0324:free": {},
        "google/gemini-2.0-flash-exp:free": {},
        "meta-llama/llama-3.1-8b-instruct:free": {},
        "microsoft/phi-3-mini-128k-instruct:free": {}
      }
    }
  },
  "theme": "dark",
  "autoCompact": true
}
EOF

# OpenCode: OpenCode Zen (9 modelos free)
cat > ~/.config/opencode/opencode-zen.json << 'EOF'
{
  "provider": {
    "opencode": {
      "npm": "@opencode-ai/zen-provider",
      "options": {
        "apiKey": "{env:OPENCODE_ZEN_KEY}"
      },
      "models": {
        "zen:big-pickle": {},
        "zen:mimo": {},
        "zen:nemotron": {},
        "zen:qwen2.5-coder-32b": {},
        "zen:deepseek-coder-v2": {},
        "zen:llama-3.1-405b": {},
        "zen:mistral-large-2": {},
        "zen:command-r-plus": {},
        "zen:yi-large": {}
      }
    }
  },
  "theme": "dark",
  "autoCompact": true
}
EOF

# OpenCode: Ollama local (para modelos pequeños en P30 Pro)
cat > ~/.config/opencode/opencode-ollama.json << 'EOF'
{
  "provider": {
    "ollama": {
      "npm": "@opencode-ai/ollama-provider",
      "options": {
        "baseURL": "http://localhost:11434/v1"
      },
      "models": {
        "qwen2.5-coder:1.5b": {},
        "qwen2.5-coder:7b": {},
        "deepseek-coder:1.3b": {},
        "deepseek-coder:6.7b": {},
        "codellama:7b": {},
        "starcoder2:3b": {},
        "phi3:mini": {},
        "gemma2:2b": {}
      }
    }
  },
  "theme": "dark",
  "autoCompact": true
}
EOF

# Kilo Code: OpenRouter free
cat > ~/.config/kilo/kilo.json << 'EOF'
{
  "model": "openrouter/qwen/qwen3-coder:free",
  "provider": {
    "openrouter": {
      "apiKey": "{env:OPENROUTER_API_KEY}"
    }
  },
  "temperature": 0.3,
  "maxTokens": 8192
}
EOF

# Aider: Groq / OpenRouter
cat > ~/.aider.env.example << 'EOF'
# Copia este archivo a ~/.aider.env y rellena tus claves
# Groq: console.groq.com/keys (1000 req/día free)
GROQ_API_KEY=tu_clave_groq_aqui

# OpenRouter: openrouter.ai/keys (50 req/día free, 22+ modelos)
OPENROUTER_API_KEY=tu_clave_openrouter_aqui

# Opcional: Anthropic (para Claude Code)
# ANTHROPIC_API_KEY=tu_clave_anthropic_aqui

# Opcional: OpenCode Zen
# OPENCODE_ZEN_KEY=tu_clave_zen_aqui
EOF

if [ ! -f ~/.aider.env ]; then
    cp ~/.aider.env.example ~/.aider.env
    log "Creado ~/.aider.env desde ejemplo — EDÍTALO con tus claves"
fi

# tmux mobile-friendly
cat > ~/.tmux.conf << 'EOF'
set -g mouse on
set -g history-limit 10000
set -g status-bg colour235
set -g status-fg colour136
set -g status-left '#[fg=green]VibeP30 #[fg=white]'
set -g status-right '#[fg=yellow]#S #[fg=white]%H:%M %d-%b'
set -g pane-border-style fg=colour238
set -g pane-active-border-style fg=colour136
set -g mode-keys vi
bind -n WheelUpPane if-shell -F -t = "#{mouse_any_flag}" "send-keys -M" "if -Ft= '#{pane_in_mode}' 'send-keys -M' 'select-pane -t=; copy-mode -e; send-keys -M'"
bind -n WheelDownPane select-pane -t= \; send-keys -M
EOF

# Scripts download
REPO_RAW="https://raw.githubusercontent.com/TU_USUARIO/vibe-termux-p30pro/main"
for s in vibe sync-projects.sh health-check.sh; do
  curl -fsSL "${REPO_RAW}/${s}" -o "/usr/local/bin/${s}" 2>/dev/null && chmod +x "/usr/local/bin/${s}" && log "${s} instalado"
  done

# Bienvenida
grep -q "vibe" ~/.bashrc 2>/dev/null || cat >> ~/.bashrc << 'EOF'

# >>> Vibe-Termux P30 Pro >>>
export PATH="$PATH:/usr/local/bin"
cd ~/proyectos
echo "💡 Escribe 'vibe' para lanzar el menú de agentes IA."
echo "📁 Directorio de proyectos: ~/proyectos"
# <<< Vibe-Termux P30 Pro <<<
EOF

# Verificación
log "Verificando instalaciones..."
for c in opencode kilo gemini aider claude node npm python3 tmux; do
  command -v $c &>/dev/null && log "$c: OK" || err "$c: NO ENCONTRADO"
done

log "✅ Configuración completada."
info ""
info "🔑 CONFIGURA TUS CLAVES:"
info "1. nano ~/.aider.env"
info "2. echo 'export OPENROUTER_API_KEY=sk-or-v1-...' >> ~/.bashrc; source ~/.bashrc"
info "3. gemini (OAuth en Chrome)"
info "4. export OPENCODE_ZEN_KEY=... (opcional)"
info ""
info "🚀 Ejecuta: vibe"

cat << 'TROUBLE'

=== TROUBLESHOOTING ===
• opencode/kilo: API key missing → export OPENROUTER_API_KEY
• aider: no models → GROQ_API_KEY u OPENROUTER_API_KEY
• gemini: auth failed → gemini (OAuth)
• tmux: lost → tmux new -A -s vibe
• Android mata → termux-wake-lock en auto-arranque
• Teclado → Termux Settings → Keyboard → Extra keys
• Ollama → pkg install ollama; ollama serve; ollama pull qwen2.5-coder:1.5b
TROUBLE
