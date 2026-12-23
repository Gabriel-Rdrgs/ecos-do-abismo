# NPCs que participam — APROVADO (dev, 19/12)

Pedido do dev (19/12): NPCs com interações mais fortes, que não sejam só passivos. Que **lutem junto**, tenham **relação
com os chefes**, sejam **chefe e aliado** ao mesmo tempo, ensinem **técnicas** e **melhorem armas**.

Referência citada: Hollow Knight. Usamos as **categorias** de NPC (rival que vira aliada, companheiro de estrada,
figura cômica, mestres de técnica, ferreiro), **nunca** os personagens, os nomes ou as histórias de lá. Todos os
personagens abaixo são nossos e nascem do tema do jogo (`roteiro_subtexto.md`): **guardar tudo, apagar, integrar,
altos e baixos, companhia e continuar**.

Nada aqui está implementado. Os nomes, os lugares e as falas são sugestões para o dev aprovar, trocar ou cortar.

---

## 0. A ideia central: pedir ajuda é uma mecânica

O tema 5 do roteiro diz: *"o eco só atravessa o abismo porque alguém respondeu do outro lado. Pedir ajuda é a
primeira luz."* Hoje o jogo diz isso só nas falas. A proposta é que ele também **se jogue**:

- **Sineta do Chamado** (proposta). É um sino pequeno que fica na porta de alguns chefes, um eco do sino da Ilma.
  Tocá-la antes da luta chama um aliado. É opcional, não custa nada e não tira recompensa. Pedir ajuda nunca é punido.
- ✅ **Regra do dev (19/12): um NPC por chefe, e só onde existe relação.**
  - A Sineta só existe nos chefes que **têm relação com um NPC**. Nos outros chefes não há sineta.
  - Cada sineta chama **um único NPC, sempre o mesmo**: o que tem a ver com aquele chefe. O jogador não escolhe
    quem vem. A ajuda faz parte da história daquela luta, não é um menu de invocações.
  - Esse NPC só responde se o jogador **o ajudou antes**: a quest dele feita, ou um passo dela. O vínculo vai nos dois
    sentidos (roteiro §0): ele ajudou, agora é ajudado. Sem esse laço, a sineta toca e ninguém vem; a luta segue
    normal, sem punição.
  - Quem entra na luta **por conta própria** (Teo na Arquivista, Brás na Mãe-Mariposa) não usa a sineta: é uma
    decisão do personagem, roteirizada, e também é um NPC só por chefe.
- Um aliado **não morre**. Quando a vida dele acaba, ele **cai e se levanta** depois de alguns segundos, mais
  devagar ("já levanto, já, já levanto"). É a metáfora do jogo: cair faz parte.
- Isso alimenta os **finais** (laços × esquecimento, roteiro §5.1): cada aliado que respondeu ao chamado conta como laço.

Isso dá ao jogo algo próprio, que nasce do tema, em vez de copiar o recurso de alguém.

---

## 1. As categorias

### 1.1 A rival que é chefe e aliada — **Cássia, a Que Voltou Antes** ✅ (dev, 19/12)
- **Quem é:** uma Eco-Vagante que acordou muito antes do jogador e **lembra de tudo**. Decidiu que nenhum outro
  Vagante deve descer: quem desce se perde. Por isso ela barra o caminho. Faz tudo **sozinha** e acha que pedir ajuda
  é fraqueza. Tema: **guardar tudo** e não contar com ninguém, o oposto do que o jogo defende.
- **O arco em três lutas:**
  1. **Teste (Cavernas ✅):** ela bloqueia uma passagem e luta para "ver se você aguenta". Com metade da vida
     ela para, embainha a lâmina e vai embora. Não é vitória nem derrota, só um aviso.
  2. **Duelo de verdade (Cidade Afundada):** uma luta completa, de chefe. Ela é a **duelista do jogo**: o parry é a
     melhor resposta (cumpre a regra de `planejamento_futuro.md` §2.1). No fim ela cai de joelhos. Não morre:
     *"Eu caí. Faz tanto tempo que eu não caía."*
  3. **Aliada (Abismo Ígneo ou Núcleo):** se o jogador falou com ela depois do duelo, ela responde à Sineta no
     Titã das Chamas. É a primeira vez que alguém a ajudou e a primeira vez que ela pediu.
