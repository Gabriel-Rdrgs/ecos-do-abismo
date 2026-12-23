"""Gera os efeitos sonoros placeholder de Ecos do Abismo (síntese procedural, sem banco de sons).

Uso (na raiz do repositório):
    python3 tools/audio/gen_sfx.py

Saída: assets/audio/sfx/*.wav (44,1 kHz, mono, 16 bits). Depois, abra o Godot (ou rode
`--headless --import`) para importar. Mesma semente = mesmos arquivos.

Direção (pedido do dev, 15/12): atmosfera DENSA e CARREGADA — nada "limpinho" nem agudo.
  - tudo passa por um passa-baixa (o padrão corta acima de ~4 kHz) e por saturação leve (grit);
  - impactos com corpo grave (40–120 Hz) e ruído "sujo" (marrom), não estalos brilhantes;
  - metal e sinos graves, desafinados (batimento) e abafados;
  - magia/cerimônias com "coro" (ruído e serras filtrados por formantes de vogal), não senos puros.
A reverberação fica nos buses do Godot (default_bus_layout.tres).
"""
from __future__ import annotations

import os
import sys
import wave

import numpy as np
from scipy import signal

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "sfx")
rng = np.random.default_rng(1307)


# ---------------------------------------------------------------- peças básicas
def t_axis(dur: float) -> np.ndarray:
    return np.arange(int(dur * SR)) / SR


def noise(dur: float) -> np.ndarray:
    return rng.uniform(-1.0, 1.0, int(dur * SR))


def brown(dur: float) -> np.ndarray:
    x = np.cumsum(rng.normal(0, 1, int(dur * SR)))
    x = signal.lfilter([1, -1], [1, -0.995], x)  # tira a deriva (DC)
    return x / (np.max(np.abs(x)) + 1e-9)


def lowpass(x: np.ndarray, hz: float, order: int = 2) -> np.ndarray:
    b, a = signal.butter(order, min(hz, SR * 0.45) / (SR / 2), "low")
    return signal.lfilter(b, a, x)


def highpass(x: np.ndarray, hz: float, order: int = 2) -> np.ndarray:
    b, a = signal.butter(order, hz / (SR / 2), "high")
    return signal.lfilter(b, a, x)


def bandpass(x: np.ndarray, lo: float, hi: float, order: int = 2) -> np.ndarray:
    b, a = signal.butter(order, [lo / (SR / 2), min(hi, SR * 0.45) / (SR / 2)], "band")
    return signal.lfilter(b, a, x)


def sweep_bandpass(x: np.ndarray, f0: float, f1: float, q: float = 2.0, blocks: int = 48) -> np.ndarray:
    """Passa-faixa cuja frequência central anda de f0 a f1 (o "fuuu" de um corte)."""
    out = np.zeros_like(x)
    n = len(x)
    edges = np.linspace(0, n, blocks + 1).astype(int)
    zi = None
    for i in range(blocks):
        k = i / max(blocks - 1, 1)
        fc = f0 * (f1 / f0) ** k
        bw = fc / q
        b, a = signal.butter(2, [max(fc - bw / 2, 30) / (SR / 2), min(fc + bw / 2, SR * 0.45) / (SR / 2)], "band")
        seg = x[edges[i]:edges[i + 1]]
        if zi is None or len(zi) != max(len(a), len(b)) - 1:
            zi = signal.lfilter_zi(b, a) * 0.0
        y, zi = signal.lfilter(b, a, seg, zi=zi)
        out[edges[i]:edges[i + 1]] = y
    return out


def env(dur: float, attack: float, decay: float, curve: float = 4.0) -> np.ndarray:
    """Envelope: sobe em `attack` s e cai exponencialmente (curve maior = queda mais rápida)."""
    t = t_axis(dur)
    a = np.clip(t / max(attack, 1e-4), 0, 1)
    d = np.exp(-curve * np.clip(t - attack, 0, None) / max(decay, 1e-4))
    return a * d


def swell(dur: float, rise: float, fall: float) -> np.ndarray:
    t = t_axis(dur)
    up = np.clip(t / rise, 0, 1) ** 2
    down = np.clip((dur - t) / fall, 0, 1) ** 1.5
    return up * down


def sine_sweep(dur: float, f0: float, f1: float, curve: float = 1.0) -> np.ndarray:
    t = t_axis(dur)
    k = (t / dur) ** curve
    f = f0 * (f1 / f0) ** k
    return np.sin(2 * np.pi * np.cumsum(f) / SR)


def bell(dur: float, f: float, ratios=(1.0, 2.76, 5.40, 8.93), decays=(1.0, 0.6, 0.35, 0.2),
         amps=(1.0, 0.5, 0.3, 0.15), detune: float = 0.0) -> np.ndarray:
    """Metal/sino: parciais inarmônicas que somem em tempos diferentes."""
    t = t_axis(dur)
    x = np.zeros_like(t)
    for r, d, a in zip(ratios, decays, amps):
        fr = f * r * (1 + rng.uniform(-detune, detune))
        x += a * np.sin(2 * np.pi * fr * t + rng.uniform(0, 6.28)) * np.exp(-t / (d * dur * 0.35))
    return x


def chord(dur: float, freqs, rise: float, fall: float, shimmer: float = 0.0) -> np.ndarray:
    t = t_axis(dur)
    x = np.zeros_like(t)
    for i, f in enumerate(freqs):
        vib = 1 + 0.003 * np.sin(2 * np.pi * (4.5 + i * 0.7) * t)
        ph = 2 * np.pi * np.cumsum(f * vib) / SR
        x += np.sin(ph) + 0.25 * np.sin(2 * ph) + shimmer * 0.15 * np.sin(3 * ph)
    return x / len(freqs) * swell(dur, rise, fall)


def thump(dur: float, f0: float, f1: float, decay: float) -> np.ndarray:
    """Baque grave: seno que despenca de f0 para f1."""
    return sine_sweep(dur, f0, f1, 0.35) * env(dur, 0.002, decay, 5.0)


def crackle(dur: float, rate: float, lo: float = 1500, hi: float = 7000) -> np.ndarray:
    """Estalos esparsos (brasa, cascalho)."""
    n = int(dur * SR)
    x = np.zeros(n)
    count = int(rate * dur)
    for p in rng.integers(0, max(n - 400, 1), count):
        ln = int(rng.integers(40, 300))
        x[p:p + ln] += rng.uniform(-1, 1, ln) * np.exp(-np.arange(ln) / (ln * 0.25)) * rng.uniform(0.3, 1.0)
    return bandpass(x, lo, hi)


