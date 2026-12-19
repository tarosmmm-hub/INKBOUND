# INKBOUND

Roguelite de acción 2D (vista cenital 3/4) en **Godot 4.8**. Un reino de papel dentro de un
libro olvidado, devorado por la tinta viva. Juegas como **Nib**, un pliego en blanco que lanza
kunais-tintero.

Dirección de arte: documento *El Reino Plegado* (`art_source/reino_plegado/El_Reino_Plegado.html`).

## Estado

**Fase 2 — Objetos y sinergias** (18 objetos del documento, 3 transformaciones, 2 sinergias
de pares, un objeto por piso en la sala del tesoro y sala sandbox; sonidos de papel y
tinta: [`docs/AUDIO.md`](docs/AUDIO.md)). Informe: [`docs/FASE2_INFORME.md`](docs/FASE2_INFORME.md).
Catálogo implementado: [`docs/ITEMS.md`](docs/ITEMS.md).

Fase 1 (vertical slice): [`docs/FASE1_INFORME.md`](docs/FASE1_INFORME.md).

## Cómo jugar

1. Instala **Godot 4.8** (estándar, no hace falta la versión .NET): https://godotengine.org/download
2. Abre Godot → *Import* → elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** (o el botón ▶).

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | W A S D | Stick izquierdo |
| Lanzar kunai | Flechas ↑ ↓ ← → | Y / A / X / B |
| Dash-charco | Espacio o Shift | LB / RB |
| Usar objeto activo | E | Gatillo derecho |
| Usar sello de lacre | Q | Gatillo izquierdo |
| Pausa | Esc | Start |
| Volver a empezar (en pausa o al morir) | R | Back |

### Sala sandbox (probar objetos)

Abre `scenes/main/sandbox.tscn` en Godot y pulsa **F6** (o ejecuta
`godot --path . -- --sandbox`). **F1** muestra u oculta el selector: clic en un ícono para
dárselo a Nib (otro clic lo quita), **F2** genera 3 ranas, y hay botones para recargar el
activo, poner un atril al azar y volver invulnerable a Nib.

## Pruebas automáticas

```bash
tests/run_all.sh        # importa, compila, pasa las pruebas y una partida de humo con bot
```

Capturas/vídeo con el bot de QA (necesita pantalla o `xvfb-run`):

```bash
godot --path . --fixed-fps 30 --write-movie /tmp/demo/f.png -- --qa-bot --seed=4242 --seconds=13
```

## Estructura

```
assets/        arte extraído del documento (SVG, íconos de objetos), fuentes OFL, _placeholder/ (audio temporal)
art_source/    documento de arte original y sus SVG extraídos
scenes/        escenas (.tscn)
scripts/       autoload/ components/ combat/ items/ player/ enemies/ rooms/ effects/ ui/ systems/
shaders/       destello de papel, post-proceso de papel y viñeta
resources/     datos configurables (.tres): estadísticas de Nib, objetos, transformaciones, sinergias
tests/         runner headless, pruebas unitarias y de integración
tools/         extracción de arte, generación de sonidos placeholder, Input Map
docs/          arquitectura, roadmap, decisiones, pipeline de arte, problemas conocidos
```
