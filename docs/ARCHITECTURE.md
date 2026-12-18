# Arquitectura de INKBOUND (v0.2, Fase 1)

Motor **Godot 4.8-stable**, renderizador **Compatibility**, GDScript con tipado estático.
Resolución base 1920×1080, `canvas_items`, aspecto fijo.

## Principios

1. **Datos fuera del código**: estadísticas en `Resource` (`PlayerStats`, `nib_stats.tres`).
2. **Componentes pequeños**: vida, hurtbox y hitbox se reutilizan en Nib y enemigos.
3. **Lógica separada de la presentación**: la lógica emite señales; HUD, audio y efectos
   reaccionan (`Events`, `FX`, `AudioManager`).
4. **IA propia por enemigo** sobre una base mínima (`Enemy`): nada de IA genérica.
5. **Determinismo**: la expedición usa `RunManager.rng` con semilla (`--seed=N`).
6. **Testeable sin pantalla**: todas las piezas se prueban en headless.

## Autoloads

| Autoload | Responsabilidad |
|---|---|
| `Events` | Bus de eventos globales (vida, muertes, salas, dash). |
| `RunManager` | Estado de la expedición (semilla, tiempo, estadísticas). Se reinicia en cada partida: nada persiste entre expediciones. |
| `FX` | Dueño único del hit-stop y del temblor de cámara; paquetes de feedback por nivel. |
| `AudioManager` | Pool de reproductores, sonidos por nombre lógico. |

## Sistemas implementados en la Fase 1

| Sistema | Archivos | Notas |
|---|---|---|
| Vida y daño | `components/health_component.gd`, `hurtbox_component.gd`, `hitbox_component.gd`, `damage_info.gd` | Muerte una sola vez, i-frames en tiempo de juego, bloqueos de invulnerabilidad apilables (dash). |
| Nib | `player/nib.gd`, `player/player_stats.gd` | Movimiento 8 dir. con inercia, kunais en 4 direcciones (última flecha pulsada gana), herencia parcial de velocidad, dash-charco con buffer e invulnerabilidad. |
| Rig de Nib | `player/nib_visual.gd`, `assets/characters/nib/` | Piezas vectoriales del documento (sombra, cinta, piernas, capa, cabeza, brazo ×3 cuadros) en 3 orientaciones + espejo. Torso mira a donde lanza, piernas a donde camina. Animación "a cuadros" (8/12/14 fps). |
| Disparo | `combat/shot_spec.gd`, `shot_pipeline.gd`, `projectile_modifier.gd` | Tubería de modificadores con prioridad y límite de generación, lista para los objetos de la Fase 2. |
| Kunai | `combat/kunai.gd`, `projectile_pool.gd` | Pooling; detección de paredes por rayo (no atraviesa a alta velocidad); cae al final del alcance. |
| Rana de Pliegue | `enemies/rana_pliegue.gd`, `enemy.gd`, `ink_blob.gd` | Estados SPAWN → IDLE → CROUCH (aviso ≥ 0,4 s, ojos de luz) → JUMP → LAND (escupe 3 bocanadas) → RECOVER. Cuadros y transformaciones del documento. |
| Sala | `rooms/combat_room.gd`, `door.gd`, `library_backdrop.gd`, `room_layout.gd` | 13×7 baldosas, 4 puertas. Entrar → sellar con tinta → charcos de aviso → enemigos → abrir. |
| Efectos | `effects/ink_fx.gd`, `ink_stain.gd`, `ink_burst.gd`, `paper_scrap.gd` | Reglas de "Tinta viva": tinta negra pura, brillo dorado (aliada) o azul frío (enemiga), gotas satélite, papel roto al morir. |
| UI | `ui/hud.gd`, `ui/screens.gd` | Máscaras de zorro (enteras/medias/manchadas), trazo de pincel dorado del dash, minimapa de papel, pausa, derrota con estadísticas. |
| Presentación | `shaders/paper_flash.gdshader`, `post_paper.gdshader`, `systems/shake_camera.gd` | Destello blanco papel al recibir daño, aviso frío, viñeta índigo, grano a 12 fps. |
| QA | `systems/qa_bot.gd`, `tests/` | Bot que juega solo (capturas, vídeo y partidas de humo). |

## Capas de colisión

| Capa | Uso |
|---|---|
| 1 world | Paredes, obstáculos, puertas cerradas |
| 2 player | Cuerpo de Nib |
| 3 enemy | Cuerpos enemigos |
| 4 player_hurtbox | Donde Nib recibe daño |
| 5 enemy_hurtbox | Donde los enemigos reciben daño |
| 6 player_projectile | Kunais |
| 7 enemy_projectile | Bocanadas de tinta |
| 8 pickup · 9 interactable · 10 pit | Reservadas (Fases 2–4) |

## Capas de dibujo (Main)

`Backdrop (-10)` → `Decals (-5, manchas)` → `Doors (-4)` → `Entities (y-sort)` →
`FX (20)` → luces aditivas (50) → HUD (CanvasLayer 10) → post-proceso (5) → pantallas (20).

## Próximos sistemas (Fases 2–4)

`UpgradeManager` + `ItemData` (objetos pasivos, activos con cargas, baratijas, sellos de lacre),
`SynergyData` (transformaciones de 3 objetos y pares), generador de mapa con semilla,
salas especiales (atril, Tienda del Sastre, sala secreta, Página Negra/Dorada), resto del
bestiario y La Archivista.