- **Recompensa:** depois do duelo, uma relíquia dela, ou um dos golpes dela como Técnica (ver 1.4).
- **Por que vale a pena:** é a luta com mais personalidade do jogo, e a história dela mostra o tema sem dizer o tema.

### 1.2 O companheiro de estrada — **Cálamo** (já existe) e **Teo, o Escudeiro que Fugiu** (novo)
Dois papéis diferentes:

- **Cálamo, o andarilho que comenta.** O arco longo dele já está no roteiro (§3.8). A proposta acrescenta que ele é
  **encontrado sentado perto das Âncoras** de várias áreas, com uma fala sobre aquele lugar. É lore sem livro.
  Ele não luta. A força dele é aparecer nos lugares certos.
- **Teo, o medroso que luta.** É um escudeiro do Conclave que fugiu de uma batalha e tem vergonha disso. Tema:
  **coragem com medo**.
  - **Encontro (Vila):** escondido num barril, tremendo. *"Eu não fugi. Eu... recuei de vez."*
  - **Aprofundamento (Pântano ou Cavernas):** treinando sozinho, mal. Pede para o jogador assistir, e depois pede
    para ele não assistir.
  - **Virada (Cidade Afundada):** ele entra **sem ser chamado** na luta contra a Arquivista Afogada, apavorado,
    gritando, e segura o chefe por alguns segundos (um atordoamento roteirizado na fase 2).
  - **Desfecho:** ele não fica corajoso. Continua com medo, mas agora conta para alguém. Sobe ao Santuário e vira
    **treinador do boneco** (o jogador pode testar golpes nele, ver 1.5).
  - **Cuidado de roteiro:** ele não morre. O roteiro proíbe a morte como alívio, e um aliado morto em batalha puxaria
    o jogo para o drama barato.

### 1.3 A figura cômica — **Brás, o Invicto**
- **Quem é:** um Vagante que jura que **nunca caiu**. Fala alto, dá conselhos errados, chama todo inimigo de
  "um desafio à minha altura". Tema: **continuar**, pelo avesso. Ele nega o cair, e o jogo inteiro diz que cair faz
  parte.
- **Como aparece:** sempre em apuros. Preso numa teia na Cavernas, pendurado numa beirada na Vila, cercado de
  Mariposas. O jogador salva; ele diz que "estava só descansando a estratégia".
