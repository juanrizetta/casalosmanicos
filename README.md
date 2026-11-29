# Casa Los Manicos - Sitio Web Estático

Este proyecto contiene una página web moderna y responsiva para un alojamiento turístico, junto con scripts de automatización para su despliegue en un VPS Ubuntu con Nginx.

## 🚀 Inicio Rápido

### 1. Preparación del VPS
El servidor accede al repositorio con una **deploy key** SSH de solo lectura (no se guarda ningún token en el VPS):

```bash
bash scripts/setup_vps.sh
```
> [!NOTE]
> La primera vez, el script genera la clave, la muestra y se detiene. Añádela en GitHub → repositorio → **Settings → Deploy keys** (sin marcar "Allow write access") y vuelve a ejecutar el script. Creará el usuario **juanri** con permisos de sudo y clonará el repositorio en su carpeta personal.

### 2. Despliegue de la Web
No hay que copiar nada: `/var/www/casalosmanicos.es` es un enlace a `public/`, así que basta con hacer `git pull` en el servidor.

## 📁 Estructura del Proyecto y Despliegue
- **Directorio de la App**: `/home/juanri/appl/casalosmanicos` (donde vive el código git).
- **Enlace Simbólico**: `/var/www/casalosmanicos.es` apunta directamente a la carpeta `public/` del repo para actualizaciones instantáneas.

## 📁 Estructura del Proyecto
- `public/`: Archivos de la página web (HTML, CSS, JS, Imágenes).
- `scripts/`: Scripts de administración del sistema.
- `assets/`: Imágenes de alta resolución generadas para el proyecto.

## 🔒 Certificado SSL (Automático)
El script `scripts/setup_vps.sh` gestiona la obtención del certificado SSL de forma automática a través de **Let's Encrypt**. 

Para que funcione correctamente:
1. **Configura tu Dominio**: Asegúrate de que el registro A de tu dominio (ej. `casalosmanicos.es`) apunte a la IP de tu VPS.
2. **Ejecuta el Script**: Al ejecutar `bash scripts/setup_vps.sh`, el sistema detectará el dominio, instalará Certbot y solicitará el certificado.
3. **Renovación**: La renovación es automática mediante el temporizador `certbot.timer` del sistema; un *deploy hook* recarga Nginx tras cada renovación.

## 🛠️ Operación y Mantenimiento
- **Idempotencia**: Puedes ejecutar el script de inicialización múltiples veces de forma segura; solo aplicará los cambios que falten.
- **Actualizar Imágenes**: Sustituye los archivos en `public/assets/` manteniendo los nombres o actualiza las rutas en `js/config.js`.
