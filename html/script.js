const $ = (id) => document.getElementById(id);
const post = (name, data = {}) =>
  fetch(`https://${GetParentResourceName()}/${name}`, {
    method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify(data)
  }).catch(() => {});

const PRESETS = ['#38bdf8', '#0ea5e9', '#22d3ee', '#a78bfa', '#f472b6', '#f87171', '#fb923c', '#facc15', '#4ade80', '#e2e8f0'];
const POSITIONS = [
  ['top-left', 'Top Left'], ['top-center', 'Top'], ['top-right', 'Top Right'],
  ['center-left', 'Left'], ['center', 'Center'], ['center-right', 'Right'],
  ['bottom-left', 'Bottom Left'], ['bottom-center', 'Bottom'], ['bottom-right', 'Bottom Right'],
];

let S = { color: '#38bdf8', mode: 'toggle', scale: 100, opacity: 70, position: 'top-right', x: null, y: null };
let SAVED = { ...S };      // last saved settings (to revert unsaved changes)
let DEFAULTS = { ...S };
let settingsOpen = false;
let cursor = false;

const sb = $('sb');
const st = $('settings');

function hexToRgb(hex) {
  const h = hex.replace('#', '');
  const n = parseInt(h.length === 3 ? h.split('').map(c => c + c).join('') : h, 16);
  return `${(n >> 16) & 255},${(n >> 8) & 255},${n & 255}`;
}

function applyTheme() {
  const r = document.documentElement.style;
  r.setProperty('--accent', S.color);
  r.setProperty('--accent-rgb', hexToRgb(S.color));
  r.setProperty('--glass', (S.opacity / 100).toFixed(2));
}

function applyLayout() {
  const s = S.scale / 100;
  const m = '2vh', mx = '1.5vw';
  Object.assign(sb.style, { top: '', left: '', right: '', bottom: '', transform: '', transformOrigin: '' });
  const p = S.position;

  if (p === 'custom' && S.x != null && S.y != null) {
    Object.assign(sb.style, { left: S.x + '%', top: S.y + '%', transformOrigin: 'top left', transform: `scale(${s})` });
    return;
  }
  const [v, h] = p === 'center' ? ['center', 'center'] : p.split('-');
  let tx = '0', ty = '0', ox = 'left', oy = 'top';
  if (v === 'top') { sb.style.top = m; oy = 'top'; }
  if (v === 'bottom') { sb.style.bottom = m; oy = 'bottom'; }
  if (v === 'center') { sb.style.top = '50%'; ty = '-50%'; oy = 'center'; }
  if (h === 'left') { sb.style.left = mx; ox = 'left'; }
  if (h === 'right') { sb.style.right = mx; ox = 'right'; }
  if (h === 'center') { sb.style.left = '50%'; tx = '-50%'; ox = 'center'; }
  sb.style.transformOrigin = `${ox} ${oy}`;
  sb.style.transform = `translate(${tx},${ty}) scale(${s})`;
}

function applyAll() { applyTheme(); applyLayout(); syncSettingsUI(); }

/* ---------- Render ---------- */
function renderJobs(jobs) {
  $('jobs').innerHTML = jobs.map(j => `
    <div class="job" id="job-${j.id}">
      <div class="ic"><i class="${j.icon}"></i></div>
      <div class="nm">${j.label}</div>
      <div class="ct">0</div>
    </div>`).join('');
}
function renderRobs(robs) {
  $('robs').innerHTML = robs.map(r => `
    <div class="rob" id="rob-${r.id}">
      <div class="ic"><i class="${r.icon}"></i></div>
      <div class="nm">${r.label}</div>
      <span class="req"><i class="fa-solid fa-shield-halved"></i> ${r.minPolice}</span>
      <span class="badge off"><i class="fa-solid fa-lock"></i> Locked</span>
    </div>`).join('');
}
function update(d) {
  $('playerCount').textContent = d.players ?? 0;
  $('maxPlayers').textContent = d.maxPlayers ?? 0;
  for (const [id, count] of Object.entries(d.jobs || {})) {
    const el = $('job-' + id);
    if (!el) continue;
    el.querySelector('.ct').textContent = count;
    el.classList.toggle('active', count > 0);
  }
  (d.robberies || []).forEach(r => {
    const el = $('rob-' + r.id);
    if (!el) return;
    const b = el.querySelector('.badge');
    b.className = 'badge ' + (r.unlocked ? 'on' : 'off');
    b.innerHTML = r.unlocked ? '<i class="fa-solid fa-lock-open"></i> Unlocked' : '<i class="fa-solid fa-lock"></i> Locked';
  });
}

/* ---------- Settings UI ---------- */
$('swatches').innerHTML = PRESETS.map(c => `<div class="sw" data-c="${c}" style="background:${c}"></div>`).join('');
$('posGrid').innerHTML = POSITIONS.map(([k, l]) => `<button data-pos="${k}">${l}</button>`).join('');

function syncSettingsUI() {
  $('stColor').value = S.color;
  $('stScale').value = S.scale; $('scaleVal').textContent = S.scale + '%';
  $('stOpacity').value = S.opacity; $('opacityVal').textContent = S.opacity + '%';
  document.querySelectorAll('.sw').forEach(e => e.classList.toggle('sel', e.dataset.c.toLowerCase() === S.color.toLowerCase()));
  document.querySelectorAll('#posGrid button').forEach(e => e.classList.toggle('sel', e.dataset.pos === S.position));
  document.querySelectorAll('#modeSeg button').forEach(e => e.classList.toggle('sel', e.dataset.mode === S.mode));
}

