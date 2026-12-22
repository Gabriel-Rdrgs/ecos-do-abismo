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
VOICES: dict[str, dict] = {
    "liriel": {"src": "VN1_liriel.mp3", "lines": [(0.0, 0.95), (1.2, 2.75), (3.0, 4.4), (4.62, 8.55), (8.7, 12.65),
                                                  (12.83, 17.0)]},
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
