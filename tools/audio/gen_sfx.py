"""Gera os efeitos sonoros placeholder de Ecos do Abismo (síntese procedural, sem banco de sons).

Uso (na raiz do repositório):
    python3 tools/audio/gen_sfx.py

Saída: assets/audio/sfx/*.wav (44,1 kHz, mono, 16 bits). Depois, abra o Godot (ou rode
`--headless --import`) para importar. Mesma semente = mesmos arquivos.

Cada som é uma receita curta feita de peças simples:
  - ruído (branco/marrom) filtrado: vento, poeira, cortes, pedra;
  - senos com queda de tom: baques e impactos;
  - parciais inarmônicas (sino/metal): correntes, ressonância do pogo, Âncora;
  - acordes lentos: cura, memória, habilidade.
A reverberação do ambiente fica no bus "SFX" do Godot (default_bus_layout.tres); aqui só
os sons "mágicos" levam uma cauda própria.
"""
from __future__ import annotations

import os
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


def save(name: str, x: np.ndarray, peak_db: float = -1.0, soften: float = 0.0) -> None:
    """soften > 0: corta o chiado acima dessa frequência (sons de ruído ficam menos ásperos)."""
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


# ---------------------------------------------------------------- receitas
def swing(i: int) -> np.ndarray:
    """Corte da lâmina: sopro rápido de ar + um fio metálico teal."""
    d = 0.26
    f0, f1 = [(700, 3200), (600, 2800), (800, 3600)][i]
    air = sweep_bandpass(noise(d), f0, f1, q=1.6) * env(d, 0.035, 0.12, 3.5)
    ring = bell(d, [1850, 1720, 1990][i], ratios=(1.0, 2.31), decays=(0.5, 0.3), amps=(1, 0.4))
    ring *= env(d, 0.03, 0.08, 4.0) * 0.06
    return air + ring


def hit_flesh(i: int) -> np.ndarray:
    """Golpe que acerta criatura: estalo + baque + "rasgo" curto."""
    d = 0.32
    click = highpass(noise(0.012), 2500) * env(0.012, 0.0005, 0.01, 4) * 0.7
    body = thump(d, [150, 135, 165][i], 45, 0.12) * 1.1
    tear = bandpass(noise(0.12), 500, 3000) * env(0.12, 0.002, 0.07, 4) * 0.55
    crunch = crackle(0.08, 300, 1500, 5000) * 0.5
    return mix(click, body, tear, crunch)


def hit_stone() -> np.ndarray:
    """Lâmina em pedra (parede rachada, espinhos): tinido curto e lascas."""
    d = 0.4
    click = highpass(noise(0.01), 3000) * env(0.01, 0.0005, 0.008, 4)
    ring = bell(d, 1450, ratios=(1.0, 1.47, 2.09, 3.17), decays=(0.4, 0.3, 0.2, 0.12), amps=(1, 0.7, 0.5, 0.3))
    ring *= 0.35
    chips = crackle(0.18, 180, 2500, 8000) * 0.6
    knock = thump(0.15, 260, 120, 0.05) * 0.6
    return mix(click, ring, chips, knock)


def enemy_death() -> np.ndarray:
    """O Oco se desfaz: baque, poeira de cinza caindo e um eco teal subindo."""
    d = 1.2
    boom = thump(0.6, 120, 38, 0.3)
    dust = lowpass(noise(d), 1800) * env(d, 0.02, 0.7, 3.0) * 0.45
    grains = crackle(0.9, 60, 800, 4000) * env(0.9, 0.05, 0.6, 2.5) * 0.4
    spirit = sine_sweep(0.9, 520, 1040, 0.6) * swell(0.9, 0.08, 0.7) * 0.12
    spirit += sine_sweep(0.9, 780, 1560, 0.6) * swell(0.9, 0.08, 0.7) * 0.06
    return tail(mix(boom, dust, grains, at(spirit, 0.08)), 0.9, 0.3)


