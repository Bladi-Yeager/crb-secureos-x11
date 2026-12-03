# CRB SecureOS 1.3 · i3
Edición B de la distribución de Sistemas Operativos. Utiliza Debian 13 para amd64 y i3 sobre X11. Incluye KeyFox, el centro de aplicaciones y un entorno PHP con MariaDB y PostgreSQL.
## Construir la ISO
En Debian 13, con conexión a Internet y espacio de trabajo en un sistema de archivos Linux:
```sh
sudo ./build.sh "$HOME/salida-crb"
cd "$HOME/salida-crb"
sha256sum -c CRB-SecureOS-1.3-B-X11-amd64.iso.sha256
```
La suma del repositorio corresponde al medio original de entrega. Cada construcción guarda su propia suma junto a la ISO.
## Probar el escritorio
Windows + Enter abre KeyFox. Windows + A abre el catálogo. Desde una terminal, `crb-verificar` comprueba los servicios web.
[Servicios en disco](Pruebas/servicios.png) · [Persistencia tras reiniciar](Pruebas/persistencia.png)
## Documentación
[Manual técnico compartido por ambas ediciones](README.tex) · [Guía de uso](LEEME.txt)
