#!/usr/bin/env python3
"""Sonidos de INKBOUND (v2), sintetizados sin muestras de terceros.

Dirección sonora: el Reino Plegado suena a **papelería, tinta, encuadernación y madera**
(como Tearaway, que construyó su mundo de papel con instrumentos de papel). Nada de
pitidos ni ruido blanco: cada sonido se arma con texturas físicas:

  - crujido de papel  (granos cortos de ruido filtrado, como fibras que se doblan)
  - gota de tinta     ("plop": tono que sube rápido y se apaga, como una gota en agua)
  - golpe de madera   (resonancias amortiguadas: atril, libros, suelo de tablas)
  - cuerda / caja de música (Karplus-Strong: hilo rojo, objetos)
  - campanilla suave  (pocas armónicas, ataque lento: momentos importantes)

Reglas anti-fatiga (los sonidos v1 eran agudos y todos igual de fuertes):
  - Paso bajo general a 6 kHz y casi nada de energía por encima de 2,5 kHz en los
    sonidos frecuentes (lanzar, impactar, romper).
  - Volumen según frecuencia de uso: lo que suena cada segundo es lo más bajo.
  - 3 variaciones por sonido (el juego elige una distinta cada vez) + variación de tono.
  - Pico máximo -6 dBFS, fundidos de entrada y salida (sin clics).

Uso: python3 -I tools/audio/make_placeholder_sfx.py assets/_placeholder/audio
"""
from __future__ import annotations

import math
import sys
import wave
from pathlib import Path

import numpy as np

SR = 44100
VARIANTS = 3
rng = np.random.default_rng(20261219)


# --- utilidades ------------------------------------------------------------------

def t(d: float) -> np.ndarray:
    return np.arange(int(SR * d)) / SR


def n_of(d: float) -> int:
    return int(SR * d)


def fit(x: np.ndarray, d: float) -> np.ndarray:
    n = n_of(d)
    if x.size >= n:
        return x[:n]
    return np.concatenate([x, np.zeros(n - x.size)])


def decay(d: float, tau: float, attack: float = 0.002) -> np.ndarray:
    tt = t(d)
    e = np.exp(-tt / tau)
    a = max(1, int(SR * attack))
    e[:a] *= np.linspace(0.0, 1.0, a)
    return e


def swell(d: float, peak: float, tau_out: float) -> np.ndarray:
    """Sube suave hasta `peak` (s) y se apaga."""
    tt = t(d)
    up = np.clip(tt / max(peak, 1e-4), 0, 1) ** 2
    down = np.where(tt > peak, np.exp(-(tt - peak) / tau_out), 1.0)
    return up * down


def noise(n: int) -> np.ndarray:
    return rng.uniform(-1, 1, n)


def biquad(x: np.ndarray, kind: str, f: float, q: float = 0.707) -> np.ndarray:
    """Filtro RBJ (lowpass, highpass, bandpass)."""
    w = 2 * math.pi * f / SR
    cw, sw = math.cos(w), math.sin(w)
    alpha = sw / (2 * q)
    if kind == "lp":
        b = [(1 - cw) / 2, 1 - cw, (1 - cw) / 2]
    elif kind == "hp":
        b = [(1 + cw) / 2, -(1 + cw), (1 + cw) / 2]
    else:  # bp, ganancia 0 dB en el pico
        b = [alpha, 0.0, -alpha]
    a = [1 + alpha, -2 * cw, 1 - alpha]
    b0, b1, b2 = (v / a[0] for v in b)
    a1, a2 = a[1] / a[0], a[2] / a[0]
    y = np.zeros_like(x)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(x.size):
        xi = x[i]
        yi = b0 * xi + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        y[i] = yi
        x2, x1, y2, y1 = x1, xi, y1, yi
    return y


def place(dst: np.ndarray, src: np.ndarray, at: float, gain: float = 1.0) -> None:
    i = int(at * SR)
    if i >= dst.size:
        return
    m = min(src.size, dst.size - i)
    dst[i:i + m] += src[:m] * gain


# --- texturas ---------------------------------------------------------------------

