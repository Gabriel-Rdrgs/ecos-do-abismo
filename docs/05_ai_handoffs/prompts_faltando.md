# O que falta gerar (22/12/2026)

**Pendentes:** as **vozes dos NPCs** (VN1–VN8, abaixo). **Opcional, o E5:** o ícone dos Últimos Ecos; hoje é a figura
ajoelhada (E1) reduzida, e funciona (salve em `assets/source/ultimos_ecos/`).

## VN. Vozes dos NPCs (ElevenLabs, **Voice Design**) — pendente
Não é dublagem: a cada fala, o NPC solta **um murmúrio curto numa língua inventada**. O jogo já está pronto para elas
(`NpcVoice`); sem o arquivo, o NPC fica mudo. Pode mandar um por vez.

Trocado em 22/12: o plano era usar o Sound Effects, mas o **Voice Design** é melhor. Ele cria a voz do personagem e a
**guarda**: dá para gerar mais falas depois, sempre com a mesma pessoa. (Sem duração no prompt: aqui quem manda é o texto.)

**Parte 1: criar a voz (uma vez por NPC)**
1. Entre em elevenlabs.io e, no menu da esquerda, clique em **Voices**.
2. Clique no botão de criar voz (**Add a new voice** ou **Create Voice**; o nome muda conforme a versão do site) e
   escolha **Voice Design**. Não é *Clone*: clonar pede uma gravação de alguém.
3. Há duas caixas. Na **descrição da voz** (Prompt), cole o bloco 1. No **texto de amostra** (Preview text), cole o
   bloco 2. Se o texto estiver em automático (*Auto-generate*), desligue para poder colar.
4. Clique em **Generate**. Saem **três versões**; ouça as três. Nenhuma boa? Gere de novo.
5. Escolha uma, dê o nome do código (ex.: `VN1_liriel`) e **salve**.

**Parte 2: gravar as falas**
6. No menu da esquerda, abra **Text to Speech**.
7. No seletor de voz, escolha a que você salvou (em *My Voices*).
8. Cole o **mesmo bloco 2**, gere e clique no ícone de **baixar**.
9. Mande o arquivo no chat. Eu corto as seis falas e coloco no jogo.

- **Boa:** pausa clara entre as linhas, nenhuma palavra reconhecível, a emoção certa.
- **Pausas curtas demais:** ponha uma linha com `...` entre as frases.
- **"De locutor" demais:** baixe a *Stability* e gere outra vez.
- **Plano (conferir em elevenlabs.io/pricing):** segundo sites de terceiros, o grátis guarda só **3 vozes** e **não permite
  uso comercial**; o Starter guarda 10 (cabem as 8). Dá para testar no grátis e gerar as finais no pago.
- **Ordem:** Liriel primeiro, para testar no jogo; depois Elowen e Cálamo.

### VN1. Irmã Liriel (✅ recebida 22/12) — `VN1_liriel`
1. Descrição:
```
A middle-aged nun with a soft, low, warm voice. She speaks slowly, almost whispering, like a prayer. Too calm, gentle, tired. Intimate, close to the microphone, perfect audio quality.
```
2. Texto:
```
Selua.

Aneh, mori.

Ilavê sorun.

Oh melai, venara sulé, imoh lanta reva.

Suvenah alori, nemi thoren alasué valina.

Marulê, ilah senovi, tamoru enlai suveh.
```

### VN2. Sábia Elowen — `VN2_elowen`
1. Descrição:
```
An ageless woman scholar with a clear, crisp, slightly deep voice. Curious and dryly ironic, she savours each word and lifts the end of her sentences. Unhurried, precise, perfect audio quality.
```
2. Texto:
```
Hm, taleth?

Ivareh!

Ossin dael?

Kethari velun, isset orai mendalé?

Ah, sirelun tavek, emori datheln kiseré.

Velmira othen, sai kerul indoreth avelin?
```

### VN3. Cálamo — `VN3_calamo`
1. Descrição:
```
A thin, nervous, kind man in his forties with a slightly raspy, light voice. He speaks quickly, stumbles over words and laughs a little out of fear. Warm underneath, perfect audio quality.
```
2. Texto:
```
Ah! Ah, bemo.

Ti-tirru?

Eh, nadolu, nadolu.

Pa-parelo minku, eh, turavi dosen.

Bom-bomari, lekko tavu, trisse, trisse malu.

Oh, dorrini paku, eh, sela-selamo rittu.
```

