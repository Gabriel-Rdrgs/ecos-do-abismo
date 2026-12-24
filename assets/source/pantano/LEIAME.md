# Imagens do Pântano (originais do gerador)

Prompts: `docs/05_ai_handoffs/prompts_arte_pantano.md` (índice) e a pasta `prompts_arte_pantano/` (um arquivo por grupo, só o que falta). Geradas pelo dev no Gemini (assinatura), 23/12.
Salvas aqui a partir das cópias enviadas no chat (2000 px de largura). O agente de código recorta o magenta e liga no jogo.

| Bloco | Arquivo | Situação |
|---|---|---|
| T1 | pantano_terreno_01.png | ✅ chão natural (24/12; a de tijolo foi trocada). 64 peças batem com o molde; as 4 ilhas pequenas saíram arredondadas (77–80%): no processamento do Pântano, aceitar a partir de 0,75, senão faltam as combinações diagonais 0110 e 1001 |
| T2 | pantano_terreno_02.png | ✅ chão natural (24/12): 52 peças valem (chão e parede); os tetos da laje saíram finos de novo (fora; os da T1 bastam) e as faixas dos lados também |
| T3 | pantano_plataformas_01.png | ✅ bate com o molde (só os beirais, a jardineira e o tronco entram; as paredes de tijolo não) |
| T5 | pantano_boca_nevoa.png | ✅ a boca da névoa no chão natural (2000 × 2000; o chão fica mais alto que o pedido: o recorte ajusta) |
| T4 | pantano_especiais_01.png | ✅ (as 6 peças encostadas; o recorte é à mão). A boca da névoa (peça 3) sai num piso de tijolos: troca pela T5 |
| F1 | pantano_fungo_referencia.png | ✅ |
| F2 | pantano_fungo_idle_tira.png | ✅ 4 quadros |
| F3 | pantano_fungo_windup_tira.png | ✅ 2 quadros |
| F4 | pantano_fungo_spit_tira.png | ✅ 3 quadros |
| F5 | pantano_fungo_close_tira.png | ✅ 2 quadros (24/12) |
| F6 | pantano_fungo_hurt_tira.png | ✅ 2 quadros |
| F7 | pantano_fungo_stun_tira.png | ✅ 4 quadros (o balanço do 3–4 saiu fraco: o jogo inclina o sprite) |
| F8 | pantano_fungo_death_tira.png | ✅ 4 quadros |
| A1 | pantano_aluno_referencia.png | ✅ |
| A2 | pantano_aluno_walk_tira.png | ✅ 4 quadros (24/12) |
| A3 | pantano_aluno_taps_tira.png | ✅ 3 quadros (refeita com a adaga, 24/12) |
| A4 | pantano_aluno_thrust_tira.png | ✅ 2 quadros |
| A5 | pantano_aluno_reread_tira.png | ✅ 2 quadros |
| A6 | pantano_aluno_page_tira.png | ✅ 3 quadros |
| A7 | pantano_aluno_hurt_tira.png | ✅ 2 quadros |
| A8 | pantano_aluno_stun_tira.png | ✅ 4 quadros |
| A9 | pantano_aluno_death_tira.png | ✅ 4 quadros |
| S2–S12 | pantano_sapo_*_tira.png | ✅ (24/12) idle, crouch, jump, land, sac, tongue, stuck, offbalance, hurt, stun, death. Na morte, os quadros 3–4 vieram com uma faixa de lodo pintada: o recorte corta na superfície |
| L2, L4–L6 | pantano_folhas_{sleep,fly,dive,tear}_tira.png | ✅ (24/12). O voo saiu com a folha deitada e o mergulho em pé, como asa: o jogo gira o sprite na troca. Falta a L3 (acordando) |
| S1 | pantano_sapo_referencia.png | ✅ (tem uma linha de chão fina desenhada: sai no recorte) |
| L1 | pantano_folhas_referencia.png (+ _b, _c) | ✅ (a escrita lembra palavras de verdade; de longe não se lê) |
| P-1 | pantano_primeira_referencia.png | ✅ (o livro está na mão, não preso ao braço; a régua parece espada) |
| R1 | pantano_rei_referencia.png | ✅ |
