#!/usr/bin/env python3
"""Copia los íconos de objetos del documento "El Reino Plegado" a assets/items/<id>.svg.

Los íconos vienen de las páginas "Objetos" (07), "Objetos raros" (11) y "Sinergias" (12).
Se fija un tamaño de 256 px para que Godot los rasterice nítidos en el HUD y en el atril.
Los filtros SVG (grano, goo) se quitan: Godot no los dibuja y solo engordan el archivo.

Uso: python3 -I tools/art/build_item_icons.py art_source/reino_plegado/raw assets/items
"""
from __future__ import annotations

import glob
import re
import sys
from pathlib import Path

# id del objeto -> (archivo origen (glob), viewBox opcional para recortar)
ICONS: dict[str, tuple[str, str | None]] = {
    "plumin_acero": ("07_objetos/05_*", None),
    "pluma_ganso": ("07_objetos/06_*", None),
    "nota_al_pie": ("12_sinergias/06_*", None),
    "aguja_plata": ("07_objetos/12_*", None),
    "hilo_rojo": ("07_objetos/11_*", None),
    "dedal_costurera": ("07_objetos/13_*", None),
    "grulla_suerte": ("07_objetos/01_*", None),
    "rana_bolsillo": ("07_objetos/15_*", None),
    "estrella_papel": ("07_objetos/21_*", None),
    "tijeras_plegables": ("07_objetos/19_*", None),
    "polilla_prensada": ("07_objetos/14_*", None),
    "sello_encuadernador": ("07_objetos/02_*", None),
    "corazon_plegado": ("07_objetos/23_*", None),
    "tintero_bolsillo": ("07_objetos/04_*", None),
    "vela_lectura": ("07_objetos/09_*", None),
    "barco_papel": ("07_objetos/20_*", None),
    "clip_oxidado": ("12_sinergias/12_*", None),
    "sello_urgente": ("11_objetos_raros/13_*", "25 2 110 110"),
}


def clean(svg: str, viewbox: str | None) -> str:
    svg = re.sub(r"<defs>.*?</defs>", "", svg, flags=re.S)
    svg = re.sub(r'\sfilter="url\(#[^)]*\)"', "", svg)
    head_end = svg.index(">") + 1
    head = svg[:head_end]
    vb = viewbox or re.search(r'viewBox="([^"]+)"', head).group(1)
    w, h = (float(v) for v in vb.split()[2:])
    size = 256.0
    new_head = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="%s" width="%g" height="%g">' % (
        vb, size if w >= h else size * w / h, size if h >= w else size * h / w)
    return new_head + svg[head_end:]


def main() -> int:
    raw, out = Path(sys.argv[1]), Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    for item_id, (pattern, vb) in ICONS.items():
        src = Path(sorted(glob.glob(str(raw / pattern)))[0])
        (out / f"{item_id}.svg").write_text(clean(src.read_text(encoding="utf-8"), vb), encoding="utf-8")
    print(f"{len(ICONS)} íconos escritos en {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
