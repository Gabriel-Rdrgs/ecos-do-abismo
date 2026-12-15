"""Monta os sons de combate a partir de gravações CC0 (OpenGameArt) guardadas em
assets/source/terceiros/sons/. Saída: assets/audio/sfx/rec_*.wav (mono, 44,1 kHz, 16 bits, pico −1 dB).

Uso (na raiz do repositório; precisa de ffmpeg, numpy e scipy):
    python3 tools/audio/build_rec_combat.py

Cada som = uma ou mais camadas (arquivo, volume em dB, atraso em s, tom, passa-baixa). Todo som tem o
silêncio do começo cortado (o golpe sai na hora) e fim suave. Mantém a direção do jogo: denso e escuro,
sem agudo brilhante (passa-baixa em quase tudo).
Algumas camadas são os sons sintetizados do próprio jogo (tools/audio/gen_sfx.py), para manter o
"timbre de eco" por baixo do som gravado.
"""
from __future__ import annotations

import os
import subprocess
import wave

import numpy as np
from scipy import signal

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
SRC = os.path.join(ROOT, "assets", "source", "terceiros", "sons")
OUT = os.path.join(ROOT, "assets", "audio", "sfx")


def load(rel: str, pitch: float = 1.0) -> np.ndarray:
    """Lê (qualquer formato) em mono 44,1 kHz. pitch < 1 deixa mais grave e mais lento."""
    path = rel if os.path.isabs(rel) else os.path.join(SRC, rel)
    if rel.startswith("sfx:"):
        path = os.path.join(OUT, rel[4:] + ".wav")
    af = f"asetrate={int(SR * pitch)},aresample={SR}" if pitch != 1.0 else "anull"
    out = subprocess.run(["ffmpeg", "-v", "quiet", "-i", path, "-ac", "1", "-ar", str(SR), "-af", af,
                          "-f", "f32le", "-"], capture_output=True, check=True).stdout
    x = np.frombuffer(out, np.float32).astype(np.float64)
    assert len(x) > 0, path
    return x


def trim(x: np.ndarray, start_db: float = -30.0, end_db: float = -48.0, fade: float = 0.03) -> np.ndarray:
    """Corta o silêncio do começo (deixa 2 ms antes do ataque) e o rabo abaixo de end_db."""
    a = np.abs(x)
    peak = a.max() + 1e-12
    start = max(0, int(np.argmax(a > peak * 10 ** (start_db / 20))) - int(0.002 * SR))
    env = np.convolve(a, np.ones(441) / 441, "same")
    above = np.nonzero(env > peak * 10 ** (end_db / 20))[0]
    end = min(len(x), int(above[-1]) + int(0.01 * SR)) if len(above) else len(x)
    y = x[start:end].copy()
    n = min(len(y), int(fade * SR))
    y[-n:] *= np.linspace(1.0, 0.0, n) ** 2
    y[: int(0.002 * SR)] *= np.linspace(0.0, 1.0, int(0.002 * SR))
    return y


def lowpass(x: np.ndarray, hz: float) -> np.ndarray:
    b, a = signal.butter(2, hz / (SR / 2), "low")
    return signal.lfilter(b, a, x)


def highpass(x: np.ndarray, hz: float) -> np.ndarray:
    b, a = signal.butter(2, hz / (SR / 2), "high")
    return signal.lfilter(b, a, x)


def layer(rel: str, db: float = 0.0, delay: float = 0.0, pitch: float = 1.0,
          lp: float | None = None, hp: float | None = None, cut: float | None = None) -> tuple:
    x = trim(load(rel, pitch))
    if cut is not None:  # encurta (s), com fim suave
        x = x[: int(cut * SR)].copy()
        n = min(len(x), int(0.04 * SR))
        x[-n:] *= np.linspace(1.0, 0.0, n) ** 2
    if lp:
        x = lowpass(x, lp)
    if hp:
        x = highpass(x, hp)
    x = x / (np.abs(x).max() + 1e-12) * 10 ** (db / 20)
    return x, delay


def mix(*layers: tuple) -> np.ndarray:
    n = max(int(d * SR) + len(x) for x, d in layers)
    out = np.zeros(n)
    for x, d in layers:
        i = int(d * SR)
        out[i: i + len(x)] += x
    return out


def save(name: str, x: np.ndarray) -> None:
    x = x / (np.abs(x).max() + 1e-12) * 10 ** (-1 / 20)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    print(f"{name}: {len(x) / SR:.2f} s")


SW = "oga_swishes/"          # Swishes Sound Pack — artisticdude
PU = "oga_hits_punches/"     # 37 hits/punches — qubodup
RPG = "oga_80_rpg_sfx/"      # 80 CC0 RPG SFX — rubberduck
CR = "oga_creature_sfx/"     # 80 CC0 creature SFX (1 e 2) — rubberduck
SWD = "oga_swords/"          # 20 Sword Sound Effects — StarNinjas
IMP = "oga_impacts_cardboard/"  # 10 Impact/Shield Blocks — StarNinjas