- **Os Preceitos de Brás:** a cada salvamento ele dita uma regra ("Preceito 4: quem olha para trás vê o próprio
  passado. Por isso eu ando de costas."). Vira um item de lore cômico no inventário.
- **A virada (decisão do dev, 19/12): Brás torna verdade o que diz.** Num momento sério do jogo, ele percebe que
  não dá para viver só da própria história contada. Deixa de contar a lenda e decide **ser** ela: entra numa luta de
  chefe para ajudar o Vagante.
  - **O gatilho ✅:** o jogador o encontra na porta do chefe, sozinho e sem plateia, depois de ouvir alguém
    rir dele (ou de o Vagante salvá-lo pela última vez). Pela primeira vez, ele não tem preceito nenhum para dizer.
    *"Todo mundo sabe que é mentira. Eu também sei. Então só sobra um jeito de ela ser verdade."*
  - **O chefe ✅: a Mãe-Mariposa (Ninhal de Cinza).** Brás passou o jogo cercado de Mariposas e se gabando de
    ter vencido "a mãe de todas elas". Agora ele vai até ela de verdade. Ele não é chamado pela Sineta: **chega
    sozinho**, no meio da luta, porque foi decisão dele.
  - **Na luta:** ele é fraco e assustado, mas fiel ao jeito dele. Grita os preceitos como gritos de guerra e puxa a
    atenção do chefe (o chefe às vezes mira nele, o que dá folga ao jogador). Ele **cai** durante a luta, e levanta.
  - **O sentido:** "invicto" muda de significado. Não é quem nunca caiu, é quem levanta (o tema 6, continuar).
    *"Caí três vezes. Levantei três. Pela conta nova, continuo invicto."*
  - **Depois:** ele volta a ser engraçado, mas os preceitos novos já não são mentira. O último entra no inventário:
    *"Preceito final: invicto é quem levanta. Esse eu testei."*
  - **Cuidado de roteiro:** ele não morre nem some depois da luta.
- **Por que vale a pena:** o jogo é pesado. Uma figura cômica dá respiro, e o desfecho dele ainda serve ao tema.

### 1.4 Os mestres das Técnicas — **Mestra Isolda** e **Gorm, o Quebra-Pedra**
As Técnicas (leve e pesado carregados) já estão aprovadas em `combate_v2.md` §4 e §6, mas ainda não estão
implementadas. A proposta é que elas sejam **ensinadas por gente**, não achadas num baú.

✅ **Decisões do dev (19/12):** os dois mestres ficam **mais para a frente no jogo** (não nas Ruínas, nem na Vila ou
nas Cavernas); a técnica combinada **entra, opcional**; cada mestre ensina com um **teste curto na sala**, sem custo
de Eco.

| Técnica | Mestre | Onde ✅ | O teste para aprender |
|---|---|---|---|
| **Estocada** (segurar J) | **Mestra Isolda**, ex-instrutora de esgrima do Conclave, que largou a ordem quando mandaram queimar o primeiro livro | **Fortaleza da Lótus**, no pátio de treino abandonado (ou na Biblioteca Queimada, perto do atalho para o Santuário). Ela voltou ao lugar de onde fugiu, mas não entra na Fortaleza | atravessar 3 vãos curtos usando a Estocada, sem tocar no chão (ela ensina no caminho) |
| **Impacto** (segurar L) | **Gorm, o Quebra-Pedra**, um entalhador da era dos Colossos que quebra pedra para achar os rostos deles | **Vale dos Colossos Caídos**, trabalhando no rosto de um Colosso deitado | quebrar 3 pisos rachados e atordoar um inimigo de pedra com o Impacto |

Consequência: as Técnicas chegam **depois** do Pulo Duplo (a Fortaleza pede o Pulo Duplo) e da Garra (o Vale pede a
Garra). O meio do jogo é jogado com espada, pesado, pogo e parry; as Técnicas aprofundam um combate que o jogador já
domina. As salas de teste entram junto com essas áreas.

- **O laço entre os dois:** Isolda e Gorm se conheceram e **pararam de se falar** depois de uma briga que nenhum dos
  dois lembra direito. Cada um pede ao jogador para levar um recado ao outro, sem admitir que sente falta. Quando o
  jogador aprende as duas técnicas e leva os dois recados, ganha uma **terceira técnica opcional, combinada**
  (proposta: Estocada seguida de Impacto no fim, um golpe de misericórdia que fecha a postura). Tema: **companhia**,
  e quem guarda o silêncio também perde.
- **Custo:** o teste, não Eco. Aprender não deve competir com subir de nível.

### 1.5 O ferreiro — **Marta, a Afinadora** ✅ (dev, 19/12)
- **O problema de lore:** a espada do Vagante é **espectral** (planejamento_futuro §3.3: o eco "aprende a forma" da
  arma). Um ferreiro de metal não faz sentido.
- **A solução:** Marta não forja, ela **afina** o eco da arma. É uma ex-Lapidária dos Oráculos (os que cortavam
  memórias nas Cavernas) que hoje faz o contrário: **emenda o que quebrou**. Tema: **integrar**. A arma fica mais
  forte com as rachaduras preenchidas, não apagadas.
- **A forja (dev, 23/12):** ela tem oficina de verdade: fornalha com brasa de **âmbar**, bigorna de **cristal** e um martelo que se
  ouve de longe. Continua sem moldar metal: aquece e bate para o eco da arma assentar. No jogo desde 23/12; a fornalha da Praça fica fria até ela chegar.
- **Aparência (dev, 23/12: mais jovem e única):** uns trinta anos, alta e esguia. O **braço direito é de cristal**, quebrado e remontado
  com as rachaduras preenchidas de ouro gasto; nas costas, um **manto de lascas**, as sobras do que ela cortou.
- **Onde:** encontrada na Mina dos Lapidários (Cavernas, perto do K2), presa a uma culpa de ofício. Depois da quest
  dela, sobe ao Santuário e ocupa um lugar no hub.
- **Mecânica:** cada arma tem **níveis de afinação** (+1 a +5). Cada nível pede **Lascas de Eco** (um material
  novo, espalhado pelo mundo em lugares de backtracking: o motivo de voltar a áreas velhas) e algum Eco. Cada nível
  sobe o dano base da arma; o +5 pede uma **Lasca Pura** que só sai de chefes opcionais.
- **Quest:** ela pede uma ferramenta antiga dela, deixada num lugar que só se alcança com a Garra.
- **Feito (23/12):** aparece na K2 depois do Lapidário; a ferramenta é o **Diapasão de Cristal**, no alto da K3. +10% de dano base por nível.
  Preço (dev, 23/12: caro): 1 / 2 / 3 / 4 Lascas e a Pura no +5; Eco 600 / 1500 / 2600 / 4200 / 6500 (uma área rende ~900 em
  inimigos comuns). Uma arma inteira pede 10 Lascas e 1 Pura. Hoje o mundo tem **3 Lascas, uma por área** (Ruínas 02, Vila 03,
  Cavernas K1), no máximo uma arma +2 e nenhuma Pura. **Área nova:** 1 ou 2 Lascas, longe umas das outras e em
  lugares de volta; a **Lasca Pura só no fim do jogo** (dev, 23/12), em chefe
  opcional das últimas áreas (Abismo Ígneo em diante; a Fortaleza ainda é cedo, porque pode ser a 3ª área).

### 1.6 Os chefes com relação a NPCs
Os chefes deixam de ser só monstros quando alguém os conhecia:

| Chefe | Quem conhecia | O que muda |
|---|---|---|
| **Carrasco** (Vila, porão) | **Dália** | ele guardava o porão onde o filho dela foi levado. Depois da luta, um objeto do porão abre um passo do arco dela |
| **Arquivista Afogada** (Cidade) | **Elowen** | foi a mestra da Elowen. Antes da luta, Elowen pede: "Se ela ainda lembrar de mim, diga que eu errei." Depois, a fala dela muda |
| **Senhor da Lótus** (Fortaleza) | **Liriel** | o superior dela, que mandou queimar. Se o arco da Liriel está adiantado, ela **responde à Sineta** e, na fase 2, reza: ela não ataca, só cura o jogador uma vez (um rito de verdade, não um apagar) |
| **Mãe-Mariposa** (Ninhal) | **Brás** | ele entra na luta por conta própria, sem a Sineta (1.3) |
| **Titã das Chamas** (Abismo) | **Cássia** | aliada pela Sineta (1.1) |
| **Eco Primordial** (Núcleo) | **todos os laços** | **sem sineta.** Ninguém luta junto. Os laços aparecem só como **vozes/ecos** num momento da fase final: quanto mais laços, mais vozes. É a imagem do tema 5 ✅ (dev, 19/12: mantém as vozes, a única exceção à regra de um NPC por chefe) |

### 1.7 Outras categorias (menores, para o futuro)
- **O Escrivão de Ecos** (bestiário): anota cada inimigo vencido. Com X abates, revela a fraqueza dele (parry, pogo,
  magia). Recompensa por completar uma área. Ensina o jogo sem tutorial.
- **A Colecionadora de Restos**: compra objetos estranhos achados no mundo (bugigangas que hoje não existem) por Eco.
  Uma economia de exploração.
- **O Vagante Deitado** (já no roteiro §3.6): reforça o "sentar ao lado" como interação sem falas.
- **Arena dos Provados** (desafio opcional): ondas de inimigos por Lascas Puras. Pode ser o lugar do Brás.

---

## 2. O que cada coisa pede de código

| Sistema | O que é | Pede | Tamanho |
|---|---|---|---|
| **Técnicas** | segurar J / L para carregar | input de segurar no player, flags no GameManager, a animação de carga, sala de teste do mestre | médio (já estava previsto) |
| **Afinação de armas** | níveis +1..+5 | `WeaponData` ganha nível, `CombatCalculator` aplica o bônus, item Lasca de Eco, tela da Marta | médio |
| **NPC em vários lugares** | o mesmo NPC muda de sala conforme o jogo | uma tabela "onde está X agora" lida pelo `NpcSpot` (já existe), fases no `NpcTalks` / `TalkPhase` (já existem) | pequeno |
| **Aliado em combate** | NPC que luta junto | uma cena `ally` com IA simples. A AttackArea usa a **Layer 2 / Mask 8** (a mesma do ataque do player, então acerta a HurtBox do inimigo). A HurtBox usa a **Layer 4** (os ataques inimigos já acertam). Dano pelo `CombatCalculator`. Cai e levanta, não morre | grande |
| **Sineta do Chamado** | chama o aliado | um objeto interativo na porta do chefe, com **um** NPC fixo no Inspector (`ally_id`) e a flag de laço que ele exige | pequeno (depois do aliado) |
| **NPC-chefe que não morre** | Cássia | o chefe termina em "render-se" (flag), não em morte, e o NPC aparece em outro lugar | médio (usa o sistema de chefe atual) |

Nenhuma layer nova: o aliado reusa as layers 2 e 4. Isso fica registrado no `tech_design.md` quando for feito.

---

## 3. Ordem sugerida (do mais barato ao mais caro)

1. **Técnicas + mestres.** O código das Técnicas (segurar J / L) pode ser feito e testado antes, numa sala de teste;
   os mestres entram com a Fortaleza e o Vale.
2. **Marta e a afinação.** Dá motivo de backtracking e uma economia que ainda falta (o Eco hoje serve para subir de
   nível e para as lojas).
3. **Brás.** As aparições cômicas são baratas (só falas e lugares). A luta da Mãe-Mariposa reusa o aliado
   roteirizado do Teo (item 4), então vem depois dele.
4. **O aliado em combate, primeiro o Teo** na Arquivista (uma entrada roteirizada é mais simples que uma IA completa).
5. **A Sineta e Cássia.** O sistema mais caro, e o mais marcante.

---

## 4. Decisões para o dev

1. **Sineta do Chamado**: ✅ regra (dev, 19/12): um NPC fixo por chefe, só nos chefes com relação. Falta aprovar a
   sineta em si e a lista de chefes com sineta: **Senhor da Lótus → Liriel** e **Titã das Chamas → Cássia**.
2. ✅ **Cássia** (dev, 19/12): aprovada. Teste nas **Cavernas** → duelo na Cidade Afundada → aliada pela Sineta no Titã.
3. ✅ **Teo** (dev, 19/12): aprovado como está. É o primeiro aliado roteirizado a ser feito.
4. ✅ **Brás** (dev, 19/12): figura cômica que, num momento sério, decide tornar verdade a própria lenda e ajuda
   contra um chefe. Chefe: **Mãe-Mariposa** ✅; gatilho: sozinho na porta do chefe, sem plateia ✅.
5. ✅ **Mestres das Técnicas** (dev, 19/12): mais para a frente no jogo (proposta: Isolda na Fortaleza da Lótus,
   Gorm no Vale dos Colossos), teste curto na sala, técnica combinada opcional. Lugares confirmados.
6. ✅ **Marta, a Afinadora** (dev, 19/12): aprovada como está (+1..+5, Lascas de Eco + Eco, Lasca Pura no +5);
   encontrada nas Cavernas (Mina dos Lapidários), depois sobe ao Santuário.
7. ✅ **Relações chefe ↔ NPC** (dev, 19/12): as três aprovadas (Carrasco ↔ Dália, Arquivista ↔ Elowen, Senhor da
   Lótus ↔ Liriel). Na Dália, a fase dela que pede `carrasco_vencido` já existe (`data/talks/dalia.tres`); falta
   a fala ligar o porão ao filho.
8. **Ordem** da seção 3.
