extends RefCounted
class_name Damage

## Tipos de dano e afinidades (dev 17/12; docs/01_game_design/lojas_santuario.md, seção 9).
## Só nomes: as contas ficam no CombatCalculator. Um golpe pode ter mais de um tipo (espada encantada):
## ele chega no alvo como um Dictionary { Damage.Type: quantidade }, as "partes" do golpe.

## Físico: espada, golpe forte, pogo, arremessáveis. Mágico: magias de INT e o Sebo de Lampadário.
## Sagrado: ritos de FÉ e o Sebo Consagrado.
enum Type { PHYSICAL, MAGIC, SACRED }

## Como um inimigo recebe um tipo. NORMAL é o padrão (é o 0, então tudo começa neutro).
enum Affinity { NORMAL, WEAK, RESISTANT, IMMUNE }
