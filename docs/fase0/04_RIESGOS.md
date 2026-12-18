# INKBOUND — Riesgos técnicos y artísticos

Probabilidad (P) e impacto (I): Alta / Media / Baja.

## Riesgos artísticos (los más serios)

| # | Riesgo | P | I | Mitigación |
|---|---|---|---|---|
| A1 | **Yo no puedo producir animación tradicional dibujada a mano de calidad comercial.** Puedo programar shaders, efectos, UI, placeholders generados y la tubería de importación, pero no dibujar fotograma a fotograma personajes con el nivel de los años 30. | Alta | Alta | Decidir pronto quién hace el arte final: tú, un artista contratado o un equipo. Placeholders claramente marcados mientras tanto. Guía de estilo y lista exacta de animaciones/fotogramas para que el artista trabaje en paralelo. |
| A2 | **Volumen de animación enorme.** Estimación inicial: jugador ~8 animaciones × hasta 8 direcciones; 5 enemigos × 6 animaciones; jefe con 3 fases. Del orden de 1 500–3 000 dibujos a 12 fps. | Alta | Alta | Reducir direcciones (jugador 4 dir. + espejo; enemigos 2–4), animar "a dos", reutilizar ciclos, priorizar lo que más se ve (jugador, Tin Soldier, Ringmaster). |
| A3 | **Parecido excesivo con Cuphead** (riesgo legal y de identidad). | Media | Alta | Guía de estilo propia: paleta distinta, diseños de personaje originales, nada de tazas/vasos ni "rubber hose" calcado de sus personajes. Revisión de originalidad en cada personaje. |
| A4 | **Música y sonido originales** (jazz/swing de los 30) requieren compositor o librerías con licencia comercial clara. No puedo componer audio de calidad final. | Alta | Media | Placeholders de SFX generados/libres (CC0) durante desarrollo. Inventario de licencias. Presupuestar compositor o librería royalty-free con licencia para juegos. |
| A5 | Uso de imágenes generadas por IA para arte final: calidad irregular entre fotogramas, posibles problemas de licencia y de recepción en Steam/público. | Media | Media | No usar como arte final sin tu decisión explícita. Si se usa, solo para *concept* / referencias. |
| A6 | Coherencia visual entre habitaciones reutilizadas. | Media | Media | Kit modular de decorados por bioma + reglas de iluminación por plantilla. |

## Riesgos técnicos

| # | Riesgo | P | I | Mitigación |
|---|---|---|---|---|
| T1 | **No hay repositorio**: el trabajo en mi contenedor se pierde en ≤30 días. | Alta | Alta | Crear repo GitHub privado antes de escribir código (decisión tuya). |
| T2 | **No puedo jugar en tiempo real**: el "feel" (aceleración, dash, retroceso, *hit stop*) solo se valida en tu PC. | Alta | Media | Parámetros en Resources para ajustar sin código; checklist de feel; ciclo corto de playtest contigo en Fase 1. |
| T3 | Explosión combinatoria de sinergias (bucles, rendimiento, efectos que se anulan). | Alta | Alta | Tubería determinista con prioridades, límite de generación de proyectiles, presupuesto máximo de proyectiles/efectos, tests de combinaciones. |
| T4 | Rendimiento con muchos proyectiles + animaciones grandes en alta resolución (memoria de texturas). | Media | Media | Pooling, `Area2D` ligeros, atlas comprimidos (VRAM compression), perfilado desde Fase 2. |
| T5 | Compatibilidad del framework de tests (GUT) con Godot 4.8. | Media | Baja | Verificar al inicio de Fase 1; alternativa: runner propio mínimo (ya probado que el modo headless funciona). |
| T6 | Godot 4.8 es reciente: posibles bugs nuevos. | Baja | Media | Fijar versión exacta en el proyecto; no actualizar a mitad de fase. |
| T7 | Generador procedural produce mapas válidos pero aburridos. | Media | Media | Métricas de diseño (ramificación, distancia al jefe, callejones) además de validez. |
| T8 | Diferencias entre mi entorno (Linux, OpenGL por CPU) y tu PC. | Baja | Baja | Renderizador Compatibility en ambos; tu playtest es la referencia final. |

## Riesgos de alcance

| # | Riesgo | Mitigación |
|---|---|---|
| S1 | El master prompt pide calidad comercial en todo; el volumen real es el de un equipo de varias personas durante muchos meses. | Respetar la regla "un piso, calidad antes que cantidad"; congelar alcance por fase. |
| S2 | Ampliar contenido antes de que el combate se sienta bien. | Puerta de calidad en Fase 1 con tu playtest. |
