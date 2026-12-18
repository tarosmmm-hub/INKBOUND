# INKBOUND — Registro de decisiones de diseño

| # | Fecha | Decisión | Motivo | Estado |
|---|---|---|---|---|
| D1 | 2026-12-13 | Godot **4.8-stable** como versión fija del proyecto. | Última estable verificada; no se actualizará a mitad de fase. | Propuesta |
| D2 | 2026-12-13 | Renderizador **Compatibility**. | Juego 2D; máxima compatibilidad de hardware; idéntico al entorno de QA visual en la nube. | Propuesta |
| D3 | 2026-12-13 | Animación de personajes a 12 fps ("a dos") sobre juego a 60 fps. | Autenticidad años 30 y reducción a la mitad de dibujos necesarios. | Propuesta |
| D4 | 2026-12-13 | Proyectiles con `ShotSpec` + tubería de modificadores con prioridad y límite de generación. | Sinergias componibles y deterministas sin bucles infinitos. | Propuesta |
| D5 | 2026-12-13 | `RunManager` se recrea por expedición; `SaveManager` nunca guarda poder del jugador. | Garantiza reglas fundamentales 1 y 2 por arquitectura, no por disciplina. | Propuesta |
| D6 | 2026-12-13 | Primer enemigo del vertical slice: **Tin Soldier**. | Cuerpo a cuerpo con anticipación clara: mejor prueba del dash y del feel defensivo. El Popcorn Gremlin (a distancia) entra en Fase 4. | Propuesta |
| D7 | 2026-12-13 | Jugador con 4 direcciones de animación + espejo (en vez de 8). | Reduce ~50 % el coste de animación sin perder lectura; se puede ampliar. | Propuesta |
| D8 | 2026-12-13 | Cámara: sala fija con transición deslizante entre salas. | Lectura de combate clara, coherente con la inspiración Isaac. | Propuesta |
