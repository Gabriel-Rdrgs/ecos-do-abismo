extends RuinParallax
class_name CavernasBackdrop

## Fundo das Cavernas de Cristal: as 6 camadas de arte (C0 a C4; a C4 fica em `cavernas_foreground.tscn`).
## As camadas estão na cena `cavernas_backdrop.tscn`; o alinhamento com a câmera e a névoa vêm do
## RuinParallax. As imagens saem de `tools/levels/cavernas/processar_fundo.py`: repetem na horizontal e
## somem aos poucos em cima e embaixo, então salas altas (K3, K8) nunca mostram a borda cortada.
