# Makefile - Comandos de conveniencia para OpenCode Browser Control
# Uso: make <comando>

.PHONY: help build up down logs clean restart env-example

# Variables
COMPOSE_FILE := docker-compose.yml
ENV_FILE := .env

# Colores para output
GREEN  := \033[0;32m
YELLOW := \033[1;33m
RED    := \033[0;31m
NC     := \033[0m # No Color

help: ## Muestra esta ayuda
	@echo "$(GREEN)OpenCode Browser Control - Comandos disponibles:$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z_-]+:.*##/ {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""

build: ## Construye la imagen Docker
	@echo "$(GREEN)🔨 Construyendo imagen Docker...$(NC)"
	docker compose -f $(COMPOSE_FILE) build --no-cache

up: ## Levanta los servicios en background
	@echo "$(GREEN)🚀 Iniciando servicios...$(NC)"
	@if [ ! -f $(ENV_FILE) ]; then \
		echo "$(RED)❌ Archivo .env no encontrado. Copia .env.example primero:$(NC)"; \
		echo "  cp .env.example .env"; \
		exit 1; \
	fi
	docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d

down: ## Detiene y elimina los contenedores
	@echo "$(YELLOW)🛑 Deteniendo servicios...$(NC)"
	docker compose -f $(COMPOSE_FILE) down

logs: ## Muestra logs en tiempo real
	@echo "$(GREEN)📋 Mostrando logs (Ctrl+C para salir)...$(NC)"
	docker compose -f $(COMPOSE_FILE) logs -f

logs-opencode: ## Logs solo de OpenCode
	docker compose -f $(COMPOSE_FILE) logs -f opencode-browser-control | grep -i opencode

logs-vscode: ## Logs solo de code-server
	docker compose -f $(COMPOSE_FILE) logs -f opencode-browser-control | grep -i code-server

restart: ## Reinicia los servicios
	@echo "$(YELLOW)🔄 Reiniciando servicios...$(NC)"
	docker compose -f $(COMPOSE_FILE) restart

clean: ## Limpia todo (contenedores, volúmenes, imágenes, cache)
	@echo "$(RED)🧹 Limpiando todo...$(NC)"
	docker compose -f $(COMPOSE_FILE) down -v --rmi all --remove-orphans
	docker system prune -f

env-example: ## Copia .env.example a .env (para primera vez)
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
	@echo "$(YELLOW)📝 Edita .env con tus valores reales antes de 'make up'$(NC)"

shell: ## Abre shell en el contenedor corriendo
	docker compose -f $(COMPOSE_FILE) exec opencode-browser-control bash

shell-root: ## Abre shell como root en el contenedor
	docker compose -f $(COMPOSE_FILE) exec -u root opencode-browser-control bash

status: ## Estado de los servicios
	@echo "$(GREEN)📊 Estado de servicios:$(NC)"
	docker compose -f $(COMPOSE_FILE) ps

health: ## Verifica healthcheck
	@echo "$(GREEN)🏥 Verificando healthcheck...$(NC)"
	@docker compose -f $(COMPOSE_FILE) ps --format "table {{.Name}}\t{{.Status}}\t{{.Health}}"

generate-passwords: ## Genera passwords seguros para .env
	@echo "$(GREEN)🔐 Generando passwords seguros...$(NC)"
	@echo ""
	@echo "OPENCODE_SERVER_PASSWORD=$$(openssl rand -base64 32)"
	@echo "VSCODE_PASSWORD=$$(openssl rand -base64 32)"
	@echo ""
	@echo "$(YELLOW)Copia estos valores a tu .env$(NC)"

# Desarrollo
dev-build: ## Build para desarrollo (con cache)
	docker compose -f $(COMPOSE_FILE) build

dev-up: ## Up para desarrollo (usa .env si existe)
	@if [ -f $(ENV_FILE) ]; then \
		docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d; \
	else \
		docker compose -f $(COMPOSE_FILE) up -d; \
	fi

# Producción (Dokploy) - solo referencia
deploy-dokploy: ## Info: Pasos para deploy en Dokploy
	@echo "$(GREEN)📦 Despliegue en Dokploy:$(NC)"
	@echo "1. Push a GitHub: git push origin main"
	@echo "2. En Dokploy: Create Service → Docker Image → Tu repo"
	@echo "3. Configura Environment Variables (ver README)"
	@echo "4. Crea Volume 'opencode-home' → /home/opencode"
	@echo "5. Añade 3 dominios: opencode.*, vscode.*, preview.*"
	@echo "6. Deploy!"

# Utilidades
check-env: ## Verifica que .env tiene variables requeridas
	@echo "$(GREEN)🔍 Verificando variables requeridas...$(NC)"
	@if [ ! -f $(ENV_FILE) ]; then \
		echo "$(RED)❌ .env no existe$(NC)"; \
		exit 1; \
	fi
	@source $(ENV_FILE) && \
	( [ -z "$$OPENCODE_SERVER_USERNAME" ] && echo "$(RED)❌ OPENCODE_SERVER_USERNAME faltante$(NC)" ) || echo "$(GREEN)✅ OPENCODE_SERVER_USERNAME$(NC)" && \
	( [ -z "$$OPENCODE_SERVER_PASSWORD" ] && echo "$(RED)❌ OPENCODE_SERVER_PASSWORD faltante$(NC)" ) || echo "$(GREEN)✅ OPENCODE_SERVER_PASSWORD$(NC)" && \
	( [ -z "$$VSCODE_PASSWORD" ] && echo "$(RED)❌ VSCODE_PASSWORD faltante$(NC)" ) || echo "$(GREEN)✅ VSCODE_PASSWORD$(NC)"

version: ## Muestra versiones de herramientas
	@echo "Docker: $$(docker --version)"
	@echo "Docker Compose: $$(docker compose version)"
	@echo "Git: $$(git --version)"

# Default target
.DEFAULT_GOAL := help