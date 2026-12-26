# Prompt do chat do Pântano (23/12)

Substitui o "Chat D" de `prompts_chats_pantano_vale.md`. Vale para a sessão que constrói o Pântano da Podridão.

## O que mudou desde 21/12
- O dev **aprovou a revisão do Pântano**: `docs/01_game_design/revisao_pantano.md` (e o mapa `.png`). As suas 10 perguntas
  (seção 9 do layout) estão respondidas lá e aqui. Você continua a área; o chat principal faz outra, ao mesmo tempo.
- As mudanças de física que você esperava **terminaram** e já estão no `feat/pantano` (a `master` foi trazida para ele).
  Rode de novo o `conferir_alcance.py`, comparando as constantes dele com as do player de hoje.
- O pacote das diretrizes HK entrou no jogo: dano por faixa, cura híbrida, Sombra do Eco, Últimos Ecos, Vestígios, Três
  Batidas, Escuta, elites, segredo em silêncio, vozes dos NPCs, forja da Marta, visões animadas. Use as peças prontas.

## Leia primeiro
1. `CLAUDE.md` (mudou bastante) e `docs/01_game_design/diretrizes_hollow_knight.md` (0, 1.16 a 1.25, 4, 7, 8, 9, 11).
2. `docs/01_game_design/revisao_pantano.md`: **a fonte principal**. Depois `layout_pantano.md` e `inimigos_pantano.md`; onde
   discordarem, vale a revisão.
3. `proposta_elites.md`, `proposta_fase7.md`, `proposta_escuta.md`, `revisao_areas_prontas.md` (mesma pasta).
4. `docs/02_technical/tech_design.md`, `docs/03_art_animation/audio_bible.md`, `docs/guia_de_escrita.md`.

## Decidido (não reabra)
1. Pântano é **F2**: comum 77, fraco 58, forte e chefe 92 (`DifficultyTiers`; `AREA_TIERS` já está em F2).
2. **O Pântano respira**: calmo 9 s, inspira 2 s, expira 4 s. Com o Rei morto, para para sempre (grave no save).
3. **Lodo podre**: 77 e volta ao chão seguro. Não aceita pogo; os chapéus de cogumelo aceitam, com **qualquer arma**.
4. **Folhas Soltas** e a elite **A Primeira da Turma**, que dá a Memória **Lição Decorada**.
5. O Rei dos Esporos era o **Reitor**. Ninguém diz o que ele apagou.
6. O **pogo devolve o Pulo Duplo**.
7. Âncora na M4, não na M3; Âncora escondida na M9; porta de um lado só da M7 para a cripta da Torre.
8. Sem mini-chefe na M4, sem estado de veneno, monta-cargas como atalho. O Aluno é o inimigo do parry no compasso.
9. Música da área pronta: `"music": &"pantano"` no `AMBIENCE[&"pantano"]`. A do chefe ainda não existe: prompt.
10. A visão da área, a cena do Rei e as falas do Ivo pedem **proposta própria** ao dev, antes de gravar.
11. A sala 3 das Ruínas (o Pulo Duplo não chega à sacada) fica com o chat principal.

## Os tempos de corrida são contas
A revisão estima ~35 s da Âncora da M4 até o Rei. **Não foi medido**: ponha o Rei no `tests/boss_run_check.gd` (meta 20 a 40 s).

## Ordem, com paradas
1. Passe a revisão para os mapas (`tools/levels/pantano/`), o `layout_pantano.md` e o `inimigos_pantano.md`, com os checklists da
   seção 11 das diretrizes. Confira o alcance. **Pare e mostre ao dev.**
2. Prompts de arte e som em inglês (`prompts_arte_pantano.md` e `prompts_audio.md`), dizendo **quais imagens anexar em cada um**.
   Todo prompt de som traz a duração no título e no fim.
3. Salas M1 a M4 com a respiração, em arte provisória. **Pare: o dev joga antes de seguir.**
4. Inimigos, um por vez; salas M5 a M9; o Rei e o Pulo Duplo; Ivo e Elowen (etapas 1 e 2).

## Trabalho em simultâneo: quem mexe em quê
| | Pântano (você) | Chat principal |
|---|---|---|
| Branch | só `feat/pantano`; nunca push na `master` | `master` |
| Seus | `scenes/world/pantano/`, `tools/levels/pantano/`, `build_pantano.gd`, tudo com prefixo `pantano`, os inimigos e o chefe da área, `player_double_jump.gd`, Ivo, Elowen (etapas 1 e 2) | outra área; Ruínas, Santuário, Vila, Cavernas; o resto |
| Só **acrescentar**, em linhas novas | `player.gd` (ligar o Pulo Duplo), `level_builder.gd`, `audio_manager.gd`, `item_catalog.gd`, `memory_catalog.gd`, `last_echoes.gd`, `lost_vagantes.gd`, `calamo_route.gd`, `cartographer_maps.gd`, `en.po`, listas `CASES` dos testes | idem |
| Não tocar | `project.godot`, InputMap, autoloads (fora do `audio_manager`), `enemy_base.gd` | pergunte ao dev se precisar |

- Antes de cada sessão: `git pull`, depois `git fetch origin master && git merge origin/master`. Commits pequenos. Sem force-push.
- CHANGELOG, backlog e CREDITS: escreva só na seção "Pântano (feat/pantano)".
- **Para o chat principal, no fim:** abrir a porta da S3 e a fronteira (raízes, água, esporos); o sinal do Pulo Duplo nos 4 lugares
  antigos; a janela do 5º Vagante na Vila; tirar o nó do `demo_ending.gd`; a ligação com o Vale; o merge. Anote o que
  mais faltar numa seção "Pedidos ao chat principal" do `layout_pantano.md`. O merge na `master` só com o ok do dev.

## O que o dev já pediu (vale para tudo)
- Princípios do Hollow Knight, nunca nomes, artes ou músicas. O jogo tem de parecer **Ecos do Abismo**.
- Personagens marcantes: nada de visual genérico. Siga a Liriel e a Elowen. Nada que pareça feito por IA.
- Lascas de Eco são poucas: **uma** na área. Nenhuma Lasca Pura.
- Segredo não se anuncia: sem parede falsa óbvia. Nada de plataforma flutuando sem apoio.
- Nenhum inimigo acerta quem acabou de descansar (`anchor_safe_check`).
- Todo texto passa por `Lang.t` e tem inglês: `python3 tools/i18n/textos.py` com 0 sem tradução.
- Rode só os testes ligados ao que mudou; a bateria completa, antes do merge.
- O dev é júnior: explique em português, em passos pequenos, e diga como testar no Godot (cena, teclas, o que acontece).
