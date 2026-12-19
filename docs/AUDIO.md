# Audio de INKBOUND (sonidos v2)

Los 26 efectos se sintetizan con `tools/audio/make_placeholder_sfx.py`, sin muestras de
terceros. Para regenerarlos:

```bash
python3 -I tools/audio/make_placeholder_sfx.py assets/_placeholder/audio
```

Siguen siendo provisionales (el audio definitivo es de la Fase 5), pero ya tienen la
dirección sonora del juego.

## Por qué se cambiaron

Los sonidos v1 eran **molestos**. Al medirlos salió esto:

| Medida (media de todos) | v1 | v2 |
|---|---|---|
| Centroide espectral (cuánto "brilla") | 1838 Hz | 576 Hz |
| Energía por encima de 2,5 kHz | 16,4 % | 2,0 % |
| Pico | −1,9 dBFS (todos igual) | −6 dBFS como máximo, distinto por sonido |
| Variantes por sonido | 1 | 3 |

Los peores eran:

| Sonido | Centroide | Energía por encima de 2,5 kHz | Problema |
|---|---|---|---|
| `frog_crouch` | 10 955 Hz | 89 % | siseo de ruido blanco |
| `enemy_hurt` / `enemy_death` | 4500–5400 Hz | 41–45 % | siseo agudo |
| `kunai_break` | — | — | tonos de cristal entre 2,3 y 4,2 kHz, en cada kunai |
| `kunai_throw` | 3051 Hz | — | se oye varias veces por segundo |

Además, todos los sonidos tenían el mismo volumen. Un roce de papel sonaba tan fuerte como
la muerte de Nib. Los barridos de seno "de arcade" tampoco encajaban con un mundo de papel
y tinta.

## Qué se analizó

**Tearaway (Media Molecule).** Es el referente más cercano: un mundo entero de papel.
- El sonido reacciona al movimiento del papel: se dobla, se arruga, se rasga, aletea
  ([Designing Sound](https://designingsound.org/2013/12/12/the-sound-of-tearaway/)).
- Las criaturas se hicieron con materiales de manualidades: papel, cartón, nudillos sobre
  cartón ([MCV, entrevista a Kenny Young](https://mcvuk.com/?p=77872);
  [MCV, Media Molecule y criaturas de cartón](https://mcvuk.com/development-news/video-media-molecule-at-an-audience-with-audio-game-changers/)).
- La música usa una docena de instrumentos de papel construidos para el juego
  ([La Hacienda Creative](https://www.lahaciendacreative.com/works/tearaway)).

**Fatiga auditiva en juegos de acción.**
- Lo que más cansa es la actividad aguda constante y los ataques repetitivos
  ([Creator Sounds Pro](https://creatorsoundspro.com/the-coming-audio-fatigue-problem-in-modern-games)).
- La repetición exacta de un mismo sonido cansa; se recomiendan variaciones
  ([Peachpit, repetición en audio de juegos](https://peachpit.com/articles/article.aspx?p=99043)).
- Basta con variaciones sutiles de tono, timbre y duración
  ([GameSpot, paisaje sonoro de PlanetSide 2](https://gamespot.com/articles/the-state-of-the-mmo-creating-a-soundscape-part-2/1100-6405824/)).
- El volumen se gestiona con una jerarquía, no con todo al máximo
  ([MCV, Crytek y la fatiga de oído](https://mcvuk.com/development-news/audio-loudness-for-gaming-the-battle-against-ear-fatigue)).

**Isaac y otros roguelites de disparo continuo.** No encontré un análisis publicado de sus
sonidos, así que solo se tomó el principio general del género: el disparo es lo que más
suena, así que debe ser corto, grave y discreto, y lo raro (objeto, transformación, sala
del tesoro) es lo que destaca.

## Dirección sonora: papelería, tinta, encuadernación y madera

Cada sonido se construye con cinco texturas "físicas":

| Textura | Cómo se sintetiza | Dónde se usa |
|---|---|---|
| Crujido de papel | granos de ruido de 2–6 ms, filtrados en banda (700–1800 Hz) | lanzar, pliegues de la rana, rasgarse al morir, golpe a Nib |
| Gota de tinta ("plop") | seno cuyo tono sube rápido y se apaga | impacto, escupitajo, tintero, burbujas de las puertas |
| Madera / libro | resonancias amortiguadas de 100–600 Hz con un chasquido grave | impactos, aterrizar, sello de lacre, puertas |
| Aleteo de papel | ruido con paso bajo y envolvente blanda | saltar, dash, barco, vela |
| Caja de música / hilo | cuerda pulsada (Karplus-Strong) y campanillas suaves pentatónicas | objeto, transformación, sala del tesoro, hilo rojo, morir |

## Reglas de mezcla

- **Jerarquía de volumen** según lo a menudo que suena (RMS objetivo de cada sonido):
  - Frecuentes (lanzar, romper, golpear, rana agachándose): de −31 a −25 dB.
  - Combate (saltos, dash, muertes): de −26 a −20 dB.
  - Momentos importantes (objeto, transformación, tesoro, morir): de −21 a −19 dB.
- Paso bajo general a 6 kHz y paso alto a 45 Hz. Pico máximo −6 dBFS. Fundidos de 2 ms al
  entrar y 20 ms al salir, para que no haya clics.
- **3 variantes** de cada sonido (`x.wav`, `x_2.wav`, `x_3.wav`). `AudioManager` elige una
  al azar sin repetir la anterior y además varía el tono.
- **Enfriamiento de 35 ms** por sonido: diez kunais que impactan a la vez suenan como un
  solo golpe, no como un zumbido.
- El volumen relativo va dentro de los archivos. Las llamadas a `AudioManager.play()` ya
  no llevan dB a mano, salvo el kunai que se rompe al final de su alcance (−6 dB).
  `MASTER_GAIN_DB` (+4 dB) compensa el margen que se deja en los archivos.

## Pruebas

`tests/unit/test_audio.gd` comprueba que:
- cada sonido tiene 3 variantes;
- ningún pico pasa de −6 dBFS;
- el enfriamiento evita apilar el mismo sonido en el mismo instante.

Para escucharlos hace falta tu PC: la nube no tiene tarjeta de sonido (K2).
