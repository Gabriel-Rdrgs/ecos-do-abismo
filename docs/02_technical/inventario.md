# Inventário v2: arquitetura (proposta, 17/12)

Status: **aprovado pelo dev e implementado (17/12)**: passos 1.2–1.6 feitos (ver seção 3).
Pedido do dev (17/12): inventário em abas, estilo Souls; itens como Resource; um autoload de inventário com
sinais; save; tela para **equipar consumíveis no cinto** (ter 10 tipos e alternar só entre 2); a aba Mapa fica
**em branco, com um aviso**, até o Cálamo dar os mapas iniciais (ele continua dando de graça).

## 1. Como está hoje

| O quê | Dono do estado | Dados (Resource) | No save |
|---|---|---|---|
| Eco | `player.eco` | `data/items/eco.tres` (`ItemData`) | `player.eco` |
| Lascas de Âmbar (atual/máx.) | `PlayerAmber` | `ItemData` | `amber_upgrades`, vitals |
| Âmbar de Colosso | `PlayerAmber.raw` | `ItemData` | `amber_raw` |
| Consumíveis | `PlayerBelt.counts` | `ConsumableData` (`data/consumables`) | `belt.counts` |
| Cinto | `PlayerBelt.slots()`: **automático** (âmbar + os 3 primeiros que tiver, em `ConsumableData.ORDER`) | — | `belt.selected` |
| Magias e relíquias | `PlayerMemories` (conhecidas, equipadas na Âncora) | `MemoryData` | `memories` |
| Fragmentos de Memória | `PlayerMemories.extra_slots` | `ItemData` | `memories` |
| Habilidades | `PlayerAbilities` | `ItemData` (`dash.tres`) | `abilities` |
| Mapas do Cálamo | marcas `mapa_santuario`, `mapa_ruinas` | `CartographerMaps` | `story_flags` |

Tela (antes do passo 1.5): `InventoryScreen` (abas Inventário | Mapa) → `InventoryPanel` (uma lista com 3 seções,
só leitura; consumíveis não aparecem).

## 2. Proposta

### 2.1 Dados: um tipo base para tudo que aparece no inventário
- `ItemData` ganha:
  - `category` (enum `ItemData.Category`: `CONSUMABLE`, `KEY`, `MATERIAL`, `ABILITY`, `RESOURCE` (Eco e Fragmentos:
    fora da grade); as Memórias têm aba própria; a aba **Objetos** junta `KEY` e `MATERIAL`);
  - `max_carry` (0 = sem limite);
  - `owned_flag` (itens-chave que são uma marca da história, ex.: os mapas: o item "existe" se a marca existe. Não
    duplica estado).
- `ConsumableData` passa a **herdar de `ItemData`** (os campos `id`, `display_name`, `icon`, `description`,
  `lore`, `max_carry` já têm os mesmos nomes, então os `.tres` continuam valendo). Fica só com o que é dele
  (efeito, projétil, encantamento, som).
- `MemoryData` **não muda**: memórias não se acumulam e já têm dono (`PlayerMemories`).
- Itens novos de dados: `data/items/mapa_santuario.tres`, `mapa_ruinas.tres` (categoria KEY, `owned_flag`) e
  `pergaminho_selado.tres` (`owned_flag` = pegou, `gone_flag` = entregou à Elowen). Ícone provisório do mapa em
  `assets/ui/objetos/icone_mapa.png` (`placeholder_icons.py`).
- `ItemCatalog` (estática, como `MemoryCatalog`): `find(id)` procura em `data/items` e `data/consumables`;
  `all(category)`.

### 2.2 Estado: autoload `Inventory`
Dono das **quantidades da bolsa**: tudo que se junta e se gasta e que não é recurso vital.
```
Inventory (autoload, scripts/autoload/inventory.gd)
  signal changed(item_id: String)
  count(id) -> int        room_for(id) -> int
  add(id, n) -> int       remove(id, n) -> bool
  owns(id) -> bool        # quantidade > 0, ou owned_flag marcada
  items(category) -> Array[ItemData]   # o que o jogador tem, na ordem do catálogo
  to_dict() / from_dict() / reset()
```
- **Migra para o `Inventory`:** quantidades dos consumíveis (`PlayerBelt.counts`) e o Âmbar de Colosso
  (`PlayerAmber.raw`; o HUD, a Âncora e o veio passam a ler/escrever no `Inventory`).
- **Fica onde está (e por quê):**
  - Eco: recurso que se perde na morte e cai no chão; é do player.
  - Lascas de Âmbar: são vida (enchem ao descansar), não item de bolsa.
  - Memórias e Fragmentos: já têm dono, com regras de equipar na Âncora.
  - Habilidades: idem (`PlayerAbilities`).
  - Mapas: são marcas da história (`CartographerMaps`); o inventário só **mostra** (via `owned_flag`).
- Vantagem do autoload: sobrevive à troca de sala sozinho (hoje o cinto viaja dentro do dicionário do player).

### 2.3 Cinto: o jogador escolhe o que vai nele
- `PlayerBelt` deixa de montar o cinto sozinho. Passa a guardar **espaços equipados**:
  `equipped: Array[String]` com **5 espaços** (✅ dev, 17/12). A Lasca de Âmbar é um item do cinto como os
  outros: começa equipada no 1º espaço, mas **pode ser tirada** (✅ dev). Na grade da aba Consumíveis ela fica
  **sempre em primeiro**, para ser fácil equipar de novo. Cinto vazio: Q não faz nada.
- F / direcional ↔ continuam girando **só** pelo que está equipado (os escolhidos que ainda têm).
- Acabou um consumível: ele **fica no espaço**, apagado, com 0 (como no Souls); o giro pula ele. Comprar de
  novo já reabastece o espaço.
