# Checklist de playtest — Fase 2 (objetos)

Antes: si aún no lo hiciste, juega también el checklist de la Fase 1
(`PLAYTEST_FASE1.md`); la Fase 2 está construida encima.

**Partida normal** (F5): hay un objeto por piso, en la sala del tesoro (el libro dorado del
minimapa). Juega al menos 3 partidas. **Sala sandbox** (`scenes/main/sandbox.tscn`, F6): F1 abre el selector, F2 genera
ranas. Prueba cada objeto solo y luego combinaciones.

Responde **mal / regular / bien / muy bien** y comenta si quieres.

1. ¿Recoger un objeto se siente como un momento (Nib lo levanta, nombre y frase)?
2. ¿Se entiende qué hace cada objeto al usarlo un rato, sin leer la descripción?
3. ¿El activo (E) y el sello (Q) son cómodos? ¿Se lee bien la barra de cargas?
4. Tijeras, Aguja, Rana de Bolsillo y Polilla: ¿cambian la forma de jugar o solo el número?
5. Hilo Rojo y Nota al Pie: ¿se ven y se entienden?
6. Tintero, Vela y Barco: ¿te salvan en un aprieto? ¿Las cargas duran lo justo?
7. Dedal y Grulla: ¿notas cuando te protegen?
8. Transformaciones (3 objetos de una familia): ¿el cambio de aspecto y el poder se notan?
   Copista (trazo de tinta), Encuadernado (red de hilo), Origamista (dash volando).
9. Sinergias: Nota al Pie + Tijeras (4 trayectorias), Rana de Bolsillo + Clip Oxidado
   (kunais gigantes). ¿Se sienten como un descubrimiento?
10. Con muchos objetos, ¿la pantalla sigue siendo legible?
11. ¿Algún objeto es demasiado fuerte o inútil?
12. Decisiones a confirmar: la suerte mejora la Grulla (D19), el Barco solo acelera
    mientras navega (D20), un objeto por piso en la sala del tesoro (D26).
13. **Sonidos v2** (`docs/AUDIO.md`): ¿siguen molestando? ¿Encajan con el papel y la tinta?
    Di cuáles cambiarías (lanzar, impacto, romper, ranas, puertas, objeto, tesoro).
14. ¿La sala del tesoro se reconoce al entrar (luz dorada, puertas abiertas, minimapa)?

Valores fáciles de ajustar sin tocar código: cada objeto en `resources/items/<id>.tres`
(inspector de Godot). Las constantes de los efectos están en `docs/ITEMS.md`.