function save() { SAVED = { ...S }; post('saveSettings', S); }

$('stColor').addEventListener('input', e => { S.color = e.target.value; applyAll(); });
$('swatches').addEventListener('click', e => { const c = e.target.dataset.c; if (c) { S.color = c; applyAll(); } });
$('stScale').addEventListener('input', e => { S.scale = +e.target.value; applyAll(); });
$('stOpacity').addEventListener('input', e => { S.opacity = +e.target.value; applyAll(); });
$('posGrid').addEventListener('click', e => { const p = e.target.dataset.pos; if (p) { S.position = p; S.x = S.y = null; applyAll(); } });
$('modeSeg').addEventListener('click', e => { const b = e.target.closest('button'); if (b) { S.mode = b.dataset.mode; applyAll(); } });
$('stReset').addEventListener('click', () => { S = { ...DEFAULTS, x: null, y: null }; applyAll(); });
$('stSave').addEventListener('click', () => { save(); closeSettings(false); });
$('stClose').addEventListener('click', () => closeSettings(true));

function openSettings() {
  settingsOpen = true;
  st.classList.remove('hidden');
  syncSettingsUI();
}
function closeSettings(revert) {
  if (revert) {
    // keep a dragged position, revert everything else that wasn't saved
    S = { ...SAVED };
    applyAll();
  }
  settingsOpen = false;
  st.classList.add('hidden');
}

/* ---------- Header buttons ---------- */
$('btnSettings').addEventListener('click', () => settingsOpen ? closeSettings(true) : openSettings());
$('btnClose').addEventListener('click', () => { if (settingsOpen) closeSettings(true); post('closeBoard'); });

function setCursor(state) {
  cursor = state;
  sb.classList.toggle('interactive', state);
  if (!state && settingsOpen) closeSettings(true);
}

/* ---------- Drag: scoreboard (saved automatically) ---------- */
let drag = null;
$('sbHeader').addEventListener('mousedown', e => {
  if (!cursor || e.target.closest('button')) return;
  const r = sb.getBoundingClientRect();
  drag = { el: 'sb', dx: e.clientX - r.left, dy: e.clientY - r.top, moved: false };
  sb.classList.add('dragging');
});

/* ---------- Drag: settings panel (just moves the window) ---------- */
$('stHeader').addEventListener('mousedown', e => {
  if (e.target.closest('button')) return;
  const r = st.getBoundingClientRect();
  drag = { el: 'st', dx: e.clientX - r.left, dy: e.clientY - r.top };
});

window.addEventListener('mousemove', e => {
  if (!drag) return;
  const target = drag.el === 'sb' ? sb : st;
  const r = target.getBoundingClientRect();
  const x = Math.min(Math.max(e.clientX - drag.dx, 0), window.innerWidth - r.width);
  const y = Math.min(Math.max(e.clientY - drag.dy, 0), window.innerHeight - r.height);

  if (drag.el === 'sb') {
    drag.moved = true;
    S.position = 'custom';
    S.x = +(x / window.innerWidth * 100).toFixed(2);
    S.y = +(y / window.innerHeight * 100).toFixed(2);
    applyLayout(); syncSettingsUI();
  } else {
    Object.assign(st.style, { left: x + 'px', top: y + 'px', transform: 'none' });
  }
});

window.addEventListener('mouseup', () => {
  if (drag && drag.el === 'sb' && drag.moved) {
    // save only the position, keep other unsaved preview changes separate
    SAVED = { ...SAVED, position: S.position, x: S.x, y: S.y };
    post('saveSettings', SAVED);
  }
  drag = null;
  sb.classList.remove('dragging');
});

/* ESC -> close settings first, then release mouse */
document.addEventListener('keydown', e => {
  if (e.key !== 'Escape' || !cursor) return;
  if (settingsOpen) closeSettings(true);
  else post('releaseCursor');
});

/* ---------- NUI messages ---------- */
const cleanKey = (k) => String(k || '').replace(/^[bt]_/, '').toUpperCase();

window.addEventListener('message', ({ data }) => {
  switch (data.action) {
    case 'init': {
      if (!drag && !settingsOpen) {
        S = { ...S, ...data.settings };
        SAVED = { ...S };
      }
      DEFAULTS = { ...data.defaults };
      $('serverName').textContent = data.serverName;
      $('subtitle').textContent = data.subtitle;
      $('myId').textContent = data.myId;
      const k = cleanKey(data.key), ck = cleanKey(data.cursorKey);
      $('curKey').textContent = k;
      $('curCursorKey').textContent = ck;
      $('tipKey').textContent = ck;
      $('keyHint').innerHTML = `<i class="fa-solid fa-keyboard"></i> ${k}`;
      $('cursorHint').innerHTML = `<i class="fa-solid fa-computer-mouse"></i> ${ck}`;
      if (!$('jobs').children.length) renderJobs(data.jobs);
      if (!$('robs').children.length) renderRobs(data.robberies);
      applyAll();
      break;
    }
    case 'update': update(data.data); break;
    case 'show': sb.classList.remove('hidden'); break;
    case 'hide': setCursor(false); sb.classList.add('hidden'); break;
    case 'cursor': setCursor(data.state); break;
  }
});

post('ready');
