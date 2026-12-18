# Objetos implementados (Fase 2)

Datos en `resources/items/<id>.tres` (editables en el inspector de Godot); comportamiento
especial en `scripts/items/effects/`. Íconos del documento en `assets/items/`.
Familias: **C** = Copista, **E** = Encuadernado, **O** = Origamista.

| Objeto | Tipo | Fam. | Efecto implementado | Números ajustables |
|---|---|---|---|---|
| Plumín de Acero | Pasivo | C | +1 Daño | `damage_add` |
| Pluma de Ganso | Pasivo | C | +0,5 Cadencia, +1 Alcance | `fire_rate_add`, `range_add` |
| Nota al Pie | Pasivo | C | Cada lanzamiento suelta 0,5 s después una copia pequeña que repite su vuelo (×0,4 daño) | `DELAY`, `DAMAGE_MULT` |
| Aguja de Plata | Pasivo | E | +0,2 Vel. kunai; los kunais atraviesan enemigos | `pierce` = 99 |
| Hilo Rojo | Pasivo | E | Cada ráfaga queda unida a la anterior con un hilo que corta (35 % del daño cada 0,3 s) | `DAMAGE_RATIO`, `MAX_LENGTH` |
| Dedal de Costurera | Pasivo | E | Bloquea el primer golpe de cada sala | — |
| Grulla de la Suerte | Pasivo | O | +1 Suerte; 10 % de esquivar (+2,5 % por punto de suerte extra, máx. 35 %) | `BASE_CHANCE`, `PER_LUCK` |
| Rana de Bolsillo | Pasivo | O | Los kunais rebotan en las paredes (3 veces) | `bounces` |
| Estrella de Papel | Pasivo | O | +2 Suerte | `luck_add` |
| Tijeras Plegables | Pasivo | — | ×0,8 Daño; dos kunais en paralelo | `damage_mult`, `lane_gap` |
| Polilla Prensada | Pasivo | — | −0,3 Vel. kunai; los kunais buscan al enemigo más cercano | `homing` (rad/s) |
| Sello del Encuadernador | Pasivo | — | +0,5 Daño; el golpe marca 4 s y el marcado recibe doble daño | `MARK_TIME` |
| Corazón Plegado | Pasivo | — | +1 Máscara (llega llena) | `masks_add` |
| Tintero de Bolsillo | Activo (3 cargas) | — | Lanza 8 kunais en todas direcciones (con los modificadores de los demás objetos) | `max_charges` |
| Vela de Lectura | Activo (2 cargas) | — | Los enemigos a menos de 380 px arden 3 s (6 tics de 0,45 × daño) | `RADIUS`, `TICK_RATIO` |
| Barco de Papel | Activo (2 cargas) | O | 3 s invulnerable y +0,3 de velocidad | `SECONDS`, `buffs/barco_papel_buff.tres` |
| Clip Oxidado | Baratija | E | Dos kunais de ráfagas distintas que se tocan se juntan en uno ×1,3 de tamaño con el daño sumado | `MAX_SIZE` |
| Sello «Urgente» | Sello de lacre | — | Un solo uso: el próximo atril trae dos objetos y te quedas con ambos | — |

Tipos (documento, "Lo que tomamos de Isaac"): los **pasivos** se acumulan sin límite;
hay **un activo** (se usa con E con la carga completa; cada sala limpia suma una carga; al
coger otro, el anterior queda en el atril), **una baratija** y **un sello** (Q, un solo uso).

## Transformaciones (3 objetos de la misma familia)

| Transformación | Aspecto | Poder |
|---|---|---|
| El Copista | Pluma clavada en la máscara, capa manchada | Los kunais dejan un trazo de tinta 2 s que daña a quien lo pisa (25 % del daño cada 0,35 s) |
| El Encuadernado | Capa cosida con hilo rojo | Cada kunai que cae o choca deja una puntada 3 s; las puntadas cercanas se cosen y el hilo atrapa 1,2 s al enemigo que lo cruza |
| El Origamista | Alas de grulla | El dash es un vuelo: +35 % de distancia, invulnerable todo el vuelo y 0,15 s al aterrizar |

Las transformaciones no se pierden al soltar un objeto (como en Isaac).

## Sinergias de pares

| Par | Resultado |
|---|---|
| Nota al Pie + Tijeras Plegables | Cada uno de los dos kunais deja su copia: cuatro trayectorias por disparo (surge sola de la combinación) |
| Rana de Bolsillo + Clip Oxidado | Kunais gigantes: los kunais que ya rebotaron también se juntan con los de su ráfaga, crecen ×1,6 y ganan un rebote |

## Modificadores de kunai (tubería de disparo)

`KunaiModifier` (`scripts/combat/kunai_modifier.gd`) es un recurso configurable: kunais
extra en paralelo o en abanico (Tijeras; un objeto "triple" sería `extra_count = 2`),
perforante (Aguja), rebote (Rana), rastreador (Polilla), tamaño y etiquetas (marca del
Sello). El **tintero-bomba** del roadmap se deja para la Fase 3: en el documento es un
consumible que rompe muros y abre la sala secreta, así que va con el mapa.

## Objetos del documento que quedan para más adelante

Necesitan sistemas de las fases 3–4: Marcapáginas Rojo (volver a la última sala), Lupa del
Archivista e Índice (mapa y salas secretas), Lámpara Plegada, Sobre Lacrado, Botón de Hueso
(tienda), Ojo de Tinta, Pliegos, Llave de Lomo, Página Perdida, los familiares (Pez de
Papel, Polilla Lectora, Gota Huérfana) y el resto de raros (Origami a Medio Doblar, Fe de
Erratas, Tachón, Tinta Invisible, Página Arrugada, Lomo Descosido, Tintero Volcado,
Marcador Fluorescente, Firma del Autor, Grulla Número Mil, Separador Fantasma, Cuento para
Dormir, Libro sin Título).
