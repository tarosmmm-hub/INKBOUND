# Informe de la Fase 2 — Objetos y sinergias

Fecha: 18/12/2026 · Godot 4.8-stable · Estado: **pendiente del playtest de Taro**
(el de la Fase 1 también sigue pendiente: ver punto 6).

![Todos los objetos a la vez](media/fase2_todos_los_objetos.jpg)

Vídeo con sonido (14 s, el bot de QA con todos los objetos): [`media/fase2_demo.mp4`](media/fase2_demo.mp4) ·
Origamista y Vela de Lectura: [`media/fase2_origamista_vela.jpg`](media/fase2_origamista_vela.jpg) ·
Sala sandbox: [`media/fase2_sandbox.jpg`](media/fase2_sandbox.jpg)

## 1. Archivos creados o cambiados

- **Sistema de objetos** (`scripts/items/`): `ItemData`, `ItemEffect`, `Inventory`,
  `ItemCatalog`, `ItemPedestal` (atril), `TransformationData`, `SynergyData` y
  12 efectos en `items/effects/` (objetos y transformaciones).
- **Disparo**: `KunaiLauncher` (sustituye al pool directo de `Main`), `KunaiModifier`;
  `Kunai` y `ShotSpec` ampliados (rebote, búsqueda, carriles paralelos, retrasos, tamaño).
- **Datos**: 18 objetos, 3 transformaciones y 2 sinergias en `resources/` (.tres editables),
  18 íconos del documento en `assets/items/` (`tools/art/build_item_icons.py`),
  10 sonidos placeholder nuevos.
- **Cambios**: vida con guardas y multiplicador de daño; estados de enemigo (arde, marcado,
  atrapado); Nib con inventario, activo/sello y aspecto de transformación; HUD con ranuras
  y anuncios; bot de QA que recoge atriles y usa activos; Input Map (E y Q).
- **Sala sandbox** `scenes/main/sandbox.tscn` con el selector de depuración (F1).
- **Pruebas**: 8 suites nuevas. **Documentación**: `ITEMS.md`, `PLAYTEST_FASE2.md`,
  arquitectura, decisiones D14–D25 y problemas conocidos K10–K17.

## 2. Funcionalidades implementadas

- **Cuatro tipos del documento**: pasivos (se acumulan), un activo con cargas que se
  recargan al limpiar salas, una baratija y un sello de lacre de un solo uso.
- **18 objetos** (el roadmap pedía 12): Plumín de Acero, Pluma de Ganso, Nota al Pie,
  Aguja de Plata, Hilo Rojo, Dedal de Costurera, Grulla de la Suerte, Rana de Bolsillo,
  Estrella de Papel, Tijeras Plegables, Polilla Prensada, Sello del Encuadernador,
  Corazón Plegado, Tintero de Bolsillo, Vela de Lectura, Barco de Papel, Clip Oxidado y
  Sello «Urgente». Detalle y números en [`ITEMS.md`](ITEMS.md).
- **Modificadores de kunai**: varios en paralelo (Tijeras), perforante (Aguja), rebote
  (Rana), rastreador (Polilla), marca (Sello), fusión (Clip), copias retrasadas (Nota).
- **Transformaciones** con cambio de aspecto: El Copista (trazo de tinta que daña),
  El Encuadernado (red de hilo que atrapa) y El Origamista (dash convertido en vuelo).
- **Sinergias de pares** del documento: Nota al Pie + Tijeras (cuatro trayectorias) y
  Rana de Bolsillo + Clip Oxidado (kunais gigantes).
- **Atril**: "Nib levanta el objeto sobre la cabeza y aparece su nombre con la frase
  corta" (el efecto no se explica, como pide el documento). Cambiar de activo deja el
  anterior en el atril. El atril sale **una vez por piso, en la sala del tesoro** (ver la
  actualización al final).
- **HUD**: ranura del activo con barra de cargas (dorada cuando está lista), baratija,
  sello y las teclas E/Q; anuncios de transformación y sinergia.
- **Sala sandbox**: selector con los 18 íconos, estadísticas en vivo, progreso de cada
  familia, ranas a demanda, recargar, atril al azar e invulnerabilidad.
- **Determinismo**: los atriles salen de la semilla de la expedición con su propio flujo
  de azar; nada del inventario sobrevive a la expedición.

## 3. Pruebas realizadas

| Prueba | Cómo |
|---|---|
| Catálogo válido (ids, íconos, cargas, familias, 4 tipos, 3 familias alcanzables, sorteo determinista) | `unit/test_item_catalog.gd` |
| Una prueba por objeto | `test_items_stats`, `test_items_kunai`, `test_items_defense`, `test_items_active` (con controles sin el objeto) |
| Una prueba por transformación y por sinergia | `test_transformations`, `test_items_kunai` |
| Atril, intercambio, recompensa al limpiar, Sello «Urgente» | `test_pedestal` |
| Al terminar la expedición el inventario y los modificadores quedan vacíos | `test_pedestal::test_new_run_starts_with_empty_inventory` |
| Todos los objetos a la vez 60 s con oleadas continuas | `test_all_items` |
| Partida de humo normal (90 s) y con todos los objetos (60 s) | `tests/run_all.sh` |
| Capturas y vídeo | Movie Maker de Godot bajo Xvfb |

## 4. Resultados reales

- `Results: 788 passed, 0 failed` (eran 469 en la Fase 1), 0 scripts rotos, 0 errores de
  script en pruebas y partidas de humo.
