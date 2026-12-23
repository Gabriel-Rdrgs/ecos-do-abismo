# Roteiro — Cutscenes das Ruínas Cinzentas

Status: **2ª versão do texto** (15/12/2026): mais poética, tensa e melancólica, a pedido do dev. O texto já está no jogo
(`data/cutscenes/*.tres`); mude ali ou peça a mudança e eu atualizo os dois.

Fluxo do nível 1:

```
Título → "Novo jogo" → INTRO (imagens + texto, ~80 s, dá para pular)
       → Sala 0 "Leito de Cinzas": o Eco-Vagante se forma das cinzas e se levanta
       → Salas 1–8 → Chefe → Sala 9: VISÃO (a memória do Colosso, ~40 s) → Dash
```

> Som, silêncio e impacto de cada quadro: `proposta_cutscenes.md` e `tools/cutscene/direct_cutscenes.gd`.

## Como as cutscenes funcionam (para escrever e ajustar)
- Não é vídeo: cada **quadro** é uma pintura (ou camadas) que o Godot anima. A câmera se aproxima ou
  desliza devagar (efeito Ken Burns). Há partículas (brasas, cinza, ecos teal), névoa, vinheta,
  clarões, tremor e trocas de cor.
- O texto entra uma linha por vez embaixo da imagem (22/12). **J / Espaço / E**: se falta alguma linha, mostra
  todas; se já estão todas, passa ao próximo quadro. **Segurar Esc / Start**: pula tudo.
- Sem a arte, o quadro usa uma arte do jogo como substituta. Em modo de teste, um aviso pequeno no canto
  diz qual arquivo falta.
- O narrador não tem nome nem rosto. Pode ser o próprio Abismo, ou o Eco-Sussurrante (GDD 2.3).
  É ambíguo de propósito.

---

## 1. INTRO — "O que o Abismo lembra"

O mundo em cinco eras, contado depressa, como uma memória que volta em pedaços. Cada era tem sua cor:
**teal e ouro** (Colossos), **azul-cristal** (Oráculos), **branco-dourado** (Conclave),
**branco e laranja** (Estilhaçamento), **cinza e teal** (presente).

| # | Imagem | Efeito | Texto |
|---|---|---|---|
| 1 | `intro_01_ecos` — um abismo escuro sem fundo; milhares de luzinhas teal caindo devagar | sobe do preto; a câmera desce; ecos caindo | *Houve um tempo em que nada se perdia.*<br>*Toda vida, ao se apagar, deixava um eco, e os ecos caíam no escuro como neve que nunca toca o chão.* |
| 2 | `intro_02_colossos` — Colossos vivos, de manto, cavando degraus colossais na rocha; ecos em volta das mãos | aproxima devagar; ecos subindo | *Os Colossos ouviam cada eco cair, e choravam por eles como por irmãos.*<br>*Com mãos de pedra cavaram-lhes um leito no fundo do mundo: o Abismo.* |
| 3 | `intro_03_eco_perfeito` — quatro mãos gigantes em volta de um coração de luz rachado | aproxima; a luz pulsa; tremor leve no fim | *Guardar não lhes bastou. Sonharam um coração capaz de lembrar por todos.*<br>*Ele lembrou. E os Colossos nunca mais se ergueram.* |
| 4 | `intro_04_oraculos` — cripta de cristal; oráculos encapuzados puxam um fio de luz da testa de alguém adormecido | desliza para a direita; cor fria | *Sobre os ossos dos gigantes vieram os Oráculos, de mãos frias e vozes mansas.*<br>*Arrancavam lembranças como quem arranca espinhos. Apagaram guerras, apagaram nomes, e chamaram o silêncio de paz.* |
| 5 | `intro_05_chama_branca` — catedral branco-dourada; a Grande Chama Branca no altar; cinzas de livros subindo; o selo de lótus sobre uma fenda | sobe devagar; centelhas brancas | *Então o Conclave da Lótus Branca ergueu a Grande Chama Branca.*<br>*O que ela julgava impuro virava cinza. Selaram o Abismo, e o mundo aprendeu a lembrar só o que lhe era permitido.* |
| 6 | `intro_06_estilhacamento` — a Chama explode em seis estilhaços que riscam o céu | **clarão branco + tremor** na palavra "partiu"; a cor vai para laranja | *Mas quiseram mais. Quiseram reescrever o próprio mundo.*<br>*No meio do rito, a Chama se partiu: seis fragmentos, seis feridas acesas na carne da terra.* |
| 7 | `intro_07_presente` — as Ruínas hoje: estátuas encapuzadas, estandartes de lótus rasgados, um fragmento queimando no horizonte | desliza devagar; cinza caindo | *Desde então, nada morre por inteiro.*<br>*Das fendas do Abismo sobem almas remendadas, costuradas com o que restou de outras vidas.* |
| 8 | `intro_08_vagantes` — vultos encapuzados saindo de uma fenda com brilho teal; ao longe, a luz de uma vila fechada | aproxima; brasas | *Os vivos as chamam de Eco-Vagantes.*<br>*Fecham as portas quando elas passam, e rezam para não serem lembrados.* |
| 9 | `intro_09_voce` — uma única brasa teal subindo sozinha pelo escuro, rumo a uma fresta de luz | a câmera sobe com ela; ecos se juntando | *Você é um deles.*<br>*Sem nome. Sem rosto. Uma brasa de memória alheia que, por alguma razão, se recusa a apagar.* |
| 10 | (sem imagem: preto) | ecos girando para o centro | **O mundo esqueceu quase tudo.**<br>**O Abismo, não.** (centralizado) |
| 11 | (preto) | um pulso de luz teal; som de coração | **Desperte.** (centralizado) → sala 0 |

