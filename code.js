/*
 * ============================================================================
 *  KUMENDAKI — Figma Plugin Generator (code.js)
 *  Design System + 11 Layar + Vector Art + Prototype Wiring
 *  "Topographic Field Journal & Expedition Telemetry"
 *
 *  100% offline: tidak ada fetch jaringan, tidak ada require()/import.
 *  Jalankan sekali di Figma Desktop: Plugins > Development > Import plugin
 *  from manifest… > pilih manifest.json > jalankan "KUMENDAKI Generator".
 * ============================================================================
 */

'use strict';

/* ---------------------------------------------------------------------------
 * 1. KONSTANTA LAYOUT & TOKEN
 * ------------------------------------------------------------------------- */

const W = 393;            // lebar semua layar mobile
const PAD = 20;           // padding horizontal konten
const INNER = W - PAD * 2; // 353 — lebar konten

// 12 token warna resmi (didaftarkan sebagai Figma Paint Styles)
const PAINT_TOKENS = [
  ['Brand/Deep-Pine', '#16302B', 'Header utama, jangkar brand, kanvas tumbler'],
  ['Brand/Forest-Moss', '#284B3E', 'Aksen sekunder, pill status aman'],
  ['Signal/Rescue-Orange', '#E85D2A', 'CTA utama, jalur GPS aktif, check-in puncak'],
  ['Signal/Amber-Advisory', '#D97706', 'Peringatan cuaca & ketinggian'],
  ['Alert/Magma-Crimson', '#C81E1E', 'Gerbang blacklist vulkanik, pemicu darurat P3K'],
  ['Surface/Topo-Alabaster', '#F6F4EE', 'Latar utama mode siang'],
  ['Surface/Card-Paper', '#FFFFFF', 'Kartu terangkat + hairline #DFD9CE'],
  ['Surface/Inset-Sand', '#ECE7DC', 'Input, track segmented, kontainer sekunder'],
  ['Ink/Obsidian', '#141A18', 'Teks utama kontras tinggi'],
  ['Ink/Muted-Slate', '#5C6662', 'Metadata & caption sekunder'],
  ['Telemetry/OLED-Void', '#0B0E0D', 'Mode gelap hemat baterai (GPS aktif & darurat)'],
  ['Telemetry/Phosphorus-Lime', '#A3E635', 'Checkpoint selesai, indikator GPS lock'],
];

// Alias warna yang dipakai di kode
const C = {
  pine: '#16302B', moss: '#284B3E', orange: '#E85D2A', amber: '#D97706',
  crimson: '#C81E1E', alabaster: '#F6F4EE', paper: '#FFFFFF', sand: '#ECE7DC',
  ink: '#141A18', slate: '#5C6662', void: '#0B0E0D', lime: '#A3E635',
  // warna pendukung (bukan token, turunan untuk detail)
  hairline: '#DFD9CE', glow: '#FF6B35', contourDark: '#1A2421',
  voidCard: '#141A18', voidLine: '#26302C', mist: '#C9D1CD', dimText: '#8A9590',
  orangeTint: '#FBE9E1', amberTint: '#FDF1DE', crimsonTint: '#FBE4E2', mossTint: '#E3ECE6',
};

// 9 gaya teks resmi (didaftarkan sebagai Figma Text Styles)
const TYPE = {
  'Display/Hero': { font: 'dBold', size: 28, lh: 34, ls: -3 },
  'Heading/H1': { font: 'dBold', size: 22, lh: 28, ls: -2 },
  'Heading/H2': { font: 'dSemi', size: 17, lh: 22, ls: -1.5 },
  'Body/Default': { font: 'dReg', size: 14, lh: 20, ls: 0 },
  'Body/Strong': { font: 'dSemi', size: 14, lh: 20, ls: 0 },
  'Caption/Micro': { font: 'dMed', size: 11, lh: 14, ls: 2 },
  'Mono/Altitude-Hero': { font: 'mBold', size: 26, lh: 30, ls: 0 },
  'Mono/Stat': { font: 'mBold', size: 14, lh: 18, ls: 0 },
  'Mono/Tag': { font: 'mMed', size: 11, lh: 14, ls: 0 },
};

const TYPE_DESC = {
  'Display/Hero': 'Plus Jakarta Sans Bold 28/34, -3%',
  'Heading/H1': 'Plus Jakarta Sans Bold 22/28, -2%',
  'Heading/H2': 'Plus Jakarta Sans SemiBold 17/22, -1.5%',
  'Body/Default': 'Plus Jakarta Sans Regular 14/20',
  'Body/Strong': 'Plus Jakarta Sans SemiBold 14/20',
  'Caption/Micro': 'Plus Jakarta Sans Medium 11/14, +2%',
  'Mono/Altitude-Hero': 'JetBrains Mono Bold 26/30 — ketinggian & timer',
  'Mono/Stat': 'JetBrains Mono Bold 14/18 — ongkos, jarak, koordinat',
  'Mono/Tag': 'JetBrains Mono Medium 11/14 — POS, LEVEL, GPS lock',
};

/* ---------------------------------------------------------------------------
 * 2. STATE GLOBAL
 * ------------------------------------------------------------------------- */

const FONT = {};               // kunci → FontName yang benar-benar termuat
let AVAILABLE = null;          // Set "family|style" dari listAvailableFontsAsync
const PAINT_STYLE_BY_HEX = {}; // '#16302B' → PaintStyle
const TEXT_STYLES = {};        // 'Heading/H1' → TextStyle
const WIRES = [];              // antrean wiring prototype
const LOG = [];                // peringatan non-fatal
let SVG_UID = 0;               // id unik untuk <defs> SVG

function warn(msg, e) {
  const line = msg + (e ? ': ' + (e && e.message ? e.message : String(e)) : '');
  LOG.push(line);
  try { console.warn('[KUMENDAKI] ' + line); } catch (err) { /* abaikan */ }
}

/* ---------------------------------------------------------------------------
 * 3. UTILITAS WARNA & ANGKA
 * ------------------------------------------------------------------------- */

function rgb(hex) {
  const h = hex.replace('#', '');
  return {
    r: parseInt(h.slice(0, 2), 16) / 255,
    g: parseInt(h.slice(2, 4), 16) / 255,
    b: parseInt(h.slice(4, 6), 16) / 255,
  };
}

function solid(hex, opacity) {
  const p = { type: 'SOLID', color: rgb(hex) };
  if (opacity !== undefined && opacity !== null && opacity !== 1) p.opacity = opacity;
  return p;
}

// pembulatan 1 desimal untuk string SVG
function n1(v) { return Math.round(v * 10) / 10; }

