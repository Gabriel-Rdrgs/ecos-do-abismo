// O português está no index.html. Aqui fica o inglês (mesmas chaves dos data-t) e as listas, nas duas línguas.
window.EN = {
  som: "Listen", sub: "The world forgot itself. You are what is left of someone.",
  baixar: "Download the free demo", breve: "Demo coming soon", abaixo: "The download is right below this window",
  ficha: "A souls-like metroidvania for Windows. In English and Portuguese.",
  dica: "Move the light. What it touches, remembers.",
  lore1: "There was a time when nothing was lost.",
  lore2: "The world forgot almost everything.<br>The Abyss did not.",
  vag_t: "You are an Echo-Wanderer",
  vag_1: "An empty body that woke at the bottom. No name, no face, a rune alight on its chest.",
  vag_2: "Everything that lives leaves an echo, and you are made of it. When you fall, what you gathered stays with your Shade, where you fell. It won’t give it back without a fight.",
  vag_3: "Try it here: <kbd>J</kbd> strikes, <kbd>K</kbd> throws an Echo Dart. Or tap the Wanderer.",
  ru_t: "Ashen Ruins", ru_1: "This is where the giants stayed. Their hands still reach out of the ground.",
  ru_q: "The colossi don’t sleep. They pretend.", ru_c: "note in the margin of Cálamo’s map",
  sa_t: "Sanctuary of Souls", sa_1: "The only place where nothing wants to hurt you. Someone lights candles here, and no longer knows for whom.",
  sa_q: "Those who come after you will stop here too. Leave the flame lit.", sa_c: "carved by many hands",
  vi_t: "Shuttered Village", vi_1: "Every door has a number. None of them opens after the bell.",
  vi_q: "Bar the door.", vi_c: "from behind a window",
  ca_t: "Crystal Caverns", ca_1: "They kept so many memories in the stone that the walls began to speak.",
  ca_q: "On the other side, the crystals still repeat the voices they kept. Whoever hurries past hears nothing.", ca_c: "an apprentice of the Oracles",
  gu_t: "Four who stayed", gu_i: "They are not evil. They just never learned how to stop. Bring the light close to each one and listen.",
  me_t: "Choose what to carry", me_i: "Spells and relics are someone’s memories, and they take up room. You begin with three slots. Choose three.",
  of_t: "How the game is made",
  of_1: "Ecos do Abismo is directed, created and designed by Gabriel Rodrigues. Most of the reference drawings and melodies are his.",
  of_2: "AI tools turn that material into a game: Google Gemini for sprites, backgrounds and soundtrack; Google Flow for the video scenes; ElevenLabs for sound effects and voices. The code is written with help from Claude. The Village music is “Medieval: The Bard’s Tale”, by RandomMind (CC0).",
  of_3: "The full list is in the game’s credits.",
  desperte: "Awaken.", fim_1: "Four areas and four bosses, about 3 hours on a first run. The game is still in development.",
  ct_t: "Controls", in_t: "How to install",
  in_1: "Download the .zip file, extract it and open EcosDoAbismo.exe.",
  in_2: "Windows may say it protected your PC, because the game is not digitally signed. Click “More info”, then “Run anyway”.",
  in_3: "Keyboard or Xbox controller. The game sends nothing over the internet."
};

// [arquivo, largura e altura do quadro, quadros, nome, fala] — a fala é a lembrança dele no jogo (aba Vestígios)
window.CHEFES = [
  ["guardiao", 252, 240, 5, ["Guardião das Sombras", "Guardian of Shadows"],
    ["Atrás da porta havia alguém que prometi proteger. Com o tempo, protegi a porta.", "Behind the door was someone I promised to protect. In time, I protected the door."]],
  ["carrasco", 430, 325, 5, ["Carrasco", "The Executioner"],
    ["Eu trancava a Vila à noite. Conhecia cada família pelo som da chave.", "I locked the Village at night. I knew every family by the sound of its key."]],
  ["lapidario", 214, 193, 2, ["Lapidário", "The Lapidary"],
    ["Ela já cortava melhor do que eu. Eu devia ter dito antes de cortar.", "She already cut better than I did. I should have said so before I cut."]],
  ["cristal", 968, 640, 1, ["Cristal Vivo", "Living Crystal"],
    ["Somos muitos aqui. Cada um lembra um pedaço da mesma canção.", "We are many in here. Each of us remembers a piece of the same song."]]
];

