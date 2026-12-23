#!/bin/bash
# Converte um vídeo gerado (mp4) para o formato que o Godot toca (.ogv, sem som), pronto para CutsceneLayer.video.
# Uso (na raiz): tools/cutscene/convert_video.sh assets/source/cutscenes/video/v1_palma.mp4 v1_palma
set -e
mkdir -p assets/cutscenes/abertura/video
ffmpeg -v error -y -i "$1" -an -vf "scale=1280:-2:flags=lanczos,fps=24" -c:v libtheora -q:v 8 -g 24 "assets/cutscenes/abertura/video/$2.ogv"
ls -lh "assets/cutscenes/abertura/video/$2.ogv"
