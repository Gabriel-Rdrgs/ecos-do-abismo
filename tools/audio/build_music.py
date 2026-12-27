"""Prepara as músicas geradas pelo dev (assets/source/audio_ia/musica/) para o jogo.

Para cada faixa: lê o mp3 original, corta e, se for música de área/chefe, faz o laço:
- a introdução (0 → loop_start) toca uma vez só;
- o fim do arquivo (end − xfade → end) recebe por cima o trecho (loop_start → loop_start + xfade) com fusão
  de potência igual; no Godot, `loop_offset` = loop_start + xfade. Ao chegar no fim, a música volta para
  o loop_offset e continua sem emenda (o fim já "contém" o começo do laço).
Pontos escolhidos por semelhança do espectro entre o fim e o começo do laço (ver CHANGELOG 21/12).
Saída: assets/audio/music/<nome>.ogg (Vorbis q6). Imprime o loop_offset para pôr no AudioManager.MUSIC.

Uso: python3 tools/audio/build_music.py [nome ...]   (sem nomes: refaz todas)
"""
from __future__ import annotations

import os
import subprocess
import sys

import numpy as np
from scipy.signal import butter, sosfilt

SR = 44100
ROOT = os.path.join(os.path.dirname(__file__), "..", "..")
SRC = os.path.join(ROOT, "assets", "source", "audio_ia", "musica")
OUT = os.path.join(ROOT, "assets", "audio", "music")

