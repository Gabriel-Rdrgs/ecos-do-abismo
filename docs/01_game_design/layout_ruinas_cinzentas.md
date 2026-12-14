# Layout das Ruínas Cinzentas — RASCUNHO (decisões de 14/12/2026 aplicadas)

> **Status: rascunho jogável montado (14/12/2026)** em `scenes/world/ruinas/` (salas 1–9). Falta jogar de ponta a ponta e ajustar distâncias;
> dash ainda vem liberado desde o início (a trava é o próximo passo), o chefe é um Oco grande provisório e a sala 9 só tem a placa de fim.

Base no GDD 3.2: bioma tutorial da Era dos Colossos, introdução ao Eco, chefe **Guardião das Sombras**,
habilidade **Dash**, primeira visão (falha do Eco Perfeito), saída para o **Santuário das Almas**.

Meta: **10–15 minutos** na primeira vez, **8 salas + arena**, 2 Âncoras, tudo ensinado sem texto longo
(só placas de tecla, como o "[E] Descansar").

## Medidas que guiam o desenho
| Medida | Valor | Em tiles de 32 px |
|---|---|---|
| Altura do player | 64 px | 2 |
| Altura do pulo | ~110 px | 3,5 (degrau seguro: 3) |
| Buraco que dá para pular | 120 px | ~4 |
| Dash (420 px/s × 0,18 s) | ~75 px a mais | buraco com dash: ~6 (só com dash: 5–6) |
| Tela visível (zoom 1,5) | 768 × 432 | 24 × 13,5 |

## Mapa

```
                                   [6] Galeria das Estátuas (vertical)
                                    │      ╲ (desvio alto: memória)
 [1]──[2]──[3]⚓──[4]──[5]──────────┘       [7]⚓──[8]☠ Arena──[9] Visão ──► Santuário
 Despertar   Âncora   Salão               Âncora     Guardião
            do Limiar dos Ocos            do Colosso das Sombras
                  ▲                          │
                  └──── atalho (porta que só abre por dentro, de [7] para [3]) ◄┘
```

## As salas

| # | Sala | O que ensina / acontece | Inimigos | Coletáveis |
|---|---|---|---|---|
| 1 | **Despertar** | O Eco-Vagante acorda. Andar e pular (placas A/D e Espaço). Degrau de 2 tiles, depois 3. Fundo com estátua grande (D2). | — | — |
| 2 | **Escadaria Quebrada** | Buraco de 3 tiles (pular), plataforma atravessável (pular por baixo). Boneco de treino: placa J (atacar) e K (magia). | Dummy | — |
| 3 | **Âncora do Limiar** ⚓ | Primeira Âncora: placa E, despertar, letreiro, menu. Porta trancada à direita = atalho futuro (vem de 7). | — | — |
| 4 | **Salão dos Ocos** | **Encontro guiado** (ver abaixo). Plataforma alta opcional com Veio de Âmbar. | 1 Oco + 2 Ocos | Veio de Âmbar |
| 5 | **Corredor Partido** | Placa Q (Âmbar) logo depois da luta. Buraco largo com KillZone: quem cai perde o eco e aprende a sombra. | 1 Oco perto da borda | — |
| 6 | **Galeria das Estátuas** | Sala vertical: subir por plataformas entre estátuas caídas. Desvio no alto com memória. No topo, a **Estátua do Colosso Veloz**: o player ganha o **Dash** (letreiro + placa Shift). | 2 Ocos em plataformas | **Fragmento de Memória**, **Olhar Faminto** (desvio), **Dash** |
| 7 | **Âncora do Colosso** ⚓ | Segunda Âncora. Abre o **atalho** para a sala 3 (porta que só abre deste lado). Para chegar à arena: um **vão largo que só passa com Dash** (pulo + dash) — o primeiro gate de habilidade. | — | **Fôlego do Colosso** |
| 8 | **Arena do Guardião** ☠ | Chefe. A porta fecha ao entrar e abre ao vencer. A **investida** dele se esquiva com o Dash recém-ganho. Morreu: volta para 7, corrida curta e sem inimigos até a arena. | Guardião das Sombras | — |
| 9 | **Câmara da Visão** | Depois do chefe: a **primeira visão animada** (camadas geradas no Gemini, ver `docs/05_ai_handoffs/prompts_arte_visao.md`). Saída para o Santuário (fim da fatia). | — | **Lança Cristalina** (recompensa) |

A **Coração de Âmbar** fica para o Santuário/próximo bioma.

### Encontro guiado (sala 4)
1. Entrada no alto de uma rampa: o jogador **vê o Oco de longe**, patrulhando de costas, antes de ser visto.
2. Primeiro Oco **sozinho** em chão plano e largo: espaço para errar, ver o **aviso laranja** e
   aprender a esquivar (dash para trás) e bater na **recuperação**.
3. Depois de matar: o eco ganho aparece na HUD (primeiro eco do jogo).
4. Mais à frente, **dois Ocos** espaçados: o segundo só percebe o player quando o primeiro está quase morto.

### Guardião das Sombras (proposta)
Cavaleiro de sombra, maior que o Oco (~1,5×), como se fosse o eco de um guardião dos Colossos.
- **Golpe largo** (aviso longo, igual ao Oco, mas alcance maior).
- **Investida** pela arena (aviso: se agacha e brilha teal; desviar com dash ou pulo).
- Fase 2 (50% de vida): o golpe vira combo de 2 e ele some e reaparece atrás do player uma vez por ciclo.
- Vida pensada para ~2 min numa primeira tentativa com o Vagante Cinzento nível 1–3.

## Decisões (14/12/2026)
1. **Dash**: o player começa **sem** dash e o ganha na sala 6, perto do chefe; a sala 7 tem o gate de dash.
   (Precisa de código: travar o dash até ganhar, e guardar no save.)
2. **Inimigos**: área tutorial — sem inimigo novo. Só o Oco Cinzento, o boneco de treino e o chefe.
3. **Tamanho**: 8 salas + arena, como acima.
4. **Atalho 7 → 3**: aprovado (porta que só abre por dentro).
5. **Visão**: entra agora, animada (prompts em `prompts_arte_visao.md`).

## Ainda em aberto
- **Guardião das Sombras**: a proposta acima (cavaleiro de sombra, golpe largo, investida, fase 2) está valendo até você dizer o contrário.

## Ordem de construção sugerida
1. ~~**Rascunho jogável das 8 salas**~~ (feito) com o tileset que já existe (geometria, portas, Âncoras, Ocos, coletáveis; o chefe pode ser um Oco grande provisório). Jogar de ponta a ponta e ajustar distâncias.
2. Dash como habilidade ganha (trava + save) e o gate da sala 7.
3. Atalho (porta de um lado só, guardada no save).
4. Guardião das Sombras (arte + IA).
5. Visão animada.
6. Passe de arte: fundo em camadas com parallax, névoa, partículas, sujeira na tela.
