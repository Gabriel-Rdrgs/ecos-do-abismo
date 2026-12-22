"""Ícone do Último Eco: o Vagante ajoelhado da folha do player (quadro 52), em teal espectral com brilho.
Uso: python3 tools/art/build_last_echo_icon.py  ->  assets/ui/icone_ultimo_eco.png (64x64)."""
from PIL import Image, ImageFilter, ImageOps

COLS, ROWS, FRAME = 6, 22, 52
sheet = Image.open("assets/sprites/player/ecovagante_sheet.png").convert("RGBA")
w, h = sheet.width // COLS, sheet.height // ROWS
fig = sheet.crop((FRAME % COLS * w, FRAME // COLS * h, (FRAME % COLS + 1) * w, (FRAME // COLS + 1) * h))
fig = fig.crop(fig.getbbox())
fig.thumbnail((216, 216), Image.LANCZOS)
alpha = fig.getchannel("A")
gray = ImageOps.autocontrast(fig.convert("L"), mask=alpha)
teal = ImageOps.colorize(gray, (24, 92, 96), (225, 255, 250), (96, 222, 208)).convert("RGBA")
teal.putalpha(alpha)
big = Image.new("L", (256, 256))
pos = ((256 - fig.width) // 2, 236 - fig.height)
big.paste(alpha, pos)
glow = big.filter(ImageFilter.GaussianBlur(14)).point(lambda v: int(v * 0.65))
out = Image.new("RGBA", (256, 256))
out.paste((70, 225, 210, 255), (0, 0), glow)
out.alpha_composite(teal, pos)
out.resize((64, 64), Image.LANCZOS).save("assets/ui/icone_ultimo_eco.png")