def crackle(d: float, rate: float, center: float = 1500.0, q: float = 0.8, grain: float = 0.003,
            density_curve=None) -> np.ndarray:
    """Crujido de papel: granos de ruido muy cortos en momentos al azar."""
    out = np.zeros(n_of(d))
    tt = 0.0
    while True:
        local = rate * (density_curve(tt / d) if density_curve else 1.0)
        tt += rng.exponential(1.0 / max(local, 1.0))
        if tt >= d:
            break
        g = n_of(grain * rng.uniform(0.5, 1.6))
        burst = noise(g) * np.hanning(g) * rng.uniform(0.2, 1.0)
        place(out, burst, tt)
    out = biquad(out, "bp", center, q)
    return biquad(out, "lp", 4500)


def plop(f0: float, d: float = 0.09, rise: float = 1.9, tau: float = 0.035) -> np.ndarray:
    """Gota de tinta: el tono sube deprisa (burbuja que se cierra) y se apaga."""
    tt = t(d)
    f = f0 * (1 + (rise - 1) * (1 - np.exp(-tt / 0.014)))
    ph = 2 * np.pi * np.cumsum(f) / SR
    return np.sin(ph) * decay(d, tau, 0.001)


def wood(f: float, d: float = 0.2, tau: float = 0.05, bright: float = 0.5) -> np.ndarray:
    """Golpe de madera / libro: resonancias inarmónicas amortiguadas + chasquido grave."""
    tt = t(d)
    modes = [(1.0, 1.0, tau), (2.32, 0.5 * bright, tau * 0.5), (4.1, 0.25 * bright, tau * 0.3)]
    x = sum(a * np.sin(2 * np.pi * f * r * tt) * np.exp(-tt / tc) for r, a, tc in modes)
    click = biquad(noise(n_of(d)), "lp", 900) * decay(d, 0.004, 0.0005) * 0.6
    return x + click


def flap(d: float = 0.12, cutoff: float = 500.0) -> np.ndarray:
    """Aleteo de papel: soplo grave y blando ("fwump")."""
    return biquad(noise(n_of(d)), "lp", cutoff) * swell(d, d * 0.25, d * 0.25) * 2.0


def pluck(f: float, d: float = 0.6, damp: float = 0.996, bright: float = 0.5) -> np.ndarray:
    """Cuerda pulsada (Karplus-Strong): hilo, caja de música."""
    p = max(2, int(SR / f))
    buf = biquad(noise(p), "lp", 1500 + 4000 * bright)
    out = np.zeros(n_of(d))
    for i in range(out.size):
        v = buf[i % p]
        nxt = buf[(i + 1) % p]
        buf[i % p] = damp * 0.5 * (v + nxt)
        out[i] = v
    return out * decay(d, d * 0.5, 0.002)


def chime(f: float, d: float = 0.8, tau: float = 0.35, attack: float = 0.006) -> np.ndarray:
    """Campanilla suave: fundamental y pocas armónicas que se apagan antes."""
    tt = t(d)
    x = np.sin(2 * np.pi * f * tt) + 0.25 * np.sin(2 * np.pi * 2 * f * tt) * np.exp(-tt / (tau * 0.4))
    x += 0.08 * np.sin(2 * np.pi * 3.01 * f * tt) * np.exp(-tt / (tau * 0.2))
    return x * decay(d, tau, attack)


def bubbles(d: float, rate: float, f_lo: float, f_hi: float, glide: float = 0.0) -> np.ndarray:
    """Burbujeo de tinta: gotas graves al azar (glide>0 sube, <0 baja con el tiempo)."""
    out = np.zeros(n_of(d))
    tt = rng.uniform(0, 0.02)
    while tt < d - 0.05:
        k = tt / d
        f = rng.uniform(f_lo, f_hi) * (1 + glide * k)
        place(out, plop(f, 0.08, rng.uniform(1.5, 2.3), rng.uniform(0.02, 0.04)), tt, rng.uniform(0.4, 1.0))
        tt += rng.exponential(1.0 / rate)
    return out