- **Todos los objetos 60 s**: máximo 19 kunais simultáneos (presupuesto 160), máximo 563
  nodos, 78 enemigos derrotados, 0 kunais descartados, Nib en pie, sin bloqueos.
- **Humo con todos los objetos**: 42 enemigos y 8 salas en 60 s. **Humo normal**: el bot
  recoge el objeto del atril y, como en la Fase 1, cae en la segunda sala.
- Comprobado, entre otras cosas: las Tijeras sacan dos kunais a 30 px; sin la Aguja el
  kunai se para en el primer enemigo y con ella atraviesa a los dos; el kunai rebota sin
  atravesar la pared; sin la Polilla el kunai pasa de largo y con ella gira y acierta;
  marcado: 4 + 8 de daño; la copia de la Nota sale a los 0,5 s con ×0,4 y no se copia;
  el hilo corta con menos daño que un kunai; el Clip funde dos kunais (7 de daño, ×1,3)
  pero no los de la misma ráfaga; Dedal bloquea uno por sala; la Grulla esquiva ~10 %
  en 1 500 golpes; el Tintero lanza 8 en 8 direcciones y se recarga con 3 salas; la Vela
  quema 6 tics solo a los cercanos; el Barco da 3 s de invulnerabilidad y velocidad; las
  transformaciones necesitan 3 objetos, se anuncian una vez y no se pierden.

## 5. Errores detectados y corregidos

- La Nota al Pie no copiaba el primer lanzamiento: el inventario se conectaba al lanzador
  tarde (en su primer cuadro de física) → los efectos reciben las ráfagas por `Events`.
- La prueba de estrés reiniciaba la sala cada cuadro y nunca llegaban enemigos.
- El bot de QA se quedaba atascado contra una pila de libros camino del atril → rodea
  obstáculos y abandona un atril inalcanzable.
- El trazo del Copista era demasiado grueso y tapaba la sala → trazo de pincel más fino
  que se seca.
- Con varias transformaciones solo se veía la última → Nib lleva todos los detalles.

## 6. Pendiente

Ver [`KNOWN_ISSUES.md`](KNOWN_ISSUES.md) (K10–K17). Lo más importante:

- **Tus dos playtests**: [`PLAYTEST_FASE1.md`](PLAYTEST_FASE1.md) y
  [`PLAYTEST_FASE2.md`](PLAYTEST_FASE2.md). La regla del roadmap pedía cerrar la sensación
  de la Fase 1 antes de ampliar; seguí porque lo pediste, así que conviene jugar ambos.
- Confirmar las decisiones D19 (suerte → Grulla), D20 (Barco) y D26 (un objeto por piso).
- El aspecto de las transformaciones y el atril están dibujados por código (K11).

## 7. Siguiente fase recomendada

Tras tu playtest y los ajustes de balance: **Fase 3 — mapa procedural con semilla**
(salas normales, atril, Tienda del Sastre, sala secreta con tintero-bomba, jefe; llaves de
lomo y pliegos). Con el mapa entran los objetos que esperan (Marcapáginas, Lupa, Índice,
Botón de Hueso…) y la sala del tesoro pasa a ser una sala del mapa.

## 8. Actualización (2026-12-19): sala del tesoro y sonidos v2

Pedido de Taro: "que haya un ítem por piso, en una sala del tesoro" y "cambiar todos los
sonidos, que son muy hostigantes".

**Un objeto por piso (D26).**
- Cada piso tiene 5 salas de combate y 1 sala del tesoro. La semilla la pone en la 3.ª, 4.ª
  o 5.ª posición (`RunManager.floor_plan`).
- La sala del tesoro no tiene enemigos, tiene las puertas abiertas, luz dorada, el aviso
  "Sala del tesoro", un sonido propio y un atril (dos con el Sello «Urgente»).
- Limpiar salas de combate ya no da objetos. Tras la sexta sala empieza el piso siguiente,
  con el anuncio "Piso N".
- El minimapa es ahora una tira con las salas del piso: visitadas, la actual en lacre y el
  tesoro con un libro dorado.
- Pruebas: `integration/test_treasure_room.gd`. Comprueba:
  - un tesoro por piso, en 39 semillas × 3 pisos;
  - mismo plan y mismo objeto con la misma semilla;
  - las salas de combate no tienen atril;
  - un solo objeto por piso en dos pisos seguidos;
  - la dificultad solo sube con salas de combate;
  - con «Urgente» salen dos atriles;
  - la tira del HUD.

**Sonidos v2 (D27).** El análisis, las fuentes y las reglas están en
[`AUDIO.md`](AUDIO.md).
- Son 26 sonidos nuevos, cada uno con 3 variantes, hechos con texturas de papel, tinta,
  madera y caja de música.
- Centroide medio de 1838 a 576 Hz; energía por encima de 2,5 kHz del 16,4 % al 2,0 %.
- Jerarquía de volumen y enfriamiento de 35 ms.
- Pruebas en `unit/test_audio.gd`.

**Resultados.**
- `Results: 1361 passed, 0 failed`, 0 scripts rotos.
- Humo normal: el bot cae en la segunda sala, antes de llegar al tesoro.
- Humo con todos los objetos: 42 enemigos, 8 salas, llega al piso 2.
- Captura: [`media/fase2_tesoro.jpg`](media/fase2_tesoro.jpg).
