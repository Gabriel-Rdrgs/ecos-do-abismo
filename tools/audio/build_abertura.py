"""Prepara os sons gravados da abertura sem texto (AB1 a AB13, ElevenLabs, do dev).
Uso (na raiz): python3 tools/audio/build_abertura.py
Corta, nivela pela parte mais forte (os originais vêm de -45 a -10 dB) e, nos dois fundos, emenda o fim no começo.
Quando cada um toca: tools/cutscene/direct_abertura.gd."""
import subprocess
import wave
from pathlib import Path

import numpy as np

SRC = Path("assets/source/audio_ia/efeitos")
SFX = Path("assets/audio/sfx")
AMB = Path("assets/audio/ambience")
SR = 44100
# nome: (original, começo s, duração s, força dos 0,2 s mais fortes em dB, fade no fim s)
CUTS = {
    "luz": ("AB1", 0.1, 4.6, -25, 1.0), "mao": ("AB2", 0.1, 3.8, -25, 0.6), "suspiro": ("AB3", 0.0, 5.6, -21, 1.2),
    "vozes": ("AB4", 0.1, 6.8, -26, 1.0), "rachadura": ("AB5", 0.0, 0.95, -15, 0.3),
    "suga": ("AB6", 0.0, 1.42, -14, 0.04), # termina no pico: o silêncio vem de uma vez
    "olho": ("AB7", 0.0, 1.3, -13, 0.4), "grito": ("AB8", 0.0, 5.8, -9, 1.0), "queda": ("AB9", 0.0, 4.9, -12, 1.0),
    "brasa_apaga": ("AB12A", 0.0, 1.95, -31, 0.5), "brasa_acende": ("AB12B", 0.0, 1.45, -19, 0.4), "capa": ("AB13", 0.1, 7.8, -25, 1.5),
}
LOOPS = {"abertura_vento": ("AB10", -30), "abertura_abismo": ("AB11", -28)}


# visão das Ruínas, "a corrida do Veloz" (AR1 a AR5): ia_visao_<nome>
VISAO = {
    "passo": ("AR1", 0.05, 0.9, -13, 0.3), "desaba": ("AR2", 0.0, 5.4, -19, 1.2), "folego": ("AR3", 0.1, 5.2, -23, 1.2),
    "vira_pedra": ("AR4", 0.1, 3.8, -24, 0.4), "pega_luz": ("AR5", 0.1, 2.7, -29, 0.8),
}

# visão das Cavernas, "a última lição" (AC1 a AC5): ia_licao_<nome>
LICAO = {
    "corte_a": ("AC1A", 0.08, 0.6, -13, 0.3), "corte_b": ("AC1B", 0.0, 0.6, -13, 0.3), "corte_c": ("AC1C", 0.08, 0.7, -13, 0.3),
    "fio": ("AC2", 0.0, 0.62, -14, 0.25), "lamina_cai": ("AC3", 0.66, 0.75, -17, 0.35), "cristal_cresce": ("AC4", 0.1, 5.05, -13, 0.03),
    "garra_rasga": ("AC5", 0.0, 2.4, -11, 0.5),
}


def read(name: str, of: str = "abertura") -> np.ndarray:
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(SRC / f"{name}_{of}_v1.wav"), "-ac", "2", "-ar", str(SR), "-f", "s16le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, "<i2").reshape(-1, 2).astype(float) / 32768


def level(x: np.ndarray, target: float) -> np.ndarray:
    w = SR // 5
    loud = max(np.sqrt((x[i:i + w] ** 2).mean()) for i in range(0, max(len(x) - w, 1), w // 4))
    x = x * 10 ** (target / 20) / loud
    return x * min(1.0, 0.95 / np.abs(x).max())


def save(path: Path, x: np.ndarray) -> None:
    with wave.open(str(path), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


for name, (src, start, dur, target, fade) in [*CUTS.items(), *VISAO.items(), *LICAO.items()]:
    of = {"AR": "visao", "AC": "licao"}.get(src[:2], "abertura")
    x = read(src, of)[round(start * SR):round((start + dur) * SR)].copy()
    n, m = round(fade * SR), round(0.008 * SR)
    x[-n:] *= np.linspace(1, 0, n)[:, None] ** 1.5
    if start > 0:
        x[:m] *= np.linspace(0, 1, m)[:, None]
    save(SFX / f"ia_{of}_{name}.wav", level(x, target))
for name, (src, target) in LOOPS.items():
    x = read(src)
    n = 2 * SR
    k = np.linspace(0, 1, n)[:, None]
    x = np.vstack([x[-n:] * np.sqrt(1 - k) + x[:n] * np.sqrt(k), x[n:-n]])
    tmp = AMB / f"{name}.wav"
    save(tmp, level(x, target))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(tmp), "-c:a", "libvorbis", "-q:a", "5", str(AMB / f"{name}.ogg")], check=True)
    tmp.unlink()

# o desabamento de trás para a frente: cresce sem parar e corta no pico (o vale caindo, até o silêncio)
x = read("AR2", "visao")[:round(4.55 * SR)][::-1].copy()
x[:SR // 2] *= np.linspace(0, 1, SR // 2)[:, None]
x[-SR // 50:] *= np.linspace(1, 0, SR // 50)[:, None]
save(SFX / "ia_visao_desaba_cresce.wav", level(x, -11))
# o grito da abertura, ouvido de longe e de costas: só o grave
f = np.fft.rfftfreq(round(5.8 * SR), 1 / SR)
x = read("AB8")[:round(5.8 * SR)]
x = np.fft.irfft(np.fft.rfft(x, axis=0) / np.sqrt(1 + (f / 420) ** 6)[:, None], n=len(x), axis=0)
x[-SR:] *= np.linspace(1, 0, SR)[:, None]
save(SFX / "ia_visao_grito_longe.wav", level(x, -18))