def tail(x: np.ndarray, seconds: float, wet: float = 0.35, damp: float = 3500) -> np.ndarray:
    """Cauda de eco (reverberação simples por convolução com ruído decaindo)."""
    ir_t = t_axis(seconds)
    ir = lowpass(rng.normal(0, 1, len(ir_t)), damp) * np.exp(-5.0 * ir_t / seconds)
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    y = signal.fftconvolve(np.concatenate([x, np.zeros(len(ir))]), ir)[: len(x) + len(ir)]
    dry = np.concatenate([x, np.zeros(len(ir))])
    return dry * (1 - wet * 0.5) + y * wet


def pad(x: np.ndarray, dur: float) -> np.ndarray:
    n = int(dur * SR)
    if len(x) >= n:
        return x[:n]
    return np.concatenate([x, np.zeros(n - len(x))])


def mix(*parts: np.ndarray) -> np.ndarray:
    n = max(len(p) for p in parts)
    return sum(pad(p, n / SR) for p in parts)


def at(x: np.ndarray, delay: float) -> np.ndarray:
    return np.concatenate([np.zeros(int(delay * SR)), x])


def save(name: str, x: np.ndarray, peak_db: float = -1.0, soften: float = 4200.0) -> None:
    """soften: corta o que estiver acima dessa frequência (padrão 4,2 kHz: nada agudo/limpo)."""
    x = np.asarray(x, dtype=np.float64)
    if soften > 0:
        x = lowpass(x, soften, 2)
    x = x - np.mean(x)
    # rampa de 3 ms nas pontas: sem "clique" de início/fim
    r = min(int(0.003 * SR), len(x) // 4)
    if r > 0:
        x[:r] *= np.linspace(0, 1, r)
        x[-r:] *= np.linspace(1, 0, r)
    peak = np.max(np.abs(x)) + 1e-9
    x = x / peak * (10 ** (peak_db / 20))
    data = (np.clip(x, -1, 1) * 32767).astype("<i2")
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print(f"{name:22s} {len(x) / SR:5.2f}s")


# ---------------------------------------------------------------- peças "sujas"
def grit(x: np.ndarray, drive: float = 2.0) -> np.ndarray:
    """Saturação macia: engrossa e suja o som (como um amplificador forçado)."""
    peak = np.max(np.abs(x)) + 1e-9
    return np.tanh(x / peak * drive) / np.tanh(drive) * peak


def rumble(dur: float, hz: float = 110) -> np.ndarray:
    return lowpass(brown(dur), hz, 2)


VOWELS = {
    "a": ((730, 1.0), (1090, 0.5), (2440, 0.18)),
    "o": ((570, 1.0), (840, 0.45), (2410, 0.12)),
    "u": ((300, 1.0), (870, 0.3), (2240, 0.08)),
    "e": ((530, 1.0), (1840, 0.35), (2480, 0.12)),
    "i": ((300, 1.0), (2200, 0.3), (2900, 0.1)),
}


def formant(x: np.ndarray, vowel: str, shift: float = 1.0) -> np.ndarray:
    """Filtra pela "boca": o som ganha cor de vogal (coro, gemido, sussurro)."""
    out = np.zeros_like(x)
    for f, a in VOWELS[vowel]:
        out += bandpass(x, f * shift * 0.86, f * shift * 1.14) * a
    return out


def choir(dur: float, freqs, vowel: str, rise: float, fall: float, breath: float = 0.3) -> np.ndarray:
    """Coro grave e desafinado: 3 vozes por nota, serra + sopro, filtrado por vogal."""
    t = t_axis(dur)
    x = np.zeros_like(t)
    for f in freqs:
        for det in (-0.007, 0.0, 0.008):
            vib = 1 + 0.004 * np.sin(2 * np.pi * rng.uniform(4.2, 5.6) * t + rng.uniform(0, 6.28))
            x += signal.sawtooth(2 * np.pi * np.cumsum(f * (1 + det) * vib) / SR + rng.uniform(0, 6.28))
    x = x / (3 * len(freqs)) + noise(dur) * breath
    return formant(x, vowel) * swell(dur, rise, fall)


def groan(dur: float, f0: float, f1: float, vowel: str = "u") -> np.ndarray:
    """Gemido rouco (criatura, pedra rangendo ao longe): serra que escorrega de tom."""
    t = t_axis(dur)
    f = f0 * (f1 / f0) ** (t / dur) * (1 + 0.03 * np.sin(2 * np.pi * 5.5 * t)) \
        * (1 + 0.02 * lowpass(rng.normal(0, 1, len(t)), 8) * 30)
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    return grit(formant(saw + noise(dur) * 0.2, vowel), 1.8) * swell(dur, dur * 0.2, dur * 0.5)


# ---------------------------------------------------------------- receitas
def swing(i: int) -> np.ndarray:
    """Corte da lâmina: ar pesado sendo rasgado (grave, sem "fiu" agudo)."""
    d = 0.3
    f0, f1 = [(220, 1300), (190, 1150), (250, 1450)][i]
    air = sweep_bandpass(noise(d), f0, f1, q=1.2) * env(d, 0.04, 0.14, 3.2)
    weight = lowpass(noise(d), 450) * env(d, 0.03, 0.1, 3.5) * 0.7
    return grit(air + weight, 1.5)


def hit_flesh(i: int) -> np.ndarray:
    """Acerto em criatura: carne e cinza — baque fundo, rasgo sujo, esfarelar."""
    d = 0.4
    click = lowpass(noise(0.015), 2500) * env(0.015, 0.0005, 0.012, 4) * 0.5
    body = thump(d, [110, 100, 120][i], 38, 0.14) * 1.3
    flesh = lowpass(brown(0.22), 1200) * env(0.22, 0.003, 0.09, 4) * 0.9
    crunch = crackle(0.12, 220, 600, 2500) * 0.6
    return grit(mix(click, body, flesh, crunch), 2.5)


def hit_stone() -> np.ndarray:
    """Lâmina em pedra: pancada surda e lascas (o tinido é grave e abafado)."""
    knock = thump(0.25, 180, 80, 0.06) * 1.0
    ring = bell(0.6, 420, ratios=(1.0, 1.47, 2.09), decays=(0.4, 0.25, 0.15), amps=(1, 0.6, 0.3), detune=0.01) * 0.25
    chips = crackle(0.18, 150, 800, 3000) * 0.5
    return grit(mix(knock, ring, chips), 1.8)


def enemy_death() -> np.ndarray:
    """O Oco se desfaz: baque, último sopro e o corpo virando cinza."""
    boom = thump(0.9, 90, 28, 0.45) * 1.2
    collapse = lowpass(brown(1.4), 900) * env(1.4, 0.02, 0.9, 2.5) * 0.7
    grains = crackle(1.2, 70, 400, 2500) * env(1.2, 0.05, 0.8, 2.5) * 0.5
    exhale = formant(noise(1.0), "a", 0.8) * swell(1.0, 0.05, 0.8) * 0.5
    moan = groan(0.9, 110, 60) * 0.25
    return tail(mix(boom, collapse, grains, at(exhale, 0.05), at(moan, 0.05)), 1.2, 0.3, 1800)


def player_hurt() -> np.ndarray:
    """O Vagante apanha: pancada grossa e um ar arrancado do peito."""
    hit = thump(0.45, 95, 35, 0.18) * 1.3
    crack = lowpass(noise(0.04), 2500) * env(0.04, 0.001, 0.03, 4) * 0.6
    gasp = formant(noise(0.3), "a", 0.9) * env(0.3, 0.01, 0.15, 3) * 0.6
    return grit(mix(hit, crack, gasp), 2.5)


def player_death() -> np.ndarray:
    """Morte: o eco se parte e afunda — estrondo, gemido que desce e o vento engolindo."""
    d = 3.0
    boom = thump(1.8, 70, 22, 1.0) * 1.2
    fall = groan(2.4, 140, 55, "o") * 0.45
    choir_ = choir(2.6, [73.4, 77.8], "u", 0.2, 2.0) * 0.5  # meio-tom: aperto
    wind = lowpass(brown(d), 500) * swell(d, 0.4, 2.0) * 0.5
    return tail(mix(boom, fall, choir_, wind), 2.0, 0.4, 1500)


def step(i: int) -> np.ndarray:
    """Passo na pedra: pisada grave e arenosa (4 variações)."""
    d = 0.13
    tap = thump(d, [120, 110, 130, 115][i], 55, 0.03) * 1.0
    scuff = bandpass(noise(d), 200, [1300, 1500, 1200, 1400][i]) * env(d, 0.004, 0.05, 4) * 0.5
    grain = crackle(0.09, 80, 500, 2000) * 0.3
    return grit(mix(tap, scuff, grain), 1.6)


def jump() -> np.ndarray:
    """Pulo: a capa estala no ar e os pés empurram a pedra."""
    d = 0.22
    cloth = sweep_bandpass(noise(d), 200, 800, q=1.2) * env(d, 0.02, 0.1, 3.5) * 0.7
    push = thump(0.1, 110, 60, 0.04) * 0.6
    return mix(cloth, push)


def land(heavy: bool) -> np.ndarray:
    """Pouso (também nas lajes, num bus com menos reverberação)."""
    d = 0.6 if heavy else 0.3
    body = thump(d, 140 if heavy else 110, 32 if heavy else 50, 0.2 if heavy else 0.06) * 1.3
    dust = lowpass(brown(d), 1400 if heavy else 1800) * env(d, 0.003, 0.25 if heavy else 0.09, 4) * 0.7
    grain = crackle(d * 0.8, 160 if heavy else 90, 300, 2200) * env(d * 0.8, 0.01, d * 0.5, 3) * 0.4
    return grit(mix(body, dust, grain), 2.0)


def dash() -> np.ndarray:
    """Dash: rajada grave, o ar empurrado de uma vez."""
    d = 0.45
    air = sweep_bandpass(noise(d), 150, 900, q=1.0) * env(d, 0.01, 0.2, 2.8) * 1.0
    push = rumble(d, 180) * env(d, 0.005, 0.15, 3) * 0.6
    snap = lowpass(noise(0.02), 2000) * env(0.02, 0.0005, 0.015, 4) * 0.3
    return grit(mix(snap, air, push), 1.6)


def cast() -> np.ndarray:
    """Magia (Eco): um coro baixo se acende e o dardo sai num sopro escuro."""
    d = 0.8
    t = t_axis(d)
    fc = 110 * (1 + 0.25 * (t / d))
    mod = np.sin(2 * np.pi * fc * 1.5 * t) * 2.5 * np.exp(-t * 4)
    fm = np.sin(2 * np.pi * np.cumsum(fc) / SR + mod) * env(d, 0.01, 0.35, 3) * 0.5
    voices = choir(0.7, [146.8, 155.6], "u", 0.06, 0.5) * 0.6
    whoosh = sweep_bandpass(noise(d), 200, 1200, q=2) * swell(d, 0.08, 0.5) * 0.4
    return tail(mix(fm, voices, whoosh), 0.6, 0.3, 2000)


def spell_impact() -> np.ndarray:
    burst = lowpass(brown(0.5), 1500) * env(0.5, 0.002, 0.14, 4) * 0.8
    low = thump(0.3, 150, 50, 0.1) * 1.0
    ring = bell(0.6, 330, ratios=(1.0, 2.0, 3.01), decays=(0.4, 0.25, 0.15), amps=(1, 0.4, 0.2), detune=0.006) * 0.2
    return tail(grit(mix(burst, low, ring), 1.8), 0.5, 0.25, 2000)


def pogo(precise: bool) -> np.ndarray:
    """Ressonância do golpe para baixo: um sino grave e rachado que zumbe (batimento)."""
    d = 1.3 if precise else 0.6
    f = 293.7 if precise else 261.6
    ring = bell(d, f, ratios=(1.0, 2.0, 2.76, 4.07), decays=(1.0, 0.6, 0.4, 0.2), amps=(1, 0.4, 0.3, 0.1), detune=0.003)
    beat = bell(d, f * 1.012, ratios=(1.0, 2.0), decays=(1.0, 0.5), amps=(0.6, 0.2))
    ring = (ring + beat) * env(d, 0.002, d * 0.6, 3.0) * (0.5 if precise else 0.3)
    knock = thump(0.15, 180, 70, 0.05) * 0.9
    return tail(grit(mix(knock, ring), 1.4), 0.8 if precise else 0.4, 0.25, 2200)


def heal() -> np.ndarray:
    """Lasca de Âmbar: esfarela na mão e um coro quente sobe pelo peito."""
    crumble = crackle(0.3, 250, 500, 2500) * 0.8
    warm = choir(1.5, [110.0, 164.8, 220.0, 277.2], "o", 0.3, 0.9) * 0.7
    hum = np.sin(2 * np.pi * 55 * t_axis(1.5)) * swell(1.5, 0.3, 0.9) * 0.3
    return tail(mix(crumble, at(warm, 0.05), at(hum, 0.05)), 1.0, 0.3, 1800)


def anchor_light() -> np.ndarray:
    """Acender uma Âncora: sopro de chama, gongo grave e um coro antigo que acorda."""
    d = 3.2
    whoosh = sweep_bandpass(noise(0.9), 120, 900, q=1.2) * swell(0.9, 0.35, 0.5) * 0.7
    gong = bell(d, 73.4, ratios=(1.0, 2.0, 2.98, 4.2, 5.9), decays=(1.0, 0.7, 0.5, 0.35, 0.2),
                amps=(1.0, 0.6, 0.35, 0.2, 0.1), detune=0.005) * 0.7
    fire = crackle(d, 25, 700, 3000) * swell(d, 0.5, 1.5) * 0.4
    voices = choir(2.6, [73.4, 110.0, 146.8, 174.6], "a", 0.6, 1.6) * 0.55
    return tail(mix(whoosh, at(gong, 0.55), at(fire, 0.5), at(voices, 0.65)), 2.0, 0.4, 1800)


def anchor_rest() -> np.ndarray:
    """Descansar: o coro respira baixo e o fogo estala."""
    d = 2.2
    voices = choir(d, [73.4, 110.0, 146.8], "o", 0.5, 1.3) * 0.6
    fire = crackle(d, 18, 700, 3000) * swell(d, 0.3, 1.2) * 0.35
    breath = lowpass(noise(d), 700) * swell(d, 0.4, 1.2) * 0.2
    return tail(mix(voices, fire, breath), 1.4, 0.35, 1800)


def pickup() -> np.ndarray:
    """Item comum (âmbar): duas batidas de cristal grosso, abafadas, e um zumbido."""
    a = bell(0.8, 392.0, ratios=(1.0, 2.0, 3.0), decays=(0.8, 0.4, 0.2), amps=(1, 0.3, 0.1), detune=0.004) * 0.35
    b = at(bell(0.9, 587.3, ratios=(1.0, 2.0, 3.0), decays=(0.8, 0.4, 0.2), amps=(1, 0.3, 0.1), detune=0.004) * 0.3, 0.09)
    hum = np.sin(2 * np.pi * 98 * t_axis(0.9)) * swell(0.9, 0.05, 0.7) * 0.25
    return tail(lowpass(mix(a, b, hum), 2200), 0.7, 0.3, 1800)


def item_get() -> np.ndarray:
    """Fragmento de Memória: ar sendo puxado e um coro em menor que acolhe."""
    rise = sweep_bandpass(noise(1.0), 150, 1500, q=3) * swell(1.0, 0.8, 0.15) * 0.35
    voices = at(choir(2.0, [98.0, 146.8, 196.0, 233.1], "a", 0.15, 1.3) * 0.7, 0.8)
    toll = at(bell(1.6, 196.0, ratios=(1.0, 2.0, 2.76), decays=(1.0, 0.5, 0.3), amps=(1, 0.3, 0.15), detune=0.004) * 0.35, 0.85)
    return tail(mix(rise, voices, toll), 1.6, 0.4, 1800)


def ability_get() -> np.ndarray:
    """Nova habilidade: estrondo, coro grande em lá menor, gongo e sinos graves."""
    d = 5.0
    boom = thump(2.5, 55, 22, 1.4) * 1.3
    impact = lowpass(brown(1.5), 900) * env(1.5, 0.005, 0.7, 3) * 0.7
    voices = choir(d, [55.0, 82.4, 110.0, 130.8, 164.8], "a", 0.4, 2.6) * 0.9
    gong = at(bell(3.5, 110.0, ratios=(1.0, 2.0, 2.98, 4.2), decays=(1.0, 0.6, 0.4, 0.2), detune=0.004) * 0.4, 0.3)
    bells = mix(*[at(bell(2.4, f, ratios=(1.0, 2.0, 2.76), decays=(1.0, 0.5, 0.3), amps=(1, 0.3, 0.15), detune=0.004) * 0.18, dl)
                  for f, dl in ((220.0, 0.6), (261.6, 0.9), (329.6, 1.2))])
    deep = rumble(d, 90) * swell(d, 0.2, 2.5) * 0.5
    return tail(mix(boom, impact, voices, gong, bells, deep), 3.0, 0.45, 1600)


def amber_burn() -> np.ndarray:
    """Queimar o âmbar: sopro, baque, labareda estalando e um coro quente que fica."""
    whoosh = sweep_bandpass(noise(0.7), 150, 1400, q=1.0) * swell(0.7, 0.45, 0.25) * 0.8
    thud = thump(0.7, 90, 35, 0.35) * 1.1
    flare = lowpass(brown(1.5), 1500) * env(1.5, 0.01, 0.9, 3) * 0.7
    fire = crackle(2.4, 70, 500, 3000) * env(2.4, 0.05, 1.6, 2.2) * 0.7
    voices = choir(2.2, [110.0, 138.6, 164.8], "o", 0.15, 1.4) * 0.55
    return tail(mix(whoosh, at(thud, 0.55), at(flare, 0.55), at(fire, 0.55), at(voices, 0.6)), 1.4, 0.3, 1800)


def wall_break() -> np.ndarray:
    """Parede rachada cai: estalo seco, desabamento grave e cascalho."""
    d = 1.8
    crack = lowpass(noise(0.06), 2500) * env(0.06, 0.001, 0.05, 3) * 0.8
    boom = thump(1.0, 80, 28, 0.5) * 1.3
    rubble = lowpass(brown(d), 1500) * env(d, 0.02, 1.0, 2.2) * 0.8
    pebbles = crackle(d, 40, 400, 2500) * env(d, 0.1, 1.3, 2) * 0.6
    return grit(mix(crack, boom, rubble, pebbles), 2.0)


def chain_clink(i: int) -> np.ndarray:
    """Correntes pesadas sacudindo (reservado: pogo em corrente, lajes virando)."""
    base = [520, 580][i]
    links = mix(*[at(bell(0.5, base * r, ratios=(1.0, 2.43, 4.1), decays=(0.5, 0.3, 0.15),
                          amps=(1, 0.4, 0.15), detune=0.01) * a, dl)
                  for r, a, dl in ((1.0, 0.4, 0.0), (1.12, 0.3, 0.05), (0.94, 0.25, 0.12), (1.07, 0.15, 0.2))])
    knock = thump(0.15, 160, 70, 0.05) * 0.7
    return lowpass(grit(mix(knock, links), 1.5), 2500)


def slab_creak() -> np.ndarray:
    """Laje de uma corrente vira: rangido grave de ferro e pedra, corrente sacudindo."""
    d = 1.1
    t = t_axis(d)
    f = 62 + 18 * np.sin(2 * np.pi * 1.3 * t) + 6 * rng.normal(0, 1, len(t)).cumsum() / np.sqrt(len(t))
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    creak = bandpass(saw, 300, 1200) * swell(d, 0.15, 0.4) * 0.5
    grind = lowpass(brown(d), 350) * swell(d, 0.2, 0.4) * 0.6
    rattle = mix(*[at(bell(0.35, 560 * rng.uniform(0.9, 1.15), ratios=(1, 2.4), decays=(0.4, 0.2), amps=(1, 0.3)) * 0.12, dl)
                   for dl in np.sort(rng.uniform(0.1, 0.9, 7))])
    return grit(mix(creak, grind, rattle), 1.6)


def door_open() -> np.ndarray:
    """Porta de pedra: arrasta pesada e trava com um baque."""
    d = 1.6
    t = t_axis(d)
    grind = lowpass(brown(d), 400) * (0.6 + 0.4 * np.sin(2 * np.pi * 7 * t) ** 2) * swell(d, 0.15, 0.35) * 0.9
    scrape = bandpass(noise(d), 500, 1800) * swell(d, 0.2, 0.4) * (0.5 + 0.5 * np.sin(2 * np.pi * 11 * t)) * 0.15
    thud = at(thump(0.6, 90, 35, 0.25) * 1.2, 1.2)
    return grit(mix(grind, scrape, thud), 1.6)


def moth_windup() -> np.ndarray:
    """Mariposa avisa: asas batendo fundo e um chiado rouco que sobe."""
    d = 0.55
    t = t_axis(d)
    flutter = bandpass(noise(d), 150, 900) * (0.4 + 0.6 * (np.sin(2 * np.pi * 28 * t) > 0)) * swell(d, 0.1, 0.1) * 0.8
    f = 700 + 600 * (t / d) ** 1.5
    hiss = np.sin(2 * np.pi * np.cumsum(f) / SR + 3.0 * np.sin(2 * np.pi * 190 * t)) * swell(d, 0.25, 0.08) * 0.25
    return lowpass(grit(mix(flutter, hiss, formant(noise(d), "i", 0.8) * swell(d, 0.3, 0.1) * 0.3), 1.8), 2800)


def moth_dive() -> np.ndarray:
    d = 0.45
    air = sweep_bandpass(noise(d), 1400, 300, q=1.4) * env(d, 0.01, 0.25, 3) * 0.9
    shriek = sine_sweep(d, 1200, 600, 0.7) * env(d, 0.005, 0.2, 4) * 0.1
    return grit(mix(air, shriek), 1.5)


def oco_windup() -> np.ndarray:
    """Oco Cinzento ergue a arma: rosnado rouco, fundo."""
    d = 0.6
    t = t_axis(d)
    f = 58 + 8 * np.sin(2 * np.pi * 5 * t) + 14 * (t / d)
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    growl = formant(saw, "o", 0.8) * swell(d, 0.12, 0.2) * 0.8
    breath = formant(noise(d), "u", 0.9) * swell(d, 0.1, 0.2) * 0.5
    return grit(mix(growl, breath), 3.0)


def oco_attack() -> np.ndarray:
    d = 0.4
    air = sweep_bandpass(noise(d), 200, 900, q=1.3) * env(d, 0.03, 0.15, 3) * 0.9
    saw = signal.sawtooth(2 * np.pi * np.cumsum(np.linspace(85, 50, int(d * SR))) / SR)
    grunt = formant(saw, "a", 0.8) * env(d, 0.01, 0.12, 4) * 0.7
    return grit(mix(air, grunt), 2.2)


def eco_recover() -> np.ndarray:
    """Recuperar o eco perdido: um sopro ao contrário e um sino grave com coro."""
    rev = (lowpass(brown(0.6), 1500) * np.linspace(0, 1, int(0.6 * SR)) ** 3) * 0.6
    ring = at(bell(1.6, 220.0, ratios=(1.0, 2.0, 3.0), decays=(1.0, 0.5, 0.3), amps=(1, 0.3, 0.15), detune=0.003) * 0.45, 0.58)
    voices = at(choir(1.4, [110.0, 164.8, 220.0], "o", 0.05, 1.0) * 0.5, 0.58)
    return tail(mix(rev, ring, voices), 1.2, 0.35, 1800)


def hazard_return() -> np.ndarray:
    """Espinhos/abismo: o Vagante se desfaz em eco e volta ao chão seguro."""
    d = 1.0
    dissolve = sweep_bandpass(noise(d), 1500, 200, q=3) * swell(d, 0.02, 0.6) * 0.5
    moan = groan(d, 120, 70, "u") * 0.3
    return tail(mix(dissolve, moan), 0.7, 0.3, 1800)


def ui(kind: str) -> np.ndarray:
    def soft_bell(f: float, dur: float) -> np.ndarray:
        return bell(dur, f, ratios=(1.0, 2.0), decays=(0.6, 0.3), amps=(1, 0.2), detune=0.002)
    if kind == "move":
        return mix(thump(0.08, 420, 260, 0.015), lowpass(noise(0.01), 1500) * 0.2) * 0.5
    if kind == "confirm":
        return lowpass(mix(soft_bell(293.7, 0.4), at(soft_bell(440.0, 0.45), 0.06)), 2200) * 0.35
    if kind == "back":
        return lowpass(mix(soft_bell(293.7, 0.3), at(soft_bell(220.0, 0.35), 0.05)), 2000) * 0.35
    # abrir menu (pausa / Âncora)
    return tail(mix(soft_bell(146.8, 0.9) * 0.4, choir(0.9, [73.4, 110.0], "o", 0.1, 0.6) * 0.3), 0.6, 0.3, 1600)


def ambience_ruinas() -> np.ndarray:
    """Fundo das Ruínas (24 s em laço): ronco da terra, vento grosso, drone que "bate",
    gemidos de pedra ao longe, desabamentos distantes e um coro quase inaudível."""
    d = 24.0
    t = t_axis(d)
    gust = 0.55 + 0.25 * np.sin(2 * np.pi * t / d * 3) + 0.2 * np.sin(2 * np.pi * t / d * 7 + 1.0)
    ground = rumble(d, 90) * (0.8 + 0.2 * np.sin(2 * np.pi * t / d * 2)) * 0.9
    wind = (lowpass(brown(d), 500) * 0.8 + bandpass(noise(d), 250, 700) * 0.12) * gust
    drone = (np.sin(2 * np.pi * 41.2 * t) + 0.8 * np.sin(2 * np.pi * 55.0 * t)
             + 0.7 * np.sin(2 * np.pi * 58.27 * t) + 0.3 * np.sin(2 * np.pi * 82.4 * t))
    drone = grit(drone * (0.7 + 0.3 * np.sin(2 * np.pi * t / d * 2 + 2)), 1.3) * 0.12
    voices = choir(d, [55.0, 82.4], "u", 6.0, 8.0, breath=0.1) * 0.25
    x = ground + wind + drone + voices
    # eventos ao longe (com cauda grande e abafada)
    for start, f0, f1 in ((3.0, 80, 55), (11.5, 65, 48), (18.0, 90, 62)):
        g = tail(lowpass(groan(3.0, f0, f1, "o"), 400) * 0.25, 2.5, 0.6, 700)
        x = mix(x, at(g, start))
    for start in (7.5, 15.0):
        fall = mix(thump(0.8, 70, 30, 0.4) * 0.5, lowpass(crackle(1.5, 30, 300, 1500), 1200) * env(1.5, 0.05, 1.0, 2.5) * 0.4)
        x = mix(x, at(tail(fall, 2.0, 0.6, 700) * 0.35, start))
    x = x[: int(d * SR) + int(2.0 * SR)]
    x = pad(x, d + 2.0)
    # emenda: cruza os 2 s finais com o começo
    fade = int(2.0 * SR)
    head = x[:fade].copy()
    x = x[fade:]
    ramp = np.linspace(0, 1, fade)
    x[-fade:] = x[-fade:] * (1 - ramp) + head * ramp
    return x


def whisper_placeholder(i: int) -> np.ndarray:
    """Sussurro provisório (até o dev gravar as falas em latim): sílabas de sopro com cor de vogal."""
    syl = [("e", "u", "o", "a"), ("a", "e", "i", "u", "o"), ("o", "i", "a")][i]
    parts = []
    tcur = 0.0
    for v in syl:
        sd = rng.uniform(0.18, 0.32)
        cons = highpass(noise(0.05), 2000) * env(0.05, 0.005, 0.03, 3) * 0.25
        vow = formant(noise(sd), v, rng.uniform(0.9, 1.05)) * swell(sd, 0.05, 0.12)
        parts.append(at(mix(cons, at(vow, 0.03)), tcur))
        tcur += sd + rng.uniform(0.02, 0.12)
    return highpass(mix(*parts), 250)


# ---------------------------------------------------------------- Guardião das Sombras (chefe)
def guardiao_windup() -> np.ndarray:
    """O Guardião prepara um golpe: armadura rangendo, a glaive arrastando e um rosnado fundo de eco."""
    d = 0.8
    t = t_axis(d)
    f = 42 + 6 * np.sin(2 * np.pi * 3 * t) + 10 * (t / d)
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    growl = formant(saw, "o", 0.7) * swell(d, 0.25, 0.15) * 0.7
    creak = bandpass(noise(d), 180, 900) * (0.5 + 0.5 * np.sin(2 * np.pi * 9 * t)) * swell(d, 0.3, 0.2) * 0.35
    metal = bell(d, 96, decays=(0.8, 0.5, 0.3, 0.2)) * env(d, 0.01, 0.5, 3) * 0.25
    return grit(mix(growl, creak, metal), 2.6)


def guardiao_strike() -> np.ndarray:
    """O golpe da glaive: ar pesado rasgado de uma vez e o peso do corpo indo junto."""
    d = 0.55
    air = sweep_bandpass(noise(d), 160, 1100, q=1.2) * env(d, 0.04, 0.2, 3) * 1.0
    body = thump(d, 90, 38, 0.18) * 0.8
    saw = signal.sawtooth(2 * np.pi * np.cumsum(np.linspace(70, 40, int(d * SR))) / SR)
    grunt = formant(saw, "a", 0.7) * env(d, 0.02, 0.15, 4) * 0.5
    return grit(mix(air, body, grunt), 2.4)


def guardiao_impact() -> np.ndarray:
    """A lâmina crava no chão: pancada surda, pedra lascando e o metal vibrando grave."""
    d = 1.2
    boom = thump(0.8, 110, 30, 0.3) * 1.3
    chips = crackle(0.5, 120, 400, 2600) * env(0.5, 0.002, 0.3, 3) * 0.6
    ring = bell(d, 74, decays=(1.0, 0.6, 0.3, 0.15)) * env(d, 0.003, 0.9, 2.5) * 0.35
    dust = lowpass(brown(d), 1200) * env(d, 0.01, 0.6, 3) * 0.6
    return grit(mix(boom, pad(chips, d), ring, dust), 2.2)


def guardiao_phase() -> np.ndarray:
    """Fase 2: a armadura racha e a sombra explode — rugido em coro, estrondo e vento puxado."""
    d = 2.4
    roar = choir(d, (55, 58, 82), "a", 0.5, 1.2, breath=0.5) * 0.8
    boom = at(thump(1.2, 70, 24, 0.6), 0.45) * 1.2
    crack = at(lowpass(noise(0.08), 2200) * env(0.08, 0.001, 0.06, 3), 0.42) * 0.9
    wind = sweep_bandpass(noise(d), 200, 700, q=1.0) * swell(d, 0.6, 1.2) * 0.5
    return tail(grit(mix(roar, pad(boom, d), pad(crack, d), wind), 2.0), 1.2, 0.3)


def guardiao_sink() -> np.ndarray:
    """Passo de sombra: o corpo afunda numa poça — borbulho grosso e um sopro que some."""
    d = 0.9
    t = t_axis(d)
    bubbles = bandpass(noise(d), 80, 500) * (0.3 + 0.7 * (np.sin(2 * np.pi * 7 * t) > 0.6)) * swell(d, 0.1, 0.4) * 0.9
    breath = formant(noise(d), "u", 0.7) * swell(d, 0.2, 0.5) * 0.5
    low = sine_sweep(d, 70, 35) * swell(d, 0.1, 0.5) * 0.6
    return grit(mix(bubbles, breath, low), 2.0)


def guardiao_death() -> np.ndarray:
    """O Guardião cai: a glaive bate na pedra, o eco geme e a armadura vira poeira."""
    d = 3.0
    clang = bell(1.6, 82, decays=(1.0, 0.6, 0.3, 0.2)) * env(1.6, 0.002, 1.2, 2.2) * 0.6
    boom = thump(1.0, 90, 26, 0.5) * 1.1
    moan = at(groan(1.8, 90, 40, "o") * swell(1.8, 0.3, 1.0), 0.6) * 0.6
    ash = lowpass(brown(d), 1400) * swell(d, 0.8, 1.8) * 0.6
    return tail(grit(mix(pad(clang, d), pad(boom, d), pad(moan, d), ash), 2.0), 1.5, 0.35)


def guardiao_energy() -> np.ndarray:
    """Golpe carregado: a glaive puxa o eco — coro grave que sobe e um zumbido teal crescendo."""
    d = 1.1
    t = t_axis(d)
    rise = choir(d, (73, 110, 147), "o", 0.9, 0.15, breath=0.4) * 0.7
    f = 110 + 90 * (t / d) ** 2
    hum = np.sin(2 * np.pi * np.cumsum(f) / SR) * swell(d, 0.8, 0.1) * 0.35
    suck = sweep_bandpass(noise(d), 300, 1200, q=1.5) * swell(d, 0.9, 0.08) * 0.4
    return grit(mix(rise, hum, suck), 1.8)


def guardiao_wave() -> np.ndarray:
    """A onda de energia sai: rasgo de ar grave com cauda de eco."""
    d = 0.9
    air = sweep_bandpass(noise(d), 900, 180, q=1.1) * env(d, 0.01, 0.45, 2.5) * 1.0
    body = thump(0.5, 120, 45, 0.2) * 0.7
    ring = choir(d, (98, 147), "a", 0.02, 0.8, breath=0.6) * env(d, 0.01, 0.6, 2.5) * 0.35
    return tail(grit(mix(air, pad(body, d), ring), 2.0), 0.6, 0.3)


def main() -> None:
    global OUT
    os.makedirs(OUT, exist_ok=True)
    for i in range(3):
        save(f"swing_{i + 1}", swing(i), -3, soften=3500)
        save(f"hit_{i + 1}", hit_flesh(i), -1, soften=3800)
    save("hit_stone", hit_stone(), -2, soften=3500)
    save("enemy_death", enemy_death(), soften=3500)
    save("player_hurt", player_hurt(), -1, soften=3500)
    save("player_death", player_death(), soften=3000)
    for i in range(4):
        save(f"step_{i + 1}", step(i), -6, soften=2500)
    save("jump", jump(), -6, soften=2500)
    save("land", land(False), -4, soften=3000)
    save("land_heavy", land(True), soften=3000)
    save("dash", dash(), -2, soften=3000)
    save("cast", cast(), -2, soften=3500)
    save("spell_impact", spell_impact(), -2, soften=3500)
    save("pogo", pogo(True), soften=3000)
    save("pogo_soft", pogo(False), -3, soften=3000)
    save("heal", heal(), -2)
    save("anchor_light", anchor_light())
    save("anchor_rest", anchor_rest(), -3)
    save("pickup", pickup(), -2)
    save("item_get", item_get(), -2)
    save("ability_get", ability_get())
    save("amber_burn", amber_burn())
    save("wall_break", wall_break(), -1, soften=3500)
    for i in range(2):
        save(f"chain_{i + 1}", chain_clink(i), -4)
    save("slab_creak", slab_creak(), -3)
    save("door_open", door_open(), -2)
    save("moth_windup", moth_windup(), -3)
    save("moth_dive", moth_dive(), -3)
    save("oco_windup", oco_windup(), -3)
    save("oco_attack", oco_attack(), -3)
    save("eco_recover", eco_recover(), -2)
    save("hazard_return", hazard_return(), -3)
    for k in ("move", "confirm", "back", "open"):
        save(f"ui_{k}", ui(k), -6, soften=2500)
    save("amb_ruinas", ambience_ruinas(), -6, soften=2500)
    # sussurros provisórios: o dev troca pelas falas gravadas (ver docs/05_ai_handoffs/sussurros_latim.md)
    sfx_out = OUT
    OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "ambience", "sussurros")
    os.makedirs(OUT, exist_ok=True)
    for i in range(3):
        save(f"provisorio_{i + 1}", whisper_placeholder(i), -3, soften=5000)
    OUT = sfx_out
    # chefe (no fim, para não mudar a semente dos sons acima)
    save("guardiao_windup", guardiao_windup(), -3, soften=3200)
    save("guardiao_strike", guardiao_strike(), -2, soften=3400)
    save("guardiao_impact", guardiao_impact(), -1, soften=3200)
    save("guardiao_phase", guardiao_phase(), -1, soften=3000)
    save("guardiao_sink", guardiao_sink(), -3, soften=3000)
    save("guardiao_death", guardiao_death(), -1, soften=3000)
    save("guardiao_energy", guardiao_energy(), -3, soften=3200)
    save("guardiao_wave", guardiao_wave(), -2, soften=3200)



