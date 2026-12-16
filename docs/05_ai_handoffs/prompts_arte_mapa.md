# Prompts de arte — Mapa pintado (Gemini)

> Pedido do dev (16/12/2026): um mapa **bonito e no estilo do jogo**, em duas versões por área:
> - **Mapa cru** (o que o Cartógrafo vende): só o traço a tinta, sem cor, com cara de inacabado.
> - **Mapa completo**: o mesmo desenho, **pintado**. O jogador libera sala por sala: explora a sala e,
>   quando **descansa numa Âncora**, ela fica "passada a limpo" (pintada).
> Mais duas folhas para todas as áreas: a **moldura** (cantos, cartela do título, rosa dos ventos) e os **ícones**.

## Como funciona no jogo (para entender o pedido)
Cada sala do mapa mostra o pedaço da pintura que fica **dentro dela**:

| Estado da sala | O que aparece |
|---|---|
| não visitada, mapa não comprado | nada |
| não visitada, mapa comprado | o pedaço do **mapa cru** (só nas salas que o Cartógrafo percorreu) |
| visitada, ainda sem descansar | o **rascunho** feito pelo jogo (traço fraco) ou o cru, se comprado |
| visitada **e** descansou numa Âncora | o pedaço do **mapa completo** |

Por isso as salas da pintura precisam ficar **exatamente onde estão no molde**. Se a IA entortar um pouco, não tem
problema grave: o jogo desenha por cima o traço exato das paredes; a pintura dá a cor, a textura e os enfeites.

## Os moldes (gerados do jogo)
`assets/source/moldes/mapa_ruinas_molde.png` (2199 × 1237) e `mapa_santuario_molde.png` (2034 × 1143).
Gerados por `tools/map/build_map_molds.gd` a partir das salas de verdade (rode de novo se uma sala mudar).
- **Branco** = papel (fora das salas). **Cinza claro** = o vão da sala (onde se anda).
- **Preto** = paredes. **Cinza escuro** (traços finos) = plataformas.
- Muito papel em volta: é para a moldura, a rosa dos ventos, ilustrações e anotações na margem.

## Passo a passo (por área)
1. Abra um chat novo no Gemini. Cole o **guia de estilo** (abaixo) e mande o **molde** da área com o prompt **M1**.
   Salve como `assets/source/mapa/mapa_<area>_cru.jpg`.
2. **No mesmo chat**, mande de volta a imagem cru que ele fez, com o prompt **M2** (pintar o mesmo desenho: assim as
   linhas ficam iguais). Salve como `assets/source/mapa/mapa_<area>_completo.jpg`.
3. Confira: a imagem tem o **mesmo formato** do molde (mesma proporção) e as salas estão no lugar. Se o Gemini mudou a
   proporção ou mexeu nas salas, peça de novo: "mantenha exatamente o tamanho da imagem e a posição de cada forma".
4. A moldura (M3) e os ícones (M4) são feitos uma vez só, para todas as áreas.

Comece pelo **Santuário** (é a área que estamos terminando).

---

## Guia de estilo (cole antes de cada prompt)
```
Estilo: mapa de cartógrafo desenhado à mão para um jogo 2D metroidvânia sombrio (estilo Hollow Knight / Blasphemous),
tema de ruína, melancolia e espiritualidade corrompida. Papel/pergaminho velho, off-white amarelado, manchado,
com bordas gastas e pequenos rasgos. Desenho a nanquim sépia escuro (marrom-preto), traço firme nas paredes, hachuras
finas para sombra. Paleta: cinzas frios, preto desbotado, off-white envelhecido, dourado gasto, marrom mineral; acentos
raros de teal espectral (eco) e laranja ígneo (Abismo). Nada de fantasia medieval limpa, nada de cores saturadas.
Sem texto legível (só rabiscos que parecem letra). Visão lateral (corte), não vista de cima.
```