### Por que esse texto
- Apresenta as quatro eras do GDD (2.2) sem nomear tudo: Colossos, Oráculos, Conclave, Estilhaçamento.
  Os nomes que o jogador **vai ouvir de novo** aparecem: Abismo, Eco, Chama Branca, Lótus Branca,
  Eco-Vagante.
- O Eco Perfeito só é **insinuado** ("um ser que lembrasse de tudo"). Quem mostra o que aconteceu é a
  **visão da sala 9**, que paga essa promessa.
- Cada era repete o erro da anterior com outro nome (guardar → apagar → queimar → reescrever). É o tema
  central: "o que é um mundo sem memória?".
- O fim fala com o jogador em segunda pessoa e termina numa ordem curta ("Desperte"), que vira a
  primeira ação do jogo: a sala 0 começa com o corpo se formando.

---

## 2. SALA 0 — "Leito de Cinzas"

Uma caverna sob as Ruínas, à beira do Abismo. À esquerda, a fenda de onde as almas sobem (fogo
abissal lá embaixo); um facho de luz desce de uma rachadura no teto à direita, chamando para cima.

**O despertar (~8 s, botão de pular apressa):**
1. Tela preta. Batidas de coração. A tela clareia devagar: um monte de cinza no chão.
2. Ecos teal vêm de longe e entram na cinza.
3. **Clarão teal**: o corpo se forma de uma vez (tremor leve).
4. O Eco-Vagante caído de bruços → se apoia nas mãos → fica de joelhos e respira.
5. Levanta. O controle volta. No alto da tela: **RUÍNAS CINZENTAS**.

Hoje a animação usa os quadros da morte **ao contrário** (cinza → brasa → corpo), que já contam isso
bem. A arte própria (`ecovagante_despertar_tira`) está nos prompts.

---

## 3. VISÃO — "A corrida do Veloz" (sala 9)

Toca depois que o jogador pega o Dash, e conta de onde ele veio. História, planos e decisões em `proposta_visao_ruinas.md`.
Quase sem palavras; só no fim:
- sobre a palma vazia: *Somos a pedra onde você pisa, / o pó que você respira.*
- no preto: *Lembre-se de nós, Eco. / Mas nunca lembre de tudo.*

A visão antiga (seis quadros narrados, do vale ao grito) está no histórico do Git; o grito agora é contado pela abertura.

### Por que esse texto
- "Somos a pedra onde você pisa" amarra a visão ao level: as estátuas e os colossos enterrados que o
  jogador atravessou **são** eles.
- "Mas nunca lembre de tudo" ecoa a Última Estela da mesma sala ("Se tudo for lembrado, o mundo pesa
  demais...") e prepara a escolha dos finais (Chama Restaurada × Abismo Desencadeado × Eco Silencioso):
  o próprio jogador está virando "um ser que lembra de tudo".
- A visão não explica quem criou o Abismo nem o que é a Chama Branca: isso já ficou na intro.
