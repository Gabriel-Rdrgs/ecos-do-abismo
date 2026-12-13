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
- Collision: nova Layer 5 (valor 16) "World" para chão/paredes; Player passa a ter Mask 16; layers nomeadas no Project Settings
- test_level: removidas sobrescritas `= null` sem efeito nas propriedades do Player

### Security
- Removida chave de API que estava exposta no GDD (precisa ser revogada no serviço emissor)