# plurios-welcome

Página de bienvenida de **PluriOS**, empaquetada como un paquete Debian (`.deb`).

El paquete instala contenido HTML estático en `/usr/share/plurios/html/` para ser mostrado por `plurios-firefox-profiles` (u otro componente que presente la bienvenida del sistema).

## Contenido del proyecto

- `usr/share/plurios/html/index.html`: página de bienvenida.
- `usr/share/plurios/html/assets/`: recursos locales (logo oficial de PluriOS).
- `DEBIAN/control`: metadatos del paquete Debian.
- `scripts/build-package.sh`: lógica real de empaquetado (se ejecuta dentro del contenedor).
- `build` / `build.sh`: orquestador del build en contenedor (Docker/Podman).
- `Dockerfile`: imagen de construcción basada en Ubuntu 24.04.

## Requisitos

Para construir el paquete solo se necesita en el host:

- Docker o Podman configurado para uso sin `sudo` (rootless).
- Bash.
- Herramientas básicas del sistema (`find`, `cp`, `mv`, `mktemp`).

No es necesario instalar `dpkg-deb`, `fakeroot` ni dependencias de empaquetado en el host: el build se ejecuta dentro de la imagen.

## Construir el paquete

Desde la raíz del repositorio:

```bash
./build
# o
./build.sh
```

Selección explícita de motor:

```bash
./build.sh --engine podman
./build.sh --engine docker
```

El script:

1. Detecta Docker o Podman (funcionando sin root), o usa el motor indicado.
2. Construye la imagen `plurios-welcome-builder:ubuntu-24.04` desde `Dockerfile`.
3. Ejecuta el empaquetado dentro del contenedor (`--network=none`).
4. Valida y exporta el artefacto final a la **raíz del repositorio (host)**.

Artefacto generado (ejemplo):

```text
./plurios-welcome_0.0.4_all.deb
```

El `.deb` queda en la raíz del proyecto para que sea fácil de localizar por herramientas y flujos que buscan paquetes en ese directorio.

## Uso con Docker o Podman

Comprobación manual:

```bash
podman info
# o
docker info
```

Si usas Podman rootless, el script usa `--userns=keep-id` para mantener permisos correctos en el directorio de salida.

## Validar el paquete

```bash
dpkg-deb --info ./plurios-welcome_0.0.4_all.deb
dpkg-deb --contents ./plurios-welcome_0.0.4_all.deb
# o
./scripts/validate.sh
```

## Instalar

```bash
sudo apt install ./plurios-welcome_0.0.4_all.deb
```

O con `dpkg`:

```bash
sudo dpkg -i ./plurios-welcome_0.0.4_all.deb
```

## Desinstalar

```bash
sudo apt remove plurios-welcome
```

O con `dpkg`:

```bash
sudo dpkg -r plurios-welcome
```

## Verificación rápida

Después de instalar:

```bash
test -f /usr/share/plurios/html/index.html && echo OK
```

La página puede abrirse localmente con un navegador:

```bash
xdg-open /usr/share/plurios/html/index.html
```

## Notas de diseño

- Página estática, sin dependencias externas ni CDN.
- Tipografía del sistema para funcionar sin conexión.
- Diseño responsive (móvil, tablet y escritorio).
- Identidad visual alineada con el sitio oficial de PluriOS (logo y color de acento azul `#007BFF`).
- Animaciones/transiciones discretas con respeto a `prefers-reduced-motion`.
- Mejoras de accesibilidad: estructura semántica, enlace de salto, foco visible y soporte de movimiento reducido.

## Limitaciones conocidas

- El proyecto no incluye pruebas automatizadas de UI; la validación se realiza por build, inspección del paquete, instalación y revisión manual/estática.
- La construcción de la imagen requiere acceso a red para descargar paquetes base de Ubuntu 24.04 la primera vez (o cuando la caché no esté disponible).
- La ejecución del empaquetado dentro del contenedor usa `--network=none`.
