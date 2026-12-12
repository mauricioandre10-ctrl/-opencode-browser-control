# Makefile - Comandos de conveniencia para OpenCode Browser Control
# TODA la configuración viene de .env (copia .env.example primero)
# Uso: make <comando>
# Ver todos: make help

.PHONY: help build up down logs clean restart env-example shell status health check-env generate-passwords version

# =============================================================================
# CONFIGURACIÓN
# =============================================================================
COMPOSE_FILE := docker-compose.yml
ENV_FILE := .env
PROJECT_NAME ?= opencode-browser-control

# Colores para output
GREEN  := \033[0;32m
YELLOW := \033[1;33m
RED    := \033[0;31m
BLUE   := \033[0;34m
NC     := \033[0m # No Color

# =============================================================================
# AYUDA
# =============================================================================
help: ## Muestra esta ayuda
	@echo "$(BLUE)OpenCode Browser Control - Comandos disponibles:$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(BLUE)Variables de entorno clave (definidas en .env):$(NC)"
	@echo "  OPENCODE_PORT=$(OPENCODE_PORT)  VSCODE_PORT=$(VSCODE_PORT)  PREVIEW_PORT=$(PREVIEW_PORT)"
	@echo "  CONTAINER_UID=$(CONTAINER_UID)  CONTAINER_GID=$(CONTAINER_GID)  DOCKER_VOLUME_NAME=$(DOCKER_VOLUME_NAME)"
	@echo ""

# =============================================================================
# DESARROLLO LOCAL
# =============================================================================
build: ## Construye la imagen Docker (con build args de .env)
	@echo "$(GREEN)🔨 Construyendo imagen Docker...$(NC)"
	@echo "   Build args: UID=$(CONTAINER_UID) GID=$(CONTAINER_GID) USER=$(CONTAINER_USER) HOME=$(CONTAINER_HOME)"
	docker compose -f $(COMPOSE_FILE) build --no-cache

up: ## Levanta los servicios en background (requiere .env)
	@echo "$(GREEN)🚀 Iniciando servicios...$(NC)"
	@$(MAKE) check-env || exit 1
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d
	@echo ""
	@echo "$(GREEN)✅ Servicios iniciados:$(NC)"
	@echo "   VS Code Web:  http://localhost:$(VSCODE_PORT)"
	@echo "   OpenCode API: http://localhost:$(OPENCODE_PORT)"
	@echo "   Preview:      http://localhost:$(PREVIEW_PORT)"

down: ## Detiene y elimina los contenedores
	@echo "$(YELLOW)🛑 Deteniendo servicios...$(NC)"
	docker compose -f $(COMPOSE_FILE) down

logs: ## Muestra logs en tiempo real (Ctrl+C para salir)
	@echo "$(GREEN)📋 Mostrando logs...$(NC)"
	docker compose -f $(COMPOSE_FILE) logs -f

logs-opencode: ## Logs solo de OpenCode
	docker compose -f $(COMPOSE_FILE) logs -f | grep -i opencode

logs-vscode: ## Logs solo de code-server
	docker compose -f $(COMPOSE_FILE) logs -f | grep -i code-server

logs-supervisor: ## Logs de supervisord
	docker compose -f $(COMPOSE_FILE) logs -f | grep -i supervisor

restart: ## Reinicia los servicios
	@echo "$(YELLOW)🔄 Reiniciando servicios...$(NC)"
	docker compose -f $(COMPOSE_FILE) restart

clean: ## Limpia todo (contenedores, volúmenes, imágenes, cache) - CUIDADO: borra datos
	@echo "$(RED)⚠️  ADVERTENCIA: Esto borra TODOS los datos del volumen local$(NC)"
	@echo "$(YELLOW)¿Continuar? (y/N)$(NC)"
	@read -r confirm; \
	if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
		docker compose -f $(COMPOSE_FILE) down -v --rmi all --remove-orphans; \
		docker system prune -f; \
		echo "$(GREEN)✅ Limpieza completa$(NC)"; \
	else \
		echo "Cancelado."; \
	fi

# =============================================================================
# UTILIDADES
# =============================================================================
env-example: ## Copia .env.example a .env (primera vez)
	@if [ -f $(ENV_FILE) ]; then \
		echo "$(YELLOW)⚠️  .env ya existe. Sobrescribir? (y/N)$(NC)"; \
		read -r confirm; \
		if [ "$$confirm" != "y" ] && [ "$$confirm" != "Y" ]; then \
			echo "Cancelado."; \
			exit 0; \
		fi; \
	fi
	cp .env.example .env
	@echo "$(GREEN)✅ .env creado desde .env.example$(NC)"
	@echo "$(YELLOW)📝 EDITA .env con tus valores reales antes de 'make up'$(NC)"
	@echo "   Especialmente: OPENCODE_SERVER_PASSWORD, VSCODE_PASSWORD (DIFERENTES)"

shell: ## Abre shell en el contenedor corriendo (como usuario opencode)
	docker compose -f $(COMPOSE_FILE) exec opencode-browser-control bash

shell-root: ## Abre shell como root en el contenedor (para debug)
	docker compose -f $(COMPOSE_FILE) exec -u root opencode-browser-control bash

status: ## Estado de los servicios
	@echo "$(BLUE)📊 Estado de servicios:$(NC)"
	docker compose -f $(COMPOSE_FILE) ps

health: ## Verifica healthcheck de los contenedores
	@echo "$(BLUE)🏥 Healthcheck:$(NC)"
	@docker compose -f $(COMPOSE_FILE) ps --format "table {{.Name}}\t{{.Status}}\t{{.Health}}"

check-env: ## Verifica que .env existe y tiene variables requeridas
	@echo "$(BLUE)🔍 Verificando variables requeridas...$(NC)"
	@if [ ! -f $(ENV_FILE) ]; then \
		echo "$(RED)❌ .env no existe. Ejecuta: make env-example$(NC)"; \
		exit 1; \
	fi
	@source $(ENV_FILE) && \
	( [ -z "$$OPENCODE_SERVER_USERNAME" ] && echo "$(RED)❌ OPENCODE_SERVER_USERNAME faltante$(NC)" && exit 1 ) || echo "$(GREEN)✅ OPENCODE_SERVER_USERNAME$(NC)" && \
	( [ -z "$$OPENCODE_SERVER_PASSWORD" ] && echo "$(RED)❌ OPENCODE_SERVER_PASSWORD faltante$(NC)" && exit 1 ) || echo "$(GREEN)✅ OPENCODE_SERVER_PASSWORD$(NC)" && \
	( [ -z "$$VSCODE_PASSWORD" ] && echo "$(RED)❌ VSCODE_PASSWORD faltante$(NC)" && exit 1 ) || echo "$(GREEN)✅ VSCODE_PASSWORD$(NC)" && \
	( [ "$$OPENCODE_SERVER_PASSWORD" = "$$VSCODE_PASSWORD" ] && echo "$(YELLOW)⚠️  ADVERTENCIA: OPENCODE_SERVER_PASSWORD y VSCODE_PASSWORD son iguales (deberían ser diferentes)$(NC)" ) || true

generate-passwords: ## Genera passwords seguros para copiar a .env
	@echo "$(GREEN)🔐 Generando passwords seguros (copia y pega en .env):$(NC)"
	@echo ""
	@echo "$(YELLOW)OPENCODE_SERVER_PASSWORD=$(shell openssl rand -base64 32)$(NC)"
	@echo "$(YELLOW)VSCODE_PASSWORD=$(shell openssl rand -base64 32)$(NC)"
	@echo ""
	@echo "$(BLUE)⚠️  IMPORTANTE: Usa valores DIFERENTES para cada uno$(NC)"

version: ## Muestra versiones de herramientas
	@echo "Docker: $$(docker --version 2>/dev/null || echo 'no instalado')"
	@echo "Docker Compose: $$(docker compose version 2>/dev/null || echo 'no instalado')"
	@echo "Git: $$(git --version 2>/dev/null || echo 'no instalado')"
	@echo "OpenSSL: $$(openssl version 2>/dev/null || echo 'no instalado')"

# =============================================================================
# PRODUCCIÓN / DESPLIEGUE
# =============================================================================
deploy-info: ## Info: Pasos para deploy en Dokploy/Coolify/Portainer/K8s
	@echo "$(GREEN)📦 Despliegue en producción (Dokploy/Coolify/Portainer/K8s):$(NC)"
	@echo ""
	@echo "1. $(YELLOW)Push a Git$(NC): git push origin main"
	@echo "2. $(YELLOW)En tu orquestador$(NC):"
	@echo "   - Crea servicio tipo 'Docker Image' / 'Docker Compose' / 'Stack'"
	@echo "   - Conecta tu repo Git (GitHub/GitLab/Gitea/Bitbucket)"
	@echo "   - Branch: main"
	@echo "3. $(YELLOW)Variables de entorno$(NC) (copia de tu .env):"
	@echo "   OPENCODE_SERVER_USERNAME, OPENCODE_SERVER_PASSWORD, VSCODE_PASSWORD"
	@echo "   CONTAINER_UID, CONTAINER_GID (id -u / id -g en tu servidor)"
	@echo "   TZ, OPENCODE_PORT, VSCODE_PORT, PREVIEW_PORT"
	@echo "   DOCKER_VOLUME_NAME (nombre del volumen persistente)"
	@echo "4. $(YELLOW)Volumen persistente$(NC):"
	@echo "   Crea volumen llamado \$$DOCKER_VOLUME_NAME"
	@echo "   Móntalo en \$$CONTAINER_HOME (default: /home/opencode)"
	@echo "5. $(YELLOW)Dominios / Ingress$(NC) (3 subdominios):"
	@echo "   opencode.tudominio.com  →  \$$OPENCODE_PORT"
	@echo "   vscode.tudominio.com    →  \$$VSCODE_PORT"
	@echo "   preview.tudominio.com   →  \$$PREVIEW_PORT"
	@echo "   Configura SSL (Let's Encrypt automático en Dokploy/Coolify)"
	@echo "6. $(YELLOW)Deploy$(NC) y ¡listo!"
	@echo ""
	@echo "$(BLUE)Ver README.md para guía detallada por plataforma$(NC)"

# =============================================================================
# BUILD PARA REGISTRY (GHCR, Docker Hub, etc.)
# =============================================================================
# Uso: make registry-push REGISTRY=ghcr.io/TU_USUARIO TAG=v1.0.0
REGISTRY ?= ghcr.io
IMAGE_NAME ?= $(REGISTRY)/$(PROJECT_NAME)
TAG ?= latest

registry-build: ## Construye imagen multi-arch para registry (requiere buildx)
	@echo "$(GREEN)🔨 Build multi-arch para $(IMAGE_NAME):$(TAG)$(NC)"
	docker buildx build \
		--platform linux/amd64,linux/arm64 \
		--build-arg CONTAINER_UID=$(CONTAINER_UID) \
		--build-arg CONTAINER_GID=$(CONTAINER_GID) \
		--build-arg CONTAINER_USER=$(CONTAINER_USER) \
		--build-arg CONTAINER_HOME=$(CONTAINER_HOME) \
		-t $(IMAGE_NAME):$(TAG) \
		--push .

registry-push: registry-build ## Alias para registry-build (push automático con --push)

# =============================================================================
# DEFAULT
# =============================================================================
.DEFAULT_GOAL := help