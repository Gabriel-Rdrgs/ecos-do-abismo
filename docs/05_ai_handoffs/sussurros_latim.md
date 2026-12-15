# Sussurros em latim — os ecos das Ruínas

Os ecos presos no cenário sussurram de tempos em tempos. Eles fazem parte do som ambiente das Ruínas.
O sistema já está pronto (`scripts/systems/ambient_whispers.gd`). Ele está tocando 3 sussurros **provisórios**
(sopros com cor de vogal, sem palavras) até as falas gravadas pelo dev entrarem.

## Como o jogo usa as falas
- Uma fala sorteada toca a cada **9 a 22 s**, nunca a mesma duas vezes seguidas.
- Ela vem de um ponto à **esquerda ou à direita** da câmera, a 250–650 px. Então se ouve de um lado, como alguém no escuro.
- O tom fica um pouco mais grave (0,86–0,98) e o volume é sorteado.
- Toca no bus **Ecos**: abafado (corte em 3,2 kHz) e com eco longo. O próprio jogo põe a reverberação.
- Quando o jogo está pausado, os ecos se calam.
- Ajustes (intervalo, distância, volume, tom) ficam em `@export` no `AmbientWhispers`. O volume geral fica no bus `Ecos` (−6 dB).

## Como gravar
1. Lugar silencioso, celular ou microfone a ~15 cm da boca, levemente de lado (evita o "pá" do sopro).
2. **Cochicho de verdade** (sem voz), devagar, separando bem as sílabas. Grave cada frase 3 vezes com intenções
   diferentes: chamando, lamentando, ameaçando.
3. **Sem efeito nenhum** (nem eco, nem reverb, nem música). O jogo põe o eco. Gravação seca soa melhor no fim.
4. Exporte cada frase num arquivo:
   - **WAV mono, 44,1 ou 48 kHz, 16 bits** (OGG também serve);
   - 1 a 5 s, cortando o silêncio do começo e do fim (deixe ~0,1 s);
   - pico em torno de −3 dB (normalizar), sem estourar.
5. Nomes sem acento nem espaço: `eco_01_memento_nos.wav`, `eco_02_hic_iacemus.wav`…
6. Ponha os arquivos em `assets/audio/ambience/sussurros/` e **apague** os `provisorio_1..3.wav` (com os `.import`).
   Abra o Godot para importar. Pronto: não precisa mexer em código.

## Sugestões de frases (latim, com a tradução)
| Latim | Tradução | Clima |
|---|---|---|
| *Memento nos.* | Lembra-te de nós. | chamado |
| *Hic iacemus.* | Aqui jazemos. | lamento |
| *Lux nos reliquit.* | A luz nos deixou. | lamento |
| *Non sumus nisi echo.* | Não somos senão eco. | lamento |
| *Quis nos audit?* | Quem nos ouve? | chamado |
| *Ubi sunt qui ante nos fuerunt?* | Onde estão os que vieram antes de nós? | lamento |
| *Requiem non invenimus.* | Não encontramos descanso. | lamento |
| *Abyssus abyssum invocat.* | O abismo chama o abismo. | ameaça |
| *Omnia in cinerem.* | Tudo (vira) cinza. | ameaça |
| *Noli descendere.* | Não desças. | aviso |
| *Redi ad lucem.* | Volta para a luz. | aviso |
| *Ecce, ambulat.* | Eis que ele caminha. (sobre o Vagante) | ameaça |
| *Oblivio venit.* | O esquecimento vem. | ameaça |

Dica: 8 a 12 falas já bastam para não soar repetido. Frases curtas (2–4 palavras) funcionam melhor de longe.

## Depois (não feito ainda)
- Sussurros em pontos fixos (perto de estelas e de uma Âncora apagada), além dos aleatórios.
- Trilha sonora própria do chefe (Guardião das Sombras): pedido do dev para depois.