# Cada faixa: src (mp3 original), start/end (corte, s no original; None = do começo / até o fim),
# loop (s no original para onde o laço volta; None = sem laço), xfade (s de fusão), env (sem laço: pontos (s, dB)
# de volume, para uma música de cena que acompanha os quadros), pad (sem laço: s de silêncio antes, para um momento da
# música cair num quadro certo), cut (sem laço: tira o trecho do meio, com fusão de xfade) e mode:
#  "head": o fim recebe por cima o começo do laço (loop → loop+xfade); loop_offset = loop + xfade (texturas, M1);
#  "pre":  o fim recebe por cima o que vem ANTES do laço (loop−xfade → loop); loop_offset = loop. Para cortes em
#          cima do compasso (chefes): o laço recomeça exatamente no tempo forte, sem borrar o ataque.
TRACKS: dict[str, dict] = {
    "longing_in_the_nave": {"src": "M0_tema_eco_longing_in_the_nave.mp3"},
    "cavernas_poco_de_vidro": {"src": "M1_cavernas_a_well_of_silent_glass.mp3", "loop": 27.0, "end": 110.5,
                               "xfade": 5.0, "mode": "head"},
    # M2 Lapidário, 144 BPM (compasso 1,6664 s). Fase 1: introdução + a tensão (13,41 → 36,745: 14 compassos).
    # Fase 2: da explosão (36,745) até o fim do clímax (116,73: 48 compassos depois), volta para a explosão.
    "lapidario_fase1": {"src": "M2_lapidario_clash_of_clockwork_steel.mp3", "end": 36.745, "loop": 13.41,
                        "xfade": 0.25, "mode": "pre"},
    "lapidario_fase2": {"src": "M2_lapidario_clash_of_clockwork_steel.mp3", "start": 36.725, "end": 116.73,
                        "loop": 36.745, "xfade": 0.25, "mode": "pre"},
    # M3 Cristal Vivo, 120 BPM (compasso 2,0 s, tempo forte em 0,07 + 2k). Fase 1: a parte sombria e a respiração
    # (laço 2,07 → 62,07: 30 compassos). Fase 2: da explosão (62,07) ao fim da parte intensa (128,07: 33 compassos).
    "cristal_vivo_fase1": {"src": "M3_cristal_vivo_liturgy_of_the_pierced_light.mp3", "end": 62.07, "loop": 2.07,
                           "xfade": 0.25, "mode": "pre"},
    "cristal_vivo_fase2": {"src": "M3_cristal_vivo_liturgy_of_the_pierced_light.mp3", "start": 62.05,
                           "end": 128.07, "loop": 62.07, "xfade": 0.25, "mode": "pre"},
    # M4 Carrasco: a bateria repete um padrão de ~4,57 s (o tempo não é tão regular). Pontos achados pelo ritmo
    # (onsets) parecido antes do corte. Fase 1: marcha lenta + marcha (laço 27,38 → 54,82: 6 ciclos).
    # Fase 2: da entrada brutal (54,82) a 93,67 (passa pela pausa de 82 s), volta para a entrada.
    "carrasco_fase1": {"src": "M4_carrasco_the_chainbound_king.mp3", "end": 54.82, "loop": 27.38,
                       "xfade": 0.25, "mode": "pre"},
    "carrasco_fase2": {"src": "M4_carrasco_the_chainbound_king.mp3", "start": 54.80, "end": 93.67,
                       "loop": 54.82, "xfade": 0.25, "mode": "pre"},
    # M5 Pântano, 66 BPM: sem introdução; o trecho em 87,57 s tem o mesmo ritmo e timbre do começo (0,3 s) e fica
    # 96 batidas depois dele. O final que some (101 s em diante) fica só nos Extras.
    "pantano_galho_que_goteja": {"src": "M5_pantano_beneath_the_dripping_bough.mp3", "end": 87.57, "loop": 0.3,
                                 "xfade": 3.0, "mode": "head"},
    # M7 Rei dos Esporos, 132 BPM (compasso 1,818 s). Fase 1: introdução até 13,64 s, depois o trecho sentado
    # em laço até 40,46 s (o fim casa com 13,64 s). Fase 2: da parte cheia (44,55 s) até 109,55 s, antes do fim
    # que some. O corte cai no tempo, modo "pre".
    "rei_esporos_fase1": {"src": "M7_rei_esporos.mp3", "end": 40.455, "loop": 13.636,
                          "xfade": 0.25, "mode": "pre"},
    "rei_esporos_fase2": {"src": "M7_rei_esporos.mp3", "start": 44.520, "end": 109.545, "loop": 44.545,
                          "xfade": 0.25, "mode": "pre"},
    # M6 Vale, 72 BPM: a introdução (0 → 41 s) cresce uma vez; o laço 41,1 → 121,1 tem 96 batidas e as duas
    # pontas com o mesmo ritmo e timbre. O final que some (132 s em diante) fica só nos Extras.
    "vale_coroas_murchas": {"src": "M6_vale_beneath_withered_crowns.mp3", "end": 121.1, "loop": 41.1,
                            "xfade": 3.0, "mode": "head"},
    # M8 Eco do Colosso Veloz, 128 BPM (compasso 1,875 s). Fase 1: introdução + parte monumental em laço
    # (18,75 → 71,25: 28 compassos, logo antes da queda de transição em 71,75 s). Fase 2: da entrada intensa
    # (78,75 s) até 153,75 s (40 compassos), volta para a entrada.
    "veloz_fase1": {"src": "M8_veloz.mp3", "end": 71.25, "loop": 18.75, "xfade": 0.25, "mode": "pre"},
    "veloz_fase2": {"src": "M8_veloz.mp3", "start": 78.73, "end": 153.75, "loop": 78.75, "xfade": 0.25, "mode": "pre"},
    # M9 Tela inicial, 60 BPM (batida de 1 s, frases de 16 s): a introdução (0 → 38 s) toca uma vez; o trecho em
    # 102 s é o mais parecido com o de 38 s (64 batidas depois), e o final que some (111 s em diante) fica nos Extras.
    "titulo_sino_de_ferro": {"src": "M9_titulo_Iron_Toll_in_the_Twilight.mp3", "end": 102.0, "loop": 38.0,
                             "xfade": 3.0, "mode": "head"},
    # M11 Visão das Cavernas (3ª tentativa, sem laço), 60 s, quase a duração da visão: toca inteira, sem emendas, bem ao fundo e
    # abafada. Some no instante em que o fio é cortado (7,2 s) e só volta com o cristal na prateleira; cresce com ele, recua na
    # garra e se desfaz sozinha na frase do fim. Mudou o tempo dos planos em direct_visao_cavernas.gd, acerte os pontos aqui.
    "visao_cavernas": {"src": "M11_visao_cavernas_v3_When_Stone_Meets_Glass.mp3", "lowpass": 2400.0,
                       "env": [(0.0, -8.0), (3.0, 0.0), (7.15, 0.0), (7.3, -60.0), (16.5, -60.0), (17.5, -20.0), (21.0, 0.0), (34.5, 0.0),
                               (39.0, 5.0), (39.5, -8.0), (44.0, -6.0), (47.0, 1.0)]},
    # M12 Ruínas, ~65 BPM, textura sem picos: o trecho em 129,6 s é o mais parecido com o de 56,85 s (72,75 s depois).
    # A introdução (0 → 56,85 s) toca uma vez; o final que some (146 s em diante) fica nos Extras.
    "ruinas_onde_gigantes_dormiam": {"src": "M12_ruinas_Where_Giants_Slept.mp3", "end": 129.6, "loop": 56.85,
                                     "xfade": 3.0, "mode": "head"},
    # M13 Santuário, 60 BPM, harpa e cordas sem picos: o trecho em 100 s é o mais parecido com o de 36 s (64 batidas
    # depois). A introdução (0 → 36 s) toca uma vez; a parte cheia (112–142 s) e o final que some ficam nos Extras.
    "santuario_lareira_de_pedra": {"src": "M13_santuario_Beneath_the_Stone_Hearth.mp3", "end": 100.0, "loop": 36.0,
                                   "xfade": 3.0, "mode": "head"},
    # M14 Guardião, 105 BPM (compasso 2,2857 s, tempo forte em 0,621 + 2,2857k). Fase 1: a introdução grave (0 → 48,62)
    # uma vez, depois a parte que cresce em laço (48,62 → 85,19: 16 compassos). Fase 2: da entrada da parte cheia
    # (96,62, depois da pausa) a 124,05 (12 compassos: a frase recomeça igual), volta para a entrada.
    "guardiao_fase1": {"src": "M14_guardiao_Oath_of_the_Stone_Guard.mp3", "end": 85.193, "loop": 48.621,
                       "xfade": 0.25, "mode": "pre"},
    "guardiao_fase2": {"src": "M14_guardiao_Oath_of_the_Stone_Guard.mp3", "start": 96.601, "end": 124.050,
                       "loop": 96.621, "xfade": 0.25, "mode": "pre"},
    # M15 Abertura (sem laço), 121 s: suave, cresce duas vezes (65–72 s e 80–89 s) e some até ~116 s. A cena tem 123,4 s
    # e a Chama se parte (o clarão) em 73,15 s: 1,9 s de silêncio antes fazem a volta forte da música (71,25 s, depois
    # de um respiro) cair no clarão; o fim fica quase em silêncio antes do "Desperte." (119,8 s).
    "abertura_reino_de_pedra": {"src": "M15_abertura_Kingdom_of_Stilled_Stone.mp3", "pad": 1.9},
    # M10 Visão das Ruínas (sem laço): terna até 31,5 s, explode em 32,0 s e fica forte até ~61 s. A cena tem ~47 s
    # e o grito ("...e gritou com todas as bocas") começa em 23,9 s: o corte começa em 7,5 s (pausa entre frases),
    # então a explosão cai em 24,5 s; depois baixa 8 dB até 40 s (os quadros de luto) e some até 48,5 s.
    "visao_ruinas": {"src": "M10_visao_ruinas_Letters_to_a_Buried_King.mp3", "start": 7.5, "end": 56.0,
                     "env": [(0.0, 0.0), (30.0, 0.0), (40.0, -8.0), (48.5, -60.0)]},
}

