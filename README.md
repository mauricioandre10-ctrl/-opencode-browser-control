# 🚀 OpenCode Browser Control

> **Tu entorno de desarrollo completo en la nube:** VS Code en el navegador + Asistente IA (OpenCode) + Preview en vivo, todo en un solo contenedor Docker.

[![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?logo=docker&logoColor=white)](https://docker.com)
[![OpenCode](https://img.shields.io/badge/OpenCode-AI%20Assistant-6366F1)](https://opencode.ai)
[![code-server](https://img.shields.io/badge/code--server-VS%20Code%20Web-007ACC?logo=visual-studio-code&logoColor=white)](https://github.com/coder/code-server)
[![Dokploy](https://img.shields.io/badge/Dokploy-Deploy-FF6B35)](https://dokploy.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📖 Tabla de Contenidos

- [¿Qué es esto?](#-qué-es-esto)
- [Arquitectura](#-arquitectura)
- [Requisitos Previos](#-requisitos-previos)
- [Inicio Rápido (Local)](#-inicio-rápido-local)
- [Despliegue en Producción con Dokploy](#-despliegue-en-producción-con-dokploy)
- [Variables de Entorno](#-variables-de-entorno)
- [Configuración de Next.js / Vite para Preview](#-configuración-de-nextjs--vite-para-preview)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Troubleshooting](#-troubleshooting)
- [Seguridad](#-seguridad)
- [Contribuir](#-contribuir)
- [Licencia](#-licencia)

---

## 🎯 ¿Qué es esto?

**OpenCode Browser Control** es una imagen Docker todo-en-uno que te da:

| Servicio | Puerto | Descripción |
|----------|--------|-------------|
| **OpenCode Server** | 4096 | API de IA para generar/editar código, chatear con tu codebase |
| **code-server** | 8080 | VS Code completo corriendo en tu navegador |
| **Preview** | 3000 | Tu app (Next.js, Vite, Astro, etc.) en vivo con Hot Reload |

**¿Por qué usarlo?**
- 🌐 **Desarrolla desde cualquier dispositivo** (tablet, Chromebook, PC ajena)
- ☁️ **Entorno persistente 24/7** en tu VPS/servidor
- 🤖 **IA integrada** (OpenCode) sin salir del editor
- ⚡ **Preview instantáneo** con Hot Reload real
- 🔒 **Tus datos, tu servidor** - nada en la nube de terceros
- 💰 **Más barato que Codespaces** - solo pagas tu VPS

---

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                    CONTENEDOR DOCKER                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │  OpenCode    │  │ code-server  │  │  Tu App      │       │
│  │  Server      │  │  (VS Code)   │  │  (Next.js,   │       │
│  │  :4096       │  │  :8080       │  │   Vite, etc) │       │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘       │
│         │                 │                 │                │
│         └─────────────────┼─────────────────┘                │
│                           ▼                                  │
│              ┌────────────────────────┐                      │
│              │      supervisord       │                      │
│              │   (Gestor de procesos) │                      │
│              └───────────┬────────────┘                      │
│                          │                                    │
│              ┌──────────▼──────────┐                          │
│              │  VOLUMEN PERSISTENTE │                          │
│              │  /home/opencode      │                          │
│              │  - Proyectos         │                          │
│              │  - Config VS Code    │                          │
│              │  - Extensiones       │                          │
│              │  - Chats OpenCode    │                          │
│              └──────────────────────┘                          │
└─────────────────────────────────────────────────────────────┘
                           │
              ┌────────────┼────────────┐
              ▼            ▼            ▼
         ┌────────┐  ┌──────────┐ ┌──────────┐
         │OpenCode│  │  VS Code │ │ Preview  │
         │ Client │  │  Web UI  │ │  App     │
         └────────┘  └──────────┘ └──────────┘
```

**Persistencia total:** Solo necesitas un volumen Docker montado en `/home/opencode`. Tus proyectos, extensiones de VS Code, configuración y el historial de chats de OpenCode sobreviven a reinicios, actualizaciones y redeploys.

---

## ✅ Requisitos Previos

### Para Desarrollo Local
- **Docker** ≥ 24.0 (`docker --version`)
- **Docker Compose** ≥ 2.0 (`docker compose version`)
- **Git** para clonar el repo
- (Opcional) **Make** para usar los comandos del Makefile

### Para Producción (Dokploy)
- **VPS/Cloud Server** (mín. 2 GB RAM, 2 vCPU, 20 GB disco)
  - Recomendado: 4 GB RAM, 4 vCPU para proyectos medianos
- **Dominio propio** con acceso a DNS (para SSL automático)
- **Dokploy** instalado en tu servidor
  - `curl -sSL https://dokploy.com/install.sh | sh`
- **GitHub/GitLab/Bitbucket** para conectar el repositorio

---

## 🏃 Inicio Rápido (Local)

### 1. Clona el repositorio
```bash
git clone https://github.com/mauricioandre10-ctrl/opencode-browser-control.git
cd opencode-browser-control
```

### 2. Copia y configura las variables de entorno
```bash
cp .env.example .env
# Edita .env con TUS valores reales (ver sección Variables de Entorno)
nano .env
```

### 3. Construye y levanta el stack
```bash
docker compose up -d --build
```

### 4. Accede a los servicios
| Servicio | URL Local | Credenciales |
|----------|-----------|--------------|
| **VS Code Web** | http://localhost:8080 | Password: `$VSCODE_PASSWORD` |
| **OpenCode API** | http://localhost:4096 | User: `$OPENCODE_SERVER_USERNAME` / Pass: `$OPENCODE_SERVER_PASSWORD` |
| **Preview App** | http://localhost:3000 | (Tu app corriendo en VS Code) |

### 5. Empieza a desarrollar
1. Abre **VS Code Web** en `localhost:8080`
2. Abre una terminal (`Ctrl+\``)
3. Clona tu proyecto o crea uno nuevo en `~/projects`
4. Ejecuta `npm run dev` (o `pnpm dev`, `yarn dev`)
5. Abre **Preview** en `localhost:3000` → ¡Hot Reload funcionando!

---

## 🚀 Despliegue en Producción con Dokploy

> **Recomendado:** Usa Dokploy para gestión de SSL, dominios, volúmenes y actualizaciones automáticas.

### Paso 1: Prepara tu repositorio en GitHub

```bash
# En tu máquina local
cd opencode-browser-control
git init
git add .
git commit -m "feat: initial commit - OpenCode Browser Control stack"
git branch -M main
git remote add origin https://github.com/mauricioandre10-ctrl/TU_REPO.git
git push -u origin main
```

### Paso 2: En Dokploy, crea un nuevo servicio

1. **Dashboard Dokploy** → **Services** → **Create Service**
2. **Tipo:** `Docker Image` (Build from repository)
3. **Repositorio:** Conecta tu GitHub → Selecciona `opencode-browser-control`
4. **Branch:** `main`
5. **Build Context:** `/` (raíz del repo)
6. **Dockerfile:** `Dockerfile` (auto-detectado)

### Paso 3: Configura Variables de Entorno

En la pestaña **Environment Variables** del servicio, añade:

| Variable | Valor | Descripción |
|----------|-------|-------------|
| `OPENCODE_SERVER_USERNAME` | `tu_usuario` | Usuario para OpenCode API |
| `OPENCODE_SERVER_PASSWORD` | `password_seguro_123!` | **Genera uno seguro:** `openssl rand -base64 32` |
| `VSCODE_PASSWORD` | `otro_password_seguro_456!` | **DIFERENTE al anterior** |
| `TZ` | `Europe/Madrid` | Tu zona horaria |

> ⚠️ **NUNCA** uses los valores de `.env.example` en producción. Son solo ejemplos.

### Paso 4: Crea Volumen Persistente

1. **Volumes** → **Create Volume**
2. **Name:** `opencode-home`
3. En el servicio → **Volumes** → **Add Volume**
   - **Source:** `opencode-home` (el volume creado)
   - **Target:** `/home/opencode`

### Paso 5: Configura Dominios (Ingress)

En el servicio → **Domains** → **Add Domain** (x3):

| Dominio | Puerto | Servicio |
|---------|--------|----------|
| `opencode.tudominio.com` | 4096 | OpenCode Server |
| `vscode.tudominio.com` | 8080 | code-server (VS Code) |
| `preview.tudominio.com` | 3000 | Preview de tu app |

Dokploy configurará **SSL automático (Let's Encrypt)** y redirección HTTP→HTTPS.

### Paso 6: Despliega

1. **Deploy** → **Deploy Now**
2. Espera a que termine el build (primer deploy: ~3-5 min)
3. ¡Listo! Accede a tus dominios configurados.

### Actualizaciones Automáticas

Dokploy puede hacer **auto-deploy** en cada push a `main`:
- Service → **Settings** → **Auto Deploy** → **Enabled**
- O configura un **Webhook** en GitHub → Settings → Webhooks → Add webhook → URL de Dokploy

---

## 🔐 Variables de Entorno

### Obligatorias (Producción)

| Variable | Descripción | Ejemplo Seguro |
|----------|-------------|----------------|
| `OPENCODE_SERVER_USERNAME` | Usuario API OpenCode | `miusuario` |
| `OPENCODE_SERVER_PASSWORD` | Password API OpenCode (mín 16 chars) | `K9#mP2$xL5@vB8!w` |
| `VSCODE_PASSWORD` | Password VS Code Web + sudo (mín 16 chars) | `Q4$nR7&zT1*eY3@u` |

### Opcionales

| Variable | Default | Descripción |
|----------|---------|-------------|
| `TZ` | `UTC` | Zona horaria (ej. `Europe/Madrid`, `America/Mexico_City`) |
| `BASE_DOMAIN` | - | Dominio base para referencia en docs |

### Cómo generar passwords seguros

```bash
# Linux/macOS - 32 chars, base64
openssl rand -base64 32

# Linux/macOS - alfanumérico + símbolos, 32 chars
tr -dc 'A-Za-z0-9!@#$%^&*()_+' < /dev/urandom | head -c 32; echo

# Windows PowerShell
[System.Web.Security.Membership]::GeneratePassword(32, 4)

# Verificar entropía (debe ser > 128 bits)
# https://bitwarden.com/password-generator/
```

> 📝 Ver `.env.example` para documentación completa de todas las variables.

---

## ⚙️ Configuración de Next.js / Vite para Preview

Para que el **Hot Reload** funcione desde VS Code Web → Preview, tu app debe permitir el origen del preview.

### Next.js (v14+)

Crea/edita `next.config.js` en **TU PROYECTO** (no en este repo):

```javascript
// next.config.js
/** @type {import('next').NextConfig} */
const nextConfig = {
  // IMPORTANTE: Permitir tu dominio de preview para Hot Reload
  allowedDevOrigins: [
    'preview.tudominio.com',    // Tu dominio real en Dokploy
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
    port: 3000,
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
  devToolbar: { enabled: false }, // Opcional: quita toolbar en preview
  server: {
    host: true,
    port: 3000,
    allowedHosts: ['preview.tudominio.com', 'localhost'],
  },
});
```

### ¿Por qué es necesario?

Sin `allowedDevOrigins` (Next.js) o `allowedHosts` + `hmr.host` (Vite), el navegador bloquea la conexión WebSocket de Hot Reload por políticas **CORS/CSRF** al detectar que el origen (VS Code Web en `vscode.tudominio.com`) difiere del preview (`preview.tudominio.com`).

---

## 📁 Estructura del Proyecto

```
opencode-browser-control/
├── Dockerfile                    # Imagen base Ubuntu 22.04 + Node 22 + OpenCode + code-server
├── supervisord.conf              # Configuración de supervisord (gestor de procesos)
├── entrypoint.sh                 # Script de inicio del contenedor
├── docker-compose.yml            # Para desarrollo local (NO producción)
├── .env.example                  # Plantilla de variables de entorno (SIN secretos reales)
├── .gitignore                    # Archivos a ignorar en Git
├── next.config.js.example        # Ejemplo config Next.js para preview
├── README.md                     # Esta documentación
└── LICENSE                       # Licencia MIT
```

### Archivos clave explicados

| Archivo | Propósito |
|---------|-----------|
| `Dockerfile` | Define la imagen: Ubuntu base, instala Node.js 22, OpenCode, code-server, crea usuario `opencode`, configura supervisord |
| `supervisord.conf` | Mantiene vivos `opencode server` (puerto 4096) y `code-server` (puerto 8080) con restart automático |
| `entrypoint.sh` | Se ejecuta al iniciar: configura passwords desde ENV, crea directorios, lanza supervisord |
| `docker-compose.yml` | Orquestación local con bind mounts para desarrollo rápido |

---

## 🔧 Troubleshooting

### El preview no carga / muestra error de conexión

| Causa | Solución |
|-------|----------|
| `npm run dev` no está corriendo | En VS Code Web: terminal → `cd projects/tu-proyecto` → `npm run dev` |
| Dominio preview no en Dokploy | Añade `preview.tudominio.com` → Puerto 3000 en Domains del servicio |
| `allowedDevOrigins` faltante | Añade tu dominio en `next.config.js` de TU proyecto (ver sección arriba) |
| Puerto 3000 ocupado | Cambia puerto en `docker-compose.yml` y configura Dokploy al nuevo puerto |

### VS Code Web pide password pero no funciona

1. Verifica que `VSCODE_PASSWORD` esté definido en variables de entorno del servicio Dokploy
2. Revisa logs: `docker logs <container> | grep code-server`
3. Reinicia el servicio en Dokploy tras cambiar variables

### OpenCode Server no responde / 401 Unauthorized

1. Verifica `OPENCODE_SERVER_USERNAME` y `OPENCODE_SERVER_PASSWORD` en ENV
2. En VS Code Web, configura la extensión OpenCode con esas credenciales
3. Prueba API directo: `curl -u user:pass https://opencode.tudominio.com/health`

### Permisos de archivos en proyectos

```bash
# Si tienes problemas de permisos al editar archivos desde VS Code Web:
# En la terminal de VS Code Web:
sudo chown -R opencode:opencode /home/opencode/projects
```

### Ver logs en producción (Dokploy)

- Dokploy Dashboard → Service → **Logs**
- O en servidor: `docker logs -f <service-name>`

### Healthcheck falla

El healthcheck verifica `http://localhost:4096/health`. Si falla:
1. OpenCode Server no inició → Revisa logs de `opencode` en supervisord
2. Puerto 4096 no expuesto → Verifica `EXPOSE 4096` en Dockerfile y puertos en Dokploy

---

## 🔒 Seguridad

### Buenas prácticas implementadas

- ✅ **Usuario no-root** (`opencode` UID 1000) dentro del contenedor
- ✅ **Passwords via variables de entorno** (nunca hardcodeados)
- ✅ **SSL/TLS automático** via Dokploy (Let's Encrypt)
- ✅ **Autenticación obligatoria** en code-server y OpenCode Server
- ✅ **Volúmenes aislados** por servicio/usuario
- ✅ **Supervisord** sin privilegios root

### Tu responsabilidad

- 🔐 **Genera passwords únicos y fuertes** para cada despliegue
- 🔐 **Nunca compartas** `.env` real ni lo subas a Git
- 🔐 **Rotación periódica** de credenciales (cada 90 días)
- 🔐 **Firewall:** Solo expón puertos 80/443 (Dokploy maneja el resto)
- 🔐 **Actualizaciones:** Reconstruye la imagen mensualmente para parches de seguridad
- 🔐 **Backups:** Configura snapshots del volumen `opencode-home`

### Endpoints expuestos

| Puerto | Servicio | Autenticación | Notas |
|--------|----------|---------------|-------|
| 4096 | OpenCode Server | Basic Auth (user/pass) | Solo vía dominio HTTPS |
| 8080 | code-server | Password | Solo vía dominio HTTPS |
| 3000 | Preview App | Según tu app | Solo vía dominio HTTPS |

---

## 🤝 Contribuir

¡Las contribuciones son bienvenidas!

1. Fork el repo
2. Crea tu rama: `git checkout -b feature/mi-mejora`
3. Commit: `git commit -m 'feat: mi mejora'`
4. Push: `git push origin feature/mi-mejora`
5. Abre un **Pull Request**

### Ideas para contribuir

- [ ] Soporte multi-arquitectura (ARM64/AMD64) en Dockerfile
- [ ] Healthcheck más robusto para code-server
- [ ] Script de backup/restauración del volumen
- [ ] Integración con OAuth (GitHub, Google) para code-server
- [ ] Plantillas de proyectos starter (Next.js, Astro, React, Vue)
- [ ] Documentación en más idiomas

---

## 📄 Licencia

**MIT License** - Úsalo libremente en proyectos personales y comerciales.

Ver [LICENSE](LICENSE) para detalles.

---

## 🙏 Créditos y Recursos

- **[OpenCode](https://opencode.ai)** - Asistente IA para desarrollo
- **[code-server](https://github.com/coder/code-server)** - VS Code en el navegador
- **[Dokploy](https://dokploy.com)** - Plataforma de despliegue tipo Heroku self-hosted
- **[supervisord](http://supervisord.org)** - Gestor de procesos
- **Inspiración:** Tutorial original en [El Blog del Dev](https://elblogdeldev.es/opencode-vscode-docker-dokploy)

---

## 📞 Soporte

- **Issues:** [GitHub Issues](https://github.com/mauricioandre10-ctrl/opencode-browser-control/issues)
- **Discusiones:** [GitHub Discussions](https://github.com/mauricioandre10-ctrl/opencode-browser-control/discussions)
- **Blog:** [El Blog del Dev](https://elblogdeldev.es)

---

<div align="center">
  <strong>Hecho con ❤️ para desarrolladores que quieren código, no configuración</strong><br>
  <sub>Si te sirve, dale una ⭐ en GitHub</sub>
</div>