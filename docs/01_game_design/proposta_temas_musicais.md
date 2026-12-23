# Temas musicais que voltam: proposta (diretrizes HK, 1.23)

**Estado: esperando a aprovação do dev (23/12).** Nada disto está no jogo. Há cinco rascunhos para ouvir (seção 6).

## 1. O que o jogo já tem
- **O tema do Eco já existe.** "Longing in the Nave" (M0) abre com a frase **Lá, Dó, Si, Mi** no violoncelo, duas vezes (0 s e 16 s). É o
  desenho que pedimos (Ré, Fá, Mi, Lá), em outro tom. Hoje só toca nos Extras.
- Os prompts de várias músicas pediam essa frase escondida. Medindo os arquivos, **não a encontrei em nenhuma das outras** (a medida
  falha em música cheia, então pode haver algum traço). O gerador também não obedece ao tom pedido:

| Música | Tom medido | | Música | Tom medido |
|---|---|---|---|---|
| Título, abertura, Ruínas, Vila | Ré menor | | Lapidário | Dó menor |
| Santuário | Sol menor | | Cristal Vivo | Fá sustenido menor / Lá maior |
| Cavernas | Sol sustenido menor | | Carrasco | Mi bemol menor (incerto) |
| Guardião, Pântano | Mi bemol menor | | Vale | Lá menor (incerto) |

**Conclusão:** pedir "a mesma melodia" de novo ao gerador não resolve, e as músicas aprovadas não precisam mudar. Quem faz o tema voltar
é **o jogo**: uma frase curta, gravada sozinha, tocada por cima, já no tom da música daquele lugar.

## 2. Os dois temas
| | Tema do Eco | Tema do Abismo |
|---|---|---|
| Notas | Lá, Dó, Si, **Mi** | Mi, Si, Dó, **Lá** |
| O que é | a frase que já existe | **a mesma frase de trás para a frente**, grave e lenta |
| O que diz | uma pergunta: para no ar, sem resposta | a resposta de baixo: volta para casa e fecha |

Tudo o que cai no Abismo volta como eco. O tema dele é o do Vagante **voltando**. Ninguém precisa perceber; quem perceber entende
que os dois são a mesma voz. Combina com a Sombra do Eco, que já soa como o Vagante invertido.

## 3. Onde cada um aparece
**Eco** (acolhe):
1. **Âncora encontrada pela 1ª vez:** a frase inteira, baixinha. Só na 1ª vez, não em todo descanso.
2. **Chefe principal vencido:** depois do silêncio da morte dele, a frase no instrumento da área.
3. **Último Eco absorvido:** só as **três primeiras notas**. Sempre falta a última. Quando as 16 velas da Liriel estiverem acesas,
   a quarta nota soa.

**Abismo** (chama):
1. **A Sombra do Eco desperta.**
2. **Troca de fase dos chefes que o Abismo tocou** (Guardião e Cristal Vivo), por baixo da música da fase 2.
3. **Fim da Descida (Cavernas 8):** uma vez, ao chegar ao fundo.

**Onde não toca:** em segredos, na Escuta, em combate comum e na tela de morte (ali se ouviria demais e viraria aviso).

## 4. Regras
1. No máximo **uma frase por minuto e meio**; momentos únicos (chefe, Âncora nova) tocam só uma vez por save.
2. A música da área abaixa um pouco durante a frase.
3. A frase sai sempre **no tom da música que está tocando**; sem música, em Lá menor.
4. Um instrumento por área: Ruínas violoncelo, Santuário harpa, Vila alaúde, Cavernas taça de vidro, Pântano clarone, Vale trompa.
   O Abismo é sempre contrabaixo grave.

## 5. O que precisa
- **Código:** uma peça pequena (`EchoTheme`), com o tom de cada música anotado no `AudioManager.MUSIC`.
- **Som:** para começar, **nada**: o violoncelo do M0 serve para os dois temas. Depois, **uma nota longa** de cada instrumento
  (harpa, alaúde, taça de vidro, contrabaixo). Eu monto as frases com ela, e assim as notas saem certas. Prompts na entrega.
- **Músicas novas:** nenhuma.
- **Teste:** cada momento toca a frase certa, no tom certo, respeitando o intervalo.

## 6. Rascunhos para ouvir (enviados no chat)
1. `1_tema_do_eco`: o violoncelo do M0, sem mexer.
2. `2_tema_do_abismo`: as mesmas notas ao contrário, mais graves.
3. `3_eco_sobre_ruinas`: a frase entra aos 6 s, no tom da música.
4. `4_eco_sobre_cavernas`: o mesmo, nas Cavernas.
5. `5_abismo_na_troca_de_fase_do_guardiao`: a troca de fase é aos 10 s; o tema entra aos 7 s, por baixo.

São montagens feitas por código, para julgar a **ideia**. O volume e a emenda se acertam no jogo.

## 7. O que o dev decide
1. Se a frase do M0 é mesmo o tema do Vagante.
2. Se o Abismo usa a mesma frase ao contrário.
3. Os seis momentos.