# Versão inteira (como o dev ouviu ao gerar) para a tela Extras → Trilha sonora: assets/audio/music/extras/.
EXTRAS: dict[str, str] = {
    "cavernas_poco_de_vidro": "M1_cavernas_a_well_of_silent_glass.mp3",
    "lapidario": "M2_lapidario_clash_of_clockwork_steel.mp3",
    "cristal_vivo": "M3_cristal_vivo_liturgy_of_the_pierced_light.mp3",
    "carrasco": "M4_carrasco_the_chainbound_king.mp3",
    "pantano": "M5_pantano_beneath_the_dripping_bough.mp3",
    "rei_esporos": "M7_rei_esporos.mp3",
    "vale": "M6_vale_beneath_withered_crowns.mp3",
    "veloz": "M8_veloz.mp3",
    "titulo": "M9_titulo_Iron_Toll_in_the_Twilight.mp3",
    "visao_ruinas": "M10_visao_ruinas_Letters_to_a_Buried_King.mp3",
    "ruinas": "M12_ruinas_Where_Giants_Slept.mp3",
    "visao_cavernas": "M11_visao_cavernas_Beneath_the_Still_Stone.mp3",  # a 2ª tentativa: só nos Extras
    "when_stone_meets_glass": "M11_visao_cavernas_v3_When_Stone_Meets_Glass.mp3",
    "santuario": "M13_santuario_Beneath_the_Stone_Hearth.mp3",
    "guardiao": "M14_guardiao_Oath_of_the_Stone_Guard.mp3",
    "abertura": "M15_abertura_Kingdom_of_Stilled_Stone.mp3",
}


