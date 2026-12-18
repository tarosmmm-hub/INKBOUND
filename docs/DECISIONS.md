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
