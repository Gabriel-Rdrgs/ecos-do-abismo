# Prompts de arte: Pântano da Podridão (cenário, peças, inimigos, chefe, ícones e o Pulo Duplo)

> Gerado por `tools/levels/pantano/gerar_prompts_arte.py` (mude lá e gere de novo). Layout e mapas:
> `docs/01_game_design/layout_pantano.md`; inimigos: `docs/01_game_design/inimigos_pantano.md`.

**Status (24/12):** os prompts estão **separados por grupo** na pasta `prompts_arte_pantano/` (tabela "Os arquivos",
abaixo), cada arquivo **só com o que falta gerar**. Este aqui é o índice: regras, ordem, o que já chegou e o que fazer
quando a IA errar. O que chegou fica em `assets/source/pantano/` (registro em `LEIAME.md` dessa pasta). Pode mandar
aos poucos: cada imagem substitui uma peça provisória do jogo.

**Um prompt = uma imagem.** Cada bloco já está **completo** (guia de estilo + descrição + o que desenhar + regras de
tamanho): copie o bloco inteiro e cole. Os prompts estão em **inglês** (o gerador segue melhor); as explicações, em
português. **Antes de cada bloco está escrito o que anexar.** Salve tudo em `assets/source/pantano/` com o nome
indicado e me avise: eu recorto o magenta, monto as folhas e ligo no jogo.

**Se o gerador errar** o tamanho, o número de quadros ou a forma, gere de novo do zero numa conversa nova (pedir
"conserta" na mesma conversa costuma mudar o desenho). Frases prontas no fim do arquivo.

**A paleta do Pântano** (diretrizes 1.22: cada área tem a sua, e as vizinhas não repetem a cor dominante): verde-musgo
apagado e marrom de turfa dominam; a pedra cinza-fria da academia; o branco-velho do papel e das túnicas. O
**amarelo-esverdeado dos esporos** aparece pouco e sempre doente. **Teal** = eco e golpe aparável; **laranja** = golpe
não aparável e perigo (o lodo tem a borda laranja). O Santuário é dourado, a Vila é marrom, as Cavernas são teal: o
Pântano é o único verde.

**Personagens marcantes** (pedido do dev): a Primeira da Turma e o Rei precisam parecer **alguém**, com o cuidado da
Liriel e da Elowen. Se a referência sair genérica, gere de novo antes de fazer as tiras.

## Ordem recomendada (o que falta)
1. **Aviso e golpe de cada inimigo**, que já tem a referência: Aluno (A2–A4), Sapo (S2–S7), Folhas (L2–L5),
   a Primeira da Turma (P-2–P-8) e o Rei (R2–R9). O Fungo já tem parado, aviso e cuspe: faltam F5–F8.
2. **Fundo de fora** (C0–C5, com o livro de pedra) e os **fundos de dentro** (CI1–CI4).
3. O resto das tiras, peças do cenário (P1–P9), ícones (I1–I4), efeitos (E1–E2), o Pulo Duplo (D1–D3) e a coroa (R23).

**Fica para depois, com proposta própria ao dev:** o Ivo (aparência junto das falas), a visão do Pântano e a cena do Rei.

## Os arquivos (um por grupo, na ordem de gerar)

**Tudo num documento só:** [`prompts_arte_pantano_faltando.md`](prompts_arte_pantano_faltando.md) (só os prompts que faltam, na ordem de gerar). Ou por grupo, na pasta `docs/05_ai_handoffs/prompts_arte_pantano/`:

| Arquivo | O quê | Imagens | Códigos |
|---|---|---|---|
| [`06_primeira.md`](prompts_arte_pantano/06_primeira.md) | A Primeira da Turma | 1 | P-2 |

## Já chegaram