def player_hurt() -> np.ndarray:
    """O Vagante apanha: pancada seca + rachadura de eco (tom dissonante que cai)."""
    d = 0.6
    hit = thump(0.4, 110, 40, 0.16) * 1.2
    crack = highpass(noise(0.05), 1200) * env(0.05, 0.001, 0.04, 4) * 0.7
    t = t_axis(d)
    tone = (np.sin(2 * np.pi * np.cumsum(np.linspace(620, 360, len(t))) / SR)
            + np.sin(2 * np.pi * np.cumsum(np.linspace(655, 370, len(t))) / SR)) * env(d, 0.005, 0.25, 4) * 0.16
    return mix(hit, crack, tone)


def player_death() -> np.ndarray:
    """Morte: o eco se parte e afunda (grave longo + estilhaços de luz)."""
    d = 2.6
    boom = thump(1.4, 90, 28, 0.8) * 1.0
    fall = sine_sweep(2.2, 440, 110, 0.7) * swell(2.2, 0.05, 1.8) * 0.18
    fall += sine_sweep(2.2, 466, 116, 0.7) * swell(2.2, 0.05, 1.8) * 0.12
    shards = mix(*[at(bell(0.8, f, decays=(0.5, 0.3, 0.2, 0.1)) * 0.08, dl)
                   for f, dl in ((1760, 0.02), (2093, 0.09), (1568, 0.17), (2637, 0.26))])
    wind = lowpass(brown(d), 600) * swell(d, 0.3, 1.8) * 0.3
    return tail(mix(boom, fall, shards, wind), 1.5, 0.4)


def step(i: int) -> np.ndarray:
    """Passo na pedra: raspão curto e abafado (4 variações)."""
    d = 0.11
    scuff = bandpass(noise(d), [700, 850, 600, 950][i], [2600, 3000, 2300, 3400][i]) * env(d, 0.004, 0.05, 4) * 0.5
    tap = thump(d, [210, 190, 230, 200][i], 90, 0.025) * 0.8
    grit = crackle(d, 120, 2000, 6000) * 0.25
    return mix(scuff, tap, grit)


def jump() -> np.ndarray:
    """Pulo: capa e ar subindo."""
    d = 0.2
    air = sweep_bandpass(noise(d), 400, 1400, q=1.3) * env(d, 0.02, 0.1, 3.5) * 0.7
    push = thump(0.08, 160, 90, 0.03) * 0.5
    return mix(air, push)


def land(heavy: bool) -> np.ndarray:
    d = 0.55 if heavy else 0.25
    body = thump(d, 140 if heavy else 180, 40 if heavy else 70, 0.18 if heavy else 0.05) * (1.3 if heavy else 0.8)
    dust = lowpass(noise(d), 2200 if heavy else 2800) * env(d, 0.003, 0.25 if heavy else 0.08, 4) * (0.6 if heavy else 0.4)
    grit = crackle(d * 0.8, 160 if heavy else 90, 1500, 6000) * env(d * 0.8, 0.01, d * 0.5, 3) * 0.4
    return mix(body, dust, grit)


def dash() -> np.ndarray:
    """Dash: rajada de ar + fio de luz que sobe (o eco rasgando o espaço)."""
    d = 0.42
    air = sweep_bandpass(noise(d), 300, 2400, q=1.2) * env(d, 0.01, 0.18, 3.0) * 0.9
    shine = sine_sweep(0.3, 900, 2200, 0.5) * env(0.3, 0.005, 0.12, 4) * 0.08
    snap = highpass(noise(0.02), 2000) * env(0.02, 0.0005, 0.015, 4) * 0.4
    return mix(snap, air, shine)


def cast() -> np.ndarray:
    """Magia (Eco): sino FM subindo + redemoinho de ar."""
    d = 0.6
    t = t_axis(d)
    fc = 660 * (1 + 0.6 * (t / d))
    mod = np.sin(2 * np.pi * fc * 1.5 * t) * 3.0 * np.exp(-t * 6)
    fm = np.sin(2 * np.pi * np.cumsum(fc) / SR + mod) * env(d, 0.01, 0.3, 4) * 0.35
    swirl = sweep_bandpass(noise(d), 600, 3000, q=3) * swell(d, 0.08, 0.4) * 0.4
    return tail(mix(fm, swirl), 0.5, 0.3)


