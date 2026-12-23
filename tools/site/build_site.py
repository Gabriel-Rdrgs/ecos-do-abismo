#!/usr/bin/env python3
"""Prepara os arquivos da página do jogo (site/) a partir das artes e músicas do projeto.

    python3 tools/site/build_site.py          # imagens
    python3 tools/site/build_site.py --som    # imagens e trechos de música (precisa do ffmpeg)

As texturas do fundo vão dentro de site/imagens.js (em texto): assim a página abre com dois cliques, sem servidor.
Os quadros das áreas (tools/site/quadros/) são fotos do jogo sem a HUD.
"""
import base64, io, json, os, subprocess, sys
from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
A = os.path.join(ROOT, "assets")
OUT = os.path.join(ROOT, "site")
Q = os.path.join(ROOT, "tools/site/quadros")

INTRO = A + "/cutscenes/intro/"
CENAS = {  # nome: (arte, mapa de profundidade ou None)
    "colosso": (INTRO + "intro_07_presente.png", "intro_07_presente"),
    "ecos": (INTRO + "intro_01_ecos.png", "intro_01_ecos"),
    "vagante": (INTRO + "intro_08_vagantes.png", "intro_08_vagantes"),
    "ruinas": (Q + "/ruinas_03_limiar.jpg", None),
    "santuario": (Q + "/santuario_02_praca.jpg", None),
    "vila": (Q + "/vila_01_portoes.jpg", None),
    "cavernas": (Q + "/cavernas_02_mina.jpg", None),
    "poco": (A + "/cutscenes/abertura/poco.jpg", None),
    "oraculos": (INTRO + "intro_04_oraculos.png", "intro_04_oraculos"),
    "oficio": (INTRO + "intro_02_colossos.png", "intro_02_colossos"),
    "voce": (INTRO + "intro_09_voce.png", "intro_09_voce"),
}


def uri(img, fmt, **kw):
    b = io.BytesIO()
    img.save(b, fmt, **kw)
    return "data:image/%s;base64,%s" % (fmt.lower(), base64.b64encode(b.getvalue()).decode())


def cenas():
    out = {}
    for nome, (arte, prof) in CENAS.items():
        img = Image.open(arte).convert("RGB")
        img = img.resize((1600, 900), Image.LANCZOS)
        out[nome] = {"cor": uri(img, "JPEG", quality=80)}
        if prof:
            d = Image.open(A + "/cutscenes/profundidade/%s.png" % prof).convert("L")
            out[nome]["prof"] = uri(d, "PNG")
        img.resize((1280, 720), Image.LANCZOS).save(OUT + "/img/cena_%s.jpg" % nome, quality=72)  # sem WebGL
    with open(OUT + "/imagens.js", "w") as f:
        f.write("// Gerado por tools/site/build_site.py. Não edite à mão.\nwindow.CENAS = " + json.dumps(out, indent=0) + ";\n")


def folha(origem, linhas, nome, escala, cell=None):
    """Recorta as linhas pedidas de uma folha e salva uma folha menor, uma animação por linha."""
    img = Image.open(A + "/sprites/%s.png" % origem).convert("RGBA")
    if cell is None:
        d = json.load(open(A + "/sprites/%s.json" % origem))
        cell = (d["cell_w"], d["cell_h"])
        linhas = [(d["rows"][l]["row"], d["rows"][l]["frames"]) for l in linhas]
    w, h = round(cell[0] * escala), round(cell[1] * escala)
    cols = max(n for _, n in linhas)
    out = Image.new("RGBA", (w * cols, h * len(linhas)))
    for y, (row, n) in enumerate(linhas):
        for x in range(n):
            c = img.crop((x * cell[0], row * cell[1], (x + 1) * cell[0], (row + 1) * cell[1]))
            out.paste(c.resize((w, h), Image.LANCZOS), (x * w, y * h))
    out.save(OUT + "/img/%s.webp" % nome, quality=88)
    print(nome, (w, h), [n for _, n in linhas])


def recorte(origem, nome, altura=None, caixa=None):
    img = Image.open(A + "/" + origem).convert("RGBA")
    if caixa:
        img = img.crop(caixa)
    img = img.crop(img.getbbox())
    if altura and img.height > altura:
        img = img.resize((round(img.width * altura / img.height), altura), Image.LANCZOS)
    img.save(OUT + "/img/%s.webp" % nome, quality=90)
    print(nome, img.size)


def imagens():
    os.makedirs(OUT + "/img", exist_ok=True)
    cenas()
    folha("player/ecovagante_sheet", ["idle", "run", "attack", "cast", "rest", "jump"], "vagante", 0.6)
    folha("enemy/guardiao_sheet", ["idle"], "guardiao", 1)
    folha("enemy/vila_carrasco_sheet", ["idle"], "carrasco", 1)
    folha("enemy/cavernas_lapidario_sheet", [(0, 2)], "lapidario", 1, (214, 193))
    recorte("sprites/enemy/cavernas_cristal_vivo_corpo.png", "cristal", 640)
    recorte("ui/logo_ecos_do_abismo.png", "logo")
    recorte("sprites/world/altar_descanso.png", "ancora", 120)
    Image.open(A + "/cutscenes/abertura/olho.jpg").convert("RGB").save(OUT + "/img/olho.jpg", quality=80)
    for m in ["dardo_de_eco", "leque_de_eco", "lanca_cristalina", "gume_de_eco", "lamina_sagrada", "luz_reconfortante",
              "coracao_de_eco", "coracao_de_ambar", "folego_do_colosso", "olhar_faminto", "promessa_do_parry", "eco_transbordante"]:
        recorte("ui/memorias/icone_%s.png" % m, "m_" + m, 128)


SONS = {"titulo": "titulo_sino_de_ferro", "ruinas": "ruinas_onde_gigantes_dormiam", "santuario": "santuario_lareira_de_pedra",
        "vila": "vila_bardo", "cavernas": "cavernas_poco_de_vidro", "guardiao": "guardiao_fase1", "carrasco": "carrasco_fase1",
        "lapidario": "lapidario_fase1", "cristal": "cristal_vivo_fase1"}


def sons():
    os.makedirs(OUT + "/som", exist_ok=True)
    jobs = [subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-i", A + "/audio/music/%s.ogg" % f, "-t", "70", "-af",
            "afade=t=in:d=1.5,afade=t=out:st=66:d=4", "-map_metadata", "-1", "-vn", "-ac", "2", "-b:a", "96k",
            OUT + "/som/%s.mp3" % n]) for n, f in SONS.items()]
    for n, f in {"golpe": "ia_swing_1", "dardo": "ia_cast", "ancora": "anchor_light"}.items():
        jobs.append(subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-i", A + "/audio/sfx/%s.wav" % f, "-b:a", "96k", OUT + "/som/%s.mp3" % n]))
    assert not any(j.wait() for j in jobs)


if __name__ == "__main__":
    imagens()
    if "--som" in sys.argv:
        sons()
