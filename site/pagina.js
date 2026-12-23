// Ecos do Abismo — a página esqueceu. A luz do visitante devolve a cor; o tempo a leva de novo.
{
const $ = s => document.querySelector(s), $$ = s => [...document.querySelectorAll(s)];
const parado = matchMedia("(prefers-reduced-motion:reduce)").matches;
const limita = (v, a, b) => Math.min(b, Math.max(a, v));
const guarda = (k, v) => { try { return v === undefined ? localStorage.getItem(k) : localStorage.setItem(k, v); } catch { return null; } };

/* ---------- idioma ---------- */
const PT = {};
$$("[data-t]").forEach(e => PT[e.dataset.t] ??= e.innerHTML);
PT.breve = "Demo em breve";
PT.abaixo = "O download fica logo abaixo desta janela";
let ing = (guarda("lingua") || navigator.language || "pt").toLowerCase().startsWith("pt") ? 0 : 1;
let chefe = -1;
const escolhidas = [];

function traduz() {
  document.documentElement.lang = ing ? "en" : "pt-BR";
  $$("[data-t]").forEach(e => { e.innerHTML = (ing ? EN : PT)[e.dataset.t]; });
  $("#lingua").textContent = ing ? "Português" : "English";
  $("#lingua").lang = ing ? "pt-BR" : "en";
  const link = $("#link");
  if (window.LINK_DA_DEMO) $$("a.baixar").forEach(a => { a.href = LINK_DA_DEMO; });
  else link.textContent = (ing ? EN : PT)[window.DENTRO_DO_ITCH ? "abaixo" : "breve"];
  if (window.DENTRO_DO_ITCH) { link.className = "aviso"; link.removeAttribute("href"); }
  $("#controles").innerHTML = CONTROLES.map(([n, t, c]) => `<tr><th scope="row">${n[ing]}</th><td><kbd>${t[ing]}</kbd></td><td><kbd>${c}</kbd></td></tr>`).join("");
  $$("#chefes button").forEach((b, i) => { b.lastChild.textContent = CHEFES[i][4][ing]; });
  $$("#constelacao button").forEach((b, i) => b.setAttribute("aria-label", MEMORIAS[i][3][ing]));
  $$("#ancoras a").forEach((a, i) => {
    const h = partes[i].querySelector("h2");
    const nome = h ? h.textContent : [["Início", "Start"], ["O que se perdeu", "What was lost"]][i]?.[ing] ?? "Demo";
    a.dataset.nome = nome; a.setAttribute("aria-label", nome);
  });
  mostraChefe(); mostraMemoria(escolhidas.at(-1));
}

/* ---------- partes e âncoras ---------- */
const partes = $$("main > section");
$("#ancoras").innerHTML = partes.map(p => `<a href="#${p.id}"></a>`).join("");
const ancoras = $$("#ancoras a");
// a âncora leva ao meio da parte (ou ao começo dela, se não couber na tela)
function vai(i) { const [a, b] = limites[i]; scrollTo({ top: i ? (partes[i].id === "baixar" ? a + H * .02 : partes[i].classList.contains("largo") ? a + partes[i].querySelector("h2").offsetTop - 40 : (a + b - H) / 2) : 0 }); }
addEventListener("click", e => {
  const a = e.target.closest?.('a[href^="#"]'); if (!a) return;
  e.preventDefault(); vai(partes.findIndex(p => "#" + p.id === a.getAttribute("href")));
});
let W, H, alto, limites = [];
const margem = () => W < 760 ? 34 : 74;
const xDe = f => margem() + f * (W - 2 * margem());

function mede() {
  W = document.documentElement.clientWidth; H = innerHeight;
  alto = Math.max(1, document.documentElement.scrollHeight - H);
  limites = partes.map(p => [p.offsetTop, p.offsetTop + p.offsetHeight]);
  limites.forEach(([a, b], i) => {
    const f = limita(i ? ((a + b) / 2 - H / 2) / alto : 0, 0, 1);
    ancoras[i].f = i === partes.length - 1 ? 1 : f;
    ancoras[i].style.left = xDe(ancoras[i].f) + "px";
    ancoras[i].style.setProperty("--desvio", i === 0 ? "-22px" : i > partes.length - 3 ? "-88%" : "-50%");
  });
  dimensiona();
}

/* ---------- som ---------- */
const faixas = {};
let ouvindo = false, tocando = "", temaChefe = "";
const efeito = n => { if (ouvindo) { const a = new Audio(`som/${n}.mp3`); a.volume = .45; a.play().catch(() => {}); } };
function musica(nome) {
  if (!ouvindo) nome = "";
  if (nome === tocando) return;
  tocando = nome;
  if (!nome) return;
  const a = faixas[nome] ??= Object.assign(new Audio(`som/${nome}.mp3`), { loop: true, volume: 0 });
  a.play().catch(() => {});
}
setInterval(() => {
  for (const [n, a] of Object.entries(faixas)) {
    const alvo = n === tocando && !document.hidden ? .55 : 0;
    a.volume = limita(a.volume + Math.sign(alvo - a.volume) * Math.min(.03, Math.abs(alvo - a.volume)), 0, 1);
    if (!alvo && a.volume === 0 && !a.paused) a.pause();
    else if (alvo && a.paused) a.play().catch(() => {});
  }
}, 60);
$("#som").onclick = e => {
  ouvindo = !ouvindo;
  e.currentTarget.setAttribute("aria-pressed", ouvindo);
  musica(temaChefe || partes[atual].dataset.som);
};
$("#lingua").onclick = () => { ing = 1 - ing; guarda("lingua", ing ? "en" : "pt"); traduz(); mede(); };

/* ---------- chefes ---------- */
$("#chefes").innerHTML = CHEFES.map(([f, w, h, n]) =>
  `<button type="button" aria-pressed="false"><i style="--n:${n};aspect-ratio:${w}/${h};background-image:url(img/${f}.webp)"></i><span></span></button>`).join("");
const chefes = $$("#chefes button").map(b => ({ b, i: b.firstChild, luz: .2 }));
function mostraChefe() {
  $("#fala-chefe").textContent = chefe < 0 ? "" : CHEFES[chefe][5][ing];
  chefes.forEach((c, i) => c.b.setAttribute("aria-pressed", i === chefe));
}
chefes.forEach((c, i) => {
  const escuta = () => { if (chefe !== i) { chefe = i; mostraChefe(); if (atual === partes.indexOf($("#guardas"))) { temaChefe = CHEFES[i][0]; musica(temaChefe); } } };
  c.b.onclick = escuta; c.b.onfocus = escuta;
  c.b.onpointerenter = e => { if (e.pointerType === "mouse") escuta(); };
});

/* ---------- memórias ---------- */
$("#constelacao").insertAdjacentHTML("beforeend", MEMORIAS.map(([f]) =>
  `<button type="button" aria-pressed="false"><img src="img/m_${f}.webp" alt=""></button>`).join(""));
const memorias = $$("#constelacao button");
const lugar = i => { const [, x, y] = MEMORIAS[i]; return W < 760 ? [8 + y * .92, x] : [x, y]; };
function mostraMemoria(i) {
  const caixa = $("#lembranca");
  if (i === undefined) { caixa.textContent = ""; return; }
  const [, , , nome, frase] = MEMORIAS[i], b = document.createElement("b"), em = document.createElement("em");
  b.textContent = nome[ing]; em.textContent = frase[ing];
  caixa.replaceChildren(b, em);
}
function liga() {
  memorias.forEach((b, i) => { const [x, y] = lugar(i); b.style.left = x + "%"; b.style.top = y + "%"; b.setAttribute("aria-pressed", escolhidas.includes(i)); });
  const c = $("#constelacao"), path = $("#constelacao path");
  const pontos = escolhidas.map(i => lugar(i)).map(([x, y]) => `${x * c.clientWidth / 100} ${y * c.clientHeight / 100}`);
  path.setAttribute("d", pontos.length > 1 ? "M" + pontos.join("L") + (pontos.length === 3 ? "Z" : "") : "");
  path.classList.remove("liga");
  if (pontos.length > 1) { path.getBoundingClientRect(); path.classList.add("liga"); }
}
memorias.forEach((b, i) => {
  b.onclick = () => {
    const j = escolhidas.indexOf(i);
    if (j >= 0) escolhidas.splice(j, 1); else { escolhidas.push(i); if (escolhidas.length > 3) escolhidas.shift(); efeito("ancora"); }
    mostraMemoria(i); liga();
    const r = b.getBoundingClientRect(); onda(r.x + r.width / 2, r.y + r.height / 2, .5);
  };
  b.onfocus = () => mostraMemoria(i);
  b.onpointerenter = () => mostraMemoria(i);
});

/* ---------- luz do visitante ---------- */
const luz = { x: innerWidth * .5, y: innerHeight * .45, tx: 0, ty: 0, quando: -1e9, forca: 1 };
addEventListener("pointermove", e => { luz.tx = e.clientX; luz.ty = e.clientY; luz.quando = performance.now(); }, { passive: true });
addEventListener("pointerdown", e => { luz.tx = e.clientX; luz.ty = e.clientY; luz.quando = performance.now(); onda(e.clientX, e.clientY, .45); }, { passive: true });
const ondas = [];
const onda = (x, y, ate = 1.3) => { if (!parado) { ondas.push({ x, y, r: 0, ate }); if (ondas.length > 4) ondas.shift(); } };

/* ---------- mundo (WebGL) ---------- */
const tela = $("#mundo");
const gl = tela.getContext("webgl", { antialias: false, alpha: false, powerPreference: "high-performance" });
const FOCO = { colosso: .24, vagante: .27, santuario: .86, vila: .27, ruinas: .3, oficio: .36 }; // o que não pode sumir no celular
const VERT = "attribute vec2 p;varying vec2 v;void main(){v=p*.5+.5;gl_Position=vec4(p,0.,1.);}";
// O que a página lembra: um borrão que a luz pinta e o tempo apaga.
const FRAG_MEMORIA = `precision mediump float;varying vec2 v;uniform sampler2D antes;uniform vec2 a,b;uniform float asp,perde,raio;uniform vec3 on[4];
float seg(vec2 p,vec2 a,vec2 b){vec2 d=b-a;float h=clamp(dot(p-a,d)/max(dot(d,d),1e-5),0.,1.);return length(p-a-d*h);}
void main(){vec2 k=vec2(asp,1.);float m=texture2D(antes,v).r*.997-perde;
float d=seg(v*k,a*k,b*k);m=max(m,smoothstep(raio,raio*.15,d));
for(int i=0;i<4;i++){float r=on[i].z;float q=length((v-on[i].xy)*k);m=max(m,smoothstep(.13,0.,abs(q-r))*step(.001,r)*.95);}
gl_FragColor=vec4(m,0.,0.,1.);}`;
const FRAG_MUNDO = `precision highp float;varying vec2 v;
uniform sampler2D A,B,DA,DB,mem;uniform vec2 res,l;uniform float t,tempo,pa,pb,fa,fb,abre,desce;
float h1(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
vec2 h2(vec2 p){return vec2(h1(p),h1(p+19.7));}
vec2 cobre(vec2 u,float foco){float r=res.x/res.y,i=16./9.;vec2 s=r>i?vec2(1.,i/r):vec2(r/i,1.);
 s*=.94;return vec2(mix(s.x*.5,1.-s.x*.5,clamp((foco-s.x*.5)/max(1.-s.x,1e-3),0.,1.)*step(s.x,.93)+.5*step(.93,s.x)),.5)+(u-.5)*s;}
vec3 cena(sampler2D c,sampler2D d,float p,float foco,float m,vec2 u0){
 foco=clamp(foco,0.,1.);vec2 u=cobre(u0,foco);u.x=clamp(u.x,.0,1.);
 vec2 olho=(l-.5)*vec2(-.034,-.022)+vec2(0.,desce*.02);
 float z=.5;vec2 w=u;if(p>.5){for(int i=0;i<4;i++){z=texture2D(d,w).r;w=u+olho*(z-.35);}}else w=u+olho*.25;
 vec3 cor=texture2D(c,w).rgb;float g=dot(cor,vec3(.3,.59,.11));
 vec2 e=vec2(.006,.009);vec3 n=vec3(0.,0.,1.);
 if(p>.5)n=normalize(vec3((texture2D(d,w-vec2(e.x,0.)).r-texture2D(d,w+vec2(e.x,0.)).r)*2.6,(texture2D(d,w-vec2(0.,e.y)).r-texture2D(d,w+vec2(0.,e.y)).r)*2.6,1.));
 // o traço da pintura também dá relevo
 vec2 q=vec2(1.6/1600.,1.6/900.);float gx=dot(texture2D(c,w+vec2(q.x,0.)).rgb,vec3(.33))-dot(texture2D(c,w-vec2(q.x,0.)).rgb,vec3(.33));
 float gy=dot(texture2D(c,w+vec2(0.,q.y)).rgb,vec3(.33))-dot(texture2D(c,w-vec2(0.,q.y)).rgb,vec3(.33));
 n=normalize(n+vec3(-gx,-gy,0.)*1.6);
 vec2 dl=(l-u0)*vec2(res.x/res.y,1.);float dist=length(dl);
 vec3 L=normalize(vec3(dl,.22));float dif=max(dot(n,L),0.);
 float perto=exp(-dist*dist*9.);
 vec3 cinza=vec3(.80,.90,1.)*(g*g*.34+g*.11);
 vec3 viva=cor*(.86+.16*m)+cor*vec3(.05,.30,.28)*m*.25;
 vec3 r=mix(cinza,viva,smoothstep(0.,.85,m));
 r+=(cor*.8+.05)*vec3(.42,1.,.90)*dif*perto*.75*(1.-g*.65);
 float raso=pow(1.-n.z,1.5);r+=vec3(.35,1.,.88)*raso*dif*perto*1.1;
 r=r/(1.+max(max(r.r,max(r.g,r.b))-.62,0.));return r;}
void main(){
 float asp=res.x/res.y;vec2 k=vec2(asp,1.);float m=texture2D(mem,v).r;
 // estilhaços: a cena se quebra em cacos e cada um vira a próxima
 vec2 g=v*k*6.5,ip=floor(g),fp=fract(g);float d1=9.,d2=9.;vec2 id=vec2(0.);
 if(t>.001&&t<.999){for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));vec2 r=o+h2(ip+o)*.92-fp;float d=dot(r,r);if(d<d1){d2=d1;d1=d;id=ip+o;}else if(d<d2)d2=d;}}
 float ordem=h1(id+3.1)*.55+length((v-l)*k)*.22;float vira=smoothstep(ordem,ordem+.22,t*1.12);if(t<=.001)vira=0.;if(t>=.999)vira=1.;
 float meio=vira*(1.-vira)*4.;vec2 desl=(h2(id+7.)-.5)*.09*meio;
 vec3 c;if(vira<.5)c=cena(A,DA,pa,fa,m,v+desl);else c=cena(B,DB,pb,fb,m,v+desl);
 float borda=smoothstep(.16,0.,sqrt(d2)-sqrt(d1));
 c=c*(1.-meio*.55)+vec3(.35,1.,.86)*borda*meio*.85;
 float vg=length((v-.5)*vec2(1.05,1.));c*=1.-smoothstep(.35,.95,vg)*.75;
 c*=mix(1.,.35,smoothstep(.22,0.,v.y));
 c+=(h1(v*res+fract(tempo)*91.)-.5)*.022;
 gl_FragColor=vec4(c*abre,1.);}`;

let P = {}, mapas = {}, vazio, mem = [], ladoMem = 0, antesL = [.5, .5], abre = parado ? 1 : 0;
function programa(f) {
  const p = gl.createProgram();
  for (const [t, s] of [[gl.VERTEX_SHADER, VERT], [gl.FRAGMENT_SHADER, f]]) {
    const o = gl.createShader(t); gl.shaderSource(o, s); gl.compileShader(o);
    if (!gl.getShaderParameter(o, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(o));
    gl.attachShader(p, o);
  }
  gl.bindAttribLocation(p, 0, "p"); gl.linkProgram(p);
  if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(p));
  const u = {}, n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS);
  for (let i = 0; i < n; i++) { const nome = gl.getActiveUniform(p, i).name; u[nome.replace("[0]", "")] = gl.getUniformLocation(p, nome); }
  return { p, u };
}
function textura(fonte, w, h) {
  const t = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, t);
  for (const [k, v] of [[gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE], [gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
  gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, !!fonte);
  if (fonte) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, fonte);
  else gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
  return t;
}
async function carrega(nome) {
  if (mapas[nome]) return;
  const m = mapas[nome] = { pronto: false }, c = CENAS[nome];
  const abreImg = async s => { const i = new Image(); i.src = s; await i.decode(); return i; };
  try {
    const cor = await abreImg(c.cor), prof = c.prof && await abreImg(c.prof);
    m.cor = textura(cor); m.prof = prof ? textura(prof) : vazio; m.temProf = prof ? 1 : 0; m.pronto = true;
  } catch { delete mapas[nome]; }
}
function preparaGL() {
  P = { mundo: programa(FRAG_MUNDO), memoria: programa(FRAG_MEMORIA) };
  gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
  gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
  gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
  vazio = textura(null, 1, 1); mapas = {};
  mem = [0, 1].map(() => {
    const t = textura(null, 320, 180), f = gl.createFramebuffer();
    gl.bindFramebuffer(gl.FRAMEBUFFER, f); gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0);
    gl.clearColor(0, 0, 0, 1); gl.clear(gl.COLOR_BUFFER_BIT);
    return { t, f };
  });
}
let temGL = !!gl && !!window.CENAS;
if (temGL) try { preparaGL(); } catch (e) { console.warn(e); temGL = false; }
tela.addEventListener("webglcontextlost", e => { e.preventDefault(); temGL = false; });
tela.addEventListener("webglcontextrestored", () => { preparaGL(); temGL = true; });