## M1 — Mapa cru (o que o Cartógrafo vende)
```
Use a imagem anexa como molde EXATO. Mantenha o tamanho e a proporção da imagem e a posição de cada forma.
Transforme o molde em um mapa desenhado à mão a nanquim sobre pergaminho velho:
- as áreas pretas do molde viram as PAREDES, desenhadas a nanquim com traço firme e um pouco irregular (feito à mão);
- as áreas cinza-claras são os corredores e salas por dentro: deixe-as com a cor do papel, SEM pintura, só com
  algumas hachuras leves perto das paredes;
- os traços cinza-escuros finos viram plataformas (uma linha dupla fina);
- o branco em volta vira o pergaminho, vazio.
Aparência de mapa INACABADO, de quem desenhou com medo: alguns traços de construção a lápis, uma ou outra linha que
para no meio, pequenos borrões de tinta, anotações rabiscadas nas margens (sem texto legível), uma régua desenhada e
marcas de dobra no papel. Nada de cor além do sépia e do papel. Sem moldura decorada, sem rosa dos ventos, sem ícones.
```

## M2 — Mapa completo (pintado)
```
Pinte ESTE MESMO mapa (a imagem anexa), sem mover nem redesenhar nenhuma parede. Mantenha o tamanho da imagem.
- Dentro das salas e corredores: aguada (aquarela) suave, mais escura perto das paredes e mais clara no meio.
  [RUÍNAS: cinza-azulado frio, com um brilho laranja fraco subindo do fundo, perto do Abismo.]
  [SANTUÁRIO: off-white quente e dourado gasto, com um leve brilho teal nos poços que sobem.]
- Paredes: o mesmo nanquim, agora com sombra hachurada por fora.
- Nas margens (no papel vazio, LONGE das salas): pequenas ilustrações a nanquim com aguada, discretas, ligadas à área.
  [RUÍNAS: a cabeça de um Colosso de pedra caído, correntes, arcos quebrados, a borda do Abismo com brilho laranja.]
  [SANTUÁRIO: a torre do sino, uma flor de lótus, o altar da Âncora com a chama, lanternas.]
- Papel mais limpo e "passado a limpo" que no mapa cru, mas ainda velho e manchado.
Sem texto legível. Sem moldura, rosa dos ventos ou ícones (vêm em outra folha).
```
(Apague o colchete da área que não é a sua.)

## M3 — Moldura do mapa (uma vez)
```
Folha de peças decorativas para a tela de mapa de um jogo, sobre fundo magenta liso (#FF00FF), cada peça separada
das outras por bastante espaço, sem sombra no fundo:
1. quatro cantos de moldura (cima-esquerda, cima-direita, baixo-esquerda, baixo-direita), em ferro escurecido e
   dourado gasto, com uma pequena flor de lótus;
2. uma cartela de título vazia (faixa de pergaminho com pontas enroladas), sem texto;
3. uma rosa dos ventos a nanquim e dourado gasto, com a ponta norte em teal suave;
4. um trecho reto de borda de moldura (horizontal), que possa ser repetido lado a lado.
Mesmo estilo do mapa: nanquim sépia, dourado gasto, desgaste.
```

## M4 — Ícones do mapa (uma vez)
```
Folha de ícones pequenos para o mapa de um jogo, sobre fundo magenta liso (#FF00FF), em uma grade de 4 × 3, cada ícone
centrado na sua célula, bem separado, sem sombra no fundo. Estilo: nanquim com um toque de cor, legível em tamanho
pequeno (32 px), silhueta clara:
1. Âncora acesa (pequeno altar com chama teal); 2. Âncora apagada (o mesmo, sem chama, cinza);
3. "você está aqui" (alfinete com cabeça teal brilhante); 4. porta / passagem (arco de pedra);
5. passagem trancada (cadeado de ferro); 6. elevador (plataforma com correntes);
7. alçapão selado (laje com selo de lótus); 8. lápide (pedra com runa);
9. marco de destino (estrela de oito pontas dourada); 10. anotação do Cartógrafo (folhinha de papel dobrada);
11. segredo (olho fechado); 12. mercador (saco de moedas / lanterna).
```

---

## Depois que as imagens chegarem (trabalho do código)
- `process_art.py` corta as folhas M3/M4 e ajusta M1/M2 ao tamanho do molde (o `.json` do molde diz a escala).
- `MapPanel`: recorta a pintura pelo formato de cada sala, conforme a tabela "Como funciona no jogo".
