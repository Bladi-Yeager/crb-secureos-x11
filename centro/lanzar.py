#!/usr/bin/python3
"""Lanzamiento como usuario de las aplicaciones del catálogo."""
import os
from pathlib import Path
import shutil
import subprocess
import sys

# Para las herramientas que esperan un archivo o una expresión, la primera
# pantalla presenta la ayuda real del programa y vuelve al centro con Q.
PROGRAMAS = {
    "firefox-esr": ("Ventana", ["firefox-esr"]),
    "google-chrome-stable": ("Ventana", ["google-chrome-stable"]),
    "chromium": ("Ventana", ["chromium"]),
    "thunderbird": ("Ventana", ["thunderbird"]),
    "libreoffice-writer": ("Ventana", ["libreoffice", "--writer"]),
    "libreoffice-calc": ("Ventana", ["libreoffice", "--calc"]),
    "libreoffice-impress": ("Ventana", ["libreoffice", "--impress"]),
    "evince": ("Ventana", ["evince"]),
    "vlc": ("Ventana", ["vlc"]),
    "gimp": ("Ventana", ["gimp"]),
    "inkscape": ("Ventana", ["inkscape"]),
    "audacity": ("Ventana", ["audacity"]),
    "git": ("Ayuda", ["git", "--help"]),
    "geany": ("Ventana", ["geany"]),
    "jq": ("Ayuda", ["jq", "--help"]),
    "shellcheck": ("Ayuda", ["shellcheck", "--help"]),
    "tree": ("Listado", ["tree", "-L", "1", "--dirsfirst"]),
    "htop": ("Terminal", ["htop"]),
    "ripgrep": ("Ayuda", ["rg", "--help"]),
    "thunar": ("Ventana", ["thunar"]),
    "keepassxc": ("Ventana", ["keepassxc"]),
    "gnupg": ("Ayuda", ["gpg", "--help"]),
    "mat2": ("Ayuda", ["mat2", "--help"]),
    "gnome-disk-utility": ("Ventana", ["gnome-disks"]),
    "ncdu": ("Terminal", ["ncdu", "-r", "-x", "."]),
    "tmux": ("Terminal", ["tmux"]),
}

def con_escritorio():
    return bool(os.getenv("DISPLAY") or os.getenv("WAYLAND_DISPLAY"))

def terminal():
    if os.getenv("WAYLAND_DISPLAY") and shutil.which("foot"):
        return ["foot", "-e"]
    for nombre in ("terminal-crb", "x-terminal-emulator", "xterm"):
        if shutil.which(nombre):
            return [nombre, "-e"]
    raise FileNotFoundError("Falta un emulador de terminal.")

def ejecutar_en_terminal(paquete):
    tipo, comando = PROGRAMAS[paquete]
    if tipo == "Terminal":
        return subprocess.run(comando).returncode
    if tipo not in ("Listado", "Ayuda"):
        raise ValueError("Esta aplicación utiliza una ventana.")
    with subprocess.Popen(comando, stdout=subprocess.PIPE, stderr=subprocess.STDOUT) as programa:
        try:
            return subprocess.run(["less", "-R"], stdin=programa.stdout).returncode
        finally:
            programa.stdout.close()

def abrir(paquete):
    tipo, comando = PROGRAMAS[paquete]
    if not shutil.which(comando[0]):
        raise FileNotFoundError(f"No se encuentra el comando {comando[0]}.")
    if not con_escritorio():
        if tipo == "Ventana":
            raise OSError("Necesita una sesión con ventanas.")
        codigo = ejecutar_en_terminal(paquete)
        if codigo:
            raise OSError(f"El programa terminó con código {codigo}.")
        return "Completada"
    if tipo != "Ventana":
        comando = [*terminal(), sys.executable, str(Path(__file__).resolve()), paquete]
    subprocess.Popen(comando, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                     stderr=subprocess.DEVNULL, start_new_session=True)
    return "Solicitada"

if __name__ == "__main__":
    if len(sys.argv) != 2 or sys.argv[1] not in PROGRAMAS:
        sys.exit("Selecciona un programa desde el Centro de aplicaciones CRB.")
    try:
        sys.exit(ejecutar_en_terminal(sys.argv[1]))
    except (OSError, ValueError) as error:
        sys.exit(str(error))