const ctx = $("#ecos").getContext("2d");
let escala = 1;
function dimensiona() {
  const d = Math.min(devicePixelRatio || 1, 1.5, Math.sqrt(2.6e6 / (W * H)));
  escala = d;
  for (const c of [tela, $("#ecos")]) { const w = Math.round(W * d), h = Math.round(H * d); if (c.width !== w || c.height !== h) { c.width = w; c.height = h; } }
}

let atual = 0, cenaA = 0, mistura = 0;
function ondeEstou(y) {
  const meio = y + H / 2;
  atual = Math.max(0, limites.findIndex(([, b]) => meio < b));
  const f = H * .34; cenaA = atual; mistura = 0;
  const [a, b] = limites[atual];
  if (meio > b - f && atual < partes.length - 1) mistura = (meio - b + f) / (2 * f);
  else if (meio < a + f && atual > 0) { cenaA = atual - 1; mistura = (meio - a + f) / (2 * f); }
}

function desenhaMundo(agora, dt, y) {
  const nomes = [partes[cenaA].dataset.cena, partes[Math.min(cenaA + 1, partes.length - 1)].dataset.cena];
  nomes.forEach(carrega);
  if (partes[cenaA + 2]) carrega(partes[cenaA + 2].dataset.cena);
  let [a, b] = nomes.map(n => mapas[n]?.pronto ? mapas[n] : null);
  if (!a && !b) return;
  const t = !a ? 1 : !b ? 0 : mistura; a ??= b; b ??= a;
  abre = Math.min(1, abre + dt * .9);
  const l = [luz.x / W, 1 - luz.y / H];
  // memória
  const de = mem[ladoMem], para = mem[ladoMem ^= 1];
  let u = P.memoria.u; gl.useProgram(P.memoria.p);
  gl.bindFramebuffer(gl.FRAMEBUFFER, para.f); gl.viewport(0, 0, 320, 180);
  gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, de.t); gl.uniform1i(u.antes, 0);
  gl.uniform2fv(u.a, antesL); gl.uniform2fv(u.b, l); gl.uniform1f(u.asp, W / H);
  esquece += dt; const passo = esquece > .05 ? (esquece = 0, 1 / 255) : 0;
  gl.uniform1f(u.perde, parado ? -1 : passo); gl.uniform1f(u.raio, .25);
  const on = new Float32Array(12);
  ondas.forEach((o, i) => on.set([o.x / W, 1 - o.y / H, o.r], i * 3));
  gl.uniform3fv(u.on, on); gl.drawArrays(gl.TRIANGLES, 0, 3);
  antesL = l;
  // cena
  u = P.mundo.u; gl.useProgram(P.mundo.p);
  gl.bindFramebuffer(gl.FRAMEBUFFER, null); gl.viewport(0, 0, tela.width, tela.height);
  [[a.cor, u.A], [b.cor, u.B], [a.prof, u.DA], [b.prof, u.DB], [para.t, u.mem]].forEach(([tx, loc], i) => { gl.activeTexture(gl.TEXTURE0 + i); gl.bindTexture(gl.TEXTURE_2D, tx); gl.uniform1i(loc, i); });
  gl.uniform2f(u.res, tela.width, tela.height); gl.uniform2fv(u.l, l);
  gl.uniform1f(u.t, t); gl.uniform1f(u.tempo, agora / 1000 % 60);
  gl.uniform1f(u.pa, a.temProf); gl.uniform1f(u.pb, b.temProf);
  gl.uniform1f(u.fa, FOCO[nomes[0]] ?? .5); gl.uniform1f(u.fb, FOCO[nomes[1]] ?? .5);
  const [ini, fim] = limites[atual]; gl.uniform1f(u.desce, limita((y + H / 2 - ini) / (fim - ini) * 2 - 1, -1, 1));
  gl.uniform1f(u.abre, abre); gl.drawArrays(gl.TRIANGLES, 0, 3);
}
let esquece = 0;