def spell_impact() -> np.ndarray:
    d = 0.45
    burst = bandpass(noise(d), 800, 5000) * env(d, 0.002, 0.12, 4) * 0.6
    ring = bell(d, 1320, ratios=(1.0, 2.0, 3.01), decays=(0.4, 0.25, 0.15), amps=(1, 0.5, 0.3)) * 0.25
    low = thump(0.2, 200, 80, 0.06) * 0.6
    return tail(mix(burst, ring, low), 0.4, 0.25)


def pogo(precise: bool) -> np.ndarray:
    """Ressonância do golpe para baixo: o sino teal que dá nome ao jogo."""
    d = 0.9 if precise else 0.5
    f = 988 if precise else 880
    ring = bell(d, f, ratios=(1.0, 2.0, 2.76, 4.07), decays=(1.0, 0.6, 0.4, 0.2), amps=(1, 0.45, 0.35, 0.15))
    ring *= env(d, 0.002, d * 0.6, 3.0) * (0.55 if precise else 0.35)
    knock = thump(0.12, 300, 120, 0.04) * 0.6
    up = sine_sweep(0.2, 600, 1300, 0.5) * env(0.2, 0.005, 0.08, 4) * (0.1 if precise else 0.04)
    return tail(mix(knock, ring, up), 0.6 if precise else 0.3, 0.25)


def heal() -> np.ndarray:
    """Lasca de Âmbar: estala, e um acorde quente sobe pelo peito."""
    d = 1.3
    snap = crackle(0.15, 220, 1500, 6000) * 0.7
    warm = chord(d, [220.0, 277.18, 329.63, 440.0], 0.25, 0.8) * 0.55
    glow = sine_sweep(0.9, 660, 880, 0.5) * swell(0.9, 0.2, 0.6) * 0.08
    return tail(mix(snap, at(warm, 0.05), at(glow, 0.15)), 0.8, 0.3)


def anchor_light() -> np.ndarray:
    """Acender uma Âncora: sopro de chama + sino grave + acorde de repouso."""
    d = 2.6
    whoosh = sweep_bandpass(noise(0.9), 200, 1800, q=1.2) * swell(0.9, 0.35, 0.5) * 0.6
    gong = bell(d, 196, ratios=(1.0, 2.0, 2.98, 4.2, 5.9), decays=(1.0, 0.7, 0.5, 0.35, 0.2),
                amps=(1.0, 0.6, 0.35, 0.2, 0.1)) * 0.45
    fire = crackle(d, 25, 1500, 6000) * swell(d, 0.5, 1.5) * 0.3
    calm = chord(d, [196.0, 293.66, 392.0, 493.88], 0.6, 1.4) * 0.35
    return tail(mix(whoosh, at(gong, 0.55), at(fire, 0.5), at(calm, 0.7)), 1.6, 0.4)


def anchor_rest() -> np.ndarray:
    """Descansar: um suspiro baixo e o fogo estalando (mais curto que acender)."""
    d = 1.8
    calm = chord(d, [146.83, 220.0, 293.66], 0.5, 1.1) * 0.4
    fire = crackle(d, 18, 1500, 6000) * swell(d, 0.3, 1.2) * 0.25
    breath = lowpass(noise(d), 900) * swell(d, 0.4, 1.2) * 0.15
    return tail(mix(calm, fire, breath), 1.2, 0.35)


def pickup() -> np.ndarray:
    """Item comum (âmbar): três notas de cristal subindo."""
    notes = [(1046.5, 0.0), (1318.5, 0.07), (1568.0, 0.14)]
    parts = [at(bell(0.6, f, ratios=(1.0, 2.0, 3.0), decays=(0.8, 0.4, 0.2), amps=(1, 0.3, 0.1)) * 0.3, dl)
             for f, dl in notes]
    shimmer = highpass(noise(0.4), 5000) * swell(0.4, 0.05, 0.3) * 0.05
    return tail(mix(*parts, shimmer), 0.6, 0.3)