# --- Sinos que tocam quando acertados (Santuário, dev 17/12). Gerados à parte: `python3 gen_sfx.py sinos`
# (semente própria: não mexe nos outros sons).
def _shaped(x: np.ndarray, attack: float, decay: float, curve: float) -> np.ndarray:
    """x * envelope, com o envelope do mesmo tamanho de x (os arredondamentos não batem sempre)."""
    e = env(len(x) / SR, attack, decay, curve)
    n = min(len(x), len(e))
    return x[:n] * e[:n]


def sineta(i: int) -> np.ndarray:
    """Sineta pendurada: aguda, clara, com um batimento leve; cada variação num tom."""
    f = (880.0, 988.0, 784.0)[i]
    d = 2.2
    ring = bell(d, f, ratios=(1.0, 2.0, 2.76, 4.1), decays=(1.0, 0.55, 0.35, 0.18), amps=(1, 0.35, 0.3, 0.12),
                detune=0.004)
    beat = bell(d, f * 1.006, ratios=(1.0,), decays=(0.8,), amps=(0.35,))
    clap = sweep_bandpass(noise(0.03), 4000, 2500, q=2.0) * env(0.03, 0.001, 0.02, 3.0) * 0.4
    return tail(_shaped(mix(ring, beat, pad(clap, d)), 0.002, d * 0.95, 1.6), 0.3, 0.2)