/* ---------- ecos: o bando que segue a luz ---------- */
const brilho = document.createElement("canvas"); brilho.width = brilho.height = 64;
{ const c = brilho.getContext("2d"), g = c.createRadialGradient(32, 32, 0, 32, 32, 32);
  g.addColorStop(0, "rgba(235,255,250,1)"); g.addColorStop(.18, "rgba(127,240,220,.75)"); g.addColorStop(.5, "rgba(60,190,175,.16)"); g.addColorStop(1, "rgba(60,190,175,0)");
  c.fillStyle = g; c.fillRect(0, 0, 64, 64); }
const bando = Array.from({ length: innerWidth < 760 ? 34 : 64 }, (_, i) => ({
  x: Math.random() * innerWidth, y: Math.random() * innerHeight, vx: 0, vy: 0, s: Math.random(), perto: i < 26, fase: Math.random() * 7 }));
const dardos = [];
function desenhaEcos(agora, dt) {
  ctx.setTransform(escala, 0, 0, escala, 0, 0); ctx.clearRect(0, 0, W, H);
  ctx.globalCompositeOperation = "lighter";
  const pinta = (x, y, r, a) => { ctx.globalAlpha = a; ctx.drawImage(brilho, x - r, y - r, r * 2, r * 2); };
  const T = agora / 1000, k = Math.min(dt * 60, 3);
  for (const e of bando) {
    if (e.perto) {
      const ang = T * (.5 + e.s) + e.fase, raio = 26 + e.s * 90;
      e.vx += ((luz.x + Math.cos(ang) * raio - e.x) * .006 + (Math.random() - .5) * .25) * k;
      e.vy += ((luz.y + Math.sin(ang * 1.3) * raio * .7 - e.y) * .006 + (Math.random() - .5) * .25) * k;
      e.vx *= .91; e.vy *= .91;
    } else {
      e.vx += (Math.sin(T * .4 + e.fase) * .012) * k; e.vy = -(.18 + e.s * .5); e.vx *= .97;
      if (e.y < -20) { e.y = H + 20; e.x = Math.random() * W; }
      if (e.x < -20) e.x = W + 20; if (e.x > W + 20) e.x = -20;
    }
    e.x += e.vx * k; e.y += e.vy * k;
    // cada eco é um par de asas pequenas
    const v = Math.hypot(e.vx, e.vy), a = Math.atan2(e.vy, e.vx), asa = Math.sin(T * (7 + e.s * 5) + e.fase) * .7, tam = 2.6 + e.s * 3.6;
    pinta(e.x, e.y, 7 + e.s * 9, (e.perto ? .55 : .26) + .2 * Math.sin(T * 2 + e.fase));
    if (e.perto && v > .15) {
      ctx.globalAlpha = .85; ctx.strokeStyle = "#c9fff3"; ctx.lineWidth = 1.3; ctx.beginPath();
      for (const l of [-1, 1]) { ctx.moveTo(e.x, e.y); ctx.lineTo(e.x + Math.cos(a + Math.PI + l * (.6 + asa)) * tam * 1.8, e.y + Math.sin(a + Math.PI + l * (.6 + asa)) * tam * 1.8); }
      ctx.stroke();
    }
  }
  pinta(luz.x, luz.y, 46, .5); pinta(luz.x, luz.y, 13, .95);
  for (const d of dardos) {
    d.x += d.v * dt; d.r += dt * 9;
    pinta(d.x, d.y, 34, .9); pinta(d.x, d.y, 12, 1);
    for (let i = 1; i < 9; i++) pinta(d.x - Math.sign(d.v) * i * 13, d.y + Math.sin(d.r + i) * 5, 13 - i, .6 - i * .06);
  }
  while (dardos.length && (dardos[0].x < -80 || dardos[0].x > W + 80)) dardos.shift();
  ctx.globalAlpha = 1;
}

