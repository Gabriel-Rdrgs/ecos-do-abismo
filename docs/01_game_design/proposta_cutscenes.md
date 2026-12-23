# Cutscenes com peso (22/12)

> **Direção nova (22/12), à espera de aprovação:** `proposta_abertura_sem_texto.md` (planos de cinema, quase sem texto).
> Pedido do dev: "nossas cutscenes são desinteressantes: lore contada com imagens de fundo e uma música, sem sequer efeitos
> sonoros". A **parte 1 está no jogo**. A parte 2 espera imagens e sons. A **parte 3 espera a aprovação do dev**.

## 1. Por que as nossas não pesavam
| Problema | Como era | Regra agora |
|---|---|---|
| Nada soava | 11 quadros na intro, 6 com algum som, metade deles o mesmo sopro | todo quadro tem **som do que está acontecendo nele**, no instante certo, e um fundo do lugar |
| O texto corria | letra a letra, as duas frases emendadas | **uma linha por vez**; a segunda espera o som ou o silêncio |
| Nada reagia | a imagem deslizava do mesmo jeito, triste ou violenta | impacto dá tranco e tremor; respiração não |
| Pintura chapada | um papel que se aproxima | **profundidade**: o que está perto se mexe mais que o fundo; névoa e luz vivas |
| Nunca calava | música do começo ao fim | o fundo **some** antes do que dói ("chamaram o silêncio de paz") |
| O texto chegava antes | a explosão já estava na tela antes do clarão | a imagem **acontece**; a frase vem depois |

## 2. Parte 1: feita (22/12)
- **Intro:** o cinzel dos Colossos, lembranças sendo arrancadas, a oração na catedral, o ar sugado antes da Chama se partir,
  **seis** impactos (um por fragmento), as portas da vila batendo quando os Vagantes passam, o coração no fim.
- **Visão das Ruínas:** o coração acelera até o silêncio, e então o grito. Os Colossos caem numa luz de fim de tarde escura
  (antes caíam em pleno dia claro).
- **Visão das Cavernas:** saíram três artes provisórias coladas sobre as pinturas finais (uma tapava o rosto do Lapidário).
- O texto e as músicas são os mesmos, e os tempos de cada quadro também: a música continua casada com os clarões.

## 3. Parte 2: cenas animadas (pedido do dev, 22/12)
- O formato é o dos inimigos: **cenário vazio + personagem em tira de quadros**, com a câmera andando.
- **Pronta, como modelo:** intro, quadro 8. A pintura dá lugar à rua da Vila: um Vagante passa e as casas se fecham uma a uma.
  Usa só arte que o jogo já tinha.
- Imagens que faltam para as outras, que fazem algo **se mexer** nos quadros principais: `docs/05_ai_handoffs/prompts_arte_cutscenes_v2.md`.
- Treze sons gravados no lugar dos sintetizados: `docs/05_ai_handoffs/prompts_audio.md`, seção Q.

## 4. Parte 3: cenas dentro do jogo (aprovada, 23/12)
No Hollow Knight quase todo o peso vem de cenas **na própria sala**, com os personagens que você acabou de enfrentar. Temos os
bonecos, as salas e a câmera para isso. Proposta, uma por vez:

| Cena | Hoje | Proposta |
|---|---|---|
| **Guardião vencido** ✅ (23/12) | desmoronava e desaparecia aos poucos | silêncio total; ele se ajoelha, encosta a testa na espada e vira pedra, como as estátuas da área |
| **Entrada da visão das Ruínas** ✅ (23/12) | clarão branco | a sala escurece, só o altar aceso; as estátuas do fundo viram a cabeça para o Vagante antes do clarão |
| **Carrasco vencido** ✅ (23/12) | cai e vira cinza | ele solta a corrente, ela arrasta sozinha até parar, e só depois a porta se abre |
| **Cristal Vivo vencido** ✅ (23/12) | visão | os cristais da sala apagam um a um até ficar escuro; a visão nasce do último |
| **Primeira chegada a cada área** ✅ (23/12) | letreiro | a câmera abre devagar para a paisagem por 3 s, com o som da área, antes do letreiro (dá para andar) |

Regras: até 10 s, dá para pular, sem texto, o controle volta no mesmo lugar.
