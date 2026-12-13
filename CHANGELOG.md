# Changelog

## [Unreleased]

### Added
- Estrutura inicial do projeto
- Protótipo inicial do player
- HUD inicial
- Dash horizontal
- Magia simples
- Cena de teste
- CombatCalculator (dano físico e mágico centralizados, usado por PlayerCombat e EcoProjectile)
- HurtBox (`scripts/enemy/hurt_box.gd`): área reutilizável que recebe dano e emite o sinal `hurt(amount)`

### Changed
- EnemyDummy: raiz virou `CharacterBody2D` (sem layer, não recebe dano) com filho `HurtBox` (Layer 8 / Mask 2) que recebe os golpes; flash branco ao levar dano (nó `HitFlashTimer`); sinal `died`; sprite e colisão centralizados na origem do nó
- test_level: nó do dummy renomeado de `Node2D` para `EnemyDummy`