def sino_caido() -> np.ndarray:
    """Sino caído no chão, rachado: um "clonc" abafado e desafinado que morre logo."""
    d = 1.4
    ring = bell(d, 392.0, ratios=(1.0, 1.52, 2.31, 3.2), decays=(0.7, 0.4, 0.25, 0.15), amps=(1, 0.7, 0.4, 0.2),
                detune=0.02)
    crack = bell(d, 397.0, ratios=(1.0, 1.5), decays=(0.5, 0.3), amps=(0.7, 0.3))
    knock = thump(0.25, 220, 90, 0.12) * 0.6
    return grit(_shaped(mix(ring, crack, pad(knock, d)), 0.002, d * 0.9, 2.2), 1.4)


def sino_grande() -> np.ndarray:
    """O sino grande da torre (de longe, só uma magia alcança): "bong" grave e longo, com batimento."""
    d = 5.0
    ring = bell(d, 98.0, ratios=(1.0, 2.0, 2.4, 3.0, 4.2, 5.4), decays=(1.0, 0.8, 0.6, 0.45, 0.3, 0.2),
                amps=(1, 0.6, 0.5, 0.35, 0.2, 0.12), detune=0.003)
    beat = bell(d, 98.0 * 1.004, ratios=(1.0, 2.0), decays=(1.0, 0.7), amps=(0.5, 0.25))
    strike = thump(0.3, 160, 70, 0.15) * 0.5
    return tail(_shaped(mix(ring, beat, pad(strike, d)), 0.004, d * 0.97, 1.3), 0.8, 0.35)


