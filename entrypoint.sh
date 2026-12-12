#!/bin/bash
# entrypoint.sh - Script de entrada para OpenCode Browser Control
# 100% configurable via variables de entorno
# Se ejecuta al iniciar el contenedor Docker

set -euo pipefail

# =============================================================================
# VARIABLES DE ENTORNO (con valores por defecto)
# =============================================================================
: "${CONTAINER_USER:=opencode}"
: "${CONTAINER_HOME:=/home/opencode}"
: "${CONTAINER_UID:=1000}"
: "${CONTAINER_GID:=1000}"
: "${OPENCODE_PORT:=4096}"
: "${VSCODE_PORT:=8080}"
: "${PREVIEW_PORT:=3000}"
: "${TZ:=UTC}"
: "${ENABLE_OPENCODE:=true}"
: "${ENABLE_VSCODE:=true}"

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info()  { echo -e "${BLUE}[INFO]${NC}  $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}   $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

# =============================================================================
# CONFIGURACIÓN INICIAL
# =============================================================================

# Configurar zona horaria
if [ -f "/usr/share/zoneinfo/${TZ}" ]; then
    ln -sf "/usr/share/zoneinfo/${TZ}" /etc/localtime
    echo "${TZ}" > /etc/timezone
    log_ok "Zona horaria configurada: ${TZ}"
else
    log_warn "Zona horaria '${TZ}' no válida, usando UTC"
fi

# Exportar HOME explícitamente
export HOME="${CONTAINER_HOME}"

# Crear directorios necesarios si no existen
mkdir -p "${CONTAINER_HOME}/projects"
mkdir -p "${CONTAINER_HOME}/.config"
mkdir -p "${CONTAINER_HOME}/.local/share"
mkdir -p "${CONTAINER_HOME}/.cache"
mkdir -p /var/log/supervisor

# Asegurar permisos correctos en el home (importante si el volumen viene de otro host)
if [ "$(id -u)" = "0" ]; then
    # Si corremos como root (poco probable con user en docker-compose), fixear permisos
    chown -R "${CONTAINER_UID}:${CONTAINER_GID}" "${CONTAINER_HOME}" /var/log/supervisor 2>/dev/null || true
fi

# =============================================================================
# CONFIGURAR CREDENCIALES DESDE VARIABLES DE ENTORNO
# =============================================================================

# --- VS Code (code-server) ---
if [ -n "${VSCODE_PASSWORD:-}" ]; then
    # Configurar password en config.yaml de code-server
    mkdir -p "${CONTAINER_HOME}/.config/code-server"
    cat > "${CONTAINER_HOME}/.config/code-server/config.yaml" <<EOF
bind-addr: 0.0.0.0:${VSCODE_PORT}
auth: password
password: ${VSCODE_PASSWORD}
cert: false
EOF
    # También en .bashrc para sudo
    echo "export PASSWORD=${VSCODE_PASSWORD}" >> "${CONTAINER_HOME}/.bashrc"
    log_ok "Password de VS Code configurado (puerto ${VSCODE_PORT})"
else
    log_warn "VSCODE_PASSWORD no definido. code-server iniciará SIN autenticación (inseguro)"
fi

# --- OpenCode Server ---
if [ -n "${OPENCODE_SERVER_USERNAME:-}" ] && [ -n "${OPENCODE_SERVER_PASSWORD:-}" ]; then
    mkdir -p "${CONTAINER_HOME}/.config/opencode"
    cat > "${CONTAINER_HOME}/.config/opencode/config.json" <<EOF
{
  "server": {
    "username": "${OPENCODE_SERVER_USERNAME}",
    "password": "${OPENCODE_SERVER_PASSWORD}"
  }
}
EOF
    log_ok "Credenciales de OpenCode Server configuradas (puerto ${OPENCODE_PORT})"
else
    log_warn "OPENCODE_SERVER_USERNAME/PASSWORD no definidos. OpenCode Server puede no requerir auth"
fi

# =============================================================================
# VERIFICACIONES PREVIAS
# =============================================================================

log_info "=========================================="
log_info "  OpenCode Browser Control - Iniciando"
log_info "=========================================="
log_info "Usuario: ${CONTAINER_USER} (UID:${CONTAINER_UID} GID:${CONTAINER_GID})"
log_info "Home: ${CONTAINER_HOME}"
log_info "Proyectos: ${CONTAINER_HOME}/projects"
log_info "Puertos:"
log_info "  - ${OPENCODE_PORT}: OpenCode Server (IA)"
log_info "  - ${VSCODE_PORT}: code-server (VS Code Web)"
log_info "  - ${PREVIEW_PORT}: Preview (tu app en desarrollo)"
log_info "Servicios habilitados:"
log_info "  - OpenCode: ${ENABLE_OPENCODE}"
log_info "  - VS Code:  ${ENABLE_VSCODE}"
log_info "=========================================="

# Verificar que los binarios existan
for cmd in opencode code-server supervisord; do
    if ! command -v "${cmd}" &> /dev/null; then
        log_error "'${cmd}' no encontrado en PATH"
        exit 1
    fi
done
log_ok "Binarios verificados: opencode, code-server, supervisord"

# Verificar configuración de supervisord
if ! supervisord -c /etc/supervisor/conf.d/supervisord.conf -t 2>/dev/null; then
    log_error "Configuración de supervisord inválida"
    supervisord -c /etc/supervisor/conf.d/supervisord.conf -t
    exit 1
fi
log_ok "Configuración de supervisord válida"

# =============================================================================
# INICIAR SUPERVISORD (gestiona OpenCode + code-server)
# =============================================================================

log_info "🚀 Iniciando supervisord..."
exec supervisord -c /etc/supervisor/conf.d/supervisord.conf