# --- mezcla final -----------------------------------------------------------------

def master(x: np.ndarray, target_rms_db: float) -> np.ndarray:
    x = x - x.mean()
    x = biquad(x, "hp", 45)
    x = biquad(x, "lp", 6000)
    fade_in = min(x.size, int(SR * 0.002))
    fade_out = min(x.size, int(SR * 0.02))
    x[:fade_in] *= np.linspace(0, 1, fade_in)
    x[-fade_out:] *= np.linspace(1, 0, fade_out)
    # RMS de la parte audible (sin cola en silencio).
    env = np.abs(x)
    active = x[env > env.max() * 0.05]
    rms = math.sqrt(float((active ** 2).mean())) if active.size else 1e-9
    x *= 10 ** (target_rms_db / 20) / max(rms, 1e-9)
    peak_cap = 10 ** (-6 / 20)
    if np.abs(x).max() > peak_cap:
        x *= peak_cap / np.abs(x).max()
    return x


def write(path: Path, x: np.ndarray) -> None:
    data = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def j(v: float, amount: float = 0.08) -> float:
    """Variación pequeña entre versiones."""
    return v * rng.uniform(1 - amount, 1 + amount)


# --- catálogo de sonidos ----------------------------------------------------------
# Cada función devuelve (señal, RMS objetivo en dBFS). Más negativo = más bajo.
# Frecuentes (varias veces por segundo): -30…-27. Combate: -26…-22. Momentos: -21…-18.

def kunai_throw():
    # Roce de papel al cortar el aire: soplo medio que baja + dos fibras.
    d = 0.16
    x = biquad(noise(n_of(d)), "bp", j(1100), 0.9) * swell(d, 0.035, 0.04)
    x += crackle(d, 40, j(1800), 1.2) * 0.4
    return x, -31


def kunai_hit():
    # "Chop" de tinta: golpe blando grave + gota + fibras de papel.
    d = 0.22
    x = wood(j(260), d, 0.035, 0.45) * 0.8
    x += fit(plop(j(380), 0.1, 1.7, 0.03), d) * 0.6
    x += crackle(d, 120, 1300, 0.9, density_curve=lambda k: max(0.0, 1 - 4 * k)) * 0.5
    return x, -25


def kunai_break():
    # Frasco pequeño que se rompe apagado (vidrio grueso, sin agudos) + salpicadura.
    d = 0.24
    tt = t(d)
    glass = sum(a * np.sin(2 * np.pi * f * tt) * np.exp(-tt / tc)
                for f, a, tc in [(j(1250), 0.5, 0.03), (j(1870), 0.3, 0.02), (j(2480), 0.12, 0.012)])
    x = glass * 0.35
    x += biquad(noise(n_of(d)), "lp", 800) * decay(d, 0.03) * 0.7
    place(x, plop(j(520), 0.07), 0.02, 0.35)
    place(x, plop(j(700), 0.06), 0.05, 0.25)
    return x, -29


def dash():
    # Nib se vuelve charco: "shlorp" grave que se escurre.
    d = 0.3
    nz = noise(n_of(d))
    x = biquad(nz, "lp", 380) * swell(d, 0.05, 0.08) * 2.2
    x += biquad(nz, "bp", j(900), 1.5) * swell(d, 0.12, 0.05) * 0.5
    x += fit(plop(j(160), 0.18, 2.4, 0.07), d) * 0.7
    return x, -23


def player_hurt():
    # Papel que se arruga de golpe + golpe sordo.
    d = 0.38
    x = crackle(d, 900, j(1200), 0.7, 0.004, lambda k: max(0.05, 1 - 1.6 * k))
    x += wood(j(170), d, 0.06, 0.3) * 0.9
    return x, -20


def player_death():
    # Se derrite: arrugado largo, burbujas que bajan y tres notas tristes en madera.
    d = 1.5
    x = crackle(d, 500, 1100, 0.7, 0.005, lambda k: max(0.0, 1 - 1.3 * k)) * 0.6
    x += bubbles(d, 9, 220, 300, -0.5) * 0.6
    for i, f in enumerate((293.7, 261.6, 220.0)):  # Re, Do, La
        place(x, pluck(f, 0.9, 0.995, 0.25), 0.25 + i * 0.32, 0.55)
    return x, -19


