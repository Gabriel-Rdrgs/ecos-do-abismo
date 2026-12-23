# Temas musicais que voltam: proposta (diretrizes HK, 1.23)

**Suspensa (dev, 23/12):** as músicas de hoje ficam como estão; música nova só para área nova.

**Estado (23/12): o dev quer temas novos.** Os prompts estão prontos; os momentos (seção 3) ainda esperam aprovação. Nada está no jogo.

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

## 2. Os dois temas (mudou em 23/12: o dev quer temas novos)
O gerador inventa a melodia, o dev escolhe, e o agente copia as notas. Prompts: `docs/05_ai_handoffs/prompts_capa_e_temas.md`.

| | Tema do Eco (TE1 ou TE2) | Tema do Abismo (TA1) |
|---|---|---|
| O que é | uma cantiga de ninar lembrada pela metade | quatro notas muito graves que descem |
| Como termina | **para uma nota antes do fim** | **sempre chega à última nota** |
| O que diz | uma pergunta | a resposta que espera lá embaixo |

O tema do Eco também vira a música da tela inicial. O M0 continua nos Extras.

## 3. Onde cada um aparece
**Eco** (acolhe):
1. **Âncora encontrada pela 1ª vez:** a frase inteira, baixinha. Só na 1ª vez, não em todo descanso.
2. **Chefe principal vencido:** depois do silêncio da morte dele, a frase no instrumento da área.
3. **Último Eco absorvido:** a frase como ela é, **sem a última nota**. Quando as 16 velas da Liriel estiverem acesas, a nota que
   falta soa pela primeira vez.

**Abismo** (chama):
1. **A Sombra do Eco desperta.**
2. **Troca de fase dos chefes que o Abismo tocou** (Guardião e Cristal Vivo), por baixo da música da fase 2.
3. **Fim da Descida (Cavernas 8):** uma vez, ao chegar ao fundo.

**Onde não toca:** em segredos, na Escuta, em combate comum e na tela de morte (ali se ouviria demais e viraria aviso).

## 4. Regras
1. No máximo **uma frase por minuto e meio**; momentos únicos (chefe, Âncora nova) tocam só uma vez por save.
2. A música da área abaixa um pouco durante a frase.
3. A frase sai sempre **no tom da música que está tocando**; sem música, no tom da gravação.
4. Um instrumento por área: Ruínas violoncelo, Santuário harpa, Vila alaúde, Cavernas taça de vidro, Pântano clarone, Vale trompa.
   O Abismo é sempre contrabaixo grave.

## 5. O que precisa
- **Código:** uma peça pequena (`EchoTheme`), com o tom de cada música anotado no `AudioManager.MUSIC`.
- **Som:** a frase recortada das músicas novas. Depois, se for preciso, **uma nota longa** de cada instrumento de área: eu monto a frase
  com ela, e assim as notas saem certas.
- **Músicas novas:** só os dois temas (TE e TA).
- **Teste:** cada momento toca a frase certa, no tom certo, respeitando o intervalo.

## 6. O que o dev decide
1. A melodia de cada tema, entre as versões geradas.
2. Os seis momentos da seção 3.
