# Informe de la Fase 1 — Vertical slice

Fecha: 18/12/2026 · Godot 4.8-stable · Estado: **pendiente del playtest de Taro**

![Combate](media/fase1_combate.jpg)

Vídeo con sonido (13 s, jugado por el bot de QA): [`media/fase1_demo.mp4`](media/fase1_demo.mp4)

## 1. Archivos creados

Proyecto nuevo completo: `project.godot`, 36 scripts GDScript (~2 900 líneas), 6 escenas,
2 shaders, 3 herramientas de arte en Python, generador de sonidos, runner de pruebas y
6 suites (~600 líneas), documentación en `docs/`. Arte: 269 SVG extraídos del documento
y 40 piezas preparadas para el juego.

## 2. Funcionalidades implementadas

- **Nib**: movimiento en 8 direcciones con aceleración y frenado; lanzamiento de
  kunais-tintero en 4 direcciones con las flechas, independiente de hacia dónde camina
  (como en el documento); el kunai hereda parte del movimiento y cae al final de su alcance.
- **Estadísticas del documento**: 3 máscaras (golpes de media máscara), daño 3,5,
  cadencia 2,7/s, alcance 6,5 baldosas. Todo editable en `resources/player/nib_stats.tres`.
- **Dash-charco**: Nib se aplasta, se vuelve charco invulnerable con su cinta roja asomando
  y reaparece estirado; cooldown, buffer de pulsación y rastro de tinta.
- **Rig de Nib** con las piezas vectoriales de "Nib v4" en 3 orientaciones + espejo:
  la cabeza mira a donde lanza y las piernas a donde camina; brazo con los cuadros carga,
  suelta y remate del documento; idle, caminar, daño (cuadro blanco papel) y muerte
  (se derrite y quedan la máscara y la cinta).
- **Rana de Pliegue** con IA propia: aparece de un charco, se encoge con ojos de luz
  (aviso ≥ 0,4 s), salta en arco hacia ti, escupe 3 bocanadas de tinta enemiga al
  aterrizar y queda vulnerable. Usa los 6 cuadros de salto del documento.
- **Sala de la Biblioteca Inundada** (13×7 baldosas, 4 puertas): estanterías, suelo de
  tablas índigo, escritorio con vela, pilas de libros como obstáculos, papeles, luces cálidas.
  Al entrar la tinta sella las puertas con lacre rojo, burbujean charcos con ojos donde
  saldrán las ranas y, al vencerlas, las puertas se abren. Cruzar una puerta lleva a otra
  oleada más difícil.
- **Sensación de juego**: hit-stop, temblor de cámara por trauma, destello blanco papel,
  manchas que se secan, gotas con brillo dorado (tinta aliada) o azul frío (enemiga),
  papel roto al morir.
- **HUD de papel**: máscaras de zorro enteras, medias o manchadas; trazo de pincel dorado
  para el dash; minimapa de papel. Pausa (Esc) y pantalla de derrota con tiempo, enemigos
  derrotados, salas y daño causado. Reintentar con R.
- **Presentación**: viñeta índigo, grano de papel a 12 fps, fuentes Fraunces y DM Sans (OFL).
- **Sonido**: 15 efectos placeholder sintetizados (sin muestras de terceros).
- **Mando**: soportado en el Input Map (sin probar físicamente).

## 3. Pruebas realizadas

| Prueba | Cómo |
|---|---|
| Compilación de los 36 scripts con autoloads | `tests/check_scripts.gd` |
| 6 suites (vida, tubería de disparo, kunai y pool, Nib, Rana, sala) | `tests/run_tests.gd` en headless a 60 fps fijos |
| El runner detecta fallos | Prueba rota a propósito → código de salida 1 |
| Partida de humo de 90 s con bot | `--qa-bot --seed=1 --seconds=90` |
| Capturas y vídeo | Movie Maker de Godot bajo Xvfb (OpenGL por CPU) |

## 4. Resultados reales

- `Results: 469 passed, 0 failed` (la sala comprueba 50 semillas de puntos de aparición).
- Partida de humo: 0 errores de script; el número de nodos se mantiene estable
  (~285) durante 90 s, sin fugas durante el juego. El bot limpia la primera sala
  (3 ranas) y muere en la segunda (4 ranas).
- Comprobado entre otras cosas: velocidad máxima en el tiempo de aceleración, la diagonal no
  es más rápida, cadencia 2,7/s, invulnerabilidad y cooldown del dash, el dash no atraviesa
  paredes, el kunai se rompe en paredes y golpea una sola vez, el pool reutiliza instancias
  (40 lanzamientos con ≤ 12 instancias), la Rana recorre todos sus estados y muere una vez,
  las puertas se cierran al entrar, bloquean el paso y se abren al vencer.

## 5. Errores detectados y corregidos

- Los kunais atravesaban paredes (Area2D no detectaba el StaticBody2D) → detección por rayo.
- Desactivar kunais dentro de un callback de física → llamadas diferidas.
- El hit-stop (en tiempo real) alargaba los i-frames en simulaciones aceleradas → se
  desactiva en las pruebas.
- Errores de tipado de GDScript 4.8 en diccionarios tipados y la cola de animación.
- El sello de tinta de la puerta superior quedaba debajo del arco.

## 6. Pendiente

Ver [`KNOWN_ISSUES.md`](KNOWN_ISSUES.md). Lo más importante:
**tu playtest** ([`PLAYTEST_FASE1.md`](PLAYTEST_FASE1.md)), oír el audio en tu PC, ajustar la
dificultad y decidir cómo se dibujarán los cuadros definitivos de Nib (K3).

## 7. Siguiente fase recomendada

Iterar la sensación con tu feedback y después **Fase 2: objetos y sinergias**, partiendo
del catálogo de tu documento (24 + 20 objetos raros, transformaciones Copista, Encuadernado
y Origamista).
