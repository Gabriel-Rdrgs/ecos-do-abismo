"""Gera as cenas de fundo e de frente da Vila a partir das do Santuário (mesma estrutura, outras texturas).

Uso: python3 tools/levels/vila/make_vila_backdrops.py  (depois: godot --headless --path . --import)
Saídas em scenes/world/vila/: vila_backdrop / vila_foreground (de fora), vila_capela_* (V3), vila_porao_* (V4).
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "scenes" / "world" / "vila"
TEX = "res://assets/sprites/world/vila/parallax/"
BACK = (ROOT / "scenes/world/santuario_backdrop.tscn").read_text()
FRONT = (ROOT / "scenes/world/santuario_foreground.tscn").read_text()
OLD = "res://assets/textures/parallax/"


def _fog(s: str, root: str, amount: float) -> str:
    """Menos névoa por dentro (capela, porão): RuinParallax.fog_amount na raiz."""
    if amount == 1.0:
        return s
    return s.replace(f'[node name="{root}" type="Node2D"]\nscript = ExtResource("1_par")\n',
                     f'[node name="{root}" type="Node2D"]\nscript = ExtResource("1_par")\nfog_amount = {amount}\n')


def backdrop(name: str, root: str, tex: dict, repeat: dict, tint: dict, fog: float = 1.0) -> None:
    """tex: id da textura no Santuário -> arquivo da Vila. repeat: nó -> largura de repetição."""
    s = BACK.replace('name="SantuarioBackdrop"', f'name="{root}"')
    s = _fog(s, root, fog)
    old_files = {"4_sky": "santuario_ceu.png", "9_veryfar": "santuario_muito_longe.png", "5_far": "santuario_vale.png",
                 "6_mid": "santuario_meio.png", "7_near": "santuario_perto.png"}
    for key, old in old_files.items():
        s = s.replace(OLD + old, TEX + tex[key])
    for node, width in repeat.items():
        s = re.sub(rf'(\[node name="{node}" type="Parallax2D" parent="."\]\nscroll_scale = [^\n]+\nrepeat_size = Vector2\()\d+',
                   rf"\g<1>{width}", s)
    for node, color in tint.items():
        s = re.sub(rf'(\[node name="Art" type="Sprite2D" parent="{node}"\]\n)(self_modulate = [^\n]+\n)?',
                   rf"\g<1>self_modulate = {color}\n", s)
    (OUT / name).write_text(s)
    print(name)


GUST = (
    '[ext_resource type="Script" path="res://scripts/world/vila_wind_gust.gd" id="9_gust"]\n',
    '\n; Ventania: de tempos em tempos levanta pó e areia (pedido do dev, 18/12).\n'
    '[node name="Ventania" type="Node2D" parent="."]\nscript = ExtResource("9_gust")\n',
)


def foreground(name: str, root: str, piece: str, node: str, fog: float = 1.0, gust: bool = False) -> None:
    """Só a peça pendurada da borda de cima (lanterna, incensário, gancho), no lugar da lanterna do Santuário."""
    s = FRONT.replace('name="SantuarioForeground"', f'name="{root}"')
    s = _fog(s, root, fog)
    s = s.replace(OLD + "santuario_frente_lanterna.png", TEX + piece)
    s = re.sub(r'\[ext_resource type="Texture2D" path="[^"]+santuario_frente_panos.png" id="8_cloth"\]\n', "", s)
    s = re.sub(r'\n\[node name="Panos" type="Sprite2D" parent="Front"\]\n(?:[^\n\[]+\n?)*', "\n", s)
    s = s.replace('[node name="Lanterna" type="Sprite2D" parent="Front"]', f'[node name="{node}" type="Sprite2D" parent="Front"]')
    if not node: # sem peça pendurada (ao ar livre não há teto para prendê-la)
        s = re.sub(r'\[ext_resource type="Texture2D" path="[^"]+" id="7_lamp"\]\n', "", s)
        s = re.sub(r'\n\[node name="" type="Sprite2D" parent="Front"\]\n(?:[^\n\[]+\n?)*', "\n", s)
    # os rolos de névoa soltos (Wisps) também ficam bem mais fracos na Vila
    s = s.replace("color = Color(0.78, 0.82, 0.84, 0.3)", "color = Color(0.78, 0.82, 0.84, %.2f)" % (0.3 * fog))
    if gust:
        first = s.index("\n[sub_resource")
        s = s[:first] + "\n" + GUST[0].rstrip("\n") + s[first:]
        s = s.rstrip("\n") + "\n" + GUST[1]
    s = s.replace("; O capitel de coluna que subia de baixo saiu (dev, 16/12: tapava o personagem).",
                  "; Vila: só a peça pendurada (as de baixo tapariam o personagem).")
    (OUT / name).write_text(s.rstrip("\n") + "\n")
    print(name)


# Neblina (RuinParallax.fog_amount): bem menos que nas Ruínas e no Santuário (dev, 18/12).
FOG_OUT = 0.3
FOG_IN = 0.2

# De fora (V1, V2, V5): céu fechado, colossos, a Ponte Partida, a Vila, cercas e a forca.
backdrop("vila_backdrop.tscn", "VilaBackdrop",
         {"4_sky": "vila_ceu.png", "9_veryfar": "vila_muito_longe.png", "5_far": "vila_ponte.png",
          "6_mid": "vila_meio.png", "7_near": "vila_perto.png"},
         {"VeryFar": 680, "Far": 765, "Mid": 850, "Near": 850},
         {"VeryFar": "Color(0.92, 0.94, 0.97, 0.85)", "Far": "Color(0.9, 0.91, 0.93, 0.95)",
          "Mid": "Color(0.78, 0.79, 0.82, 1)", "Near": "Color(0.52, 0.53, 0.56, 1)"}, FOG_OUT)
# sem a lanterna da frente: ao ar livre ela pendia do céu, sem nada que a segurasse (revisão da V1, dev 18/12)
foreground("vila_foreground.tscn", "VilaForeground", "vila_frente_lanterna.png", "", FOG_OUT, gust=True)

# Capela (V3): de fora pelas janelas altas + a nave por dentro (a capela não repete emendada: 2000 px).
backdrop("vila_capela_backdrop.tscn", "VilaCapelaBackdrop",
         {"4_sky": "vila_ceu.png", "9_veryfar": "vila_muito_longe.png", "5_far": "vila_ponte.png",
          "6_mid": "vila_meio.png", "7_near": "capela_perto.png"},
         {"VeryFar": 680, "Far": 765, "Mid": 850, "Near": 1000},
         {"VeryFar": "Color(0.8, 0.82, 0.86, 0.8)", "Far": "Color(0.78, 0.79, 0.82, 0.9)",
          "Mid": "Color(0.62, 0.63, 0.66, 1)", "Near": "Color(0.62, 0.62, 0.64, 1)"}, FOG_IN)
foreground("vila_capela_foreground.tscn", "VilaCapelaForeground", "capela_frente_incensario.png", "Incensario", FOG_IN)

# Porão (V4): a parede de pedra no lugar do céu, arcos, prateleiras numeradas, colunas e pilhas.
backdrop("vila_porao_backdrop.tscn", "VilaPoraoBackdrop",
         {"4_sky": "porao_parede.png", "9_veryfar": "porao_arcos.png", "5_far": "porao_prateleiras.png",
          "6_mid": "porao_colunas.png", "7_near": "porao_pilhas.png"},
         {"VeryFar": 680, "Far": 900, "Mid": 850, "Near": 850},
         {"VeryFar": "Color(0.5, 0.51, 0.55, 1)", "Far": "Color(0.55, 0.53, 0.53, 1)",
          "Mid": "Color(0.46, 0.46, 0.5, 1)", "Near": "Color(0.36, 0.36, 0.39, 1)"}, FOG_IN)
foreground("vila_porao_foreground.tscn", "VilaPoraoForeground", "porao_frente_gancho.png", "Gancho", FOG_IN)
