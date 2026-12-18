#!/usr/bin/env python3
"""Extrae piezas sueltas (enemigos, proyectiles, decorado) del documento "El Reino Plegado".

Cada entrada copia uno o varios elementos de un SVG del documento a un SVG nuevo con un
viewBox ajustado. Con strip=True se quita la transformación del elemento (útil cuando el
documento anima por transformaciones: la animación se reproduce en Godot).

Uso: python3 -I tools/art/build_props.py art_source/reino_plegado/raw assets
"""
from __future__ import annotations

import glob
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

NS = "{http://www.w3.org/2000/svg}"
ET.register_namespace("", "http://www.w3.org/2000/svg")

MOCK = "04_mundo_y_captura/01_*"
# (archivo origen (glob), índices, viewBox local "x y w h", strip transform, salida, escala px)
PROPS: list[tuple[str, list[int], str, bool, str, float]] = [
    # Kunai-tintero: el documento lo dibuja a escala 5.6; lo tomamos sin escalar.
    ("08_combate/01_*", [0], "-44 -12 85 24", True, "weapons/kunai/kunai.svg", 4.0),
    # Decorado de la Biblioteca Inundada (captura de juego del documento).
    (MOCK, [155, 156, 157], "436 26 128 178", False, "environments/biblioteca/door_arch.svg", 2.0),
    (MOCK, [168], "-8 -26 106 94", True, "environments/biblioteca/desk_candle.svg", 2.0),
    (MOCK, [169], "-2 -30 60 48", True, "environments/biblioteca/book_pile.svg", 2.0),
    (MOCK, [161], "-17 -12 34 24", True, "environments/biblioteca/paper_scrap.svg", 2.0),
]


def find(raw: Path, pattern: str) -> Path:
    return Path(sorted(glob.glob(str(raw / pattern)))[0])


def kids_of(path: Path) -> tuple[ET.Element, ET.Element | None, list[ET.Element]]:
    root = ET.parse(path).getroot()
    defs = root.find(NS + "defs")
    return root, defs, [k for k in root if k.tag != NS + "defs"]


def write(out: Path, defs: ET.Element | None, elems: list[ET.Element], vb: str, scale: float) -> None:
    w, h = (float(v) for v in vb.split()[2:])
    svg = ET.Element(NS + "svg", {"viewBox": vb, "width": f"{w * scale:g}", "height": f"{h * scale:g}"})
    if defs is not None:
        svg.append(defs)
    svg.extend(elems)
    out.parent.mkdir(parents=True, exist_ok=True)
    ET.ElementTree(svg).write(out, encoding="unicode")


def main() -> int:
    raw, assets = Path(sys.argv[1]), Path(sys.argv[2])
    for pattern, idxs, vb, strip, out, scale in PROPS:
        _, defs, kids = kids_of(find(raw, pattern))
        elems = []
        for i in idxs:
            e = kids[i]
            if strip and "transform" in e.attrib:
                del e.attrib["transform"]
            elems.append(e)
        write(assets / out, defs, elems, vb, scale)
        print("ok", out)
    # Rana de Pliegue: el documento anima el salto transformando un único dibujo.
    # Exportamos el dibujo de cada cuadro sin transformación; Godot aplica las transformaciones.
    for n, path in enumerate(sorted(glob.glob(str(raw / "06_sprites_de_enemigos/*rana*")))):
        _, defs, kids = kids_of(Path(path))
        body = kids[2]
        del body.attrib["transform"]
        write(assets / f"enemies/rana_pliegue/rana_{n + 1}.svg", defs, [body], "20 60 230 240", 1.0)
        print("ok rana", n + 1)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
