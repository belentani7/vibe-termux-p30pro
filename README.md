# 📱 Vibe-Termux P30 Pro — Entorno completo de Vibe Coding

Entorno de desarrollo asistido por IA para **Huawei P30 Pro (Android 10)** usando Termux + Ubuntu (proot). Incluye OpenCode, Kilo Code, Gemini CLI, Aider y Claude Code, configurados con **gateways de modelos gratuitos** (OpenRouter, Groq, Google, OpenCode Zen, Ollama local).

## ⚡ Instalación (un solo comando)

1. Descarga **Termux desde F-Droid** (NO Play Store).
2. Pega en Termux:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/belentani7/vibe-termux-p30pro/main/install-termux.sh | bash
   ```
3. Cierra y reabre Termux → entrarás directo a Ubuntu.
4. Añade tus claves en `~/.aider.env` y exporta `OPENROUTER_API_KEY`.
5. Ejecuta `vibe` para lanzar el menú de agentes.

## 🔑 Gateways gratuitos soportados

| Gateway | Modelos destacados | Límite free | Cómo obtener clave |
|---------|-------------------|-------------|-------------------|
| **OpenRouter** | qwen3-coder, deepseek-v3, gemini-2.0-flash, llama-3.1-8b, phi-3-mini | 50 req/día (20/min) | [openrouter.ai/keys](https://openrouter.ai/keys) |
| **Groq** | Llama 3.3 70B, Mixtral, Gemma2 | 1.000 req/día | [console.groq.com/keys](https://console.groq.com/keys) |
| **Google Gemini** | Gemini 1.5 Flash / 2.0 | Free tier generoso | `gemini` → OAuth |
| **OpenCode Zen** | 9 modelos (Big Pickle, MiMo, Nemotron, etc.) | Sin coste | `/connect` en OpenCode |
| **Ollama (local)** | qwen2.5-coder:1.5b, deepseek-coder:1.3b, etc. | Ilimitado (local) | `pkg install ollama` |

## 🛠️ Herramientas incluidas

| Comando | Agente | Gateway por defecto |
|---------|--------|---------------------|
| `opencode` | OpenCode | OpenRouter (qwen3-coder:free) |
| `kilo` | Kilo Code | OpenRouter (qwen3-coder:free) |
| `gemini` | Gemini CLI | Google (free tier) |
| `aider` | Aider | Groq (Llama 3.3 70B) / OpenRouter |
| `claude` | Claude Code | Anthropic (requiere API key) |

## 🚀 Nuevo: Lanzador `vibe` mejorado

Menú interactivo con 9 opciones:

1. **OpenCode** — OpenRouter free (5 modelos)
2. **Kilo Code** — OpenRouter free
3. **Gemini CLI** — Google free tier (OAuth)
4. **Aider** — Groq free / OpenRouter
5. **Claude Code** — Anthropic
6. **tmux** — Sesión persistente con scroll táctil
7. **Status** — Ver claves, versiones, proyectos, RAM, disco
8. **Proyectos** — Crear/abrir/clonar repos (GitHub, gists)
9. **Herramientas** — Health check, sync, update, logs, editar claves

## 📁 Gestor de proyectos integrado

- **Lista proyectos** con estado git (modificado/limpio)
- **Nuevo proyecto**: carpeta + git init + README
- **Clonar GitHub**: `git clone` directo desde URL
- **Clonar gists**: `git clone gist.github.com/...`
- **Abrir con agente** directamente tras crear/clonar

## 🔧 Herramientas de mantenimiento

| Comando | Función |
|---------|---------|
| `health-check.sh` | Verifica todo el entorno (paquetes, CLIs, claves, conectividad) |
| `health-check.sh --fix` | Intenta arreglar problemas automáticamente |
| `sync-projects.sh push` | Backup automático a GitHub (commits + push) |
| `sync-projects.sh pull` | Trae cambios remotos |
| `sync-projects.sh setup-cron` | Auto-sync cada 30 min via cron |
| `sync-projects.sh remove-cron` | Quita auto-sync |
| `vibe > 9 > 7` | Actualiza todos los agentes (npm + pip) |

## 📱 Optimizaciones Huawei P30 Pro

- Teclado móvil: ESC, `|`, `/`, HOME, UP, END, PGUP, DEL / TAB, CTRL, ALT, LEFT, DOWN, RIGHT, PGDN, BKSP
- tmux: scroll táctil, historial 10k, status bar bonita, vi-mode
- Auto-arranque Ubuntu + `termux-wake-lock` (evita que Android mate procesos)
- Script anti-error "container already exists"
- Shortcut Termux:Widget para lanzar `vibe` directo

## 🔋 Rendimiento

- **Cloud models** (OpenRouter/Groq/Gemini): fluidos en P30 Pro
- **Local models** (Ollama): RAM ~8GB → usa modelos pequeños:
  - `qwen2.5-coder:1.5b` (1.5 GB)
  - `deepseek-coder:1.3b` (1.3 GB)
  - `phi3:mini` (2.3 GB)
- `termux-wake-lock` en auto-arranque

## 📦 Estructura del repositorio

```
vibe-termux-p30pro/
├── README.md
├── LICENSE
├── .gitignore
├── install-termux.sh          # Ejecutar EN TERMUX
├── setup-ubuntu.sh            # Ejecutar DENTRO de Ubuntu
├── sync-projects.sh           # Backup/sync a GitHub
├── health-check.sh            # Health check + auto-fix
├── vibe                       # Lanzador interactivo (v9)
├── configs/
│   ├── opencode.json          # OpenCode → OpenRouter free (5 modelos)
│   ├── opencode-zen.json      # OpenCode → OpenCode Zen (9 modelos)
│   ├── opencode-ollama.json   # OpenCode → Ollama local
│   ├── kilo.json              # Kilo Code → OpenRouter free
│   └── aider.env.example      # Template claves (Groq, OpenRouter, Zen)
├── .termux/termux.properties  # Teclado móvil optimizado
└── .github/workflows/validate.yml  # CI: ShellCheck, syntax, JSON
```

## 📝 Publicar en GitHub

```bash
cd ~/proyectos/vibe-termux-p30pro
git init && git add . && git commit -m "🎯 Vibe-Termux P30 Pro — entorno completo v2"
git branch -M main
git remote add origin https://github.com/belentani7/vibe-termux-p30pro.git
git push -u origin main
```

Reemplaza `belentani7` en `install-termux.sh` y `README.md`.

## 🧪 CI/CD

GitHub Actions valida en cada push:
- ShellCheck en todos los scripts `.sh`
- Bash syntax check (`bash -n`)
- JSON config validation (`jq empty`)
- termux.properties format check

## 🐛 Troubleshooting rápido

```bash
# Health check completo
health-check.sh

# Auto-fix
health-check.sh --fix

# Ver estado
vibe → 7 (Status)

# Sync manual
sync-projects.sh push

# Logs
less ~/.vibe-sync.log
```

---

**¿Problemas?** Ejecuta `health-check.sh --fix` o abre un issue en GitHub.


## 🌌 Módulo Integrado BELENTANI MAX+ (Tutor IA, Voz Humana y Terminal Win)
- **Tutor IA Adaptativo**: Asistencia pedagógica y técnica integrada.
- **Voz Humana de Artista**: Síntesis de voz con perfil Belentani (andrógino sutil, close-mic, -14 LUFS).
- **Terminal Windows 11 Simulada**: Interfaz de comandos interactiva integrada.