def frog_crouch():
    # Pliegues que se marcan: dos o tres crujidos de cartulina, graves.
    d = 0.22
    x = crackle(d, 60, j(700), 1.0, 0.006)
    x += fit(wood(j(330), 0.08, 0.015, 0.2), d) * 0.3
    return x, -27


def frog_jump():
    # Aleteo de papel hacia arriba.
    d = 0.18
    x = flap(d, j(650))
    tt = t(d)
    x += np.sin(2 * np.pi * (j(170) + 260 * tt) * tt) * swell(d, 0.03, 0.04) * 0.25
    return x, -26


def frog_land():
    # Aterriza sobre las tablas: golpe sordo + aleteo corto.
    d = 0.24
    x = wood(j(150), d, 0.06, 0.35)
    x += fit(flap(0.1, 400), d) * 0.6
    return x, -24


def frog_spit():
    # "Ptú" de tinta: gota grave y soplo húmedo.
    d = 0.22
    x = fit(plop(j(300), 0.14, 2.0, 0.05), d)
    x += biquad(noise(n_of(d)), "lp", 700) * decay(d, 0.04) * 0.6
    return x, -25


def enemy_hurt():
    # Toque sobre papel grueso: golpecito de cartulina, nada de siseo.
    d = 0.14
    x = wood(j(390), d, 0.025, 0.45)
    x += crackle(d, 150, j(1000), 0.9, density_curve=lambda k: max(0.0, 1 - 5 * k)) * 0.5
    return x, -27


def enemy_death():
    # Papel que se rasga (la densidad sube y se corta) + soplo grave al caer.
    d = 0.42
    x = crackle(d, 1600, j(1300), 0.8, 0.003, lambda k: (k * 2.2) if k < 0.45 else max(0.0, 1 - (k - 0.45) * 4))
    x += biquad(noise(n_of(d)), "lp", 300) * swell(d, 0.25, 0.08) * 0.8
    return x, -21


def door_close():
    # La tinta sella la puerta: burbujas graves y lacre que golpea.
    d = 0.6
    x = bubbles(d, 14, 120, 170) * 0.8
    place(x, wood(j(140), 0.3, 0.08, 0.3), 0.18, 1.0)
    return x, -20


def door_open():
    # La tinta se retira: burbujas que suben y dos notas cálidas.
    d = 0.8
    x = bubbles(0.5, 12, 160, 220, 0.9) * 0.6
    x = fit(x, d)
    place(x, chime(293.7, 0.6, 0.3), 0.2, 0.35)   # Re
    place(x, chime(440.0, 0.55, 0.3), 0.32, 0.3)  # La
    return x, -21


def ink_spawn():
    # Charcos que burbujean antes de que salga un enemigo.
    d = 0.85
    x = bubbles(d, 10, 110, 190) * swell(d, 0.3, 0.3)
    return x, -25


def item_pickup():
    # Caja de música de papel: arpegio pentatónico pulsado + campanilla.
    d = 0.9
    x = np.zeros(n_of(d))
    for i, f in enumerate((523.3, 659.3, 784.0)):  # Do Mi Sol
        place(x, pluck(f, 0.6, 0.997, 0.35), i * 0.09, 0.6)
    place(x, chime(1046.5, 0.6, 0.25, 0.01), 0.27, 0.25)
    x += crackle(d, 50, 1400, 0.9) * 0.15
    return x, -19


def item_block():
    # Dedal que para el golpe: "tunc" metálico apagado.
    d = 0.3
    tt = t(d)
    metal = sum(a * np.sin(2 * np.pi * f * tt) * np.exp(-tt / tc)
                for f, a, tc in [(j(820), 0.6, 0.06), (j(1960), 0.25, 0.03)])
    x = metal * 0.6 + wood(200, d, 0.03, 0.2) * 0.5
    return x, -21


