# Proposta: Visão do Pântano — "O Primeiro Edito" (30/12)

> **Estado:** ✅ Aprovada pelo dev (com a frase final *"Quem salta sobre o que pesa, sobe mais alto."*).
> **Onde toca:** na arena do Trono (`pantano_08_trono.tscn`), logo após derrotar o Rei dos Esporos e pegar o **Pulo Duplo** (assim como `visao_ruinas.tres` toca no Dash e `visao_cavernas.tres` toca na Garra).

---

## 1. A ideia central
O que já está espalhado nas lápides e falas do Pântano:
- **Edito do Reitor (M3):** *"Nenhuma página se rasga sem testemunha. Lave as mãos na fonte antes de abrir o caderno, e não olhe para o que ficou na mesa."*
- **Vestígio do Rei dos Esporos:** *"Fui o primeiro a tirar de mim o que não queria lembrar. Os outros copiaram o reitor."*
- **Ivo (M5):** *"O erro novo ainda está na página. Eu não apaguei."*
- **Pós-chefe:** quando o Rei cai, a névoa para e os cogumelos caem das costas dos alunos, que voltam a ler limpos e em paz.

A Visão mostra o momento que originou a podridão da Academia — e o contraste direto com a metáfora da superação:
- O **Reitor** tentou fugir da própria dor arrancando uma memória de si mesmo (ninguém diz qual era). Os alunos o copiaram para não doer também. Mas onde ficou o vazio, o fungo cresceu e passou a respirar por todos.
- O **Eco-Vagante** faz o oposto: ele não apaga o peso — **ele se apoia no ar e salta sobre o que pesa**. Daí nasce o **Pulo Duplo**.

---

## 2. Os 6 planos (~45–50 s, quase sem texto)

| # | O que se vê | O que vive (movimento) | Som |
|---|---|---|---|
| **1** | **A sala de aula viva (antes do fungo):** salão antigo da Academia com luz suave entrando pelas janelas altas; fileiras de alunos sentados de costas; no fundo, o Reitor de pé com o bastão de madeira e um caderno aberto. | Poeira calma nos fachos de luz; o Reitor olha para a página aberta em silêncio. | Silêncio de biblioteca + respiração calma (`VPA1`) |
| **2** | **O gesto do Reitor:** close nas mãos envelhecidas dele arrancando devagar uma página brilhante (um fio pálido de memória que se solta como papel luminoso) e soltando-a no ar. | A página sobe leve como cinza; a sombra cai sobre a mesa dele. | Papel rasgando seco → **silêncio** (`VPA2`) |
| **3** | **Os alunos copiam:** fileiras de alunos repetindo o mesmo gesto, um atrás do outro — folhas brilhantes subindo até o teto escuro enquanto as cabeças deles se curvam, vazias. | Chuva lenta de páginas pálidas subindo; os ombros de todos pesam. | Várias páginas rasgando em coro distante (`VPA3`) |
| **4** | **O vazio se enche:** o Reitor sentado no trono de pedra; no vazio deixado nos ombros e na nuca, brotam os primeiros chapéus de cogumelo e sai a primeira expiração espessa de névoa esverdeada. | Os cogumelos abrem devagar; a névoa cobre a câmera. | Fungo abrindo + primeira expiração funda (`VPA4`) |
| **5** | **O salto sobre o peso:** no escuro, sob a névoa que pesa embaixo, o Eco-Vagante no ar toca uma folha luminosa em queda — e dois anéis pálidos de luz teal se abrem sob seus pés (o emblema do **Pulo Duplo**), impulsionando-o para cima. | Os dois anéis de luz pulsam e ele sobe além da névoa. | Ressonância leve + impulso de ar (`VPA5`) |
| **6** | **Tela escura com os dois anéis se apagando:** frase única no centro: *"Quem salta sobre o que pesa, sobe mais alto."* | Os anéis se desfazem em dois esporos calmos. | Uma batida suave → a arena volta |

---

## 3. Regras de direção
- **Sem música pesada:** assim como na Visão das Cavernas, o impacto vem dos **silêncios** depois do papel rasgando (planos 2 e 3) e do contraste com o impulso leve do plano 5.
- **Ninguém diz o que o Reitor apagou:** a dor continua implícita, para que cada jogador reconheça nela o próprio peso.
- **Conexão visual com o jogo:** o plano 5 mostra explicitamente os **dois anéis de luz sob os pés**, o mesmo símbolo do ícone do Pulo Duplo e do efeito no gameplay.

---

## 4. Assets necessários
Todos os prompts (com Style Guide embutido e referências do GitHub) foram adicionados em [prompts_pantano_faltando.md](file:///home/antigravity/Gabriel-Rdrgs/ecos-do-abismo/docs/05_ai_handoffs/prompts_pantano_faltando.md):
- **5 imagens de partida (`VP1`–`VP5`)** em 16:9 (`1920×1080`) para animar em vídeo (ou usar com parallax/Ken Burns no `CutscenePlayer`);
- **5 prompts de vídeo (`VPV1`–`VPV5`)** curtos (4–6 s cada, uma única ação por plano);
- **5 efeitos sonoros curtos (`VPA1`–`VPA5`)** para o ElevenLabs Sound Effects.
