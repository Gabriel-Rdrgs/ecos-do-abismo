# Exportar o jogo (.exe para Windows)

O projeto já tem as configurações de exportação em `export_presets.cfg` (versionado):
- **Windows Desktop** → `build/windows/EcosDoAbismo.exe` (um arquivo só: o `.pck` vai embutido no `.exe`).
- **Linux** → `build/linux/EcosDoAbismo.x86_64`.

Ficam de fora do jogo exportado: `tests/`, `tools/`, `docs/` e `assets/source/` (tem `.gdignore`).
A pasta `build/` está no `.gitignore`: o executável **não** vai para o repositório.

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
- Controles: teclado (J ataca, K magia, Espaço pula, E interage, Esc pausa) ou controle de Xbox.

## Ícone do .exe (opcional)
O ícone do arquivo `.exe` precisa de um `.ico` em `application/icon` no preset do Windows. Sem ele, o
`.exe` fica com o ícone padrão do Godot (o jogo funciona igual).
