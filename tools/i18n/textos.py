"""Textos do jogo para tradução (assets/i18n/en.po). O português é o texto original.

Uso (na raiz do projeto):
    python3 tools/i18n/textos.py            confere: o que falta traduzir e o que sobrou no en.po
    python3 tools/i18n/textos.py --lista    mostra todos os textos encontrados (JSON)
    python3 tools/i18n/textos.py --completa acrescenta ao en.po os textos que faltam (msgstr vazio)

Olha: campos de texto dos .tres de data/ e das cenas, e as frases em português dos scripts.
"""
import glob
import json
import re
import sys

PO = "assets/i18n/en.po"
STR = re.compile(r'&?"((?:[^"\\]|\\.)*)"', re.S)
# Campos (de .tres, .tscn e @export) que o jogador lê.
FIELDS = {"display_name", "description", "lore", "lines", "lines_before", "lines_after", "speaker", "title", "text",
          "signature", "bought_line", "greeting", "keeper_name", "poor_line", "shop_lore", "subtitle", "missing_text",
          "locked_text", "boss_name", "area_name", "place_name", "message", "screen_text", "verb", "banner_title",
          "banner_subtitle", "hint", "label", "prompt", "words", "name_text", "tooltip_text", "placeholder_text"}
# Palavras soltas que a busca automática não reconhece como texto.
EXTRA = ["perto", "área", "mundo", "sagrado", "mágico", "trancado", "requer ", "Carregando...", "nenhuma", "   (nenhuma)"]
# Scripts que não falam com o jogador (relatório do dev, avisos internos).
SKIP_SCRIPTS = ("play_log.gd", "player_audio.gd", "cutscene_shot.gd")
# Linhas de script em que a frase é nome de nó, propriedade ou aviso do editor.
SKIP_LINE = re.compile(r"^\s*(#|@export_(group|enum|subgroup))|push_(warning|error)|print\(|\.name = \"|find_child|get_node|has_node"
                       r"|get_theme_|set_shader|_group\(|_rect\(\"|_area\(\"|_particles\(\"|_base\(\"|\bname\b ==|^\s*name = |_missing_label|i18n-ok")


def unescape(s: str) -> str:
    return s.replace('\\"', '"').replace("\\n", "\n").replace("\\t", "\t").replace("\\\\", "\\")


def reads_like_text(s: str) -> bool:
    if "res://" in s or "user://" in s or "/root" in s or not re.search(r"[A-Za-zÀ-ú]{2}", s):
        return False
    return bool(re.search(r"[À-ú]", s) or " " in s.strip() or re.match(r"[A-Z][a-z]+\??$", s))


def collect() -> dict:
    found: dict = {}

    def add(s: str, where: str) -> None:
        s = unescape(s)
        if re.search(r"[A-Za-zÀ-ú]{2}", s):
            found.setdefault(s, where)

    for f in sorted(glob.glob("data/**/*.tres", recursive=True)) + sorted(glob.glob("scenes/**/*.tscn", recursive=True)):
        if "/test_" in f:
            continue
        body = open(f, encoding="utf-8").read()
        for m in re.finditer(r"^(\w+) = (\"(?:[^\"\\]|\\.)*\"|PackedStringArray\(.*?\)$|Array\[String\]\(.*?\)$)", body, re.S | re.M):
            if m[1] in FIELDS:
                for s in STR.finditer(m[2]):
                    add(s[1], f)
        if f.endswith("world_map.tres"):
            for m in re.finditer(r'"(name|title|label)": "((?:[^"\\]|\\.)*)"', body):
                add(m[2], f)
    for f in sorted(glob.glob("scripts/**/*.gd", recursive=True)):
        if f.endswith(SKIP_SCRIPTS):
            continue
        for line in open(f, encoding="utf-8"):
            if SKIP_LINE.search(line):
                continue
            for s in STR.finditer(re.sub(r"\s##?\s.*", "", line)):
                if s[0][0] != "&" and reads_like_text(s[1]):
                    add(s[1], f)
    for s in EXTRA:
        found.setdefault(s, "(lista EXTRA de textos.py)")
    return found


def read_po() -> dict:
    out, key, buf = {}, None, {}
    for line in open(PO, encoding="utf-8"):
        line = line.rstrip("\n")
        m = re.match(r'(msgid|msgstr) "(.*)"$', line)
        if m:
            key = m[1]
            if key == "msgid":
                buf = {"msgid": "", "msgstr": ""}
            buf[key] = m[2]
        elif line.startswith('"') and key:
            buf[key] += line[1:-1]
        elif not line and buf:
            out[unescape(buf["msgid"])] = unescape(buf["msgstr"])
            buf, key = {}, None
    if buf:
        out[unescape(buf["msgid"])] = unescape(buf["msgstr"])
    out.pop("", None)
    return out


def q(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n").replace("\t", "\\t") + '"'


def write_po(entries: list) -> None:
    """entries: [(onde, português, inglês)]"""
    with open(PO, "w", encoding="utf-8") as fh:
        fh.write('msgid ""\nmsgstr ""\n"Language: en\\n"\n"Content-Type: text/plain; charset=UTF-8\\n"\n\n')
        for where, pt, en in entries:
            fh.write(f"#: {where}\nmsgid {q(pt)}\nmsgstr {q(en)}\n\n")


def main() -> int:
    found = collect()
    if "--lista" in sys.argv:
        print(json.dumps(found, ensure_ascii=False, indent=0))
        return 0
    po = read_po()
    missing = [s for s in found if not po.get(s)]
    if "--completa" in sys.argv:
        write_po([(w, s, po.get(s, "")) for s, w in found.items()] + [("(não achado nos arquivos)", s, e) for s, e in po.items() if s not in found])
    # O %d / %s de cada frase tem de ser o mesmo nas duas línguas.
    broken = [s for s, e in po.items() if e and re.findall(r"%[^ %]*?[ds]", s) != re.findall(r"%[^ %]*?[ds]", e)]
    for s in missing:
        print("FALTA  ", found[s], "|", s[:90].replace("\n", " / "))
    for s in broken:
        print("CÓDIGOS", s[:90])
    print(f"{len(found)} textos, {len(missing)} sem tradução, {len(broken)} com %d/%s trocado, {len([s for s in po if s not in found])} a mais no en.po")
    return 1 if missing or broken else 0


if __name__ == "__main__":
    sys.exit(main())
