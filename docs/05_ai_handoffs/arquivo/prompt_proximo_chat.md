# Prompt para o próximo chat (continuação de 15/12/2026)

Copie tudo abaixo da linha e cole como primeira mensagem do novo chat.

---

Você vai continuar o desenvolvimento de **Ecos do Abismo** (repositório `gabriel-rdrgs/ecos-do-abismo`, Godot 4.8 + GDScript tipado), um metroidvânia 2D com elementos Souls. Eu sou desenvolvedor **júnior**: explique tudo em português, em passos pequenos, e sempre diga **como testar manualmente** (qual cena abrir, quais teclas apertar, o que deve acontecer).

## Antes de qualquer coisa
1. Leia `CLAUDE.md` inteiro e siga as regras (GDScript tipado, sinais em vez de polling, nós Timer, scripts pequenos, collision layers fixas, não mexer em `.uid`/`.import`, ao terminar: marcar `backlog.md`, registrar no `CHANGELOG.md`, atualizar `tech_design.md`).
2. Leia, nesta ordem: `docs/04_production/backlog.md`, `docs/04_production/auditoria_2026-12-14.md` (seção Andamento), `docs/01_game_design/layout_ruinas_cinzentas.md` (layout v2 e "Como as áreas 5–9 ficaram"), `docs/02_technical/tech_design.md` (AudioManager, gerador de níveis, lista de testes) e `docs/05_ai_handoffs/sussurros_latim.md`.
3. O último trabalho está no master (commit "Teste de rota: corrige laço do túnel da Ponte"). Os 14 testes de `tests/` passam com 0 falhas. Rode a suíte antes de mudar qualquer coisa, para ter a linha de base:
   `godot --headless --path . -s res://tests/<nome>.gd` (cada um imprime `FALHAS: n`).

## Regra de ouro: não quebrar nada
- As salas das Ruínas (`scenes/world/ruinas/*.tscn`) são **geradas** por `tools/levels/build_ruinas_v2.gd` a partir dos mapas ASCII `tools/levels/ruinas_v2/0X_*.txt` (legenda no topo do gerador). Mude o mapa/gerador e gere de novo (`godot --headless --path . -s res://tools/levels/build_ruinas_v2.gd`); não edite as cenas à mão.
- Regras de design que eu já defini: nada flutua (pedra, plataforma ou decoração); nada "recortado por um quadrado"; no máximo ~4 correntes por tela; quem cai sempre tem como voltar; cura é rara (um único Veio de Âmbar no nível, na sala 7); itens têm cerimônia ao serem pegos.
- Medidas do pulo (medidas no jogo): pulo sobe ~3,5 tiles; sem dash cobre no máximo ~6,5 tiles na mesma altura (contando o tempo de coiote); com dash no alto do pulo, ~8. Coordenadas: `fy(r) = 11 + 32r` (topo do chão da linha r), player em pé em `fy(r) - 28`, centro da coluna `32c + 16`.
- Decisões de design (visão do jogo) são minhas: **proponha e espere aprovação** antes de implementar algo grande ou que mude a visão.

## Tarefa 1 (urgente): a sala 5 está quebrada — beco sem saída
Diagnóstico já feito: em `tools/levels/ruinas_v2/05_ponte.txt`, a **coluna das colunas 86–87 (linhas −8 a −2) vai do patamar da saída até a rocha do teto** e fecha a passagem. Quem chega pela ponte para no patamar (colunas 80–85) e não alcança a porta da direita (coluna 96, linha −1) nem os beirais do atalho (colunas 88–90). O teste de rota não pegou porque ele **teletransporta** o player para cada pulo em vez de andar a rota inteira.

O que eu quero na sala 5 (e vale como ideia para o nível todo): **dois caminhos**:
- o **principal**, que leva ao objetivo do nível (a sala do chefe);
- um **opcional, um pouco mais difícil**, que leva a uma **recompensa** (algo que valha a pena: um item, um atalho, um segredo de lore).

Passos:
1. Proponha (com um desenho ASCII da sala) como a sala 5 fica com os dois caminhos, sem nada flutuando e com a coluna presa de um jeito que não bloqueie. Espere eu aprovar.
2. Implemente no mapa/gerador e gere de novo.
3. **Crie um teste novo que anda a rota crítica de ponta a ponta**, de porta a porta, em todas as salas das Ruínas (sem teletransporte entre pulos; o dash só depois da sala 6), para que nenhum beco sem saída passe de novo. Faça o mesmo para cada caminho opcional chegar à sua recompensa.
4. Rode a suíte inteira, atualize docs, faça commit pequeno e claro.

## Pendências já anotadas (depois da tarefa 1)
- Conferir as salas 6–9 com o novo teste de rota de ponta a ponta (podem ter o mesmo tipo de problema).
- Sussurros em latim: eu vou gravar; o sistema já toca os arquivos de `assets/audio/ambience/sussurros/` (guia em `docs/05_ai_handoffs/sussurros_latim.md`). Quando eu mandar os áudios, troque os `provisorio_*.wav`.
- Trilha sonora única para o chefe (Guardião das Sombras): proponha a abordagem antes.
- Itens abertos da auditoria: luz teal e estela nos buracos de passagem, acabamento de bordas, corrente de escalada, parallax, ideias de identidade E1–E7.
- Sons ainda são sintetizados (`tools/audio/gen_sfx.py`); o tom pedido é **denso e carregado**, nada limpo ou agudo.

## Tarefa 2: ideias que encantem e sejam inovadoras
Depois da sala 5 consertada, me traga uma **lista curta (5 a 8) de ideias de alto impacto** para quem joga, que sejam realmente novas no gênero e que conversem com o tema (ecos, memória, almas, um abismo que fala). Para cada uma: o que o jogador sente, como funciona na prática, quanto custa implementar (P/M/G) e o que já existe no código que ajuda. **Não implemente nenhuma sem minha aprovação.** Exemplos do tipo de coisa que me interessa (pode melhorar ou substituir):
- Os ecos sussurram em latim e **reagem ao jogador** (calam perto de perigo, ficam mais altos perto de segredos).
- As **mortes do jogador deixam ecos** que repetem o último movimento antes de morrer, como aviso ou pista na próxima tentativa.
- Uma "memória" que, ao ser tocada, **reconstrói por alguns segundos a sala como era antes da ruína** (plataformas que existiam, caminhos que somem quando a memória acaba).
- Um chefe que **aprende** com o jeito que você luta.

Comece lendo os arquivos, rodando a suíte e me mostrando a proposta para a sala 5.