def load(path: str) -> np.ndarray:
    out = subprocess.run(["ffmpeg", "-v", "quiet", "-i", path, "-ac", "2", "-ar", str(SR), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(out, np.float32).reshape(-1, 2).astype(np.float64)


def save_ogg(x: np.ndarray, path: str) -> None:
    raw = np.clip(x, -1.0, 1.0).astype(np.float32).tobytes()
    subprocess.run(["ffmpeg", "-v", "quiet", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "6", path], input=raw, check=True)


def make_loop(x: np.ndarray, start: float, loop: float, end: float, xfade: float, mode: str) -> tuple[np.ndarray, float]:
    """Corta x[start:end] com o laço pronto; devolve (áudio, loop_offset no arquivo novo)."""
    a, s, e, c = int(start * SR), int(loop * SR), int(end * SR), int(xfade * SR)
    y = x[a:e].copy()
    t = np.linspace(0.0, np.pi / 2.0, c)[:, None]
    head = x[s:s + c] if mode == "head" else x[s - c:s]
    y[len(y) - c:] = y[len(y) - c:] * np.cos(t) + head * np.sin(t)
    offset = (loop + xfade if mode == "head" else loop) - start
    return y, offset


def cut_middle(x: np.ndarray, start: float, end: float, cut: tuple[float, float], xfade: float) -> np.ndarray:
    """x[start:end] sem o trecho cut[0] → cut[1], com fusão de `xfade` s (as duas pontas têm que soar parecidas)."""
    a, b, c = int(cut[0] * SR), int(cut[1] * SR), int(xfade * SR)
    t = np.linspace(0.0, 1.0, c)[:, None]
    seam = x[a:a + c] * (1.0 - t) + x[b:b + c] * t
    return np.concatenate([x[int(start * SR):a], seam, x[b + c:int(end * SR)]])


def apply_env(y: np.ndarray, env: list[tuple[float, float]]) -> np.ndarray:
    """Volume ao longo do tempo: pontos (s no arquivo novo, dB), ligados em linha reta; o último em -60 dB = some."""
    t = np.arange(len(y)) / SR
    db = np.interp(t, [p[0] for p in env], [p[1] for p in env])
    return y * (10 ** (db / 20.0))[:, None]


def main() -> None:
    only = set(sys.argv[1:])
    for name, tr in TRACKS.items():
        if only and name not in only:
            continue
        x = load(os.path.join(SRC, tr["src"]))
        start = float(tr.get("start") or 0.0)
        end = float(tr.get("end") or len(x) / SR)
        if tr.get("loop") is not None:
            y, offset = make_loop(x, start, float(tr["loop"]), end, float(tr["xfade"]), str(tr["mode"]))
            print(f"{name}: {len(y) / SR:.2f} s, loop_offset = {offset:.3f}")
        else:
            y = x[int(start * SR):int(end * SR)].copy()
            if tr.get("cut"):
                y = cut_middle(x, start, end, tr["cut"], float(tr["xfade"]))
            if tr.get("env"):
                y = apply_env(y, tr["env"])
            if tr.get("lowpass"):
                y = sosfilt(butter(2, float(tr["lowpass"]), fs=SR, output="sos"), y, axis=0)
            if tr.get("pad"):
                y = np.concatenate([np.zeros((int(float(tr["pad"]) * SR), 2)), y])
            print(f"{name}: {len(y) / SR:.2f} s, sem laço")
        save_ogg(y, os.path.join(OUT, name + ".ogg"))
    os.makedirs(os.path.join(OUT, "extras"), exist_ok=True)
    for name, src in EXTRAS.items():
        if only and name not in only:
            continue
        save_ogg(load(os.path.join(SRC, src)), os.path.join(OUT, "extras", name + ".ogg"))
        print(f"extras/{name}.ogg: inteira")


if __name__ == "__main__":
    main()
