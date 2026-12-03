"""Pictogramas del catálogo y selección visual con el teclado."""
import os
import shutil
import subprocess
from pathlib import Path

DATA = Path("/usr/share/crb-centro")
SIMBOLOS = {}
for line in (DATA / "pictogramas.tsv").read_text().splitlines():
    pkg, pictograma, fallback = line.split("\t")
    SIMBOLOS[pkg] = (pictograma, fallback)


def selector_disponible():
    return bool(os.getenv("DISPLAY") and shutil.which("rofi"))


def elegir_por_iconos(filas, instaladas):
    if not filas:
        return set()
    items = []
    for pkg, name, _, _ in filas:
        label = name + ("  ·  Instalada" if pkg in instaladas else "")
        items.append(label + "\0icon\x1f" + str(DATA / "iconos" / (pkg + ".png")))
    args = ["rofi", "-no-config", "-dmenu", "-i", "-multi-select", "-format", "i",
            "-show-icons", "-p", "Aplicaciones", "-mesg", "Mayús + Enter marca varias    ·    Enter acepta    ·    Esc vuelve",
            "-theme-str", """
        * { font: "DejaVu Sans 11"; background-color: transparent; text-color: #eaf1ff; }
        window { width: 74%; location: center; anchor: center; background-color: #101424;
                 border: 1px; border-color: #495575; border-radius: 12px; }
        mainbox { padding: 16px; spacing: 8px; children: [ inputbar, message, listview ]; }
        inputbar { background-color: #20283d; padding: 10px; spacing: 12px; children: [prompt, entry]; }
        prompt { text-color: #83e4c1; } entry { placeholder: "Buscar una aplicación"; }
        message { padding: 5px; } textbox { text-color: #bdc7df; }
        listview { columns: 2; lines: 6; spacing: 2px; }
        element { padding: 5px; spacing: 8px; border-radius: 4px; }
        element-icon { size: 30px; } element-text { vertical-align: 0.5; text-color: inherit; }
        element selected { background-color: #344568; }
        element alternate active, element normal active, element selected active { background-color: #405b52; }
        @media (max-width: 800) { window { width: 92%; } listview { columns: 1; lines: 6; } }
        @media (max-height: 540) { listview { lines: 4; } }
        """]
    result = subprocess.run(args, input="\n".join(items)+"\n", text=True, capture_output=True)
    if result.returncode:
        return set()
    return {filas[int(i)][0] for i in result.stdout.splitlines()
            if i.isdecimal() and int(i) < len(filas)}
