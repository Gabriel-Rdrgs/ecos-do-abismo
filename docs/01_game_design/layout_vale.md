# Layout do Vale dos Colossos Caídos (23/12/2026)

> **Estado (23/12): C1 e C2 jogáveis com arte provisória; as outras cinco, no papel.** Base: `proposta_vale.md`. Inimigos: `inimigos_vale.md`.
> Imagem: `layout_vale.png`. Mapas (1 letra = 1 tile de 32 px): `tools/levels/vale/*.txt`; a legenda está em `gerar_mapas.py`.
> No desenho, o "teto" das salas abertas é só a borda do mapa: no jogo é céu.

## 1. Conferido por script
`python3 tools/levels/vale/conferir_alcance.py` simula pulo, dash, Garra, Passada, Pulo Duplo e Investida:

| Com o quê | Alcança |
|---|---|
| **Dash, Garra e Passada** (1ª visita) | todas as portas, a Âncora, a Âncora escondida, o chefe, o Gorm, o Cálamo, a elite, o Veio, o Fragmento de Memória |
| **Sem usar a Passada** | não se passa da C2 nem da C6: as duas travessias obrigatórias pedem a pegada |
| **Só com Pulo Duplo** | Último Eco 1 (C3) |
| **Só com Investida** | Último Eco 2 (C2) |
| **Só com Impacto** | a Lasca de Eco (C6) e a sala do teste (C5) |
| **Chefe vencido** (pegadas apagadas) | tudo continua aberto, com a Investida |

**Ninguém fica preso:** de cada lugar alcançado há caminho de volta. A única queda sem volta imediata é a da C3 (o fundo do peito), e a saída é o próprio
atalho: subir pela esquerda e soltar a costela.

**Medido no jogo (C1 e C2):** o vão de 10 passa com a esteira (dash de 620 px/s por 0,36 s, até 20 tiles à frente da pegada) e não passa sem ela.
`vale_route_check` faz a rota de ida e volta só com teclas. **Falta medir** a corrida até o chefe. Pela conta são 150 tiles:
~27 s do robô, **~35 s de uma pessoa**, com 1 inimigo no caminho (meta: 20 a 40 s).

## 2. As salas
| Sala | Tiles | Papel |
|---|---|---|
| C1 Pé do Colosso | 72 × 20 | chegada, aula |
| C2 Braço Estendido | 96 × 11 | cruzamento |
| C3 Peito Aberto | 96 × 21 | luta, atalho |
| C4 Leito do Veloz | 64 × 14 | chefe |
| C5 Rosto de Pedra | 48 × 53 | subida, NPCs |
| C6 Ombro | 96 × 21 | travessia, elite |
| C7 Mirante | 72 × 21 | respiro, saída |

### C1 Pé do Colosso
- **Caminho:** entra-se embaixo, à esquerda, vindo do Pântano. Dá-se a volta no pé: os dedos são a escada, a **correia da sandália** é a ponte, e se sai por cima da
  perna, do mesmo lado.
- **A primeira pegada** (col. 22): chão largo, sem buraco, sem pedra e sem inimigo. O gigante passa e o jogador entende sozinho.
- **Primeiro inimigo:** três Gralhas pousadas na correia. Vistas de baixo, antes da luta.
- **Visível e inalcançável:** a boca do ombro, no alto (col. 20). A laje da C6 cai ali e vira escada: o atalho.

### C2 Braço Estendido
- **Caminho:** o jogador dá de cara com a **mão fechada**, do tamanho de uma casa, e sobe pelos dedos. Depois, o primeiro **Carniceiro**, sozinho em chão plano,
  e o **vão de 10**: a primeira travessia que pede a Passada. Há uma pegada de cada lado.
- **Âncora** na dobra do cotovelo (col. 20). As pedras da pegada da direita caem no vão antes de chegar nela.
- **Três Batidas:** vêm de dentro da mão. Respondendo, os dedos do lado da palma se abrem.
- **Saídas:** direita → C1; esquerda → C3; chaminé de pedra lisa → C5.
- **Visível e inalcançável:** o cristal grosso em cima da porta de entrada, com o Último Eco atrás.

### C3 Peito Aberto
- **Caminho, 1ª vez:** anda-se sobre o esterno até ele se partir (vão de 14, largo demais até para a Passada, e sem pegada). Desce-se para dentro do peito: o primeiro
  **Seguidor** à direita, com chão livre para ele correr e bater na parede; o primeiro **Eco de Colosso** à esquerda, repetindo o gesto. Sobe-se
  pelas vigas da parede esquerda e **solta-se a costela** (col. 37), que cai e vira ponte.
- **Depois:** reto por cima até o chefe, com um Carniceiro no caminho.
- **Cálamo** numa costela alta (col. 67), fora do caminho; as folhas dele começam na C2.
- **Veio de Âmbar** no fundo do peito, atrás do Seguidor. É o **Cerco do Vale: as costelas se fecham** (aprovado pelo dev, 24/12). Ao tocar no âmbar,
  a batida lenta dispara e as costelas descem dos dois lados (col. 56–82). Três ondas:
  1. um Carniceiro e duas Gralhas;
  2. um Seguidor e duas Gralhas (ele corre, bate na costela e fica tonto);
  3. um Seguidor e um Carniceiro: a corrida de um atropela o outro.

  Quando acaba, o coração volta ao ritmo lento e as costelas se abrem. **Prêmio:** o Veio e 500 de Eco. Você feriu alguém vivo, e ele se defendeu.
