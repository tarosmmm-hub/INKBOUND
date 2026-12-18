# INKBOUND — Roadmap con entregables verificables

Regla general: **no se pasa de fase con errores importantes abiertos**. Cada fase termina con un informe de 7 puntos (archivos, funcionalidades, pruebas, resultados reales, errores, pendientes, siguiente fase) y tu aprobación.

Leyenda de verificación: 🤖 test automático (lo ejecuto yo) · 📸 captura/GIF (lo genero yo) · 🎮 lo pruebas tú jugando.

---

## Fase 0 — Auditoría y planificación ✅ (este entregable)
- Informe de entorno, arquitectura, roadmap, riesgos, plan de Fase 1, registro de decisiones.
- **Aceptación:** Taro aprueba el plan y decide dónde vive el repositorio.

## Fase 1 — Vertical slice: "una habitación excelente"
Jugador, movimiento, apuntado, Ink Blaster, dash, vida, **un enemigo (Tin Soldier)**, una habitación, HUD básico, primera dirección artística. Detalle en `03_PLAN_FASE1.md`.
- **Aceptación:**
  - 🤖 Todas las pruebas unitarias e integración en verde; 0 errores y 0 avisos de tipado al importar.
  - 🤖 El proyecto abre y corre 5 minutos en headless sin errores ni fugas (contador de nodos estable).
  - 📸 GIF del combate completo: entrar, cerrar puertas, matar 3 Tin Soldiers, abrir puertas.
  - 🎮 Taro juega ≥10 minutos y responde el checklist de "feel" (movimiento, disparo, dash, impacto) con al menos "bien" en cada punto. Si algo no se siente bien, se itera **antes** de ampliar.

## Fase 2 — Combate y objetos
Sistema completo de objetos, **12 objetos** implementados (de un catálogo de 40 en `ITEMS_CATALOG.md`), rarezas, sinergias, Living Ink (4 pigmentos + combinaciones), efectos visuales y sonoros placeholder marcados.
- **Aceptación:**
  - 🤖 Un test por objeto (efecto aislado) y por sinergia documentada.
  - 🤖 Test de "todos los objetos a la vez" durante 60 s sin errores, sin bucles infinitos, con presupuesto de proyectiles respetado.
  - 🤖 Al terminar la expedición el inventario y modificadores quedan vacíos.
  - 📸 GIF por objeto en la sala de pruebas.
  - 🎮 Taro prueba una sala "sandbox" con selector de objetos de depuración.

## Fase 3 — Generación procedural
Generador con semilla, habitaciones modulares (≥8 plantillas de combate al inicio, cada una con identidad), puertas, salas especiales, recompensas, tiendas y eventos (funcionales, contenido mínimo).
- **Aceptación:**
  - 🤖 10 000 semillas: 100 % conectadas, jefe alcanzable, puertas simétricas, cuotas de salas especiales dentro de rango; informe estadístico de distribución.
  - 🤖 Misma semilla → mapa idéntico (hash del layout).
  - 📸 Imagen del minimapa de 20 semillas distintas.
  - 🎮 Taro juega 3 expediciones de semillas distintas sin bloqueos.

## Fase 4 — Contenido del primer piso: El Carnaval Olvidado
Los 5 enemigos (cada uno con IA propia), encuentros, élite (Ringmaster's Assistant), tesoro, tienda, eventos, arena del jefe, **The Ringmaster con 3 fases**, pantallas de victoria/derrota con estadísticas.
- **Aceptación:**
  - 🤖 Tests de cada IA (estados alcanzables, telegrafiado ≥ duración mínima definida).
  - 🤖 Jefe: test de transición de fases por umbral de vida, victoria y derrota.
  - 📸 GIF de cada enemigo y de cada fase del jefe.
  - 🎮 Taro completa una expedición entera de principio a fin (20–25 salas, ~20–30 min).

## Fase 5 — Arte, audio y presentación
Sustitución de placeholders por arte y audio finales, animaciones completas, VFX, música, UI pulida, transiciones, presentación del jefe.
- **Aceptación:**
  - 🤖 Auditoría automática: 0 archivos referenciados desde `assets/_placeholder/`.
  - 🤖 Cada animación requerida (lista del master prompt) existe y tiene ≥ N fotogramas definidos en la guía de estilo.
  - 📋 Inventario de licencias completo (`docs/LICENSES.md`) para todo asset de terceros.
  - 🎮 Revisión de dirección artística con Taro.
- **Dependencia crítica:** requiere artista(s) y compositor/banco de audio. Ver riesgos A1–A4.

## Fase 6 — QA y beta
Barrido completo: semillas, puertas, objetos, sinergias, encuentros, jefe, dificultad, rendimiento.
- **Aceptación:**
  - 🤖 Suite completa en verde; 1 000 expediciones simuladas por bot sin errores.
  - 🤖 Rendimiento: ≥60 fps estables en la sala más cargada en el hardware objetivo mínimo (a definir contigo).
  - 🎮 Playtest externo (3–5 personas) con formulario; problemas graves corregidos.
  - Exportación para Windows (y Linux/macOS si se desea) generada y probada.

---

## Estimación orientativa de esfuerzo (solo código y sistemas)

| Fase | Sesiones de trabajo aprox. | Bloqueos humanos |
|---|---|---|
| 1 | 3–5 | Tu playtest del feel |
| 2 | 5–8 | Tu playtest |
| 3 | 4–6 | — |
| 4 | 8–12 | Diseño de jefe validado contigo |
| 5 | Depende del arte | **Artista/compositor** |
| 6 | 3–5 | Playtesters |

Las Fases 1–4 se pueden hacer íntegramente con placeholders. El arte final puede producirse **en paralelo** a partir de la Fase 1 si se define la guía de estilo pronto.
