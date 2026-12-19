# Registro de decisiones

| # | Fecha | Decisión | Motivo |
|---|---|---|---|
| D1 | 2026-12-13 | Godot 4.8-stable fijo. | Última estable; no se cambia a mitad de fase. |
| D2 | 2026-12-13 | Renderizador Compatibility. | 2D, máxima compatibilidad; igual que el entorno de QA en la nube. |
| D3 | 2026-12-18 | **El Reino Plegado sustituye al Carnaval Olvidado** (mundo, protagonista, enemigos, jefes, controles). | Elegido por Taro en tarjeta de decisión. Se mantienen las reglas de fondo: sin mejoras permanentes, un piso, calidad. |
| D4 | 2026-12-18 | Controles estilo Isaac: WASD mueve, flechas lanzan en 4 direcciones. | Documento de arte, página "Combate". |
| D5 | 2026-12-18 | Nib como rig por piezas a partir de los SVG del documento. | El documento lo pide ("animarlo con huesos en Godot") y permite caminar y lanzar a la vez. |
| D6 | 2026-12-18 | Animación cuantizada a cuadros (8/12/14 fps) en vez de interpolación suave. | Sensación de dibujo animado del documento. |
| D7 | 2026-12-18 | Dash de 0,2 s; sus 6 cuadros se muestran a 30 fps (el documento dice 18 fps = 0,33 s). | A 0,33 s el dash se sentía lento; se conserva la secuencia de cuadros. Pendiente de validar en playtest. |
| D8 | 2026-12-18 | El kunai se lanza en el cuadro "suelta" al pulsar (sin esperar los 2 cuadros de carga). | Respuesta inmediata; la carga se muestra entre lanzamientos al mantener la flecha. |
| D9 | 2026-12-18 | Objetos de estadística pura permitidos como minoría. | El catálogo del documento los incluye; la mayoría seguirá cambiando la forma de jugar. Pendiente de confirmar por Taro. |
| D10 | 2026-12-18 | Primer enemigo: Rana de Pliegue. | Aviso claro y ciclo de salto dibujado en el documento; prueba bien el dash. |
| D11 | 2026-12-18 | Kunai detecta paredes por rayo; Area2D solo para hurtboxes. | Area2D no detectaba StaticBody2D de forma fiable y un rayo evita atravesar paredes. |
| D12 | 2026-12-18 | Las pruebas desactivan el hit-stop. | Se mide en tiempo real y distorsiona simulaciones más rápidas que el reloj. |
| D13 | 2026-12-18 | Fuentes del documento: Fraunces (títulos) y DM Sans (texto), licencia OFL. | Coherencia con la dirección de arte. |
| D14 | 2026-12-18 | Fase 2 con 18 objetos: los que no dependen del mapa, la tienda ni los familiares, cubriendo los 4 tipos y al menos 3 objetos de cada familia de transformación. | El roadmap pide 12; con 18 las tres transformaciones son alcanzables. El resto espera a las fases 3–4 (`docs/ITEMS.md`). |
| D15 | 2026-12-18 | ~~Hasta el mapa de la Fase 3, cada sala limpia deja un atril.~~ **Sustituida por D26.** | Era temporal; daba demasiados objetos. |
| D16 | 2026-12-18 | Activo con **E** / gatillo derecho; sello con **Q** / gatillo izquierdo. | Espacio ya es el dash. |
| D17 | 2026-12-18 | El activo solo se usa con la carga completa y la gasta entera; +1 carga por sala limpia. Al coger otro activo, baratija o sello, el anterior queda en el atril. | Documento ("Carga de un activo") e Isaac. |
| D18 | 2026-12-18 | Las transformaciones se quedan aunque se suelte un objeto; con varias, Nib lleva todos los detalles a la vez. | Como en Isaac. |
| D19 | 2026-12-18 | La suerte sube la probabilidad de esquivar de la Grulla (+2,5 % por punto extra, máx. 35 %). | La suerte aún no tenía uso (no hay cofres). Pendiente de confirmar por Taro. |
| D20 | 2026-12-18 | Barco de Papel: el "+0,3 Velocidad" se aplica durante los 3 s de navegación. | El documento lo pone junto a "3 s invulnerable … y más rápido". |
| D21 | 2026-12-18 | Sello de lacre implementado: «Urgente» (del documento) en lugar del "Sello del Viento" de ejemplo. | «Urgente» está en el catálogo con texto exacto y funciona con los atriles. |
| D22 | 2026-12-18 | Origamista: dash +35 % de distancia, invulnerable todo el vuelo y 0,15 s al aterrizar. | El dash normal ya es invulnerable entero; el vuelo tenía que notarse. |
| D23 | 2026-12-18 | Presupuesto de 160 kunais en vuelo; la Nota al Pie no copia copias ni ráfagas de activos. | Evita cascadas con todas las sinergias. |
| D24 | 2026-12-18 | Flujos de azar separados: `combat_rng` (esquivar) e `item_rng` (atriles), aparte del `rng` del mapa. | La misma semilla dará el mismo mapa aunque cambien las tiradas de combate. |
| D25 | 2026-12-18 | El tintero-bomba se deja para la Fase 3. | En el documento es un consumible que rompe muros y abre salas secretas: va con el mapa. |
| D26 | 2026-12-19 | **Un objeto por piso, en una sala del tesoro.** Un piso tiene 5 salas de combate y 1 sala del tesoro; la semilla la pone en la 3.ª, 4.ª o 5.ª posición, nunca la primera ni la última. La sala del tesoro no tiene enemigos, tiene las puertas abiertas, luz dorada y un atril (dos con el Sello «Urgente»). Limpiar salas de combate ya no da objetos. Tras la última sala empieza el piso siguiente. | Lo pidió Taro. Es la regla de Isaac (una sala del tesoro por piso). Cuando llegue el mapa de la Fase 3, la sala del tesoro será una sala más del mapa. |
| D27 | 2026-12-19 | **Sonidos v2: papelería, tinta, encuadernación y madera**, más graves, con jerarquía de volumen, 3 variantes por sonido y un enfriamiento de 35 ms (`docs/AUDIO.md`). | Taro dijo que los v1 eran molestos. Medidos: eran agudos (centroide de 1838 Hz) y todos igual de fuertes. Referente: Tearaway. |