/* ---------- o Vagante ---------- */
const LINHA = { parado: [0, 4, 5], corre: [1, 6, 11], golpe: [2, 4, 13], magia: [3, 4, 11], descansa: [4, 6, 6] };
const heroi = { x: 0, lado: 1, anim: "parado", q: 0, solto: 0 }, elHeroi = $("#heroi");
function acao(nome) {
  if (heroi.anim === "golpe" || heroi.anim === "magia") return;
  heroi.anim = nome; heroi.q = 0; heroi.solto = 0;
  const y = H - (W < 760 ? 46 : 62);
  if (nome === "golpe") { efeito("golpe"); onda(heroi.x + heroi.lado * 60, y, .55); }
  else { efeito("dardo"); dardos.push({ x: heroi.x + heroi.lado * 30, y, v: heroi.lado * 900, r: 0 }); }
}
elHeroi.onclick = () => acao("golpe");
addEventListener("keydown", e => {
  if (e.ctrlKey || e.metaKey || e.altKey || e.repeat) return;
  const t = e.key.toLowerCase(); if (t === "j") acao("golpe"); if (t === "k") acao("magia");
});
function moveHeroi(dt, y) {
  const alvo = xDe(limita(y / alto, 0, 1)), dx = alvo - heroi.x;
  const passo = parado ? dx : limita(dx * Math.min(1, dt * 7), -1500 * dt, 1500 * dt);
  heroi.x += passo;
  const anda = Math.abs(dx) > 2.5;
  if (anda) heroi.lado = Math.sign(dx);
  const preso = heroi.anim === "golpe" || heroi.anim === "magia";
  if (!preso) {
    heroi.solto = anda ? 0 : heroi.solto + dt;
    const quer = anda ? "corre" : heroi.solto > 6 && !parado ? "descansa" : "parado";
    if (quer !== heroi.anim) { heroi.anim = quer; heroi.q = 0; }
  }
  const [linha, n, vel] = LINHA[heroi.anim];
  heroi.q += dt * vel;
  if (heroi.q >= n) { if (preso) { heroi.anim = "parado"; heroi.q = 0; } else heroi.q = heroi.anim === "descansa" ? n - .01 : heroi.q % n; }
  const [l2] = LINHA[heroi.anim];
  elHeroi.style.transform = `translateX(${heroi.x - elHeroi.offsetWidth / 2}px) scaleX(${heroi.lado})`;
  elHeroi.style.backgroundPosition = `${Math.floor(parado ? 0 : heroi.q) * 20}% ${l2 * 20}%`;
  ancoras.forEach((a, i) => {
    if (!a.acesa && Math.abs(heroi.x - xDe(a.f)) < 16) {
      a.acesa = true; a.classList.add("acesa"); efeito("ancora"); onda(xDe(a.f), H - 40, 1.7);
    }
  });
}

