# Arquitectura de INKBOUND (v0.3, Fase 2)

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
| `RunManager` | Estado de la expedición (semilla, tiempo, estadísticas, objetos recogidos). Tres flujos de azar: `rng` (mapa), `combat_rng`, `item_rng`. Se reinicia en cada partida: nada persiste entre expediciones. |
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
| Sala | `rooms/combat_room.gd`, `door.gd`, `library_backdrop.gd`, `room_layout.gd` | 13×7 baldosas, 4 puertas. Entrar → sellar con tinta → charcos de aviso → enemigos → abrir. `start_treasure()`: sala del tesoro sin combate. Piso = 5 combates + 1 tesoro (`RunManager.floor_plan`, `Main.floor_plan`). |
| Efectos | `effects/ink_fx.gd`, `ink_stain.gd`, `ink_burst.gd`, `paper_scrap.gd` | Reglas de "Tinta viva": tinta negra pura, brillo dorado (aliada) o azul frío (enemiga), gotas satélite, papel roto al morir. |
| UI | `ui/hud.gd`, `ui/screens.gd` | Máscaras de zorro (enteras/medias/manchadas), trazo de pincel dorado del dash, tira del piso (salas visitadas, actual y tesoro), pausa, derrota con estadísticas. |
| Presentación | `shaders/paper_flash.gdshader`, `post_paper.gdshader`, `systems/shake_camera.gd` | Destello blanco papel al recibir daño, aviso frío, viñeta índigo, grano a 12 fps. |
| QA | `systems/qa_bot.gd`, `tests/` | Bot que juega solo (capturas, vídeo y partidas de humo). |

## Sistemas de la Fase 2: objetos

| Sistema | Archivos | Notas |
|---|---|---|
| Datos de objeto | `items/item_data.gd`, `resources/items/*.tres` | Tipo, rareza, calidad, familias, estadísticas (sumas y multiplicador), modificadores de kunai y script de efecto. |
| Catálogo | `items/item_catalog.gd` | Carga objetos, transformaciones y sinergias con `ResourceLoader.list_directory` (también en exportaciones). Sorteo determinista sin repetir. |
| Inventario | `items/inventory.gd` (hijo de Nib) | Pasivos, activo con cargas, baratija, sello. Recalcula estadísticas sobre una copia de `nib_stats.tres`, reconstruye la tubería de disparo, detecta transformaciones (3 de una familia) y sinergias, reparte eventos a los efectos. Muere con Nib: nada sobrevive a la expedición. |
| Efectos | `items/item_effect.gd`, `items/effects/*.gd` | Un `ItemEffect` por objeto/transformación con ganchos: añadido, quitado, entrar/limpiar sala, física, activar, ráfaga, golpe y fin de kunai. |
| Disparo | `combat/kunai_launcher.gd`, `kunai_modifier.gd`, `shot_spec.gd` | El lanzador convierte `ShotSpec` en kunais (carriles paralelos, abanico, retrasos), lleva la lista en vuelo y el presupuesto (160). `KunaiModifier`: extra, paralelo, abanico, perforar, rebotar, buscar, tamaño, etiquetas. |
| Kunai | `combat/kunai.gd` | Rebote por normal del rayo, giro hacia el enemigo más cercano, perforación, tamaño variable, motivo de fin (alcance, pared, enemigo, fusión). |
| Vida | `components/health_component.gd` | Guardas (`guards`) que pueden anular un golpe (Dedal, Grulla) y multiplicador de daño recibido (marca). |
| Estados de enemigo | `enemies/enemy.gd`, `enemy_status_fx.gd` | Arder, marcado, atrapado; cada IA llama a `tick_status()` y respeta `is_stunned()`. |
| Atril | `items/item_pedestal.gd` | Recoger al tocar; intercambio de activo/baratija/sello (hay que salir para volver a recoger). |
| UI | `ui/hud.gd`, `ui/debug_item_panel.gd` | Ranura del activo con cargas, baratija y sello; nombre y frase al recoger; anuncio de transformaciones y sinergias. Panel F1 de la sala sandbox. |

Eventos nuevos en `Events`: `kunai_volley`, `kunai_hit`, `kunai_finished`, `item_picked`,
`item_dropped`, `active_item_changed`, `active_item_used`, `trinket_changed`,
`seal_changed`, `transformation_gained`, `synergy_found`, `player_blocked_hit`.

**Añadir un objeto**: crear `resources/items/<id>.tres` (ItemData), su ícono en
`assets/items/` y, si hace algo más que estadísticas o modificadores de kunai, un script
que extienda `ItemEffect`. El catálogo lo recoge solo y la prueba de catálogo lo valida.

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
| 8 pickup | Atriles (detectan el cuerpo de Nib) |
| 9 interactable · 10 pit | Reservadas (Fases 3–4) |

## Capas de dibujo (Main)

`Backdrop (-10)` → `Decals (-5, manchas)` → `Doors (-4)` → `Entities (y-sort)` →
`FX (20)` → luces aditivas (50) → HUD (CanvasLayer 10) → post-proceso (5) → pantallas (20).

## Próximos sistemas (Fases 3–4)

Generador de mapa con semilla,
salas especiales (atril, Tienda del Sastre, sala secreta, Página Negra/Dorada), resto del
bestiario y La Archivista.
