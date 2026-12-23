# Exportar o jogo (.exe para Windows)

O projeto já tem as configurações de exportação em `export_presets.cfg` (versionado):
- **Windows Desktop** → `build/windows/EcosDoAbismo.exe` (um arquivo só: o `.pck` vai embutido no `.exe`).
- **Linux** → `build/linux/EcosDoAbismo.x86_64`.

Ficam de fora do jogo exportado: `tests/`, `tools/`, `docs/` e `assets/source/` (tem `.gdignore`).
A pasta `build/` está no `.gitignore`: o executável **não** vai para o repositório.

## Automático (GitHub Actions) — o jeito mais fácil
A cada push na `master`, o GitHub exporta o jogo sozinho (`.github/workflows/exportar.yml`, ~5 min):
1. No GitHub, abra a aba **Actions** do repositório → **Exportar jogo**.
2. Clique na execução mais recente (bolinha verde = deu certo).
3. Em **Artifacts**, baixe **EcosDoAbismo-windows-N**: é um `.zip` com o `EcosDoAbismo.exe`.
O arquivo fica disponível por 14 dias. Para exportar sem fazer push: **Actions → Exportar jogo → Run workflow**.
Se a versão do Godot mudar, atualize `GODOT_VERSION` no workflow.

## Primeira vez: baixar os modelos de exportação
O Godot precisa dos "export templates" (o executável base) da **mesma versão** do editor (4.8).
1. No editor: **Editor → Gerenciar Modelos de Exportação** (*Manage Export Templates*).
2. **Baixar e Instalar**. Demora alguns minutos (~1 GB). Só precisa uma vez por versão do Godot.

## Exportar
1. **Projeto → Exportar...** (*Project → Export*).
2. Selecione **Windows Desktop** na lista.
3. **Exportar Projeto...** (*Export Project*), confira o caminho `build/windows/EcosDoAbismo.exe`,
   **desmarque "Exportar com Depuração"** (*Export With Debug*) e salve.
4. Abra o `.exe` uma vez para conferir.

Pela linha de comando (com os modelos instalados):
```
godot --headless --path . --export-release "Windows Desktop" build/windows/EcosDoAbismo.exe
```

## Mandar para alguém testar
- Compacte a pasta `build/windows/` em `.zip` e mande (Google Drive, itch.io como projeto restrito/rascunho, etc.).
- O Windows pode mostrar **"O Windows protegeu o computador"** (SmartScreen), porque o `.exe` não é assinado:
  o testador clica em **Mais informações → Executar assim mesmo**. É normal em jogos indie.
- O save do testador fica em `%APPDATA%\Godot\app_userdata\Ecos do Abismo\saves\`.
- **Tempo e mortes:** na mesma pasta fica o `relatorio_01.txt` (02 e 03 para os outros slots). Peça esse arquivo ao testador: tem o
  tempo por área e sala, a hora em que chegou a cada área, as tentativas em cada chefe e onde morreu. Ele se atualiza a cada save
  (descanso, morte, item pego, sair do jogo). Fica só no computador dele: o jogo não envia nada.
- Controles: teclado (J ataca, K magia, Espaço pula, E interage, Esc pausa) ou controle de Xbox.

## Publicar no itch.io
Antes de exportar, confira o inglês: `python3 tools/i18n/textos.py` (0 sem tradução).
Textos, imagens, configuração e o que conferir antes: `docs/04_production/itch/pagina_itch.md`.

## Ícone
`assets/ui/icone/icone.ico` (16 a 256 px) vai no `.exe` (`application/icon` no preset do Windows e
`config/windows_native_icon` no projeto); `icone_256.png` é o ícone da janela (`config/icon`).
O Godot 4.8 grava o ícone no `.exe` sozinho, sem rcedit. Gerado por `build_game_icon()` no
`tools/art/process_art.py`: medalhão rúnico da HUD + busto do Eco-Vagante da referência; de 32 px para
baixo, só o medalhão com o cristal (o busto vira borrão).
