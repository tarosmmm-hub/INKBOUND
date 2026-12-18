# INKBOUND — Documento de arquitectura (v0.1)

Motor: **Godot 4.8-stable** · Lenguaje: **GDScript con tipado estático estricto** · Estado: propuesta para aprobación

## 1. Principios

1. **Datos fuera del código.** Armas, objetos, pigmentos, enemigos, habitaciones y tablas de botín son `Resource` (`.tres`). Diseñar un objeto nuevo no debería requerir tocar sistemas centrales.
2. **Componentes pequeños, composición sobre herencia.** Un enemigo = cuerpo + `HealthComponent` + `Hurtbox` + IA propia + presentación. Nada de "scripts dios".
3. **Lógica separada de presentación.** La lógica emite señales (`damaged`, `died`, `shot_fired`); la capa visual (animación, partículas, sonido, *screen shake*) escucha. Permite testear la lógica sin pantalla y sustituir placeholders por arte final sin tocar gameplay.
4. **Determinismo donde importa.** Toda aleatoriedad de la expedición pasa por `RunRng` con semilla. Misma semilla → mismo mapa, mismos objetos, mismos encuentros.
5. **Testeable sin pantalla.** El generador de mapas, el cálculo de modificadores de proyectiles y las sinergias son clases puras (`RefCounted`) sin dependencia de escena.
6. **Advertencias de tipado como errores.** En `project.godot`: `untyped_declaration`, `unsafe_*` e `inferred_declaration` configurados como error/aviso para forzar el tipado.

## 2. Configuración del proyecto

| Ajuste | Valor propuesto | Motivo |
|---|---|---|
| Renderizador | **Compatibility (OpenGL 3)** | Juego 2D: no necesita Forward+. Máxima compatibilidad con PCs modestos y es el mismo renderizador con el que puedo hacer QA visual en la nube. Shaders 2D (papel, grano, viñeta) funcionan igual. |
| Resolución base | 1920×1080, stretch `canvas_items`, aspect `expand` | Arte dibujado a mano en alta resolución (no pixel art). |
| Física | 60 Hz, Godot Physics 2D | Suficiente para top-down; Jolt solo aplica a 3D. |
| Animación de personajes | Dibujada "a dos" (12 fps) sobre juego a 60 fps | Recurso clásico de los años 30; ahorra la mitad de fotogramas sin perder fluidez de control. |
| Cámara | Habitación fija por pantalla con transición deslizante entre salas (estilo Isaac); leve seguimiento dentro de salas grandes | Lectura clara del combate. |

## 3. Estructura de carpetas

Se adopta la estructura del master prompt con tres añadidos (`autoload/`, `components/`, `docs/`):

```
res://
  assets/        characters/ enemies/ bosses/ environments/ weapons/ effects/ ui/ audio/ fonts/
                 _placeholder/   ← TODO placeholder vive aquí, marcado, nunca mezclado con arte final
  scenes/        player/ enemies/ bosses/ rooms/ biomes/ ui/ effects/ projectiles/ main/
  scripts/       autoload/ components/ player/ combat/ enemies/ bosses/ procedural/
                 progression/ items/ systems/ ui/
  resources/     weapons/ pigments/ items/ synergies/ enemies/ rooms/ loot_tables/
  shaders/       post/ (grano, viñeta, papel, parpadeo) · materials/ (contorno tinta, flash de daño, disolución)
  data/          tablas CSV/JSON importables (balance)
  tests/         unit/ integration/ procedural/ visual/ (capturas de referencia)
  docs/          ARCHITECTURE.md ITEMS_CATALOG.md DECISIONS.md KNOWN_ISSUES.md ART_PIPELINE.md
```

Convenciones: archivos `snake_case`, clases `PascalCase` con `class_name`, señales en pasado (`died`, `room_cleared`), constantes `UPPER_CASE`.

## 4. Autoloads (singletons) — mínimos y justificados

| Autoload | Responsabilidad | Persistencia |
|---|---|---|
| `Events` | Bus de señales **solo** para eventos globales de juego (`enemy_killed`, `item_picked`, `room_entered`, `run_ended`). La comunicación local usa señales directas. | — |
| `RunManager` | Estado de la expedición actual: semilla, `RunRng`, objetos, pigmentos, monedas, estadísticas. Se destruye y recrea en cada partida → garantiza que nada sobrevive entre expediciones (regla 1). | Por partida |
| `SaveManager` | Solo desbloqueos de catálogo, ajustes y estadísticas históricas. **Nunca** estadísticas de poder (regla 2). Archivo versionado `user://save.json`. | Permanente |
| `AudioManager` | Buses (Master/Music/SFX/UI), pool de `AudioStreamPlayer`, crossfade de música por estado (exploración/combate/jefe). | — |
| `UIManager` | Pila de pantallas (menú, pausa, tienda, victoria). | — |
| `PoolManager` | Pools de proyectiles e impactos. | — |

