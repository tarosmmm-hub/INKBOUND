#!/usr/bin/env python3
"""Genera efectos de sonido PLACEHOLDER por síntesis (sin muestras de terceros).

Son temporales: sirven para que cada evento tenga respuesta sonora mientras no haya
audio definitivo. Todos se escriben en assets/_placeholder/audio/ (WAV 16 bits, 44.1 kHz).
Uso: python3 -I tools/audio/make_placeholder_sfx.py assets/_placeholder/audio
"""
from __future__ import annotations

import sys
import wave
from pathlib import Path

import numpy as np

SR = 44100
rng = np.random.default_rng(7)


def t(d: float) -> np.ndarray:
    return np.linspace(0.0, d, int(SR * d), endpoint=False)


def env(n: int, attack: float, decay_pow: float = 3.0) -> np.ndarray:
    a = max(1, int(SR * attack))
    e = np.ones(n)
    e[:a] = np.linspace(0, 1, a)
    e[a:] = np.linspace(1, 0, n - a) ** decay_pow
    return e


def noise(n: int) -> np.ndarray:
    return rng.uniform(-1, 1, n)


def lowpass(x: np.ndarray, alpha: float) -> np.ndarray:
    y = np.zeros_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    return y


def sweep(d: float, f0: float, f1: float, wave_fn=np.sin) -> np.ndarray:
    tt = t(d)
    f = np.geomspace(f0, f1, tt.size)
    return wave_fn(2 * np.pi * np.cumsum(f) / SR)