- **A batida:** um som grave a cada ~8 s, só nesta sala. Ninguém explica.
- **Visível e inalcançável:** o Último Eco na costela quebrada, 6 tiles acima.

### C4 Leito do Veloz
- **A porta anuncia:** na antessala, pegadas umas sobre as outras, cada vez mais fundas, todas na mesma direção.
- **Arena:** 52 tiles retos, sem plataformas. Só há o **joelho de pedra** à esquerda e o portão à direita: são as paredes em que ele bate.
- **Durante a luta** não se sobe no joelho (seria um lugar seguro). O degrau dele cai só no fim.
- **Depois:** a Investida na mão dele, no meio da pista; o Fragmento VI em cima do joelho. O caminho de volta já é o primeiro uso da Investida.

### C5 Rosto de Pedra
- **Caminho:** sobe-se pela barba e pelo **andaime do Gorm** até a boca, depois pelo nariz (Garra), pelo olho e pela testa. Quatro descansos na subida.
- **Gorm** na boca (col. 27). Atrás dele, a **garganta**: três pisos rachados, um embaixo do outro, e no fundo um Eco de Colosso. Sai-se por uma porta de um lado só,
  de volta ao pé do andaime. Sem o Impacto não se desce, então ninguém cai lá sem querer.
- **O Titã** abre o olho (col. 31) quando o Veloz para.
- **Âncora escondida:** na testa, a **dobra da orelha** é um buraco de verdade, com pedra lisa para sair. No fundo, uma parede falsa leva ao ouvido.

### C6 Ombro
- **Caminho:** capim alto, um Seguidor, três Gralhas, e o segundo **vão de 10** com a Passada, agora com as pedras rolando junto.
- **O Sedento** fica na cova da clavícula, embaixo, visto pela abertura (col. 24–29) e **fora do caminho**. Dá para fugir pelas vigas. Vencido, deixa a **Sede da
  Lâmina**.
- **A laje** (col. 68): empurra-se, ela cai na C1 e fecha o círculo.
- **Lasca de Eco** sob um piso rachado, logo na entrada: vê-se antes de ter o Impacto.

### C7 Mirante
- Sem inimigos. A música abaixa. No fundo, a Vila, a Torre do Sino e o Pântano.
- **Beiral de baixo:** o **Fragmento de Memória** do outro lado de um vão de 10, com uma pegada só para isso.
- **Saída:** a Ponte Partida, na ponta que se via da Vila. O vão de 14 dela só passa com a Investida.

## 3. Portas
| De | Para |
|---|---|
| Pântano M4, alto da chaminé (porta da direita, entrada `do_vale`) | `vale_01_pe.tscn`, porta esquerda de baixo, entrada `do_pantano` |
| C1 esquerda de cima | C2 direita |
| C2 esquerda / chaminé | C3 direita / C5 embaixo |
| C3 esquerda | C4 direita |
| C5 direita | C6 esquerda |
| C6 direita / laje | C7 esquerda / C1 pelo alto |
| C7 direita | `vila_05_ponte.tscn`, entrada `do_vale` |

Arquivos em `scenes/world/vale/`: `vale_01_pe`, `vale_02_braco`, `vale_03_peito`, `vale_04_leito`, `vale_05_rosto`, `vale_06_ombro`, `vale_07_mirante`.

## 4. Checklist das diretrizes
- [x] 4 inimigos comuns novos, um anuncia o chefe (Seguidor), uma elite fora do caminho.
- [x] Regra própria (a Passada) e perigo próprio (pedra que rola), os dois mostrados antes sem risco.
- [x] Cada inimigo estreia sozinho: Gralhas C1, Carniceiro C2, Seguidor e Eco de Colosso C3 (longe um do outro).
- [x] Âncora a uma sala do chefe, atalho na 1ª passagem, Âncora escondida.
- [x] 2 Últimos Ecos, os dois com habilidade; 1 Lasca de Eco; 1 Veio; 1 Fragmento de Memória.
- [x] Lugares para voltar: C2 (Investida), C3 (Pulo Duplo), C6 (Impacto). Fora: Ponte Partida, Alcova do Colosso, cristal da K4.
- [x] Fechaduras que mostram a chave: cristal, pedra lisa, piso rachado, e os dois anéis do Pulo Duplo na costela da C3.
- [x] Um Cerco fora do caminho obrigatório (C3, o Veio).
- [x] Nada flutua: correia, andaime, costelas e vigas têm apoio.
- [ ] No jogo: números (`difficulty_check`), corrida (`boss_run_check`), descanso seguro (`anchor_safe_check`), pogo na pedra com toda arma (`weapon_pogo_check`).
