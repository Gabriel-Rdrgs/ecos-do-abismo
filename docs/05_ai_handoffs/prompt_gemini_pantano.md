# Passo a passo: gerar as imagens do Pântano no Gemini (sessão local, 23/12)

Para uma sessão do Claude Code **rodando no computador do dev** (Claude Desktop), com o **navegador embutido** ligado e
o dev já logado no Gemini (gemini.google.com) com a assinatura dele. **Não use a API do Gemini** (decisão do dev: a
assinatura é o que se paga). Outro agente segue com as salas do Pântano na nuvem, ao mesmo tempo: você só mexe em
`assets/source/pantano/`.

Leia antes: `CLAUDE.md` (regras do projeto) e `docs/05_ai_handoffs/prompts_arte_pantano.md` (os prompts; **não os
reescreva**: se um precisar mudar, anote e avise o dev).

## 0. Preparar a cópia
1. `git status`. Se houver trabalho não salvo, **pare e pergunte ao dev** o que fazer com ele.
2. `git fetch origin feat/pantano` e `git switch feat/pantano` (ou `git switch -c feat/pantano --track origin/feat/pantano`), depois `git pull --no-rebase`.
3. Crie a pasta `assets/source/pantano/` se não existir.

## 1. O teste já foi feito (24/12)
O dev aprovou o estilo: as referências de todos os inimigos, o Fungo parado/aviso/cuspe, T1, T3 e T4 já estão em
`assets/source/pantano/` (a T1 volta para a fila: o chão agora é natural). Os prompts agora estão **um arquivo por grupo** em `prompts_arte_pantano/` (01, 02, ...), **só com o que falta, na ordem de gerar**: siga de cima
para baixo. O teste antigo, para referência:

### Teste (feito)
Gere só duas imagens e mostre ao dev antes de seguir:
- **F1** Referência do Fungo (`pantano_fungo_referencia.png`), nada para anexar;
- **T1** Terreno (`pantano_terreno_01.png`), anexando `assets/source/moldes/molde_terreno_01.png` e `assets/source/ruinas_terreno_01.jpg`.

O dev aprova o estilo (e o jeito de trabalhar) e só então você segue.

## 2. Como gerar cada imagem
1. **Uma conversa nova no Gemini para cada bloco** (o arquivo diz quando é para ficar na mesma conversa: as camadas
   do fundo C1→C2→C3→C4→C0→C5). Pedir "conserta" numa conversa velha costuma mudar o desenho.
2. Anexe **exatamente** os arquivos que a linha "Anexe" do bloco pede, **na ordem**. Os de outras áreas estão no
   repositório (`assets/source/...`); os "aprovados" são os que você já salvou e o dev aprovou. Se o navegador não
   deixar anexar arquivo, peça ao dev para arrastar os arquivos para o Gemini e diga quais.
3. Cole o bloco **inteiro** (o texto entre as cercas de código), sem mudar nada. Use a geração de imagem do Gemini.
4. Baixe a imagem no tamanho original e salve em `assets/source/pantano/` **com o nome do título do bloco**.
   Se o Gemini der mais de uma, salve a melhor; não guarde as outras no projeto.

## 3. Conferir antes de seguir (abra a imagem e olhe)
- Fundo **magenta liso** (#FF00FF), sem sombra nem degradê (ícones e a camada C0: o que o bloco pedir).
- O **número de quadros** certo, lado a lado, do mesmo tamanho, o personagem na **mesma escala** e os pés na **mesma
  linha**; olhando para a **direita**.
- A **proporção** da imagem bate com a do bloco (ex.: 4 quadros quadrados = 4:1). O tamanho exato em pixels não precisa
  bater: o agente de código recorta e redimensiona.
- Nos moldes (T1–T3): as formas cinzentas no **mesmo lugar** do molde. Ponha as duas lado a lado. Se a IA desenhou uma
  cena nova, use a **edição de imagem** sobre o próprio molde e tente de novo.
- Nada de texto, letra de verdade, números ou bordas. Laranja só onde o bloco pede; teal só onde o bloco pede.
- Se errar: use as frases da seção "Quando a IA errar" no fim do `prompts_arte_pantano.md`, ou gere de novo numa
  conversa nova. No máximo 3 tentativas por bloco; se não sair, anote e passe para o próximo.

## 4. Ordem
A do próprio `prompts_arte_pantano.md` (seção "Ordem recomendada"). A antiga, para referência:
1. Referências e tiras de **aviso + golpe** de cada inimigo: Fungo (F2–F4), Aluno (A1–A4), Sapo (S1–S7), Folhas (L1–L5),
   a Primeira da Turma (P-1–P-6) e o Rei (R1–R9). **Mostre ao dev cada referência** (F1, A1, S1, L1, P-1, R1) antes das
   tiras daquele personagem: a Primeira da Turma e o Rei têm de parecer **pessoas**, não inimigos genéricos.
2. T2, T3, T4.
3. Fundos (C1→C2→C3→C4→C0→C5) e CI1–CI4.
4. O resto das tiras, P1–P9, I1–I4, E1–E2, D1–D3, R23.

## 5. Registro, commits e limites
- Mantenha `assets/source/pantano/LEIAME.md` com uma linha por imagem: nome, bloco, ✅ aprovada / ⏳ esperando o dev /
  ❌ não saiu (e por quê).
- **Commit a cada 5 imagens aprovadas** (só `assets/source/pantano/`), em português: `arte(pantano): F1–F4 do Fungo`.
  Antes do push: `git pull --no-rebase origin feat/pantano`. Push só na `feat/pantano`, nunca force-push, nunca na `master`.
- **Não** mexa em `.import`, nas cenas, nos scripts nem nos docs: quem liga as imagens no jogo é o agente das salas.
- Quando o Gemini disser que atingiu o **limite do dia**, pare: commit, push e diga ao dev onde parou (o próximo bloco).
- Use a conta do dev só para gerar estas imagens: não mude configurações, não apague conversas antigas, não compartilhe.