def item_get() -> np.ndarray:
    """Fragmento de Memória: brilho que sobe e um acorde etéreo (acompanha a cerimônia)."""
    d = 2.2
    rise = sweep_bandpass(noise(1.0), 800, 6000, q=4) * swell(1.0, 0.8, 0.15) * 0.25
    notes = [(783.99, 0.9), (987.77, 0.98), (1174.66, 1.06), (1567.98, 1.14)]
    arp = mix(*[at(bell(1.2, f, ratios=(1.0, 2.0, 4.0), decays=(0.9, 0.5, 0.2), amps=(1, 0.3, 0.1)) * 0.22, dl)
                for f, dl in notes])
    pad_ = at(chord(1.4, [392.0, 493.88, 587.33], 0.1, 1.0) * 0.3, 0.9)
    return tail(mix(rise, arp, pad_), 1.4, 0.4)


def ability_get() -> np.ndarray:
    """Nova habilidade: estrondo grave, acorde largo e sinos (a tela grande do Dash)."""
    d = 4.5
    boom = thump(2.0, 70, 30, 1.2) * 1.0
    impact = lowpass(noise(1.2), 1200) * env(1.2, 0.005, 0.6, 3) * 0.5
    big = chord(d, [98.0, 146.83, 196.0, 246.94, 293.66, 392.0], 0.3, 2.6, shimmer=1.0) * 0.6
    bells = mix(*[at(bell(2.2, f, decays=(1.0, 0.6, 0.35, 0.2)) * 0.13, dl)
                  for f, dl in ((784.0, 0.35), (987.77, 0.55), (1174.66, 0.75), (1567.98, 1.0))])
    air = highpass(noise(d), 4000) * swell(d, 1.0, 2.5) * 0.04
    return tail(mix(boom, impact, big, bells, air), 2.5, 0.45)


def amber_burn() -> np.ndarray:
    """Queimar o âmbar na Âncora: sopro, labareda estalando e um acorde quente que fica."""
    d = 2.4
    whoosh = sweep_bandpass(noise(0.7), 250, 2500, q=1.0) * swell(0.7, 0.45, 0.25) * 0.7
    flare = lowpass(noise(1.4), 2500) * env(1.4, 0.01, 0.8, 3) * 0.5
    fire = crackle(d, 70, 1200, 7000) * env(d, 0.05, 1.6, 2.2) * 0.6
    warm = chord(2.0, [220.0, 277.18, 329.63, 554.37], 0.15, 1.3) * 0.4
    thud = thump(0.6, 110, 45, 0.3) * 0.8
    return tail(mix(whoosh, at(thud, 0.55), at(flare, 0.55), at(fire, 0.55), at(warm, 0.6)), 1.2, 0.3)


def wall_break() -> np.ndarray:
    """Parede rachada cai: estalo, desabamento e pedrinhas rolando."""
    d = 1.6
    crack = highpass(noise(0.06), 800) * env(0.06, 0.001, 0.05, 3) * 0.9
    boom = thump(0.8, 95, 35, 0.4) * 1.0
    rubble = lowpass(noise(d), 2500) * env(d, 0.02, 0.8, 2.5) * 0.5
    pebbles = crackle(d, 50, 1500, 6000) * env(d, 0.1, 1.2, 2) * 0.6
    return mix(crack, boom, rubble, pebbles)


def chain_clink(i: int) -> np.ndarray:
    """Laje pousada: as correntes tilintam (2 variações)."""
    d = 0.7
    base = [1240, 1380][i]
    links = mix(*[at(bell(0.4, base * r, ratios=(1.0, 2.43, 4.1), decays=(0.5, 0.3, 0.15),
                          amps=(1, 0.5, 0.25)) * a, dl)
                  for r, a, dl in ((1.0, 0.4, 0.0), (1.12, 0.3, 0.05), (0.94, 0.25, 0.12), (1.07, 0.15, 0.2))])
    knock = thump(0.12, 220, 100, 0.04) * 0.5
    return mix(knock, links)


