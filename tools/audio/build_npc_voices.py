"""Corta as vozes dos NPCs (ElevenLabs, Voice Design) em murmúrios: assets/audio/voz/<voz>_<n>.wav.

Cada original tem seis falas numa língua inventada; os cortes ficam nas pausas maiores. A força é igualada pela voz
inteira (não fala a fala), para manter a expressão. Quem toca: scripts/systems/npc_voice.gd.
Uso: python3 tools/audio/build_npc_voices.py [voz ...]
"""
from __future__ import annotations

import os
import sys
import wave

import numpy as np

import sfxlib as L

SRC = os.path.join(L.ROOT, "assets", "source", "audio_ia", "vozes")
OUT = os.path.join(L.ROOT, "assets", "audio", "voz")
RMS_DB = -18.0

# voz: src e as falas (começo, fim, em s); lp (opcional): passa-baixas em Hz, para quem fala atrás de uma porta.
# Folga de 40 ms em volta de cada fala: o trim acerta o começo.
VOICES: dict[str, dict] = {
    "liriel": {"src": "VN1_liriel.mp3", "lines": [(0.0, 0.95), (1.2, 2.75), (3.0, 4.4), (4.62, 8.55), (8.7, 12.65),
                                                  (12.83, 17.0)]},
    "elowen": {"src": "VN2_elowen.mp3", "lines": [(0.06, 1.55), (1.70, 2.6), (2.72, 3.85), (3.99, 6.75), (6.90, 10.95),
                                                  (11.06, 14.6)]},
    "calamo": {"src": "VN3_calamo.mp3", "lines": [(0.0, 2.25), (2.38, 3.3), (3.43, 5.15), (5.26, 7.75), (7.82, 11.35),
                                                  (11.43, 15.2)]},
    "nara": {"src": "VN4_nara.mp3", "lines": [(0.0, 0.95), (1.06, 2.5), (2.64, 3.5), (3.65, 6.65), (6.75, 10.0),
                                              (10.09, 14.4)]},
    "dalia": {"src": "VN5_dalia.mp3", "lp": 1800.0, "lines": [(0.0, 1.85), (2.02, 2.9), (3.04, 4.45), (4.59, 7.2),
                                                              (7.31, 10.7), (10.79, 14.6)]},
    "vigia": {"src": "VN6_vigia.mp3", "lp": 2200.0, "lines": [(0.06, 1.08), (1.11, 2.72), (2.79, 4.98), (5.08, 7.87),
                                                              (7.94, 11.55), (11.58, 15.9)]},
    "morador": {"src": "VN7_morador.mp3", "lp": 2600.0, "lines": [(0.0, 0.8), (0.84, 2.0), (2.06, 3.15), (3.19, 5.95),
                                                                  (6.03, 8.98), (9.03, 12.6)]},
    "vagante_perdido": {"src": "VN8_vagante_perdido.mp3", "lines": [(0.05, 2.0), (2.15, 3.1), (3.33, 4.9), (5.08, 8.2),
                                                                    (8.44, 11.6), (11.79, 15.6)]},
    "marta": {"src": "VN9_marta.mp3", "lines": [(0.0, 1.72), (2.1, 3.42), (3.76, 4.62), (4.96, 7.16), (7.42, 10.5),
                                                (10.72, 14.9)]},
    "ivo": {"src": "VN10_ivo.mp3", "lines": [(0.04, 1.72), (2.24, 3.38), (3.80, 4.56), (4.94, 7.54), (7.86, 11.46),
                                             (11.78, 16.20)]},
}


def build(voice: str) -> None:
    info = VOICES[voice]
    x = L.load(os.path.join(SRC, info["src"]))
    if "lp" in info:
        x = L.lowpass(x, info["lp"])
    loud = x[np.abs(x) > 0.01]
    x = x * 10 ** (RMS_DB / 20) / np.sqrt((loud ** 2).mean())
    x = x * min(1.0, 0.89 / np.abs(x).max())
    for n, (start, end) in enumerate(info["lines"], 1):
        clip = L.trim(x[int(start * L.SR):int(end * L.SR)], start_db=-36.0)
        path = os.path.join(OUT, f"{voice}_{n}.wav")
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(L.SR)
            w.writeframes((np.clip(clip, -1, 1) * 32767).astype("<i2").tobytes())
        print(f"{voice}_{n}: {len(clip) / L.SR:.2f} s, pico {np.abs(clip).max():.2f}")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name in sys.argv[1:] or VOICES:
        build(name)