def main_sinos() -> None:
    global rng
    rng = np.random.default_rng(1712)
    os.makedirs(OUT, exist_ok=True)
    for i in range(3):
        save(f"sineta_{i + 1}", sineta(i), -6, soften=6000)
    save("sino_caido", sino_caido(), -4, soften=3500)
    save("sino_grande", sino_grande(), -2, soften=2500)


# --- Afinidade do inimigo ao tipo de dano (dev 17/12). `python3 gen_sfx.py afinidade` (semente própria).
def afinidade_imune() -> np.ndarray:
    """Imune: "tinido" seco e curto, metal sem carne (o golpe não entrou)."""
    d = 0.35
    ring = bell(d, 1320.0, ratios=(1.0, 2.4, 3.9), decays=(0.25, 0.15, 0.08), amps=(1, 0.5, 0.3), detune=0.01)
    tick = sweep_bandpass(noise(0.02), 5000, 3000, q=3.0) * env(0.02, 0.0005, 0.015, 3.0)
    return _shaped(mix(ring * 0.7, pad(tick, d)), 0.0008, d * 0.6, 3.0)


def afinidade_fraco() -> np.ndarray:
    """Fraqueza: um baque mais cheio com um brilho por cima (o golpe "entrou fundo")."""
    d = 0.55
    body = thump(d, 140, 55, 0.18)
    shine = bell(d, 660.0, ratios=(1.0, 2.0, 3.0), decays=(0.35, 0.2, 0.12), amps=(0.45, 0.25, 0.12))
    crack = bandpass(noise(0.06), 900, 3000) * env(0.06, 0.001, 0.05, 3.0) * 0.5
    return tail(mix(body, shine, pad(crack, d)), 0.25, 0.2)


