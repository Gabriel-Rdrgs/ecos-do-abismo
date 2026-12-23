"""O Guardião vencido (Ruínas, sala 8): três poses a partir do quadro ajoelhado da folha dele (phase_down, coluna 3).
Uso (na raiz): python3 tools/art/build_guardiao_estatua.py
Saída: assets/sprites/enemy/guardiao_estatua.png, 3 células de 252x240: ajoelhado; inclinando; a testa encostada na haste.
A glaive não se mexe: o tronco se inclina até ela e o elmo tomba por cima. A pedra é do shader (guardiao_pedra.gdshader)."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

CELL = (252, 240)
SHEET = "assets/sprites/enemy/guardiao_sheet.png"
OUT = "assets/sprites/enemy/guardiao_estatua.png"
HIP_Y, NECK_Y = 160, 110 # daqui para cima o tronco se inclina; no pescoço, a inclinação inteira
HELM = [(85, 103), (92, 98), (99, 98), (105, 103), (107, 114), (105, 120), (97, 129), (90, 121), (86, 117)]


def mask(points: list, blur: float) -> Image.Image:
    m = Image.new("L", CELL, 0)
    ImageDraw.Draw(m).polygon(points, fill=255)
    return m.filter(ImageFilter.GaussianBlur(blur))


def lean(frame: Image.Image, k: float) -> Image.Image:
    if k == 0:
        return frame
    a = np.asarray(frame).astype(np.float32)
    pole = np.zeros(CELL[::-1], bool) # haste, lâmina e a mão que a segura
    pole[:148, 116:] = True
    pole[148:, 118:125] = True
    helm = Image.new("RGBA", CELL)
    helm.paste(frame, (0, 0), mask(HELM, 0.6))
    body = a.copy()
    body[pole] = 0
    hole = np.asarray(mask(HELM, 0)) > 100
    body[hole] = 0
    hole[:118] = False
    body[hole] = [38, 36, 36, 255] # por baixo do elmo, só a gola do capuz
    yy, xx = np.mgrid[0:CELL[1], 0:CELL[0]].astype(np.float32)
    up = np.clip((HIP_Y - yy) / (HIP_Y - NECK_Y), 0, 1)
    up = up * up * (3 - 2 * up)
    near = np.clip((122 - xx) / 26, 0, 1) # o braço da glaive cede menos: a mão está presa
    shift = 9.0 * k * up * near
    premul = body.copy()
    premul[..., :3] *= body[..., 3:] / 255
    out = np.stack([ndimage.map_coordinates(premul[..., c], [yy - 3.0 * k * up, xx - shift], order=1) for c in range(4)], -1)
    out[..., :3] /= np.maximum(out[..., 3:] / 255, 1e-3)
    img = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGBA")
    staff = a.copy()
    staff[~pole] = 0
    img.alpha_composite(Image.fromarray(staff.astype(np.uint8), "RGBA"))
    turned = helm.rotate(-20 * k, Image.BICUBIC, center=(95, 121), translate=(round(12 * k), round(5 * k)))
    img.alpha_composite(turned)
    return img


sheet = Image.open(SHEET).convert("RGBA")
kneel = sheet.crop((252 * 3, 13 * 240, 252 * 4, 14 * 240))
out = Image.new("RGBA", (CELL[0] * 3, CELL[1]))
for i, k in enumerate((0.0, 0.5, 1.0)):
    out.paste(lean(kneel, k), (CELL[0] * i, 0))
out.save(OUT)
print(OUT)
