# CRB SecureOS 1.3 · i3
Edición B de la distribución de Sistemas Operativos. Utiliza Debian 13 para amd64 y i3 sobre X11. Incluye KeyFox, el centro de aplicaciones y un entorno PHP con MariaDB y PostgreSQL.
## Descargar para laptop o VirtualBox

[**Descargar la ISO de CRB SecureOS con i3 (1,30 GB)**](https://github.com/Bladi-Yeager/crb-secureos-x11/releases/download/v1.3-i3-instalar/CRB-SecureOS-1.3-i3-Instalar-amd64.iso)

Para arrancar en una laptop de 64 bits, graba la ISO en una memoria USB de arranque y selecciona esa USB en el menú de arranque del equipo.

En VirtualBox, crea una máquina de tipo **Debian (64-bit)** y selecciona el archivo descargado como imagen ISO. Si aparece la instalación desatendida, omítela. Inicia la máquina y elige la primera opción de arranque para probar CRB en modo live.

En el escritorio live, haz clic en **Instalar CRB SecureOS** o pulsa **Windows + Mayús + I** para abrir Calamares. El asistente te mostrará el disco de destino y el resumen antes de aplicar cambios. La opción **Borrar disco** elimina los datos del disco seleccionado.

[Ver el botón en el escritorio](Pruebas/instalar.png) · [Ver el menú Inicio](Pruebas/inicio.png) · [Comprobar la descarga con SHA-256](https://github.com/Bladi-Yeager/crb-secureos-x11/releases/download/v1.3-i3-instalar/CRB-SecureOS-1.3-i3-Instalar-amd64.iso.sha256)

## Construir la ISO
En Debian 13, con conexión a Internet y espacio de trabajo en un sistema de archivos Linux:
```sh
sudo ./build.sh "$HOME/salida-crb"
cd "$HOME/salida-crb"
sha256sum -c CRB-SecureOS-1.3-B-X11-amd64.iso.sha256
```
La suma del repositorio corresponde al medio original de entrega. Cada construcción guarda su propia suma junto a la ISO.
## Probar el escritorio
Pulsa Windows y escribe **ajustes** o **instalar** en el menú centrado sobre la barra inferior. Usa las flechas para elegir, Enter para abrir y Esc para cerrar. Windows + D también abre Inicio. Busca **Sonido de KeyFox** para activar el tono opcional.

Mantén **Alt** y pulsa **Tab** para recorrer las ventanas. Suelta **Alt** para ir a la elegida. **Mayús + Tab** retrocede mientras mantienes Alt.

Al entrar en i3 se oye «Bienvenido, hacker». El saludo se reproduce desde un WAV incluido en la ISO. En VirtualBox, habilita la salida de audio de la máquina.

Windows + Enter abre KeyFox. Windows + A abre el catálogo. Desde una terminal, `crb-verificar` comprueba los servicios web.
[Servicios en disco](Pruebas/servicios.png) · [Persistencia tras reiniciar](Pruebas/persistencia.png)
## Documentación
[Manual técnico compartido por ambas ediciones](README.tex) · [Guía de uso](LEEME.txt)

Windows + P abre el panel de control con RAM, CPU, disco y tiempo encendido.
Windows + E abre Archivos CRB. Usa las flechas y Enter para leer un archivo,
la flecha izquierda para subir de carpeta y el punto para ver archivos ocultos.
En el centro, V abre las aplicaciones con iconos grandes; Shift + Enter marca
varias. Enter vuelve al centro para revisar el lote. Q cierra el panel o el visor.
El puntero se oculta al entrar en i3. El cursor de escritura sigue visible.