| # | Arquivo em `assets/source/pantano/` |
|---|---|
| L3 | `pantano_folhas_wake_tira.png` |
| P-5 | `pantano_primeira_ruler_strike_tira.png` (o 1º quadro não mostra o corte no meio: o jogo faz o giro entre o P-4 e o 2º quadro) |
| P-4 | `pantano_primeira_ruler_windup_tira.png` |
| R5 | `pantano_rei_teal_tira.png` |
| R20 | `pantano_rei_seated_stun_tira.png` |
| P5 | `pantano_monta_cargas.png` |
| I1 | `pulo_duplo_medalhao.png` |
| I2 | `fragmento_chama_1.png` |
| I3 | `caderno_do_ivo.png` |
| I4 | `licao_decorada.png` |
| E1 | `pantano_projeteis.png` |
| E2 | `pantano_raiz_tira.png` |
| D1 | `ecovagante_pulo_duplo_tira.jpg` |
| D2 | `ecovagante_machado_pulo_duplo_tira.jpg` |
| D3 | `ecovagante_laminas_pulo_duplo_tira.jpg` |
| T1 | `pantano_terreno_01.png` (o chão natural, 24/12; as ilhas pequenas saíram arredondadas: valem a partir de 75%) |
| T2 | `pantano_terreno_02.png` (vale para chão e parede; os tetos da laje saíram finos e ficam de fora) |
| T5 | `pantano_boca_nevoa.png` |
| T3 | `pantano_plataformas_01.png` (vale: beirais, jardineira e tronco; as paredes de tijolo do molde não entram no jogo) |
| T4 | `pantano_especiais_01.png` (vale, menos a boca da névoa: vem na T5) |
| F1 | `pantano_fungo_referencia.png` |
| F2 | `pantano_fungo_idle_tira.png` |
| F3 | `pantano_fungo_windup_tira.png` |
| F4 | `pantano_fungo_spit_tira.png` |
| A1 | `pantano_aluno_referencia.png` |
| S1 | `pantano_sapo_referencia.png` |
| L1 | `pantano_folhas_referencia.png (+ _b e _c)` |
| P-1 | `pantano_primeira_referencia.png` |
| R1 | `pantano_rei_referencia.png` |
| F5 | `pantano_fungo_close_tira.png` |
| F6 | `pantano_fungo_hurt_tira.png` |
| F7 | `pantano_fungo_stun_tira.png` (o balanço do 3–4 saiu fraco: o jogo inclina o sprite) |
| F8 | `pantano_fungo_death_tira.png` |
| A2 | `pantano_aluno_walk_tira.png` |
| A5 | `pantano_aluno_reread_tira.png` |
| A6 | `pantano_aluno_page_tira.png` |
| A7 | `pantano_aluno_hurt_tira.png` |
| A9 | `pantano_aluno_death_tira.png` |
| A3 | `pantano_aluno_taps_tira.png` (refeita com a adaga, 24/12) |
| A4 | `pantano_aluno_thrust_tira.png` |
| A8 | `pantano_aluno_stun_tira.png` |
| S2 | `pantano_sapo_idle_tira.png` |
| S3 | `pantano_sapo_crouch_tira.png` |
| S4 | `pantano_sapo_jump_tira.png` |
| S5 | `pantano_sapo_land_tira.png` |
| S6 | `pantano_sapo_sac_tira.png` |
| S7 | `pantano_sapo_tongue_tira.png` |
| S8 | `pantano_sapo_stuck_tira.png` |
| S9 | `pantano_sapo_offbalance_tira.png` |
| S10 | `pantano_sapo_hurt_tira.png` |
| S11 | `pantano_sapo_stun_tira.png` |
| S12 | `pantano_sapo_death_tira.png` (os quadros 3–4 vieram com uma faixa de lodo pintada: o recorte corta na superfície) |
| L2 | `pantano_folhas_sleep_tira.png` |
| L4 | `pantano_folhas_fly_tira.png` |
| L5 | `pantano_folhas_dive_tira.png` |
| L6 | `pantano_folhas_tear_tira.png` |
| P-3 | `pantano_primeira_walk_tira.png` |
| P-6 | `pantano_primeira_page_throw_tira.png` |
| P-7 | `pantano_primeira_charge_windup_tira.png` |
| P-8 | `pantano_primeira_charge_tira.png` |
| P-9 | `pantano_primeira_counter_tira.png` |
| P-10 | `pantano_primeira_drop_book_tira.png` |
| P-11 | `pantano_primeira_trip_tira.png` |
| P-12 | `pantano_primeira_hurt_tira.png` |
| P-13 | `pantano_primeira_stun_tira.png` |
| P-14 | `pantano_primeira_death_tira.png` |
| R2 | `pantano_rei_seated_idle_tira.png` |
| R3 | `pantano_rei_swell_tira.png` |
| R4 | `pantano_rei_rain_tira.png` |
| R6 | `pantano_rei_inhale_tira.png` |
| R7 | `pantano_rei_exhale_tira.png` |
| R8 | `pantano_rei_root_call_tira.png` |
| R9 | `pantano_rei_shake_tira.png` |
| R10 | `pantano_rei_rise_tira.png` |
| R11 | `pantano_rei_stand_idle_tira.png` |
| R12 | `pantano_rei_walk_tira.png` |
| R13 | `pantano_rei_scepter_raise_tira.png` |
| R14 | `pantano_rei_scepter_strike_tira.png` |
| R15 | `pantano_rei_stomp_windup_tira.png` |
| R16 | `pantano_rei_stomp_tira.png` |
| R17 | `pantano_rei_jump_tira.png` |
| R18 | `pantano_rei_hurt_tira.png` |
| R19 | `pantano_rei_stun_tira.png` |
| R21 | `pantano_rei_death1_tira.png` |
| C0 | `pantano_fundo_c0_ceu.jpg` |
| C1 | `pantano_fundo_c1_muito_longe.jpg` |
| C2 | `pantano_fundo_c2_livro.jpg` |
| C3 | `pantano_fundo_c3_meio.jpg` |
| C4 | `pantano_fundo_c4_perto.jpg` |
| C5 | `pantano_fundo_c5_frente.jpg` (na frente, só na borda de baixo da tela; some quando passa por cima do player) |
| CI1 | `pantano_fundo_ci1_estufa.jpg` (no fundo da M4) |
| CI2 | `pantano_fundo_ci2_torre.jpg` |
| CI3 | `pantano_fundo_ci3_auditorio.jpg` |
| CI4 | `pantano_fundo_ci4_canal.jpg` |
| P1 | `pantano_fonte.jpg` (na M3) |
| P2 | `pantano_estufa_inteira.jpg` (em volta da Âncora, na M4) |
| P3 | `pantano_portao_arena.jpg` |
| P4 | `pantano_trono.jpg` |
| P6 | `pantano_armario.jpg` |
| P7 | `pantano_casa_canaleiro.jpg` |
| P8 | `pantano_deco.jpg` (a placa veio com letras: o miolo foi apagado) |
| P9 | `pantano_tocos.jpg` (os tocos nos lugares altos de 2; as floreiras na M4) |
| R22 | `pantano_rei_death2_tira.png` |
| R23 | `pantano_rei_coroa.png` (duas versões: viva, e seca e rachada) |

## Quando a IA errar (cole na mesma conversa)
- Personagem mudou: `Keep the character exactly as in the attached reference: same proportions, same colors, same weapon.`
- Pés subindo e descendo: `Keep the feet on exactly the same horizontal ground line in every frame.`
- Quadros de tamanhos diferentes: `All frames must be the same size, placed edge to edge, with the character at the same scale.`
- Fundo errado: `The background must be perfectly flat solid magenta #FF00FF, with no shadow, gradient or texture.`
- Ficou com cara de cogumelo fofo: `Less cute: damp, sad and half rotten, like a drowned school. No smiling faces.`
- A tira não sai: peça **um quadro por vez** (`Create only frame 2 of ...`, uma imagem do tamanho de um quadro) e salve
  como `<nome>_02.png`.

## Checklist antes de enviar
1. Fundo magenta liso, sem sombra (ícones e C0: o que o bloco pedir).
2. Inimigos olhando para a **direita**.
3. Mesmo tamanho e mesma linha do chão em todos os quadros.
4. Laranja **só** em golpe que não se apara e no lodo; teal **só** em golpe aparável e eco.
5. Nada de letra de verdade (livros, lousas e placas com linhas ilegíveis).
6. Nome do arquivo como indicado, em `assets/source/pantano/`.