def write(path: Path, x: np.ndarray, gain: float = 0.8) -> None:
    x = x / (np.max(np.abs(x)) + 1e-9) * gain
    data = (x * 32767).astype(np.int16)
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def main() -> int:
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    s: dict[str, np.ndarray] = {}
    # Lanzamiento: "fiu" de papel + roce agudo.
    n = noise(int(SR * 0.14))
    s["kunai_throw"] = lowpass(n, 0.35) * env(n.size, 0.005, 2.5) * 0.6 + sweep(0.14, 1400, 700) * env(int(SR * 0.14), 0.002, 4) * 0.3
    # Impacto: golpe seco + salpicadura de tinta.
    d = 0.18
    s["kunai_hit"] = sweep(d, 220, 60) * env(int(SR * d), 0.001, 5) + lowpass(noise(int(SR * d)), 0.25) * env(int(SR * d), 0.001, 2) * 0.7
    # Rotura del frasco: tintineo de vidrio + chapoteo.
    d = 0.22
    glass = sum(np.sin(2 * np.pi * f * t(d)) for f in (2300, 3100, 4170)) * env(int(SR * d), 0.001, 6)
    s["kunai_break"] = glass * 0.5 + lowpass(noise(int(SR * d)), 0.2) * env(int(SR * d), 0.002, 2.5)
    # Dash: chapoteo grave que se escurre.
    d = 0.3
    s["dash"] = lowpass(noise(int(SR * d)), 0.12) * env(int(SR * d), 0.01, 1.5) + sweep(d, 300, 90) * env(int(SR * d), 0.005, 3) * 0.5
    # Daño a Nib: papel que se arruga + golpe.
    d = 0.35
    crumple = noise(int(SR * d)) * (rng.uniform(0, 1, int(SR * d)) > 0.93) * env(int(SR * d), 0.001, 1.5)
    s["player_hurt"] = crumple + sweep(d, 180, 70) * env(int(SR * d), 0.001, 4) * 0.8
    # Muerte de Nib: se derrite (barrido descendente + burbujeo).
    d = 1.2
    bubbles = np.sin(2 * np.pi * (120 + 60 * np.sin(2 * np.pi * 9 * t(d))) * t(d)) * env(int(SR * d), 0.05, 1.2)
    s["player_death"] = sweep(d, 400, 50) * env(int(SR * d), 0.01, 1.5) * 0.7 + bubbles * 0.5
    # Rana: crujido de pliegue al encogerse.
    d = 0.2
    s["frog_crouch"] = noise(int(SR * d)) * (rng.uniform(0, 1, int(SR * d)) > 0.85) * env(int(SR * d), 0.02, 1)
    d = 0.18
    s["frog_jump"] = sweep(d, 300, 900) * env(int(SR * d), 0.005, 2.5) * 0.6
    d = 0.2
    s["frog_land"] = sweep(d, 160, 50) * env(int(SR * d), 0.001, 4) + lowpass(noise(int(SR * d)), 0.3) * env(int(SR * d), 0.001, 3) * 0.6
    d = 0.22
    s["frog_spit"] = lowpass(noise(int(SR * d)), 0.18) * env(int(SR * d), 0.01, 2) + sweep(d, 500, 200) * env(int(SR * d), 0.005, 3) * 0.4
    d = 0.12
    s["enemy_hurt"] = noise(int(SR * d)) * env(int(SR * d), 0.001, 4) * 0.5 + sweep(d, 900, 400) * env(int(SR * d), 0.001, 5) * 0.5
    # Muerte de criatura: papel que se rasga.
    d = 0.45
    tear = lowpass(noise(int(SR * d)), 0.6) * (0.6 + 0.4 * np.sin(2 * np.pi * 37 * t(d))) * env(int(SR * d), 0.005, 1.8)
    s["enemy_death"] = tear + sweep(d, 260, 80) * env(int(SR * d), 0.002, 4) * 0.4
    # Puertas: la tinta las sella (glup grave) / las suelta (burbuja ascendente).
    d = 0.5
    s["door_close"] = sweep(d, 140, 45) * env(int(SR * d), 0.01, 2) + lowpass(noise(int(SR * d)), 0.08) * env(int(SR * d), 0.01, 2) * 0.6
    s["door_open"] = sweep(d, 120, 420) * env(int(SR * d), 0.02, 2.2) * 0.7
    d = 0.8
    s["ink_spawn"] = np.sin(2 * np.pi * (90 + 40 * np.sin(2 * np.pi * 7 * t(d))) * t(d)) * env(int(SR * d), 0.2, 1.5)
    # --- Fase 2: objetos ---
    # Recoger: arpegio de papel dorado (tres notas ascendentes).
    d = 0.5
    arp = np.concatenate([np.sin(2 * np.pi * f * t(d / 3)) * env(int(SR * d / 3), 0.005, 2) for f in (660, 880, 1320)])
    s["item_pickup"] = arp * 0.6 + lowpass(noise(arp.size), 0.5) * env(arp.size, 0.001, 6) * 0.15
    # Golpe bloqueado (Dedal/Grulla): tintineo metálico.
    d = 0.3
    s["item_block"] = sum(np.sin(2 * np.pi * f * t(d)) for f in (1800, 2650)) * env(int(SR * d), 0.001, 5) * 0.4
    # Tintero de Bolsillo: estallido de tinta.
    d = 0.45
    s["item_burst"] = lowpass(noise(int(SR * d)), 0.3) * env(int(SR * d), 0.002, 2) + sweep(d, 400, 80) * env(int(SR * d), 0.001, 3) * 0.6
    # Vela: llamarada (soplido con chisporroteo).
    d = 0.6
    s["item_fire"] = lowpass(noise(int(SR * d)), 0.15) * env(int(SR * d), 0.05, 1.5) + noise(int(SR * d)) * (rng.uniform(0, 1, int(SR * d)) > 0.97) * 0.5
    # Barco: chapoteo y vaivén.
    d = 0.5
    s["item_boat"] = sweep(d, 200, 520) * env(int(SR * d), 0.02, 2) * 0.5 + lowpass(noise(int(SR * d)), 0.1) * env(int(SR * d), 0.01, 2) * 0.5
    # Sello de lacre: estampado.
    d = 0.25
    s["item_seal"] = sweep(d, 180, 60) * env(int(SR * d), 0.001, 6) + lowpass(noise(int(SR * d)), 0.4) * env(int(SR * d), 0.001, 8) * 0.4
    # Activo sin cargas: "clic" seco.
    d = 0.08
    s["item_empty"] = sweep(d, 300, 200) * env(int(SR * d), 0.001, 6) * 0.4
    # Hilo que atrapa: punteo de cuerda.
    d = 0.35
    s["item_thread"] = np.sin(2 * np.pi * 440 * t(d)) * np.sin(2 * np.pi * 3 * t(d)) * env(int(SR * d), 0.001, 3) * 0.5
    # Clip: dos frascos que se juntan.
    d = 0.2
    s["kunai_merge"] = sum(np.sin(2 * np.pi * f * t(d)) for f in (1200, 1500)) * env(int(SR * d), 0.001, 4) * 0.35 + lowpass(noise(int(SR * d)), 0.2) * env(int(SR * d), 0.001, 3) * 0.4
    # Transformación: acorde que crece.
    d = 1.1
    s["transform"] = sum(np.sin(2 * np.pi * f * t(d)) for f in (330, 415, 495, 660)) * env(int(SR * d), 0.25, 1.2) * 0.3
    for name, x in s.items():
        write(out / f"{name}.wav", x)
        print("ok", name)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
