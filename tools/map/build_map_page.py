"""Gera a página interativa do mapa do mundo (docs/01_game_design/mapa_mundo.html).

Uso (na raiz do projeto):
    python3 tools/map/build_map_page.py
Lê as salas e portas de tools/map/mapa_mundo.json. Duas vistas:
- Salas: o mapa sala a sala, estilo mapa de metroidvânia (desenhado por room_map.py);
- Áreas: uma caixa por área, com o caminho escrito por extenso.
O resto (caixas das áreas, caminhos entre áreas, passos, textos) está aqui embaixo.
Também confere o mapa: salas sobrepostas ou portas entre salas que não encostam param o gerador.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import room_map  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DATA = os.path.join(ROOT, "tools", "map", "mapa_mundo.json")
OUT = os.path.join(ROOT, "docs", "01_game_design", "mapa_mundo.html")

# Habilidades e itens que abrem caminhos.
ABILITIES = {
    "D": "Dash", "E": "Chave do elevador", "P": "Pulo Duplo", "G": "Garra", "C": "Cálice",
    "Q": "Queda do Colosso", "X": "Dash Aéreo", "I": "Investida", "L": "Lamparina", "V": "Véu de Cinza",
}

# Caixa de cada área no desenho (x, y, largura, altura) e o texto do cartão.
AREAS = {
    "vale": {"box": [40, 40, 220, 100], "era": "Colossos", "resumo": "Os corpos gigantes da visão, deitados ao ar livre. Anda-se por ombros, braços e rostos de pedra.",
             "chefe": "Eco do Colosso Veloz", "ganha": "I", "fragmento": True, "inimigos": "carniceiro de pedra, eco de Colosso",
             "extra": "Titã Remanescente (NPC). A Investida volta pela Ponte Partida até a Vila."},
    "vila": {"box": [410, 40, 200, 96], "era": "presente", "resumo": "A vila da intro que fecha as portas quando os Vagantes passam. Gente viva, com medo de você.",
             "chefe": "mini-chefe no porão", "ganha": "E", "fragmento": False, "inimigos": "quase nenhum",
             "extra": "Irmã Liriel. Daqui já se vê a Ponte Partida para o Vale, que ainda não dá para atravessar."},
    "fortaleza": {"box": [760, 40, 230, 104], "era": "Conclave", "resumo": "O castelo branco-dourado da fé que queima livros. A Chama Branca nasceu aqui.",
                  "chefe": "Senhor da Lótus", "ganha": "C", "fragmento": True, "inimigos": "cavaleiro de lótus, clérigo, golem de luz",
                  "extra": "A Biblioteca Queimada tem um atalho de volta ao Santuário."},
    "trilha": {"box": [1030, 190, 150, 84], "era": "Conclave", "resumo": "O caminho dos fiéis que subiam até a Chama descalços. Só plataforma, sem Âncora: o desafio mais difícil do jogo.",
               "chefe": "", "ganha": "", "fragmento": False, "inimigos": "nenhum",
               "extra": "No fim, o Altar do Primeiro Vagante: item do final secreto."},
    "santuario": {"box": [500, 205, 220, 96], "era": "hub", "resumo": "O centro do mundo. A Âncora principal; os personagens chegam aqui conforme o jogo avança.",
                  "chefe": "", "ganha": "", "fragmento": False, "inimigos": "nenhum",
                  "extra": "Cinco saídas. O elevador para a Cidade fica parado até achar a chave na Vila."},
    "pantano": {"box": [40, 330, 250, 104], "era": "Oráculos", "resumo": "Uma academia dos Oráculos tomada por fungos: alunos que testaram memórias em si mesmos.",
                "chefe": "Rei dos Esporos", "ganha": "P", "fragmento": True, "inimigos": "fungo que cospe, sapo saltador, aluno enlouquecido",
                "extra": "Rota segura logo depois do Santuário. Tem a parede escura que leva ao Ninhal."},
    "ruinas": {"box": [370, 350, 210, 94], "era": "Colossos", "resumo": "O tutorial (já pronto). As estátuas e o chão são os Colossos caídos.",
               "chefe": "Guardião das Sombras", "ganha": "D", "fragmento": False, "inimigos": "Oco, Mariposa de Cinza",
               "extra": "Ganha 4 lugares que só abrem bem depois (veja \"Voltar às Ruínas\")."},
    "cavernas": {"box": [800, 330, 200, 104], "era": "Oráculos", "resumo": "Laboratórios onde as memórias eram cristalizadas. Os cristais ainda repetem vozes.",
                 "chefe": "Cristal Vivo", "ganha": "G", "fragmento": True, "inimigos": "golem de cristal, fantasma, cristal que reflete magia",
                 "extra": "Tem uma descida difícil direto para a Cidade Afundada (dá para ir cedo)."},
    "arquivo": {"box": [1040, 330, 140, 104], "era": "Oráculos", "resumo": "A biblioteca onde as memórias tiradas das pessoas foram guardadas em jarros. Silêncio: os inimigos ouvem.",
                "chefe": "mini-chefe opcional", "ganha": "L", "fragmento": False, "inimigos": "vigia cego, jarro com memória viva",
                "extra": "Sábia Elowen. Uma calha desce até a Cidade (atalho de mão única)."},
    "ninhal": {"box": [40, 540, 210, 94], "era": "Abismo", "resumo": "O ninho das Mariposas de Cinza. Escuro: sem a Lamparina só se vê perto do Vagante.",
               "chefe": "Mãe-Mariposa", "ganha": "V", "fragmento": False, "inimigos": "larva, casulo que estoura, enxame",
               "extra": "O Véu de Cinza abre o caminho proibido para o Abismo, antes do Cálice."},
    "fendas": {"box": [290, 600, 190, 84], "era": "Abismo", "resumo": "Túneis embaixo de tudo, de onde sobem os Eco-Vagantes.",
               "chefe": "", "ganha": "", "fragmento": False, "inimigos": "Vagantes que não acordaram direito",
               "extra": "Eco-Sussurrante (NPC). Liga o começo do jogo (Ruínas) ao fim (Abismo)."},
    "cidade": {"box": [570, 560, 300, 104], "era": "Oráculos", "resumo": "A capital dos Oráculos, afogada quando o Abismo subiu. Grande, vertical, cheia de atalhos.",
               "chefe": "Arquivista Afogada", "ganha": "Q", "fragmento": True, "inimigos": "escriba afogado, enguia de eco, sentinela de bronze",
               "extra": "Dá para entrar cedo pelas Cavernas (difícil, mas com magias boas)."},
    "abismo": {"box": [420, 740, 340, 90], "era": "Estilhaçamento", "resumo": "Onde a Chama se partiu. Ruínas de todas as eras misturadas, lava e vazio.",
               "chefe": "Titã das Chamas", "ganha": "X", "fragmento": True, "inimigos": "elite híbrido, elemental de fogo, eco de cavaleiro",
               "extra": "Entrada normal pelo Portão da Chama (Cálice) ou pelas Fendas (Véu de Cinza)."},
    "nucleo": {"box": [500, 880, 190, 76], "era": "síntese", "resumo": "O ciclo inteiro. Ecos das outras versões do jogador.",
               "chefe": "Eco Primordial (final)", "ganha": "", "fragmento": False, "inimigos": "sombras das facções",
               "extra": "Precisa do Dash Aéreo e de 4 dos 6 fragmentos."},
}

# Caminhos entre áreas: [área A, área B, travas (cada lista interna é uma alternativa), texto, tipo]
# 6º item opcional: onde fica a etiqueta na linha (0 = em A, 1 = em B; padrão 0,5).
# tipo: "livre" | "trava" | "atalho" (só de A para B) | "segredo"
EDGES = [
    ["ruinas", "santuario", [["D"]], "depois do Guardião", "livre"],
    ["santuario", "vila", [[]], "", "livre"],
    ["santuario", "pantano", [[]], "", "livre"],
    ["santuario", "cavernas", [["D"]], "Dash", "trava"],
    ["santuario", "fortaleza", [["P"]], "Pulo Duplo", "trava"],
    ["santuario", "cidade", [["E"]], "elevador (chave)", "trava"],
    ["pantano", "cidade", [["P"]], "Pulo Duplo", "trava", 0.3],
    ["cavernas", "cidade", [[]], "descida difícil", "livre", 0.62],
    ["pantano", "vale", [["G"]], "Garra", "trava"],
    ["vila", "vale", [["I"]], "Investida", "trava"],
    ["cavernas", "arquivo", [["G"]], "Garra", "trava"],
    ["arquivo", "cidade", [[]], "calha: só desce", "atalho", 0.28],
    ["pantano", "ninhal", [["L"]], "Lamparina", "segredo"],
    ["ninhal", "fendas", [[]], "", "livre"],
    ["ruinas", "fendas", [["Q"], ["V"]], "Queda ou Véu", "segredo", 0.62],
    ["fendas", "abismo", [["V"]], "Véu de Cinza", "trava"],
    ["fendas", "cidade", [[]], "queda: só desce", "atalho", 0.7],
    ["cidade", "abismo", [["C"]], "Cálice", "trava"],
    ["fortaleza", "trilha", [["X"]], "Dash Aéreo", "segredo"],
    ["abismo", "nucleo", [["X", "F4"]], "Dash Aéreo + 4 fragmentos", "trava"],
]

# Passo a passo da rota principal: onde o jogador está e o que ganhou até ali.
STEPS = [
    {"area": "ruinas", "titulo": "Começo", "texto": "Acorda no fundo das Ruínas. Só existe o caminho para cima.", "tem": []},
    {"area": "santuario", "titulo": "Ruínas vencidas: Dash", "texto": "O Guardião cai e o Dash abre a saída. No Santuário, três caminhos sem trava: Vila, Pântano e (com o Dash) as Cavernas.", "tem": ["D"]},
    {"area": "vila", "titulo": "Vila Cerrada: chave", "texto": "Opcional mas natural: a chave liga o elevador do Santuário. A Ponte Partida para o Vale aparece, mas não dá para atravessar.", "tem": ["D", "E"]},
    {"area": "pantano", "titulo": "Pântano: Pulo Duplo", "texto": "O Rei dos Esporos dá o Pulo Duplo. Abre a Fortaleza, o canal para a Cidade e a Cripta do Limiar nas Ruínas.", "tem": ["D", "E", "P"]},
    {"area": "cavernas", "titulo": "Cavernas: Garra", "texto": "O Cristal Vivo dá a Garra. Abre o Vale, o Arquivo e paredes lisas em todo o mundo. (Pântano e Cavernas podem trocar de ordem.)", "tem": ["D", "E", "P", "G"]},
    {"area": "fortaleza", "titulo": "Fortaleza: Cálice", "texto": "O Senhor da Lótus dá o Cálice, que quebra barreiras de luz: o Portão da Chama, no fundo da Cidade.", "tem": ["D", "E", "P", "G", "C"]},
    {"area": "cidade", "titulo": "Cidade Afundada: Queda", "texto": "A Arquivista dá a Queda do Colosso. Quebra o piso selado da sala 7 das Ruínas e pisos pelo mundo. (Fortaleza e Cidade podem trocar de ordem.)", "tem": ["D", "E", "P", "G", "C", "Q"]},
    {"area": "abismo", "titulo": "Abismo Ígneo: Dash Aéreo", "texto": "O Titã das Chamas dá o Dash Aéreo. Com 4 fragmentos, o Núcleo abre. A Trilha dos Penitentes também.", "tem": ["D", "E", "P", "G", "C", "Q", "X"]},
    {"area": "nucleo", "titulo": "Núcleo do Vazio: final", "texto": "O Eco Primordial. Os finais dependem do que o jogador fez com os fragmentos.", "tem": ["D", "E", "P", "G", "C", "Q", "X"]},
]

RUINAS_BACK = [
    ["Sala 3, sacada atrás da porta trancada", "uma passagem escura acima da sacada", "P", "Cripta do Limiar: Coração de Âmbar e atalho de volta ao Poço da Galeria (sala 6)"],
    ["Sala 4, Salão dos Colossos", "um nicho alto com brilho dourado, do outro lado de um vão enorme", "I", "Alcova do Colosso: Fragmento de Memória"],
    ["Sala 7, o poço antigo", "um piso de pedra com runas que o golpe para baixo não quebra", "Q", "Poço Selado: desce às Fendas do Abismo"],
    ["Sala 0, Leito de Cinzas", "o fogo do Abismo na fenda de onde o Vagante veio", "V", "desce às Fendas: o Eco-Sussurrante espera ali"],
]

DECISIONS = [
    "Escopo: as 14 áreas (12–16 h), ou só as 8 do GDD agora e as novas depois?",
    "Quais áreas novas entram (Vila Cerrada, Vale dos Colossos Caídos, Arquivo Silente, Ninhal de Cinza, Fendas do Abismo, Trilha dos Penitentes)? Algum nome a mudar?",
    "Aprovar a Investida (super dash) e o Véu de Cinza? Mover a Queda do Colosso do Abismo para a Cidade?",
    "O Núcleo pede 4 dos 6 fragmentos?",
    "Chefes novos: Arquivista Afogada, Eco do Colosso Veloz, Mãe-Mariposa?",
    "Mapa no jogo: salas visitadas aparecem sozinhas e o mapa comprado mostra o resto, ou só com o mapa comprado?",
    "Alguma área deveria ficar em outro lugar do mundo?",
]

MARKS = {"A": "Âncora", "B": "chefe", "b": "mini-chefe", "H": "habilidade", "F": "fragmento", "N": "personagem", "T": "volta depois", "S": "segredo"}

PAGE = r"""<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Mapa do Abismo</title>
<meta name="claude:search" content="Mapa interativo do mundo de um metroidvânia em planejamento: catorze áreas ligadas por caminhos, cada um com a habilidade que o abre. O leitor avança passo a passo pela rota principal e vê quais áreas acendem, ou clica numa área para ler o que há nela. Visual escuro de pedra, ouro gasto e teal espectral, como o mapa de um jogo de exploração.">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Alegreya+SC:wght@500;700&family=Alegreya+Sans:wght@400;500;700&display=swap" rel="stylesheet">
<style>
:root{color-scheme:dark;--bg:#0e1016;--band:#151822;--ink:#e9e3d3;--dim:#9a978f;--gold:#d9b766;--teal:#6fe0d0;--line:#3a3f4c}
*{box-sizing:border-box;min-width:0}
body{margin:0;background:var(--bg);color:var(--ink);font:17px/1.55 "Alegreya Sans",system-ui,sans-serif;overflow-x:clip}
h1,h2,h3{font-family:"Alegreya SC",Georgia,serif;font-weight:700;line-height:1.05;margin:0}
h1{font-size:clamp(34px,5vw,52px);color:var(--gold)}
h2{font-size:clamp(26px,3.4vw,34px);color:var(--gold);margin-bottom:14px}
main{max-width:1400px;margin:0 auto;padding:24px 18px 60px}
header p{color:var(--dim);margin:6px 0 18px;max-width:70ch}
.top{display:grid;grid-template-columns:minmax(0,2.3fr) minmax(0,1fr);gap:18px;align-items:start}
@media(max-width:900px){.top{grid-template-columns:minmax(0,1fr)}}
figure{margin:0;background:var(--band);border-radius:14px;padding:10px}
svg{width:100%;height:auto;display:block}
figcaption{color:var(--dim);font-size:14px;padding:6px 6px 2px}
.area rect{transition:opacity .25s,stroke .25s}
.area{cursor:pointer}
.area:focus{outline:none}
.area:focus rect.box{stroke:var(--teal);stroke-width:4}
.area text{pointer-events:none}
.locked rect.box{opacity:.28}
.locked text{opacity:.45}
.new rect.box{stroke:var(--teal);stroke-width:4}
.here rect.box{stroke:var(--gold);stroke-width:5}
.sel rect.box{stroke:#fff;stroke-width:3}
.edge{transition:opacity .25s}
.edge.off{opacity:.25}
.tabs{display:flex;gap:8px;margin-bottom:10px}
.tabs button[aria-selected=true]{background:var(--gold);color:#0e1016;border-color:var(--gold)}
.viewport{position:relative;background:#050608;border-radius:10px;overflow:hidden;touch-action:none;cursor:grab}
.viewport.drag{cursor:grabbing}
#rmap{background:#050608}
.mapbar{display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin:0 0 8px}
.mapbar span{color:var(--dim);font-size:14px}
.room{cursor:pointer}
.room .fill{fill:color-mix(in srgb,var(--c) 11%,#07080b);transition:opacity .25s}
.room .glow{fill:none;stroke:var(--c);stroke-opacity:.25;stroke-width:3}
.room .line{fill:none;stroke:var(--c);stroke-width:1.15;stroke-linejoin:round;transition:stroke .25s,opacity .25s}
.room.exp .line{stroke-opacity:.75}
.room:hover .line{stroke:#fff}
.room.locked{opacity:.2}
.room.new .line{stroke:#6fe0d0;stroke-width:2}
.room.new .glow{stroke:#6fe0d0;stroke-opacity:.45}
.room.here .glow{stroke-opacity:.5}
.room.sel .line{stroke:#fff;stroke-width:2.2}
.door text{font:700 4.6px "Alegreya Sans",sans-serif;fill:#111;pointer-events:none}
.door{pointer-events:none}
.q{font:700 7px serif;fill:#ffd46e}.s{font:700 8px serif;fill:#d2c8ff}
.alabel{font:700 8.5px "Alegreya SC",Georgia,serif;fill:var(--c);paint-order:stroke;stroke:#050608;stroke-width:3;pointer-events:none}
#tip{position:absolute;pointer-events:none;background:#232838;border:1px solid var(--line);border-radius:8px;padding:4px 10px;font-size:14px;display:none;white-space:nowrap}
.key{display:flex;flex-wrap:wrap;gap:6px 14px;font-size:14px;color:var(--dim);margin-top:8px}
.key i{display:inline-block;width:12px;height:12px;border-radius:50%;margin-right:5px;vertical-align:-1px;border:1px solid #000}
.card{background:var(--band);border-radius:14px;padding:18px 18px 14px;position:sticky;top:12px}
@media(max-width:900px){.card{position:static}}
.card h3{font-size:28px;margin-bottom:2px}
.tag{display:inline-block;font-size:13px;color:var(--bg);background:var(--dim);border-radius:99px;padding:1px 10px;margin:4px 6px 8px 0}
.card dl{margin:8px 0 0;display:grid;grid-template-columns:7.5em minmax(0,1fr);gap:6px 10px}
.card dt{color:var(--dim)}
.card dd{margin:0}
.rooms{display:flex;flex-wrap:wrap;gap:6px;margin-top:6px}
.room{font-size:14px;background:#0e1016;border:1px solid var(--line);border-radius:8px;padding:3px 8px}
.room b{color:var(--gold);font-weight:500}
.stepper{margin-bottom:14px;background:var(--band);border-radius:14px;padding:14px 16px}
.stepper .row{display:flex;gap:10px;align-items:center;flex-wrap:wrap}
.stepper strong{font-family:"Alegreya SC",serif;font-size:22px;color:var(--gold)}
.stepper p{margin:6px 0 10px}
button{font:inherit;color:var(--ink);background:#232838;border:1px solid var(--line);border-radius:10px;min-height:44px;padding:0 16px;cursor:pointer}
button:hover{border-color:var(--gold)}
button:focus-visible{outline:2px solid var(--teal);outline-offset:2px}
.chips{display:flex;flex-wrap:wrap;gap:8px}
.chip{min-height:38px;border-radius:99px;padding:0 14px;font-size:15px}
.chip[aria-pressed=true]{background:var(--teal);color:#0e1016;border-color:var(--teal)}
.hint{font-size:14px;color:var(--dim);margin:8px 0 0}
section{margin-top:44px}
.route{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:10px;counter-reset:s}
.route button{display:block;text-align:start;min-height:0;padding:12px;border-radius:12px;height:100%}
.route button span{display:block;font-size:14px;color:var(--dim);margin-top:4px}
.route button.on{border-color:var(--gold);background:#2a2a22}
table{width:100%;border-collapse:collapse}
th,td{text-align:start;padding:10px 8px;border-bottom:1px solid var(--line);vertical-align:top}
th{color:var(--dim);font-weight:500;font-size:15px}
td b{color:var(--teal);font-weight:500}
ol li{margin:6px 0}
@media(prefers-reduced-motion:reduce){*{transition:none!important}}
@media(max-width:600px){table{font-size:14px}.stack thead{display:none}.stack tr{display:grid;padding-block:10px}.stack td{display:flow-root;border:0;padding:3px 0;padding-inline-start:8em;text-align:start}.stack td::before{content:attr(data-l);float:inline-start;width:7.5em;margin-inline-start:-8em;white-space:normal;color:var(--dim)}.stack td:empty{display:none}}
</style>
<script>new MutationObserver(()=>{for(const c of document.querySelectorAll('.stack td:not([data-l])')){let i=0,p=c;while(p=p.previousElementSibling)i+=p.colSpan;c.dataset.l=c.closest('table').rows[0].cells[i]?.textContent||''}}).observe(document,{childList:true,subtree:true})</script>
</head>
<body>
<main>
<header>
<h1>Mapa do Abismo</h1>
<p>Proposta do mundo de Ecos do Abismo: 14 áreas e 98 salas. O mapa de salas mostra o mundo como o jogador vai vê-lo; o mapa de áreas resume quem liga com quem. Avance pelos passos para ver o que cada habilidade abre, ou clique numa sala ou área para ler o que há nela.</p>
</header>

<div class="top">
<div>
<div class="stepper">
<div class="row"><button id="prev" aria-label="Passo anterior">Anterior</button><strong id="stTitle"></strong><button id="next" aria-label="Próximo passo">Próximo</button></div>
<p id="stText"></p>
<div class="chips" id="chips"></div>
<p class="hint">As habilidades acesas são as que o jogador já tem neste passo. Clique nelas para testar outra combinação (por exemplo, acender a Lamparina e o Véu para ver o atalho pelo Ninhal).</p>
</div>
<div class="tabs" role="tablist"><button role="tab" id="tabRooms" aria-selected="true">Mapa de salas</button><button role="tab" id="tabAreas" aria-selected="false">Mapa de áreas</button></div>
<figure id="roomFig">
<div class="mapbar"><button id="zin" aria-label="Aproximar">+</button><button id="zout" aria-label="Afastar">−</button><button id="zall">Ver tudo</button><span>Arraste para mover; roda do mouse ou + e − para aproximar.</span></div>
<div class="viewport" id="vp"><svg id="rmap" viewBox="__VB__" role="img" aria-label="Mapa sala a sala do mundo: cada polígono é uma sala, na cor da sua área; os vãos com corredor são portas">__ROOMSVG__</svg><div id="tip"></div></div>
<div class="key" id="key"></div>
<figcaption>Cada polígono é uma sala (1 quadradinho da grade = 1 tela do jogo), na cor da sua área. Onde duas salas se ligam, um corredor curto atravessa o vão entre elas; bolinha colorida no corredor = precisa daquela habilidade; setinha = atalho que só abre num sentido. Ícones: anel = Âncora, losango vermelho = chefe, losango pequeno = mini-chefe, estrela = habilidade, chama = fragmento, ponto branco = personagem, ? = visível, volta depois, * = segredo. Clique numa sala para ver o que há nela.</figcaption>
</figure>
<figure id="areaFig" hidden>
<svg id="map" viewBox="0 0 1200 975" role="img" aria-label="Mapa das 14 áreas: Santuário no centro, superfície em cima, Pântano e Cavernas no meio, Cidade Afundada, Abismo Ígneo e Núcleo do Vazio embaixo, com o que abre cada caminho"></svg>
<figcaption>Linha cheia: caminho sem trava. Linha com etiqueta: precisa do que está escrito. Tracejado: segredo ou atalho. Contorno dourado: onde o jogador está; teal: o que acabou de abrir; apagado: ainda fechado.</figcaption>
</figure>

</div>
<aside class="card" id="card" aria-live="polite"></aside>
</div>

<section>
<h2>A rota principal</h2>
<div class="route" id="route"></div>
</section>

<section>
<h2>O que cada habilidade abre</h2>
<table class="stack"><thead><tr><th>Habilidade</th><th>Onde ganha</th><th>Caminhos que abre</th></tr></thead><tbody id="abil"></tbody></table>
</section>

<section>
<h2>Voltar às Ruínas</h2>
<p>Quatro lugares que o jogador já vê nas Ruínas e só alcança bem depois.</p>
<table class="stack"><thead><tr><th>Onde</th><th>O que se vê agora</th><th>Abre com</th><th>O que tem</th></tr></thead><tbody id="back"></tbody></table>
</section>

<section>
<h2>Para você decidir</h2>
<ol id="dec"></ol>
</section>
</main>

<script>
{
const D = __DATA__;
const NS = "http://www.w3.org/2000/svg";
const esc = s => String(s).replace(/[&<>"']/g, c => ({"&":"&amp;","<":"&lt;",">":"&gt;","\"":"&quot;","'":"&#39;"}[c]));
const svg = document.getElementById("map");
let step = 0, owned = new Set(D.steps[0].tem), selected = "ruinas";

function center(id){const b=D.areas[id].box;return [b[0]+b[2]/2,b[1]+b[3]/2]}
function edgePoint(id,to){const b=D.areas[id].box,[cx,cy]=center(id);let dx=to[0]-cx,dy=to[1]-cy;const s=Math.min(dx?b[2]/2/Math.abs(dx):1e9,dy?b[3]/2/Math.abs(dy):1e9);return [cx+dx*s,cy+dy*s]}

function reachable(have){
  const reach=new Set(["ruinas"]);let changed=true;
  while(changed){changed=false;
    const frags=[...reach].filter(a=>D.areas[a].fragmento).length;
    for(const [a,b,alts,,kind] of D.edges){
      const ok=alts.some(alt=>alt.every(k=>k==="F4"?frags>=4:have.has(k)));
      if(!ok)continue;
      if(reach.has(a)&&!reach.has(b)){reach.add(b);changed=true}
      if(kind!=="atalho"&&reach.has(b)&&!reach.has(a)){reach.add(a);changed=true}
    }}
  return reach;
}

function drawMap(){
  const reach=reachable(owned);
  const prevHave=step>0?new Set(D.steps[step-1].tem):new Set();
  const before=step>0?reachable(prevHave):new Set();
  const here=D.steps[step].area;
  let pills="";
  let h="<defs><marker id='ar' viewBox='0 0 10 10' refX='9' refY='5' markerWidth='7' markerHeight='7' orient='auto'><path d='M0 0L10 5L0 10z' fill='#6fe0d0'/></marker></defs>";
  for(const [a,b,alts,label,kind,t=0.5] of D.edges){
    const p0=edgePoint(a,center(b)),p1=edgePoint(b,center(a));
    const on=reach.has(a)&&reach.has(b);
    const col=kind==="atalho"?"#6fe0d0":kind==="livre"?"#d9b766":"#b9bcc6";
    const dash=kind==="segredo"?"6 7":kind==="atalho"?"14 7":"";
    h+=`<g class="edge${on?"":" off"}"><line x1="${p0[0]}" y1="${p0[1]}" x2="${p1[0]}" y2="${p1[1]}" stroke="#0e1016" stroke-width="9"/><line x1="${p0[0]}" y1="${p0[1]}" x2="${p1[0]}" y2="${p1[1]}" stroke="${col}" stroke-width="${kind==="livre"?5:3.5}" ${dash?`stroke-dasharray="${dash}"`:""} ${kind==="atalho"?"marker-end='url(#ar)'":""}/>`;
    if(label){const mx=p0[0]+(p1[0]-p0[0])*t,my=p0[1]+(p1[1]-p0[1])*t,w=label.length*9+24;
      pills+=`<g class="edge${on?"":" off"}"><rect x="${mx-w/2}" y="${my-16}" width="${w}" height="32" rx="16" fill="#232838" stroke="${col}" stroke-width="2"/><text x="${mx}" y="${my+6}" text-anchor="middle" font-size="17" fill="#e9e3d3" font-family="Alegreya Sans, sans-serif">${esc(label)}</text></g>`}
    h+="</g>";
  }
  for(const [id,a] of Object.entries(D.areas)){
    const [x,y,w,hh]=a.box,cls=["area"];
    if(!reach.has(id))cls.push("locked");else if(step>0&&!before.has(id))cls.push("new");
    if(id===here)cls.push("here");if(id===selected)cls.push("sel");
    const exp=a.estado==="expansao";
    h+=`<g class="${cls.join(" ")}" data-id="${id}" tabindex="0" role="button" aria-label="${esc(a.nome)}"><rect class="box" x="${x}" y="${y}" width="${w}" height="${hh}" rx="14" fill="${a.cor}" fill-opacity="0.32" stroke="${a.cor}" stroke-width="2.5" ${exp?"stroke-dasharray='9 6'":""}/>`;
    const words=a.nome.split(" ");let lines=[a.nome];
    if(a.nome.length>12){const mid=Math.ceil(words.length/2);lines=[words.slice(0,mid).join(" "),words.slice(mid).join(" ")]}
    lines.forEach((ln,i)=>{h+=`<text x="${x+w/2}" y="${y+hh/2+(i-(lines.length-1)/2)*26-2}" text-anchor="middle" font-size="24" font-weight="700" fill="#f1ecdf" font-family="Alegreya SC, serif">${esc(ln)}</text>`});
    const badge=[a.ganha?D.abil[a.ganha]:"",a.fragmento?"fragmento":""].filter(Boolean).join(" · ");
    if(badge)h+=`<text x="${x+w/2}" y="${y+hh-11}" text-anchor="middle" font-size="16" fill="#d9b766" font-family="Alegreya Sans, sans-serif">${esc(badge)}</text>`;
    h+="</g>";
  }
  svg.innerHTML=h+pills;
}

function drawCard(){
  const a=D.areas[selected];
  const exits=D.edges.filter(e=>e[0]===selected||e[1]===selected).map(([x,y,alts,label,kind])=>{
    const other=x===selected?y:x;
    const need=alts.map(alt=>alt.map(k=>k==="F4"?"4 fragmentos":D.abil[k]).join(" + ")).filter(Boolean).join(" ou ");
    const dir=kind==="atalho"?(x===selected?" (só sai daqui)":" (só chega aqui)"):"";
    return `<li>${esc(D.areas[other].nome)}: ${need?"precisa de "+esc(need):"livre"}${dir}</li>`}).join("");
  const rooms=a.salas.map(r=>{const m=[...r[6]].map(c=>D.marks[c]).filter(Boolean);return `<span class="room">${esc(r[1])}${m.length?` <b>${esc(m.join(", "))}</b>`:""}</span>`}).join("");
  const est={feito:"pronta",nucleo:"no GDD",expansao:"nova (proposta)"}[a.estado];
  document.getElementById("card").innerHTML=`<h3 style="color:${a.cor}">${esc(a.nome)}</h3><span class="tag">${esc(est)}</span><span class="tag">era: ${esc(a.era)}</span>
  <p>${esc(a.resumo)}</p>
  <dl><dt>Chefe</dt><dd>${esc(a.chefe||"nenhum")}</dd><dt>Ganha</dt><dd>${esc([a.ganha?D.abil[a.ganha]:"",a.fragmento?"um Fragmento da Chama":""].filter(Boolean).join(" e ")||"nada de movimento")}</dd>
  <dt>Inimigos</dt><dd>${esc(a.inimigos)}</dd><dt>Também</dt><dd>${esc(a.extra)}</dd></dl>
  <p style="margin:12px 0 0;color:var(--dim)">Caminhos</p><ul style="margin:4px 0 0;padding-left:20px">${exits}</ul>
  <p style="margin:12px 0 0;color:var(--dim)">${a.salas.length} salas</p><div class="rooms">${rooms}</div>`;
}

function drawStepper(){
  const s=D.steps[step];
  document.getElementById("stTitle").textContent=`${step+1}/${D.steps.length} · ${s.titulo}`;
  document.getElementById("stText").textContent=s.texto;
  document.getElementById("prev").disabled=step===0;
  document.getElementById("next").disabled=step===D.steps.length-1;
  document.getElementById("chips").innerHTML=Object.entries(D.abil).map(([k,n])=>`<button class="chip" data-k="${k}" aria-pressed="${owned.has(k)}">${esc(n)}</button>`).join("");
  document.querySelectorAll("#route button").forEach((b,i)=>b.classList.toggle("on",i===step));
}

const GATE={D:"Dash",E:"Chave do elevador",P:"Pulo Duplo",G:"Garra",C:"Cálice",Q:"Queda do Colosso",X:"Dash Aéreo",I:"Investida",L:"Lamparina",V:"Véu de Cinza",R:"parede rachada",F:"4 fragmentos"};
let view="rooms", selRoom="R0";
function roomReach(have){
  const reach=new Set(["R0"]);let changed=true;
  while(changed){changed=false;
    const frags=[...reach].filter(r=>D.rooms[r].marks.includes("F")).length;
    for(const [a,b,kind,gate=""] of D.doors){
      const ok=[...gate].every(k=>k==="R"||(k==="F"?frags>=4:have.has(k)));
      if(!ok)continue;
      if(reach.has(a)&&!reach.has(b)){reach.add(b);changed=true}
      if(kind!=="atalho"&&reach.has(b)&&!reach.has(a)){reach.add(a);changed=true}
    }}
  return reach;
}
function drawRooms(){
  const reach=roomReach(owned);
  const before=step>0?roomReach(new Set(D.steps[step-1].tem)):new Set();
  const here=D.steps[step].area;
  for(const g of document.querySelectorAll("#rmap .room")){
    const id=g.dataset.id,inR=reach.has(id);
    g.classList.toggle("locked",!inR);
    g.classList.toggle("new",inR&&step>0&&!before.has(id));
    g.classList.toggle("here",g.dataset.area===here);
    g.classList.toggle("sel",id===selRoom&&view==="rooms");
  }
}
function drawRoomCard(){
  const r=D.rooms[selRoom],a=D.areas[r.area];
  const marks=[...r.marks].map(c=>D.marks[c]).filter(Boolean);
  const doors=D.doors.filter(d=>d[0]===selRoom||d[1]===selRoom).map(([x,y,kind,gate="",txt=""])=>{
    const other=x===selRoom?y:x,o=D.rooms[other];
    const need=[...gate].map(k=>GATE[k]).join(" + ");
    const dir=kind==="atalho"?(x===selRoom?" (só sai daqui)":" (só chega aqui)"):"";
    const extra=[need?"precisa de "+need:"",txt&&!need?txt:""].filter(Boolean).join("; ");
    return `<li>${esc(o.nome)}${o.area!==r.area?` <span style="color:var(--dim)">(${esc(D.areas[o.area].nome)})</span>`:""}${extra?": "+esc(extra):""}${dir}</li>`}).join("");
  document.getElementById("card").innerHTML=`<h3 style="color:${a.cor}">${esc(r.nome)}</h3><span class="tag">${esc(a.nome)}</span><span class="tag">${r.w} × ${r.h} telas</span>
  ${marks.length?`<p>Tem: ${esc(marks.join(", "))}</p>`:""}
  <p style="margin:10px 0 0;color:var(--dim)">Portas</p><ul style="margin:4px 0 0;padding-left:20px">${doors}</ul>
  <p style="margin:14px 0 4px;color:var(--dim)">A área</p><p style="margin:0">${esc(a.resumo)}</p>
  <p style="margin:8px 0 0"><button id="seeArea">Ver a área ${esc(a.nome)}</button></p>`;
  document.getElementById("seeArea").addEventListener("click",()=>{selected=r.area;setView("areas")});
}
function setView(v){view=v;document.getElementById("roomFig").hidden=v!=="rooms";document.getElementById("areaFig").hidden=v!=="areas";
  document.getElementById("tabRooms").setAttribute("aria-selected",v==="rooms");document.getElementById("tabAreas").setAttribute("aria-selected",v==="areas");render()}
function render(){drawMap();drawRooms();view==="rooms"?drawRoomCard():drawCard();drawStepper()}
function goStep(i){step=Math.max(0,Math.min(D.steps.length-1,i));owned=new Set(D.steps[step].tem);selected=D.steps[step].area;
  selRoom=Object.keys(D.rooms).find(r=>D.rooms[r].area===selected&&/[BH]/.test(D.rooms[r].marks))||Object.keys(D.rooms).find(r=>D.rooms[r].area===selected);render()}

document.getElementById("route").innerHTML=D.steps.map((s,i)=>`<button data-i="${i}">${i+1}. ${esc(s.titulo)}<span>${esc(D.areas[s.area].nome)}</span></button>`).join("");
document.getElementById("abil").innerHTML=Object.entries(D.abil).map(([k,n])=>{
  const where=Object.values(D.areas).find(a=>a.ganha===k);
  const opens=D.edges.filter(e=>e[2].some(alt=>alt.includes(k))).map(e=>`${D.areas[e[0]].nome} → ${D.areas[e[1]].nome}`);
  const back=D.back.filter(b=>b[2]===k).map(b=>b[0]);
  return `<tr><td><b>${esc(n)}</b></td><td>${esc(where?where.nome:"")}</td><td>${esc([...opens,...back].join("; "))}</td></tr>`}).join("");
document.getElementById("back").innerHTML=D.back.map(b=>`<tr><td>${esc(b[0])}</td><td>${esc(b[1])}</td><td><b>${esc(D.abil[b[2]])}</b></td><td>${esc(b[3])}</td></tr>`).join("");
document.getElementById("dec").innerHTML=D.decisions.map(d=>`<li>${esc(d)}</li>`).join("");

document.getElementById("tabRooms").addEventListener("click",()=>setView("rooms"));
document.getElementById("tabAreas").addEventListener("click",()=>setView("areas"));
document.getElementById("key").innerHTML=Object.entries(GATE).filter(([k])=>k!=="F").map(([k,n])=>`<span><i style="background:${D.gateColors[k]}"></i>${esc(n)}</span>`).join("");
const rsvg=document.getElementById("rmap"),vp=document.getElementById("vp"),tip=document.getElementById("tip");
const full=rsvg.getAttribute("viewBox").split(" ").map(Number);let vb=[...full];
function setVB(){rsvg.setAttribute("viewBox",vb.map(v=>v.toFixed(1)).join(" "))}
function zoom(f,cx,cy){const nw=Math.min(full[2],Math.max(full[2]/8,vb[2]*f)),k=nw/vb[2];if(cx===undefined){cx=vb[0]+vb[2]/2;cy=vb[1]+vb[3]/2}
  vb=[cx-(cx-vb[0])*k,cy-(cy-vb[1])*k,nw,vb[3]*k];setVB()}
function svgPoint(e){const r=rsvg.getBoundingClientRect();return [vb[0]+(e.clientX-r.left)/r.width*vb[2],vb[1]+(e.clientY-r.top)/r.height*vb[3]]}
vp.addEventListener("wheel",e=>{e.preventDefault();const [x,y]=svgPoint(e);zoom(e.deltaY>0?1.2:1/1.2,x,y)},{passive:false});
let drag=null,moved=false;
vp.addEventListener("pointerdown",e=>{drag=[e.clientX,e.clientY,vb[0],vb[1]];moved=false;vp.setPointerCapture(e.pointerId)});
vp.addEventListener("pointermove",e=>{
  if(drag){const r=rsvg.getBoundingClientRect(),dx=(e.clientX-drag[0])/r.width*vb[2],dy=(e.clientY-drag[1])/r.height*vb[3];
    if(Math.abs(e.clientX-drag[0])+Math.abs(e.clientY-drag[1])>4){moved=true;vp.classList.add("drag")}
    if(moved){vb[0]=drag[2]-dx;vb[1]=drag[3]-dy;setVB()}}
  const g=document.elementFromPoint(e.clientX,e.clientY)?.closest?.(".room");
  if(g&&!drag){const r=D.rooms[g.dataset.id],box=vp.getBoundingClientRect();tip.textContent=`${r.nome} · ${D.areas[r.area].nome}`;tip.style.display="block";
    tip.style.left=Math.min(e.clientX-box.left+14,box.width-tip.offsetWidth-6)+"px";tip.style.top=(e.clientY-box.top+14)+"px"}else tip.style.display="none"});
vp.addEventListener("pointerup",e=>{vp.classList.remove("drag");const wasDrag=moved;drag=null;
  if(!wasDrag){const g=document.elementFromPoint(e.clientX,e.clientY)?.closest?.(".room");if(g){selRoom=g.dataset.id;render()}}});
vp.addEventListener("pointerleave",()=>{tip.style.display="none"});
document.getElementById("zin").addEventListener("click",()=>zoom(1/1.4));
document.getElementById("zout").addEventListener("click",()=>zoom(1.4));
document.getElementById("zall").addEventListener("click",()=>{vb=[...full];setVB()});
svg.addEventListener("click",e=>{const g=e.target.closest(".area");if(g){selected=g.dataset.id;render()}});
svg.addEventListener("keydown",e=>{const g=e.target.closest(".area");if(g&&(e.key==="Enter"||e.key===" ")){e.preventDefault();selected=g.dataset.id;render();svg.querySelector(`[data-id="${selected}"]`)?.focus()}});
document.getElementById("prev").addEventListener("click",()=>goStep(step-1));
document.getElementById("next").addEventListener("click",()=>goStep(step+1));
document.getElementById("chips").addEventListener("click",e=>{const b=e.target.closest(".chip");if(!b)return;const k=b.dataset.k;owned.has(k)?owned.delete(k):owned.add(k);render()});
document.getElementById("route").addEventListener("click",e=>{const b=e.target.closest("button");if(b)goStep(+b.dataset.i)});
document.addEventListener("keydown",e=>{if(e.target.closest("button,.area,input"))return;if(e.key==="ArrowRight")goStep(step+1);if(e.key==="ArrowLeft")goStep(step-1)});
render();
}
</script>
</body>
</html>
"""


def main():
    with open(DATA, encoding="utf-8") as fh:
        data = json.load(fh)
    areas = {}
    for area in data["areas"]:
        info = dict(AREAS[area["id"]])
        info.update({"nome": area["nome"], "cor": area["cor"], "estado": area["estado"], "salas": area["salas"]})
        areas[area["id"]] = info
    vb, room_svg = room_map.build_svg(data)
    rooms = {rid: {"nome": r["nome"], "area": r["area"], "marks": r["marks"], "w": r["w"], "h": r["h"]}
             for rid, r in room_map.rooms_of(data).items()}
    payload = {"rooms": rooms, "doors": data["portas"], "gateColors": room_map.GATE_COLORS, "areas": areas, "edges": EDGES, "steps": STEPS, "abil": ABILITIES, "back": RUINAS_BACK,
               "decisions": DECISIONS, "marks": MARKS}
    html = (PAGE.replace("__VB__", vb).replace("__ROOMSVG__", room_svg)
            .replace("__DATA__", json.dumps(payload, ensure_ascii=False).replace("</", "<\\/")))
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(html)
    print("salvo:", OUT)


if __name__ == "__main__":
    main()