## 5. Sistemas principales

### 5.1 Componentes reutilizables (`scripts/components/`)
- `HealthComponent` — vida, `damaged(info)`, `healed`, `died`; i-frames opcionales.
- `HitboxComponent` / `HurtboxComponent` (`Area2D`) — quien hace daño / quien lo recibe. Transportan un `DamageInfo` (cantidad, origen, dirección, etiquetas, pigmento).
- `VelocityComponent` — aceleración/fricción configurables; usado por jugador y enemigos.
- `StatusEffectComponent` — ralentización, quemadura de tinta, marca, etc., con reglas de acumulación explícitas.
- `FlashComponent`, `KnockbackComponent`, `LootDropComponent`.

### 5.2 Jugador (`PlayerController`)
Máquina de estados pequeña: `Idle`, `Move`, `Dash`, `Hit`, `Dead`. Movimiento 8 direcciones con aceleración/deceleración (curvas en `PlayerStats` Resource), apuntado independiente al cursor, *input buffering* del dash (~100 ms) y *coyote* de disparo. Soporte de mando previsto en el Input Map desde el día 1 (stick derecho = apuntar).

### 5.3 Combate: arma, proyectiles y modificadores (corazón del juego)
- `WeaponData` (Resource) del **Ink Blaster**: cadencia, velocidad, daño, dispersión, alcance, escena de proyectil, sonidos. Es la **única** arma.
- En cada disparo se construye un `ShotSpec` (datos puros: nº de proyectiles, ángulo, velocidad, daño, etiquetas como `explosive`, `piercing`, `homing`, `bouncing`, pigmentos activos).
- **Tubería de modificadores**: cada objeto aporta `ProjectileModifier` (Resource) con prioridad. `ShotSpec` pasa por la tubería en orden determinista → el arma dispara. Así "proyectiles explosivos" + "las explosiones dejan charco" + "más velocidad" se componen sin código especial.
- **Ganchos de eventos** (`ItemEffect`): `on_shot`, `on_hit`, `on_kill`, `on_dash`, `on_damaged`, `on_room_clear`, `on_tick`. Ej.: *El Minuto Robado* cuenta impactos en `on_hit`; *El Sombrero del Ilusionista* escucha `on_dash`.
- **Protección contra cascadas**: los proyectiles/explosiones generados por efectos llevan `generation` (profundidad). Límite configurable (p. ej. 2) para impedir bucles infinitos entre sinergias.
- `ProjectileSystem` con pooling; proyectiles como `Area2D` con movimiento propio (sin `RigidBody`), comportamiento por estrategias (`LinearMotion`, `HomingMotion`, `BounceMotion`).

### 5.4 Objetos, sinergias y pigmentos
- `ItemData`: id, nombre, rareza, descripción, icono, lista de `ItemEffect` y `ProjectileModifier`, etiquetas (`tags`) y `pool` (tesoro/tienda/élite/jefe).
- `UpgradeManager` (dentro de la expedición): aplica/retira efectos, recalcula la tubería, mantiene inventario. Al acabar la expedición se vacía entero (test automático).
- `SynergyData`: requisitos (ids o etiquetas) → efecto adicional. Se evalúan al recoger objetos; documentadas en `ITEMS_CATALOG.md`.
- `PigmentSystem`: `PigmentData` (color, identidad visual, comportamiento al impactar) + `PigmentComboData` (par → efecto combinado). Los pigmentos se aplican vía la misma tubería, así que objetos y pigmentos se combinan sin acoplarse. Añadir un pigmento = un `.tres` nuevo.

### 5.5 Enemigos y jefe
- IA **propia por enemigo** (requisito), construida sobre una pequeña base común de utilidades (no una IA genérica): `TinSoldierAI`, `PopcornGremlinAI`, etc. Cada una es una máquina de estados con estados explícitos `Anticipate → Attack → Recover` para garantizar telegrafiado legible.
- `EnemyData` Resource: vida, velocidad, daño, valor de botín, escena.
- `BossController` para The Ringmaster: fases como Resources (`BossPhaseData`: umbral de vida, lista de patrones, pesos); patrones como escenas/scripts independientes (`AttackPattern`). Transiciones de fase con invulnerabilidad y animación.

