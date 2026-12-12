# OpenCode Browser Control - Docker Image
# Stack completo: OpenCode (IA) + code-server (VS Code en navegador) + Preview en vivo
# 100% configurable via variables de entorno y build args
# Basado en Ubuntu 22.04 con Node.js 22 (LTS)

# =============================================================================
# BUILD ARGS (se pasan en docker-compose.yml o `docker build --build-arg`)
# =============================================================================
ARG CONTAINER_UID=1000
ARG CONTAINER_GID=1000
ARG CONTAINER_USER=opencode
ARG CONTAINER_HOME=/home/opencode
ARG NODE_VERSION=22
ARG UBUNTU_VERSION=22.04

# =============================================================================
# STAGE 1: Base image con dependencias del sistema
# =============================================================================
FROM ubuntu:${UBUNTU_VERSION} AS base

# Evitar prompts interactivos durante instalación
ENV DEBIAN_FRONTEND=noninteractive

# Build args para usuario
ARG CONTAINER_UID
ARG CONTAINER_GID
ARG CONTAINER_USER
ARG CONTAINER_HOME
ARG NODE_VERSION

# Variables de entorno derivadas (usadas en entrypoint.sh y supervisord.conf)
ENV CONTAINER_UID=${CONTAINER_UID} \
    CONTAINER_GID=${CONTAINER_GID} \
    CONTAINER_USER=${CONTAINER_USER} \
    CONTAINER_HOME=${CONTAINER_HOME} \
    HOME=${CONTAINER_HOME}

# Instalar dependencias base
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    sudo \
    supervisor \
    python3 \
    ca-certificates \
    gnupg \
    lsb-release \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# Crear grupo y usuario no-root con UID/GID específicos
# Esto evita problemas de permisos en bind mounts (volúmenes)
RUN groupadd --gid ${CONTAINER_GID} ${CONTAINER_USER} \
    && useradd --uid ${CONTAINER_UID} --gid ${CONTAINER_GID} --shell /bin/bash --create-home --home-dir ${CONTAINER_HOME} ${CONTAINER_USER} \
    && echo "${CONTAINER_USER} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Instalar Node.js (versión configurable)
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g npm@latest \
    && rm -rf /var/lib/apt/lists/* \
    && apt-get clean

# =============================================================================
# STAGE 2: Instalar herramientas de desarrollo (OpenCode, code-server)
# =============================================================================
FROM base AS tools

ARG CONTAINER_USER
ARG CONTAINER_HOME

USER ${CONTAINER_USER}
WORKDIR ${CONTAINER_HOME}

# Instalar OpenCode (asistente IA para desarrollo)
# Se instala en /usr/local/bin/opencode (global)
RUN curl -fsSL https://opencode.ai/install.sh | sh

# Instalar code-server (VS Code en el navegador)
# Se instala en /usr/bin/code-server (global)
RUN curl -fsSL https://code-server.dev/install.sh | sh

# =============================================================================
# STAGE 3: Imagen final
# =============================================================================
FROM tools AS final

ARG CONTAINER_USER
ARG CONTAINER_HOME
ARG OPENCODE_PORT=4096
ARG VSCODE_PORT=8080
ARG PREVIEW_PORT=3000

# Puertos expuestos (configurables via build args)
EXPOSE ${OPENCODE_PORT} ${VSCODE_PORT} ${PREVIEW_PORT}

# Directorio de trabajo
WORKDIR ${CONTAINER_HOME}
USER ${CONTAINER_USER}

# Crear directorios necesarios
RUN mkdir -p ${CONTAINER_HOME}/projects \
    ${CONTAINER_HOME}/.config \
    ${CONTAINER_HOME}/.local/share \
    ${CONTAINER_HOME}/.cache \
    && mkdir -p /var/log/supervisor

# Copiar configuraciones (usando COPY --chown para permisos correctos)
COPY --chown=${CONTAINER_UID}:${CONTAINER_GID} supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY --chown=${CONTAINER_UID}:${CONTAINER_GID} entrypoint.sh ${CONTAINER_HOME}/entrypoint.sh

RUN chmod +x ${CONTAINER_HOME}/entrypoint.sh

# Healthcheck endpoint (OpenCode server expone /health por defecto)
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:${OPENCODE_PORT}/health || exit 1

# Punto de entrada
ENTRYPOINT ["${CONTAINER_HOME}/entrypoint.sh"]