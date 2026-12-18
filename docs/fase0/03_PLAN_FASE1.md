# INKBOUND — Plan de implementación de la Fase 1 (Vertical Slice)

**Objetivo:** demostrar que el combate es satisfactorio en una sola habitación excelente, antes de escalar nada.

## Alcance

Dentro: jugador, movimiento 8 dir., apuntado al cursor, Ink Blaster, dash con i-frames y tinta, sistema de vida, **Tin Soldier**, una habitación del Carnaval con puertas que se cierran/abren, HUD (vida + indicador de dash), pantalla de derrota mínima con "reintentar", post-proceso años 30, guía de estilo v1.

Fuera (fases posteriores): objetos, pigmentos, otros enemigos, generador, tienda, jefe, menú completo, música final.

## Tareas en orden

| # | Tarea | Entregable verificable |
|---|---|---|
| 1 | **Esqueleto del proyecto**: `project.godot` (4.8, Compatibility, 1920×1080), estructura de carpetas, capas de colisión con nombre, Input Map (teclado+ratón y mando), avisos de tipado estrictos, `.gitignore`, `README`. | 🤖 `godot --headless --import` sin errores ni avisos. |
| 2 | **Infraestructura de tests**: verificar GUT con 4.8 o crear runner propio; `tests/run_all.sh`; script de capturas con Xvfb. | 🤖 Test de ejemplo pasa y uno roto falla con código ≠ 0. |
| 3 | **Componentes base**: `HealthComponent`, `Hitbox/Hurtbox`, `DamageInfo`, `VelocityComponent`, `FlashComponent`, `KnockbackComponent`. | 🤖 Tests: daño, curación, muerte una sola vez, i-frames, knockback. |
| 4 | **Jugador**: `PlayerController` con estados, `PlayerStats.tres` (aceleración, fricción, velocidad máx.), apuntado independiente, retícula propia. | 🤖 Test con entradas simuladas: alcanza velocidad máx. en el tiempo configurado, se detiene, diagonal no es más rápida. |
| 5 | **Dash**: distancia, duración, cooldown, i-frames, *buffer* de entrada, estela de tinta (partículas), señal `dashed` (gancho para objetos futuros). | 🤖 Durante el dash no recibe daño; cooldown respetado; no atraviesa paredes. |
| 6 | **Ink Blaster**: `ink_blaster.tres` (`WeaponData`), `ShotSpec` + tubería de modificadores vacía (lista para Fase 2), proyectiles con pooling, impacto con salpicadura, retroceso visual, *muzzle flash*, *hit stop* breve y *screen shake* sutil (configurables y desactivables). | 🤖 Dirección y velocidad correctas; colisiona con paredes y enemigos; pool reutiliza instancias (no crecen los nodos). |
| 7 | **Tin Soldier**: IA propia (patrulla rígida a "marcha" → detecta → persigue → anticipa (≥0,4 s, visible) → embiste con bayoneta → recuperación vulnerable). `tin_soldier.tres`. | 🤖 Recorre todos los estados; la anticipación dura ≥ el mínimo; muere y emite `died` una vez. 📸 GIF. |
| 8 | **Habitación de prueba "Puesto de Tiro Abandonado"**: suelo/paredes, 2–3 obstáculos, decorado del carnaval, 4 puertas con `DoorController`, flujo completo de sala de combate (cerrar → spawn con anticipación → combate → abrir). | 🤖 Test de integración: puertas cerradas al entrar, abiertas al morir el último enemigo. |
| 9 | **HUD básico**: vida (iconos de tintero), indicador circular de dash, retícula. Pantalla de derrota con "reintentar" y estadísticas mínimas (tiempo, enemigos derrotados). | 📸 Captura. |
| 10 | **Primera dirección artística**: shader de post-proceso (grano, viñeta, parpadeo, rayas), textura de papel, paleta del Carnaval Olvidado, tipografía con licencia OFL, guía `docs/ART_STYLE.md` con lista de animaciones y fotogramas por personaje. Placeholders del jugador y Tin Soldier **animados frame a frame** (simples, generados, marcados como PLACEHOLDER) para validar el pipeline de importación. | 📸 Capturas antes/después del filtro. Pipeline: reemplazar un PNG placeholder actualiza el juego sin tocar código. |
| 11 | **Sonido placeholder**: disparo, impacto, dash, daño, muerte (CC0 o generados, en `assets/_placeholder/audio`, con licencias listadas). `AudioManager` con buses. | 🤖 Cada evento dispara su sonido (verificado por señal). 🎮 Lo oyes tú. |
| 12 | **Pulido de feel + informe**: ajustar con tu feedback; informe de 7 puntos; `KNOWN_ISSUES.md`. | 🎮 Checklist de feel respondido por ti. |

## Checklist de "feel" para tu playtest (🎮)

1. ¿El personaje responde al instante al moverse y al parar?
2. ¿El apuntado se siente preciso?
3. ¿Disparar es satisfactorio (sonido, retroceso, impacto)?
4. ¿Se nota claramente cuando golpeas a un enemigo?
5. ¿El dash es rápido, controlable y útil para esquivar?
6. ¿Ves venir el ataque del Tin Soldier a tiempo para reaccionar?
7. ¿Cuando te golpean, se entiende qué pasó?
8. ¿Te apetece volver a jugar la sala?

Cada punto: mal / regular / bien / muy bien + comentario libre.

## Lo que necesito de ti para empezar

1. **Aprobación** de este plan (o cambios).
2. **Repositorio**: dónde guardamos el código (recomiendo un repo privado de GitHub que puedo crear yo).
3. Para el playtest: instalar **Godot 4.8** en tu ordenador (godotengine.org → Download) y decirme tu sistema operativo.
4. (No bloqueante) Quién hará el arte final, para preparar la guía de estilo a su medida.