// PRNG deterministik (mulberry32) → hasil art selalu sama tiap run
function rng(seed) {
  let a = seed >>> 0;
  return function () {
    a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

/* ---------------------------------------------------------------------------
 * 4. FONT LOADER ANTI-CRASH
 * ------------------------------------------------------------------------- */

const STYLE_ALIASES = {
  Regular: ['Regular', 'Book', 'Normal'],
  Medium: ['Medium'],
  SemiBold: ['SemiBold', 'Semi Bold', 'Semibold', 'Demi Bold', 'DemiBold'],
  Bold: ['Bold'],
  ExtraBold: ['ExtraBold', 'Extra Bold', 'Extrabold', 'Heavy', 'Black'],
};
const STYLE_DEGRADE = { ExtraBold: 'Bold', SemiBold: 'Bold', Medium: 'Regular', Bold: 'Regular', Regular: 'Regular' };

function styleVariants(style) { return STYLE_ALIASES[style] || [style]; }

/**
 * Memuat font dengan aman. Urutan percobaan:
 * family+style → fallbackFamily+fallbackStyle → versi lebih tipis →
 * Inter Regular → Roboto Regular. Tidak pernah melempar error.
 * @returns {Promise<FontName|null>}
 */
async function loadSafeFont(family, style, fallbackFamily, fallbackStyle) {
  const tries = [];
  styleVariants(style).forEach(s => tries.push({ family: family, style: s }));
  styleVariants(fallbackStyle).forEach(s => tries.push({ family: fallbackFamily, style: s }));
  styleVariants(STYLE_DEGRADE[style]).forEach(s => tries.push({ family: family, style: s }));
  styleVariants(STYLE_DEGRADE[fallbackStyle]).forEach(s => tries.push({ family: fallbackFamily, style: s }));
  tries.push({ family: 'Inter', style: 'Regular' }, { family: 'Roboto', style: 'Regular' });

  for (const f of tries) {
    if (AVAILABLE && !AVAILABLE.has(f.family + '|' + f.style)) continue;
    try {
      await figma.loadFontAsync(f);
      return f;
    } catch (e) { /* coba kandidat berikutnya */ }
  }
  // Daftar font tidak bisa dipercaya → coba ulang tanpa filter
  if (AVAILABLE) {
    for (const f of tries) {
      try { await figma.loadFontAsync(f); return f; } catch (e) { /* lanjut */ }
    }
  }
  return null;
}

async function initFonts() {
  try {
    const list = await figma.listAvailableFontsAsync();
    AVAILABLE = new Set(list.map(f => f.fontName.family + '|' + f.fontName.style));
  } catch (e) {
    AVAILABLE = null;
    warn('listAvailableFontsAsync gagal, memakai mode coba-langsung', e);
  }

  // Font default text node baru adalah Inter Regular → muat dulu
  FONT.base = await loadSafeFont('Inter', 'Regular', 'Roboto', 'Regular');

  FONT.dReg = await loadSafeFont('Plus Jakarta Sans', 'Regular', 'Inter', 'Regular');
  FONT.dMed = await loadSafeFont('Plus Jakarta Sans', 'Medium', 'Inter', 'Medium');
  FONT.dSemi = await loadSafeFont('Plus Jakarta Sans', 'SemiBold', 'Inter', 'SemiBold');
  FONT.dBold = await loadSafeFont('Plus Jakarta Sans', 'Bold', 'Inter', 'Bold');
  FONT.dXBold = await loadSafeFont('Plus Jakarta Sans', 'ExtraBold', 'Inter', 'ExtraBold');
  FONT.mReg = await loadSafeFont('JetBrains Mono', 'Regular', 'Roboto Mono', 'Regular');
  FONT.mMed = await loadSafeFont('JetBrains Mono', 'Medium', 'Roboto Mono', 'Medium');
  FONT.mBold = await loadSafeFont('JetBrains Mono', 'Bold', 'Roboto Mono', 'Bold');

  // Jaring pengaman terakhir: pakai font apa pun yang termuat
  let any = null;
  for (const k of Object.keys(FONT)) if (FONT[k]) { any = FONT[k]; break; }
  if (!any && AVAILABLE) {
    const first = Array.from(AVAILABLE)[0];
    if (first) {
      const parts = first.split('|');
      try { await figma.loadFontAsync({ family: parts[0], style: parts[1] }); any = { family: parts[0], style: parts[1] }; } catch (e) { /* abaikan */ }
    }
  }
  if (!any) throw new Error('Tidak ada font yang bisa dimuat di perangkat ini.');
  for (const k of Object.keys(FONT)) if (!FONT[k]) { FONT[k] = any; warn('Font ' + k + ' tidak tersedia, memakai ' + any.family); }
}

/* ---------------------------------------------------------------------------
 * 5. REGISTRASI LOCAL STYLES (Paint & Text)
 * ------------------------------------------------------------------------- */

async function getLocalStyles(kind) {
  try {
    return kind === 'paint' ? await figma.getLocalPaintStylesAsync() : await figma.getLocalTextStylesAsync();
  } catch (e) {
    try { return kind === 'paint' ? figma.getLocalPaintStyles() : figma.getLocalTextStyles(); } catch (e2) { return []; }
  }
}

async function registerStyles() {
  const existingPaint = await getLocalStyles('paint');
  for (const [name, hex, desc] of PAINT_TOKENS) {
    try {
      let st = existingPaint.find(s => s.name === name);
      if (!st) st = figma.createPaintStyle();
      st.name = name;
      st.paints = [solid(hex)];
      st.description = desc + ' — ' + hex;
      PAINT_STYLE_BY_HEX[hex.toUpperCase()] = st;
    } catch (e) { warn('Paint style ' + name, e); }
  }

  const existingText = await getLocalStyles('text');
  for (const name of Object.keys(TYPE)) {
    const def = TYPE[name];
    try {
      let st = existingText.find(s => s.name === name);
      if (!st) st = figma.createTextStyle();
      st.name = name;
      st.fontName = FONT[def.font];
      st.fontSize = def.size;
      st.lineHeight = { value: def.lh, unit: 'PIXELS' };
      st.letterSpacing = { value: def.ls, unit: 'PERCENT' };
      st.description = TYPE_DESC[name] + (FONT[def.font].family !== (def.font[0] === 'm' ? 'JetBrains Mono' : 'Plus Jakarta Sans') ? ' (fallback: ' + FONT[def.font].family + ')' : '');
      TEXT_STYLES[name] = st;
    } catch (e) { warn('Text style ' + name, e); }
  }
}

async function linkFillStyle(node, style) {
  try {
    if (typeof node.setFillStyleIdAsync === 'function') { await node.setFillStyleIdAsync(style.id); return; }
  } catch (e) { /* fallback ke setter lama */ }
  try { node.fillStyleId = style.id; } catch (e) { /* fill sudah di-set manual, aman */ }
}

async function linkTextStyle(node, style) {
  try {
    if (typeof node.setTextStyleIdAsync === 'function') { await node.setTextStyleIdAsync(style.id); return; }
  } catch (e) { /* fallback */ }
  try { node.textStyleId = style.id; } catch (e) { /* properti sudah di-set manual */ }
}

/* ---------------------------------------------------------------------------
 * 6. PRIMITIF NODE
 * ------------------------------------------------------------------------- */

// Isi node dengan warna; kalau warnanya token & opasitas penuh → tautkan Paint Style
async function paint(node, hex, opacity) {
  if (!hex) { node.fills = []; return; }
  node.fills = [solid(hex, opacity)];
  const op = (opacity === undefined || opacity === null) ? 1 : opacity;
  const st = PAINT_STYLE_BY_HEX[hex.toUpperCase()];
  // teks tidak ditautkan ke token Surface/* (token permukaan, bukan warna tinta)
  if (st && op === 1 && !(node.type === 'TEXT' && st.name.indexOf('Surface/') === 0)) await linkFillStyle(node, st);
}

function stroke(node, hex, weight, opacity, align, dash) {
  node.strokes = [solid(hex, opacity)];
  node.strokeWeight = weight || 1;
  try { node.strokeAlign = align || 'INSIDE'; } catch (e) { /* vector tertentu */ }
  if (dash) { try { node.dashPattern = dash; } catch (e) { /* abaikan */ } }
}

function shadow(y, blur, alpha, hex, spread) {
  const c = rgb(hex || C.pine);
  return {
    type: 'DROP_SHADOW', color: { r: c.r, g: c.g, b: c.b, a: alpha },
    offset: { x: 0, y: y }, radius: blur, spread: spread || 0,
    visible: true, blendMode: 'NORMAL',
  };
}

function bgBlur(radius) {
  return { type: 'BACKGROUND_BLUR', radius: radius, visible: true, blurType: 'NORMAL' };
}

// Set efek dengan fallback (API lama tidak kenal `blurType`)
function setEffects(node, effects) {
  try { node.effects = effects; return; } catch (e) { /* coba tanpa blurType */ }
  try {
    node.effects = effects.map(ef => { const c = Object.assign({}, ef); delete c.blurType; return c; });
  } catch (e) { warn('Efek gagal di ' + node.name, e); }
}

function isAL(n) { return !!(n && n.layoutMode && n.layoutMode !== 'NONE'); }

function legacySize(node, mode, axis) {
  const p = node.parent;
  try {
    if (mode === 'FILL' && isAL(p)) {
      const parentH = p.layoutMode === 'HORIZONTAL';
      if ((axis === 'H') === parentH) node.layoutGrow = 1; else node.layoutAlign = 'STRETCH';
    } else if (mode === 'HUG') {
      if (node.type === 'TEXT') node.textAutoResize = axis === 'H' ? 'WIDTH_AND_HEIGHT' : 'HEIGHT';
      else if (isAL(node)) {
        const selfH = node.layoutMode === 'HORIZONTAL';
        if ((axis === 'H') === selfH) node.primaryAxisSizingMode = 'AUTO'; else node.counterAxisSizingMode = 'AUTO';
      }
    } else if (mode === 'FIXED' && isAL(node)) {
      const selfH = node.layoutMode === 'HORIZONTAL';
      if ((axis === 'H') === selfH) node.primaryAxisSizingMode = 'FIXED'; else node.counterAxisSizingMode = 'FIXED';
    }
  } catch (e) { warn('Sizing ' + node.name, e); }
}

function sizeH(node, mode) {
  try { node.layoutSizingHorizontal = mode; } catch (e) { legacySize(node, mode, 'H'); }
}
function sizeV(node, mode) {
  try { node.layoutSizingVertical = mode; } catch (e) { legacySize(node, mode, 'V'); }
}

// Posisi absolut (termasuk di dalam auto-layout)
function abs(node, x, y) {
  if (isAL(node.parent)) node.layoutPositioning = 'ABSOLUTE';
  node.x = x;
  node.y = y;
}

function pads(p) {
  if (p === undefined || p === null) return [0, 0, 0, 0];
  if (typeof p === 'number') return [p, p, p, p];
  if (p.length === 2) return [p[0], p[1], p[0], p[1]];
  return p;
}

function setRadius(node, r) {
  if (Array.isArray(r)) {
    node.topLeftRadius = r[0]; node.topRightRadius = r[1];
    node.bottomRightRadius = r[2]; node.bottomLeftRadius = r[3];
  } else node.cornerRadius = r;
}

/**
 * Frame serbaguna.
 * o.dir 'H'|'V' → auto-layout. o.w/o.h: angka (fixed) | 'fill' | undefined (hug).
 */
async function F(parent, o) {
  o = o || {};
  const f = figma.createFrame();
  f.name = o.name || 'Frame';
  f.fills = [];
  f.clipsContent = !!o.clip;
  if (o.dir) {
    f.layoutMode = o.dir === 'H' ? 'HORIZONTAL' : 'VERTICAL';
    f.itemSpacing = o.gap || 0;
    const p = pads(o.pad);
    f.paddingTop = p[0]; f.paddingRight = p[1]; f.paddingBottom = p[2]; f.paddingLeft = p[3];
    f.primaryAxisAlignItems = o.justify || 'MIN';
    f.counterAxisAlignItems = o.align || 'MIN';
    if (o.wrap) {
      try { f.layoutWrap = 'WRAP'; f.counterAxisSpacing = o.wrapGap !== undefined ? o.wrapGap : (o.gap || 0); } catch (e) {
        // versi Figma lama: tanpa wrap → susun vertikal agar tidak terpotong
        warn('layoutWrap tidak didukung, memakai susunan vertikal', e);
        f.layoutMode = 'VERTICAL';
      }
    }
  }
  const w = typeof o.w === 'number' ? o.w : null;
  const h = typeof o.h === 'number' ? o.h : null;
  if (w !== null || h !== null) f.resize(w !== null ? w : 100, h !== null ? h : 100);
  if (parent) parent.appendChild(f);
  if (o.dir) {
    sizeH(f, w !== null ? 'FIXED' : (o.w === 'fill' && isAL(parent) ? 'FILL' : 'HUG'));
    sizeV(f, h !== null ? 'FIXED' : (o.h === 'fill' && isAL(parent) ? 'FILL' : 'HUG'));
  } else {
    if (o.w === 'fill' && isAL(parent)) sizeH(f, 'FILL');
    if (o.h === 'fill' && isAL(parent)) sizeV(f, 'FILL');
  }
  if (o.grow && isAL(parent)) f.layoutGrow = 1;
  if (o.fill) await paint(f, o.fill, o.fillOpacity);
  if (o.stroke) stroke(f, o.stroke, o.strokeW || 1, o.strokeOpacity, o.strokeAlign, o.dash);
  if (o.radius !== undefined) setRadius(f, o.radius);
  if (o.effects) setEffects(f, o.effects);
  if (o.opacity !== undefined) f.opacity = o.opacity;
  if (o.x !== undefined && parent) abs(f, o.x, o.y || 0);
  return f;
}

async function R(parent, o) {
  const r = figma.createRectangle();
  r.name = o.name || 'Rect';
  r.resize(Math.max(0.01, o.w), Math.max(0.01, o.h));
  if (parent) parent.appendChild(r);
  if (o.fill) await paint(r, o.fill, o.fillOpacity); else r.fills = [];
  if (o.stroke) stroke(r, o.stroke, o.strokeW || 1, o.strokeOpacity, o.strokeAlign, o.dash);
  if (o.radius !== undefined) setRadius(r, o.radius);
  if (o.wFill && isAL(parent)) sizeH(r, 'FILL');
  if (o.grow && isAL(parent)) r.layoutGrow = 1;
  if (o.x !== undefined && parent) abs(r, o.x, o.y || 0);
  return r;
}

async function E(parent, o) {
  const e = figma.createEllipse();
  e.name = o.name || 'Dot';
  e.resize(o.size, o.size);
  if (parent) parent.appendChild(e);
  if (o.fill) await paint(e, o.fill, o.fillOpacity); else e.fills = [];
  if (o.stroke) stroke(e, o.stroke, o.strokeW || 1, o.strokeOpacity, o.strokeAlign || 'CENTER', o.dash);
  if (o.effects) setEffects(e, o.effects);
  if (o.x !== undefined && parent) abs(e, o.x, o.y || 0);
  return e;
}

/**
 * Text node. styleKey = nama Text Style. o: {size, lh, ls, font, width, fill(bool),
 * align, upper, opacity, x, y, name}. Kalau tidak ada override → ditautkan ke Text Style.
 */
async function T(parent, chars, styleKey, color, o) {
  o = o || {};
  const def = TYPE[styleKey];
  const t = figma.createText();
  t.fontName = FONT[o.font || def.font];
  t.characters = String(chars);
  const size = o.size || def.size;
  t.fontSize = size;
  const lh = o.lh || (o.size ? Math.round(o.size * def.lh / def.size) : def.lh);
  t.lineHeight = { value: lh, unit: 'PIXELS' };
  t.letterSpacing = { value: o.ls !== undefined ? o.ls : def.ls, unit: 'PERCENT' };
  if (o.upper) t.textCase = 'UPPER';
  if (o.align) t.textAlignHorizontal = o.align;
  await paint(t, color || C.ink, o.opacity);
  const overridden = !!(o.size || o.font || o.lh || o.ls !== undefined || o.upper);
  if (!overridden && TEXT_STYLES[styleKey]) await linkTextStyle(t, TEXT_STYLES[styleKey]);
  t.name = o.name || String(chars).slice(0, 48);
  if (parent) parent.appendChild(t);
  if (o.width) {
    t.resize(o.width, Math.max(1, t.height));
    t.textAutoResize = 'HEIGHT';
  } else if (o.fill && isAL(parent)) {
    sizeH(t, 'FILL');
    t.textAutoResize = 'HEIGHT';
  } else {
    t.textAutoResize = 'WIDTH_AND_HEIGHT';
  }
  if (o.grow && isAL(parent)) t.layoutGrow = 1;
  if (o.x !== undefined && parent) abs(t, o.x, o.y || 0);
  return t;
}

// Node dari SVG + fallback rectangle kalau parsing gagal
function svgNode(parent, svg, name, x, y) {
  let n;
  try {
    n = figma.createNodeFromSvg(svg);
  } catch (e) {
    warn('SVG gagal di-import: ' + name, e);
    n = figma.createFrame();
    const mw = /width="([\d.]+)"/.exec(svg), mh = /height="([\d.]+)"/.exec(svg);
    n.resize(mw ? Math.max(1, parseFloat(mw[1])) : 24, mh ? Math.max(1, parseFloat(mh[1])) : 24);
    n.fills = [solid(C.sand)];
  }
  n.name = name || 'Vector Art';
  if (parent) parent.appendChild(n);
  if (x !== undefined && parent) abs(n, x, y || 0);
  return n;
}

// Rotasi di sekitar titik pusat (cx, cy) — relativeTransform manual
function placeRotated(node, cx, cy, deg) {
  const a = deg * Math.PI / 180, c = Math.cos(a), s = Math.sin(a);
  const hw = node.width / 2, hh = node.height / 2;
  const tx = cx - (c * hw + s * hh);
  const ty = cy - (-s * hw + c * hh);
  node.relativeTransform = [[c, s, tx], [-s, c, ty]];
}

// Antrean wiring prototype (di-resolve setelah semua layar dibuat)
function wire(node, dest, transition) {
  WIRES.push({ node: node, dest: dest, transition: transition || 'SMART_ANIMATE' });
}

/* ---------------------------------------------------------------------------
 * 7. SVG VECTOR ART ENGINE
 * ------------------------------------------------------------------------- */

const SVG_NS = 'xmlns="http://www.w3.org/2000/svg"';

function svgOpen(w, h) {
  return '<svg ' + SVG_NS + ' width="' + n1(w) + '" height="' + n1(h) + '" viewBox="0 0 ' + n1(w) + ' ' + n1(h) + '" fill="none">';
}

// Kurva Catmull-Rom tertutup → cubic bezier
function smoothClosed(pts) {
  const n = pts.length;
  let d = 'M' + n1(pts[0][0]) + ' ' + n1(pts[0][1]);
  for (let i = 0; i < n; i++) {
    const p0 = pts[(i - 1 + n) % n], p1 = pts[i], p2 = pts[(i + 1) % n], p3 = pts[(i + 2) % n];
    const c1x = p1[0] + (p2[0] - p0[0]) / 6, c1y = p1[1] + (p2[1] - p0[1]) / 6;
    const c2x = p2[0] - (p3[0] - p1[0]) / 6, c2y = p2[1] - (p3[1] - p1[1]) / 6;
    d += ' C' + n1(c1x) + ' ' + n1(c1y) + ' ' + n1(c2x) + ' ' + n1(c2y) + ' ' + n1(p2[0]) + ' ' + n1(p2[1]);
  }
  return d + ' Z';
}

// Kurva Catmull-Rom terbuka (ujung di-clamp)
function smoothOpen(pts, moveTo) {
  const n = pts.length;
  let d = (moveTo === false ? ' L' : 'M') + n1(pts[0][0]) + ' ' + n1(pts[0][1]);
  for (let i = 0; i < n - 1; i++) {
    const p0 = pts[Math.max(0, i - 1)], p1 = pts[i], p2 = pts[i + 1], p3 = pts[Math.min(n - 1, i + 2)];
    const c1x = p1[0] + (p2[0] - p0[0]) / 6, c1y = p1[1] + (p2[1] - p0[1]) / 6;
    const c2x = p2[0] - (p3[0] - p1[0]) / 6, c2y = p2[1] - (p3[1] - p1[1]) / 6;
    d += ' C' + n1(c1x) + ' ' + n1(c1y) + ' ' + n1(c2x) + ' ' + n1(c2y) + ' ' + n1(p2[0]) + ' ' + n1(p2[1]);
  }
  return d;
}

/* ---------- 7a. Ikon garis (grid 24) ---------- */

const ICONS = {
  compass: '<circle cx="12" cy="12" r="9"/><path d="M15.5 8.5L13.5 13.5L8.5 15.5L10.5 10.5Z"/>',
  backpack: '<path d="M7 9a5 5 0 0 1 10 0v10a2 2 0 0 1-2 2H9a2 2 0 0 1-2-2Z"/><path d="M10 4.5V3h4v1.5"/><path d="M9.5 13h5v4h-5Z"/>',
  route: '<circle cx="6" cy="19" r="2"/><circle cx="18" cy="5" r="2"/><path d="M8 19h7a3.5 3.5 0 0 0 0-7H9a3.5 3.5 0 0 1 0-7h7"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  back: '<path d="M15 5l-7 7 7 7"/>',
  bookmark: '<path d="M6 3h12v18l-6-4-6 4Z"/>',
  download: '<path d="M12 3v12M7 10l5 5 5-5M5 21h14"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/>',
  sliders: '<path d="M4 6h10M18 6h2M4 12h4M12 12h8M4 18h12"/><circle cx="16" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="18" cy="18" r="2"/>',
  pin: '<path d="M12 21s-7-6.2-7-12a7 7 0 0 1 14 0c0 5.8-7 12-7 12Z"/><circle cx="12" cy="9" r="2.5"/>',
  lock: '<rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
  pause: '<path d="M9 5v14M15 5v14"/>',
  copy: '<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15V6a2 2 0 0 1 2-2h8"/>',
  share: '<path d="M12 3v12M7 8l5-5 5 5"/><path d="M5 13v6a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-6"/>',
  check: '<path d="M5 12.5l4.5 4.5L19 7"/>',
  shield: '<path d="M12 3l8 3v6c0 4.5-3.4 8-8 9-4.6-1-8-4.5-8-9V6Z"/><path d="M8.5 12l2.5 2.5 4.5-5"/>',
  train: '<rect x="5" y="3" width="14" height="14" rx="3"/><path d="M5 11h14M9 21l-2-3M15 21l2-3"/><circle cx="9" cy="14" r="0.8"/><circle cx="15" cy="14" r="0.8"/>',
  bus: '<rect x="4" y="4" width="16" height="13" rx="2"/><path d="M4 10h16M7 20v-3M17 20v-3"/>',
  moto: '<circle cx="6" cy="17" r="3"/><circle cx="18" cy="17" r="3"/><path d="M6 17l4-6h5l3 6M13 7h3l2 4"/>',
  wind: '<path d="M3 8h11a3 3 0 1 0-3-3M3 12h15a3 3 0 1 1-3 3M3 16h7"/>',
  alert: '<path d="M12 3l10 18H2Z"/><path d="M12 10v5"/><circle cx="12" cy="18" r="0.6"/>',
  chevron: '<path d="M9 5l7 7-7 7"/>',
  trash: '<path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13"/>',
  flag: '<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>',
  rotate: '<path d="M20 12a8 8 0 1 1-2.3-5.6M20 4v5h-5"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  palette: '<path d="M12 3a9 9 0 1 0 0 18c1.5 0 2-1 2-2s-1-1.5-1-2.5 1-2 2-2h2a4 4 0 0 0 4-4c0-4.5-4-7.5-9-7.5Z"/><circle cx="7.5" cy="11" r="1"/><circle cx="10" cy="7" r="1"/><circle cx="15" cy="7" r="1"/>',
  camera: '<path d="M4 8h3l2-3h6l2 3h3v11H4Z"/><circle cx="12" cy="13" r="3.5"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  settings: '<circle cx="12" cy="12" r="3"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M4.9 4.9L7 7M17 17l2.1 2.1M4.9 19.1L7 17M17 7l2.1-2.1"/>',
  radio: '<rect x="7" y="6" width="10" height="16" rx="2"/><path d="M10 6V2M10 11h4M10 15h4"/>',
  gps: '<circle cx="12" cy="12" r="3"/><circle cx="12" cy="12" r="8"/><path d="M12 1v3M12 20v3M1 12h3M20 12h3"/>',
  phone: '<path d="M5 3h4l2 5-2.5 1.5a11 11 0 0 0 6 6L16 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 5a2 2 0 0 1 2-2Z"/>',
  cloudSync: '<path d="M7 18a4.5 4.5 0 0 1-.5-9 6 6 0 0 1 11.5 1.5A4 4 0 0 1 17.5 18"/><path d="M12 12v8M9 17l3 3 3-3"/>',
  more: '<circle cx="12" cy="5" r="1"/><circle cx="12" cy="12" r="1"/><circle cx="12" cy="19" r="1"/>',
  arrowRight: '<path d="M5 12h14M13 6l6 6-6 6"/>',
  thermo: '<path d="M10 4a2 2 0 0 1 4 0v10a4 4 0 1 1-4 0Z"/><path d="M12 9v7"/>',
  image: '<rect x="3" y="4" width="18" height="16" rx="2"/><circle cx="8.5" cy="9.5" r="1.5"/><path d="M21 16l-5-5-9 9"/>',
};

function iconSvg(name, size, color, sw) {
  const s = size / 24;
  const body = ICONS[name] || ICONS.compass;
  return svgOpen(size, size) +
    '<g transform="scale(' + n1(s * 1000) / 1000 + ')" stroke="' + color + '" stroke-width="' + (sw || 2) +
    '" stroke-linecap="round" stroke-linejoin="round" fill="none">' + body + '</g></svg>';
}

function icon(parent, name, size, color, sw) {
  return svgNode(parent, iconSvg(name, size || 20, color || C.ink, sw), 'Icon / ' + name);
}

// Glyph status bar iOS (sinyal, wifi, baterai)
function statusGlyphsSvg(color) {
  return svgOpen(70, 12) +
    '<rect x="0" y="8" width="3" height="4" rx="0.8" fill="' + color + '"/>' +
    '<rect x="4.5" y="6" width="3" height="6" rx="0.8" fill="' + color + '"/>' +
    '<rect x="9" y="3.5" width="3" height="8.5" rx="0.8" fill="' + color + '"/>' +
    '<rect x="13.5" y="1" width="3" height="11" rx="0.8" fill="' + color + '"/>' +
    '<path d="M24 4.2a8.5 8.5 0 0 1 11 0" stroke="' + color + '" stroke-width="1.6" stroke-linecap="round"/>' +
    '<path d="M26.3 7a5 5 0 0 1 6.4 0" stroke="' + color + '" stroke-width="1.6" stroke-linecap="round"/>' +
    '<circle cx="29.5" cy="10.3" r="1.3" fill="' + color + '"/>' +
    '<rect x="42.5" y="0.5" width="23" height="11" rx="3" stroke="' + color + '" stroke-opacity="0.45"/>' +
    '<rect x="44.5" y="2.5" width="17" height="7" rx="1.6" fill="' + color + '"/>' +
    '<path d="M67.5 4v4" stroke="' + color + '" stroke-opacity="0.45" stroke-width="1.6" stroke-linecap="round"/>' +
    '</svg>';
}

/* ---------- 7b. Pola kontur topografi ---------- */

/**
 * Garis kontur elevasi organik multi-cincin.
 * o: { seed, centers:[{x,y,r,rings,step,sx}], sw, indexEvery }
 */
function createTopographicPatternSvg(width, height, strokeColor, opacity, o) {
  o = o || {};
  const R = rng(o.seed || 11);
  let centers = o.centers;
  if (!centers) {
    const count = Math.max(2, Math.round((width * height) / 70000));
    centers = [];
    for (let i = 0; i < count; i++) {
      centers.push({ x: R() * width, y: (i + 0.5) * height / count + (R() - 0.5) * 80 });
    }
  }
  const sw = o.sw || 1;
  const indexEvery = o.indexEvery || 4;
  let out = svgOpen(width, height);
  centers.forEach((c, ci) => {
    const rings = c.rings || (7 + Math.floor(R() * 4));
    const step = c.step || (15 + R() * 8);
    const sx = c.sx || (1.15 + R() * 0.35);
    const ph1 = R() * 6.283, ph2 = R() * 6.283, ph3 = R() * 6.283;
    const amp = 0.1 + R() * 0.1;
    for (let k = 0; k < rings; k++) {
      const radius = (c.r0 || 10) + k * step;
      const pts = [];
      const N = 30;
      for (let i = 0; i < N; i++) {
        const a = (i / N) * Math.PI * 2;
        const wob = 1 + amp * Math.sin(3 * a + ph1 + k * 0.18) + 0.07 * Math.sin(5 * a + ph2 - k * 0.25) + 0.04 * Math.sin(2 * a + ph3);
        pts.push([c.x + Math.cos(a) * radius * wob * sx, c.y + Math.sin(a) * radius * wob]);
      }
      const isIndex = (k % indexEvery) === indexEvery - 1;
      out += '<path d="' + smoothClosed(pts) + '" stroke="' + strokeColor + '" stroke-opacity="' +
        n1(Math.min(1, opacity * (isIndex ? 1.6 : 1)) * 100) / 100 + '" stroke-width="' + (isIndex ? sw * 1.6 : sw) + '"/>';
    }
    if (o.spot !== false && ci % 2 === 0) {
      out += '<circle cx="' + n1(c.x) + '" cy="' + n1(c.y) + '" r="1.6" fill="' + strokeColor + '" fill-opacity="' + n1(Math.min(1, opacity * 2) * 100) / 100 + '"/>';
    }
  });
  return out + '</svg>';
}

/* ---------- 7c. Ilustrasi gunung berlapis ---------- */

// Profil gunung: cone (stratovolcano) / round (bukit) dengan opsi kawah
function bumpValue(dx, b) {
  if (dx >= 1) return 0;
  if (b.round) { const c = Math.cos(dx * Math.PI / 2); return c * c; }
  const k = b.k || 1.6;
  if (b.crater && dx < b.crater) {
    return Math.pow(1 - b.crater, k) - 0.035 * (1 - dx / b.crater);
  }
  return Math.pow(1 - dx, k);
}

function ridgeY(x, base, bumps) {
  let y = base;
  bumps.forEach(b => { y -= b.h * bumpValue(Math.abs(x - b.x) / b.w, b); });
  return y;
}

function ridgePath(w, h, base, bumps, R, noise, step) {
  step = step || 6;
  const pts = [];
  for (let x = -step; x <= w + step; x += step) {
    pts.push([x, ridgeY(x, base, bumps) + (R ? (R() - 0.5) * (noise || 0) : 0)]);
  }
  return 'M' + pts.map(p => n1(p[0]) + ' ' + n1(p[1])).join(' L') +
    ' L' + n1(w + step) + ' ' + n1(h + 4) + ' L' + n1(-step) + ' ' + n1(h + 4) + ' Z';
}

// Pohon pinus siluet di sepanjang punggungan
function pineTrees(w, base, bumps, color, R, count, minH, maxH) {
  let d = '';
  for (let i = 0; i < count; i++) {
    const x = (i + R() * 0.8) * (w / count);
    const y = ridgeY(x, base, bumps) + 2;
    const th = minH + R() * (maxH - minH);
    const tw = th * 0.42;
    d += 'M' + n1(x) + ' ' + n1(y - th) + ' L' + n1(x + tw * 0.55) + ' ' + n1(y - th * 0.45) +
      ' L' + n1(x + tw * 0.32) + ' ' + n1(y - th * 0.45) + ' L' + n1(x + tw * 0.62) + ' ' + n1(y) +
      ' L' + n1(x - tw * 0.62) + ' ' + n1(y) + ' L' + n1(x - tw * 0.32) + ' ' + n1(y - th * 0.45) +
      ' L' + n1(x - tw * 0.55) + ' ' + n1(y - th * 0.45) + ' Z ';
  }
  return '<path d="' + d + '" fill="' + color + '"/>';
}

function linGrad(id, stops, vertical) {
  let s = '<linearGradient id="' + id + '" x1="0" y1="0" x2="' + (vertical === false ? 1 : 0) + '" y2="' + (vertical === false ? 0 : 1) + '">';
  stops.forEach(st => {
    s += '<stop offset="' + st[0] + '" stop-color="' + st[1] + '"' + (st[2] !== undefined ? ' stop-opacity="' + st[2] + '"' : '') + '/>';
  });
  return s + '</linearGradient>';
}

function radGrad(id, stops) {
  let s = '<radialGradient id="' + id + '" cx="0.5" cy="0.5" r="0.5">';
  stops.forEach(st => {
    s += '<stop offset="' + st[0] + '" stop-color="' + st[1] + '"' + (st[2] !== undefined ? ' stop-opacity="' + st[2] + '"' : '') + '/>';
  });
  return s + '</radialGradient>';
}

function mistBand(id, w, y, hh, op) {
  return '<rect x="0" y="' + n1(y) + '" width="' + n1(w) + '" height="' + n1(hh) + '" fill="url(#' + id + ')" fill-opacity="' + op + '"/>';
}

/**
 * Ilustrasi gunung berlapis. mountainType:
 * 'sindoro' (kerucut kembar + kabut), 'prau' (bukit emas sunrise),
 * 'merapi' (kawah berasap + lava), 'splash' (siluet besar transparan),
 * 'sunset' (backdrop kartu share), 'slamet', 'thumb-*' (thumbnail kecil).
 */
function createMountainHeroSvg(mountainType, width, height) {
  const w = width, h = height, id = 'k' + (++SVG_UID);
  const R = rng(mountainType.length * 97 + Math.round(w) + Math.round(h));
  let defs = '', body = '';
  const mistGrad = linGrad(id + 'mist', [[0, '#FFFFFF', 0], [0.5, '#FFFFFF', 1], [1, '#FFFFFF', 0]]);

  if (mountainType === 'prau') {
    defs += linGrad(id + 'sky', [[0, '#EFA55A'], [0.5, '#F6CF95'], [1, '#FBEBD3']]) + radGrad(id + 'sun', [[0, '#FFF6E2', 1], [0.35, '#FFE3AE', 0.85], [1, '#FFD089', 0]]) + mistGrad;
    body += '<rect width="' + w + '" height="' + h + '" fill="url(#' + id + 'sky)"/>';
    body += '<circle cx="' + n1(w * 0.63) + '" cy="' + n1(h * 0.5) + '" r="' + n1(h * 0.42) + '" fill="url(#' + id + 'sun)"/>';
    body += '<circle cx="' + n1(w * 0.63) + '" cy="' + n1(h * 0.5) + '" r="' + n1(h * 0.1) + '" fill="#FFF8EA"/>';
    // Sindoro–Sumbing di kejauhan (pemandangan ikonik dari puncak Prau)
    const far = [{ x: w * 0.3, w: w * 0.24, h: h * 0.36, k: 1.7, crater: 0.05 }, { x: w * 0.56, w: w * 0.22, h: h * 0.31, k: 1.7, crater: 0.05 }];
    body += '<path d="' + ridgePath(w, h, h * 0.66, far, null, 0, 4) + '" fill="#D99A68" fill-opacity="0.75"/>';
    body += mistBand(id + 'mist', w, h * 0.55, h * 0.16, 0.55);
    const hills1 = [{ x: w * 0.1, w: w * 0.3, h: h * 0.1, round: true }, { x: w * 0.45, w: w * 0.35, h: h * 0.12, round: true }, { x: w * 0.85, w: w * 0.32, h: h * 0.1, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.74, hills1, R, 1, 6) + '" fill="#C8843F"/>';
    const hills2 = [{ x: w * 0.25, w: w * 0.32, h: h * 0.09, round: true }, { x: w * 0.7, w: w * 0.4, h: h * 0.11, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.84, hills2, R, 1, 6) + '" fill="#8E5A2C"/>';
    const fore = [{ x: w * 0.15, w: w * 0.4, h: h * 0.06, round: true }, { x: w * 0.8, w: w * 0.35, h: h * 0.08, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.94, fore, R, 1.2, 6) + '" fill="#16302B"/>';
    body += pineTrees(w, h * 0.94, fore, '#16302B', R, 16, h * 0.05, h * 0.11);
  } else if (mountainType === 'sindoro' || mountainType === 'slamet') {
    defs += linGrad(id + 'sky', [[0, '#C9DCCF'], [0.6, '#E8EEE6'], [1, '#F6F4EE']]) + mistGrad + radGrad(id + 'sun', [[0, '#FFFFFF', 0.95], [1, '#FFFFFF', 0]]);
    body += '<rect width="' + w + '" height="' + h + '" fill="url(#' + id + 'sky)"/>';
    body += '<circle cx="' + n1(w * 0.18) + '" cy="' + n1(h * 0.28) + '" r="' + n1(h * 0.22) + '" fill="url(#' + id + 'sun)"/>';
    const twin = mountainType === 'sindoro';
    if (twin) {
      const sumbing = [{ x: w * 0.24, w: w * 0.3, h: h * 0.46, k: 1.75, crater: 0.04 }];
      body += '<path d="' + ridgePath(w, h, h * 0.78, sumbing, R, 0.6, 4) + '" fill="#9FB7A9"/>';
    }
    const main = twin ? [{ x: w * 0.64, w: w * 0.4, h: h * 0.66, k: 1.7, crater: 0.045 }] : [{ x: w * 0.55, w: w * 0.55, h: h * 0.58, k: 1.35, crater: 0.08 }];
    body += '<path d="' + ridgePath(w, h, h * 0.8, main, R, 0.6, 4) + '" fill="#3E6355"/>';
    // sisi terang lereng kiri (cahaya pagi)
    const mx = main[0].x, top = ridgeY(mx, h * 0.8, main);
    body += '<path d="M' + n1(mx - 1) + ' ' + n1(top + 1) + ' L' + n1(mx - main[0].w * 0.82) + ' ' + n1(h * 0.79) +
      ' L' + n1(mx - main[0].w * 0.25) + ' ' + n1(h * 0.79) + ' L' + n1(mx - main[0].w * 0.05) + ' ' + n1(top + h * 0.12) + ' Z" fill="#5B8170" fill-opacity="0.55"/>';
    // gurat lembah
    for (let i = 0; i < 5; i++) {
      const gx = mx + (i - 2) * main[0].w * 0.12;
      body += '<path d="M' + n1(mx + (i - 2) * 3) + ' ' + n1(top + 6) + ' Q' + n1((mx + gx) / 2 + 4) + ' ' + n1((top + h * 0.8) / 2) + ' ' + n1(gx) + ' ' + n1(h * 0.79) + '" stroke="#284B3E" stroke-opacity="0.45" stroke-width="1"/>';
    }
    body += mistBand(id + 'mist', w, h * 0.6, h * 0.16, 0.8);
    const mid = [{ x: w * 0.12, w: w * 0.35, h: h * 0.1, round: true }, { x: w * 0.5, w: w * 0.3, h: h * 0.07, round: true }, { x: w * 0.9, w: w * 0.3, h: h * 0.1, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.86, mid, R, 1, 6) + '" fill="#284B3E"/>';
    body += pineTrees(w, h * 0.86, mid, '#284B3E', R, 14, h * 0.05, h * 0.09);
    const fore = [{ x: w * 0.3, w: w * 0.4, h: h * 0.05, round: true }, { x: w * 0.85, w: w * 0.3, h: h * 0.06, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.95, fore, R, 1, 6) + '" fill="#16302B"/>';
    body += pineTrees(w, h * 0.95, fore, '#16302B', R, 18, h * 0.06, h * 0.13);
  } else if (mountainType === 'merapi') {
    defs += linGrad(id + 'sky', [[0, '#5C6662'], [1, '#B9B3A7']]) + radGrad(id + 'lava', [[0, '#E85D2A', 0.9], [1, '#C81E1E', 0]]);
    body += '<rect width="' + w + '" height="' + h + '" fill="url(#' + id + 'sky)"/>';
    const cone = [{ x: w * 0.52, w: w * 0.46, h: h * 0.62, k: 1.55, crater: 0.07 }];
    const top = ridgeY(w * 0.52, h * 0.86, cone);
    // asap / kolom abu
    const puffs = [[0, 0, 0.13], [0.04, -0.12, 0.15], [0.1, -0.24, 0.17], [0.18, -0.33, 0.19], [0.28, -0.4, 0.18], [-0.05, -0.18, 0.12], [0.06, -0.36, 0.14]];
    puffs.forEach((p, i) => {
      body += '<circle cx="' + n1(w * 0.52 + p[0] * w) + '" cy="' + n1(top + p[1] * h - h * 0.05) + '" r="' + n1(p[2] * h) + '" fill="' + (i % 2 ? '#D6D1C6' : '#C4BEB2') + '" fill-opacity="0.62"/>';
    });
    body += '<circle cx="' + n1(w * 0.52) + '" cy="' + n1(top) + '" r="' + n1(h * 0.16) + '" fill="url(#' + id + 'lava)"/>';
    body += '<path d="' + ridgePath(w, h, h * 0.86, cone, R, 0.8, 4) + '" fill="#2E2B27"/>';
    // aliran lava pijar
    [[-0.035, 0.3], [0.02, 0.42], [0.06, 0.26]].forEach((l, i) => {
      const sx = w * 0.52 + l[0] * w;
      body += '<path d="M' + n1(sx) + ' ' + n1(top + 3) + ' Q' + n1(sx + (i - 1) * 10) + ' ' + n1(top + h * l[1] * 0.5) + ' ' + n1(sx + (i - 1) * 22) + ' ' + n1(top + h * l[1]) + '" stroke="' + (i === 1 ? '#E85D2A' : '#C81E1E') + '" stroke-width="' + (i === 1 ? 2.2 : 1.6) + '" stroke-linecap="round"/>';
    });
    const fore = [{ x: w * 0.2, w: w * 0.4, h: h * 0.06, round: true }, { x: w * 0.8, w: w * 0.35, h: h * 0.07, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.95, fore, R, 1, 6) + '" fill="#1F1D1A"/>';
  } else if (mountainType === 'splash') {
    defs += radGrad(id + 'sun', [[0, '#E85D2A', 0.55], [0.5, '#E85D2A', 0.18], [1, '#E85D2A', 0]]) + mistGrad;
    body += '<circle cx="' + n1(w * 0.62) + '" cy="' + n1(h * 0.36) + '" r="' + n1(h * 0.42) + '" fill="url(#' + id + 'sun)"/>';
    body += '<circle cx="' + n1(w * 0.62) + '" cy="' + n1(h * 0.36) + '" r="' + n1(h * 0.075) + '" fill="#F2A65A" fill-opacity="0.9"/>';
    const far = [{ x: w * 0.28, w: w * 0.34, h: h * 0.48, k: 1.7, crater: 0.04 }, { x: w * 0.74, w: w * 0.4, h: h * 0.6, k: 1.65, crater: 0.04 }];
    body += '<path d="' + ridgePath(w, h, h * 0.72, far, R, 0.6, 4) + '" fill="#2A5247"/>';
    body += mistBand(id + 'mist', w, h * 0.5, h * 0.18, 0.1);
    const mid = [{ x: w * 0.05, w: w * 0.4, h: h * 0.2, k: 1.3 }, { x: w * 0.55, w: w * 0.35, h: h * 0.14, round: true }, { x: w * 1.0, w: w * 0.4, h: h * 0.22, k: 1.3 }];
    body += '<path d="' + ridgePath(w, h, h * 0.84, mid, R, 1.2, 5) + '" fill="#1E3D35"/>';
    body += pineTrees(w, h * 0.84, mid, '#1E3D35', R, 20, h * 0.04, h * 0.08);
    const fore = [{ x: w * 0.25, w: w * 0.45, h: h * 0.08, round: true }, { x: w * 0.85, w: w * 0.4, h: h * 0.1, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.95, fore, R, 1.2, 5) + '" fill="#0E201C"/>';
    body += pineTrees(w, h * 0.95, fore, '#0E201C', R, 24, h * 0.05, h * 0.12);
  } else if (mountainType === 'sunset') {
    defs += linGrad(id + 'sky', [[0, '#16302B'], [0.32, '#4A3226'], [0.55, '#C2542A'], [0.68, '#F2A65A'], [1, '#F7D3A0']]) + radGrad(id + 'sun', [[0, '#FFE7B8', 1], [0.3, '#F7B267', 0.7], [1, '#E85D2A', 0]]) + mistGrad;
    body += '<rect width="' + w + '" height="' + h + '" fill="url(#' + id + 'sky)"/>';
    for (let i = 0; i < 34; i++) {
      body += '<circle cx="' + n1(R() * w) + '" cy="' + n1(R() * h * 0.3) + '" r="' + n1(0.5 + R() * 0.9) + '" fill="#FFFFFF" fill-opacity="' + n1(0.3 + R() * 0.6) + '"/>';
    }
    body += '<circle cx="' + n1(w * 0.5) + '" cy="' + n1(h * 0.62) + '" r="' + n1(w * 0.45) + '" fill="url(#' + id + 'sun)"/>';
    const cones = [{ x: w * 0.3, w: w * 0.42, h: h * 0.2, k: 1.7, crater: 0.04 }, { x: w * 0.74, w: w * 0.38, h: h * 0.16, k: 1.7, crater: 0.04 }];
    body += '<path d="' + ridgePath(w, h, h * 0.72, cones, R, 0.5, 4) + '" fill="#3A2219"/>';
    body += mistBand(id + 'mist', w, h * 0.66, h * 0.08, 0.18);
    const mid = [{ x: w * 0.1, w: w * 0.4, h: h * 0.05, round: true }, { x: w * 0.65, w: w * 0.5, h: h * 0.06, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.8, mid, R, 1, 5) + '" fill="#1C1814"/>';
    body += pineTrees(w, h * 0.8, mid, '#1C1814', R, 14, h * 0.03, h * 0.06);
    const fore = [{ x: w * 0.3, w: w * 0.5, h: h * 0.04, round: true }, { x: w * 0.9, w: w * 0.4, h: h * 0.05, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.9, fore, R, 1, 5) + '" fill="#0B0E0D"/>';
    body += pineTrees(w, h * 0.9, fore, '#0B0E0D', R, 16, h * 0.04, h * 0.08);
    body += '<rect y="' + n1(h * 0.9) + '" width="' + w + '" height="' + n1(h * 0.1 + 2) + '" fill="#0B0E0D"/>';
  } else {
    // thumbnail generik (dipakai daftar paket offline)
    const pal = mountainType === 'thumb-prau' ? ['#F6CF95', '#C8843F', '#16302B'] : mountainType === 'thumb-slamet' ? ['#E8EEE6', '#5C6662', '#16302B'] : ['#DCE6DE', '#3E6355', '#16302B'];
    body += '<rect width="' + w + '" height="' + h + '" fill="' + pal[0] + '"/>';
    const cone = mountainType === 'thumb-prau' ? [{ x: w * 0.3, w: w * 0.5, h: h * 0.25, round: true }, { x: w * 0.8, w: w * 0.4, h: h * 0.2, round: true }] : [{ x: w * 0.55, w: w * 0.55, h: h * 0.55, k: 1.6, crater: 0.06 }];
    body += '<path d="' + ridgePath(w, h, h * 0.82, cone, null, 0, 3) + '" fill="' + pal[1] + '"/>';
    const fore = [{ x: w * 0.3, w: w * 0.6, h: h * 0.08, round: true }];
    body += '<path d="' + ridgePath(w, h, h * 0.94, fore, null, 0, 3) + '" fill="' + pal[2] + '"/>';
  }
  return svgOpen(w, h) + '<defs>' + defs + '</defs>' + body + '</svg>';
}

/* ---------- 7d. Grafik profil elevasi ---------- */

const SINDORO_CP = [
  { code: 'BC', name: 'Basecamp', elev: 1420, km: 0 },
  { code: 'P1', name: 'Pos 1', elev: 1910, km: 1.9 },
  { code: 'P2', name: 'Pos 2', elev: 2480, km: 4.62 },
  { code: 'P3', name: 'Pos 3 Watu Tatah', elev: 2820, km: 5.9 },
  { code: 'TOP', name: 'Puncak', elev: 3153, km: 7.4 },
];

function elevationModel(width, height, o) {
  o = o || {};
  const padL = o.padL !== undefined ? o.padL : 16, padR = o.padR !== undefined ? o.padR : 16;
  const padT = o.padT !== undefined ? o.padT : 18, padB = o.padB !== undefined ? o.padB : 10;
  const minE = 1250, maxE = 3300;
  const yOf = e => padT + (1 - (e - minE) / (maxE - minE)) * (height - padT - padB);
  const span = width - padL - padR;
  const xOf = (cp, i) => o.byDistance ? padL + (cp.km / 7.4) * span : padL + (i + 0.5) * (span / SINDORO_CP.length);
  const marks = SINDORO_CP.map((cp, i) => ({ x: xOf(cp, i), y: yOf(cp.elev), cp: cp, i: i }));
  // titik antara supaya kurva terasa organik
  const pts = [];
  const cpIndexInPts = [];
  const wig = [6, -4, 5, -3];
  marks.forEach((m, i) => {
    cpIndexInPts.push(pts.length);
    pts.push([m.x, m.y]);
    if (i < marks.length - 1) {
      const nx = marks[i + 1];
      pts.push([(m.x * 2 + nx.x) / 3, (m.y * 2 + nx.y) / 3 + wig[i] * (height / 140)]);
      pts.push([(m.x + nx.x * 2) / 3, (m.y + nx.y * 2) / 3 - wig[i] * 0.5 * (height / 140)]);
    }
  });
  // titik awal di tepi kiri & akhir di tepi kanan
  const first = [o.byDistance ? padL : 2, marks[0].y + 6];
  const last = [o.byDistance ? width - padR : width - 2, marks[marks.length - 1].y + 4];
  return { pts: pts, cpIdx: cpIndexInPts, marks: marks, yOf: yOf, padT: padT, padB: padB, first: first, last: last };
}

/**
 * Profil elevasi cubic-bezier: area gradien, marker BC/P1/P2/P3/TOP,
 * kurva proyeksi putus-putus ke puncak.
 * o: { dark, progress (index checkpoint terakhir yang dilewati), byDistance, padX }
 */
function createElevationChartSvg(width, height, o) {
  o = o || {};
  const id = 'e' + (++SVG_UID);
  const M = elevationModel(width, height, o);
  const prog = o.progress !== undefined ? o.progress : 4;
  const splitAt = M.cpIdx[prog];
  const doneRaw = [M.first].concat(M.pts.slice(0, splitAt + 1));
  const restRaw = M.pts.slice(splitAt).concat(prog === 4 ? [] : [M.last]);
  const baseY = height - M.padB + 2;
  const lineCol = o.dark ? C.glow : C.orange;
  const gridCol = o.dark ? '#26302C' : '#DFD9CE';
  const muted = o.dark ? '#5C6662' : '#A39C8F';
  let s = svgOpen(width, height) + '<defs>' +
    linGrad(id + 'a', [[0, lineCol, o.dark ? 0.42 : 0.32], [1, lineCol, 0]]) +
    linGrad(id + 'b', [[0, muted, 0.16], [1, muted, 0]]) + '</defs>';
  // grid horizontal (1.500 / 2.000 / 2.500 / 3.000)
  [1500, 2000, 2500, 3000].forEach(e => {
    const y = M.yOf(e);
    s += '<path d="M0 ' + n1(y) + ' H' + n1(width) + '" stroke="' + gridCol + '" stroke-width="1" stroke-dasharray="2 4"/>';
  });
  // area proyeksi
  if (restRaw.length > 1) {
    const dR = smoothOpen(restRaw);
    s += '<path d="' + dR + ' L' + n1(restRaw[restRaw.length - 1][0]) + ' ' + n1(baseY) + ' L' + n1(restRaw[0][0]) + ' ' + n1(baseY) + ' Z" fill="url(#' + id + 'b)"/>';
    s += '<path d="' + dR + '" stroke="' + muted + '" stroke-width="2" stroke-dasharray="3 5" stroke-linecap="round"/>';
  }
  // area selesai + glow
  const dD = smoothOpen(doneRaw);
  s += '<path d="' + dD + ' L' + n1(doneRaw[doneRaw.length - 1][0]) + ' ' + n1(baseY) + ' L' + n1(doneRaw[0][0]) + ' ' + n1(baseY) + ' Z" fill="url(#' + id + 'a)"/>';
  if (o.dark) s += '<path d="' + dD + '" stroke="' + lineCol + '" stroke-opacity="0.25" stroke-width="7" stroke-linecap="round"/>';
  s += '<path d="' + dD + '" stroke="' + lineCol + '" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>';
  // garis vertikal & marker checkpoint
  M.marks.forEach((m, i) => {
    s += '<path d="M' + n1(m.x) + ' ' + n1(m.y + 6) + ' V' + n1(baseY) + '" stroke="' + gridCol + '" stroke-width="1"/>';
    if (i < prog) {
      s += '<circle cx="' + n1(m.x) + '" cy="' + n1(m.y) + '" r="5" fill="' + (o.dark ? C.lime : C.moss) + '" stroke="' + (o.dark ? C.void : C.paper) + '" stroke-width="2"/>';
    } else if (i === prog && prog < 4) {
      s += '<circle cx="' + n1(m.x) + '" cy="' + n1(m.y) + '" r="11" fill="' + lineCol + '" fill-opacity="0.18"/>';
      s += '<circle cx="' + n1(m.x) + '" cy="' + n1(m.y) + '" r="6" fill="' + lineCol + '" stroke="' + (o.dark ? C.void : C.paper) + '" stroke-width="2"/>';
    } else if (i === 4 && prog === 4) {
      s += '<circle cx="' + n1(m.x) + '" cy="' + n1(m.y) + '" r="6" fill="' + C.orange + '" stroke="' + (o.dark ? C.void : C.paper) + '" stroke-width="2"/>';
    } else {
      s += '<circle cx="' + n1(m.x) + '" cy="' + n1(m.y) + '" r="4.5" fill="' + (o.dark ? C.void : C.paper) + '" stroke="' + muted + '" stroke-width="1.5"/>';
    }
  });
  return s + '</svg>';
}

/* ---------- 7e. Stiker vinyl die-cut ---------- */

const STICKERS = [
  { key: 'prau', name: 'Prau', elev: '2.590', shape: 'circle', peak: 'rolling', palette: { bg: '#16302B', sky: '#F2A65A', peak: '#C8843F', accent: '#FFE7B0', text: '#FFFFFF' } },
  { key: 'sindoro', name: 'Sindoro', elev: '3.153', shape: 'hexagon', peak: 'twin', palette: { bg: '#16302B', sky: '#E85D2A', peak: '#5B8170', accent: '#F6F4EE', text: '#FFFFFF' } },
  { key: 'slamet', name: 'Slamet', elev: '3.428', shape: 'scallop', peak: 'massive', palette: { bg: '#284B3E', sky: '#D97706', peak: '#0F1F1B', accent: '#F6F4EE', text: '#FFFFFF' } },
  { key: 'merbabu', name: 'Merbabu', elev: '3.145', shape: 'roundedSquare', peak: 'saddle', palette: { bg: '#3B2A1E', sky: '#F2A65A', peak: '#C8843F', accent: '#F6F4EE', text: '#FFFFFF' } },
  { key: 'sumbing', name: 'Sumbing', elev: '3.371', shape: 'shield', peak: 'jagged', palette: { bg: '#0B0E0D', sky: '#E85D2A', peak: '#5C6662', accent: '#F6F4EE', text: '#FFFFFF' } },
  { key: 'lawu', name: 'Lawu', elev: '3.265', shape: 'arch', peak: 'plateau', palette: { bg: '#284B3E', sky: '#A3E635', peak: '#0F1F1B', accent: '#F6F4EE', text: '#FFFFFF' } },
];

function stickerShape(shape, inset) {
  const c = 70;
  if (shape === 'circle') {
    const r = 64 - inset;
    return '<circle cx="70" cy="70" r="' + n1(r) + '"';
  }
  if (shape === 'hexagon') {
    const r = 66 - inset;
    const pts = [];
    for (let k = 0; k < 6; k++) { const a = (k * 60) * Math.PI / 180; pts.push(n1(c + Math.cos(a) * r) + ',' + n1(c + Math.sin(a) * r)); }
    return '<polygon points="' + pts.join(' ') + '"';
  }
  if (shape === 'scallop') {
    const pts = [];
    for (let i = 0; i < 144; i++) {
      const a = (i / 144) * Math.PI * 2;
      const rr = (62 - inset) + 3.2 * Math.cos(18 * a);
      pts.push(n1(c + Math.cos(a) * rr) + ',' + n1(c + Math.sin(a) * rr));
    }
    return '<polygon points="' + pts.join(' ') + '"';
  }
  if (shape === 'roundedSquare') {
    const x = 9 + inset, s = 140 - 2 * x;
    return '<rect x="' + n1(x) + '" y="' + n1(x) + '" width="' + n1(s) + '" height="' + n1(s) + '" rx="' + n1(Math.max(6, 28 - inset * 0.7)) + '"';
  }
  if (shape === 'shield') {
    const x0 = 12 + inset, x1 = 128 - inset, y0 = 6 + inset, yb = 134 - inset * 1.2, rr = Math.max(4, 14 - inset * 0.5);
    return '<path d="M' + n1(x0) + ' ' + n1(y0 + rr) + ' Q' + n1(x0) + ' ' + n1(y0) + ' ' + n1(x0 + rr) + ' ' + n1(y0) +
      ' L' + n1(x1 - rr) + ' ' + n1(y0) + ' Q' + n1(x1) + ' ' + n1(y0) + ' ' + n1(x1) + ' ' + n1(y0 + rr) +
      ' L' + n1(x1) + ' 84 C' + n1(x1) + ' 108 ' + n1(98 - inset * 0.3) + ' ' + n1(124 - inset) + ' 70 ' + n1(yb) +
      ' C' + n1(42 + inset * 0.3) + ' ' + n1(124 - inset) + ' ' + n1(x0) + ' 108 ' + n1(x0) + ' 84 Z"';
  }
  // arch (nisan / lengkung kubah)
  const x0 = 12 + inset, x1 = 128 - inset, yb = 132 - inset, r = (x1 - x0) / 2, br = Math.max(4, 12 - inset * 0.5);
  return '<path d="M' + n1(x0) + ' ' + n1(yb - br) + ' L' + n1(x0) + ' ' + n1(68) + ' A' + n1(r) + ' ' + n1(r) + ' 0 0 1 ' + n1(x1) + ' 68' +
    ' L' + n1(x1) + ' ' + n1(yb - br) + ' Q' + n1(x1) + ' ' + n1(yb) + ' ' + n1(x1 - br) + ' ' + n1(yb) +
    ' L' + n1(x0 + br) + ' ' + n1(yb) + ' Q' + n1(x0) + ' ' + n1(yb) + ' ' + n1(x0) + ' ' + n1(yb - br) + ' Z"';
}

function stickerPeakBumps(type) {
  switch (type) {
    case 'rolling': return [{ x: 46, w: 26, h: 20, round: true }, { x: 76, w: 30, h: 30, round: true }, { x: 102, w: 22, h: 17, round: true }];
    case 'twin': return [{ x: 50, w: 26, h: 26, k: 1.6, crater: 0.06 }, { x: 80, w: 36, h: 44, k: 1.6, crater: 0.06 }];
    case 'massive': return [{ x: 70, w: 44, h: 42, k: 1.3, crater: 0.12 }];
    case 'saddle': return [{ x: 56, w: 30, h: 40, k: 1.5 }, { x: 88, w: 28, h: 34, k: 1.5 }];
    case 'jagged': return [{ x: 70, w: 36, h: 44, k: 1.1 }, { x: 52, w: 14, h: 8, k: 1 }, { x: 90, w: 12, h: 7, k: 1 }];
    default: return [{ x: 70, w: 40, h: 34, k: 1.2 }, { x: 70, w: 16, h: 9, k: 0.8 }]; // plateau
  }
}

/**
 * Stiker vinyl koleksi: border die-cut putih tebal, frame badge gelap,
 * siluet puncak khas, matahari/bulan, kontur, & pill stempel elevasi.
 * (Judul & angka elevasi ditambahkan sebagai text node agar tetap editable.)
 */
function createDieCutStickerSvg(name, elevation, palette, shapeType, size, peakType) {
  size = size || 140;
  const s = size / 140;
  const p = palette;
  const R = rng(name.length * 131 + 7);
  const base = 84;
  const bumps = stickerPeakBumps(peakType || 'twin');
  // siluet puncak (sampling 2px)
  const pts = [];
  for (let x = 30; x <= 110; x += 2) {
    const noise = peakType === 'jagged' ? (R() - 0.5) * 3.2 : 0;
    pts.push([x, ridgeY(x, base, bumps) + noise]);
  }
  const silhouette = 'M30 ' + base + ' L' + pts.map(q => n1(q[0]) + ' ' + n1(Math.min(base, q[1]))).join(' L') + ' L110 ' + base + ' Z';
  // tudung salju / highlight di atas garis tertentu
  const minY = Math.min.apply(null, pts.map(q => q[1]));
  const capLine = minY + 9;
  let caps = '';
  let seg = [];
  const flush = () => {
    if (seg.length > 2) {
      let d = 'M' + n1(seg[0][0]) + ' ' + n1(seg[0][1]);
      seg.forEach(q => { d += ' L' + n1(q[0]) + ' ' + n1(q[1]); });
      const xa = seg[seg.length - 1][0], xb = seg[0][0];
      const steps = Math.max(2, Math.round((xa - xb) / 5));
      for (let i = 1; i <= steps; i++) {
        const xx = xa - (xa - xb) * i / steps;
        d += ' L' + n1(xx) + ' ' + n1(capLine + (i % 2 ? 2.5 : -1));
      }
      caps += '<path d="' + d + ' Z" fill="' + p.accent + '" fill-opacity="0.92"/>';
    }
    seg = [];
  };
  pts.forEach(q => { if (q[1] < capLine) seg.push(q); else flush(); });
  flush();

  let inner = '';
  // border die-cut putih tebal (stroke round join → sudut membulat)
  inner += stickerShape(shapeType, 0) + ' fill="#FFFFFF" stroke="#FFFFFF" stroke-width="6" stroke-linejoin="round"/>';
  inner += stickerShape(shapeType, 0) + ' fill="none" stroke="#DFD9CE" stroke-width="0.8" stroke-opacity="0.9"/>';
  // badge gelap
  inner += stickerShape(shapeType, 8) + ' fill="' + p.bg + '"/>';
  // cincin aksen tipis
  inner += stickerShape(shapeType, 12.5) + ' fill="none" stroke="' + p.accent + '" stroke-opacity="0.35" stroke-width="1" stroke-dasharray="2 2.5"/>';
  // kontur topo samar di dalam badge
  for (let k = 0; k < 3; k++) {
    inner += '<ellipse cx="' + (k % 2 ? 54 : 88) + '" cy="' + (30 + k * 8) + '" rx="' + (14 + k * 7) + '" ry="' + (6 + k * 3) + '" stroke="' + p.accent + '" stroke-opacity="0.12" stroke-width="0.8"/>';
  }
  // matahari / bulan
  inner += '<circle cx="' + (peakType === 'rolling' ? 82 : 92) + '" cy="44" r="15" fill="' + p.sky + '"/>';
  inner += '<circle cx="' + (peakType === 'rolling' ? 82 : 92) + '" cy="44" r="20" stroke="' + p.sky + '" stroke-opacity="0.35" stroke-width="1"/>';
  // bintang kecil
  for (let i = 0; i < 6; i++) {
    inner += '<circle cx="' + n1(36 + R() * 68) + '" cy="' + n1(28 + R() * 18) + '" r="' + n1(0.6 + R() * 0.7) + '" fill="' + p.accent + '" fill-opacity="0.75"/>';
  }
  // siluet & tudung salju
  inner += '<path d="' + silhouette + '" fill="' + p.peak + '"/>';
  inner += caps;
  // garis horizon dengan tick
  inner += '<path d="M28 ' + (base + 1.5) + ' H112" stroke="' + p.accent + '" stroke-width="1.4" stroke-linecap="round"/>';
  for (let i = 0; i < 5; i++) inner += '<path d="M' + (40 + i * 15) + ' ' + (base + 1.5) + ' v2.6" stroke="' + p.accent + '" stroke-opacity="0.6" stroke-width="1"/>';
  // pill stempel elevasi
  inner += '<rect x="40" y="104" width="60" height="14" rx="7" fill="' + p.sky + '"/>';

  return svgOpen(size, size) + '<g transform="scale(' + n1(s * 1000) / 1000 + ')">' + inner + '</g></svg>';
}

// Format ribuan gaya Indonesia (titik) tanpa bergantung Intl
function fmtID(v) { return String(v).replace(/\B(?=(\d{3})+(?!\d))/g, '.'); }

/* ---------------------------------------------------------------------------
 * 8. KOMPONEN UI
 * ------------------------------------------------------------------------- */

async function statusBar(parent, light, absPos) {
  const col = light ? '#FFFFFF' : C.ink;
  const bar = await F(parent, { name: 'Status Bar', dir: 'H', w: W, h: 50, pad: [16, 26, 0, 34], justify: 'SPACE_BETWEEN', align: 'CENTER' });
  await T(bar, '09:41', 'Body/Strong', col, { size: 15, lh: 20, ls: -1 });
  svgNode(bar, statusGlyphsSvg(col), 'Sinyal • Wifi • Baterai');
  if (absPos) abs(bar, 0, 0);
  return bar;
}

// Kontainer konten dengan padding horizontal 20
async function body(parent, o) {
  o = o || {};
  return F(parent, { name: o.name || 'Konten', dir: 'V', w: 'fill', pad: o.pad || [0, PAD, 0, PAD], gap: o.gap !== undefined ? o.gap : 16 });
}

async function card(parent, o) {
  o = o || {};
  return F(parent, Object.assign({ name: 'Card', dir: 'V', w: 'fill', pad: 16, gap: 12, fill: C.paper, stroke: C.hairline, strokeW: 1, radius: 18 }, o));
}

async function row(parent, o) {
  o = o || {};
  return F(parent, Object.assign({ name: 'Row', dir: 'H', w: 'fill', gap: 8, align: 'CENTER' }, o));
}

async function spacer(parent, h) {
  return F(parent, { name: 'Spacer', w: 1, h: h });
}

async function divider(parent, color, opacity) {
  const r = await R(parent, { name: 'Divider', w: 10, h: 1, fill: color || C.hairline, fillOpacity: opacity });
  sizeH(r, 'FILL');
  return r;
}

async function pill(parent, text, o) {
  o = o || {};
  const p = await F(parent, {
    name: 'Pill / ' + text, dir: 'H', gap: o.gap || 6, pad: o.pad || [5, 10, 5, 10], align: 'CENTER',
    fill: o.bg, fillOpacity: o.bgOpacity, stroke: o.stroke, strokeOpacity: o.strokeOpacity, strokeW: o.strokeW,
    radius: o.radius !== undefined ? o.radius : 999, effects: o.effects,
  });
  if (o.dot) await E(p, { name: 'Dot', size: o.dotSize || 7, fill: o.dot });
  if (o.icon) icon(p, o.icon, o.iconSize || 14, o.iconColor || o.fg || C.ink);
  await T(p, text, o.style || 'Mono/Tag', o.fg || C.ink, o.t || {});
  return p;
}

// Pill status vulkanik
async function statusPill(parent, kind, text) {
  if (kind === 'safe') return pill(parent, text, { bg: C.moss, fg: '#FFFFFF', dot: C.lime, pad: [6, 11, 6, 10] });
  if (kind === 'warn') return pill(parent, text, { bg: C.amber, fg: '#FFFFFF', pad: [6, 11, 6, 10] });
  return pill(parent, text, { bg: C.crimson, fg: '#FFFFFF', pad: [6, 11, 6, 10] });
}

/**
 * Tombol. variant: primary | outline | outlineLight | locked | danger | dark | light | ghost
 */
async function button(parent, label, o) {
  o = o || {};
  const v = o.variant || 'primary';
  const sty = {
    primary: { fill: C.orange, fg: '#FFFFFF', fx: [shadow(6, 16, 0.28, C.orange)] },
    outline: { fill: null, fg: C.pine, stroke: C.pine, sw: 1.5 },
    outlineLight: { fill: '#FFFFFF', fillOp: 0.06, fg: '#FFFFFF', stroke: '#FFFFFF', sw: 1.2, sop: 0.35 },
    locked: { fill: C.sand, fg: C.slate },
    danger: { fill: C.crimson, fg: '#FFFFFF' },
    dark: { fill: C.pine, fg: '#FFFFFF' },
    light: { fill: '#FFFFFF', fg: C.ink },
    ghost: { fill: null, fg: o.fg || C.pine },
  }[v];
  const b = await F(parent, {
    name: 'Button / ' + label, dir: 'H', gap: 8, pad: o.pad || [0, 18, 0, 18], h: o.h || 52,
    w: o.w !== undefined ? o.w : (isAL(parent) ? 'fill' : 240), justify: 'CENTER', align: 'CENTER', radius: o.radius !== undefined ? o.radius : 14,
    fill: sty.fill, fillOpacity: sty.fillOp, stroke: sty.stroke, strokeW: sty.sw, strokeOpacity: sty.sop, effects: sty.fx,
  });
  if (o.w === 'hug') sizeH(b, 'HUG');
  if (o.grow && isAL(parent)) b.layoutGrow = 1;
  if (o.icon) icon(b, o.icon, o.iconSize || 18, sty.fg);
  await T(b, label, 'Body/Strong', sty.fg, { size: o.size || 15, lh: 20 });
  if (o.iconRight) icon(b, o.iconRight, o.iconSize || 18, sty.fg);
  return b;
}

// Bar kesulitan 5 segmen
async function difficultyMeter(parent, level, o) {
  o = o || {};
  const m = await F(parent, { name: 'Difficulty ' + level + '/5', dir: 'H', gap: 3, align: 'CENTER' });
  const col = level <= 2 ? C.moss : level === 3 ? C.amber : level === 4 ? C.orange : C.crimson;
  for (let i = 1; i <= 5; i++) {
    await R(m, { name: 'Seg ' + i, w: o.segW || 12, h: o.segH || 6, radius: 2, fill: i <= level ? col : (o.dark ? '#26302C' : '#D9D2C4') });
  }
  return m;
}

// Node status checkpoint: done | active | locked
async function checkpointNode(parent, state, size, dark) {
  size = size || 32;
  const f = await F(parent, { name: 'Checkpoint / ' + state, w: size, h: size });
  if (state === 'active') {
    await E(f, { name: 'Pulse Outer', size: size, fill: C.orange, fillOpacity: 0.16, x: 0, y: 0 });
    await E(f, { name: 'Pulse Mid', size: size * 0.72, fill: C.orange, fillOpacity: 0.3, x: size * 0.14, y: size * 0.14 });
    await E(f, { name: 'Core', size: size * 0.44, fill: C.orange, stroke: '#FFFFFF', strokeW: 2, x: size * 0.28, y: size * 0.28 });
  } else if (state === 'done') {
    await E(f, { name: 'Core', size: size, fill: C.lime, x: 0, y: 0 });
    svgNode(f, iconSvg('check', size * 0.56, C.void, 2.6), 'Icon / check', size * 0.22, size * 0.22);
  } else {
    await E(f, { name: 'Core', size: size, fill: dark ? '#1E2724' : C.sand, stroke: dark ? '#3A4541' : '#CFC8BA', strokeW: 1.2, strokeAlign: 'INSIDE', x: 0, y: 0 });
    svgNode(f, iconSvg('lock', size * 0.5, dark ? C.dimText : C.slate, 2), 'Icon / lock', size * 0.25, size * 0.25);
  }
  return f;
}

// Stiker die-cut lengkap (art SVG + teks editable)
async function buildSticker(parent, st, size, o) {
  o = o || {};
  const s = size / 140;
  const fr = await F(parent, { name: 'Sticker / ' + st.name + ' ' + st.elev, w: size, h: size });
  const art = svgNode(fr, createDieCutStickerSvg(st.name, st.elev, st.palette, st.shape, size, st.peak), 'Die-cut Art');
  art.x = 0; art.y = 0;
  if (o.shadow !== false) setEffects(art, [shadow(6 * Math.max(0.6, s), 14 * Math.max(0.6, s), 0.18)]);
  const title = await T(fr, st.name.toUpperCase(), 'Display/Hero', st.palette.text, {
    font: 'dXBold', size: Math.round(13 * s * 10) / 10, lh: Math.round(15 * s * 10) / 10, ls: 2, width: size, align: 'CENTER', name: 'Judul Stiker',
  });
  title.x = 0; title.y = 87.5 * s;
  const el = await T(fr, st.elev + ' MDPL', 'Mono/Tag', st.palette.bg, {
    font: 'mBold', size: Math.round(8 * s * 10) / 10, lh: Math.round(10 * s * 10) / 10, ls: 4, width: size, align: 'CENTER', name: 'Stempel Elevasi',
  });
  el.x = 0; el.y = 106 * s;
  return fr;
}

/**
 * Grafik elevasi + label teks overlay (label SVG <text> dihindari supaya
 * tidak bergantung pada font import SVG).
 * o: { dark, progress, labels: 'code'|'full'|'none', byDistance }
 */
async function buildElevationChart(parent, w, h, o) {
  o = o || {};
  const labelH = o.labels === 'full' ? 34 : 0;
  const fr = await F(parent, { name: 'Elevation Profile', w: w, h: h + labelH });
  if (isAL(parent) && o.fillW) sizeH(fr, 'FILL');
  svgNode(fr, createElevationChartSvg(w, h, o), 'Profil Elevasi (SVG)', 0, 0);
  const M = elevationModel(w, h, o);
  const muted = o.dark ? C.dimText : C.slate;
  for (const m of M.marks) {
    const code = await T(fr, m.cp.code, 'Mono/Tag', m.i === o.progress && o.progress < 4 ? (o.dark ? C.glow : C.orange) : muted, { size: 9, lh: 11, font: 'mBold', width: 34, align: 'CENTER', name: 'Label ' + m.cp.code });
    code.x = Math.max(0, Math.min(w - 34, m.x - 17));
    code.y = Math.max(0, m.y - 22);
    if (o.labels === 'full') {
      const lbl = await T(fr, (m.cp.code === 'P3' ? 'Watu Tatah' : m.cp.name) + '\n' + fmtID(m.cp.elev) + 'm', 'Mono/Tag',
        m.i <= (o.progress || 0) ? (o.dark ? C.mist : C.ink) : muted, { size: 9, lh: 12, width: 66, align: 'CENTER', name: 'Nama ' + m.cp.code });
      lbl.x = Math.max(0, Math.min(w - 66, m.x - 33));
      lbl.y = h + 4;
    }
  }
  return fr;
}

// Navigasi bawah mengambang (4 tab)
async function bottomNav(screen, screenH, active, dark) {
  const nav = await F(screen, {
    name: 'Bottom Navigation', dir: 'H', w: W - 24, h: 68, pad: [8, 8, 8, 8], gap: 4,
    fill: dark ? C.voidCard : C.paper, stroke: dark ? C.voidLine : C.hairline, radius: 22,
    effects: [shadow(10, 28, dark ? 0.5 : 0.12)],
  });
  abs(nav, 12, screenH - 68 - 20);
  const tabs = {};
  const defs = [['Jelajah', 'compass'], ['Persiapan', 'backpack'], ['Lacak', 'route'], ['Profil', 'user']];
  for (const d of defs) {
    const on = d[0] === active;
    const fg = on ? C.orange : (dark ? '#7D8884' : C.slate);
    const tab = await F(nav, { name: 'Tab / ' + d[0] + (on ? ' (Aktif)' : ''), dir: 'V', gap: 3, pad: [7, 4, 6, 4], align: 'CENTER', justify: 'CENTER', radius: 16, fill: on ? (dark ? '#2A1A12' : C.orangeTint) : null });
    sizeH(tab, 'FILL'); sizeV(tab, 'FILL');
    icon(tab, d[1], 22, fg, on ? 2.2 : 1.8);
    await T(tab, d[0], 'Caption/Micro', fg, { font: on ? 'dBold' : 'dMed', size: 11, ls: 1 });
    tabs[d[0]] = tab;
  }
  try { screen.numberOfFixedChildren = 1; } catch (e) { /* tidak kritis */ }
  const dest = { Jelajah: '02', Persiapan: '05', Lacak: '07', Profil: '09' };
  for (const k of Object.keys(dest)) if (k !== active) wire(tabs[k], dest[k], 'DISSOLVE');
  return nav;
}

// Layar mobile: auto-layout vertikal, tinggi hug lalu dikunci ≥ minH
async function makeScreen(name, bg, o) {
  o = o || {};
  const s = await F(null, { name: name, dir: 'V', w: W, gap: o.gap || 0, pad: [0, 0, o.padBottom || 0, 0], fill: bg, clip: true });
  return s;
}

function finalizeScreen(s, minH) {
  const h = Math.max(Math.ceil(s.height), minH);
  sizeV(s, 'FIXED');
  s.resize(W, h);
  return h;
}

// Latar topografi absolut di belakang seluruh konten layar
function screenBackdrop(s, h, color, opacity, seed, centers) {
  const bg = svgNode(null, createTopographicPatternSvg(W, h, color, opacity, { seed: seed, centers: centers }), 'Topo Backdrop');
  s.insertChild(0, bg);
  abs(bg, 0, 0);
  try { bg.clipsContent = true; } catch (e) { /* abaikan */ }
  bg.locked = true;
  return bg;
}

// Header app-bar dengan tombol kembali
async function appBar(parent, title, sub, o) {
  o = o || {};
  const fg = o.light ? '#FFFFFF' : C.ink;
  const bar = await F(parent, { name: 'App Bar', dir: 'H', w: 'fill', pad: [6, PAD, 6, 12], gap: 10, align: 'CENTER' });
  const back = await F(bar, { name: 'Tombol Kembali', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: o.light ? '#FFFFFF' : C.paper, fillOpacity: o.light ? 0.1 : 1, stroke: o.light ? null : C.hairline });
  icon(back, 'back', 20, fg);
  wire(back, 'BACK');
  const col = await F(bar, { name: 'Judul', dir: 'V', gap: 2, w: 'fill' });
  await T(col, title, 'Heading/H1', fg, { fill: true, size: o.titleSize, lh: o.titleSize ? Math.round(o.titleSize * 1.27) : undefined });
  if (sub) await T(col, sub, 'Body/Default', o.light ? C.mist : C.slate, { fill: true });
  return bar;
}

// Label section kecil + judul
async function sectionLabel(parent, title, meta, o) {
  o = o || {};
  const r = await row(parent, { name: 'Section Label / ' + title, justify: 'SPACE_BETWEEN', align: 'CENTER' });
  await T(r, title, 'Heading/H2', o.light ? '#FFFFFF' : C.ink);
  if (meta) await T(r, meta, 'Mono/Tag', o.light ? C.dimText : C.slate);
  return r;
}

// Grid 2/3/4 kolom statistik mono
async function statGrid(parent, items, o) {
  o = o || {};
  const g = await F(parent, { name: o.name || 'Stat Grid', dir: 'H', w: 'fill', gap: o.gap !== undefined ? o.gap : 0, pad: o.pad !== undefined ? o.pad : [12, 4, 12, 4], fill: o.fill, stroke: o.stroke, radius: o.radius !== undefined ? o.radius : 14 });
  for (let i = 0; i < items.length; i++) {
    const it = items[i];
    const cell = await F(g, { name: 'Stat / ' + it[0], dir: 'V', gap: 4, align: o.center ? 'CENTER' : 'MIN', pad: o.cellPad || [0, 8, 0, 8], fill: o.cellFill, radius: o.cellRadius, stroke: o.cellStroke });
    sizeH(cell, 'FILL');
    if (o.cellFill) sizeV(cell, 'FILL');
    await T(cell, it[0], 'Mono/Tag', o.labelColor || C.slate, { size: o.labelSize || 9.5, lh: 12, ls: 6 });
    await T(cell, it[1], o.valueStyle || 'Mono/Stat', o.valueColor || C.ink, o.valueOpts || {});
    if (it[2]) await T(cell, it[2], 'Mono/Tag', o.labelColor || C.slate, { size: 10, lh: 12 });
    if (i < items.length - 1 && o.dividers) {
      const d = await R(g, { name: 'Sep', w: 1, h: 10, fill: o.divColor || C.hairline });
      sizeV(d, 'FILL');
    }
  }
  return g;
}

/* ---------------------------------------------------------------------------
 * 9. FRAME 00 — DESIGN SYSTEM & STICKER VAULT
 * ------------------------------------------------------------------------- */

async function buildDesignSystem() {
  const DSW = 1120;
  const f = await F(null, { name: '00_Design_System_&_Sticker_Vault', dir: 'V', w: DSW, pad: [56, 56, 64, 56], gap: 48, fill: C.alabaster, clip: true });

  /* Header brand */
  const head = await F(f, { name: 'Brand Header', dir: 'H', w: 'fill', gap: 24, align: 'CENTER', pad: 32, fill: C.pine, radius: 28, clip: true });
  svgNode(head, emblemSvg(88), 'Emblem Kompas-Puncak');
  const hcol = await F(head, { name: 'Judul', dir: 'V', gap: 8, w: 'fill' });
  await T(hcol, 'KUMENDAKI / DESIGN SYSTEM / v1.0', 'Mono/Tag', C.lime, { ls: 8 });
  await T(hcol, 'KUMENDAKI DESIGN SYSTEM v1.0 — Topographic Field Journal & Telemetry', 'Display/Hero', '#FFFFFF', { size: 34, lh: 40, fill: true });
  await T(hcol, 'Token warna, tipografi, komponen status vulkanik, telemetri checkpoint, dan 6 stiker vinyl die-cut koleksi Atap Nusantara.', 'Body/Default', C.mist, { fill: true, size: 15, lh: 22 });
  const headBg = svgNode(head, createTopographicPatternSvg(DSW - 112, 220, '#FFFFFF', 0.08, { seed: 3, centers: [{ x: 820, y: 60, rings: 11, step: 14 }, { x: 980, y: 210, rings: 9, step: 16 }] }), 'Topo Header');
  head.insertChild(0, headBg); abs(headBg, 0, 0); headBg.locked = true;

  /* 01 — Warna */
  const sc = await F(f, { name: '01 Color Tokens', dir: 'V', w: 'fill', gap: 20 });
  await dsTitle(sc, '01', 'Palet Warna', '12 token terdaftar sebagai Local Paint Styles');
  const grid = await F(sc, { name: 'Swatch Grid', dir: 'H', w: 'fill', gap: 16, wrap: true, wrapGap: 16 });
  for (const tk of PAINT_TOKENS) {
    const sw = await F(grid, { name: 'Swatch / ' + tk[0], dir: 'V', w: 154, gap: 0, fill: C.paper, stroke: C.hairline, radius: 16, clip: true });
    const chip = await R(sw, { name: 'Chip', w: 154, h: 92, fill: tk[1] });
    if (tk[1] === '#FFFFFF' || tk[1] === '#F6F4EE' || tk[1] === '#ECE7DC') stroke(chip, C.hairline, 1, 1, 'INSIDE');
    const info = await F(sw, { name: 'Info', dir: 'V', w: 'fill', gap: 3, pad: [10, 12, 12, 12] });
    await T(info, tk[0].split('/')[1], 'Body/Strong', C.ink, { size: 13, lh: 17, fill: true });
    await T(info, tk[1], 'Mono/Tag', C.slate);
    await T(info, tk[0].split('/')[0].toUpperCase(), 'Mono/Tag', C.dimText, { size: 9, lh: 11, ls: 8 });
  }

  /* 02 — Tipografi */
  const st = await F(f, { name: '02 Typography', dir: 'V', w: 'fill', gap: 20 });
  await dsTitle(st, '02', 'Tipografi', 'Display/UI: ' + FONT.dBold.family + '  •  Telemetri: ' + FONT.mBold.family + '  (fallback otomatis aktif bila font utama tidak ada)');
  const cols = await F(st, { name: 'Specimen', dir: 'H', w: 'fill', gap: 20 });
  const left = await F(cols, { name: 'Display & UI', dir: 'V', w: 'fill', gap: 18, pad: 24, fill: C.paper, stroke: C.hairline, radius: 20 });
  const samples = [
    ['Display/Hero', 'Atap Nusantara Menanti'],
    ['Heading/H1', 'Gunung Sindoro via Kledung'],
    ['Heading/H2', 'Fakta Menarik & Ekosistem'],
    ['Body/Default', 'Pendakian ditutup otomatis bila status vulkanik naik.'],
    ['Body/Strong', 'Kesiapan Perlengkapan: 14 / 17 Item'],
    ['Caption/Micro', 'DIPERBARUI 06.00 WIB • PVMBG & BMKG'],
  ];
  for (const sm of samples) await typeRow(left, sm[0], sm[1]);
  const right = await F(cols, { name: 'Telemetri Mono', dir: 'V', w: 'fill', gap: 18, pad: 24, fill: C.void, radius: 20 });
  const monoSamples = [['Mono/Altitude-Hero', '3.153 mdpl  03:24:18'], ['Mono/Stat', 'Rp 85.000 • 7,4 km • 7°18\'14.2"S'], ['Mono/Tag', 'POS 02 • LEVEL III • GPS LOCK ±4M']];
  for (const sm of monoSamples) await typeRow(right, sm[0], sm[1], true);
  const chartWrap = await F(right, { name: 'Contoh Grafik', dir: 'V', w: 'fill', gap: 8 });
  await T(chartWrap, 'ELEVATION PROFILE • createElevationChartSvg()', 'Mono/Tag', C.dimText, { size: 10 });
  await buildElevationChart(chartWrap, 440, 110, { dark: true, progress: 2 });

  /* 03 — Komponen */
  const cp = await F(f, { name: '03 Components', dir: 'V', w: 'fill', gap: 20 });
  await dsTitle(cp, '03', 'Status & Telemetri', 'Pill status vulkanik, meter kesulitan, node checkpoint, tombol');
  const compGrid = await F(cp, { name: 'Component Board', dir: 'V', w: 'fill', gap: 20 });
  const compRow = await F(compGrid, { name: 'Baris 1', dir: 'H', w: 'fill', gap: 20 });
  const compRow2 = await F(compGrid, { name: 'Baris 2', dir: 'H', w: 'fill', gap: 20 });
  const b1 = await F(compRow, { name: 'Status Vulkanik', dir: 'V', w: 'fill', gap: 12, pad: 24, fill: C.paper, stroke: C.hairline, radius: 20 });
  await T(b1, 'STATUS VULKANIK', 'Mono/Tag', C.slate, { ls: 8 });
  await statusPill(b1, 'safe', 'AMAN DIDAKI');
  await statusPill(b1, 'warn', '▲ WASPADA LEVEL II');
  await statusPill(b1, 'black', '⛔ BLACKLIST • SIAGA LEVEL III');
  const b2 = await F(compRow, { name: 'Meter Kesulitan', dir: 'V', w: 'fill', gap: 10, pad: 24, fill: C.paper, stroke: C.hairline, radius: 20 });
  await T(b2, 'METER KESULITAN', 'Mono/Tag', C.slate, { ls: 8 });
  const lvNames = ['Santai', 'Pemula', 'Menengah', 'Sulit', 'Ekstrem'];
  for (let lv = 1; lv <= 5; lv++) {
    const r = await row(b2, { gap: 12 });
    await difficultyMeter(r, lv, { segW: 18, segH: 7 });
    await T(r, lv + '/5 ' + lvNames[lv - 1], 'Mono/Tag', C.ink);
  }
  const b3 = await F(compRow2, { name: 'Checkpoint Nodes', dir: 'V', w: 'fill', gap: 12, pad: 24, fill: C.void, radius: 20 });
  await T(b3, 'NODE CHECKPOINT', 'Mono/Tag', C.dimText, { ls: 8 });
  for (const s of [['done', 'Completed', 'Pos 1 • 1.910m'], ['active', 'Active Geofence', 'Pos 2 • radius 25m'], ['locked', 'Locked', 'Pos 3 Watu Tatah']]) {
    const r = await row(b3, { gap: 12 });
    await checkpointNode(r, s[0], 34);
    const c2 = await F(r, { name: 'Ket', dir: 'V', gap: 1 });
    await T(c2, s[1], 'Body/Strong', '#FFFFFF');
    await T(c2, s[2], 'Mono/Tag', C.dimText);
  }
  const b4 = await F(compRow2, { name: 'Buttons', dir: 'V', w: 'fill', gap: 10, pad: 24, fill: C.paper, stroke: C.hairline, radius: 20 });
  await T(b4, 'TOMBOL', 'Mono/Tag', C.slate, { ls: 8 });
  await button(b4, 'Mulai Ekspedisi', { variant: 'primary', h: 44, size: 14 });
  await button(b4, 'Lihat Alternatif →', { variant: 'outline', h: 44, size: 14 });
  await button(b4, 'Pendakian Dikunci', { variant: 'locked', h: 44, size: 14, icon: 'lock' });
  await button(b4, 'Mode Darurat', { variant: 'danger', h: 44, size: 14, icon: 'alert' });

  /* 04 — Sticker vault */
  const sv = await F(f, { name: '04 Sticker Vault', dir: 'V', w: 'fill', gap: 20 });
  await dsTitle(sv, '04', 'Sticker Vault — 6 Stiker Vinyl Die-Cut', 'createDieCutStickerSvg() • border putih die-cut • drop shadow 0/6/14 rgba(22,48,43,0.18)');
  const vault = await F(sv, { name: 'Vault Board', dir: 'H', w: 'fill', gap: 24, pad: [40, 40, 36, 40], justify: 'SPACE_BETWEEN', fill: C.pine, radius: 28, clip: true });
  const vbg = svgNode(vault, createTopographicPatternSvg(DSW - 112, 300, '#FFFFFF', 0.06, { seed: 21 }), 'Topo Vault');
  vault.insertChild(0, vbg); abs(vbg, 0, 0); vbg.locked = true;
  for (const stk of STICKERS) {
    const cell = await F(vault, { name: 'Vault / ' + stk.name, dir: 'V', gap: 14, align: 'CENTER' });
    await buildSticker(cell, stk, 140);
    await T(cell, 'Gunung ' + stk.name, 'Body/Strong', '#FFFFFF');
    const shapeID = { circle: 'BULAT', hexagon: 'HEKSAGON', scallop: 'GERIGI', roundedSquare: 'KOTAK', shield: 'PERISAI', arch: 'KUBAH' };
    await T(cell, stk.elev + ' mdpl • ' + shapeID[stk.shape], 'Mono/Tag', C.mist, { size: 10 });
  }

  // footer
  await T(f, 'KUMENDAKI • Topographic Field Journal & Expedition Telemetry • Dibangun otomatis oleh plugin — semua ilustrasi adalah vektor editable.', 'Mono/Tag', C.slate, { fill: true });

  const h = Math.max(Math.ceil(f.height), 1360);
  sizeV(f, 'FIXED');
  f.resize(DSW, h);
  return f;
}

async function dsTitle(parent, num, title, sub) {
  const r = await F(parent, { name: 'Judul Bagian ' + num, dir: 'H', w: 'fill', gap: 16, align: 'MAX' });
  await T(r, num, 'Mono/Altitude-Hero', C.orange);
  const c = await F(r, { name: 'Teks', dir: 'V', gap: 2, w: 'fill' });
  await T(c, title, 'Heading/H1', C.ink, { fill: true });
  await T(c, sub, 'Body/Default', C.slate, { fill: true });
  await divider(parent);
}

async function typeRow(parent, styleName, sample, dark) {
  const r = await F(parent, { name: 'Type / ' + styleName, dir: 'V', w: 'fill', gap: 4 });
  const d = TYPE[styleName];
  await T(r, styleName + '  •  ' + d.size + '/' + d.lh + (d.ls ? '  •  ' + d.ls + '%' : ''), 'Mono/Tag', dark ? C.dimText : C.slate, { size: 10, lh: 12 });
  await T(r, sample, styleName, dark ? (styleName === 'Mono/Altitude-Hero' ? C.lime : '#FFFFFF') : C.ink, { fill: true });
}

// Emblem kompas + puncak (dipakai splash & design system)
function emblemSvg(size) {
  const s = size / 72;
  let ticks = '';
  for (let i = 0; i < 24; i++) {
    const a = i * 15 * Math.PI / 180, r1 = i % 6 === 0 ? 27 : 30, r2 = 33;
    ticks += '<path d="M' + n1(36 + Math.cos(a) * r1) + ' ' + n1(36 + Math.sin(a) * r1) + ' L' + n1(36 + Math.cos(a) * r2) + ' ' + n1(36 + Math.sin(a) * r2) + '" stroke="#F6F4EE" stroke-opacity="' + (i % 6 === 0 ? 0.9 : 0.4) + '" stroke-width="' + (i % 6 === 0 ? 1.8 : 1) + '" stroke-linecap="round"/>';
  }
  return svgOpen(size, size) + '<g transform="scale(' + n1(s * 1000) / 1000 + ')">' +
    '<circle cx="36" cy="36" r="35" fill="#E85D2A" fill-opacity="0.12"/>' +
    '<circle cx="36" cy="36" r="34" stroke="#F6F4EE" stroke-opacity="0.85" stroke-width="1.6"/>' + ticks +
    '<path d="M16 50 L30 28 L36 36 L44 22 L58 50 Z" fill="#E85D2A"/>' +
    '<path d="M44 22 L49 32 L45.5 30.5 L42.5 33 L39.5 30 Z" fill="#F6F4EE"/>' +
    '<path d="M30 28 L33.5 33.5 L31 33 L28.5 31.5 Z" fill="#F6F4EE" fill-opacity="0.85"/>' +
    '<path d="M16 50 H58" stroke="#F6F4EE" stroke-width="1.8" stroke-linecap="round"/>' +
    '<path d="M36 5 L39 12 L36 10.5 L33 12 Z" fill="#A3E635"/>' +
    '</g></svg>';
}

/* ---------------------------------------------------------------------------
 * 10. ART TAMBAHAN (hazard, avatar, garis transit, peta, lencana)
 * ------------------------------------------------------------------------- */

ICONS.flower = '<circle cx="12" cy="12" r="2.5"/><path d="M12 9.5V4M12 14.5V20M9.5 12H4M14.5 12H20M10.2 10.2L6.3 6.3M13.8 13.8l3.9 3.9M10.2 13.8l-3.9 3.9M13.8 10.2l3.9-3.9"/>';
ICONS.clipboard = '<rect x="5" y="4" width="14" height="17" rx="2"/><path d="M9 4V3h6v1M9 10h6M9 14h6M9 18h3"/>';
ICONS.battery = '<rect x="2" y="7" width="17" height="10" rx="2"/><path d="M22 11v2M5 10v4M8 10v4"/>';

// Garis-garis hazard diagonal (crimson / obsidian)
function hazardSvg(w, h, a, b) {
  let s = svgOpen(w, h) + '<rect width="' + w + '" height="' + h + '" fill="' + (a || C.crimson) + '"/>';
  for (let x = -h; x < w + h; x += 16) {
    s += '<path d="M' + n1(x) + ' ' + h + ' L' + n1(x + h) + ' 0 L' + n1(x + h + 8) + ' 0 L' + n1(x + 8) + ' ' + h + ' Z" fill="' + (b || C.void) + '" fill-opacity="0.85"/>';
  }
  return s + '</svg>';
}

// Avatar dengan cincin kontur topografi
function avatarSvg(size) {
  const c = size / 2;
  let s = svgOpen(size, size) + '<circle cx="' + c + '" cy="' + c + '" r="' + c + '" fill="#F6F4EE"/>';
  const R = rng(size);
  for (let k = 0; k < 4; k++) {
    const pts = [];
    const r0 = c - 1.5 - k * (size * 0.05);
    for (let i = 0; i < 24; i++) {
      const a = (i / 24) * Math.PI * 2;
      const rr = r0 * (1 + 0.035 * Math.sin(3 * a + k + R()));
      pts.push([c + Math.cos(a) * rr, c + Math.sin(a) * rr]);
    }
    s += '<path d="' + smoothClosed(pts) + '" stroke="' + (k === 0 ? C.orange : C.moss) + '" stroke-width="' + (k === 0 ? 2 : 1) + '" stroke-opacity="' + (k === 0 ? 1 : 0.5) + '"/>';
  }
  s += '<circle cx="' + c + '" cy="' + c + '" r="' + n1(c * 0.62) + '" fill="#16302B"/>';
  return s + '</svg>';
}

async function avatar(parent, size, initial) {
  const f = await F(parent, { name: 'Avatar Topo Ring', w: size, h: size });
  svgNode(f, avatarSvg(size), 'Ring', 0, 0);
  const t = await T(f, initial, 'Heading/H1', '#FFFFFF', { font: 'dXBold', size: Math.round(size * 0.36), lh: Math.round(size * 0.4), width: size, align: 'CENTER' });
  t.x = 0; t.y = (size - t.height) / 2;
  return f;
}

function dashedVSvg(h, color) {
  return svgOpen(4, Math.max(2, h)) + '<path d="M2 1 V' + n1(Math.max(2, h) - 1) + '" stroke="' + color + '" stroke-width="2" stroke-dasharray="5 5" stroke-linecap="round"/></svg>';
}

// Lencana hexagon untuk mastery wilayah
function badgeSvg(size, color, done) {
  const c = size / 2;
  const hex = r => {
    const p = [];
    for (let k = 0; k < 6; k++) { const a = (k * 60 - 90) * Math.PI / 180; p.push(n1(c + Math.cos(a) * r) + ',' + n1(c + Math.sin(a) * r)); }
    return p.join(' ');
  };
  return svgOpen(size, size) +
    '<polygon points="' + hex(c - 1) + '" fill="' + color + '" stroke="#FFFFFF" stroke-width="2" stroke-linejoin="round"/>' +
    '<polygon points="' + hex(c - 6) + '" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1" stroke-dasharray="2 2"/>' +
    '<path d="M' + n1(c - 13) + ' ' + n1(c + 7) + ' L' + n1(c - 4) + ' ' + n1(c - 7) + ' L' + n1(c + 1) + ' ' + n1(c - 1) + ' L' + n1(c + 5) + ' ' + n1(c - 9) + ' L' + n1(c + 14) + ' ' + n1(c + 7) + ' Z" fill="#FFFFFF"/>' +
    (done ? '<circle cx="' + n1(size - 9) + '" cy="9" r="7" fill="#A3E635" stroke="#FFFFFF" stroke-width="1.5"/><path d="M' + n1(size - 12) + ' 9 l2 2 l4 -4" stroke="#0B0E0D" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>' : '') +
    '</svg>';
}

/* ---------------------------------------------------------------------------
 * 11. SECTION 01 — DISCOVERY & VOLCANIC SAFETY
 * ------------------------------------------------------------------------- */

async function buildS01() {
  const H = 852;
  const s = await makeScreen('01_Splash_&_Onboarding', C.pine);
  sizeV(s, 'FIXED');
  s.resize(W, H);

  // latar: kontur 8% + siluet pegunungan sepertiga bawah + scrim
  screenBackdrop(s, H, '#F6F4EE', 0.08, 5, [{ x: 70, y: 150, rings: 10, step: 18 }, { x: 340, y: 400, rings: 12, step: 17 }, { x: 110, y: 700, rings: 9, step: 20 }]);
  const mtn = svgNode(null, createMountainHeroSvg('splash', W, 380), 'Siluet Pegunungan Lapis');
  s.insertChild(1, mtn); abs(mtn, 0, H - 380);
  const scrim = svgNode(null, svgOpen(W, 260) + '<defs>' + linGrad('scrim01', [[0, '#16302B', 0], [0.55, '#0E201C', 0.7], [1, '#0B0E0D', 0.95]]) + '</defs><rect width="' + W + '" height="260" fill="url(#scrim01)"/></svg>', 'Scrim Bawah');
  s.insertChild(2, scrim); abs(scrim, 0, H - 260);

  await statusBar(s, true);

  const hero = await F(s, { name: 'Brand Hero', dir: 'V', w: 'fill', pad: [26, 24, 0, 24], gap: 14 });
  svgNode(hero, emblemSvg(76), 'Emblem Kompas-Puncak');
  await T(hero, 'KUMENDAKI', 'Display/Hero', '#FFFFFF', { font: 'dXBold', size: 40, lh: 44, ls: 6, name: 'Wordmark' });
  await T(hero, 'Navigasi Cerdas, Aman & Terpersonalisasi di Atap Nusantara', 'Body/Default', C.mist, { size: 16, lh: 24, fill: true, name: 'Tagline' });
  await pill(hero, 'FIELD JOURNAL • EKSPEDISI NO. 001', { fg: C.lime, stroke: C.lime, strokeOpacity: 0.4, pad: [5, 10, 5, 10], t: { size: 10, lh: 12, ls: 6 } });

  const feats = await F(s, { name: 'Fitur Glassmorphic', dir: 'V', w: 'fill', pad: [26, PAD, 0, PAD], gap: 10 });
  const featData = [
    ['alert', 'Filter Otomatis Status Vulkanik & Cuaca', 'Sinkron PVMBG & BMKG — jalur berbahaya dikunci otomatis'],
    ['gps', 'Pelacakan GPS Offline Antar-Pos', 'Geofence 25 m per pos, hemat baterai, tanpa sinyal seluler'],
    ['shield', 'Paspor Digital & Koleksi Stiker Gunung', 'Validasi anti-fake GPS, satu stiker untuk tiap puncak'],
  ];
  for (const fd of featData) {
    const r = await F(feats, { name: 'Fitur / ' + fd[1], dir: 'H', w: 'fill', pad: 14, gap: 14, align: 'CENTER', fill: '#FFFFFF', fillOpacity: 0.07, stroke: '#FFFFFF', strokeOpacity: 0.14, radius: 16, effects: [bgBlur(16)] });
    const ib = await F(r, { name: 'Ikon', dir: 'H', w: 44, h: 44, justify: 'CENTER', align: 'CENTER', radius: 12, fill: C.orange, fillOpacity: 0.18 });
    icon(ib, fd[0], 22, C.orange);
    const col = await F(r, { name: 'Teks', dir: 'V', gap: 3, w: 'fill' });
    await T(col, fd[1], 'Body/Strong', '#FFFFFF', { fill: true });
    await T(col, fd[2], 'Body/Default', C.mist, { size: 12, lh: 16, fill: true, opacity: 0.85 });
  }

  const sp = await F(s, { name: 'Spacer Fleksibel', dir: 'V', w: 'fill' });
  sp.layoutGrow = 1;

  const cta = await F(s, { name: 'CTA', dir: 'V', w: 'fill', pad: [0, PAD, 34, PAD], gap: 10, align: 'CENTER' });
  const go = await button(cta, 'Mulai Ekspedisi', { h: 56, size: 16, iconRight: 'arrowRight' });
  wire(go, '02', 'SMART_ANIMATE');
  const login = await F(cta, { name: 'Button / Masuk ke Akun Pendaki', dir: 'H', gap: 6, pad: [10, 14, 10, 14], align: 'CENTER', justify: 'CENTER' });
  await T(login, 'Masuk ke Akun Pendaki', 'Body/Strong', '#FFFFFF', { size: 15 });
  wire(login, '02', 'DISSOLVE');
  await T(cta, 'DATA STATUS: PVMBG ESDM & BMKG • MODE OFFLINE TERSEDIA', 'Mono/Tag', C.dimText, { size: 9.5, lh: 12, ls: 4 });
  return s;
}

// Grid metadata 3 kolom untuk kartu gunung
async function metaGrid(parent, level, levelLabel, est, thirdLabel, thirdValue) {
  const g = await F(parent, { name: 'Metadata', dir: 'H', w: 'fill', gap: 10 });
  const c1 = await F(g, { name: 'Kesulitan', dir: 'V', gap: 5, w: 'fill' });
  await T(c1, 'KESULITAN', 'Mono/Tag', C.slate, { size: 9.5, lh: 12, ls: 6 });
  await difficultyMeter(c1, level, { segW: 10, segH: 5 });
  await T(c1, levelLabel, 'Mono/Stat', C.ink, { size: 12, lh: 15 });
  const c2 = await F(g, { name: 'Estimasi', dir: 'V', gap: 5, w: 'fill' });
  await T(c2, 'ESTIMASI', 'Mono/Tag', C.slate, { size: 9.5, lh: 12, ls: 6 });
  await T(c2, est, 'Mono/Stat', C.ink, { size: 13, lh: 16 });
  const c3 = await F(g, { name: thirdLabel, dir: 'V', gap: 5, w: 'fill' });
  await T(c3, thirdLabel, 'Mono/Tag', C.slate, { size: 9.5, lh: 12, ls: 6, fill: true });
  await T(c3, thirdValue, 'Mono/Stat', C.orange, { size: 13, lh: 16 });
  return g;
}

async function buildS02() {
  const s = await makeScreen('02_Explore_&_Volcanic_Safety_Gate', C.alabaster, { padBottom: 120 });
  await statusBar(s, false);

  const hd = await body(s, { pad: [8, PAD, 0, PAD], gap: 14, name: 'Header' });
  const top = await row(hd, { justify: 'SPACE_BETWEEN' });
  const greet = await F(top, { name: 'Sapaan', dir: 'V', gap: 2 });
  await T(greet, 'SELAMAT PAGI • RABU, 25 NOV', 'Mono/Tag', C.slate, { size: 10, lh: 12, ls: 4 });
  await T(greet, 'Halo, Rafly', 'Display/Hero', C.ink);
  await avatar(top, 46, 'R');

  const meta = await row(hd, { gap: 8, wrap: true, wrapGap: 8 });
  await pill(meta, 'Purwokerto, Jateng', { icon: 'pin', iconColor: C.orange, bg: C.sand, fg: C.ink, style: 'Body/Strong', t: { size: 13, lh: 16 }, pad: [7, 12, 7, 10] });
  await pill(meta, 'PVMBG & BMKG • Aktif', { dot: C.lime, bg: C.pine, fg: '#FFFFFF', pad: [8, 12, 8, 10] });

  const search = await F(hd, { name: 'Search Field', dir: 'H', w: 'fill', h: 50, pad: [0, 7, 0, 14], gap: 10, align: 'CENTER', fill: C.sand, radius: 14 });
  icon(search, 'search', 20, C.slate);
  await T(search, 'Cari gunung, jalur, atau provinsi...', 'Body/Default', C.slate, { grow: true });
  const flt = await F(search, { name: 'Filter', dir: 'H', w: 36, h: 36, justify: 'CENTER', align: 'CENTER', radius: 10, fill: C.pine });
  icon(flt, 'sliders', 18, '#FFFFFF');

  const chipsWrap = await F(hd, { name: 'Filter Chips (scroll horizontal)', w: 'fill', h: 36, clip: true });
  try { chipsWrap.overflowDirection = 'HORIZONTAL'; } catch (e) { /* tidak kritis */ }
  const chips = await F(chipsWrap, { name: 'Chips', dir: 'H', gap: 8 });
  chips.x = 0; chips.y = 0;
  const chipDefs = [['Semua (48)', true], ['Aman Didaki', false, C.moss], ['Jawa Tengah', false], ['Pemula', false], ['Tektok', false]];
  for (const cd of chipDefs) {
    await pill(chips, cd[0], { bg: cd[1] ? C.pine : C.paper, fg: cd[1] ? '#FFFFFF' : C.ink, stroke: cd[1] ? null : C.hairline, dot: cd[2], style: 'Body/Strong', t: { size: 13, lh: 16 }, pad: [9, 14, 9, 14] });
  }

  const list = await body(s, { pad: [22, PAD, 0, PAD], gap: 16, name: 'Daftar Gunung' });
  await sectionLabel(list, 'Gunung di Sekitarmu', '3 DARI 48');

  /* Kartu 1 — Prau (aman) */
  const c1 = await card(list, { name: 'Card / Gunung Prau (Aman)', pad: 0, gap: 0, clip: true });
  const a1 = await F(c1, { name: 'Artwork', w: 'fill', h: 150, clip: true });
  svgNode(a1, createMountainHeroSvg('prau', INNER, 150), 'Sunrise Emas Prau', 0, 0);
  const ph = await pill(a1, '24 Foto', { icon: 'camera', bg: C.ink, bgOpacity: 0.6, fg: '#FFFFFF', effects: [bgBlur(8)] });
  abs(ph, INNER - 12 - ph.width, 12);
  const b1 = await F(c1, { name: 'Isi', dir: 'V', w: 'fill', pad: 16, gap: 10 });
  const t1 = await row(b1, { justify: 'SPACE_BETWEEN' });
  await T(t1, 'Gunung Prau', 'Heading/H2', C.ink);
  await T(t1, '2.590 mdpl', 'Mono/Stat', C.ink);
  await T(b1, 'Dieng, Wonosobo • Jawa Tengah', 'Body/Default', C.slate, { size: 13, lh: 18 });
  await statusPill(b1, 'safe', 'AMAN DIDAKI • 14°C Cerah');
  await divider(b1);
  await metaGrid(b1, 2, 'Pemula (2/5)', 'Est. 3–4 Jam', 'DARI PURWOKERTO', 'Rp 65rb');

  /* Kartu 2 — Merapi (blacklist gate) */
  const c2 = await card(list, { name: 'Card / Gunung Merapi (Blacklist Gate)', pad: 0, gap: 0, clip: true, stroke: C.crimson, strokeW: 1.5, fill: '#F2EEE7' });
  svgNode(c2, hazardSvg(INNER, 12), 'Hazard Stripe Header');
  const a2 = await F(c2, { name: 'Artwork (Dimmed)', w: 'fill', h: 104, clip: true });
  const mer = svgNode(a2, createMountainHeroSvg('merapi', INNER, 104), 'Kawah Merapi Berasap', 0, 0);
  mer.opacity = 0.55;
  const lockP = await pill(a2, 'TERKUNCI OLEH SISTEM', { icon: 'lock', bg: C.void, bgOpacity: 0.75, fg: '#FFFFFF', t: { font: 'mBold' } });
  abs(lockP, (INNER - lockP.width) / 2, 38);
  const ban = await F(c2, { name: 'Banner Blacklist', dir: 'H', w: 'fill', pad: [10, 14, 10, 14], gap: 8, align: 'CENTER', fill: C.crimson });
  await T(ban, '⛔ STATUS SIAGA (LEVEL III) — BLACKLIST SEMENTARA', 'Mono/Tag', '#FFFFFF', { font: 'mBold', fill: true, size: 11, lh: 15 });
  const b2 = await F(c2, { name: 'Isi', dir: 'V', w: 'fill', pad: 16, gap: 10 });
  const t2 = await row(b2, { justify: 'SPACE_BETWEEN' });
  await T(t2, 'Gunung Merapi', 'Heading/H2', C.slate);
  await T(t2, '2.930 mdpl', 'Mono/Stat', C.slate);
  await T(b2, 'Pendakian ditutup otomatis oleh sistem karena peningkatan aktivitas vulkanik & guguran lava.', 'Body/Default', C.ink, { fill: true });
  await T(b2, 'SUMBER: PVMBG • DIPERBARUI 06.00 WIB', 'Mono/Tag', C.crimson, { size: 10, lh: 12, ls: 4 });
  await button(b2, 'Pendakian Dikunci', { variant: 'locked', icon: 'lock', h: 46, size: 14 });
  const alt = await button(b2, 'Lihat Gunung Alternatif Aman →', { variant: 'outline', h: 46, size: 14 });
  wire(alt, '03', 'SMART_ANIMATE');

  /* Kartu 3 — Sindoro (featured) */
  const c3 = await card(list, { name: 'Card / Gunung Sindoro (Featured)', pad: 0, gap: 0, clip: true, effects: [shadow(6, 18, 0.08)] });
  const a3 = await F(c3, { name: 'Artwork', w: 'fill', h: 178, clip: true });
  svgNode(a3, createMountainHeroSvg('sindoro', INNER, 178), 'Kerucut Kembar Sindoro–Sumbing', 0, 0);
  const feat = await pill(a3, 'EKSPEDISI UNGGULAN', { bg: C.orange, fg: '#FFFFFF', t: { font: 'mBold', size: 10, lh: 12, ls: 6 } });
  abs(feat, 12, 12);
  const ph3 = await pill(a3, '32 Foto', { icon: 'camera', bg: C.ink, bgOpacity: 0.6, fg: '#FFFFFF' });
  abs(ph3, INNER - 12 - ph3.width, 12);
  const b3 = await F(c3, { name: 'Isi', dir: 'V', w: 'fill', pad: 16, gap: 10 });
  const t3 = await row(b3, { justify: 'SPACE_BETWEEN' });
  await T(t3, 'Gunung Sindoro', 'Heading/H2', C.ink);
  await T(t3, '3.153 mdpl', 'Mono/Stat', C.ink);
  await T(b3, 'Temanggung • Wonosobo, Jawa Tengah', 'Body/Default', C.slate, { size: 13, lh: 18 });
  await statusPill(b3, 'safe', 'AMAN DIDAKI • 11°C Berawan');
  await divider(b3);
  await metaGrid(b3, 4, 'Sulit (4/5)', 'Est. 7–8 Jam', 'JALUR', 'Via Kledung');
  const more = await row(b3, { justify: 'SPACE_BETWEEN', pad: [4, 0, 0, 0] });
  await T(more, 'Lihat Detail & Fakta Unik', 'Body/Strong', C.orange);
  icon(more, 'arrowRight', 18, C.orange);
  wire(c3, '03', 'SMART_ANIMATE');

  const h = finalizeScreen(s, 1280);
  screenBackdrop(s, h, C.pine, 0.05, 8, [{ x: 330, y: 70, rings: 9, step: 16 }, { x: 40, y: 640, rings: 10, step: 18 }, { x: 360, y: 1150, rings: 8, step: 18 }]);
  await bottomNav(s, h, 'Jelajah', false);
  return s;
}

async function buildS03() {
  const s = await makeScreen('03_Mountain_Detail_&_Fakta_Unik', C.alabaster, { padBottom: 116 });

  /* Hero 260px */
  const hero = await F(s, { name: 'Hero Header', w: 'fill', h: 260, clip: true });
  svgNode(hero, createMountainHeroSvg('sindoro', W, 260), 'Artwork Sindoro Berlapis', 0, 0);
  await statusBar(hero, false, true);
  const back = await F(hero, { name: 'Tombol Kembali', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: '#FFFFFF', fillOpacity: 0.92, effects: [shadow(2, 8, 0.12)], x: 16, y: 56 });
  icon(back, 'back', 20, C.ink);
  wire(back, 'BACK');
  const bm = await F(hero, { name: 'Tombol Bookmark', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: '#FFFFFF', fillOpacity: 0.92, effects: [shadow(2, 8, 0.12)], x: W - 56, y: 56 });
  icon(bm, 'bookmark', 19, C.ink);
  const sh = await F(hero, { name: 'Tombol Bagikan', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: '#FFFFFF', fillOpacity: 0.92, effects: [shadow(2, 8, 0.12)], x: W - 104, y: 56 });
  icon(sh, 'share', 19, C.ink);
  const dl = await pill(hero, 'Unduh Peta Offline (14 MB)', { icon: 'download', iconColor: C.lime, bg: C.pine, fg: '#FFFFFF', style: 'Body/Strong', t: { size: 13, lh: 16 }, pad: [9, 14, 9, 12], effects: [shadow(4, 14, 0.3)] });
  abs(dl, 16, 206);
  wire(dl, '11', 'SMART_ANIMATE');

  /* Judul & telemetri */
  const b = await body(s, { pad: [20, PAD, 0, PAD], gap: 12, name: 'Judul & Telemetri' });
  await T(b, 'Gunung Sindoro', 'Display/Hero', C.ink);
  const alt = await row(b, { gap: 6, align: 'BASELINE' });
  await T(alt, '3.153', 'Mono/Altitude-Hero', C.orange);
  await T(alt, 'mdpl', 'Mono/Stat', C.slate);
  await T(b, 'Temanggung, Jawa Tengah • Stratovolcano', 'Body/Default', C.slate);
  await statusPill(b, 'safe', 'AMAN • Cuaca Puncak 6°C–12°C');
  await statGrid(b, [['KESULITAN', '4/5'], ['DURASI', '7–8 Jam'], ['JARAK', '7,4 km'], ['ELEV GAIN', '+1.733m']], { fill: C.sand, dividers: true, divColor: '#D6CFC1', cellPad: [0, 6, 0, 6], valueOpts: { size: 13, lh: 16 } });

  /* Tab segmented */
  const tabs = await F(b, { name: 'Segmented Tabs', dir: 'H', w: 'fill', pad: 4, gap: 4, fill: C.sand, radius: 14 });
  const tdefs = [['Info & Fakta', true], ['Rute Basecamp', false], ['Galeri (32)', false]];
  for (const td of tdefs) {
    const tb = await F(tabs, { name: 'Tab / ' + td[0], dir: 'H', h: 38, justify: 'CENTER', align: 'CENTER', radius: 10, fill: td[1] ? C.paper : null, effects: td[1] ? [shadow(1, 4, 0.1)] : undefined });
    sizeH(tb, 'FILL');
    await T(tb, td[0], 'Body/Strong', td[1] ? C.ink : C.slate, { size: 13, lh: 16 });
    if (td[0] === 'Rute Basecamp') wire(tb, '04', 'SMART_ANIMATE');
  }

  /* Fakta & ekosistem */
  const fk = await body(s, { pad: [22, PAD, 0, PAD], gap: 14, name: 'Fakta Menarik' });
  await sectionLabel(fk, 'Fakta Menarik & Ekosistem', 'FIELD NOTES');
  const f1 = await card(fk, { name: 'Fakta / Kawah Kembar & Padang Edelweiss' });
  const h1 = await row(f1, { gap: 12 });
  const i1 = await F(h1, { name: 'Ikon', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: C.mossTint });
  icon(i1, 'flower', 20, C.moss);
  await T(h1, 'Kawah Kembar & Padang Edelweiss', 'Heading/H2', C.ink, { fill: true, grow: true });
  await T(f1, 'Kaldera puncak Sindoro menyimpan kawah aktif berfumarol dengan dinding belerang kekuningan. Dari sabana atas hingga bibir kawah, hamparan edelweiss jawa (Anaphalis javanica) tumbuh di tanah vulkanik — dilindungi, dilarang dipetik.', 'Body/Default', C.ink, { fill: true });
  const tg1 = await row(f1, { gap: 6 });
  for (const tg of ['GEOLOGI', 'BOTANI', 'DILINDUNGI']) await pill(tg1, tg, { bg: tg === 'DILINDUNGI' ? C.mossTint : C.sand, fg: tg === 'DILINDUNGI' ? C.moss : C.slate, t: { size: 10, lh: 12, ls: 4 } });

  const f2 = await card(fk, { name: 'Fakta / Regulasi Ketat Basecamp Kledung' });
  const h2 = await row(f2, { gap: 12 });
  const i2 = await F(h2, { name: 'Ikon', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: C.orangeTint });
  icon(i2, 'clipboard', 20, C.orange);
  await T(h2, 'Regulasi Ketat Basecamp Kledung', 'Heading/H2', C.ink, { fill: true, grow: true });
  const rules = [
    ['check', 'Booking SIMAKSI online wajib sebelum hari pendakian'],
    ['check', 'Check-in & check-out logistik: sampah dicocokkan per item'],
    ['alert', 'Dilarang membawa tisu basah; tisu kering tidak berlebihan'],
    ['check', 'Seluruh sampah wajib dibawa turun ke basecamp'],
  ];
  for (const rl of rules) {
    const rr = await row(f2, { gap: 10, align: 'MIN' });
    icon(rr, rl[0], 16, rl[0] === 'alert' ? C.crimson : C.moss, 2.4);
    await T(rr, rl[1], 'Body/Default', C.ink, { fill: true, grow: true, size: 13, lh: 18 });
  }
  await pill(f2, 'ATURAN BASECAMP KLEDUNG • BERLAKU 2026', { bg: C.sand, fg: C.slate, t: { size: 10, lh: 12, ls: 4 } });

  /* Preview elevasi */
  const ev = await card(fk, { name: 'Checkpoint Elevation Preview', gap: 10 });
  const evh = await row(ev, { justify: 'SPACE_BETWEEN' });
  await T(evh, 'Profil Elevasi Jalur', 'Heading/H2', C.ink);
  await T(evh, '7,4 KM • +1.733 M', 'Mono/Tag', C.orange, { font: 'mBold' });
  await buildElevationChart(ev, INNER - 32, 128, { progress: 4, labels: 'full', padT: 24 });
  await T(ev, 'Basecamp (1.420m) → Pos 1 → Pos 2 → Pos 3 Watu Tatah → Puncak (3.153m)', 'Mono/Tag', C.slate, { size: 10, lh: 14, fill: true });

  const h = finalizeScreen(s, 1360);

  /* Sticky bottom bar */
  const bar = await F(s, { name: 'Sticky Bottom Bar', dir: 'V', w: W, pad: [12, PAD, 26, PAD], gap: 0, fill: C.paper, effects: [shadow(-6, 20, 0.08)] });
  stroke(bar, C.hairline, 1, 1, 'INSIDE');
  try { bar.strokeTopWeight = 1; bar.strokeBottomWeight = 0; bar.strokeLeftWeight = 0; bar.strokeRightWeight = 0; } catch (e) { /* stroke penuh tetap rapi */ }
  const cta = await button(bar, 'Rencanakan Pendakian & Logistik', { iconRight: 'arrowRight', h: 52 });
  wire(cta, '05', 'SMART_ANIMATE');
  abs(bar, 0, h - 90);
  try { s.numberOfFixedChildren = 1; } catch (e) { /* tidak kritis */ }
  return s;
}

/* ---------------------------------------------------------------------------
 * 12. SECTION 02 — TRANSIT & EXPEDITION PREPARATION
 * ------------------------------------------------------------------------- */

async function buildS04() {
  const s = await makeScreen('04_Multimodal_Basecamp_Transit', C.alabaster, { padBottom: 40 });
  await statusBar(s, false);
  await appBar(s, 'Rute ke Basecamp', 'Gunung Sindoro (Via Kledung)');
  const b = await body(s, { pad: [12, PAD, 0, PAD], gap: 16, name: 'Konten' });

  /* Ringkasan rute */
  const rc = await F(b, { name: 'Route Summary Card', dir: 'V', w: 'fill', pad: 18, gap: 12, fill: C.pine, radius: 20, clip: true });
  const rcBg = svgNode(null, createTopographicPatternSvg(INNER, 260, '#FFFFFF', 0.07, { seed: 41, centers: [{ x: 300, y: 40, rings: 9, step: 14 }] }), 'Topo');
  rc.insertChild(0, rcBg); abs(rcBg, 0, 0); rcBg.locked = true;
  const endpoint = async (label, text, kind) => {
    const r = await row(rc, { gap: 12 });
    const mk = await F(r, { name: 'Marker', dir: 'H', w: 16, h: 16, justify: 'CENTER', align: 'CENTER', radius: 8, fill: kind === 'start' ? C.lime : C.orange });
    if (kind === 'end') icon(mk, 'flag', 10, '#FFFFFF', 2.6);
    const c = await F(r, { name: 'Teks', dir: 'V', gap: 1, w: 'fill' });
    await T(c, label, 'Mono/Tag', C.dimText, { size: 9.5, lh: 12, ls: 6 });
    await T(c, text, 'Body/Strong', '#FFFFFF', { size: 15, fill: true });
  };
  await endpoint('ASAL', 'Stasiun Purwokerto (PWT)', 'start');
  const conn = await row(rc, { pad: [0, 0, 0, 6] });
  svgNode(conn, dashedVSvg(18, C.dimText), 'Konektor');
  await endpoint('TUJUAN', 'Basecamp Grassindo Kledung', 'end');
  await divider(rc, '#FFFFFF', 0.12);
  const pr = await row(rc, { gap: 10 });
  const p1 = await F(pr, { name: 'Total Waktu', dir: 'V', gap: 3, w: 'fill', pad: 12, radius: 12, fill: '#FFFFFF', fillOpacity: 0.08 });
  await T(p1, 'TOTAL WAKTU', 'Mono/Tag', C.mist, { size: 9.5, lh: 12, ls: 6 });
  await T(p1, '4 Jam 15 Mnt', 'Mono/Stat', '#FFFFFF');
  const p2 = await F(pr, { name: 'Est. Ongkos', dir: 'V', gap: 3, w: 'fill', pad: 12, radius: 12, fill: C.orange });
  await T(p2, 'EST. ONGKOS', 'Mono/Tag', '#FFFFFF', { size: 9.5, lh: 12, ls: 6, opacity: 0.85 });
  await T(p2, 'Rp 85.000', 'Mono/Stat', '#FFFFFF');

  /* Timeline */
  await sectionLabel(b, 'Tahapan Perjalanan', '3 TAHAP • MULTIMODA');
  const tl = await F(b, { name: 'Transit Timeline', dir: 'V', w: 'fill', gap: 12 });
  const steps = [
    ['train', 'TAHAP 1 • KERETA / BUS ANTAR-KOTA', 'KA Kamandaka / Bus Efisiensi', 'Terminal Mendolo, Wonosobo', '3 Jam 00 Mnt', 'Rp 50.000'],
    ['bus', 'TAHAP 2 • ANGKUTAN PENYAMBUNG', 'Bus Mikro Jurusan Magelang / Semarang', 'Pertigaan Kledung', '45 Mnt', 'Rp 15.000'],
    ['moto', 'TAHAP 3 • TRANSPORTASI LOKAL BASECAMP', 'Ojek Pangkalan / Mobil Bak Terbuka', 'Pos Registrasi Basecamp Kledung', '15 Mnt (Tanjakan Batu)', 'Rp 20.000'],
  ];
  const rows = [];
  for (let i = 0; i < steps.length; i++) {
    const st = steps[i];
    const r = await F(tl, { name: 'Tahap ' + (i + 1), dir: 'H', w: 'fill', gap: 12 });
    const nc = await F(r, { name: 'Node', dir: 'V', w: 36, pad: [14, 0, 0, 0], align: 'CENTER' });
    const node = await F(nc, { name: 'Nomor', dir: 'H', w: 36, h: 36, justify: 'CENTER', align: 'CENTER', radius: 18, fill: C.paper, stroke: C.orange, strokeW: 2 });
    await T(node, String(i + 1), 'Mono/Stat', C.orange);
    const cd = await card(r, { name: 'Detail Tahap', pad: 14, gap: 8 });
    const hr = await row(cd, { gap: 8 });
    icon(hr, st[0], 18, C.orange);
    await T(hr, st[1], 'Mono/Tag', C.orange, { size: 9.5, lh: 12, ls: 4, fill: true, grow: true });
    await T(cd, st[2], 'Body/Strong', C.ink, { fill: true });
    const to = await row(cd, { gap: 6, align: 'MIN' });
    icon(to, 'arrowRight', 16, C.slate);
    await T(to, st[3], 'Body/Default', C.slate, { size: 13, lh: 18, fill: true, grow: true });
    const pl = await F(cd, { name: 'Pills', dir: 'H', w: 'fill', gap: 6, wrap: true, wrapGap: 6 });
    await pill(pl, st[4], { icon: 'clock', bg: C.sand, fg: C.ink });
    await pill(pl, st[5], { bg: C.orangeTint, fg: C.orange, t: { font: 'mBold' } });
    rows.push(r);
  }
  // baris tiba
  const fr = await F(tl, { name: 'Tiba', dir: 'H', w: 'fill', gap: 12 });
  const fnc = await F(fr, { name: 'Node', dir: 'V', w: 36, pad: [14, 0, 0, 0], align: 'CENTER' });
  const fnode = await F(fnc, { name: 'Finish', dir: 'H', w: 36, h: 36, justify: 'CENTER', align: 'CENTER', radius: 18, fill: C.lime });
  icon(fnode, 'flag', 18, C.void);
  const fcard = await card(fr, { name: 'Tiba di Basecamp', pad: 14, gap: 4, fill: C.mossTint, stroke: C.moss, strokeOpacity: 0.3 });
  await T(fcard, 'TIBA • ESTIMASI 11.45 WIB', 'Mono/Tag', C.moss, { size: 9.5, lh: 12, ls: 4 });
  await T(fcard, 'Basecamp Grassindo Kledung', 'Body/Strong', C.ink, { fill: true });
  await T(fcard, 'Registrasi SIMAKSI & pemeriksaan logistik sampah', 'Body/Default', C.slate, { size: 13, lh: 18, fill: true });
  rows.push(fr);
  // garis transit putus-putus di belakang node
  const y0 = rows[0].y + 32, yN = rows[rows.length - 1].y + 32;
  const line = svgNode(null, dashedVSvg(Math.max(10, yN - y0), C.orange), 'Garis Transit Putus-putus');
  tl.insertChild(0, line);
  abs(line, 16, y0);

  /* Catatan lapangan offline */
  const note = await F(b, { name: 'Offline Field Note', dir: 'V', w: 'fill', pad: [14, 16, 14, 16], gap: 8, fill: C.amberTint, stroke: C.amber, strokeW: 1, radius: 14 });
  try { note.strokeLeftWeight = 4; } catch (e) { /* abaikan */ }
  const nh = await row(note, { gap: 8 });
  await T(nh, '💡', 'Body/Strong', C.ink);
  await T(nh, 'Catatan Lapangan', 'Body/Strong', '#8A4B05');
  await T(note, 'Bus mikro terakhir melintas pukul 17.30 WIB. Kontak Koordinator Ojek Kledung (Pak Slamet: 0813-2844-XXXX) otomatis tersimpan offline.', 'Body/Default', C.ink, { fill: true });
  await pill(note, 'TERSIMPAN OFFLINE • 12 KB', { icon: 'check', bg: '#FFFFFF', fg: '#8A4B05', t: { size: 10, lh: 12, ls: 4 } });

  const nx = await button(b, 'Lanjut ke Smart Checklist', { iconRight: 'arrowRight' });
  wire(nx, '05', 'SMART_ANIMATE');

  finalizeScreen(s, 1140);
  return s;
}

async function buildS05() {
  const s = await makeScreen('05_Smart_Dynamic_Checklist', C.alabaster, { padBottom: 120 });
  await statusBar(s, false);
  const b = await body(s, { pad: [8, PAD, 0, PAD], gap: 16, name: 'Konten' });

  const hd = await F(b, { name: 'Header', dir: 'V', w: 'fill', gap: 4 });
  await T(hd, 'PERSIAPAN • H-3 KEBERANGKATAN', 'Mono/Tag', C.orange, { size: 10, lh: 12, ls: 6 });
  await T(hd, 'Smart Checklist Logistik', 'Display/Hero', C.ink, { fill: true });
  const loc = await row(hd, { gap: 6 });
  icon(loc, 'pin', 16, C.slate);
  await T(loc, 'Gunung Sindoro • Via Kledung', 'Body/Default', C.slate);

  /* Mode trip */
  const sw = await F(b, { name: 'Trip Mode Switcher', dir: 'H', w: 'fill', pad: 4, gap: 4, fill: C.sand, radius: 14 });
  const m1 = await F(sw, { name: 'Mode / Tektok', dir: 'H', h: 42, justify: 'CENTER', align: 'CENTER', radius: 10 });
  sizeH(m1, 'FILL');
  await T(m1, 'Tektok (1 Hari)', 'Body/Strong', C.slate, { size: 13, lh: 16 });
  const m2 = await F(sw, { name: 'Mode / Camping (Aktif)', dir: 'H', h: 42, gap: 6, justify: 'CENTER', align: 'CENTER', radius: 10, fill: C.pine });
  sizeH(m2, 'FILL');
  await E(m2, { size: 7, fill: C.lime });
  await T(m2, 'Camping (2H1M) • Aktif', 'Body/Strong', '#FFFFFF', { size: 13, lh: 16 });

  /* Peringatan cuaca adaptif */
  const wa = await F(b, { name: 'Weather-Adaptive Alert', dir: 'H', w: 'fill', pad: 14, gap: 12, fill: C.amberTint, stroke: C.amber, strokeW: 1, radius: 16 });
  const wi = await F(wa, { name: 'Ikon', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 20, fill: C.amber });
  icon(wi, 'wind', 20, '#FFFFFF');
  const wc = await F(wa, { name: 'Teks', dir: 'V', gap: 6, w: 'fill' });
  await T(wc, '🌬️ Penyesuaian Cuaca Otomatis', 'Body/Strong', '#8A4B05', { fill: true });
  await T(wc, 'Suhu puncak malam diprediksi 4°C dengan angin 25 km/jam. Sistem menambahkan \'Jaket Windproof & Emergency Blanket\' ke daftar wajib.', 'Body/Default', C.ink, { fill: true, size: 13, lh: 19 });
  await T(wc, 'BMKG • PRAKIRAAN PUNCAK MALAM', 'Mono/Tag', C.amber, { size: 9.5, lh: 12, ls: 4 });

  /* Progress kesiapan */
  const rd = await card(b, { name: 'Readiness Progress', gap: 10 });
  const rdh = await row(rd, { justify: 'SPACE_BETWEEN' });
  await T(rdh, 'Kesiapan Perlengkapan', 'Body/Strong', C.ink);
  await T(rdh, '14 / 17 Item (82%)', 'Mono/Stat', C.orange, { size: 13, lh: 16 });
  const trackW = INNER - 32;
  const track = await F(rd, { name: 'Progress Track', w: 'fill', h: 10, radius: 5, fill: C.sand, clip: true });
  await R(track, { name: 'Progress Fill 82%', w: Math.round(trackW * 0.82), h: 10, radius: 5, fill: C.orange, x: 0, y: 0 });
  await T(rd, '3 item wajib belum siap — 2 di bawah, 1 di daftar lengkap', 'Body/Default', C.slate, { size: 12, lh: 16, fill: true });

  /* Kategori checklist */
  const cats = [
    ['1', 'Navigasi & Keselamatan', '2/3', [[true, 'Powerbank 20.000 mAh'], [true, 'Headlamp + Baterai Cadangan'], [false, 'Emergency Blanket (Foil)', 'BARU • CUACA', 'amber']]],
    ['2', 'Pakaian & Sistem Tidur', '3/3', [[true, 'Jaket Insulated / Gunung'], [true, 'Sleeping Bag (Comfort 5°C)'], [true, 'Matras Aluminium Foil']]],
    ['3', 'Aturan Wajib Basecamp', '1/2', [[true, 'Trash Bag Besar (2 Lembar)'], [false, 'Surat Keterangan Sehat', 'WAJIB', 'crimson']]],
  ];
  for (const ct of cats) {
    const cc = await card(b, { name: 'Kategori / ' + ct[1], gap: 0, pad: [14, 16, 6, 16] });
    const ch = await row(cc, { gap: 10, pad: [0, 0, 6, 0] });
    const nb = await F(ch, { name: 'No', dir: 'H', w: 26, h: 26, justify: 'CENTER', align: 'CENTER', radius: 8, fill: C.pine });
    await T(nb, ct[0], 'Mono/Stat', '#FFFFFF', { size: 12, lh: 14 });
    await T(ch, ct[1], 'Heading/H2', C.ink, { grow: true, fill: true });
    await T(ch, ct[2], 'Mono/Stat', ct[2].split('/')[0] === ct[2].split('/')[1] ? C.moss : C.slate, { size: 12, lh: 14 });
    for (let i = 0; i < ct[3].length; i++) {
      const it = ct[3][i];
      if (i > 0) await divider(cc);
      const ir = await row(cc, { gap: 12, pad: [11, 0, 11, 0] });
      const box = await F(ir, { name: it[0] ? 'Checkbox ✓' : 'Checkbox kosong', dir: 'H', w: 22, h: 22, justify: 'CENTER', align: 'CENTER', radius: 6, fill: it[0] ? C.moss : C.paper, stroke: it[0] ? null : (it[3] === 'crimson' ? C.crimson : C.slate), strokeW: 1.6 });
      if (it[0]) icon(box, 'check', 14, '#FFFFFF', 3);
      await T(ir, it[1], it[0] ? 'Body/Default' : 'Body/Strong', it[0] ? C.slate : C.ink, { grow: true, fill: true });
      if (it[2]) await pill(ir, it[2], { bg: it[3] === 'amber' ? C.amberTint : C.crimsonTint, fg: it[3] === 'amber' ? '#8A4B05' : C.crimson, t: { size: 9, lh: 11, font: 'mBold', ls: 4 }, pad: [4, 8, 4, 8] });
    }
  }
  const moreRow = await row(b, { justify: 'CENTER', gap: 6 });
  await T(moreRow, 'Tampilkan 9 item lainnya', 'Body/Strong', C.orange);
  icon(moreRow, 'chevron', 16, C.orange);

  /* Banner darurat */
  const eb = await F(b, { name: 'Emergency Banner → P3K', dir: 'H', w: 'fill', pad: 16, gap: 12, align: 'CENTER', fill: C.crimson, radius: 16, effects: [shadow(6, 18, 0.3, C.crimson)] });
  const ei = await F(eb, { name: 'Ikon', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 20, fill: '#FFFFFF', fillOpacity: 0.16 });
  icon(ei, 'alert', 20, '#FFFFFF');
  const ec = await F(eb, { name: 'Teks', dir: 'V', gap: 3, w: 'fill' });
  await T(ec, '🚨 BUKA PANDUAN DARURAT & P3K OFFLINE →', 'Mono/Stat', '#FFFFFF', { size: 13, lh: 17, fill: true });
  await T(ec, 'Tanpa sinyal • 4 protokol triase • kontak SAR', 'Body/Default', '#FFFFFF', { size: 12, lh: 16, opacity: 0.85, fill: true });
  wire(eb, '06', 'SMART_ANIMATE');

  const h = finalizeScreen(s, 1220);
  await bottomNav(s, h, 'Persiapan', false);
  return s;
}

/* ---------------------------------------------------------------------------
 * 13. SECTION 03 — OFFLINE TELEMETRY & EMERGENCY SAR
 * ------------------------------------------------------------------------- */

async function buildS06() {
  const s = await makeScreen('06_Offline_Emergency_&_P3K_Guide', C.void, { padBottom: 40 });

  /* Header taktis */
  const hdr = await F(s, { name: 'Tactical Header', dir: 'V', w: 'fill', pad: [0, 0, 22, 0], gap: 0, fill: C.crimson });
  await statusBar(hdr, true);
  const hb = await F(hdr, { name: 'Isi Header', dir: 'V', w: 'fill', pad: [6, PAD, 0, PAD], gap: 10 });
  const hr = await row(hb, { gap: 10 });
  const back = await F(hr, { name: 'Tombol Kembali', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: '#FFFFFF', fillOpacity: 0.16 });
  icon(back, 'back', 20, '#FFFFFF');
  wire(back, 'BACK');
  await pill(hr, 'MODE DARURAT • 100% OFFLINE', { dot: C.lime, bg: C.void, fg: '#FFFFFF', t: { font: 'mBold', ls: 4 }, pad: [8, 12, 8, 10] });
  await T(hb, 'Panduan Darurat & P3K', 'Display/Hero', '#FFFFFF', { fill: true });
  await T(hb, 'Dirancang untuk terbaca jelas saat kabut, hujan, atau panik. Teks besar, kontras tinggi, tanpa sinyal.', 'Body/Default', '#FFFFFF', { size: 15, lh: 22, opacity: 0.9, fill: true });
  svgNode(s, hazardSvg(W, 12, C.crimson, C.void), 'Hazard Band');

  const b = await body(s, { pad: [20, PAD, 0, PAD], gap: 16, name: 'Konten Darurat' });

  /* Beacon GPS offline */
  const gc = await F(b, { name: 'Live Offline GPS Beacon', dir: 'V', w: 'fill', pad: 18, gap: 12, fill: C.voidCard, stroke: '#2A3330', radius: 20 });
  const gh = await row(gc, { gap: 8 });
  icon(gh, 'gps', 16, C.lime);
  await T(gh, 'GPS LOCK • 9 SATELIT • TANPA JARINGAN', 'Mono/Tag', C.lime, { size: 10, lh: 12, ls: 4 });
  await T(gc, 'Koordinat GPS Perangkat (Tanpa Sinyal Seluler):', 'Body/Default', C.mist, { fill: true });
  for (const cr of [['LAT', '7°18\'14.2"S'], ['LON', '109°55\'22.8"E']]) {
    const r = await row(gc, { gap: 12, align: 'BASELINE' });
    await T(r, cr[0], 'Mono/Tag', C.dimText, { width: 34 });
    await T(r, cr[1], 'Mono/Altitude-Hero', '#FFFFFF');
  }
  const gp = await row(gc, { gap: 8 });
  await pill(gp, '2.480 MDPL', { bg: C.lime, fg: C.void, t: { font: 'mBold' } });
  await pill(gp, 'AKURASI ±4 M', { stroke: '#3A4541', fg: C.mist });
  await button(gc, 'Salin Koordinat', { variant: 'light', icon: 'copy', h: 50 });

  /* Kontak SAR */
  const sar = await row(b, { gap: 10, align: 'MIN' });
  for (const sc of [['phone', 'POSKO SAR KLEDUNG', '0812-2790-XXXX'], ['radio', 'FREKUENSI HT', '142.500 MHz']]) {
    const cell = await F(sar, { name: 'SAR / ' + sc[1], dir: 'V', gap: 6, pad: 14, fill: C.voidCard, stroke: C.voidLine, radius: 16 });
    sizeH(cell, 'FILL');
    icon(cell, sc[0], 18, C.orange);
    await T(cell, sc[1], 'Mono/Tag', C.dimText, { size: 9.5, lh: 12, ls: 4, fill: true });
    await T(cell, sc[2], 'Mono/Stat', '#FFFFFF', { size: 15, lh: 19 });
  }

  /* Triase */
  const tt = await F(b, { name: 'Judul Triase', dir: 'V', w: 'fill', gap: 2, pad: [8, 0, 0, 0] });
  await T(tt, 'TRIASE CEPAT', 'Mono/Tag', C.crimson, { font: 'mBold', ls: 8 });
  await T(tt, '4 Protokol Pertolongan Pertama', 'Heading/H1', '#FFFFFF', { fill: true });
  const triage = [
    ['01', '🥶 Hipotermia Berat', 'Lepas pakaian basah, keringkan tubuh, masukkan ke sleeping bag kering bersama botol air hangat. Beri minuman manis hangat jika sadar.', C.amber],
    ['02', '🦶 Cedera Engkel (Metode RICE)', 'Rest (hentikan pendakian), Ice (kompres air dingin), Compression (bebat elastis tidak terlalu ketat), Elevation (tinggikan kaki).', C.orange],
    ['03', '🧭 Tersesat / Kabut Tebal (STOP)', 'Stop (berhenti), Think (tenang), Observe (amati tanda jalur), Plan. JANGAN turun mengikuti aliran sungai/lembah. Tiup peluit 3x berkala.', C.lime],
    ['04', '⚡ Badai Petir di Punggungan', 'Segera turun dari area terbuka/puncak. Jauhi pohon tunggal & tiang tenda logam. Jongkok merapat di atas matras karet.', C.crimson],
  ];
  for (const tr of triage) {
    const tc = await F(b, { name: 'Triase / ' + tr[1], dir: 'H', w: 'fill', gap: 0, fill: C.voidCard, stroke: C.voidLine, radius: 18, clip: true });
    const acc = await R(tc, { name: 'Aksen', w: 6, h: 20, fill: tr[3] });
    sizeV(acc, 'FILL');
    const tb = await F(tc, { name: 'Isi', dir: 'V', gap: 8, pad: [16, 16, 18, 14], w: 'fill' });
    const th = await row(tb, { gap: 10, align: 'MIN' });
    await T(th, tr[0], 'Mono/Stat', tr[3], { size: 15, lh: 22 });
    await T(th, tr[1], 'Body/Strong', '#FFFFFF', { size: 17, lh: 22, fill: true, grow: true });
    await T(tb, tr[2], 'Body/Default', '#D8DDD9', { size: 15, lh: 22, fill: true });
  }
  await T(b, 'Panduan ini adalah pertolongan pertama, bukan pengganti tenaga medis. Hubungi SAR / 112 / Basarnas 115 secepatnya bila kondisi memburuk.', 'Mono/Tag', C.dimText, { size: 10, lh: 15, fill: true });

  finalizeScreen(s, 1080);
  return s;
}

// Peta rute topografi gelap untuk layar telemetri
const MAP_CP = [[44, 292], [112, 236], [186, 170], [246, 110], [306, 48]];
function createRouteMapSvg(w, h) {
  const id = 'r' + (++SVG_UID);
  const route = [MAP_CP[0], [66, 282], [90, 262], MAP_CP[1], [136, 224], [160, 194], MAP_CP[2], [206, 150], [226, 128], MAP_CP[3], [266, 88], [292, 70], MAP_CP[4]];
  const done = route.slice(0, 7), rest = route.slice(6);
  let s = createTopographicPatternSvg(w, h, C.contourDark, 1, { seed: 77, sw: 1.1, centers: [{ x: 300, y: 50, rings: 12, step: 15 }, { x: 60, y: 300, rings: 8, step: 22 }, { x: 200, y: 200, rings: 6, step: 26, r0: 30 }] }).replace('</svg>', '');
  s += '<defs>' + radGrad(id + 'g', [[0, C.glow, 0.35], [1, C.glow, 0]]) + '</defs>';
  // grid koordinat
  for (let x = 0; x < w; x += 59) s += '<path d="M' + x + ' 0 V' + h + '" stroke="#1F2A27" stroke-width="0.6"/>';
  for (let y = 0; y < h; y += 55) s += '<path d="M0 ' + y + ' H' + w + '" stroke="#1F2A27" stroke-width="0.6"/>';
  // sungai kecil (dekorasi kartografi)
  s += '<path d="M0 150 C60 160 90 120 140 130 S220 210 260 250 S330 300 353 310" stroke="#1E3A36" stroke-width="2" stroke-dasharray="1 0"/>';
  // jalur rencana (proyeksi)
  s += '<path d="' + smoothOpen(rest) + '" stroke="#5C6662" stroke-width="2" stroke-dasharray="4 6" stroke-linecap="round"/>';
  // jalur selesai + glow
  const dd = smoothOpen(done);
  s += '<path d="' + dd + '" stroke="' + C.glow + '" stroke-opacity="0.14" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>';
  s += '<path d="' + dd + '" stroke="' + C.glow + '" stroke-opacity="0.32" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/>';
  s += '<path d="' + dd + '" stroke="' + C.glow + '" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>';
  // breadcrumb
  for (let i = 0; i < done.length - 1; i++) {
    const a = done[i], b = done[i + 1];
    s += '<circle cx="' + n1((a[0] + b[0]) / 2) + '" cy="' + n1((a[1] + b[1]) / 2) + '" r="1.6" fill="#FFD2BF"/>';
  }
  s += '<circle cx="' + MAP_CP[2][0] + '" cy="' + MAP_CP[2][1] + '" r="60" fill="url(#' + id + 'g)"/>';
  // kompas utara
  s += '<g><circle cx="' + (w - 26) + '" cy="' + (h - 30) + '" r="15" fill="#0B0E0D" stroke="#26302C"/><path d="M' + (w - 26) + ' ' + (h - 42) + ' L' + (w - 21) + ' ' + (h - 28) + ' L' + (w - 26) + ' ' + (h - 31) + ' L' + (w - 31) + ' ' + (h - 28) + ' Z" fill="' + C.glow + '"/></g>';
  // skala
  s += '<path d="M16 ' + (h - 16) + ' H76 M16 ' + (h - 20) + ' V' + (h - 12) + ' M46 ' + (h - 18) + ' V' + (h - 14) + ' M76 ' + (h - 20) + ' V' + (h - 12) + '" stroke="#8A9590" stroke-width="1.2"/>';
  return s + '</svg>';
}

async function buildS07() {
  const s = await makeScreen('07_Active_Hike_GPS_Telemetry_OLED', C.void, { padBottom: 120 });
  await statusBar(s, true);
  const b = await body(s, { pad: [6, PAD, 0, PAD], gap: 14, name: 'Konten Telemetri' });

  const hr = await row(b, { justify: 'SPACE_BETWEEN', align: 'MIN' });
  const hc = await F(hr, { name: 'Judul', dir: 'V', gap: 2 });
  await T(hc, 'PENDAKIAN AKTIF • SINDORO VIA KLEDUNG', 'Mono/Tag', C.lime, { size: 9.5, lh: 12, ls: 4 });
  await T(hc, 'Menuju Pos 3 Watu Tatah', 'Heading/H1', '#FFFFFF');
  await pill(hr, 'REC', { dot: C.crimson, bg: '#2A1414', fg: '#FF8A80', t: { font: 'mBold' } });

  const pills = await F(b, { name: 'Telemetry Pills', dir: 'H', w: 'fill', gap: 8, wrap: true, wrapGap: 8 });
  await pill(pills, 'GPS OFFLINE AKTIF • AKURASI 4M', { dot: C.lime, bg: C.voidCard, stroke: C.lime, strokeOpacity: 0.35, fg: C.lime, t: { font: 'mBold' }, pad: [7, 11, 7, 10] });
  await pill(pills, '🔋 Hemat Daya (Interval 5d)', { bg: C.voidCard, stroke: C.voidLine, fg: C.mist, pad: [7, 11, 7, 10] });

  /* Kanvas peta topografi */
  const MW = INNER, MH = 330;
  const map = await F(b, { name: 'Topographic Route Map', w: 'fill', h: MH, radius: 20, clip: true, fill: '#0E1311', stroke: C.contourDark });
  svgNode(map, createRouteMapSvg(MW, MH), 'Kontur & Breadcrumb', 0, 0);
  await T(map, '7°18\'14"S  109°55\'22"E', 'Mono/Tag', C.dimText, { size: 9, lh: 11, x: 14, y: 12 });
  await T(map, '250 m', 'Mono/Tag', C.dimText, { size: 9, lh: 11, x: 84, y: MH - 22 });
  // geofence radius 25 m di Pos 2
  await E(map, { name: 'Geofence 25m', size: 78, fill: C.glow, fillOpacity: 0.06, stroke: C.glow, strokeW: 1.2, strokeOpacity: 0.7, dash: [4, 4], x: MAP_CP[2][0] - 39, y: MAP_CP[2][1] - 39 });
  const labels = [
    ['done', '✓ Basecamp', '1.420m', 'R'],
    ['done', '✓ Pos 1', '1.910m', 'R'],
    ['active', '◉ Pos 2 (2.480m)', 'DALAM RADIUS 25M', 'R'],
    ['locked', '🔒 Pos 3 Watu Tatah', '2.820m', 'L'],
    ['locked', '🚩 Puncak Sindoro', '3.153m', 'L'],
  ];
  for (let i = 0; i < MAP_CP.length; i++) {
    const p = MAP_CP[i], lb = labels[i];
    const size = lb[0] === 'active' ? 40 : 22;
    const nd = await checkpointNode(map, lb[0], size, true);
    nd.x = p[0] - size / 2; nd.y = p[1] - size / 2;
    const col = lb[0] === 'done' ? C.lime : lb[0] === 'active' ? C.glow : C.dimText;
    const lblW = 132;
    const t1 = await T(map, lb[1], 'Mono/Tag', col, { font: 'mBold', size: 10, lh: 13, width: lblW, align: lb[3] === 'R' ? 'LEFT' : 'RIGHT' });
    const t2 = await T(map, lb[2], 'Mono/Tag', lb[0] === 'active' ? '#FFFFFF' : C.dimText, { size: 9, lh: 11, width: lblW, align: lb[3] === 'R' ? 'LEFT' : 'RIGHT' });
    const lx = lb[3] === 'R' ? p[0] + size / 2 + 8 : p[0] - size / 2 - 8 - lblW;
    t1.x = lx; t1.y = p[1] - 13;
    t2.x = lx; t2.y = p[1] + 1;
  }

  /* Profil elevasi live */
  const ec = await F(b, { name: 'Live Elevation Profile', dir: 'V', w: 'fill', pad: [14, 16, 10, 16], gap: 6, fill: C.voidCard, stroke: C.voidLine, radius: 18 });
  const eh = await row(ec, { justify: 'SPACE_BETWEEN' });
  await T(eh, 'PROFIL ELEVASI', 'Mono/Tag', C.dimText, { ls: 6 });
  await T(eh, '1.420 → 2.480 m  ⋯  3.153 m', 'Mono/Tag', '#FFFFFF', { size: 10, lh: 12 });
  await buildElevationChart(ec, INNER - 32, 110, { dark: true, progress: 2, byDistance: true, padT: 22, padL: 12, padR: 12 });

  /* Grid 4 metrik */
  const mg = await F(b, { name: 'Telemetry Metrics 2x2', dir: 'V', w: 'fill', gap: 8 });
  const metrics = [[['ELEVASI', '2.480', 'mdpl'], ['JARAK', '4,62', 'km']], [['DURASI', '03:24:18', ''], ['PACE', '44\'12"', '/km']]];
  for (const mr of metrics) {
    const r = await F(mg, { name: 'Baris Metrik', dir: 'H', w: 'fill', gap: 8 });
    for (const m of mr) {
      const cell = await F(r, { name: 'Metrik / ' + m[0], dir: 'V', gap: 6, pad: 14, fill: C.voidCard, stroke: C.voidLine, radius: 16 });
      sizeH(cell, 'FILL');
      await T(cell, m[0], 'Mono/Tag', C.dimText, { size: 9.5, lh: 12, ls: 6 });
      const vr = await F(cell, { name: 'Nilai', dir: 'H', gap: 4, align: 'BASELINE' });
      await T(vr, m[1], 'Mono/Altitude-Hero', m[0] === 'ELEVASI' ? C.lime : '#FFFFFF');
      if (m[2]) await T(vr, m[2], 'Mono/Stat', C.dimText, { size: 12, lh: 14 });
    }
  }

  /* Dock check-in */
  await T(b, 'Kamu berada dalam radius 25 m dari Pos 2 — validasi check-in untuk membuka segmen berikutnya.', 'Body/Default', C.mist, { size: 13, lh: 18, fill: true });
  const dock = await row(b, { gap: 10 });
  const pz = await F(dock, { name: 'Tombol Jeda', dir: 'H', w: 56, h: 56, justify: 'CENTER', align: 'CENTER', radius: 16, fill: C.voidCard, stroke: '#3A4541' });
  icon(pz, 'pause', 22, '#FFFFFF', 2.6);
  const ci = await button(dock, 'Validasi Check-in Pos 2', { icon: 'check', h: 56, size: 15 });
  wire(ci, '08', 'SMART_ANIMATE');

  const h = finalizeScreen(s, 1000);
  await bottomNav(s, h, 'Lacak', true);
  return s;
}

async function buildS11() {
  const s = await makeScreen('11_Offline_Maps_&_Sync_Queue', C.alabaster, { padBottom: 36 });
  await statusBar(s, false);
  await appBar(s, 'Peta Offline & Sinkronisasi Data', null, { titleSize: 20 });
  const b = await body(s, { pad: [12, PAD, 0, PAD], gap: 16, name: 'Konten' });

  /* Status sinkron otomatis */
  const sc = await F(b, { name: 'Auto-Sync Status Card', dir: 'V', w: 'fill', pad: 18, gap: 12, fill: C.pine, radius: 20, clip: true });
  const scBg = svgNode(null, createTopographicPatternSvg(INNER, 280, '#FFFFFF', 0.06, { seed: 91, centers: [{ x: 320, y: 30, rings: 9, step: 15 }] }), 'Topo');
  sc.insertChild(0, scBg); abs(scBg, 0, 0); scBg.locked = true;
  const sh = await row(sc, { gap: 12, align: 'MIN' });
  const si = await F(sh, { name: 'Ikon', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 20, fill: C.lime });
  icon(si, 'cloudSync', 20, C.void);
  const st = await F(sh, { name: 'Teks', dir: 'V', gap: 3, w: 'fill' });
  await T(st, '📶 Sinyal Terdeteksi', 'Body/Strong', '#FFFFFF', { size: 15 });
  await T(st, '1 Rekaman Pendakian Siap Disinkronkan ke Server', 'Body/Default', C.mist, { fill: true });
  const rec = await F(sc, { name: 'Rekaman', dir: 'H', w: 'fill', pad: 12, gap: 8, align: 'CENTER', radius: 12, fill: '#FFFFFF', fillOpacity: 0.08 });
  await T(rec, 'Gunung Sindoro • 14,8 km • 5/5 Pos', 'Mono/Stat', '#FFFFFF', { size: 12.5, lh: 16, grow: true, fill: true });
  await pill(rec, '06j 42m', { bg: C.lime, fg: C.void, t: { font: 'mBold' }, pad: [4, 8, 4, 8] });
  await button(sc, 'Sinkronkan Sekarang', { icon: 'cloudSync', h: 48 });
  await T(sc, 'ANTREAN 1 • 2,3 MB • TERENKRIPSI END-TO-END', 'Mono/Tag', C.dimText, { size: 9.5, lh: 12, ls: 4 });

  /* Penyimpanan */
  const stc = await card(b, { name: 'Penyimpanan Offline', gap: 10 });
  const sth = await row(stc, { justify: 'SPACE_BETWEEN' });
  await T(sth, 'Penyimpanan Offline', 'Body/Strong', C.ink);
  await T(sth, '42,5 MB / 256 MB', 'Mono/Stat', C.ink, { size: 13, lh: 16 });
  const tw = INNER - 32;
  const tr = await F(stc, { name: 'Bar Kapasitas', w: 'fill', h: 10, radius: 5, fill: C.sand, clip: true });
  let x = 0;
  for (const seg of [[14.2, C.pine], [9.8, C.orange], [18.5, C.amber]]) {
    const wSeg = Math.round(tw * seg[0] / 256 * 10) / 10;
    await R(tr, { name: 'Segmen ' + seg[0] + ' MB', w: wSeg, h: 10, fill: seg[1], x: x, y: 0 });
    x += wSeg;
  }
  const lg = await row(stc, { gap: 12 });
  for (const l of [['Sindoro', C.pine], ['Prau', C.orange], ['Slamet', C.amber]]) {
    const li = await row(lg, { gap: 5, w: undefined });
    sizeH(li, 'HUG');
    await E(li, { size: 8, fill: l[1] });
    await T(li, l[0], 'Mono/Tag', C.slate, { size: 10, lh: 12 });
  }

  /* Paket gunung */
  await sectionLabel(b, 'Paket Gunung Tersimpan', '3 PAKET');
  const packs = [['thumb-sindoro', 'Gunung Sindoro', '14,2 MB • Tersimpan'], ['thumb-prau', 'Gunung Prau', '9,8 MB • Tersimpan'], ['thumb-slamet', 'Gunung Slamet', '18,5 MB • Tersimpan']];
  for (const pk of packs) {
    const pc = await card(b, { name: 'Paket / ' + pk[1], dir: 'H', pad: 12, gap: 12, align: 'CENTER' });
    const th = await F(pc, { name: 'Thumbnail', w: 56, h: 56, radius: 12, clip: true });
    svgNode(th, createMountainHeroSvg(pk[0], 56, 56), 'Thumb', 0, 0);
    const pcol = await F(pc, { name: 'Info', dir: 'V', gap: 3, w: 'fill' });
    await T(pcol, pk[1], 'Body/Strong', C.ink, { fill: true });
    await T(pcol, 'Peta Topografi + Jalur GPX + P3K', 'Body/Default', C.slate, { size: 12, lh: 16, fill: true });
    await pill(pcol, pk[2], { icon: 'check', bg: C.mossTint, fg: C.moss, t: { size: 10, lh: 12 }, pad: [3, 8, 3, 6] });
    icon(pc, 'more', 20, C.slate);
  }
  await button(b, 'Unduh Paket Gunung Baru', { variant: 'outline', icon: 'download', h: 48 });

  finalizeScreen(s, 852);
  return s;
}

/* ---------------------------------------------------------------------------
 * 14. SECTION 04 — GAMIFICATION, ANTI-CHEAT & HIKER PASSPORT
 * ------------------------------------------------------------------------- */

function sparklesSvg(w, h) {
  const R = rng(5);
  let s = svgOpen(w, h);
  for (let i = 0; i < 14; i++) {
    const x = R() * w, y = R() * h, r = 2 + R() * 4;
    const col = i % 3 === 0 ? C.lime : i % 3 === 1 ? C.orange : '#FFFFFF';
    s += '<path d="M' + n1(x) + ' ' + n1(y - r) + ' Q' + n1(x) + ' ' + n1(y) + ' ' + n1(x + r) + ' ' + n1(y) + ' Q' + n1(x) + ' ' + n1(y) + ' ' + n1(x) + ' ' + n1(y + r) + ' Q' + n1(x) + ' ' + n1(y) + ' ' + n1(x - r) + ' ' + n1(y) + ' Q' + n1(x) + ' ' + n1(y) + ' ' + n1(x) + ' ' + n1(y - r) + ' Z" fill="' + col + '" fill-opacity="' + n1(0.5 + R() * 0.5) + '"/>';
  }
  return s + '</svg>';
}

async function buildS08() {
  const s = await makeScreen('08_Anti_Cheat_Summit_Verification', C.pine, { padBottom: 36 });
  await statusBar(s, true);
  const hd = await F(s, { name: 'Judul Perayaan', dir: 'V', w: 'fill', pad: [8, PAD, 0, PAD], gap: 8, align: 'CENTER' });
  await pill(hd, 'PUNCAK SINDORO • 3.153 MDPL • 04.51 WIB', { bg: C.lime, fg: C.void, t: { font: 'mBold', size: 10, lh: 12, ls: 4 } });
  await T(hd, 'Ekspedisi Tervalidasi!', 'Display/Hero', '#FFFFFF', { size: 30, lh: 36, align: 'CENTER' });
  await T(hd, 'Selamat, Rafly — jejak GPS-mu lolos audit anti-curang.', 'Body/Default', C.mist, { align: 'CENTER', fill: true });

  /* Panggung stiker */
  const stage = await F(s, { name: 'Centerpiece Sticker Stage', w: 'fill', h: 262 });
  const glow = svgNode(stage, svgOpen(300, 300) + '<defs>' + radGrad('glow08', [[0, '#E85D2A', 0.45], [0.45, '#E85D2A', 0.14], [1, '#E85D2A', 0]]) + '</defs><circle cx="150" cy="150" r="150" fill="url(#glow08)"/></svg>', 'Glow');
  abs(glow, (W - 300) / 2, -20);
  svgNode(stage, sparklesSvg(W - 40, 240), 'Sparkles', 20, 10);
  const stk = await buildSticker(stage, STICKERS[1], 188);
  placeRotated(stk, W / 2, 140, -6);
  const np = await pill(stage, 'STIKER BARU TERBUKA!', { bg: C.orange, fg: '#FFFFFF', t: { font: 'mBold', ls: 6 }, pad: [7, 14, 7, 14], effects: [shadow(4, 12, 0.35)] });
  placeRotated(np, W / 2, 36, 3);

  const b = await body(s, { pad: [8, PAD, 0, PAD], gap: 14, name: 'Konten' });
  const rw = await row(b, { justify: 'CENTER', gap: 8 });
  await pill(rw, '+450 Poin Pendaki', { bg: C.orange, fg: '#FFFFFF', style: 'Mono/Stat', t: { size: 13, lh: 16 }, pad: [8, 14, 8, 14] });
  await pill(rw, 'Rekor Pribadi Baru', { icon: 'flag', iconColor: C.void, bg: C.lime, fg: C.void, style: 'Mono/Stat', t: { size: 13, lh: 16 }, pad: [8, 14, 8, 12] });

  /* Audit telemetri */
  const au = await F(b, { name: 'Anti-Cheat Telemetry Audit', dir: 'V', w: 'fill', pad: 16, gap: 12, fill: '#FFFFFF', fillOpacity: 0.06, stroke: '#FFFFFF', strokeOpacity: 0.14, radius: 18, effects: [bgBlur(14)] });
  const ah = await row(au, { gap: 8 });
  icon(ah, 'shield', 18, C.lime);
  await T(ah, '🛡️ VALIDASI SISTEM STRAVA-TELEMETRY LULUS', 'Mono/Tag', C.lime, { font: 'mBold', size: 10.5, lh: 14, fill: true, grow: true });
  await divider(au, '#FFFFFF', 0.1);
  const audits = [
    'Urutan Geofence Pos: Basecamp → Pos 1 → Pos 2 → Pos 3 → Puncak (Valid)',
    'Profil Perubahan Elevasi: +1.733 mdpl konsisten dengan kontur barometer',
    'Analisis Kecepatan: Rata-rata 2,1 km/jam (Bebas anomali Fake GPS)',
  ];
  for (const a of audits) {
    const ar = await row(au, { gap: 10, align: 'MIN' });
    const ck = await F(ar, { name: 'Check', dir: 'H', w: 20, h: 20, justify: 'CENTER', align: 'CENTER', radius: 10, fill: C.lime });
    icon(ck, 'check', 13, C.void, 3);
    await T(ar, '✓ ' + a, 'Body/Default', '#FFFFFF', { size: 13, lh: 19, fill: true, grow: true, opacity: 0.92 });
  }

  const c1 = await button(b, 'Tempel Stiker ke Paspor Profil', { iconRight: 'arrowRight' });
  wire(c1, '09', 'SMART_ANIMATE');
  const c2 = await button(b, 'Buat Kartu Bagikan Rute', { variant: 'outlineLight', icon: 'share' });
  wire(c2, '10', 'SMART_ANIMATE');

  const h = finalizeScreen(s, 880);
  screenBackdrop(s, h, '#FFFFFF', 0.07, 13, [{ x: W / 2, y: 330, rings: 16, step: 22, r0: 40, sx: 1.05 }]);
  return s;
}

// Kanvas paspor: aluminium anodized + kontur emboss + paku keling metalik
function passportCanvasSvg(w, h) {
  const id = 'pc' + (++SVG_UID);
  let s = svgOpen(w, h) + '<defs>' + linGrad(id + 'an', [[0, '#1E3F38'], [0.5, '#16302B'], [1, '#0F231F']]) +
    radGrad(id + 'rv', [[0, '#F4F1EA'], [0.45, '#B9B5AC'], [1, '#5C6662']]) + '</defs>';
  s += '<rect width="' + w + '" height="' + h + '" fill="url(#' + id + 'an)"/>';
  for (let y = 2; y < h; y += 4) s += '<path d="M0 ' + y + ' H' + w + '" stroke="#FFFFFF" stroke-opacity="0.018" stroke-width="1"/>';
  const topo = createTopographicPatternSvg(w, h, '#0A1A17', 0.55, { seed: 123, sw: 1.4, spot: false, centers: [{ x: w * 0.75, y: h * 0.3, rings: 10, step: 17 }, { x: w * 0.2, y: h * 0.78, rings: 8, step: 19 }] });
  const topoHi = createTopographicPatternSvg(w, h, '#3B6359', 0.35, { seed: 123, sw: 0.8, spot: false, centers: [{ x: w * 0.75, y: h * 0.3, rings: 10, step: 17 }, { x: w * 0.2, y: h * 0.78, rings: 8, step: 19 }] });
  const strip = str => str.replace(/^<svg[^>]*>/, '').replace('</svg>', '');
  s += '<g transform="translate(0 1)">' + strip(topo) + '</g>' + '<g transform="translate(0 -0.6)">' + strip(topoHi) + '</g>';
  s += '<rect x="10" y="10" width="' + (w - 20) + '" height="' + (h - 20) + '" rx="16" stroke="#FFFFFF" stroke-opacity="0.14" stroke-dasharray="4 4"/>';
  for (const p of [[22, 22], [w - 22, 22], [22, h - 22], [w - 22, h - 22]]) {
    s += '<circle cx="' + p[0] + '" cy="' + p[1] + '" r="6.5" fill="#0A1A17" fill-opacity="0.6"/>';
    s += '<circle cx="' + p[0] + '" cy="' + (p[1] - 0.6) + '" r="5.5" fill="url(#' + id + 'rv)"/>';
    s += '<circle cx="' + (p[0] - 1.6) + '" cy="' + (p[1] - 2.2) + '" r="1.4" fill="#FFFFFF" fill-opacity="0.8"/>';
  }
  return s + '</svg>';
}

async function buildS09() {
  const s = await makeScreen('09_Hiker_Passport_&_Sticker_Canvas', C.alabaster, { padBottom: 120 });
  await statusBar(s, false);
  const b = await body(s, { pad: [8, PAD, 0, PAD], gap: 16, name: 'Konten' });

  /* Profil */
  const pr = await row(b, { gap: 14 });
  await avatar(pr, 76, 'R');
  const pc = await F(pr, { name: 'Identitas', dir: 'V', gap: 2, w: 'fill' });
  await T(pc, 'Raflyanno', 'Heading/H1', C.ink);
  await T(pc, '@rafly.mdpl', 'Mono/Tag', C.slate, { size: 12, lh: 15 });
  const setb = await F(pr, { name: 'Pengaturan', dir: 'H', w: 40, h: 40, justify: 'CENTER', align: 'CENTER', radius: 12, fill: C.paper, stroke: C.hairline });
  icon(setb, 'settings', 19, C.ink);
  await pill(b, '🏔️ Penjelajah Atap Jawa • Level 14', { bg: C.pine, fg: '#FFFFFF', style: 'Body/Strong', t: { size: 12, lh: 16 }, pad: [7, 12, 7, 12] });
  await statGrid(b, [['GUNUNG', '12'], ['TOTAL ELEVASI', '32.450', 'mdpl'], ['POIN', '2.850']], { fill: C.paper, stroke: C.hairline, center: true, dividers: true, valueStyle: 'Mono/Altitude-Hero', valueOpts: { size: 22, lh: 26 }, pad: [14, 4, 14, 4] });

  /* Kanvas paspor */
  const sl = await F(b, { name: 'Judul Kanvas', dir: 'V', w: 'fill', gap: 2 });
  const slr = await row(sl, { justify: 'SPACE_BETWEEN' });
  await T(slr, 'Paspor & Kanvas Stiker Gunung', 'Heading/H2', C.ink);
  await T(slr, '6 / 12', 'Mono/Tag', C.slate);
  await T(sl, 'Seret, putar, dan susun stiker koleksimu bebas di sampul paspor.', 'Body/Default', C.slate, { size: 13, lh: 18, fill: true });

  const CW = INNER, CH = 370;
  const cv = await F(b, { name: 'Paspor & Kanvas Stiker (Tumbler Anodized)', w: 'fill', h: CH, radius: 24, clip: true, fill: C.pine, effects: [shadow(12, 28, 0.22)] });
  svgNode(cv, passportCanvasSvg(CW, CH), 'Anodized • Emboss • Rivets', 0, 0);
  await T(cv, 'PASPOR PENDAKI • NO. KMD-0014', 'Mono/Tag', '#FFFFFF', { size: 9, lh: 11, ls: 8, opacity: 0.4, x: 36, y: 18 });
  const layout = [
    ['prau', 74, 96, -14, 100], ['slamet', 178, 86, 8, 100], ['merbabu', 280, 100, -6, 100],
    ['sumbing', 80, 216, 12, 100], ['lawu', 284, 222, 5, 100], ['sindoro', 182, 208, -9, 112],
  ];
  let sindoroNode = null;
  for (const L of layout) {
    const data = STICKERS.find(x => x.key === L[0]);
    const node = await buildSticker(cv, data, L[4]);
    placeRotated(node, L[1], L[2], L[3]);
    if (L[0] === 'sindoro') sindoroNode = node;
  }
  // kotak seleksi aktif (4 handle sudut + handle rotasi)
  const SB = 112 + 14;
  const sel = await F(cv, { name: 'Selection Box • Gunung Sindoro (aktif)', w: SB, h: SB });
  sel.clipsContent = false;
  await R(sel, { name: 'Bounding', w: SB, h: SB, stroke: '#FFFFFF', strokeW: 1.5, strokeAlign: 'CENTER', x: 0, y: 0 });
  for (const c of [[0, 0], [SB, 0], [0, SB], [SB, SB]]) {
    await R(sel, { name: 'Handle Resize', w: 10, h: 10, radius: 2, fill: '#FFFFFF', stroke: C.orange, strokeW: 1.5, x: c[0] - 5, y: c[1] - 5 });
  }
  await R(sel, { name: 'Tangkai Rotasi', w: 1.5, h: 22, fill: '#FFFFFF', x: SB / 2 - 0.75, y: -22 });
  const rh = await F(sel, { name: 'Handle Rotasi', dir: 'H', w: 22, h: 22, justify: 'CENTER', align: 'CENTER', radius: 11, fill: C.orange, stroke: '#FFFFFF', strokeW: 1.5 });
  abs(rh, SB / 2 - 11, -42);
  icon(rh, 'rotate', 12, '#FFFFFF', 2.6);
  const nb = await pill(sel, 'BARU', { bg: C.lime, fg: C.void, t: { font: 'mBold', size: 9, lh: 11, ls: 6 }, pad: [3, 7, 3, 7] });
  abs(nb, SB - 18, -14);
  placeRotated(sel, 182, 208, -9);
  if (sindoroNode) sindoroNode.name = 'Sticker / Sindoro 3.153 (baru dibuka • terseleksi)';

  // toolbar kanvas mengambang
  const tb = await F(cv, { name: 'Floating Canvas Toolbar', dir: 'H', w: CW - 16, h: 42, pad: [4, 4, 4, 4], gap: 2, justify: 'SPACE_BETWEEN', align: 'CENTER', fill: C.void, fillOpacity: 0.72, stroke: '#FFFFFF', strokeOpacity: 0.12, radius: 14, effects: [bgBlur(14)] });
  abs(tb, 8, CH - 8 - 42);
  const tools = [['plus', 'Koleksi (12)'], ['rotate', 'Putar'], ['palette', 'Warna Kanvas'], [null, 'Simpan']];
  for (const tl of tools) {
    const it = await F(tb, { name: 'Tool / ' + tl[1], dir: 'H', gap: 4, pad: [0, 8, 0, 8], h: 34, align: 'CENTER', justify: 'CENTER', radius: 10, fill: tl[0] ? null : C.orange });
    if (tl[0]) icon(it, tl[0], 13, '#FFFFFF', 2.2);
    await T(it, tl[1], 'Caption/Micro', '#FFFFFF', { font: 'dSemi', size: 10.5, lh: 13, ls: 0 });
  }

  /* Lencana wilayah */
  await sectionLabel(b, 'Lencana Ekspedisi Wilayah', '2 AKTIF');
  const badges = [
    [C.orange, false, 'Penakluk Atap Jawa Tengah', '5/6 Gunung — 83%', 0.83, C.orange, 'Tersisa: Gunung Merapi (menunggu status aman)'],
    [C.moss, true, 'Kolektor Sunrise Dataran Tinggi Dieng', '100% Selesai', 1, C.lime, '3/3 titik sunrise • Prau, Sikunir, Bismo'],
  ];
  for (const bd of badges) {
    const bc = await card(b, { name: 'Lencana / ' + bd[2], dir: 'H', pad: 14, gap: 14, align: 'CENTER' });
    svgNode(bc, badgeSvg(52, bd[0], bd[1]), 'Lencana Hex');
    const col = await F(bc, { name: 'Info', dir: 'V', gap: 6, w: 'fill' });
    await T(col, bd[2], 'Body/Strong', C.ink, { fill: true });
    await T(col, bd[3], 'Mono/Stat', bd[1] ? C.moss : C.orange, { size: 12, lh: 15 });
    const colW = INNER - 28 - 52 - 14;
    const trk = await F(col, { name: 'Progress', w: 'fill', h: 8, radius: 4, fill: C.sand, clip: true });
    await R(trk, { name: 'Isi', w: Math.round(colW * bd[4]), h: 8, radius: 4, fill: bd[5], x: 0, y: 0 });
    await T(col, bd[6], 'Body/Default', C.slate, { size: 12, lh: 16, fill: true });
  }

  const h = finalizeScreen(s, 1220);
  await bottomNav(s, h, 'Profil', false);
  return s;
}

// Polyline rute "3D": pita ekstrusi + garis bercahaya
function route3dSvg(w, h) {
  const id = 'q' + (++SVG_UID);
  const M = elevationModel(w, h - 26, { byDistance: true, padL: 10, padR: 10, padT: 10, padB: 6 });
  const pts = [M.first].concat(M.pts).concat([M.last]);
  const top = smoothOpen(pts);
  const depth = 18;
  const back = pts.slice().reverse().map(p => [p[0] + 8, p[1] + depth]);
  let s = svgOpen(w, h) + '<defs>' + linGrad(id + 'side', [[0, '#E85D2A', 0.55], [1, '#7A2E14', 0.15]]) + linGrad(id + 'fl', [[0, '#FF6B35', 0.25], [1, '#FF6B35', 0]]) + '</defs>';
  s += '<path d="' + top + smoothOpen(back, false) + ' Z" fill="url(#' + id + 'side)"/>';
  for (let i = 0; i < pts.length; i += 1) {
    const p = pts[i];
    s += '<path d="M' + n1(p[0]) + ' ' + n1(p[1]) + ' L' + n1(p[0] + 8) + ' ' + n1(p[1] + depth) + '" stroke="#FFB08F" stroke-opacity="0.35" stroke-width="0.8"/>';
  }
  s += '<path d="' + top + ' L' + n1(pts[pts.length - 1][0]) + ' ' + n1(h) + ' L' + n1(pts[0][0]) + ' ' + n1(h) + ' Z" fill="url(#' + id + 'fl)"/>';
  s += '<path d="' + top + '" stroke="#FF6B35" stroke-opacity="0.3" stroke-width="9" stroke-linecap="round" stroke-linejoin="round"/>';
  s += '<path d="' + top + '" stroke="#FFD2BF" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>';
  M.marks.forEach((m, i) => {
    s += '<circle cx="' + n1(m.x) + '" cy="' + n1(m.y) + '" r="' + (i === 4 ? 5 : 3.2) + '" fill="' + (i === 4 ? '#A3E635' : '#FFFFFF') + '" stroke="#16302B" stroke-width="1.4"/>';
  });
  return s + '</svg>';
}

async function buildS10() {
  const s = await makeScreen('10_Expedition_Share_Card_Strava_Style', C.alabaster, { padBottom: 32 });
  await statusBar(s, false);
  await appBar(s, 'Kartu Ekspedisi Siap Bagikan', 'Format Story 9:16 • 1080 × 1920 px', { titleSize: 20 });

  const stage = await F(s, { name: 'Preview Stage', dir: 'V', w: 'fill', pad: [10, 0, 0, 0], align: 'CENTER' });
  const CWd = 270, CHt = 480;
  const pc = await F(stage, { name: 'Preview Story 9:16', w: CWd, h: CHt, radius: 22, clip: true, fill: C.pine, effects: [shadow(16, 34, 0.3)] });
  svgNode(pc, createMountainHeroSvg('sunset', CWd, CHt), 'Backdrop Sunset & Pinus', 0, 0);
  svgNode(pc, createTopographicPatternSvg(CWd, CHt, '#FFFFFF', 0.05, { seed: 66 }), 'Topo Overlay', 0, 0);
  svgNode(pc, route3dSvg(CWd - 36, 150), 'Rute Elevasi 3D Bercahaya', 18, 214);
  await T(pc, 'KUMENDAKI', 'Display/Hero', '#FFFFFF', { font: 'dXBold', size: 14, lh: 17, ls: 20, x: 18, y: 22 });
  await T(pc, 'SAB, 21 NOV 2026 • VIA KLEDUNG', 'Mono/Tag', '#FFFFFF', { size: 8.5, lh: 11, ls: 4, opacity: 0.7, x: 18, y: 42 });
  const stk = await buildSticker(pc, STICKERS[1], 86);
  placeRotated(stk, CWd - 56, 66, -8);
  await T(pc, 'GUNUNG SINDORO • 3.153 MDPL', 'Mono/Stat', '#FFFFFF', { size: 12.5, lh: 16, x: 18, y: 380 });
  const sr = await F(pc, { name: 'Statistik', dir: 'H', w: CWd - 36, gap: 8, x: 18, y: 404 });
  for (const st of [['JARAK', '14,8 km'], ['ELEVASI', '+1.733 m'], ['WAKTU', '06j 42m']]) {
    const c = await F(sr, { name: st[0], dir: 'V', gap: 2, w: 'fill' });
    await T(c, st[0], 'Mono/Tag', '#FFFFFF', { size: 8, lh: 10, ls: 6, opacity: 0.6 });
    await T(c, st[1], 'Mono/Stat', '#FFFFFF', { size: 14, lh: 17 });
  }
  const stamp = await F(pc, { name: 'Stamp Terverifikasi', dir: 'H', gap: 6, pad: [6, 10, 6, 8], align: 'CENTER', radius: 6, stroke: C.lime, strokeW: 1.5, fill: C.void, fillOpacity: 0.35 });
  icon(stamp, 'shield', 14, C.lime, 2.2);
  await T(stamp, 'TERVERIFIKASI KUMENDAKI', 'Mono/Tag', C.lime, { font: 'mBold', size: 9, lh: 11, ls: 6 });
  placeRotated(stamp, CWd - 98, 458, 4);

  const b = await body(s, { pad: [22, PAD, 0, PAD], gap: 12, name: 'Aksi Bagikan' });
  const fm = await row(b, { gap: 8, justify: 'CENTER' });
  await pill(fm, 'Story 9:16', { bg: C.pine, fg: '#FFFFFF', style: 'Body/Strong', t: { size: 12, lh: 16 } });
  await pill(fm, 'Feed 4:5', { bg: C.paper, stroke: C.hairline, fg: C.ink, style: 'Body/Strong', t: { size: 12, lh: 16 } });
  await pill(fm, 'PNG Transparan', { bg: C.paper, stroke: C.hairline, fg: C.ink, style: 'Body/Strong', t: { size: 12, lh: 16 } });
  await button(b, 'Simpan Gambar HD', { variant: 'outline', icon: 'download' });
  await button(b, 'Bagikan ke Instagram Story / WhatsApp', { icon: 'share', size: 14 });

  finalizeScreen(s, 852);
  return s;
}

/* ---------------------------------------------------------------------------
 * 15. PROTOTYPE WIRING
 * ------------------------------------------------------------------------- */

function transition(kind) {
  return {
    type: kind === 'DISSOLVE' ? 'DISSOLVE' : 'SMART_ANIMATE',
    easing: { type: 'EASE_OUT' },
    duration: kind === 'DISSOLVE' ? 0.2 : 0.35,
  };
}

// setReactionsAsync (API baru) → reactions setter → format lama `action`
async function setReactionsSafe(node, reactions) {
  try {
    if (typeof node.setReactionsAsync === 'function') { await node.setReactionsAsync(reactions); return true; }
  } catch (e) { /* coba fallback */ }
  try { node.reactions = reactions; return true; } catch (e) { /* coba format lama */ }
  try {
    node.reactions = reactions.map(r => ({ trigger: r.trigger, action: r.actions[0] }));
    return true;
  } catch (e) {
    warn('Wiring gagal di "' + node.name + '"', e);
    return false;
  }
}

async function applyWires(screens) {
  let ok = 0;
  for (const w of WIRES) {
    let action;
    if (w.dest === 'BACK') {
      action = { type: 'BACK' };
    } else {
      const d = screens[w.dest];
      if (!d) { warn('Tujuan prototype tidak ditemukan: ' + w.dest); continue; }
      action = { type: 'NODE', destinationId: d.id, navigation: 'NAVIGATE', transition: transition(w.transition), preserveScrollPosition: false };
    }
    if (await setReactionsSafe(w.node, [{ trigger: { type: 'ON_CLICK' }, actions: [action] }])) ok++;
  }
  return ok;
}

/* ---------------------------------------------------------------------------
 * 16. SECTION & TATA LETAK KANVAS
 * ------------------------------------------------------------------------- */

async function makeSection(num, title, desc, frames, x, y) {
  const GAP = 96, PADX = 96, PADT = 200, PADB = 96;
  let sec = null;
  try { sec = figma.createSection(); } catch (e) { warn('createSection tidak tersedia — frame tetap ditata tanpa Section', e); }
  const host = sec || figma.currentPage;
  const ox = sec ? 0 : x, oy = sec ? 0 : y;
  if (sec) {
    sec.name = num + ' — ' + title;
    sec.x = x; sec.y = y;
    try { sec.fills = [solid('#E7E2D6')]; } catch (e) { /* fill default */ }
  }
  // label besar di dalam section
  const lbl = await T(null, 'SECTION ' + num, 'Mono/Tag', C.orange, { font: 'mBold', size: 18, lh: 22, ls: 10 });
  host.appendChild(lbl); lbl.x = ox + PADX; lbl.y = oy + 56;
  const ttl = await T(null, title, 'Display/Hero', C.pine, { font: 'dXBold', size: 48, lh: 56, ls: -2 });
  host.appendChild(ttl); ttl.x = ox + PADX; ttl.y = oy + 82;
  const ds = await T(null, desc, 'Body/Default', C.slate, { size: 18, lh: 26 });
  host.appendChild(ds); ds.x = ox + PADX; ds.y = oy + 146;

  let cx = PADX, maxH = 0;
  for (const f of frames) {
    host.appendChild(f);
    f.x = ox + cx; f.y = oy + PADT;
    cx += f.width + GAP;
    maxH = Math.max(maxH, f.height);
  }
  const w = Math.max(cx - GAP + PADX, ttl.width + PADX * 2, ds.width + PADX * 2);
  const h = PADT + maxH + PADB;
  if (sec) sec.resizeWithoutConstraints(w, h);
  return { w: w, h: h, node: sec };
}

/* ---------------------------------------------------------------------------
 * 17. RUN
 * ------------------------------------------------------------------------- */

async function run() {
  figma.notify('KUMENDAKI • memuat font & mendaftarkan style…', { timeout: 2500 });
  await initFonts();
  await registerStyles();

  figma.notify('KUMENDAKI • membangun design system & 11 layar…', { timeout: 4000 });
  const ds = await buildDesignSystem();
  const S = {};
  S['01'] = await buildS01();
  S['02'] = await buildS02();
  S['03'] = await buildS03();
  S['04'] = await buildS04();
  S['05'] = await buildS05();
  S['06'] = await buildS06();
  S['07'] = await buildS07();
  S['11'] = await buildS11();
  S['08'] = await buildS08();
  S['09'] = await buildS09();
  S['10'] = await buildS10();

  /* Section di kanvas (kiri → kanan) */
  const groups = [
    ['00', 'DESIGN SYSTEM & STICKER VAULT', 'Token warna & teks (Local Styles), komponen status vulkanik, telemetri, dan 6 stiker vinyl die-cut.', [ds]],
    ['01', 'DISCOVERY & VOLCANIC SAFETY', 'Onboarding → eksplorasi dengan gerbang blacklist vulkanik otomatis → detail gunung & fakta unik.', [S['01'], S['02'], S['03']]],
    ['02', 'TRANSIT & EXPEDITION PREPARATION', 'Rute multimoda ke basecamp & smart checklist yang menyesuaikan cuaca.', [S['04'], S['05']]],
    ['03', 'OFFLINE TELEMETRY & EMERGENCY SAR', 'Panduan darurat 100% offline, pelacakan GPS mode OLED, peta offline & antrean sinkronisasi.', [S['06'], S['07'], S['11']]],
    ['04', 'GAMIFICATION, ANTI-CHEAT & HIKER PASSPORT', 'Validasi puncak anti-fake GPS, paspor kanvas stiker, dan kartu share gaya story.', [S['08'], S['09'], S['10']]],
  ];
  let x = 0;
  for (const g of groups) {
    const r = await makeSection(g[0], g[1], g[2], g[3], x, 0);
    x += r.w + 240;
  }

  /* Prototype */
  const wired = await applyWires(S);
  try {
    figma.currentPage.flowStartingPoints = [{ nodeId: S['01'].id, name: 'KUMENDAKI — Alur Ekspedisi' }];
  } catch (e) { warn('Flow starting point', e); }

  figma.viewport.scrollAndZoomIntoView(figma.currentPage.children);

  const extra = LOG.length ? ' (' + LOG.length + ' catatan non-fatal di console)' : '';
  console.log('[KUMENDAKI] ' + wired + ' interaksi prototype terpasang. Font: ' + FONT.dBold.family + ' / ' + FONT.mBold.family);
  figma.closePlugin('Berhasil! Desain lengkap KUMENDAKI (Design System + 11 Layar + Prototype) telah dibuat.' + extra);
}

run().catch(err => {
  try { console.error(err); } catch (e) { /* abaikan */ }
  figma.closePlugin('KUMENDAKI gagal: ' + (err && err.message ? err.message : String(err)));
});
