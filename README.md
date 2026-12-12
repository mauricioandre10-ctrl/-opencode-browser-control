# 🚀 OpenCode Browser Control

> **Tu entorno de desarrollo completo en la nube, 100% configurable:** VS Code en el navegador + Asistente IA (OpenCode) + Preview en vivo, todo en un solo contenedor Docker.

[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?logo=docker&logoColor=white)](https://docker.com)
[![OpenCode](https://img.shields.io/badge/OpenCode-AI%20Assistant-6366F1)](https://opencode.ai)
[![code-server](https://img.shields.io/badge/code--server-VS%20Code%20Web-007ACC?logo=visual-studio-code&logoColor=white)](https://github.com/coder/code-server)
[![Dokploy](https://img.shields.io/badge/Dokploy-Deploy-FF6B35)](https://dokploy.com)
[![Coolify](https://img.shields.io/badge/Coolify-Compatible-0D9488)](https://coolify.io)
[![Portainer](https://img.shields.io/badge/Portainer-Compatible-13BEF9)](https://portainer.io)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📖 Tabla de Contenidos

- [¿Qué es esto?](#-qué-es-esto)
- [Arquitectura](#-arquitectura)
- [Requisitos Previos](#-requisitos-previos)
- [Inicio Rápido (Local)](#-inicio-rápido-local)
- [Despliegue en Producción](#-despliegue-en-producción)
- [Variables de Entorno (Configuración Completa)](#-variables-de-entorno-configuración-completa)
- [Volúmenes y Persistencia](#-volúmenes-y-persistencia)
- [Configuración de tu App para Preview (Hot Reload)](#-configuración-de-tu-app-para-preview-hot-reload)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Troubleshooting](#-troubleshooting)
- [Seguridad](#-seguridad)
- [Contribuir](#-contribuir)
- [Licencia](#-licencia)

---

## 🎯 ¿Qué es esto?

**OpenCode Browser Control** es una imagen Docker todo-en-uno, **totalmente configurable via variables de entorno**, que te da:

| Servicio | Puerto por defecto | Variable de entorno | Descripción |
|----------|-------------------|---------------------|-------------|
| **OpenCode Server** | 4096 | `OPENCODE_PORT` | API de IA para generar/editar código, chatear con tu codebase |
| **code-server** | 8080 | `VSCODE_PORT` | VS Code completo corriendo en tu navegador |
| **Preview** | 3000 | `PREVIEW_PORT` | Tu app (Next.js, Vite, Astro, React, Vue, etc.) en vivo con Hot Reload |

**¿Por qué usarlo?**
- 🌐 **Desarrolla desde cualquier dispositivo** (tablet, Chromebook, PC ajena, móvil)
- ☁️ **Entorno persistente 24/7** en tu VPS/servidor/NAS
- 🤖 **IA integrada** (OpenCode) sin salir del editor
- ⚡ **Preview instantáneo** con Hot Reload real
- 🔒 **Tus datos, tu servidor** - nada en la nube de terceros
- 💰 **Más barato que Codespaces** - solo pagas tu infraestructura
- ⚙️ **100% configurable** - puertos, usuarios, volúmenes, todo via `.env`
- 🔧 **Compatible con cualquier orquestador** - Dokploy, Coolify, Portainer, Kubernetes, Docker Swarm, Nomad, ECS...

---

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────────────────┐
│                         CONTENEDOR DOCKER                           │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐   │
│  │  OpenCode Server │  │   code-server    │  │   Tu App         │   │
│  │  (API IA)        │  │   (VS Code Web)  │  │   (Next.js,      │   │
│  │  Puerto: $OPENCODE_PORT │  │  Puerto: $VSCODE_PORT │  │   Vite, Astro,   │   │
│  └────────┬─────────┘  └────────┬─────────┘  │   etc.)          │   │
│           │                     │            │  Puerto: $PREVIEW_PORT │   │
│           └─────────────────────┼────────────┘                    │   │
│                                 ▼                                 │   │
│                  ┌────────────────────────┐                       │   │
│                  │       supervisord      │                       │   │
│                  │  (Gestor de procesos)  │                       │   │
│                  └───────────┬────────────┘                       │   │
│                              │                                    │   │
│                  ┌──────────▼──────────┐                          │   │
│                  │   VOLUMEN PERSISTENTE│                          │   │
│                  │   $CONTAINER_HOME   │                          │   │
│                  │  - Proyectos        │                          │   │
│                  │  - Config VS Code   │                          │   │
│                  │  - Extensiones      │                          │   │
│                  │  - Chats OpenCode   │                          │   │
│                  └─────────────────────┘                          │   │
└─────────────────────────────────────────────────────────────────────┘
                                 │
                    ┌────────────┼────────────┐
                    ▼            ▼            ▼
              ┌──────────┐ ┌──────────┐ ┌──────────┐
              │ OpenCode │ │ VS Code  │ │ Preview  │
              │ Client   │ │ Web UI   │ │ App      │
              └──────────┘ └──────────┘ └──────────┘
```

**Persistencia total:** Solo necesitas un volumen Docker montado en `$CONTAINER_HOME` (por defecto `/home/opencode`). Tus proyectos, extensiones de VS Code, configuración y el historial de chats de OpenCode sobreviven a reinicios, actualizaciones y redeploys.

---

## ✅ Requisitos Previos

### Para Desarrollo Local
- **Docker** ≥ 24.0 (`docker --version`)
- **Docker Compose** ≥ 2.0 (`docker compose version`)
- **Git** para clonar el repo
- (Opcional) **Make** para usar los comandos del Makefile

### Para Producción (Cualquier orquestador)
- **Servidor/VPS/NAS** (mín. 2 GB RAM, 2 vCPU, 20 GB disco)
  - Recomendado: 4 GB RAM, 4 vCPU para proyectos medianos
- **Dominio propio** con acceso a DNS (para SSL automático)
- **Orquestador** de tu elección:
  - [Dokploy](https://dokploy.com) (recomendado, tipo Heroku self-hosted)
  - [Coolify](https://coolify.io) (alternativa open source)
  - [Portainer](https://portainer.io) (gestión Docker visual)
  - Kubernetes / Docker Swarm / Nomad / ECS / etc.
- **GitHub/GitLab/Bitbucket/Gitea** para conectar el repositorio

---

## 🏃 Inicio Rápido (Local)

### 1. Clona el repositorio
```bash
git clone https://github.com/TU_USUARIO/opencode-browser-control.git
cd opencode-browser-control
```

### 2. Configura tus variables de entorno
```bash
# Copia la plantilla
cp .env.example .env

# Edita con TUS valores (OBLIGATORIO: passwords seguros)
nano .env
# O usa tu editor favorito: code .env, vim .env, etc.
```

> **⚠️ IMPORTANTE:** Genera passwords seguros únicos:
> ```bash
> # En terminal (Linux/macOS/WSL):
> openssl rand -base64 32
> # Copia la salida a OPENCODE_SERVER_PASSWORD y VSCODE_PASSWORD (VALORES DIFERENTES)
> ```

### 3. Construye y levanta el stack
```bash
# Con Make (recomendado)
make up

# O directamente con Docker Compose
docker compose --env-file .env up -d --build
```

### 4. Accede a los servicios
| Servicio | URL Local | Credenciales |
|----------|-----------|--------------|
| **VS Code Web** | http://localhost:8080 | Password: valor de `VSCODE_PASSWORD` |
| **OpenCode API** | http://localhost:4096 | User: `OPENCODE_SERVER_USERNAME` / Pass: `OPENCODE_SERVER_PASSWORD` |
| **Preview App** | http://localhost:3000 | (Tu app corriendo en VS Code) |

> Los puertos son configurables via `OPENCODE_PORT`, `VSCODE_PORT`, `PREVIEW_PORT` en `.env`

### 5. Empieza a desarrollar
1. Abre **VS Code Web** en `localhost:VSCODE_PORT`
2. Abre una terminal (`Ctrl+\``)
3. Clona tu proyecto o crea uno nuevo en `~/projects`
4. Ejecuta `npm run dev` (o `pnpm dev`, `yarn dev`, `bun dev`)
5. Abre **Preview** en `localhost:PREVIEW_PORT` → ¡Hot Reload funcionando!

---

## 🚀 Despliegue en Producción

Este proyecto funciona con **cualquier orquestador Docker**. Elige el tuyo:

### Opción A: Dokploy (Recomendado - más fácil)

> **Nota:** En Dokploy **NO usas el `docker-compose.yml`** para configurar puertos ni volúmenes. La UI de Dokploy maneja todo.

1. **Prepara tu repo en GitHub/GitLab:**
   ```bash
   git init
   git add .
   git commit -m "feat: initial commit"
   git branch -M main
   git remote add origin https://github.com/TU_USUARIO/TU_REPO.git
   git push -u origin main
   ```

2. **En Dokploy Dashboard:**
   - **Services** → **Create Service** → **Docker Image** (Build from repository)
   - Conecta tu Git → Selecciona el repo → Branch `main`
   - **Build Context:** `/` (raíz) | **Dockerfile:** `Dockerfile` (auto)

3. **Variables de Entorno** (pestaña Environment):
   | Variable | Valor | Nota |
   |----------|-------|------|
   | `OPENCODE_SERVER_USERNAME` | `tu_usuario` | Tu usuario |
   | `OPENCODE_SERVER_PASSWORD` | `password_seguro_generado` | `openssl rand -base64 32` |
   | `VSCODE_PASSWORD` | `otro_password_seguro` | **DIFERENTE al anterior** |
   | `CONTAINER_UID` | `1000` | `id -u` en tu servidor |
   | `CONTAINER_GID` | `1000` | `id -g` en tu servidor |
   | `TZ` | `Europe/Madrid` | Tu zona horaria |
   | `OPENCODE_PORT` | `4096` | Puerto interno OpenCode (default) |
   | `VSCODE_PORT` | `8080` | Puerto interno code-server (default) |
   | `PREVIEW_PORT` | `3000` | Puerto interno Preview (default) |
   | `DOCKER_VOLUME_NAME` | `opencode-data` | Nombre del volumen (el que quieras) |
   | `CONTAINER_HOME` | `/home/opencode` | Directorio donde montar el volumen |

4. **Volumen Persistente:**
   - **Volumes** → **Create Volume** → Name: `opencode-data` (o tu `DOCKER_VOLUME_NAME`)
   - En el Service → **Volumes** → Add: Source `opencode-data` → Target `/home/opencode` (o `$CONTAINER_HOME`)

5. **Dominios (Ingress) - Aquí configuras los puertos EXTERNOS:**
   | Dominio | Puerto Interno (Container Port) | Servicio |
   |---------|--------------------------------|----------|
   | `opencode.tudominio.com` | `4096` (valor de `OPENCODE_PORT`) | OpenCode Server |
   | `vscode.tudominio.com` | `8080` (valor de `VSCODE_PORT`) | code-server |
   | `preview.tudominio.com` | `3000` (valor de `PREVIEW_PORT`) | Tu App |

   > En Dokploy: **Domains → Add Domain** → pones el dominio y el **Container Port** (puerto interno). Dokploy hace el mapeo y SSL automático (Let's Encrypt).

6. **Deploy** → **Deploy Now** → ¡Listo!

### Opción B: EasyPanel

> **Similar a Dokploy:** UI web para gestionar Docker. **NO usas docker-compose.yml para puertos.**

1. En EasyPanel: **Services** → **Create Service** → **Docker Image** / **Git Repository**
2. Conecta tu repo Git
3. **Environment Variables**: mismas variables que Dokploy (ver tabla arriba)
4. **Volumes**: Create Volume → Name: `opencode-data` → Mount Path: `/home/opencode`
5. **Ports/Domains**: Añade los 3 puertos internos (4096, 8080, 3000) y asigna dominios
6. **Deploy**

### Opción C: Coolify

1. En Coolify: **New Resource** → **Docker Image** (recomendado) o **Docker Compose**
2. Conecta tu repo Git
3. **Environment Variables**: mismas variables que arriba
4. **Volumes**: Create Volume → Name: `opencode-data` → Mount Path: `/home/opencode`
5. **Ports**: Expón los 3 puertos internos → configura dominios en **Domains**
6. **Deploy**

### Opción D: Portainer

> **Portainer SÍ puede usar `docker-compose.yml`** (Stacks), pero para puertos en producción es mejor usar la UI.

1. **Stacks** → **Add Stack** → **Repository** (apunta a tu repo) o **Web editor**
2. Si usas **Repository**: Portainer lee el `docker-compose.yml` pero **ignora la sección `ports:` en producción** si configuras los puertos en la UI del servicio.
3. **Environment variables**: carga tu `.env` o añade variables una a una
4. En el servicio → **Ports**: mapea los puertos internos (4096, 8080, 3000) a puertos del host o usa **Networks** + reverse proxy externo
5. **Deploy the stack**

### Opción E: Kubernetes / Docker Swarm / Nomad / ECS

Convierte el `docker-compose.yml` a manifests de tu orquestador:
- **Kompose:** `kompose convert -f docker-compose.yml` (genera Deployment, Service, PVC, etc.)
- **Docker Swarm:** `docker stack deploy -c docker-compose.yml opencode` (usa el compose directamente)
- **En TODOS:** Configuras puertos/ingress en la plataforma, NO en el compose.
- Adapta variables (ConfigMap/Secret), volúmenes (PVC), ingress según tu plataforma.

### Opción F: Docker Compose en VPS (Simple / Sin panel)

> **Aquí SÍ usas el `docker-compose.yml` completo con su sección `ports:`.**

```bash
# En tu servidor
git clone https://github.com/TU_USUARIO/opencode-browser-control.git
cd opencode-browser-control
cp .env.example .env
nano .env  # Configura TUS valores
docker compose --env-file .env up -d --build

# Configura reverse proxy (Nginx, Caddy, Traefik) apuntando a localhost:4096, localhost:8080, localhost:3000
# Con SSL (Let's Encrypt recomendado via Caddy/Traefik/Nginx Proxy Manager)
```

---

## 🔐 Variables de Entorno (Configuración Completa)

**TODA la configuración se hace via variables de entorno. No toques el código.**

### Obligatorias (Producción)

| Variable | Descripción | Ejemplo | Generación |
|----------|-------------|---------|------------|
| `OPENCODE_SERVER_USERNAME` | Usuario API OpenCode | `miusuario` | Tu elección |
| `OPENCODE_SERVER_PASSWORD` | Password API OpenCode (mín 16 chars) | `K9#mP2$xL5@vB8!w` | `openssl rand -base64 32` |
| `VSCODE_PASSWORD` | Password VS Code Web + sudo (mín 16 chars) | `Q4$nR7&zT1*eY3@u` | `openssl rand -base64 32` **(DIFERENTE)** |

### Configuración de Puertos (Internos del Contenedor)

| Variable | Default | Descripción |
|----------|---------|-------------|
| `OPENCODE_PORT` | `4096` | Puerto donde OpenCode Server escucha **dentro del contenedor** |
| `VSCODE_PORT` | `8080` | Puerto donde code-server escucha **dentro del contenedor** |
| `PREVIEW_PORT` | `3000` | Puerto donde tu app (Next.js, Vite, etc.) escucha **dentro del contenedor** |

> **⚠️ DIFERENCIA CLAVE: Desarrollo Local vs Producción**
>
> | Entorno | Cómo se mapean los puertos |
> |---------|---------------------------|
> | **Docker Compose (Local)** | Se usa la sección `ports:` del `docker-compose.yml` → mapea `puerto_host:puerto_contenedor`. **SÍ necesitas configurar los puertos aquí.** |
> | **Dokploy / EasyPanel / Coolify / Portainer / Kubernetes** | **NO uses el `docker-compose.yml` para puertos.** Configuras los puertos en la **UI de la plataforma** (Ingress/Ports/Domains). La plataforma hace el mapeo automático. |
> | **Docker Swarm / Nomad / ECS** | Configuras puertos en el manifest/stack de la plataforma, no en docker-compose. |
>
> **En TODOS los casos:** Las variables `OPENCODE_PORT`, `VSCODE_PORT`, `PREVIEW_PORT` **siguen siendo necesarias** porque los servicios dentro del contenedor (OpenCode, code-server, tu app) necesitan saber en qué puerto escuchar internamente.
>
> **Si cambias estos puertos:** Actualízalos en:
> - Tu reverse proxy / ingress (Dokploy, EasyPanel, Traefik, Nginx, etc.) → apunta al puerto interno correspondiente
> - `allowedDevOrigins` / `allowedHosts` de tu app (ver sección abajo)

### Configuración de Usuario y Permisos (Crítico para volúmenes)

| Variable | Default | Descripción |
|----------|---------|-------------|
| `CONTAINER_UID` | `1000` | UID del usuario en el contenedor. **Debe coincidir con tu usuario en el host** (`id -u`) para que los archivos en el volumen tengan permisos correctos. |
| `CONTAINER_GID` | `1000` | GID del grupo (`id -g` en host) |
| `CONTAINER_USER` | `opencode` | Nombre de usuario (no cambiar salvo necesidad) |
| `CONTAINER_HOME` | `/home/opencode` | Directorio home (donde se monta el volumen) |

### Configuración de Volúmenes

| Variable | Default | Descripción |
|----------|---------|-------------|
| `DOCKER_VOLUME_NAME` | `opencode-data` | **Nombre del volumen Docker** (para Dokploy, Coolify, Portainer, Swarm, K8s PVC). Pónle el nombre que quieras. |
| `HOST_VOLUME_PATH` | `./data/opencode-data` | Ruta local para bind mount (SOLO desarrollo local con docker-compose). En producción NO se usa. |

### Configuración de Dominios (Solo referencia para docs/reverse proxy)

| Variable | Default | Descripción |
|----------|---------|-------------|
| `BASE_DOMAIN` | `ejemplo.com` | Tu dominio base |
| `OPENCODE_DOMAIN` | `opencode.ejemplo.com` | Subdominio OpenCode |
| `VSCODE_DOMAIN` | `vscode.ejemplo.com` | Subdominio VS Code |
| `PREVIEW_DOMAIN` | `preview.ejemplo.com` | Subdominio Preview |

### Opcionales Avanzadas

| Variable | Default | Descripción |
|----------|---------|-------------|
| `TZ` | `UTC` | Zona horaria (ej. `Europe/Madrid`, `America/Mexico_City`) |
| `ENABLE_OPENCODE` | `true` | `true/false` para habilitar/deshabilitar OpenCode |
| `ENABLE_VSCODE` | `true` | `true/false` para habilitar/deshabilitar VS Code |
| `MEMORY_LIMIT` | - | Límite memoria (solo docker-compose local) |
| `CPU_LIMIT` | - | Límite CPU (solo docker-compose local) |

---

## 💾 Volúmenes y Persistencia

### Concepto clave

**Un solo volumen** montado en `$CONTAINER_HOME` (por defecto `/home/opencode`) guarda TODO:

```
$CONTAINER_HOME/
├── projects/              # Tus proyectos clonado/creados aquí
│   ├── mi-app-nextjs/
│   ├── mi-api-go/
│   └── ...
├── .config/
│   ├── code-server/       # Config, settings, keybindings de VS Code
│   │   ├── config.yaml
│   │   └── User/
│   │       ├── settings.json
│   │       └── keybindings.json
│   └── opencode/          # Config y chats de OpenCode
│       └── config.json
├── .local/share/
│   └── code-server/       # Extensiones de VS Code instaladas
│       └── extensions/
├── .cache/                # Caches varias
└── .bashrc                # Config shell (password sudo, etc.)
```

### Nombre del volumen: **TÚ ELIGES**

La variable `DOCKER_VOLUME_NAME` (default: `opencode-data`) define el nombre del volumen Docker.

**En cada plataforma:**

| Plataforma | Cómo configurar |
|------------|-----------------|
| **Dokploy** | Volumes → Create → Name: `tu-nombre-elegido` → Service → Volumes → Source: `tu-nombre-elegido` → Target: `/home/opencode` |
| **Coolify** | Volumes → New → Name: `tu-nombre-elegido` → Mount Path: `/home/opencode` |
| **Portainer** | Volumes → Add → Name: `tu-nombre-elegido` → Stack → Volumes → `tu-nombre-elegido:/home/opencode` |
| **Kubernetes** | `PersistentVolumeClaim` con nombre `tu-nombre-elegido` → `volumeMounts.mountPath: /home/opencode` |
| **Docker Swarm** | `docker volume create tu-nombre-elegido` → `volumes: - tu-nombre-elegido:/home/opencode` |
| **Docker Compose (local)** | Se usa `HOST_VOLUME_PATH` (bind mount), pero puedes usar volumen nombrado descomentando la sección `volumes:` al final del `docker-compose.yml` |

> 💡 **Tip:** Usa nombres descriptivos como `opencode-proyectos`, `dev-env-data`, `mi-equipo-opencode`, etc. Lo que quieras.

### Backup del volumen

```bash
# Docker Compose local
docker run --rm -v opencode-data:/data -v $(pwd)/backups:/backup alpine tar czf /backup/opencode-backup-$(date +%Y%m%d).tar.gz -C /data .

# Dokploy/Coolify/Portainer: usa su UI de backups/snapshots
# Kubernetes: Velero, Kasten, o snapshot del PVC
```

---

## ⚙️ Configuración de tu App para Preview (Hot Reload)

Para que el **Hot Reload** funcione desde VS Code Web → Preview, tu app debe permitir el origen del preview (políticas CORS/CSRF/WebSocket).

### Next.js (v14+)

En `next.config.js` de **TU PROYECTO** (no en este repo):

```javascript
// next.config.js
/** @type {import('next').NextConfig} */
const nextConfig = {
  // IMPORTANTE: Permitir tu dominio de preview para Hot Reload
  allowedDevOrigins: [
    'preview.tudominio.com',    // Tu dominio real en producción
    'localhost:3000',           // Desarrollo local
    '127.0.0.1:3000',
    // Añade más si usas preview-staging, preview-feature, etc.
  ],
};

module.exports = nextConfig;
```

### Vite (v5+)

En `vite.config.ts` de **TU PROYECTO**:

```typescript
// vite.config.ts
import { defineConfig } from 'vite';

export default defineConfig({
  server: {
    host: true,        // Escuchar en 0.0.0.0 (necesario en Docker)
    port: 3000,        // Debe coincidir con PREVIEW_PORT
    hmr: {
      host: 'preview.tudominio.com',  // Tu dominio de preview
      protocol: 'wss',              // WebSocket seguro (HTTPS)
      clientPort: 443,              // Puerto HTTPS estándar
    },
    allowedHosts: [
      'preview.tudominio.com',
      'localhost',
      '127.0.0.1',
    ],
  },
});
```

### Astro

En `astro.config.mjs` de **TU PROYECTO**:

```javascript
// astro.config.mjs
import { defineConfig } from 'astro/config';

export default defineConfig({
  devToolbar: { enabled: false },
  server: {
    host: true,
    port: 3000,
    allowedHosts: ['preview.tudominio.com', 'localhost'],
  },
});
```

### Remix / React Router v7

En `vite.config.ts` (Remix usa Vite):

```typescript
// vite.config.ts
import { defineConfig } from 'vite';

export default defineConfig({
  server: {
    host: true,
    port: 3000,
    hmr: {
      host: 'preview.tudominio.com',
      protocol: 'wss',
      clientPort: 443,
    },
    allowedHosts: ['preview.tudominio.com', 'localhost'],
  },
});
```

### SvelteKit

En `vite.config.ts`:

```typescript
// vite.config.ts
import { defineConfig } from 'vite';
import { sveltekit } from '@sveltejs/kit/vite';

export default defineConfig({
  plugins: [sveltekit()],
  server: {
    host: true,
    port: 3000,
    allowedHosts: ['preview.tudominio.com', 'localhost'],
    hmr: {
      host: 'preview.tudominio.com',
      protocol: 'wss',
      clientPort: 443,
    },
  },
});
```

### Genérico (cualquier framework con Vite)

```typescript
// vite.config.ts
export default defineConfig({
  server: {
    host: true,
    port: process.env.PORT || 3000,
    allowedHosts: true,  // Permite todos (menos seguro pero fácil)
    // O específico:
    // allowedHosts: ['preview.tudominio.com', 'localhost'],
    hmr: {
      host: 'preview.tudominio.com',
      protocol: 'wss',
      clientPort: 443,
    },
  },
});
```

### ¿Por qué es necesario?

Sin esta configuración, el navegador bloquea la conexión WebSocket de Hot Reload al detectar que el origen (VS Code Web en `vscode.tudominio.com`) difiere del preview (`preview.tudominio.com`).

---

## 📁 Estructura del Proyecto

```
opencode-browser-control/
├── Dockerfile                    # Multi-stage: base → tools → final (configurable via build args)
├── supervisord.conf              # Config supervisord (lee puertos/users de ENV)
├── entrypoint.sh                 # Script inicio (configura todo desde ENV)
├── docker-compose.yml            # Orquestación local (lee TODO de .env)
├── .env.example                  # Plantilla DOCUMENTADA de variables (SIN secretos reales)
├── .gitignore                    # Excluye .env, data/, logs, node_modules, etc.
├── next.config.js.example        # Ejemplo config Next.js para preview
├── vite.config.ts.example        # Ejemplo config Vite para preview
├── Makefile                      # Comandos: make up, down, logs, generate-passwords...
├── README.md                     # Esta documentación
├── LICENSE                       # Licencia MIT
└── .github/
    └── workflows/
        └── docker-build.yml      # (Opcional) CI para build y push a GHCR/Docker Hub
```

### Archivos clave explicados

| Archivo | Propósito |
|---------|-----------|
| `Dockerfile` | Multi-stage build. Build args: `CONTAINER_UID`, `CONTAINER_GID`, `CONTAINER_USER`, `CONTAINER_HOME`, `NODE_VERSION`, `UBUNTU_VERSION`. Crea usuario con UID/GID exactos para permisos perfectos en volúmenes. |
| `supervisord.conf` | Gestor de procesos. Usa `%(ENV_VAR)s` para leer puertos, users, flags enable/disable desde variables de entorno. |
| `entrypoint.sh` | Se ejecuta al iniciar. Configura passwords, code-server config.yaml, OpenCode config.json, zona horaria, permisos, verifica binarios, lanza supervisord. |
| `docker-compose.yml` | Orquestación local. Pasa TODAS las variables de `.env` al contenedor y como build args. Mapea usuario host→contenedor. Volumen configurable. |
| `.env.example` | **Documentación viva** de cada variable. Copia a `.env` y edita. |

---

## 🔧 Troubleshooting

### El preview no carga / muestra error de conexión

| Causa | Solución |
|-------|----------|
| `npm run dev` no está corriendo | En VS Code Web: terminal → `cd projects/tu-proyecto` → `npm run dev` |
| Dominio preview no configurado en reverse proxy | Añade `preview.tudominio.com` → Puerto `PREVIEW_PORT` en tu ingress |
| `allowedDevOrigins` / `allowedHosts` faltante | Configura en tu app (ver sección "Configuración de tu App para Preview") |
| Puerto `PREVIEW_PORT` ocupado | Cambia `PREVIEW_PORT` en `.env` y actualiza reverse proxy + app config |
| Firewall bloquea puertos | Abre puertos en cloud provider / VPS / router |

### VS Code Web pide password pero no funciona / "Connection refused"

1. Verifica que `VSCODE_PASSWORD` esté definido en variables de entorno
2. Revisa logs: `docker logs <container> | grep -i code-server`
3. Reinicia el servicio tras cambiar variables
4. Verifica que el puerto `VSCODE_PORT` coincida en reverse proxy

### OpenCode Server no responde / 401 Unauthorized

1. Verifica `OPENCODE_SERVER_USERNAME` y `OPENCODE_SERVER_PASSWORD` en ENV
2. En VS Code Web, configura la extensión OpenCode con esas credenciales
3. Prueba API directo: `curl -u user:pass https://opencode.tudominio.com/health`

### Permisos de archivos en proyectos (muy común)

```bash
# Síntoma: "Permission denied" al guardar archivos en VS Code Web
# Causa: UID/GID del contenedor no coincide con tu usuario en el host

# Solución 1: Configura CONTAINER_UID y CONTAINER_GID correctamente en .env
# En tu host (Linux/macOS/WSL):
id -u  # → pon este valor en CONTAINER_UID
id -g  # → pon este valor en CONTAINER_GID

# Solución 2: Fix rápido dentro del contenedor (temporal)
# En terminal de VS Code Web:
sudo chown -R opencode:opencode /home/opencode/projects
```

### Ver logs en producción

- **Dokploy:** Service → **Logs**
- **Coolify:** Service → **Logs**
- **Portainer:** Containers → Logs
- **Docker Compose:** `docker compose logs -f`
- **Kubernetes:** `kubectl logs -f deployment/opencode-browser-control`

### Healthcheck falla

El healthcheck verifica `http://localhost:OPENCODE_PORT/health`. Si falla:
1. OpenCode Server no inició → Revisa logs de `opencode` en supervisord
2. Puerto `OPENCODE_PORT` no expuesto → Verifica `EXPOSE` en Dockerfile y puertos en orquestador
3. Variable `ENABLE_OPENCODE=false` → Cámbiala a `true`

### Cambiar puertos después de desplegar

1. Actualiza `.env` / variables de entorno en tu orquestador
2. Actualiza reverse proxy / ingress con nuevos puertos
3. Actualiza `allowedDevOrigins` / `allowedHosts` en tu app si cambias `PREVIEW_PORT`
4. Redeploy / reinicia el servicio

---

## 🔒 Seguridad

### Buenas prácticas implementadas

- ✅ **Usuario no-root** con UID/GID configurable (`CONTAINER_UID`/`CONTAINER_GID`)
- ✅ **Passwords solo via variables de entorno** (nunca hardcodeados)
- ✅ **SSL/TLS automático** via tu reverse proxy (Dokploy, Coolify, Traefik, Caddy, Nginx)
- ✅ **Autenticación obligatoria** en code-server y OpenCode Server (si configuras passwords)
- ✅ **Volúmenes aislados** por despliegue/usuario
- ✅ **Supervisord** sin privilegios root, procesos como usuario no-root
- ✅ **Build args** para UID/GID → imagen se construye con tus IDs exactos

### Tu responsabilidad (Checklist producción)

- [ ] **Genera passwords únicos y fuertes** para cada despliegue (`openssl rand -base64 32`)
- [ ] **Nunca compartas** `.env` real ni lo subas a Git (está en `.gitignore`)
- [ ] **Usa passwords DIFERENTES** para OpenCode y VS Code
- [ ] **Rotación periódica** de credenciales (cada 90 días recomendado)
- [ ] **Firewall:** Solo expón puertos 80/443 (tu reverse proxy maneja el resto)
- [ ] **Actualizaciones:** Reconstruye la imagen mensualmente para parches de seguridad (`docker compose build --no-cache`)
- [ ] **Backups:** Configura snapshots del volumen `DOCKER_VOLUME_NAME`
- [ ] **Monitoreo:** Alertas en healthcheck, uso de CPU/RAM, espacio en disco
- [ ] **Red:** Usa redes privadas / VPC cuando sea posible

### Endpoints expuestos (solo via reverse proxy con HTTPS)

| Puerto | Servicio | Autenticación | Notas |
|--------|----------|---------------|-------|
| `OPENCODE_PORT` | OpenCode Server | Basic Auth (user/pass) | Solo vía dominio HTTPS |
| `VSCODE_PORT` | code-server | Password | Solo vía dominio HTTPS |
| `PREVIEW_PORT` | Preview App | Según tu app | Solo vía dominio HTTPS |

---

## 🤝 Contribuir

¡Las contribuciones son bienvenidas!

1. Fork el repo
2. Crea tu rama: `git checkout -b feature/mi-mejora`
3. Commit: `git commit -m 'feat: mi mejora'`
4. Push: `git push origin feature/mi-mejora`
5. Abre un **Pull Request**

### Ideas para contribuir

- [ ] Soporte multi-arquitectura (ARM64/AMD64) en Dockerfile via `docker buildx`
- [ ] Healthcheck más robusto para code-server
- [ ] Script de backup/restauración del volumen integrado
- [ ] Integración con OAuth (GitHub, Google, GitLab) para code-server
- [ ] Plantillas de proyectos starter (Next.js, Astro, React, Vue, Go, Python, Rust)
- [ ] Documentación en más idiomas
- [ ] GitHub Action para build y push automático a GHCR/Docker Hub
- [ ] Soporte para `devcontainer.json` para abrir en GitHub Codespaces local

---

## 📄 Licencia

**MIT License** - Úsalo libremente en proyectos personales y comerciales.

Ver [LICENSE](LICENSE) para detalles.

---

## 🙏 Créditos y Recursos

- **[OpenCode](https://opencode.ai)** - Asistente IA para desarrollo
- **[code-server](https://github.com/coder/code-server)** - VS Code en el navegador
- **[Dokploy](https://dokploy.com)** - Plataforma de despliegue tipo Heroku self-hosted
- **[Coolify](https://coolify.io)** - Alternativa open source a Heroku/Vercel/Netlify
- **[Portainer](https://portainer.io)** - Gestión visual de Docker
- **[supervisord](http://supervisord.org)** - Gestor de procesos
- **Inspiración:** Tutorial original en [El Blog del Dev](https://elblogdeldev.es/opencode-vscode-docker-dokploy)

---

## 📞 Soporte

- **Issues:** [GitHub Issues](https://github.com/TU_USUARIO/opencode-browser-control/issues)
- **Discusiones:** [GitHub Discussions](https://github.com/TU_USUARIO/opencode-browser-control/discussions)

---

<div align="center">
  <strong>Hecho con ❤️ para desarrolladores que quieren código, no configuración</strong><br>
  <sub>Si te sirve, dale una ⭐ en GitHub</sub>
</div>