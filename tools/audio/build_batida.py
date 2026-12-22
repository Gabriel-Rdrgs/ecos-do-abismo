"""Som PROVISÓRIO da batida na parede (Três Batidas). Definitivo: prompts_audio.md, C20.
Uso: python3 tools/audio/build_batida.py"""
from sfxlib import layer, mix, save

save("batida", mix(layer("sfx:rec_rock_hit_1", 0, pitch=0.62, lp=700, cut=0.3),
                   layer("sfx:rec_rock_hit_2", -9, pitch=0.9, lp=2200, cut=0.12)))