# Corte da espada (golpe no ar): "swish" pesado, um pouco mais grave.
for i, f in enumerate(["swish-3", "swish-5", "swish-8"], 1):
    save(f"rec_swing_{i}", mix(layer(SW + f + ".wav", pitch=0.92, lp=6000)))

# Acerto num inimigo: soco (corpo) + lâmina cortando (curta, abafada) por cima.
for i, (p, b) in enumerate([("hit20", "blade_01"), ("hit33", "blade_03"), ("hit34", "blade_01")], 1):
    save(f"rec_hit_{i}", mix(layer(PU + p + ".flac", 0, lp=5000, cut=0.35),
                             layer(RPG + b + ".ogg", -8, pitch=0.85, lp=4500, hp=500)))

# Dano no jogador: pancada surda + o som de eco sintetizado do jogo (é um fragmento de alma).
for i, p in enumerate(["hit02", "hit07"], 1):
    save(f"rec_player_hurt_{i}", mix(layer(PU + p + ".flac", 0, pitch=0.85, lp=2500, cut=0.4),
                                     layer("sfx:player_hurt", -5, delay=0.015)))

# Pogo preciso: a lâmina bate e tine (choque de espadas, curto e abafado) + o quique sintetizado.
for i, c in enumerate(["sword_clash.2", "sword_clash.4"], 1):
    save(f"rec_pogo_{i}", mix(layer(SWD + c + ".ogg", 0, pitch=0.8, lp=5000, cut=0.3),
                              layer("sfx:pogo", -4)))
# Pogo fraco: pancada seca, sem o tinido.
for i, c in enumerate(["impact.8", "impact.10"], 1):
    save(f"rec_pogo_soft_{i}", mix(layer(IMP + c + ".ogg", 0, pitch=0.8, lp=3000, cut=0.3),
                                   layer("sfx:pogo_soft", -6)))

# Oco (casca que anda): gemido grave antes do golpe; golpe = grunhido curto + corte pesado.
for i, g in enumerate(["grunt_07", "grunt_09"], 1):
    save(f"rec_oco_windup_{i}", mix(layer(CR + g + ".ogg", 0, pitch=0.85, lp=2500)))
for i, (g, s) in enumerate([("troll_01", "swish-1"), ("grunt_02", "swish-2")], 1):
    save(f"rec_oco_attack_{i}", mix(layer(SW + s + ".wav", 0, pitch=0.75, lp=4000),
                                    layer(CR + g + ".ogg", -5, pitch=0.85, lp=2500, cut=0.4)))
# Morte do Oco: estertor grave + o corpo caindo.
for i, (d, t) in enumerate([("creature_die_01", "hit34"), ("monster_04", "hit26")], 1):
    save(f"rec_oco_death_{i}", mix(layer((RPG if d.startswith("creature") else CR) + d + ".ogg", 0, pitch=0.9, lp=2500),
                                   layer(PU + t + ".flac", -6, delay=0.25, pitch=0.6, lp=900, cut=0.4)))

# Mariposa: chiado de inseto mais grave (aviso do mergulho), mergulho = bater de asas + chiado.
for i, b in enumerate(["bug_04", "bug_10"], 1):
    save(f"rec_moth_windup_{i}", mix(layer(CR + b + ".ogg", 0, pitch=0.75, lp=4000)))
for i, (b, s) in enumerate([("bug_02", "swish-9"), ("bug_05", "swish-7")], 1):
    save(f"rec_moth_dive_{i}", mix(layer(SW + s + ".wav", 0, pitch=0.7, lp=4000),
                                   layer(CR + b + ".ogg", -6, pitch=0.7, lp=4000)))
# Morte da Mariposa (2ª versão, o dev não gostou do guincho): sem voz. As asas batem cada vez mais
# fracas e espaçadas, e ela se desfaz em cinza (pedrisco fino, abafado) até um baque leve no chão.
BF = "oga_breaking_falling/"
for i, (wings, ash) in enumerate([(["swish-3", "swish-8", "swish-5", "swish-3"], "bfh1_rock_falling_03"),
                                  (["swish-5", "swish-3", "swish-8"], "bfh1_rock_falling_06")], 1):
    parts = []
    t = 0.0
    for k, w in enumerate(wings):
        parts.append(layer(SW + w + ".wav", -3 - 4 * k, delay=t, pitch=0.7 - 0.05 * k, lp=3000 - 400 * k))
        t += 0.07 + 0.03 * k
    parts.append(layer(BF + ash + ".ogg", -9, delay=0.05, pitch=1.15, lp=2500, hp=400, cut=0.7))
    parts.append(layer(PU + "hit26.flac", -14, delay=t + 0.05, pitch=0.6, lp=700, cut=0.3))
    save(f"rec_moth_death_{i}", mix(*parts))
