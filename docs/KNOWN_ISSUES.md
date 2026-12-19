# Problemas conocidos (Fases 1 y 2)

| # | Problema | Impacto | Plan |
|---|---|---|---|
| K1 | Las puertas llevan a la "misma" sala (combate o tesoro, en el orden del piso) con una oleada más (de 3 a 6 ranas). | Esperado: aún no hay mapa. | Fase 3 (generador). |
| K2 | Sonidos sintetizados (v2, más suaves y acordes al papel: `docs/AUDIO.md`); no hay música. No se pudieron escuchar en la nube (no hay tarjeta de sonido): solo se midieron. | Hay que oírlos en tu PC y decir cuáles siguen molestando. | Ajustar con tu opinión; audio definitivo en la Fase 5. |
| K3 | Las poses de caminar, idle, daño y muerte de Nib se construyen moviendo las piezas del documento (no son dibujos cuadro a cuadro). | Calidad de animación mejorable. | Dibujar cuadros clave de Nib v4 para cada acción y sustituir. |
| K4 | La dificultad no está ajustada (cantidad de ranas, bocanadas, daño por contacto). | Puede ser difícil. | Ajustar con tu playtest. |
| K5 | La sala siempre usa la misma distribución de obstáculos. | Poca variedad. | Fase 3 (salas modulares). |
| K6 | Al terminar las pruebas Godot avisa de objetos sin liberar ("ObjectDB instances leaked"). | Ninguno en el juego: solo afecta al cierre del runner. | Limpieza menor. |
| K7 | El bot de QA es simple y a veces se atasca o muere; solo sirve para capturas y partidas de humo. | Ninguno. | — |
| K8 | La Rana no esquiva obstáculos al elegir dónde saltar (se detiene contra ellos). | Menor. | Fase 4 (comprobar destino libre). |
| K9 | El dash dura 0,2 s y muestra sus 6 cuadros a 30 fps en lugar de 18 fps. | Decisión D7. | Validar en playtest. |
| K10 | **El playtest de la Fase 1 sigue pendiente**: la Fase 2 se construyó encima sin tu feedback de sensación. | Puede haber que reajustar cosas de las dos fases a la vez. | Jugar `PLAYTEST_FASE1.md` y `PLAYTEST_FASE2.md` juntos. |
| K11 | El aspecto de las transformaciones (pluma, puntadas, alas), el atril y los estados (llamas, sello, hilo) están dibujados por código, no son dibujos del documento. | Provisional. | Dibujar a Nib transformado y el atril (el documento tiene a Nib transformado: falta despiezarlo). |
| K12 | Si sales de la sala del tesoro sin coger el objeto, lo pierdes: no se puede volver atrás. | Menor: aún no hay mapa. | Fase 3 (se podrá volver a la sala). |
| K13 | Balance de objetos sin ajustar (daños del hilo, del trazo, rebotes, giro de la Polilla, cargas). | Puede haber objetos flojos o demasiado fuertes. | Ajustar con tu playtest; todos los números están en `docs/ITEMS.md`. |
| K14 | Con muchos objetos a la vez la pantalla se llena de trazos e hilos. | Legibilidad. | Revisar en playtest (grosor, duración, transparencia). |
| K15 | El efecto exacto de cada objeto no se explica en el juego (solo nombre y frase), como en Isaac y el documento. La sala sandbox sí lo muestra. | Decisión de diseño. | — |
| K16 | 26 objetos del documento sin implementar (necesitan mapa, tienda, familiares…). | Esperado. | Fases 3–4 (`ITEMS.md`). |
| K17 | Los pisos solo se distinguen por el número: misma sala, mismas ranas, sin jefe. | Esperado. | Fases 3–4 (mapa, biomas, jefe). |