- Comprou um consumível que não está no cinto e há espaço vazio: entra sozinho (o fluxo de hoje continua igual).
- Quantidades vêm do `Inventory`; usar = `Inventory.remove`.
- Save: `belt = { equipped: [...], selected }`.

### 2.4 Tela: abas no estilo Souls
Uma faixa de abas só, com o Mapa no fim:

**Consumíveis · Memórias · Objetos · Habilidades · Mapa**

(✅ dev, 17/12: "Objetos" junta chaves, mapas e materiais; hoje o único material é o Âmbar de Colosso. Quando
chegarem o Tecelão Kael ou melhorias de arma, "Materiais" vira aba própria: os dados já separam KEY e MATERIAL.
"Relíquias" não serve de nome: já é um tipo de Memória no jogo.)

```
 [LB] Consumíveis  Memórias  Objetos  Habilidades  Mapa [RB]                 Eco 1.240
┌──────────────────────────────┐ ┌─────────────────────────────────────┐
│ ▣ ▣ ▣ ▣ ▣                    │ │ [ícone]  Agulhas de Cristal          │
│ ▣ ▣ ▣                        │ │          Consumível · 7 / 10         │
│  (grade 5 colunas, ícone     │ │  descrição                           │
│   64 px + quantidade)        │ │  “lore”                              │
│                              │ │                                      │
│Cinto:[Âm][Ag][ — ][ — ][ — ]│ │  [E] Equipar no cinto                │
└──────────────────────────────┘ └─────────────────────────────────────┘
```
- **Grade** de ícones (5 colunas) com a quantidade no canto; **painel lateral** com ícone grande, nome,
  categoria · quantidade/máximo, descrição e lore.
- **Seleção:** moldura teal + leve aumento do ícone e o som `ui_move`; trocar de aba faz o painel subir
  (UiAnim) com `ui_move`; equipar toca `ui_confirm`; aba vazia mostra um texto curto.
- **Equipar consumível** (aba Consumíveis; ✅ dev: em qualquer lugar, com o jogo pausado; as Memórias continuam
  só na Âncora):
  - Confirmar num item **fora** do cinto → vai para o 1º espaço vazio. Cinto cheio → a faixa do cinto acende e
    ←/→ escolhe qual espaço trocar (confirmar troca, voltar cancela).
  - Confirmar num item **no** cinto → sai do cinto.
- Aba **Mapa** sem nenhum mapa do Cálamo: tela em branco (sem o rascunho das salas) com um aviso curto
  (texto final na etapa de escrita). O jogo continua registrando as salas visitadas por baixo; quando o Cálamo
  der os mapas, aparece tudo o que já foi percorrido.

### 2.5 Controles (sem mexer no InputMap: `tests/controls_check.gd` continua valendo)
| | Teclado | Controle |
|---|---|---|
| Abrir / fechar | Tab, I | Select |
| Trocar de aba | F (próxima), R (anterior) | RB / LB |
| Mover na grade | setas / WASD | analógico / direcional |
| Equipar / tirar do cinto | E, J, Espaço, Enter | A |
| Voltar | Esc | B |

Mudança: o direcional ←/→ trocava de aba; agora move a seleção na grade. F/R só trocam de aba no teclado e
RB/LB só no controle (no teclado o J confirma). Na aba Mapa o R é o zoom.

### 2.6 Save (versão 3)
- `inventory: { counts: { id: n } }` (vem do autoload).
- `belt: { equipped: [...], selected }`.
- **Conversão do save v2:** `belt.counts` e `amber_raw` vão para `inventory.counts`; o cinto equipa os
  consumíveis que o jogador tinha, na ordem de antes (fica como estava).

## 3. Passos (um commit cada, com teste)
1. ✅ **1.2 Dados** (17/12; teste `tests/item_catalog_check.gd`): `ItemData.category/max_carry/owned_flag`, `ConsumableData extends ItemData`, `ItemCatalog`,
   itens dos mapas. Nada muda no jogo. Teste: catálogo acha tudo, categorias certas.
2. ✅ **1.3 Autoload `Inventory`** (17/12; teste `tests/inventory_check.gd`) + migração dos consumíveis e do Âmbar de Colosso + save v3 com conversão.
   Teste: comprar, usar, morrer, trocar de sala, salvar/carregar, save antigo.
3. ✅ **1.4 Cinto equipável** (17/12; teste `tests/belt_equip_check.gd`; o cinto segue a ordem da compra) (`PlayerBelt.equipped`), HUD e loja ajustados. Teste: equipar, tirar, girar só
   entre os equipados, acabar o item.
4. ✅ **1.5 Tela nova** (17/12; teste `tests/inventory_screen_check.gd`): abas, grade, painel lateral, sons, equipar
   na aba Consumíveis, Mapa em branco sem mapas (`CartographerMaps.has_any()`, `MapPanel.is_blank`). Na aba Mapa o
   R continua sendo o zoom (o mapa pega a tecla antes da tela); F dá a volta. O aviso provisório é
   "Você ainda não tem nenhum mapa." (texto final na etapa de escrita).
5. ✅ **1.6 Fechamento** (17/12): `tech_design.md`, CHANGELOG, backlog, controles da tela no CLAUDE.md e README.

## 4. Decisões
1. ✅ (dev, 17/12) Âmbar removível do cinto, mas sempre no topo da lista de Consumíveis.
2. ✅ (dev, 17/12) 5 espaços no cinto.
3. ✅ (dev, 17/12) Consumíveis se equipam em qualquer lugar.
4. ✅ (dev, 17/12) Uma aba "Objetos" (chaves, mapas, materiais) por enquanto.
