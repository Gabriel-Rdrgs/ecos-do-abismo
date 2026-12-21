"""Prepara as músicas geradas pelo dev (assets/source/audio_ia/musica/) para o jogo.

Para cada faixa: lê o mp3 original, corta e, se for música de área/chefe, faz o laço:
- a introdução (0 → loop_start) toca uma vez só;
- o fim do arquivo (end − xfade → end) recebe por cima o trecho (loop_start → loop_start + xfade) com fusão
  de potência igual; no Godot, `loop_offset` = loop_start + xfade. Ao chegar no fim, a música volta para
  o loop_offset e continua sem emenda (o fim já "contém" o começo do laço).
Pontos escolhidos por semelhança do espectro entre o fim e o começo do laço (ver CHANGELOG 21/12).
Saída: assets/audio/music/<nome>.ogg (Vorbis q6). Imprime o loop_offset para pôr no AudioManager.MUSIC.

Uso: python3 tools/audio/build_music.py
"""
from __future__ import annotations

import os
import subprocess

import numpy as np

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
SRC = os.path.join(ROOT, "assets", "source", "audio_ia", "musica")
OUT = os.path.join(ROOT, "assets", "audio", "music")

# nome de saída: (original, loop_start s, end s, xfade s) — loop_start None = sem laço (só Extras)
TRACKS: dict[str, tuple[str, float | None, float | None, float]] = {
    "longing_in_the_nave": ("M0_tema_eco_longing_in_the_nave.mp3", None, None, 0.0),
    "cavernas_poco_de_vidro": ("M1_cavernas_a_well_of_silent_glass.mp3", 27.0, 110.5, 5.0),
}


def load(path: str) -> np.ndarray:
    out = subprocess.run(["ffmpeg", "-v", "quiet", "-i", path, "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(out, np.float32).reshape(-1, 2).astype(np.float64)


def save_ogg(x: np.ndarray, path: str) -> None:
    raw = np.clip(x, -1.0, 1.0).astype(np.float32).tobytes()
    subprocess.run(["ffmpeg", "-v", "quiet", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "6", path], input=raw, check=True)


def make_loop(x: np.ndarray, loop_start: float, end: float, xfade: float) -> np.ndarray:
    s, e, c = int(loop_start * SR), int(end * SR), int(xfade * SR)
    y = x[:e].copy()
    t = np.linspace(0.0, np.pi / 2.0, c)[:, None]
    y[e - c:e] = x[e - c:e] * np.cos(t) + x[s:s + c] * np.sin(t)
    return y


def main() -> None:
    for name, (src, loop_start, end, xfade) in TRACKS.items():
        x = load(os.path.join(SRC, src))
        if loop_start is not None and end is not None:
            x = make_loop(x, loop_start, end, xfade)
            print(f"{name}: {len(x) / SR:.2f} s, loop_offset = {loop_start + xfade:.2f}")
        else:
            print(f"{name}: {len(x) / SR:.2f} s, sem laço")
        save_ogg(x, os.path.join(OUT, name + ".ogg"))


if __name__ == "__main__":
    main()
