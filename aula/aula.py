#!/usr/bin/env python3
"""Comprobaciones para las prácticas de CRB SecureOS."""
import argparse
import hashlib
import socket
import ssl
import stat
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path


def comprobar_envio():
    referencia = Path("huella-aprobada.txt").read_text().split()[0]
    respuesta = input("¿Cuál es el envío aprobado, A o B? ").strip().lower()
    if respuesta not in ("a", "b"):
        print("Elige A o B después de comparar las dos huellas.")
        return False
    archivo = Path(f"envio-{respuesta}.txt")
    coincide = hashlib.sha256(archivo.read_bytes()).hexdigest() == referencia
    print("Correcto. La copia conserva la huella aprobada." if coincide
          else "Esa copia difiere. Compara su SHA-256 con la referencia.")
    return coincide


def comprobar_permisos():
    nota = Path("mi-nota.txt")
    if nota.is_symlink() or not nota.is_file():
        print("Crea mi-nota.txt como indica el segundo reto.")
        return False
    modo = stat.S_IMODE(nota.stat().st_mode)
    print(f"Modo actual: {modo:03o}. Objetivo: 600.")
    if modo == 0o600:
        print("Correcto. El dueño puede leer y escribir. Grupo y otros no tienen permisos.")
    return modo == 0o600


def comprobar_registro():
    equipo = input("¿Qué equipo quedó sin recuperarse? ").strip().casefold()
    hora = input("¿A qué hora registró su último éxito (HH:MM)? ").strip()
    acierto = equipo == "norte" and hora == "01:10"
    print("Correcto. Después del fallo de espacio no hay otro éxito de norte."
          if acierto else "Filtra por equipo y compara el orden de los eventos.")
    return acierto


def certificado():
    host = "www.debian.org"
    contexto = ssl.create_default_context()
    with socket.create_connection((host, 443), timeout=15) as conexion:
        with contexto.wrap_socket(conexion, server_hostname=host) as tls:
            cert = tls.getpeercert()
            emisor = dict(par for grupo in cert["issuer"] for par in grupo)
            print(f"Sitio verificado: {host}")
            print(f"Emisor: {emisor.get('commonName', emisor.get('organizationName'))}")
            print(f"Caduca: {cert['notAfter']}")
            print(f"Protocolo negociado: {tls.version()}")
    return True


def verificar_firma(archivo):
    llavero = "/usr/share/keyrings/debian-archive-keyring.gpg"
    resultado = subprocess.run(
        ["gpg", "--batch", "--no-options", "--homedir", str(archivo.parent),
         "--no-auto-key-retrieve", "--no-default-keyring", "--keyring", llavero,
         "--trust-model", "always", "--status-fd", "1", "--verify", str(archivo)],
        capture_output=True, text=True, check=False,
    )
    estados = {linea.split()[1] for linea in resultado.stdout.splitlines()
               if linea.startswith("[GNUPG:] ") and len(linea.split()) > 1}
    return resultado.returncode, estados


def firma():
    url = "https://deb.debian.org/debian/dists/trixie/InRelease"
    with urllib.request.urlopen(url, timeout=20) as respuesta:
        datos = respuesta.read(4_000_001)
    if len(datos) > 4_000_000 or b"Origin: Debian" not in datos:
        print("El índice recibido no tiene el formato esperado.")
        return False
    with tempfile.TemporaryDirectory() as carpeta:
        original = Path(carpeta, "InRelease")
        original.write_bytes(datos)
        codigo, estados = verificar_firma(original)
        if codigo != 0 or "VALIDSIG" not in estados:
            print("No se validó el original. Revisa el llavero oficial y el reloj.")
            return False
        print("1. Firma original válida según el llavero de Debian.")
        copia = Path(carpeta, "InRelease-modificado")
        copia.write_bytes(datos.replace(b"Origin: Debian", b"Origin: Xebian", 1))
        codigo, estados = verificar_firma(copia)
        if codigo == 0 or "BADSIG" not in estados:
            print("La prueba modificada no produjo el rechazo esperado.")
            return False
        print("2. Copia modificada rechazada. La firma detectó el cambio.")
    return True


def main():
    analizador = argparse.ArgumentParser(description=__doc__)
    modos = analizador.add_subparsers(dest="modo", required=True)
    retos = {"envio": comprobar_envio, "permisos": comprobar_permisos,
             "registro": comprobar_registro}
    modos.add_parser("comprobar").add_argument("reto", choices=retos)
    modos.add_parser("certificado")
    modos.add_parser("firma")
    args = analizador.parse_args()
    try:
        if args.modo == "comprobar":
            return retos[args.reto]()
        return certificado() if args.modo == "certificado" else firma()
    except (OSError, ValueError, EOFError) as error:
        print(f"No se pudo completar el reto: {error}", file=sys.stderr)
        return False


if __name__ == "__main__":
    sys.exit(0 if main() else 1)