def afinidade_resistido() -> np.ndarray:
    """Resistido: batida abafada, sem brilho (como bater num saco de areia)."""
    d = 0.3
    body = thump(d, 110, 70, 0.08) * 0.8
    muff = lowpass(noise(0.08), 500) * env(0.08, 0.001, 0.07, 3.0) * 0.6
    return mix(body, pad(muff, d))


# --- Ritos da Liriel (dev 17/12). `python3 gen_sfx.py ritos` (semente própria).
def rito_cura() -> np.ndarray:
    """Luz Reconfortante: um acorde morno que sobe e se abre, com um sino leve."""
    d = 1.6
    pad_ = chord(d, (392.0, 493.9, 587.3), 0.25, 1.1, shimmer=0.3) * 0.6
    ring = bell(d, 1174.7, ratios=(1.0, 2.0), decays=(0.6, 0.3), amps=(0.35, 0.12))
    return tail(mix(pad_, at(ring, 0.12)), 0.6, 0.3)


def rito_lamina() -> np.ndarray:
    """Lâmina Sagrada: a lâmina "acende": um raspar metálico que vira um brilho agudo."""
    d = 1.1
    scrape = sweep_bandpass(noise(0.35), 1800, 5200, q=4.0) * env(0.35, 0.05, 0.28, 2.0) * 0.5
    ring = bell(d, 1568.0, ratios=(1.0, 1.5, 2.0), decays=(0.8, 0.5, 0.3), amps=(0.6, 0.25, 0.2), detune=0.003)
    return tail(mix(pad(scrape, d), at(ring, 0.18)), 0.5, 0.3)


