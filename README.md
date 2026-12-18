# INKBOUND

Roguelite de acción 2D (vista cenital 3/4) en **Godot 4.8**. Un reino de papel dentro de un
libro olvidado, devorado por la tinta viva. Juegas como **Nib**, un pliego en blanco que lanza
kunais-tintero.

Dirección de arte: documento *El Reino Plegado* (`art_source/reino_plegado/El_Reino_Plegado.html`).

## Estado

**Fase 1 — Vertical slice** (una sala de la Biblioteca Inundada con Nib y la Rana de Pliegue).
Informe: [`docs/FASE1_INFORME.md`](docs/FASE1_INFORME.md).

## Cómo jugar

1. Instala **Godot 4.8** (estándar, no hace falta la versión .NET): https://godotengine.org/download
2. Abre Godot → *Import* → elige el archivo `project.godot` de esta carpeta.
3. Pulsa **F5** (o el botón ▶).

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | W A S D | Stick izquierdo |
| Lanzar kunai | Flechas ↑ ↓ ← → | Y / A / X / B |
| Dash-charco | Espacio o Shift | LB / RB |
| Pausa | Esc | Start |
| Volver a empezar (en pausa o al morir) | R | Back |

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
assets/        arte extraído del documento (SVG), fuentes OFL, _placeholder/ (audio temporal)
art_source/    documento de arte original y sus SVG extraídos
scenes/        escenas (.tscn)
scripts/       autoload/ components/ combat/ player/ enemies/ rooms/ effects/ ui/ systems/
shaders/       destello de papel, post-proceso de papel y viñeta
resources/     datos configurables (.tres): estadísticas de Nib, sombras
tests/         runner headless, pruebas unitarias y de integración
tools/         extracción de arte, generación de sonidos placeholder, Input Map
docs/          arquitectura, roadmap, decisiones, pipeline de arte, problemas conocidos
```