### VN4. Nara — `VN4_nara`
1. Descrição:
```
A tired young woman with a breathy, fragile, quiet voice. She speaks very softly, hesitates and lets the end of her sentences fade away. Sad, hollow, close to the microphone, perfect audio quality.
```
2. Texto:
```
Shai.

Unë, leh.

Noema?

Elah, sunei, no mirah leneh.

Ishelu nowa, amé, sorelu hinna.

Oh, wineh lasu, meru no ahlai, saneh.
```

### VN5. Dália — `VN5_dalia`
1. Descrição:
```
A weary middle-aged village mother with a low, tight, slightly hoarse voice, holding back tears without ever crying. Short of breath, rural, proud, perfect audio quality.
```
2. Texto:
```
Neh. Neh.

Dorra.

Mairo, veh.

Barenu tolme, ira donu maseh.

Venda, venda horu, neh talmira doreh.

Eh, manoru, bareh sola, timera vonde.
```

### VN6. Vigia do portão — `VN6_vigia`
1. Descrição:
```
A gruff old gatekeeper, a man in his seventies with a hoarse, gravelly, deep voice. Suspicious, clipped, grumbling, as if everyone wastes his time. Perfect audio quality.
```
2. Texto:
```
Grah.

Tork, nadda.

Ohm. Barruk?

Drovan kett, nur gadda morruk.

Hrm, tolgar vedda, brosk umar dun.

Nadda, nadda. Karrum volt, gorda strenn.
```

### VN7. Moradores da Vila — `VN7_morador`
1. Descrição:
```
A frightened villager of uncertain age whispering through a closed door. Hushed, trembling, urgent, very breathy whisper. Perfect audio quality.
```
2. Texto:
```
Shht!

Issa, issa.

Neh sorra!

Tissel vanna, shi, ossa perru.

Hasse, hasse, nivel dosha fennu.

Sha, imeru tass, ossili venna shu.
```

### VN8. Vagantes das Três Batidas — `VN8_vagante_perdido`
1. Descrição:
```
A lost wanderer who has not spoken in years: a cracked, dry, fragile androgynous voice that finds itself again. Slow, relieved, with small sighs. Perfect audio quality.
```
2. Texto:
```
Ah. Haa.

Onë?

Toh, sairo.

Eluh, domari, ah, vesu nai.

Haa, terume oss, inoru halai.

Oh, mirue, sanoh, ila torumé.
```

## E5. Ícone (loja da Liriel e inventário) — `ultimo_eco_icone.png`
```
Single game item icon for a dark fantasy 2D game: a small hooded human figure made of translucent spectral teal light (#3FE0D0), kneeling with the head bowed, seen from the side, curled inside a soft flame shape, as if the person were the flame of a candle. No candle, no wax. Very simple shapes and strong light-dark contrast: it must read clearly at 64x64 pixels. Hand-painted 2D game art, thin dark teal outline, melancholic and tender. The figure fills about 80% of the image, centered. No text, no frame, no hands, no other color. Plain flat solid magenta background (#FF00FF), square 1024x1024.
```

---

**O resto chegou.** Por último, as Três Batidas: figuras B1 e B2 (`tools/art/build_lost_vagante.py`) e a batida C20
(`tools/audio/build_ia_sfx.py`); prompts no commit abcd086. Antes, os Últimos Ecos: figuras E1–E4 (`tools/art/build_last_echoes.py`) e sons C19a–c
(`tools/audio/build_ia_sfx.py`). Para um Vagante de área nova, use o prompt da E1–E4 no histórico do Git deste arquivo (commit c5db7db).
Antes deles, os perigos das Cavernas: P1 (cristais cortantes), P2 (cristal que cai) e
os sons C18a–c, já no jogo (`tools/levels/cavernas/processar_perigos.py` e `tools/audio/build_ia_sfx.py`). Os prompts
usados ficam no histórico do Git deste arquivo.

**Fica de fora daqui** (não é geração por IA ou ainda não tem prompt): M7 e M8 (chefes do Pântano e do Vale, quando
eles existirem), os sussurros em latim gravados por você (`sussurros_latim.md`) e a capa da M2, que veio com o título
errado escrito pela IA ("In-ash of…"), para trocar quando você refizer as capas.