def loja_compra() -> np.ndarray:
    """Compra na loja: o Eco sai num sopro e um sino curto confirma."""
    d = 0.9
    breath = sweep_bandpass(noise(0.4), 900, 2600, q=2.5) * env(0.4, 0.08, 0.3, 2.0) * 0.35
    ring = bell(d, 880.0, ratios=(1.0, 2.0, 3.0), decays=(0.5, 0.3, 0.2), amps=(0.5, 0.2, 0.1))
    return tail(mix(pad(breath, d), at(ring, 0.2)), 0.4, 0.25)


def agulha_arremesso() -> np.ndarray:
    """Agulha de cristal: um "fiu" curto e agudo, com um tilintar de vidro."""
    d = 0.4
    whoosh = sweep_bandpass(noise(0.18), 2500, 6000, q=3.0) * env(0.18, 0.01, 0.15, 2.5) * 0.6
    tink = bell(d, 2093.0, ratios=(1.0, 2.7), decays=(0.25, 0.12), amps=(0.35, 0.15))
    return mix(pad(whoosh, d), tink)


def sebo_lamina() -> np.ndarray:
    """Sebo passado na lâmina: um chiado gorduroso que acende num brilho."""
    d = 0.9
    sizzle = bandpass(noise(0.5), 2000, 6000) * env(0.5, 0.03, 0.45, 1.5) * 0.35
    ring = bell(d, 1318.5, ratios=(1.0, 2.0), decays=(0.5, 0.3), amps=(0.4, 0.15))
    return tail(mix(pad(sizzle, d), at(ring, 0.25)), 0.3, 0.2)