### 5.6 Generación procedural (`scripts/procedural/`)
1. `ProceduralMapGenerator` (clase pura): rejilla tipo Isaac (p. ej. 9×9), expansión por BFS desde la sala inicial con la semilla de `RunRng` → `MapLayout` (datos: celdas, tipo de sala, puertas).
2. Asignación de salas especiales por reglas: jefe = callejón sin salida más lejano; tesoro/tienda en callejones; élite a distancia media; descanso antes del jefe.
3. `MapValidator`: conectividad total, jefe alcanzable, puertas simétricas, cuotas de salas especiales. **Cada mapa generado se valida**; si falla se regenera (y se registra).
4. `RoomManager` instancia la sala (`RoomTemplate` escena + `RoomData`) elegida del pool del bioma, coloca puertas (`DoorController`) y delega en el controlador de sala (`CombatRoom`, `TreasureRoomController`, `ShopController`, `EventRoomController`).
5. `EnemySpawner` elige encuentros de `EncounterData` según profundidad/dificultad.

### 5.7 Flujo de una sala de combate
`room_entered` → puertas se cierran → anticipación de spawn (charcos de tinta) → enemigos → `HealthComponent.died` de todos → `room_cleared` → puertas se abren → recompensa. Salas no combativas no cierran puertas.

## 6. Capas de colisión

| Capa | Uso |
|---|---|
| 1 World | Paredes, obstáculos |
| 2 Player | Cuerpo del jugador |
| 3 Enemy | Cuerpos enemigos |
| 4 PlayerHurtbox | Recibe daño del jugador |
| 5 EnemyHurtbox | Recibe daño de enemigos |
| 6 PlayerProjectile | Proyectiles del jugador |
| 7 EnemyProjectile | Proyectiles enemigos |
| 8 Pickup | Objetos, monedas |
| 9 Interactable | Puertas, pedestales, tienda |
| 10 Flying | Enemigos voladores (ignoran obstáculos bajos) |

## 7. Presentación: el "look años 30"

- **Post-proceso** (`shaders/post/`): grano de película animado, viñeta, leve parpadeo de exposición, motas/rayas ocasionales, desaturación cálida configurable. Activable/desactivable en opciones (accesibilidad).
- **Material de personajes**: flash blanco de impacto, contorno de tinta opcional, efecto "squash & stretch" **solo como complemento**, nunca como sustituto de animación dibujada.
- **Fondos**: capas pintadas (suelo, decorado, primer plano) + textura de papel multiplicada.
- **Animación**: `AnimatedSprite2D` con `SpriteFrames` por personaje para animación frame a frame; `AnimationPlayer` para sincronizar hitboxes, sonidos y eventos con fotogramas concretos.

## 8. Pipeline de assets (resumen; detalle en `docs/ART_PIPELINE.md` en Fase 1)

- **Personajes/enemigos**: Krita (animación) o Aseprite → exportar *sprite sheets* PNG + JSON con nombres de animación (`idle`, `walk`, `shoot`, `hit`, `dash`, `death`…). Script de importación en Godot que crea/actualiza `SpriteFrames` automáticamente desde el JSON.
- **Fondos**: Krita → PNG por capa.
- **Nomenclatura**: `<entidad>_<animacion>_<dirección>.png`, p. ej. `tin_soldier_walk_down.png`.
- **Placeholders**: siempre en `assets/_placeholder/`, con marca visual "PLACEHOLDER" y listados en `KNOWN_ISSUES.md`. Si se reemplaza el archivo con el mismo nombre en la carpeta final, el juego lo toma sin cambios de código.
- **Audio**: WAV para SFX (cortos), OGG para música; normalizados a -14 LUFS (música) y picos de -1 dBTP.

## 9. Estrategia de pruebas

| Tipo | Herramienta | Ejemplos |
|---|---|---|
| Unitarias | GUT (si es compatible con 4.8) o runner propio headless | Daño, i-frames, tubería de modificadores, acumulación de estados, sinergias |
| Procedurales | Script headless masivo | 10 000 semillas: conectividad, jefe alcanzable, puertas simétricas, distribución de salas |
| Integración | Escenas de prueba headless con entradas simuladas | El jugador dispara → el enemigo muere → la sala se abre |
| Visual | Xvfb + capturas PNG / GIF | Comparar cada fase; detectar regresiones visuales |
| Jugabilidad | **Taro jugando en su PC** + checklist | Feel del movimiento, dash, disparo |

Todas las pruebas automáticas se lanzan con un único comando (`tests/run_all.sh`) y devuelven código de salida ≠ 0 si algo falla.
