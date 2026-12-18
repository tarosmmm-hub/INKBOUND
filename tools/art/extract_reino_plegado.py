#!/usr/bin/env python3
"""Extrae el arte vectorial del documento de dirección de arte "El Reino Plegado".

El documento es un HTML empaquetado (bundle) con páginas anidadas comprimidas en
gzip+base64. Cada ilustración es un <svg> en línea. Este script:
  1. Desempaqueta el bundle y sus páginas.
  2. Extrae cada <svg> de nivel superior.
  3. Limpia atributos (sc-camel-* -> camelCase, quita fondo) para que sean SVG válidos.
  4. Los guarda en art_source/reino_plegado/raw/<pagina>/<nn>_<etiqueta>.svg

Uso: python3 -I tools/art/extract_reino_plegado.py art_source/reino_plegado/El_Reino_Plegado.html art_source/reino_plegado/raw
"""
from __future__ import annotations

import base64
import gzip
import html
import json
import re
import sys
import unicodedata
from pathlib import Path


def _block(src: str, kind: str) -> str | None:
    m = re.search(r'<script type="__bundler/%s">(.*?)</script>' % kind, src, re.S)
    return m.group(1) if m else None


def _decode(entry: dict) -> bytes:
    data = base64.b64decode(entry["data"])
    if str(entry.get("compressed")).lower() == "true":
        data = gzip.decompress(data)
    return data


def _camel(m: re.Match) -> str:
    parts = m.group(1).split("-")
    return parts[0] + "".join(p.title() for p in parts[1:])


def clean_svg(svg: str) -> str:
    svg = re.sub(r"sc-camel-([a-z\-]+)", _camel, svg)
    svg = re.sub(r'\sstyle="background:[^"]*"', "", svg)
    if "xmlns=" not in svg[:300]:
        svg = svg.replace("<svg", '<svg xmlns="http://www.w3.org/2000/svg"', 1)
    return svg


def top_level_svgs(doc: str) -> list[tuple[int, str]]:
    out: list[tuple[int, str]] = []
    i = 0
    while True:
        a = doc.find("<svg", i)
        if a < 0:
            return out
        depth, j = 0, a
        while True:
            o = doc.find("<svg", j + 1)
            c = doc.find("</svg>", j + 1)
            if o != -1 and o < c:
                depth += 1
                j = o
            elif depth == 0:
                end = c + 6
                break
            else:
                depth -= 1
                j = c
        out.append((a, doc[a:end]))
        i = end


def slug(text: str) -> str:
    text = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    text = re.sub(r"[^a-zA-Z0-9]+", "_", text).strip("_").lower()
    return text[:40] or "sin_etiqueta"


def main() -> int:
    src_path, out_dir = Path(sys.argv[1]), Path(sys.argv[2])
    src = src_path.read_text(encoding="utf-8")
    manifest = json.loads(_block(src, "manifest") or "{}")
    order = json.loads(_block(src, "page_order") or "[]")
    total = 0
    for page_idx, key in enumerate(order):
        page = _decode(manifest[key]).decode("utf-8")
        inner_tpl = _block(page, "template")
        if inner_tpl is None:
            continue
        try:
            inner_tpl = json.loads(inner_tpl)
        except json.JSONDecodeError:
            pass
        title_m = re.search(r"<title>(.*?)</title>", inner_tpl)
        title = html.unescape(title_m.group(1)) if title_m else f"pagina_{page_idx}"
        page_dir = out_dir / f"{page_idx:02d}_{slug(title.split('—')[-1])}"
        page_dir.mkdir(parents=True, exist_ok=True)
        for n, (_, svg) in enumerate(top_level_svgs(inner_tpl)):
            label_m = re.search(r'aria-label="([^"]+)"', svg[:600])
            label = slug(html.unescape(label_m.group(1))) if label_m else "svg"
            (page_dir / f"{n:02d}_{label}.svg").write_text(clean_svg(svg), encoding="utf-8")
            total += 1
    print(f"{total} SVG extraídos en {out_dir}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