def main_ritos() -> None:
    global rng
    rng = np.random.default_rng(1718)
    os.makedirs(OUT, exist_ok=True)
    save("rito_cura", rito_cura(), -4, soften=5000)
    save("rito_lamina", rito_lamina(), -4, soften=6000)
    save("loja_compra", loja_compra(), -4, soften=5000)
    save("agulha_arremesso", agulha_arremesso(), -5, soften=7000)
    save("sebo_lamina", sebo_lamina(), -5, soften=6000)


def marta_afina() -> np.ndarray:
    """Afinar (provisório até o MS1): o toque no diapasão e duas notas quase iguais que se encontram numa só."""
    d = 1.9
    t = np.arange(int(d * SR)) / SR
    ring = np.exp(-t * 2.4)
    drift = 1.0 + 0.012 * np.exp(-t * 3.2)  # a 2ª nota começa fora do tom e chega
    note = np.sin(2 * np.pi * 440 * t) + 0.7 * np.sin(2 * np.pi * np.cumsum(440 * drift) / SR)
    over = 0.18 * np.sin(2 * np.pi * 1216 * t) * np.exp(-t * 9)
    tick = lowpass(noise(0.03), 3000) * env(0.03, 0.001, 0.02, 4) * 0.4
    return tail(mix((note + over) * ring * 0.5, tick), 1.0, 0.25, 2200)


def main_afinidade() -> None:
    global rng
    rng = np.random.default_rng(1717)
    os.makedirs(OUT, exist_ok=True)
    save("afinidade_imune", afinidade_imune(), -4, soften=6000)
    save("afinidade_fraco", afinidade_fraco(), -2, soften=4000)
    save("afinidade_resistido", afinidade_resistido(), -4, soften=1800)


if __name__ == "__main__":
    if sys.argv[1:] == ["sinos"]:
        main_sinos()
    elif sys.argv[1:] == ["ritos"]:
        main_ritos()
    elif sys.argv[1:] == ["marta"]:
        save("marta_afina", marta_afina())
    elif sys.argv[1:] == ["afinidade"]:
        main_afinidade()
    else:
        main()
