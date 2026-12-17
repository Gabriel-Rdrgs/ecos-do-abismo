# Ecos do Abismo

> Metroidvânia 2D com elementos Souls (Soulsvania), feito em **Godot 4.8** com **GDScript tipado**.

Você é o **Eco-Vagante**, um fragmento de alma que desperta no fundo do Abismo, num mundo em ruínas. Ao absorver
Ecos — memórias e vidas partidas — você reconstrói a sua forma, entende as civilizações que caíram e decide o
destino do mundo. Exploração interconectada, combate com stamina e postura, builds por atributos e uma narrativa
contada por memórias, lápides e pelas pessoas que ainda resistem.

## Status

**Fase atual:** primeiro slice jogável (Ruínas Cinzentas + Santuário das Almas), com o polimento do combate e do
inventário em andamento. O que está pronto e o que falta fica no [backlog](docs/04_production/backlog.md); o
histórico, no [CHANGELOG](CHANGELOG.md).

### O que já dá para jogar
- **Tela de título** (Continuar, Novo jogo, Créditos, Sair), **intro em cutscene** e **save** automático
  (versão 3, com conversão de saves antigos).
- **Ruínas Cinzentas**: 10 salas, do Leito à Câmara da Visão, com o chefe **Guardião das Sombras** (2 fases) e o
  fim do nível com créditos.
- **Santuário das Almas** (hub): 5 salas, com a Irmã **Liriel**, a Sábia **Elowen** e o cartógrafo **Cálamo**.
- **Combate**: ataque leve e pesado, golpes para cima e para baixo no ar (pogo), dash, **parry**, postura e
  atordoamento, **golpe de misericórdia** e tipos de dano (físico, mágico, sagrado) com fraquezas e resistências.
- **Âncoras de Eco** (checkpoints): descansar, subir de nível com Eco e equipar **Memórias** (magias e relíquias).
- **Morte estilo Souls**: o Eco fica numa sombra no lugar da morte e precisa ser recuperado.
- **Cura com Âmbar dos Colossos** e um **cinto de consumíveis** de 5 espaços (agulhas, sebos de encantamento).
- **Lojas** da Liriel (ritos) e da Elowen (arcanas e consumíveis).
- **Inventário estilo Souls** com abas (Consumíveis, Memórias, Objetos, Habilidades, Mapa) e **mapa do mundo**
  desenhado a partir das salas visitadas e dos mapas do Cálamo, com as anotações dele na margem.
- Arte pintada, trilha sonora com troca sem corte entre áreas, sons de tudo e ambiente vivo (velas, mariposas,
  poeira de luz).

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Andar | A / D | analógico esquerdo |
| Pular | Espaço | A |
| Ataque (W/S + ataque no ar: para cima / para baixo) | J | RB |
| Ataque forte | L | RT |
| Dash | Shift | LT |
| Parry | U | LB |
| Magia | K | B |
| Usar o item do cinto | Q | X |
| Interagir / descansar | E | Y |
| Trocar magia | R | direcional ↑ / ↓ |
| Trocar item do cinto | F | direcional ← / → |
| Pausa | Esc | Start |
| Inventário | Tab / I | Select |

**Na tela do inventário:** F / R (teclado) ou RB / LB (controle) trocam de aba; setas, WASD ou o direcional andam
na grade; E, J, Espaço ou Enter (A no controle) põem e tiram itens do cinto; Esc (B) volta. Na aba Mapa, o R é o
zoom. A tabela completa e o motivo de cada escolha estão em `docs/02_technical/tech_design.md` e são conferidos pelo
teste `tests/controls_check.gd`. As teclas mostradas no jogo trocam sozinhas para os botões quando você pega o
controle.

## Como rodar

1. Instale o **Godot 4.8** (versão padrão, não a .NET).
2. Clone o repositório.
3. No Godot: **Importar** → escolha a pasta do projeto → abra o `project.godot`.
4. Aperte **F5**: o jogo abre na tela de título (`scenes/ui/title_screen.tscn`).
   Para testar uma sala só, abra a cena dela (por exemplo `scenes/world/santuario/santuario_02_praca.tscn`) e
   aperte **F6**.

**Executável para Windows:** a cada push na `master` o GitHub Actions exporta o jogo (aba **Actions → Exportar
jogo → Artifacts**). Passo a passo, inclusive a exportação manual, em
[`docs/04_production/exportar.md`](docs/04_production/exportar.md).

## Testes automáticos

São 41 testes em `tests/`, cada um um script simples (sem plugin) que abre o jogo sem janela e imprime
`FALHAS: n` no fim:

```bash
godot --headless --path . -s res://tests/inventory_screen_check.gd
```

Cada teste abre o Godot, e a bateria inteira leva uns 15 minutos: rode os ligados ao que você mudou e a bateria
completa antes de mexer em algo compartilhado (GameManager, player, salas). A lista do que cada um confere está
na seção "Testes automáticos" do `tech_design.md`.

## Estrutura do repositório

```text
ecos-do-abismo/
├── assets/          sprites, texturas, ui, vfx, áudio (assets/source/ = artes originais, fora do jogo)
├── data/            recursos .tres: itens, consumíveis, memórias, lojas, diálogos, lore, cutscenes, mapa
├── docs/            documentação (ver abaixo)
├── scenes/          player, enemy, npc, ui, world (ruinas/, santuario/), projectiles
├── scripts/         o mesmo de scenes/ + autoload/ e systems/ (CombatCalculator, catálogos de itens...)
├── tests/           testes automáticos (scripts SceneTree)
├── tools/           geradores: art/ (recorte das artes), audio/ (sons), levels/ (salas), map/ (mapa do mundo)
├── CHANGELOG.md
├── CLAUDE.md        regras para os agentes de IA que trabalham no código
└── project.godot
```

Autoloads: `SaveManager`, `GameManager`, `Inventory`, `GameFeel`, `AudioManager` e `InputDevice`.

## Documentação

- [`docs/01_game_design/gdd.md`](docs/01_game_design/gdd.md) — design do jogo (lore, mundo, atributos, magia, finais)
- `docs/01_game_design/` — também: combate v2, mapa do mundo, layouts das Ruínas e do Santuário, lojas, roteiro
  das cutscenes e planejamento futuro
- [`docs/02_technical/tech_design.md`](docs/02_technical/tech_design.md) — arquitetura, collision layers, sinais,
  save, testes
- [`docs/02_technical/inventario.md`](docs/02_technical/inventario.md) — inventário v2 (bolsa, cinto, tela)
- `docs/03_art_animation/` — `art_bible.md` (tom e paleta) e `animation_bible.md`
- [`docs/04_production/backlog.md`](docs/04_production/backlog.md) — o que fazer agora; também roadmap e exportação
- `docs/05_ai_handoffs/` — fluxo entre áreas e os prompts de arte enviados às IAs de imagem

## Como o projeto é feito

O desenvolvedor decide o design; agentes de IA de código (Claude Code e outros) implementam uma tarefa do backlog
por vez, seguindo o [`CLAUDE.md`](CLAUDE.md): commits pequenos, GDScript tipado, comunicação por sinais, teste
para toda lógica nova e docs atualizados a cada tarefa. As imagens são geradas por IAs de imagem a partir de
prompts em inglês com a paleta da `art_bible.md`, e os scripts de `tools/art/` as recortam e integram ao Godot.

## Changelog

As mudanças de cada tarefa ficam em [`CHANGELOG.md`](CHANGELOG.md).
