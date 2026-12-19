"""Desenha as salas das Cavernas (os mapas ASCII desta pasta) numa página HTML, para o dev ver antes de construir.

Uso: python3 tools/levels/cavernas/render_layout.py
Saída: docs/01_game_design/layout_cavernas.html (abra no navegador). Duas vistas:
  1. a área inteira, com as salas nas posições reais (as portas e os poços se encontram);
  2. cada sala ampliada, com legenda.
As posições (OFFSETS) são as do gerador: a sala K1 é a origem e as outras se encaixam pelas portas.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "docs", "01_game_design", "layout_cavernas.html")

# arquivo, nome, deslocamento (coluna, linha) na vista da área
ROOMS = [
    ("../santuario/04_fenda.txt", "S4 Fenda Leste (Santuário)", -108, 2),
    ("01_galeria.txt", "K1 Galeria Refratária", 0, 0),
    ("02_mina.txt", "K2 Mina dos Lapidários", 108, 5),
    ("03_poco.txt", "K3 Poço Cristalino", 192, 13),
    ("04_laboratorio.txt", "K4 Laboratório", 0, 26),
    ("05_criptas.txt", "K5 Criptas Cristalinas", 108, 28),
    ("06_espelhos.txt", "K6 Salão dos Espelhos", 0, 57),
    ("07_coracao.txt", "K7 Coração Refletido", 106, 60),
    ("08_descida.txt", "K8 Descida Fria", 62, 81),
]

# rótulos de saída na vista da área: (coluna, linha globais, texto)
LABELS = [
    (-60, -2, "Praça da Âncora (S2) ←"),
        (150, -36, "↑ Arquivo Silente (Garra) — fechado"),
    (68, 137, "↓ Cidade Afundada (gelo) — fechado"),
    (100, 50, "queda para o chefe"),
]

HTML = """<!DOCTYPE html>
<html lang="pt-BR"><head><meta charset="utf-8"><title>Cavernas de Cristal — layout</title>
<style>
body{margin:0;background:#07080c;color:#cfd6df;font:14px/1.4 Georgia,serif}
h1{font-variant:small-caps;letter-spacing:1px;color:#8db8d8;margin:18px 24px 4px}
h2{font-variant:small-caps;color:#8db8d8;margin:22px 24px 6px;font-size:17px}
p.sub{margin:0 24px 10px;color:#8a95a3}
.wrap{padding:0 24px}
canvas{display:block;background:#07080c}
.rooms{display:flex;flex-wrap:wrap;gap:18px;padding:0 24px 24px}
.room{background:#0c0f15;border:1px solid #1e2733;border-radius:6px;padding:8px}
.room b{color:#8db8d8;font-variant:small-caps}
.legend{display:flex;flex-wrap:wrap;gap:6px 18px;margin:6px 24px 14px;font-size:13px}
.legend span{display:inline-flex;align-items:center;gap:6px}
.sw{width:14px;height:14px;display:inline-block;border-radius:2px}
</style></head><body>
<h1>Cavernas de Cristal — layout (proposta)</h1>
<p class="sub">Gerado de <code>tools/levels/cavernas/*.txt</code> por <code>render_layout.py</code>. 1 quadradinho = 1 tile (32 px no jogo).
Rota até o chefe: S4 → K1 → K4 → K5 → K7. Braço de cima: K1 → K2 (Lapidário) → K3.</p>
<div class="legend" id="legend"></div>
<h2>A área inteira</h2>
<div class="wrap"><canvas id="area"></canvas></div>
<h2>As salas</h2>
<div class="rooms" id="rooms"></div>
<script>
const ROOMS = __ROOMS__;
const LABELS = __LABELS__;
const SOLID = "#BLXZMPY";
const COL = {air:"#1a2330", edge:"#8db8d8", santEdge:"#9a9384", santAir:"#1d1c1a", rock:"#10141b",
  "-":"#b08f5a", L:"#c9d3dc", X:"#3fd1c2", E:"#000000", Z:"#e4f2ff", M:"#9fe6ff", P:"#55c9d9", Y:"#3fd1c2", B:"#777"};
const MARK = {
  p:["#ffffff","Vagante (teste)","circle"], k:["#4fe0cf","Âncora","anchor"], a:["#ffb14a","Veio de Âmbar","drop"],
  r:["#ffe08a","Fragmento de Memória","star"], g:["#9aa8b8","Golem de Cristal","enemy"], f:["#b9f3ff","Eco Retido","enemy"],
  c:["#ff8a3d","Prisma Vigia","enemy"], b:["#ff9a3c","Lapidário (mini-chefe)","boss"], V:["#ff4d5a","Cristal Vivo (chefe)","boss"],
  T:["#e8d6a8","Túmulo das Lâminas","tomb"], n:["#f4f0ff","Nara (lugar)","npc"], w:["#f4f0ff","Elowen (etapa 4)","npc"],
  C:["#f4f0ff","Cálamo (lugar)","npc"], l:["#cdbf9c","Lápide","tomb"]};
const TILES = [["air","Chão/ar (por onde se anda)"],["-","Viga atravessável"],["L","Parede lisa (Garra)"],["X","Cristal grosso (Investida)"],
  ["E","Escuro (Lamparina)"],["Z","Gelo (saída para a Cidade, fechada)"],["M","Cristal que reflete"],["P","Pilar de cristal (quebra)"],["Y","Portão de cristal (abre com o Lapidário)"]];

const leg = document.getElementById("legend");
for (const [k,t] of TILES) leg.innerHTML += `<span><i class="sw" style="background:${COL[k]};${k=='E'?'border:1px solid #555':''}"></i>${t}</span>`;
for (const k in MARK) { if (k=="p") continue; leg.innerHTML += `<span><i class="sw" style="background:${MARK[k][0]};border-radius:50%"></i>${MARK[k][1]}</span>`; }

function parse(room){
  const lines = room.text.split("\\n").filter(l=>l.length);
  const h = lines[0].split(/\\s+/); const c0 = +h[2], r0 = +h[4];
  const cells = new Map(); let minc=1e9,maxc=-1e9,minr=1e9,maxr=-1e9;
  for (let i=1;i<lines.length;i++) for (let j=0;j<lines[i].length;j++){
    const c=c0+j, r=r0+i-1; cells.set(c+","+r, lines[i][j]);
    minc=Math.min(minc,c);maxc=Math.max(maxc,c);minr=Math.min(minr,r);maxr=Math.max(maxr,r);
  }
  return {cells,minc,maxc,minr,maxr};
}
function isOpen(ch){ return ch!==undefined && ch!=="#" && ch!=="B"; }
function drawMark(ctx,ch,x,y,s){
  const m = MARK[ch]; if(!m) return; ctx.fillStyle=m[0]; ctx.strokeStyle="#000"; ctx.lineWidth=Math.max(1,s/6);
  const R = s*({boss:1.6,enemy:1.0,npc:1.0,anchor:1.2,tomb:1.0}[m[2]]||0.8);
  const cx=x+s/2, cy=y+s/2-(["enemy","boss","npc","tomb","anchor"].includes(m[2])?R*0.6:0);
  ctx.beginPath();
  if(m[2]=="boss"||m[2]=="star"){ for(let i=0;i<4;i++){const a=i*Math.PI/2; ctx.lineTo(cx+Math.cos(a)*R,cy+Math.sin(a)*R);} }
  else if(m[2]=="tomb"){ ctx.rect(cx-R*0.6,cy-R,R*1.2,R*1.8); }
  else ctx.arc(cx,cy,R,0,7);
  ctx.closePath(); ctx.fill(); ctx.stroke();
  if(m[2]=="anchor"){ctx.fillStyle="#07080c";ctx.beginPath();ctx.arc(cx,cy,R*0.45,0,7);ctx.fill();}
  if(["enemy","boss","npc"].includes(m[2]) && s>=6){ ctx.fillStyle="#000"; ctx.font=`bold ${Math.round(R*1.2)}px sans-serif`;
    ctx.textAlign="center"; ctx.textBaseline="middle"; ctx.fillText({g:"G",f:"E",c:"P",b:"L",V:"V",n:"N",w:"W",C:"C"}[ch]||"",cx,cy+1); }
}
function drawRoom(ctx, room, P, ox, oy, s, full){
  const sant = room.name.startsWith("S4");
  const edge = sant? COL.santEdge : COL.edge, air = sant? COL.santAir : COL.air;
  for (let r=P.minr;r<=P.maxr;r++) for (let c=P.minc;c<=P.maxc;c++){
    const ch=P.cells.get(c+","+r), x=(c+ox)*s, y=(r+oy)*s;
    if (ch=="#"||ch=="B"){
      let near=false; for(let dr=-1;dr<=1&&!near;dr++)for(let dc=-1;dc<=1;dc++){const n=P.cells.get((c+dc)+","+(r+dr)); if(isOpen(n)&&n!==undefined&&!(n=="#")){near=true;break;}}
      if(near){ctx.fillStyle=edge;ctx.fillRect(x,y,s,s);} else if(full){ctx.fillStyle=COL.rock;ctx.fillRect(x,y,s,s);}
      continue;
    }
    ctx.fillStyle = air; ctx.fillRect(x,y,s,s);
    if (ch=="-"){ctx.fillStyle=COL["-"];ctx.fillRect(x,y,s,Math.max(1,s*0.3));}
    else if (COL[ch] && "LXEZMPY".includes(ch)){ctx.fillStyle=COL[ch];ctx.globalAlpha=(ch=="X"||ch=="Y")?0.75:1;ctx.fillRect(x,y,s,s);ctx.globalAlpha=1;
      if(ch=="L"&&s>=6){ctx.strokeStyle="#7b8794";ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(x+1,y+s-1);ctx.lineTo(x+s-1,y+1);ctx.stroke();}}
  }
  for (const [k,ch] of P.cells){ if(MARK[ch] && (full||ch!="p")){const [c,r]=k.split(",").map(Number); drawMark(ctx,ch,(c+ox)*s,(r+oy)*s,s);} }
}
// vista da área
const parsed = ROOMS.map(r=>parse(r));
let minc=1e9,maxc=-1e9,minr=1e9,maxr=-1e9;
ROOMS.forEach((r,i)=>{const P=parsed[i];minc=Math.min(minc,P.minc+r.dx);maxc=Math.max(maxc,P.maxc+r.dx);minr=Math.min(minr,P.minr+r.dy);maxr=Math.max(maxr,P.maxr+r.dy);});
const S=4, cv=document.getElementById("area"); cv.width=(maxc-minc+1)*S+40; cv.height=(maxr-minr+1)*S+40;
const ctx=cv.getContext("2d"); ctx.translate(20-minc*S,20-minr*S);
ROOMS.forEach((r,i)=>drawRoom(ctx,r,parsed[i],r.dx,r.dy,S,false));
ctx.font="bold 15px Georgia"; ctx.textAlign="left"; ctx.lineWidth=4; ctx.strokeStyle="#07080c"; ctx.lineJoin="round";
ROOMS.forEach((r,i)=>{const P=parsed[i]; ctx.fillStyle=r.name.startsWith("S4")?"#b5ad9a":"#cfe6f7";
  const tx=(P.minc+r.dx+7)*S, ty=(P.minr+r.dy+(r.name.startsWith("K3")||r.name.startsWith("K8")?3:5))*S;
  ctx.strokeText(r.name.split(" (")[0],tx,ty); ctx.fillText(r.name.split(" (")[0],(P.minc+r.dx+7)*S,(P.minr+r.dy+(r.name.startsWith("K3")||r.name.startsWith("K8")?3:5))*S);});
ctx.font="italic 13px Georgia"; ctx.fillStyle="#e6c07a";
for (const [c,r,t] of LABELS) {ctx.strokeText(t,c*S,r*S); ctx.fillText(t,c*S,r*S);}
// salas ampliadas
const box=document.getElementById("rooms");
ROOMS.forEach((r,i)=>{ if(r.name.startsWith("S4")) return; const P=parsed[i]; const s=7;
  const d=document.createElement("div"); d.className="room"; d.innerHTML=`<b>${r.name}</b><br>`;
  const c=document.createElement("canvas"); c.width=(P.maxc-P.minc+1)*s; c.height=(P.maxr-P.minr+1)*s; d.appendChild(c); box.appendChild(d);
  const x=c.getContext("2d"); drawRoom(x,r,P,-P.minc,-P.minr,s,true); });
</script></body></html>
"""


def main() -> None:
    rooms = []
    for f, name, dx, dy in ROOMS:
        with open(os.path.join(HERE, f), encoding="utf-8") as fh:
            rooms.append({"name": name, "dx": dx, "dy": dy, "text": fh.read()})
    page = HTML.replace("__ROOMS__", json.dumps(rooms, ensure_ascii=False)).replace("__LABELS__", json.dumps(LABELS, ensure_ascii=False))
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(page)
    print("ok:", OUT)


if __name__ == "__main__":
    main()