def slab_creak() -> np.ndarray:
    """Laje de uma corrente vira: rangido lento de ferro e pedra, depois o tranco."""
    d = 1.0
    t = t_axis(d)
    f = 95 + 25 * np.sin(2 * np.pi * 1.3 * t) + 8 * rng.normal(0, 1, len(t)).cumsum() / np.sqrt(len(t))
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    creak = bandpass(saw, 600, 2200) * swell(d, 0.15, 0.4) * 0.35
    grind = lowpass(brown(d), 500) * swell(d, 0.2, 0.4) * 0.4
    rattle = mix(*[at(bell(0.3, 1300 * rng.uniform(0.9, 1.15), ratios=(1, 2.4), decays=(0.4, 0.2), amps=(1, 0.4)) * 0.12, dl)
                   for dl in np.sort(rng.uniform(0.1, 0.85, 7))])
    return mix(creak, grind, rattle)


def door_open() -> np.ndarray:
    """Porta de pedra: arrasta pesada e trava com um baque."""
    d = 1.5
    t = t_axis(d)
    grind = lowpass(brown(d), 700) * (0.6 + 0.4 * np.sin(2 * np.pi * 7 * t) ** 2) * swell(d, 0.15, 0.35) * 0.8
    scrape = bandpass(noise(d), 1200, 3500) * swell(d, 0.2, 0.4) * (0.5 + 0.5 * np.sin(2 * np.pi * 11 * t)) * 0.15
    thud = at(thump(0.5, 100, 40, 0.2) * 1.0, 1.15)
    return mix(grind, scrape, thud)


def moth_windup() -> np.ndarray:
    """Mariposa avisa: asas tremulando + guincho que sobe."""
    d = 0.5
    t = t_axis(d)
    flutter = bandpass(noise(d), 300, 1500) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 32 * t))) * swell(d, 0.1, 0.1) * 0.6
    f = 1700 + 1400 * (t / d) ** 1.5
    screech = np.sin(2 * np.pi * np.cumsum(f) / SR + 2.5 * np.sin(2 * np.pi * 260 * t)) * swell(d, 0.25, 0.08) * 0.22
    return mix(flutter, screech)


def moth_dive() -> np.ndarray:
    d = 0.4
    air = sweep_bandpass(noise(d), 2600, 600, q=1.5) * env(d, 0.01, 0.25, 3) * 0.8
    shriek = sine_sweep(d, 3000, 1500, 0.7) * env(d, 0.005, 0.2, 4) * 0.12
    return mix(air, shriek)


def oco_windup() -> np.ndarray:
    """Oco Cinzento ergue a arma: gemido rouco e grave."""
    d = 0.55
    t = t_axis(d)
    f = 72 + 10 * np.sin(2 * np.pi * 5 * t) + 18 * (t / d)
    saw = signal.sawtooth(2 * np.pi * np.cumsum(f) / SR)
    growl = lowpass(saw, 700) * swell(d, 0.12, 0.2) * 0.5
    breath = bandpass(noise(d), 300, 1400) * swell(d, 0.1, 0.2) * 0.3
    return mix(growl, breath)


def oco_attack() -> np.ndarray:
    d = 0.35
    air = sweep_bandpass(noise(d), 300, 1200, q=1.4) * env(d, 0.03, 0.15, 3) * 0.9
    grunt = lowpass(signal.sawtooth(2 * np.pi * np.cumsum(np.linspace(90, 60, int(d * SR))) / SR), 500) * env(d, 0.01, 0.12, 4) * 0.4
    return mix(air, grunt)


def eco_recover() -> np.ndarray:
    """Recuperar o eco perdido: um sopro ao contrário e o sino teal."""
    d = 1.6
    rev = (lowpass(noise(0.6), 3000) * np.linspace(0, 1, int(0.6 * SR)) ** 3) * 0.4
    ring = at(bell(1.4, 659.25, ratios=(1.0, 2.0, 3.0, 4.2)) * 0.4, 0.58)
    harm = at(chord(1.0, [329.63, 493.88, 659.25], 0.05, 0.8) * 0.3, 0.58)
    return tail(mix(rev, ring, harm), 1.0, 0.35)


def hazard_return() -> np.ndarray:
    """Espinhos/abismo: o Vagante se desfaz em eco (some e volta ao chão seguro)."""
    d = 0.9
    dissolve = sweep_bandpass(noise(d), 3000, 500, q=3) * swell(d, 0.02, 0.6) * 0.4
    tone = sine_sweep(d, 880, 440, 0.8) * swell(d, 0.03, 0.6) * 0.1
    return tail(mix(dissolve, tone), 0.6, 0.3)


