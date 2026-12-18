# Roadmap (actualizado al Reino Plegado)

Regla: no se pasa de fase con errores importantes abiertos. Cada fase termina con informe y
aprobación de Taro. Verificación: 🤖 automática · 📸 capturas/vídeo · 🎮 playtest de Taro.

| Fase | Contenido | Aceptación |
|---|---|---|
| 0 ✅ | Auditoría y plan | Aprobado por Taro |
| 1 🟡 | Vertical slice: Nib, kunais, dash-charco, vida, Rana de Pliegue, una sala de la Biblioteca Inundada, HUD, dirección de arte | 🤖 pruebas en verde · 🤖 partida de humo sin errores · 📸 vídeo · 🎮 checklist de sensación (`docs/PLAYTEST_FASE1.md`) |
| **2** 🟡 | Objetos (catálogo del documento: pasivos, activos con cargas, baratijas, consumibles, sellos), 12 implementados, sinergias y transformaciones (Copista, Encuadernado, Origamista), modificadores de kunai (triple, rastreador, perforante, rebote, tintero-bomba) | 🤖 prueba por objeto y por sinergia · 🤖 todos a la vez 60 s sin errores · 🎮 sala sandbox |
| 3 | Mapa procedural con semilla: salas normales, atril, Tienda del Sastre, sala secreta (tintero-bomba), jefe; llaves de lomo, pliegos | 🤖 10 000 semillas válidas · 🤖 misma semilla = mismo mapa · 🎮 3 expediciones |
| 4 | Bestiario del capítulo 1 (Grulla Rota, Polilla de Mancha, Escriba Manchado, élite Cangrejo Tintero), obstáculos (charcos, velas, alfileres), **La Archivista** (3 fases), victoria/derrota | 🤖 IA y fases del jefe · 🎮 expedición completa |
| 5 | Arte y audio definitivos, animaciones completas, música, UI pulida | 🤖 0 referencias a placeholders · inventario de licencias |
| 6 | QA y beta | 🤖 1 000 expediciones de bot · rendimiento ≥ 60 fps · playtest externo |

🟡 = construida y verificada automáticamente; falta el playtest de Taro (Fase 1:
`docs/PLAYTEST_FASE1.md`, Fase 2: `docs/PLAYTEST_FASE2.md`).

Alcance de la beta: **un piso** completo (Biblioteca Inundada) según la regla "un piso,
calidad antes que cantidad" del plan original.
