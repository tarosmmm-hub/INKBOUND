# Placeholders

Todo lo que hay en esta carpeta es **temporal** y no es arte ni audio final.

| Recurso | Origen | Sustituir por |
|---|---|---|
| `audio/*.wav` | Sintetizados por `tools/audio/make_placeholder_sfx.py` (sin muestras de terceros) | SFX definitivos (compositor o librería con licencia) |

Para sustituir un sonido basta con dejar el archivo definitivo con el mismo nombre lógico
y actualizar la ruta en `scripts/autoload/audio_manager.gd` (constante `SFX`).
