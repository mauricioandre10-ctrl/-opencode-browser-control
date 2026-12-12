#!/bin/bash
# entrypoint.sh - Script de entrada para el contenedor OpenCode Browser Control
# Se ejecuta al iniciar el contenedor Docker

set -e

# Configurar HOME explícitamente para el usuario opencode
export HOME=/home/opencode

# Crear directorios necesarios si no existen
mkdir -p /home/opencode/projects
mkdir -p /home/opencode/.config
mkdir -p /home/opencode/.local/share
mkdir -p /var/log

# Configurar password de VS Code (code-server) si se proporciona via variable de entorno
if [ -n "$VSCODE_PASSWORD" ]; then
    echo "export PASSWORD=$VSCODE_PASSWORD" >> /home/opencode/.bashrc
    # También configurar para code-server directamente
    mkdir -p /home/opencode/.config/code-server
    cat > /home/opencode/.config/code-server/config.yaml <<EOF
bind-addr: 0.0.0.0:8080
auth: password
password: $VSCODE_PASSWORD
cert: false
EOF
    echo "✓ Password de VS Code configurado"
else
    echo "⚠ ADVERTENCIA: VSCODE_PASSWORD no está definido. code-server usará password por defecto o sin auth."
fi

# Configurar credenciales de OpenCode Server si se proporcionan
if [ -n "$OPENCODE_SERVER_USERNAME" ] && [ -n "$OPENCODE_SERVER_PASSWORD" ]; then
    mkdir -p /home/opencode/.config/opencode
    cat > /home/opencode/.config/opencode/config.json <<EOF
{
  "server": {
    "username": "$OPENCODE_SERVER_USERNAME",
    "password": "$OPENCODE_SERVER_PASSWORD"
  }
}
EOF
    echo "✓ Credenciales de OpenCode Server configuradas"
else
    echo "⚠ ADVERTENCIA: OPENCODE_SERVER_USERNAME/PASSWORD no definidos. OpenCode Server puede no requerir auth."
fi

# Mostrar información de inicio
echo "=========================================="
echo "  OpenCode Browser Control - Iniciando"
echo "=========================================="
echo "Usuario: opencode"
echo "Home: $HOME"
echo "Proyectos: $HOME/projects"
echo "Puertos:"
echo "  - 4096: OpenCode Server (IA)"
echo "  - 8080: code-server (VS Code Web)"
echo "  - 3000: Preview (tu app en desarrollo)"
echo "=========================================="

# Verificar que los binarios existan
if ! command -v opencode &> /dev/null; then
    echo "❌ ERROR: 'opencode' no encontrado en PATH"
    exit 1
fi

if ! command -v code-server &> /dev/null; then
    echo "❌ ERROR: 'code-server' no encontrado en PATH"
    exit 1
fi

echo "✓ Binarios verificados: opencode, code-server"

# Iniciar supervisord (gestiona ambos procesos)
echo "🚀 Iniciando supervisord..."
exec /usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf