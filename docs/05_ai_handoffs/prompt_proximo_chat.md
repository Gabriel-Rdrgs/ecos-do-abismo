# Prompt para o próximo chat (16/12/2026): Santuário das Almas

Copie tudo abaixo da linha e cole como primeira mensagem do novo chat.

---

Você vai continuar o desenvolvimento de **Ecos do Abismo** (repositório `gabriel-rdrgs/ecos-do-abismo`, Godot 4.8 + GDScript tipado), um metroidvânia 2D com elementos Souls. Eu sou desenvolvedor **júnior**: explique tudo em português, em passos pequenos, e sempre diga **como testar manualmente** (qual cena abrir, quais teclas/botões apertar, o que deve acontecer).

Pode fazer commit direto na `master` (commit, `git pull --no-rebase origin master`, push). Commits pequenos e claros.

## Antes de qualquer coisa
1. Leia o `CLAUDE.md` inteiro e siga as regras: GDScript tipado, sinais em vez de polling, nós `Timer` em vez de `await create_timer`, scripts pequenos com uma responsabilidade, collision layers fixas, não mexer em `.uid`/`.import`. Teclas mostradas na tela sempre com `ActionPrompt` (troca sozinha para o botão do controle). Ao terminar cada tarefa: marcar o `backlog.md`, registrar no `CHANGELOG.md` e atualizar o `tech_design.md`.
2. Leia, nesta ordem:
   - `docs/04_production/backlog.md` (seção "P0 — Mapa do mundo");
   - `docs/01_game_design/mapa_mundo.md` (o mundo inteiro; a área do Santuário na seção 4; regras de um bom mapa na seção 1);
   - `docs/01_game_design/planejamento_futuro.md` (tudo o que ainda não foi feito, as decisões de 16/12 e as ideias novas);
   - `docs/01_game_design/layout_ruinas_cinzentas.md` (o modelo de documento de layout sala a sala que vamos repetir);
   - `docs/02_technical/tech_design.md` (gerador de níveis, transição entre salas, Âncora, save, lista de testes);
   - GDD seção 3.3 (Santuário) e 2.3 (personagens: Liriel, Elowen, Eco-Sussurrante).
3. Abra o mapa de salas: `docs/01_game_design/mapa_mundo.html` no navegador (aba "Mapa de salas"; clique nas salas S1–S6 para ver as portas e travas). Os dados estão em `tools/map/mapa_mundo.json` (1 unidade = 1 tela = 24 × 13,5 tiles; x para a direita, y para baixo).
4. Rode a suíte de testes antes de mudar qualquer coisa, para ter a linha de base. Cada teste: `godot --headless --path . -s res://tests/<nome>.gd` (imprime `FALHAS: n`). Hoje todos passam.

## Decisões já tomadas (não reabrir)
- As **14 áreas** entram (12–16 h, ~98 salas). O mapa de salas está aprovado, incluindo: Cripta do Limiar (sala 3 das Ruínas) → Galeria da Cripta → atalho de mão única para o Poço da Galeria (sala 6); Fendas do Abismo em dois trechos.
- Combate tem que ser **variado** (o parry não pode ser a resposta para tudo), magias **não são só tiro**, as duas armas novas (Machado do Carrasco, Lâminas Gêmeas) pedem planejamento de arte cuidadoso. Tudo isso está em `planejamento_futuro.md`, **aprovado em 16/12** (menos os itens marcados com ❓). Siga a ordem da seção 7, uma tarefa por vez; os detalhes de cada item (números, layout, arte) você me mostra antes de implementar.
- **Regra dos inimigos:** toda área tem inimigos em que o **parry é útil** e inimigos em que **outras mecânicas são melhores** (esquiva, distância, golpe pesado, pogo, magia). Todo documento de layout de área traz a tabela "inimigo → ritmo → resposta principal" (seção 2 do `planejamento_futuro.md`).
- Regras de design que já defini: nada flutua (pedra, plataforma ou decoração); nada "recortado por um quadrado"; no máximo ~4 correntes por tela; quem cai sempre tem como voltar; cura é rara; itens importantes têm cerimônia; cada beco sem saída tem recompensa; mostrar antes de alcançar (coisas visíveis e inalcançáveis que se pegam depois).

## Medidas que valem para qualquer sala
- Pulo sobe ~3,5 tiles; sem dash cobre no máximo ~6,5 tiles na mesma altura (contando o tempo de coiote); com dash no alto do pulo, ~8.
- Tile de 32 px. Coordenadas do gerador das Ruínas: `fy(r) = 11 + 32r` (topo do chão da linha r), player em pé em `fy(r) - 28`, centro da coluna `32c + 16`.
- As salas das Ruínas são **geradas** por `tools/levels/build_ruinas_v2.gd` a partir de mapas ASCII (`tools/levels/ruinas_v2/*.txt`, legenda no topo do gerador). Não edite cenas geradas à mão. Ao regenerar, ele reescreve todas as salas (e os unique_ids): restaure com `git checkout` as que você não queria mudar.

## A tarefa: Santuário das Almas
O hub do jogo. 6 salas no mapa (posição x, y e tamanho em telas):

| Sala | Nome | Grade (x, y, larg., alt.) | Marcas |
|---|---|---|---|
| S1 | Escada do Peregrino | 53, 16, 1, 4 | — (subida vinda da sala 9 das Ruínas) |
| S2 | Praça da Âncora | 51, 14, 5, 2 | Âncora principal + NPCs |
| S3 | Passagem Oeste | 47, 14, 4, 1 | saída para o Pântano |
| S4 | Fenda Leste | 56, 15, 4, 1 | saída para as Cavernas (Dash) |
| S5 | Torre do Sino | 55, 8, 2, 6 | sobe para a Vila Cerrada; a Fortaleza no alto (Pulo Duplo) |
| S6 | Poço do Elevador | 57, 16, 1, 12 | elevador até a Cidade Afundada (chave da Vila) |

Portas (do JSON): R9→S1 (depois do Guardião), S1–S2, S2–S3, S2–S5, S2–S4, S4–S6 (elevador, chave), S6–U3 (elevador), S5–V1 (Vila), S5–F1 (Pulo Duplo), S4–K1 (Dash), S3–M1 (Pântano), F4→S4 (atalho de volta da Fortaleza, só abre de lá).
Sem inimigos. NPCs chegam com o tempo (por enquanto pode ter só os lugares deles, vazios). Hoje a sala 9 das Ruínas termina numa passagem à direita que leva à tela "Fim da demonstração" (`scripts/world/demo_end.gd`, créditos): **pergunte-me** o que fazer com ela quando o Santuário existir.

Passos (espere minha aprovação entre 1 e 2):
1. **Documento de layout** `docs/01_game_design/layout_santuario.md`, no formato do `layout_ruinas_cinzentas.md`: para cada sala, o objetivo, o que o jogador vê, o caminho, as saídas com as travas, o que é "visível mas inalcançável" (Fortaleza no alto, elevador parado, Fenda Leste se ainda não tiver Dash) e um **desenho ASCII** na legenda do gerador. Diga também que peças novas de código precisam existir (ex.: elevador `MovingPlatform`, portas trancadas por habilidade, transição vertical), quais assets faltam (tileset do Santuário? reaproveitar o das Ruínas?) e proponha os **prompts de arte** se precisar. Mostre e **espere eu aprovar**.
2. Implemente: gerador do Santuário (reaproveitando o das Ruínas o máximo possível, sem quebrar as Ruínas), as salas, as ligações com a sala 9, as portas trancadas mostrando o que falta.
3. Teste de rota de porta a porta do Santuário (como o `ruinas_critical_path_check`), rode a suíte inteira, atualize docs, commit.

Comece lendo os arquivos e rodando a suíte, depois me mostre o documento de layout do Santuário.
