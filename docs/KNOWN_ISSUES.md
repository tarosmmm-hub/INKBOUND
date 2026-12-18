# Problemas conocidos (Fase 1)

| # | Problema | Impacto | Plan |
|---|---|---|---|
| K1 | Las puertas llevan a la "misma" sala con una oleada más (de 3 a 6 ranas). | Esperado: aún no hay mapa. | Fase 3 (generador). |
| K2 | Sonidos sintetizados de prueba; no hay música. El audio no se pudo escuchar en la nube (sin tarjeta de sonido). | Hay que oírlo en tu PC. | Fase 5 (audio definitivo). |
| K3 | Las poses de caminar, idle, daño y muerte de Nib se construyen moviendo las piezas del documento (no son dibujos cuadro a cuadro). | Calidad de animación mejorable. | Dibujar cuadros clave de Nib v4 para cada acción y sustituir. |
| K4 | La dificultad no está ajustada (cantidad de ranas, bocanadas, daño por contacto). | Puede ser difícil. | Ajustar con tu playtest. |
| K5 | La sala siempre usa la misma distribución de obstáculos. | Poca variedad. | Fase 3 (salas modulares). |
| K6 | Al terminar las pruebas Godot avisa de objetos sin liberar ("ObjectDB instances leaked"). | Ninguno en el juego: solo afecta al cierre del runner. | Limpieza menor. |
| K7 | El bot de QA es simple y a veces se atasca o muere; solo sirve para capturas y partidas de humo. | Ninguno. | — |
| K8 | La Rana no esquiva obstáculos al elegir dónde saltar (se detiene contra ellos). | Menor. | Fase 4 (comprobar destino libre). |
| K9 | El dash dura 0,2 s y muestra sus 6 cuadros a 30 fps en lugar de 18 fps. | Decisión D7. | Validar en playtest. |
