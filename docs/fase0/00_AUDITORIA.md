# INKBOUND — Fase 0: Informe de auditoría del entorno

Fecha: 13 de diciembre de 2026 · Estado: **pendiente de aprobación de Taro**

## 1. Resumen

| Comprobación | Resultado real | Cómo se comprobó |
|---|---|---|
| Proyecto existente | **No existe.** No hay repositorio ni archivos de Godot. Se empieza desde cero. | Carpeta de trabajo vacía; carpeta compartida del proyecto vacía; sin repo de GitHub conectado. |
| Godot 4 instalado (nube) | **Sí, instalado por mí: Godot 4.8-stable (oficial)**, la versión estable más reciente. | Descargado de los releases oficiales de GitHub; firma SHA-512 verificada contra `SHA512-SUMS.txt`. `godot --version` → `4.8.stable.official.6b1d9928d`. |
| Godot CLI | **Funciona.** Modo `--headless` y ejecución de scripts. | Proyecto de prueba: imprime versión, `--import` completa, semilla RNG reproducible (`true`), código de salida 0. |
| Renderizado sin pantalla | **Funciona** con Xvfb + OpenGL 3 (Mesa llvmpipe, CPU). | Capturé un fotograma a PNG y verifiqué el color de un píxel. Permite QA visual automatizada (capturas y GIFs) desde la nube. |
| Integración MCP de Godot | **No disponible.** No hay ningún MCP de Godot en esta sesión. | Revisión de las herramientas disponibles. Se usará Godot CLI. |
| Godot en el ordenador de Taro | **Desconocido.** No tengo acceso a tu ordenador. | — |
| Aseprite / Krita / Blender | **No instalados en la nube.** Son herramientas de escritorio para tu ordenador o el de un artista. | `which` sin resultado. |
| Herramientas auxiliares | ffmpeg y Python 3.13 + Pillow disponibles (útiles para GIFs de QA y placeholders generados). | `which ffmpeg`, import de PIL. |
| Hardware nube | 4 CPU, 15 GB RAM, sin GPU. | `nproc`, `free`. |

Aviso: un error `ERR_CANT_OPEN` aparece al arrancar con ventana bajo Xvfb; es del subsistema de audio (no hay tarjeta de sonido en la nube) y no afecta. El audio se prueba en tu ordenador.

## 2. Qué vive dónde (importante)

- **Mi entorno en la nube** (temporal, se borra en ≤30 días): puedo escribir código, ejecutar Godot sin pantalla, correr tests automáticos, generar mapas con miles de semillas y sacar capturas/GIFs. **No puedo jugar en tiempo real** ni juzgar el "feel" del mando.
- **Tu ordenador**: es donde se juega de verdad. La sensación del combate (Fase 1) solo se puede validar jugando. Necesitarás Godot 4.8 instalado (gratuito, sin instalación: un ejecutable).
- **Repositorio Git (recomendado: GitHub privado)**: la fuente de verdad. Sin repo, el código vive solo en mi contenedor temporal y se perdería. Es el puente entre mi nube y tu ordenador.

## 3. Dependencias identificadas

| Dependencia | Necesaria para | Estado |
|---|---|---|
| Godot 4.8 estable | Todo | Nube ✓ · Tu PC: por instalar |
| Repositorio Git | Guardar el trabajo, sincronizar contigo | **Falta: decisión tuya** |
| Framework de tests (GUT o runner propio) | Pruebas automáticas | Se verifica compatibilidad con 4.8 al inicio de la Fase 1 |
| Fuentes tipográficas con licencia OFL | UI | Fase 1 (Google Fonts, licencia libre) |
| Artista 2D / animador tradicional | Arte definitivo | **Riesgo principal**, ver `04_RIESGOS.md` |
| Compositor / banco de sonidos con licencia | Música y SFX definitivos | Ver riesgos |

## 4. Documentos de esta fase

1. `00_AUDITORIA.md` — este informe.
2. `01_ARQUITECTURA.md` — arquitectura técnica, estructura de carpetas, sistemas.
3. `02_ROADMAP.md` — fases 0–6 con entregables verificables y criterios de aceptación.
4. `03_PLAN_FASE1.md` — plan detallado del vertical slice.
5. `04_RIESGOS.md` — riesgos técnicos y artísticos con mitigación.
6. `05_DECISIONES.md` — registro de decisiones de diseño (empieza aquí).

No se ha modificado ni creado ningún archivo del juego. Solo documentación y un proyecto de prueba descartable en `/tmp`.
