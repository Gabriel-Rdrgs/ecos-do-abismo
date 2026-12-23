# Escuta: proposta (diretrizes HK, 1.24)

> **Estado: aprovada pelo dev e no jogo (23/12).** Sussurros provisórios (os dos cristais); prompts em `docs/05_ai_handoffs/prompts_escuta.md`.

## 1. O problema
O jogo já conta história em seis lugares: lápides, cristais que falam, Vestígios (misericórdia), Últimos Ecos, vozes atrás das
portas da Vila e NPCs. Uma habilidade que mostre mais uma frase ao apertar um botão seria texto demais e ficaria perto demais
da ferramenta do HK.

## 2. A ideia: parar
**Não há botão nem habilidade.** Em certos lugares, quem fica **parado por 2 segundos** ouve o que ficou ali. A lápide no fundo da
Fenda já diz isso: "Quem passa depressa não ouve nada."

É o contrário do resto do jogo, que pede reflexo e pressa. E combina com o tema: todo eco precisa de alguém que escute.

## 3. O que se ouve
**Um pedaço de conversa entre duas pessoas**, nunca uma inscrição nem um discurso. É o que separa a Escuta de tudo que já existe: as
lápides foram escritas para alguém ler; estas conversas não eram para nós.

## 4. Como funciona
1. **Perto do lugar** (~3 tiles), a poeira do ar fica mais lenta e levemente teal. É a única pista. Nenhum ícone, nenhum aviso.
2. **Parado 2 s** (no chão, sem atacar): a música abaixa, entra um sussurro e as falas aparecem **em cima do lugar**, uma de cada vez.
3. **Andou, atacou ou apanhou:** a conversa some e a música volta. Pode parar e ouvir de novo.
4. Com um **inimigo vivo por perto** (~8 tiles) não se ouve nada. Não pausa o jogo.
5. O jogo **não ensina e não conta** quantas existem. Sem prêmio de atributo.
6. **Uma por área dá a pista de um segredo** que já existe: escutar também ajuda quem explora.

## 5. As 11 primeiras 
| Área | Onde | Conversa | Pista? |
|---|---|---|---|
| Ruínas, sala 3 | pé da estátua do Colosso | "Está pesado?" / "Está. Continue contando." | |
| Ruínas, sala 7 | rosto de pedra meio enterrado | "Ainda ouve a gente?" / "Só quando vocês param de andar." | |
| Ruínas, sala 2 | patamar embaixo do nicho | "Deixou onde?" / "No alto. A pedra é lisa. Volte com outras mãos." | Lasca de Eco (Garra) |
| Santuário, Praça | pés do Colosso sentado, do lado direito | "Ele está rezando?" / "Está cansado. Senta também." | |
| Santuário, sala 3 | estátua do peregrino | "Falta muito?" / "Falta. Me dá a sua mochila um pouco." | |
| Santuário, sala 4 | elevador parado | "Desce você primeiro." / "Desce você." / "Então a gente desce junto." | |
| Vila, sala 2 | janela da casa da Dália | "Tem alguém lá fora." / "Eu sei. Apaga a luz." | |
| Vila, Capela | banco da nave | "Reza por quem?" / "Não sei mais. Mas ainda venho." | |
| Vila, sala 1 | fim da muralha | "Cadê o vigia?" / "Atrás da parede do fundo. Diz que o turno não acabou." | Último Eco |
| Cavernas, Mina | mesa de corte, depois do Lapidário | "Dói?" / "Não. É isso que me assusta." | |
| Cavernas, sala 8 | perto da parede rachada | "Respira." / "Onde?" / "Atrás da pedra rachada. Lá o ar é outro." | Fôlego Arcano |

As Cavernas têm só duas porque os cristais de lá já falam.

## 6. O que precisa
- **Código:** uma peça nova (`ListeningSpot`), que reaproveita a legenda dos cristais e o abaixar da música dos segredos.
- **Som:** hoje dá para usar o sussurro dos cristais. Depois, 2 sussurros próprios (prompts na entrega).
- **Arte:** nenhuma.
- **Teste:** ouvir parado, cortar ao andar, repetir, e nenhum inimigo por perto de cada lugar.

## 7. Áreas novas
2 ou 3 conversas por área, em chão calmo, e uma delas com a pista de um segredo. No gerador: `listening("<id>", coluna, linha do chão)` e
`data/dialog/escuta_<id>.tres`. Lugar novo entra na lista do `tests/listening_check.gd`.