def item_burst():
    # El tintero se derrama: estallido de gotas.
    d = 0.5
    x = biquad(noise(n_of(d)), "lp", 600) * decay(d, 0.06) * 0.9
    for _ in range(7):
        place(x, plop(rng.uniform(260, 600), 0.08), rng.uniform(0.0, 0.25), rng.uniform(0.3, 0.7))
    return x, -20


def item_fire():
    # La vela prende: "fwoom" blando + chisporroteo escaso.
    d = 0.7
    nz = noise(n_of(d))
    x = biquad(nz, "lp", 420) * swell(d, 0.12, 0.2) * 2.0
    x += crackle(d, 25, 1600, 1.4, 0.002) * 0.5
    return x, -21


def item_boat():
    # Barco de papel al agua: chapoteo y vaivén.
    d = 0.7
    tt = t(d)
    lfo = 0.6 + 0.4 * np.sin(2 * np.pi * 3 * tt)
    x = biquad(noise(n_of(d)), "lp", 500) * lfo * swell(d, 0.15, 0.25) * 1.6
    for k in range(3):
        place(x, plop(j(240), 0.09), 0.05 + k * 0.17, 0.5)
    return x, -21


def item_seal():
    # Sello de lacre estampado.
    d = 0.3
    x = wood(j(210), d, 0.05, 0.35)
    x += crackle(d, 200, 900, 0.9, density_curve=lambda k: max(0.0, 1 - 6 * k)) * 0.4
    return x, -21


def item_empty():
    # Activo sin cargas: clic de madera seco y bajo.
    return wood(j(560), 0.09, 0.012, 0.2), -27


def item_thread():
    # Hilo rojo que atrapa: cuerda tensa pulsada.
    return pluck(j(196, 0.04), 0.5, 0.994, 0.4), -23


def kunai_merge():
    # Dos frascos que se juntan: "clinc" suave + gota.
    d = 0.3
    x = chime(j(660, 0.03), d, 0.06, 0.002) * 0.5 + chime(j(990, 0.03), d, 0.04, 0.002) * 0.25
    place(x, plop(320, 0.09), 0.02, 0.5)
    return x, -25


def transform():
    # Transformación: papel que se pliega y escala ascendente de caja de música.
    d = 1.4
    x = crackle(d, 300, 1200, 0.7, 0.004, lambda k: max(0.0, math.sin(math.pi * min(k * 1.6, 1.0)))) * 0.4
    for i, f in enumerate((392.0, 440.0, 523.3, 587.3, 784.0)):  # Sol La Do Re Sol
        place(x, pluck(f, 0.8, 0.997, 0.3), 0.15 + i * 0.12, 0.5)
    place(x, chime(784.0, 0.7, 0.35, 0.02), 0.75, 0.3)
    return x, -19


def treasure():
    # Sala del tesoro: páginas que se abren y un motivo corto de caja de música, cálido.
    d = 1.6
    x = flap(0.25, 450) * 0.5
    x = fit(x, d)
    x += crackle(d, 60, 1100, 0.8, 0.004, lambda k: max(0.0, 1 - 2.5 * k)) * 0.3
    for i, f in enumerate((392.0, 523.3, 659.3, 587.3)):  # Sol Do Mi Re
        place(x, pluck(f, 0.9, 0.997, 0.3), 0.18 + i * 0.16, 0.5)
    place(x, chime(784.0, 0.9, 0.4, 0.03), 0.7, 0.22)
    return x, -21


SOUNDS = [kunai_throw, kunai_hit, kunai_break, dash, player_hurt, player_death, frog_crouch,
          frog_jump, frog_land, frog_spit, enemy_hurt, enemy_death, door_close, door_open,
          ink_spawn, item_pickup, item_block, item_burst, item_fire, item_boat, item_seal,
          item_empty, item_thread, kunai_merge, transform, treasure]


def main() -> int:
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for fn in SOUNDS:
        for v in range(VARIANTS):
            x, target = fn()
            name = fn.__name__ + ("" if v == 0 else f"_{v + 1}")
            write(out / f"{name}.wav", master(x, target))
        print("ok", fn.__name__)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
