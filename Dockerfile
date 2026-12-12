# OpenCode Browser Control - Docker Image
# Stack completo: OpenCode (IA) + code-server (VS Code en navegador) + Preview en vivo
# Basado en Ubuntu 22.04 con Node.js 22

FROM ubuntu:22.04

# Configuración no interactiva para instalación de paquetes
ENV DEBIAN_FRONTEND=noninteractive
ENV HOME=/home/opencode

# Instalar dependencias base
RUN apt-get update && apt-get install -y \
    curl \
    git \
    sudo \
    supervisor \
    python3 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Crear usuario no-root 'opencode' para seguridad
RUN useradd -m -s /bin/bash opencode \
    && echo "opencode ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# Instalar Node.js 22 (LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g npm@latest

# Instalar OpenCode (asistente de IA para desarrollo)
RUN curl -fsSL https://opencode.ai/install.sh | sh

# Instalar code-server (VS Code en el navegador)
RUN curl -fsSL https://code-server.dev/install.sh | sh

# Configurar directorios de trabajo y permisos
RUN mkdir -p /home/opencode/projects \
    && chown -R opencode:opencode /home/opencode

WORKDIR /home/opencode
USER opencode

# Copiar configuraciones de supervisord y entrypoint
COPY --chown=opencode:opencode supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY --chown=opencode:opencode entrypoint.sh /home/opencode/entrypoint.sh

RUN chmod +x /home/opencode/entrypoint.sh

# Puertos expuestos:
# 4096 - OpenCode Server (API IA)
# 8080 - code-server (VS Code en navegador)
# 3000 - Preview (dev server de tu app)
EXPOSE 4096 8080 3000

ENTRYPOINT ["/home/opencode/entrypoint.sh"]