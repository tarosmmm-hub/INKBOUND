# Pipeline de arte

El arte de la Fase 1 sale directamente del documento *El Reino Plegado*, que contiene
ilustraciones vectoriales (SVG). Godot importa SVG de forma nativa, así que no hay paso de
rasterizado: si se cambia un SVG, el juego se actualiza al reimportar.

## Pasos

```bash
# 1. Extraer todos los SVG del documento (269) a art_source/reino_plegado/raw/
python3 -I tools/art/extract_reino_plegado.py art_source/reino_plegado/El_Reino_Plegado.html art_source/reino_plegado/raw
# 2. Partir a Nib en piezas para el rig (3 orientaciones, brazo en 3 cuadros)
python3 -I tools/art/build_nib_rig.py art_source/reino_plegado/raw/15_nib_v4_lanzando assets/characters/nib
# 3. Piezas sueltas: kunai, puerta, escritorio, libros, papeles y cuadros de la Rana
python3 -I tools/art/build_props.py art_source/reino_plegado/raw assets
# 4. Íconos de objetos (Fase 2): 18 íconos de las páginas Objetos, Objetos raros y Sinergias
python3 -I tools/art/build_item_icons.py art_source/reino_plegado/raw assets/items
```

## Cómo cambiar el arte

- **Retocar una pieza**: abre el `.svg` de `assets/...` en Inkscape, Illustrator o Affinity,
  guarda con el mismo nombre y vuelve a abrir Godot.
- **Nueva versión del documento**: sustituye `El_Reino_Plegado.html` y repite los pasos.
  Si cambian los dibujos de Nib, revisa los índices de piezas en `tools/art/build_nib_rig.py`
  (el script avisa si queda algún elemento sin pieza).
- **Pivote común de Nib**: los pies, en (200, 436) del sistema de coordenadas del dibujo.

## Qué es placeholder

| Recurso | Estado |
|---|---|
| Nib, Rana, kunai, puerta, escritorio, libros, papeles | Arte del documento (dirección de arte aprobada) |
| Fondo de la biblioteca (estanterías, suelo) | Dibujado por código con la paleta de la captura del documento |
| Manchas, gotas, papel roto, charcos | Dibujados por código siguiendo "Tinta viva" |
| Íconos de objetos (18) | Arte del documento, sin los filtros SVG de grano (Godot no los dibuja) |
| Atril, aspecto de las transformaciones (pluma, hilo, alas), estados (llamas, sello, hilo) | Dibujados por código: **provisional** hasta tener los dibujos de Nib transformado |
| Sonidos | **Placeholder** sintetizado (`assets/_placeholder/audio`) |
| Música | No hay todavía |
