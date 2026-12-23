"""Arte PROVISÓRIA da Marta, a Afinadora, até a do dev chegar (docs/05_ai_handoffs/prompts_marta.md, MT1 a MT5).

- assets/sprites/npc/marta.png: a folha da Liriel recolorida (couro e ardósia; a brasa vira cristal teal).
- assets/ui/objetos/icone_{lasca_de_eco,lasca_pura,diapasao_de_cristal}.png: desenhados aqui.
Quando a arte chegar: tiras em assets/source/marta/, "marta" em NPC_ROWS (process_art.py) e este script sai.
Uso: python3 tools/art/build_marta_provisoria.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
UI = ROOT / "assets/ui/objetos"
K = 8  # desenha 8x maior e reduz
SIZE = 96


def sheet() -> None:
    src = np.asarray(Image.open(ROOT / "assets/sprites/npc/liriel.png").convert("RGBA")).astype(float)
    rgb, a = src[..., :3], src[..., 3:]
    lum = rgb @ np.array([0.3, 0.59, 0.11])
    hot = np.clip((rgb[..., 0] - rgb[..., 2] - 70) / 60, 0, 1)[..., None]  # brasa e fumaça quente
    dark, light = np.array([34, 27, 26.0]), np.array([176, 150, 122.0])
    t = np.clip(lum / 225, 0, 1)[..., None] ** 1.05
    out = dark + (light - dark) * t
    slate = np.array([112, 124, 138.0]) * t * 1.35  # o que era véu (claro e sem cor) vira lenço cor de ardósia
    pale = np.clip((lum - 120) / 50, 0, 1)[..., None] * (rgb.max(-1) - rgb.min(-1) < 48)[..., None]
    out = out * (1 - pale * 0.75) + slate * pale * 0.75
    skin = np.clip((rgb[..., 0] - rgb[..., 2] - 28) / 24, 0, 1)[..., None] * (lum > 105)[..., None] * (1 - hot)
    out = out * (1 - skin) + rgb * np.array([0.92, 0.82, 0.74]) * skin
    teal = np.stack([lum * 0.45, lum * 1.15, lum * 1.08], -1)
    out = out * (1 - hot) + teal * hot
    Image.fromarray(np.concatenate([np.clip(out, 0, 255), a], -1).astype(np.uint8)).save(ROOT / "assets/sprites/npc/marta.png")
    text = (ROOT / "scripts/npc/liriel_sheet.gd").read_text()
    text = text.replace("process_art.py (build_npc liriel)", "build_marta_provisoria.py").replace("LirielSheet", "MartaSheet")
    text = text.replace("liriel.png", "marta.png").replace("rezando", "varrendo")
    (ROOT / "scripts/npc/marta_sheet.gd").write_text(text)


def icon(name: str, faces: list, glow: tuple, lines: list = ()) -> None:
    """faces = [(pontos em 0..96, cor)]; uma sombra de luz por trás e o contorno escuro em volta de tudo."""
    big = Image.new("RGBA", (SIZE * K, SIZE * K))
    d = ImageDraw.Draw(big)
    pts = lambda p: [(x * K, y * K) for x, y in p]
    for p, _ in faces:
        d.line(pts(p) + [pts(p)[0]], fill=(14, 20, 24, 255), width=4 * K, joint="curve")
    for p, c in faces:
        d.polygon(pts(p), fill=c)
    for p, c in lines:
        d.line(pts(p), fill=c, width=int(1.2 * K))
    art = big.resize((SIZE, SIZE), Image.LANCZOS)
    halo = Image.new("RGBA", art.size, glow + (0,))
    halo.putalpha(art.getchannel("A").filter(ImageFilter.GaussianBlur(7)).point(lambda v: int(v * 0.55)))
    Image.alpha_composite(halo, art).save(UI / f"icone_{name}.png")


if __name__ == "__main__":
    sheet()
    icon("lasca_de_eco", [
        ([(38, 80), (30, 52), (52, 14), (54, 46)], (58, 138, 140, 255)),
        ([(52, 14), (66, 44), (56, 76), (54, 46)], (126, 214, 206, 255)),
        ([(38, 80), (54, 46), (56, 76)], (34, 92, 100, 255)),
        ([(60, 82), (66, 62), (74, 68), (70, 84)], (76, 168, 166, 255)),
    ], (90, 230, 220), [([(52, 18), (54, 46), (56, 74)], (224, 255, 250, 220))])
    icon("lasca_pura", [
        ([(48, 8), (30, 40), (48, 46)], (222, 214, 186, 255)),
        ([(48, 8), (66, 40), (48, 46)], (255, 250, 232, 255)),
        ([(30, 40), (48, 88), (48, 46)], (150, 168, 158, 255)),
        ([(66, 40), (48, 88), (48, 46)], (206, 222, 208, 255)),
    ], (255, 232, 170), [([(48, 10), (48, 86)], (255, 255, 255, 230)), ([(31, 40), (48, 46), (65, 40)], (255, 255, 255, 200))])
    icon("diapasao_de_cristal", [
        ([(30, 10), (38, 8), (39, 46), (46, 54), (46, 62), (31, 50)], (92, 176, 178, 255)),
        ([(58, 8), (66, 10), (65, 50), (50, 62), (50, 54), (57, 46)], (150, 226, 218, 255)),
        ([(44, 54), (52, 54), (52, 70), (44, 70)], (96, 170, 172, 255)),
        ([(42, 70), (54, 70), (53, 90), (43, 90)], (112, 82, 58, 255)),
    ], (90, 230, 220), [([(34, 12), (35, 46)], (226, 255, 250, 210)), ([(44, 77), (52, 77)], (196, 160, 104, 255)), ([(44, 83), (52, 83)], (196, 160, 104, 255))])