// [ícone, x %, y %, nome, frase]
window.MEMORIAS = [
  ["dardo_de_eco", 8, 60, ["Dardo de Eco", "Echo Dart"], ["Toda memória quer ser ouvida. Atirada, até a menor fere.", "Every memory wants to be heard. Thrown, even the smallest one wounds."]],
  ["leque_de_eco", 18, 24, ["Leque de Eco", "Echo Fan"], ["Uma lembrança contada três vezes, por três bocas diferentes. Nenhuma versão é a certa; todas ferem.", "One memory told three times, by three different mouths. No version is the right one; all of them wound."]],
  ["lanca_cristalina", 26, 74, ["Lança Cristalina", "Crystalline Lance"], ["Uma lembrança dura não se curva: atravessa.", "A hard memory does not bend: it goes through."]],
  ["gume_de_eco", 35, 40, ["Gume de Eco", "Echo Edge"], ["Uma memória pequena, presa ao fio, que corta junto.", "A small memory, fastened to the edge, that cuts along with it."]],
  ["lamina_sagrada", 44, 12, ["Lâmina Sagrada", "Sacred Blade"], ["Uma prece curta, dita entre os dentes, sobre o fio.", "A short prayer, said through the teeth, over the edge."]],
  ["luz_reconfortante", 47, 84, ["Luz Reconfortante", "Comforting Light"], ["As irmãs a acendiam à cabeceira dos doentes, para que ninguém passasse a noite no escuro.", "The sisters lit it at the bedside of the sick, so that no one would spend the night in the dark."]],
  ["coracao_de_eco", 56, 50, ["Coração de Eco", "Heart of Echo"], ["Quem o carrega aperta menos a espada: a mão está ocupada em ouvir.", "Whoever carries it grips the sword more loosely: the hand is busy listening."]],
  ["coracao_de_ambar", 65, 20, ["Coração de Âmbar", "Heart of Amber"], ["Um coração que ainda bate, devagar, como quem se recusa a terminar a última frase.", "A heart that still beats, slowly, like someone refusing to finish their last sentence."]],
  ["folego_do_colosso", 70, 78, ["Fôlego do Colosso", "Breath of the Colossus"], ["Respirar é lembrar ao corpo que ele ainda não acabou.", "To breathe is to remind the body that it isn’t over yet."]],
  ["olhar_faminto", 79, 46, ["Olhar Faminto", "Hungry Gaze"], ["Esta fome nunca foi sua. Ainda assim, ela sabe o seu nome.", "This hunger was never yours. Even so, it knows your name."]],
  ["promessa_do_parry", 87, 18, ["Promessa do Parry", "Promise of the Parry"], ["Duas lâminas se tocaram e nenhuma cortou. Alguém chamou isso de promessa.", "Two blades touched and neither one cut. Someone called that a promise."]],
  ["eco_transbordante", 93, 70, ["Eco Transbordante", "Overflowing Echo"], ["O copo está cheio há muito tempo. Ninguém bebe. Ninguém para de servir.", "The cup has been full for a long time. No one drinks. No one stops pouring."]]
];

window.CONTROLES = [
  [["Pular", "Jump"], ["Espaço", "Space"], "A"],
  [["Atacar", "Attack"], ["J", "J"], "RB"],
  [["Ataque forte", "Heavy attack"], ["L", "L"], "RT"],
  [["Dash", "Dash"], ["Shift", "Shift"], "LT"],
  [["Aparar", "Parry"], ["U", "U"], "LB"],
  [["Magia", "Spell"], ["K", "K"], "B"],
  [["Usar item", "Use item"], ["Q", "Q"], "X"],
  [["Interagir, descansar", "Interact, rest"], ["E", "E"], "Y"],
  [["Inventário e mapa", "Inventory and map"], ["Tab", "Tab"], "Select"]
];