/* ---------- laço ---------- */
let ultimo = performance.now(), parteDoSom = -1;
function quadro(agora) {
  const dt = Math.min((agora - ultimo) / 1000, .05); ultimo = agora;
  const y = scrollY; ondeEstou(y);
  if (agora - luz.quando > 5000) { // ninguém move: o eco passeia sozinho
    luz.tx = W * (.5 + .33 * Math.sin(agora / 2600)); luz.ty = H * (.44 + .22 * Math.sin(agora / 1700 + 1));
  }
  const s = parado ? 1 : Math.min(1, dt * 6); luz.x += (luz.tx - luz.x) * s; luz.y += (luz.ty - luz.y) * s;
  for (const o of ondas) o.r += dt * .8;
  for (let i = ondas.length; i--;) if (ondas[i].r > ondas[i].ate) ondas.splice(i, 1);
  if (atual !== parteDoSom) { parteDoSom = atual; if (partes[atual].id !== "guardas") temaChefe = ""; musica(temaChefe || partes[atual].dataset.som); if (!temGL) tela.style.backgroundImage = `url(img/cena_${partes[atual].dataset.cena}.jpg)`; }
  if (temGL) desenhaMundo(agora, dt, y);
  if (!parado) desenhaEcos(agora, dt);
  moveHeroi(dt, y);
  if (partes[atual].id === "guardas") chefes.forEach((c, i) => {
    const r = c.i.getBoundingClientRect(), d = Math.hypot(luz.x - r.x - r.width / 2, luz.y - r.y - r.height / 2) / (W < 760 ? 210 : 300);
    const quer = Math.max(i === chefe ? .92 : .2, 1.15 * Math.exp(-d * d)); c.luz += (quer - c.luz) * Math.min(1, dt * 5);
    c.i.style.setProperty("--luz", c.luz.toFixed(3));
    const n = CHEFES[i][3]; if (n > 1) c.i.style.backgroundPositionX = `${(parado ? 0 : Math.floor(agora / (n > 2 ? 190 : 620)) % n) * 100 / (n - 1)}%`;
  });
  requestAnimationFrame(quadro);
}
traduz(); mede(); liga();
heroi.x = xDe(limita(scrollY / alto, 0, 1));
luz.tx = W * .32; luz.ty = H * .4;
new ResizeObserver(() => { mede(); liga(); }).observe(document.body);
addEventListener("resize", () => { mede(); liga(); });
document.fonts?.ready.then(mede);
requestAnimationFrame(quadro);
}
