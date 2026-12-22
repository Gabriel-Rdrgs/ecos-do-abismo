"""Ícone PROVISÓRIO do Estilhaço de Casca (até chegar a arte do dev: docs/05_ai_handoffs/prompts_faltando.md, E1).
Uso: python3 tools/art/build_shell_shard_icon.py  ->  assets/ui/icone_estilhaco_de_casca.png (64x64)."""
from PIL import Image, ImageChops, ImageDraw, ImageFilter

K = 8  # desenha 8x maior e reduz
N = 64 * K
def p(pts): return [(x * K, y * K) for x, y in pts]

SHARD = [(20, 8), (31, 6), (43, 13), (50, 25), (47, 34), (51, 42), (41, 47), (37, 57), (30, 48), (32, 39), (24, 33), (26, 22), (17, 17)]
mask = Image.new("L", (N, N), 0)
ImageDraw.Draw(mask).polygon(p(SHARD), fill=255)
img = Image.new("RGBA", (N, N))
d = ImageDraw.Draw(img)
for y in range(N):  # osso velho: claro em cima, ouro gasto embaixo
    t = y / N
    d.line([(0, y), (N, y)], fill=(int(226 - 92 * t), int(216 - 108 * t), int(192 - 122 * t), 255))
d.polygon(p([(31, 6), (43, 13), (50, 25), (47, 34), (38, 30), (36, 18)]), fill=(240, 232, 212, 255))
d.polygon(p([(30, 48), (32, 39), (47, 34), (51, 42), (41, 47), (37, 57)]), fill=(120, 98, 68, 255))
crack = Image.new("RGBA", (N, N))
c = ImageDraw.Draw(crack)
for line in ([(29, 8), (34, 20), (30, 28), (38, 36), (36, 50)], [(34, 20), (44, 24)], [(38, 36), (46, 38)]):
    c.line(p(line), fill=(90, 235, 225, 255), width=int(1.6 * K), joint="curve")
img.alpha_composite(crack.filter(ImageFilter.GaussianBlur(1.6 * K)))
img.alpha_composite(crack)
img.putalpha(mask)
out = Image.new("RGBA", (N, N))
glow = mask.filter(ImageFilter.GaussianBlur(3 * K)).point(lambda v: v // 3)
out.paste((70, 210, 200, 255), (0, 0), glow)
edge = ImageChops.subtract(mask.filter(ImageFilter.MaxFilter(2 * K + 1)), mask)
out.paste((26, 24, 28, 255), (0, 0), edge)
out.alpha_composite(img)
out.resize((64, 64), Image.LANCZOS).save("assets/ui/icone_estilhaco_de_casca.png")
