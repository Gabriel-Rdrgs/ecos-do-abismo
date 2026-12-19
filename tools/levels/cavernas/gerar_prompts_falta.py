# Junta num documento só os prompts das imagens das Cavernas que ainda não chegaram:
#   python3 tools/levels/cavernas/gerar_prompts_falta.py  →  docs/05_ai_handoffs/prompts_arte_cavernas_falta.md
# (o texto vem dos três documentos de prompts; atualize a lista quando chegar mais arte)
import re
D='docs/05_ai_handoffs/'
def secs(name):
    t=open(D+name).read()
    parts=re.split(r'(?m)^(?=### )',t)
    return {re.match(r'### (\S+)',p).group(1):p.split('\n## ')[0].rstrip().rstrip('-').rstrip()+'\n' for p in parts[1:]}
cen=secs('prompts_arte_cavernas_cenario.md'); ini=secs('prompts_arte_cavernas_inimigos.md'); lam=secs('prompts_arte_laminas.md')
inim_txt=open(D+'prompts_arte_cavernas_inimigos.md').read()
chars=re.split(r'(?m)^(?=## \d)',inim_txt)[1:]
out=['''# Cavernas de Cristal — o que falta gerar (18/12)

Só os prompts das imagens que **ainda não chegaram**, copiados dos três documentos de prompts (o texto é o mesmo).
Já chegou e está no jogo (ou salvo): T0, T1, T3, T4, as 6 camadas do fundo, D1–D10, I1, I2, V1–V3 e as duas amostras
de rocha.

**Como usar:** um prompt = uma imagem. Copie o bloco inteiro e cole. Se o gerador errar o tamanho, o número de
quadros ou a forma, gere de novo numa conversa nova. Salve em `assets/source/cavernas/` com o nome indicado e me
mande: cada imagem entra sozinha, e o que faltar continua com o desenho provisório.

## Lista (marque conforme for gerando)

| Prioridade | O quê | Quantas imagens |
|---|---|---|
| 1 | Inimigos comuns: Golem de Cristal, Eco Retido, Prisma Vigia (referência + tiras) | 11 + 8 + 7 |
| 2 | Lapidário (mini-chefe da Mina) | 17 |
| 3 | Cristal Vivo (chefe): a mão, o corpo e o núcleo | 5 + 6 |
| 4 | Lâminas Gêmeas: referência, ícone e as lâminas no túmulo | 3 |
| 5 | V4, o último quadro da visão | 1 |
| opcional | T2, variações do terreno (mais variedade no chão, teto e paredes) | 1 |
| depois da Vila | O Eco-Vagante com as lâminas (B1–B10): espere eu avisar | — |

---

## 1. Inimigos e chefes

**Ordem para cada personagem:** primeiro a **referência** (uma imagem parada, que fixa o visual); em cada tira,
**anexe a referência** e, a partir da 2ª, uma tira já aprovada do mesmo personagem (para manter a escala).

**Regras comuns:** teal = golpe **aparável**; laranja = golpe **não aparável**; fundo magenta liso (#FF00FF); quadros
de 512 × 512 sem espaço entre eles; pés sempre na mesma linha de chão; nada de efeito desenhado (faíscas, rastros,
estrelas): o jogo desenha os efeitos.

''']
for c in chars:
    c=c.rstrip()
    c=re.sub(r'(?m)^### (\d+\.\d+) ',r'#### \1 ',c)    # cada tira vira ####
    c=re.sub(r'(?m)^## \d+\. ',r'### ',c)            # personagem vira ###
    c=c.replace('### 1.','### ',1) if False else c
    out.append(c.rstrip('-').rstrip()+'\n\n')
out.append('---\n\n## 2. Lâminas Gêmeas (a arma)\n\nComece pela A1: as outras duas anexam ela.\n\n')
for k in ('A1','A2','A3'): out.append(lam[k].replace('### ','#### ',1)+'\n')
out.append('---\n\n## 3. Visão: o último quadro\n\nAnexe os quadros 1 a 3 (`assets/source/cavernas/visao_cavernas_1_bancadas.jpg`, `_2_pedra`, `_3_crescendo`) para manter o estilo.\n\n')
out.append(cen['V4'].replace('### ','#### ',1)+'\n')
out.append('---\n\n## 4. Opcional: T2, variações do terreno\n\n')
out.append(cen['T2'].replace('### ','#### ',1)+'\n')
out.append('''**Dica (aprendida no T1):** se a IA desenhar uma cena nova em vez de pintar o molde, use o modo de **editar imagem**
sobre o próprio molde e confira lado a lado antes de salvar. Peças que não batem com o molde eu descarto; o resto entra.
''')
open(D+'prompts_arte_cavernas_falta.md','w').write(''.join(out))
F=D+'prompts_arte_cavernas_falta.md'; t=open(F).read()
t=t.replace("A partir do 2º, anexe o 1º (mesmo estilo).\n\n","")
t=t.replace("Anexe, nesta ordem: 1) `molde_cavernas_terreno_02.png` 2) `cavernas_material_amostra.png` 3) `cavernas_terreno_01.png` (já aprovado).",
 "Anexe, nesta ordem: 1) `assets/source/moldes/cavernas/molde_cavernas_terreno_02.png` 2) `assets/source/cavernas/cavernas_material_amostra.jpg` 3) `assets/source/cavernas/cavernas_terreno_01.jpg` (o T1 que já entrou).")
open(F,'w').write(t)