def ui(kind: str) -> np.ndarray:
    if kind == "move":
        return bell(0.12, 1760, ratios=(1.0, 2.0), decays=(0.5, 0.3), amps=(1, 0.2)) * env(0.12, 0.001, 0.05, 4) * 0.3
    if kind == "confirm":
        a = bell(0.3, 1318.5, ratios=(1.0, 2.0), decays=(0.6, 0.3), amps=(1, 0.2))
        b = at(bell(0.35, 1975.5, ratios=(1.0, 2.0), decays=(0.6, 0.3), amps=(1, 0.2)), 0.06)
        return mix(a, b) * 0.3
    if kind == "back":
        return mix(bell(0.25, 1174.7, ratios=(1.0, 2.0), decays=(0.5, 0.3), amps=(1, 0.2)),
                   at(bell(0.25, 880.0, ratios=(1.0, 2.0), decays=(0.5, 0.3), amps=(1, 0.2)), 0.05)) * 0.3
    # abrir menu (pausa / Âncora)
    return tail(bell(0.6, 587.3, ratios=(1.0, 2.0, 3.0), decays=(0.7, 0.4, 0.2), amps=(1, 0.3, 0.1)) * 0.3, 0.4, 0.3)


def ambience_ruinas() -> np.ndarray:
    """Fundo das Ruínas (12 s, emenda sem costura): vento em rajadas + zumbido grave distante."""
    d = 12.0
    t = t_axis(d)
    # componentes periódicos em 12 s (frequências múltiplas de 1/12 Hz) para o laço fechar
    gust = 0.55 + 0.25 * np.sin(2 * np.pi * t / 12 * 2) + 0.2 * np.sin(2 * np.pi * t / 12 * 5 + 1.0)
    wind = sweep_like_wind(d, t)
    wind *= gust
    drone = (np.sin(2 * np.pi * 55 * t) * 0.5 + np.sin(2 * np.pi * 82.5 * t) * 0.25
             + np.sin(2 * np.pi * 110.25 * t) * 0.12) * (0.7 + 0.3 * np.sin(2 * np.pi * t / 12 * 3))
    drone = lowpass(drone, 300) * 0.25
    x = wind + drone
    # emenda: cruza o fim com o começo (1,5 s)
    fade = int(1.5 * SR)
    head = x[:fade].copy()
    x = x[fade:]
    ramp = np.linspace(0, 1, fade)
    x[-fade:] = x[-fade:] * (1 - ramp) + head * ramp
    return x


def sweep_like_wind(d: float, t: np.ndarray) -> np.ndarray:
    base = lowpass(brown(d), 900) * 0.8
    whistle = bandpass(noise(d), 500, 1100) * (0.5 + 0.5 * np.sin(2 * np.pi * t / 12 * 4)) * 0.12
    return base + whistle


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    for i in range(3):
        save(f"swing_{i + 1}", swing(i), -3, soften=7000)
        save(f"hit_{i + 1}", hit_flesh(i), -1, soften=6500)
    save("hit_stone", hit_stone(), -2, soften=8000)
    save("enemy_death", enemy_death())
    save("player_hurt", player_hurt(), -1, soften=5500)
    save("player_death", player_death())
    for i in range(4):
        save(f"step_{i + 1}", step(i), -6)
    save("jump", jump(), -6)
    save("land", land(False), -4)
    save("land_heavy", land(True))
    save("dash", dash(), -2, soften=5000)
    save("cast", cast(), -2)
    save("spell_impact", spell_impact(), -2)
    save("pogo", pogo(True))
    save("pogo_soft", pogo(False), -3)
    save("heal", heal(), -2)
    save("anchor_light", anchor_light())
    save("anchor_rest", anchor_rest(), -3)
    save("pickup", pickup(), -2)
    save("item_get", item_get(), -2)
    save("ability_get", ability_get())
    save("amber_burn", amber_burn())
    save("wall_break", wall_break(), -1, soften=6000)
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
        save(f"ui_{k}", ui(k), -6)
    save("amb_ruinas", ambience_ruinas(), -6)


if __name__ == "__main__":
    main()
