"""Processa a arte da Vila Cerrada (assets/source/vila/, prompts em docs/05_ai_handoffs/prompts_arte_vila.md).

Uso (na raiz do repositório):
    python3 tools/levels/vila/process_vila_art.py

Usa as mesmas funções do tools/art/process_art.py (recorte do magenta, emenda sem costura, peças do
terreno), sem mudar aquele arquivo. Saídas:
- Fundos em camadas: assets/sprites/world/vila/parallax/*.png
  (cenas scenes/world/vila/vila_backdrop*.tscn e vila_foreground*.tscn)
- Terreno (skin "vila"): assets/tilesets/vila/vila_*.png + scripts/world/vila_dual_pieces.gd
- "machado": só o machado_asper.png (recorte da pedra_machado.png)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
import process_art as pa  # noqa: E402

SRC = ROOT / "assets" / "source" / "vila"
SPRITES = ROOT / "assets" / "sprites" / "world" / "vila"
PARALLAX = SPRITES / "parallax"
TILES = ROOT / "assets" / "tilesets" / "vila"

# (fonte em assets/source/vila, saída). Todas vêm em magenta e repetem na horizontal: as que encostam
# nas bordas têm as pontas misturadas (PARALLAX_BLEND); as que já têm vazio nas bordas (NO_BLEND)
# ficam inteiras, senão a mistura deixa um "fantasma" (prateleira em cima de prateleira).
LAYERS = [
    ("vila_fundo_c1_muito_longe", "vila_muito_longe"),
    ("vila_fundo_c2_ponte", "vila_ponte"),
    ("vila_fundo_c3_vila", "vila_meio"),
    ("vila_fundo_c4_perto", "vila_perto"),
    ("vila_capela_c4", "capela_perto"),
    ("vila_porao_c1", "porao_arcos"),
    ("vila_porao_c2", "porao_prateleiras"),
    ("vila_porao_c3", "porao_colunas"),
    ("vila_porao_c4", "porao_pilhas"),
]
NO_BLEND = {"capela_perto", "porao_prateleiras"}
# Fundos opacos (sem magenta): só emendam.
OPAQUE = [("vila_fundo_c0_ceu", "vila_ceu"), ("vila_porao_c0", "porao_parede")]
# Silhuetas da frente (C5): só as que descem da borda de cima, para nunca tapar o personagem
# (mesma regra do Santuário, pedido do dev em 16/12). Índice = ordem da esquerda para a direita.
FRONT = [
    ("vila_fundo_c5_frente", 1, "vila_frente_lanterna"),
    ("vila_capela_c5", 1, "capela_frente_incensario"),
    ("vila_porao_c5", 0, "porao_frente_gancho"),
]


def _unlilac(rgba: np.ndarray) -> np.ndarray:
    """A névoa que a IA pintou sobre o magenta saiu lilás (vermelho E azul acima do verde, cor que não existe
    nesta paleta): vira cinza frio, com o mesmo brilho. Laranja (janela acesa) e dourado não são afetados."""
    out = rgba.astype(np.int16)
    r, g, b = out[..., 0], out[..., 1], out[..., 2]
    lilac = (r > g + 4) & (b > g + 4)
    grey = ((r + g + b) // 3)
    out[..., 0] = np.where(lilac, grey - 3, r)
    out[..., 1] = np.where(lilac, grey, g)
    out[..., 2] = np.where(lilac, grey + 4, b)
    return out.clip(0, 255).astype(np.uint8)


def build_parallax() -> None:
    for src, out in LAYERS:
        rgba = _unlilac(pa._despill(pa.key_color(SRC / f"{src}.jpg", pa.TEAL, pa.MAGENTA, solid_core=True)))
        if out not in NO_BLEND:
            rgba = pa.make_tileable(rgba, pa.PARALLAX_BLEND)
        pa._save_rgba(rgba, PARALLAX / f"{out}.png")
    for src, out in OPAQUE:
        img = np.asarray(Image.open(SRC / f"{src}.jpg").convert("RGBA"))
        pa._save_rgba(pa.make_tileable(img, pa.PARALLAX_BLEND), PARALLAX / f"{out}.png")
    for src, index, out in FRONT:
        rgba, boxes = pa._sheet_objects(SRC / f"{src}.jpg")
        # vidro de lanterna que a IA deixou rosa (o fundo vazou) vira vidro escuro, apagado
        pa._save_rgba(pa.crop_alpha(pa._despill(pa._unpink(rgba[boxes[index]]))), PARALLAX / f"{out}.png")


# T3: o mesmo molde do Santuário, então as mesmas caixas (beiral esquerdo e o suporte embaixo dele).
LEDGE_BEAM_BOX = (333, 498, 836, 556)
LEDGE_BRACKET_BOX = (333, 552, 590, 760)


PIECES_GD = ROOT / "scripts" / "world" / "vila_dual_pieces.gd"
PLASTER_LUM = 130      # mancha de reboco branco (variação do T2): repetida no jogo vira um padrão de pintas
PLASTER_MAX = 0.03     # peça com mais que 3% de pixels assim sai


def _drop_plaster() -> None:
    """Tira do atlas as peças de miolo (combinação 15) com mancha clara de reboco e reescreve o atlas e a lista de peças."""
    import re
    atlas = np.asarray(Image.open(TILES / "vila_dual.png").convert("RGBA")).copy()
    text = PIECES_GD.read_text()
    entries = [tuple(map(int, m)) for m in re.findall(r"Vector3i\((\d+), (-?\d+), (\d+)\)", text)]
    t = pa.DUAL_TEX
    kept: dict[int, list] = {}
    for mask, above, col in entries:
        cell = atlas[mask * t:(mask + 1) * t, col * t:(col + 1) * t]
        rgb = cell[..., :3].astype(np.float64).mean(axis=2)
        bright = ((rgb > PLASTER_LUM) & (cell[..., 3] > 128)).mean()
        if mask != 15 or bright <= PLASTER_MAX: # só o miolo (15); as bordas de cima são claras de propósito
            kept.setdefault(mask, []).append((above, cell.copy()))
    new = np.zeros_like(atlas)
    meta = []
    for mask, group in sorted(kept.items()):
        for i, (above, cell) in enumerate(group):
            new[mask * t:(mask + 1) * t, i * t:(i + 1) * t] = cell
            meta.append(f"\tVector3i({mask}, {above}, {i}),")
    assert all(m in kept for m in range(1, 16)), "uma combinação ficou sem peça"
    pa._save_rgba(new, TILES / "vila_dual.png")
    head = text[:text.index("const PIECES")]
    PIECES_GD.write_text(head + "const PIECES: Array[Vector3i] = [\n" + "\n".join(meta) + "\n]\n")
    print("sem reboco:", {m: len(g) for m, g in sorted(kept.items())})


def build_tileset() -> None:
    pa._build_dual([SRC / "vila_terreno_01.jpg", SRC / "vila_terreno_02.jpg"], TILES / "vila_dual.png",
                   PIECES_GD, "VilaDualPieces")
    _drop_plaster()
    plat = pa._resized(pa.key_magenta(SRC / "vila_plataformas_01.jpg"), *pa.DUAL_MOLD_SIZE)
    x0, y0 = pa.PLAT2_FALLEN
    for i, name in enumerate(["esq", "meio1", "meio2", "dir"]):
        crop = plat[y0:y0 + pa.DUAL_CELL, x0 + i * pa.DUAL_CELL:x0 + (i + 1) * pa.DUAL_CELL]
        pa._save_rgba(pa._resized(crop, pa.DUAL_TEX, pa.DUAL_TEX), TILES / f"vila_laje_{name}.png")
    full = pa.key_color(SRC / "vila_plataformas_01.jpg", pa.TEAL, pa.MAGENTA, solid_core=True)
    for box, name in ((LEDGE_BEAM_BOX, "vila_beiral_viga.png"), (LEDGE_BRACKET_BOX, "vila_beiral_suporte.png")):
        crop = full[box[1]:box[3], box[0]:box[2]]
        w, h = round(crop.shape[1] * pa.SANT_TILE_SCALE), round(crop.shape[0] * pa.SANT_TILE_SCALE)
        pa._save_rgba(pa._resized(crop, w, h), TILES / name)


# --- Peças do cenário (P1–P9): cada folha vira um PNG por objeto, no dobro do tamanho do jogo ---------------

def _objects(name: str, grow: int = 12, min_px: int = 3000, rows: int = 2) -> tuple[np.ndarray, list]:
    """Recorta a folha e devolve os objetos em ordem de leitura (linha de cima, da esquerda para a direita).
    Tira as linhas finas de chão que a IA desenha embaixo dos objetos e junta os pedaços de um mesmo objeto."""
    rgba = pa._despill(pa.key_color(SRC / name, pa.TEAL, pa.MAGENTA, solid_core=True))
    solid = rgba[..., 3] > 40
    core = ndimage.binary_opening(solid, structure=np.ones((9, 1)))
    rgba[..., 3] = np.where(ndimage.binary_dilation(core, iterations=2) & solid, rgba[..., 3], 0)
    lab, _ = ndimage.label(ndimage.binary_dilation(rgba[..., 3] > 40, iterations=grow))
    sizes = ndimage.sum(rgba[..., 3] > 40, lab, index=np.arange(1, lab.max() + 1))
    boxes = [b for b, n in zip(ndimage.find_objects(lab), sizes) if n > min_px]
    half = rgba.shape[0] / 2.0
    boxes.sort(key=lambda b: (0 if rows == 1 or (b[0].start + b[0].stop) / 2.0 < half else 1, b[1].start))
    return rgba, boxes


def _save(rgba: np.ndarray, name: str, game_w: float = 0.0, game_h: float = 0.0) -> None:
    """Salva com 2x o tamanho do jogo (os Sprite2D usam escala 0.5), pela largura ou pela altura."""
    rgba = pa.crop_alpha(rgba, 0)
    if game_w > 0:
        w = round(game_w * 2)
        h = max(1, round(rgba.shape[0] * w / rgba.shape[1]))
    else:
        h = round(game_h * 2)
        w = max(1, round(rgba.shape[1] * h / rgba.shape[0]))
    pa._save_rgba(pa._resized(rgba, w, h), SPRITES / f"{name}.png")


def _sheet(name: str, pieces: list, count: int | None = None, rows: int = 2) -> None:
    """pieces: (nome, largura no jogo, altura no jogo) na ordem de leitura; nome vazio = não usar."""
    rgba, boxes = _objects(name, rows=rows)
    assert len(boxes) == (count or len(pieces)), f"{name}: esperava {count or len(pieces)} objetos, achei {len(boxes)}"
    for box, (out, w, h) in zip(boxes, pieces):
        if out:
            _save(rgba[box], out, w, h)


TILE = 32.0


def build_pieces() -> None:
    # P1 fachadas: aberta/fechada (mesmo desenho, para a onda), a casa do Coletor e a porta da Dália
    _sheet("vila_fachadas_folha.jpg", [("fachada_estreita_aberta", 4 * TILE, 0), ("fachada_estreita_fechada", 4 * TILE, 0),
                                       ("fachada_larga_aberta", 6 * TILE, 0), ("fachada_larga_fechada", 6 * TILE, 0),
                                       ("porta_dalia", 2.6 * TILE, 0), ("casa_coletor", 6 * TILE, 0)])
    # P2 portão e muralha (lote 2: entram na V1 junto com a torre)
    _sheet("vila_portao_folha.jpg", [("portao_fechado", 6 * TILE, 0), ("portao_aberto", 6 * TILE, 0), ("postigo", TILE, 0),
                                     ("ameias", 6 * TILE, 0), ("arco_portao", 6 * TILE, 0), ("adarve", 5 * TILE, 0)])
    # P3 torre de vigia: do chão ao topo da cabine (o piso da cabine fica a 10 tiles do chão)
    rgba, boxes = _objects("vila_torre_vigia.jpg")
    _save(rgba[boxes[0]], "torre_vigia", 0, (1891 - 155) * 10 * TILE / (1891 - 690))
    # P4 capela
    _sheet("vila_capela_folha.jpg", [("altar_capela", 3 * TILE, 0), ("banco_capela", 3.5 * TILE, 0), ("banco_virado", 3.5 * TILE, 0),
                                     ("confessionario", 0, 4 * TILE), ("sino_capela", 2 * TILE, 0), ("janela_capela", 0, 5 * TILE)],
           rows=1)
    # P5 ponte
    _sheet("vila_ponte_folha.jpg", [("guarita", 8 * TILE, 0), ("ponte_ponta_esq", 4 * TILE, 0), ("ponte_ponta_dir", 4 * TILE, 0),
                                    ("pilar_ponte", 2 * TILE, 0), ("lampiao_poste", 0, 3 * TILE)])
    # P6 porão
    _sheet("vila_porao_folha.jpg", [("boca_porao", 4 * TILE, 0), ("caixas_numeradas", 0, 2.2 * TILE), ("caixa_17", 1.6 * TILE, 0),
                                    ("correntes_ganchos", 3 * TILE, 0), ("grade_fechada", 0, 4 * TILE), ("grade_aberta", 0, 4 * TILE)])
    # P8 decoração: no chão (linha de cima e as duas de baixo à esquerda) e penduradas (lanterna, fitas)
    _sheet("vila_deco_folha.jpg", [("deco_barril", 0, 1.5 * TILE), ("deco_carroca", 3 * TILE, 0), ("deco_lenha", 2 * TILE, 0),
                                   ("deco_poco", 0, 3 * TILE), ("deco_oratorio", 0, 2.5 * TILE), ("deco_telhas", 2.2 * TILE, 0),
                                   ("deco_lanterna_janela", 0, 2 * TILE), ("deco_fitas", 3 * TILE, 0)])
    # P7 a pedra (vazia e com o Machado de Ásper): a mesma pedra com 3 tiles de largura nas duas
    rgba, boxes = _objects("vila_pedra_vazia.jpg")
    _save(rgba[boxes[0]], "pedra_vazia", 3 * TILE, 0)
    rgba, boxes = _objects("vila_pedra_machado.jpg")
    rock_w = 1112 - 170 # largura da pedra nesta imagem (o machado passa um pouco)
    box = boxes[0]
    _save(rgba[box], "pedra_machado", 3 * TILE * (box[1].stop - box[1].start) / rock_w, 0)
    # P9 ícone da Chave do Elevador: quadrado de 256 px, centrado
    rgba, boxes = _objects("icone_chave_elevador.jpg", min_px=20000)
    key = pa.crop_alpha(rgba[boxes[0]], 0)
    side = max(key.shape[:2])
    square = np.zeros((side, side, 4), np.uint8)
    y0, x0 = (side - key.shape[0]) // 2, (side - key.shape[1]) // 2
    square[y0:y0 + key.shape[0], x0:x0 + key.shape[1]] = key
    pa._save_rgba(pa._resized(square, 232, 232), SPRITES / "_chave_tmp.png")
    canvas = Image.new("RGBA", (256, 256))
    canvas.alpha_composite(Image.open(SPRITES / "_chave_tmp.png"), (12, 12))
    (SPRITES / "_chave_tmp.png").unlink()
    canvas.save(SPRITES / "chave_elevador.png", optimize=True)
    print("chave_elevador.png 256 x 256")



def build_axe_icon() -> None:
    """Machado de Ásper sozinho (provisório até a arte própria, prompts_arte_machado.md): o pedaço de cima da
    pedra_machado.png, acima da pedra (linha 110). Voa na cerimônia da pedra e é o ícone do item."""
    im = np.array(Image.open(SPRITES / "pedra_machado.png").convert("RGBA"))
    axe = im[:110, 40:175].copy()
    # a borda de baixo some aos poucos (a lâmina "sai" da pedra)
    fade = np.clip((110 - np.arange(110)) / 8.0, 0.0, 1.0)[:, None]
    axe[..., 3] = (axe[..., 3] * fade).astype(np.uint8)
    Image.fromarray(pa.crop_alpha(axe, 0)).save(SPRITES / "machado_asper.png", optimize=True)
    print("machado_asper.png")


if __name__ == "__main__":
    if sys.argv[1:] == ["machado"]:
        build_axe_icon()
        sys.exit(0)
    if sys.argv[1:] == ["pecas"]:
        build_pieces()
        sys.exit(0)
    build_parallax()
    build_tileset()
    build_pieces()
