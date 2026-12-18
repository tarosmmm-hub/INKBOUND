#!/usr/bin/env python3
"""Divide los dibujos de Nib v4 (documento "El Reino Plegado") en piezas para el rig de Godot.

Toma los cuadros "quieto" de cada orientación (abajo, arriba, derecha) y separa sus
elementos en piezas: sombra, cinta, pierna trasera/delantera, capa y cabeza. De los cuadros
"carga", "suelta" y "remate" extrae solo el brazo (lo que no existe en "quieto").

Todas las piezas conservan el mismo viewBox, así que en Godot se apilan alineadas.
Pivote común: los pies de Nib, en (200, 436) del sistema de coordenadas del dibujo.

Uso: python3 -I tools/art/build_nib_rig.py art_source/reino_plegado/raw/15_nib_v4_lanzando assets/characters/nib
"""
from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path

NS = "{http://www.w3.org/2000/svg}"
ET.register_namespace("", "http://www.w3.org/2000/svg")

# Índices de elementos (sin <defs>) del cuadro "quieto" de cada orientación.
SPEC: dict[str, dict] = {
    "down": {
        "files": ["02_nib_lanza_hacia_abajo_quieto", "03_nib_lanza_hacia_abajo_carga",
                  "04_nib_lanza_hacia_abajo_suelta", "05_nib_lanza_hacia_abajo_remate"],
        "parts": {"shadow": [1], "ribbon": [2], "leg_back": [3, 4, 5, 6, 11],
                  "leg_front": [7, 8, 9, 10, 12], "cape": list(range(13, 22)),
                  "head": list(range(22, 36))},
    },
    "up": {
        "files": ["06_nib_lanza_hacia_arriba_quieto", "07_nib_lanza_hacia_arriba_carga",
                  "08_nib_lanza_hacia_arriba_suelta", "09_nib_lanza_hacia_arriba_remate"],
        "parts": {"shadow": [1], "leg_back": [2, 3, 4, 5, 10], "leg_front": [6, 7, 8, 9, 11],
                  "cape": list(range(12, 17)), "ribbon": [17], "head": list(range(18, 24))},
    },
    "side": {
        "files": ["10_nib_lanza_hacia_derecha_quieto", "11_nib_lanza_hacia_derecha_carga",
                  "12_nib_lanza_hacia_derecha_suelta", "13_nib_lanza_hacia_derecha_remate"],
        "parts": {"shadow": [1], "ribbon": [2], "leg_back": [3, 4, 5, 6, 11],
                  "leg_front": [7, 8, 9, 10, 12], "cape": list(range(13, 18)),
                  "head": list(range(18, 30))},
    },
}
THROW_FRAMES = ["carga", "suelta", "remate"]
SIZE = 470  # unidades del viewBox; 1 unidad = 1 px a escala de importación 1.0


def load(path: Path) -> tuple[ET.Element, ET.Element | None, list[ET.Element]]:
    root = ET.parse(path).getroot()
    defs = root.find(NS + "defs")
    kids = [k for k in root if k.tag != NS + "defs"]
    # Los cuadros de lanzamiento envuelven el cuerpo en <g transform="rotate(...)">.
    if len(kids) == 2 and kids[1].tag == NS + "g" and len(list(kids[1])) > 10:
        kids = [kids[0]] + list(kids[1])
    return root, defs, kids


def write_svg(path: Path, root: ET.Element, defs: ET.Element | None, elems: list[ET.Element]) -> None:
    svg = ET.Element(NS + "svg", {"viewBox": root.get("viewBox", "-30 -10 470 470"),
                                   "width": str(SIZE), "height": str(SIZE)})
    if defs is not None:
        svg.append(defs)
    for e in elems:
        svg.append(e)
    path.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(svg).write(path, encoding="unicode", xml_declaration=False)


def main() -> int:
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    for facing, spec in SPEC.items():
        root, defs, base = load(src / (spec["files"][0] + ".svg"))
        used: set[int] = set()
        for part, idxs in spec["parts"].items():
            write_svg(out / facing / f"{part}.svg", root, defs, [base[i] for i in idxs])
            used.update(idxs)
        leftover = [i for i in range(1, len(base)) if i not in used]
        if leftover:
            print(f"AVISO {facing}: elementos sin pieza {leftover}")
        base_keys = {ET.tostring(e) for e in base}
        for name, fname in zip(THROW_FRAMES, spec["files"][1:]):
            r, d, kids = load(src / (fname + ".svg"))
            arm = [k for k in kids[1:] if ET.tostring(k) not in base_keys]
            write_svg(out / facing / f"arm_{name}.svg", r, d, arm)
            print(f"{facing}/arm_{name}: {len(arm)} elementos")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
