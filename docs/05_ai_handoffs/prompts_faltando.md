# O que falta gerar (22/12/2026)

**Pendente, em arquivos próprios:**
- **Capa da tela inicial e temas musicais:** `prompts_capa_e_temas.md` (CP1 a CP3, escolher uma; TE1 ou TE2; TA1).
- **Marta, a Afinadora:** `prompts_marta.md` (tudo chegou e está no jogo, 23/12).
- Elites: nada. A Vigília (EV) e o Golem Espelhado (EG, 23/12) chegaram inteiros, imagens e sons.
- Cutscenes: `prompts_arte_cutscenes_v2.md` (**parte C**, visão das Cavernas, e sons **AC** em `prompts_audio.md`; V1–V6 e R1–R4 chegaram, com os sons AB e AR; F1–F10 suspensas) e `prompts_audio.md`, seção Q (Q1–Q13, só se a intro antiga ficar; os AB chegaram).

- **Pântano (feat/pantano, 23/12):** imagens em `prompts_arte_pantano.md` (materiais, fundos, peças, inimigos, o Rei, ícones e o Pulo Duplo) e sons na seção **PA** de `prompts_audio.md` (com a música **M7** do Rei).

**Pendente, aqui:** nada.

---

**Tudo daqui chegou.** Por último (23/12), os ícones I4 a I8 (Fôlego Arcano, Coração de Eco, Promessa do Parry, Sede Voraz e
Eco Transbordante; `python3 tools/art/process_art.py loja`; prompts no commit 7fa170b). Antes (22/12), o ícone I3 (Âmbar Arcano). Antes, a música M11 (`tools/audio/build_music.py`) e os ícones I1 e I2
(`tools/art/process_art.py`, SHOP_ICONS). Antes, as vozes dos NPCs VN1–VN8 (`tools/audio/build_npc_voices.py`; o passo a passo do
ElevenLabs, as descrições e os textos estão no histórico do Git deste arquivo, commit 40ccab0: use-os como modelo para um
NPC novo) e o ícone E5 (`tools/art/build_last_echoes.py`). Antes, as Três Batidas: figuras B1 e B2 (`tools/art/build_lost_vagante.py`) e a batida C20
(`tools/audio/build_ia_sfx.py`); prompts no commit abcd086. Antes, os Últimos Ecos: figuras E1–E4 (`tools/art/build_last_echoes.py`) e sons C19a–c
(`tools/audio/build_ia_sfx.py`). Para um Vagante de área nova, use o prompt da E1–E4 no histórico do Git deste arquivo (commit c5db7db).
Antes deles, os perigos das Cavernas: P1 (cristais cortantes), P2 (cristal que cai) e
os sons C18a–c, já no jogo (`tools/levels/cavernas/processar_perigos.py` e `tools/audio/build_ia_sfx.py`). Os prompts
usados ficam no histórico do Git deste arquivo.

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.
