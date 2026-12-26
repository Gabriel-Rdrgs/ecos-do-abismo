"""Retratos da aba "Quem Eles Foram" (inventário), recortados das folhas dos inimigos.
Rodar na raiz do projeto: python3 tools/art/build_fallen_portraits.py
Saída: assets/ui/quem_eles_foram/<id>.png (160x160). Ids: scripts/systems/fallen_memories.gd."""
from pathlib import Path
from PIL import Image

SRC = Path("assets/sprites/enemy")
OUT = Path("assets/ui/quem_eles_foram")
SIZE = 160
# id: (folha, célula (l, a) ou None = imagem inteira, coluna, linha, parte da altura a mostrar)
PORTRAITS = {
    "oco": ("oco_sheet", (244, 214), 0, 0, 0.7),
    "mariposa": ("mariposa_sheet", (214, 244), 0, 0, 1.0),
    "partido": ("vila_partido_sheet", (286, 238), 0, 0, 0.6),
    "lanterneiro": ("vila_lanterneiro_sheet", (262, 196), 0, 0, 0.8),
    "vigilia": ("vila_vigilia_sheet", (292, 290), 2, 1, 0.62),
    "golem": ("cavernas_golem_sheet", (204, 162), 0, 0, 1.0),
    # golem_espelhado tem arte própria: sai de tools/levels/cavernas/processar_inimigos.py
    "eco_retido": ("cavernas_eco_retido_sheet", (134, 143), 0, 0, 0.75),
    "prisma": ("cavernas_prisma_sheet", (102, 154), 0, 0, 1.0),
    "reflexo": ("cavernas_reflexo_idle", None, 0, 0, 0.75),
    "guardiao": ("guardiao_sheet", (252, 240), 0, 0, 0.7),
    "carrasco": ("vila_carrasco_sheet", (430, 325), 0, 0, 0.6),
    "lapidario": ("cavernas_lapidario_sheet", (214, 193), 0, 0, 0.6),
    "cristal_vivo": ("cavernas_cristal_vivo_corpo", None, 0, 0, 1.0),
    "pantano_fungo": ("pantano_fungo_sheet", (136, 104), 0, 0, 1.0),
    "pantano_sapo": ("pantano_sapo_sheet", (212, 126), 0, 0, 1.0),
    "pantano_aluno": ("pantano_aluno_sheet", (156, 137), 0, 0, 0.7),
    "pantano_folhas": ("pantano_folhas_sheet", (64, 58), 0, 1, 1.0),
    "pantano_primeira": ("pantano_primeira_sheet", (176, 152), 0, 0, 0.65),
    "pantano_rei": ("pantano_rei_sheet", (224, 224), 0, 1, 0.7),
    "pantano_libelula": ("pantano_libelula", (192, 112), 0, 0, 1.0),
}


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (sheet, cell, col, row, part) in PORTRAITS.items():
        img = Image.open(SRC / f"{sheet}.png").convert("RGBA")
        if cell:
            w, h = cell
            img = img.crop((col * w, row * h, (col + 1) * w, (row + 1) * h))
        img = img.crop(img.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox())
        img = img.crop((0, 0, img.width, round(img.height * part)))
        scale = min(SIZE / img.width, SIZE / img.height)
        img = img.resize((round(img.width * scale), round(img.height * scale)), Image.LANCZOS)
        out = Image.new("RGBA", (SIZE, SIZE))
        out.paste(img, ((SIZE - img.width) // 2, SIZE - img.height))
        out.save(OUT / f"{name}.png")


if __name__ == "__main__":
    main()
