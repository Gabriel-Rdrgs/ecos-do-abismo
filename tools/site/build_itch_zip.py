#!/usr/bin/env python3
"""Pacote do site para rodar DENTRO da página do itch.io (projeto do tipo HTML).

    python3 tools/site/build_itch_zip.py [saida.zip]     # padrão: exports/site_itch.zip (fora do git)

É a pasta site/ com um config.js próprio: ali o download fica na mesma página, abaixo da janela, e o botão avisa isso.
"""
import os, sys, zipfile
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
SITE = ROOT + "/site"
saida = sys.argv[1] if len(sys.argv) > 1 else ROOT + "/exports/site_itch.zip"
os.makedirs(os.path.dirname(os.path.abspath(saida)), exist_ok=True)
with zipfile.ZipFile(saida, "w", zipfile.ZIP_DEFLATED) as z:
    for pasta, _, nomes in os.walk(SITE):
        for n in sorted(nomes):
            rel = os.path.relpath(os.path.join(pasta, n), SITE).replace(os.sep, "/")
            if n.startswith("."):
                continue
            if rel == "config.js":
                z.writestr(rel, "window.LINK_DA_DEMO = \"\";\nwindow.DENTRO_DO_ITCH = true;\n")
            else:
                z.write(os.path.join(pasta, n), rel)
    print(saida, len(z.namelist()), "arquivos")
print(os.path.getsize(saida) // 1024, "KB")
