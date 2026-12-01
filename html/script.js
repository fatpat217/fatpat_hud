const R = 27, C = 2 * Math.PI * R;
const ICONS = {
  health: '<path d="M12 21s-7.5-4.9-9.5-9.6C1 8.2 3 4.8 6.5 4.8c2 0 3.5 1.1 5.5 3 2-1.9 3.5-3 5.5-3 3.5 0 5.5 3.4 4 6.6C19.5 16.1 12 21 12 21z"/>',
  armour: '<path d="M12 2l8 3v6c0 5.2-3.5 9.2-8 11-4.5-1.8-8-5.8-8-11V5z"/>',
  food:   '<path d="M4 10c0-3.5 3.6-6 8-6s8 2.5 8 6z"/><rect x="3" y="11.5" width="18" height="3" rx="1.5"/><path d="M4 16h16c0 2.2-1.8 4-4 4H8c-2.200 0-4-1.800-4-4z"/>',
  water:  '<path d="M12 2.5c3.5 4.5 6 7.6 6 11a6 6 0 0 1-12 0c0-3.4 2.5-6.5 6-11z"/>'
};

for (const k in ICONS) {
  document.getElementById(k).innerHTML =
    `<svg class="gauge" viewBox="0 0 62 62"><circle class="bg" cx="31" cy="31" r="${R}"/>` +
    `<circle class="fg" cx="31" cy="31" r="${R}" stroke-dasharray="${C}" stroke-dashoffset="0"/></svg>` +
    `<div class="ic"><svg viewBox="0 0 24 24">${ICONS[k]}</svg></div>`;
}

function setValue(k, v) {
  v = Math.max(0, Math.min(100, v));
  const el = document.getElementById(k);
  el.querySelector('.fg').style.strokeDashoffset = C * (1 - v / 100);
  el.classList.toggle('low', v > 0 && v < 25);
  el.classList.toggle('off', k === 'armour' && v <= 0);
}

window.addEventListener('message', (e) => {
  const d = e.data;
  if (!d) return;
  if (d.type === 'hud') for (const k in d.values) setValue(k, d.values[k]);
  else if (d.type === 'visible') document.getElementById('hud').classList.toggle('hidden', !d.value);
  else if (d.type === 'config') document.getElementById('mask').classList.toggle('on', !!d.cornerMask);
  else if (d.type === 'layout') {
    const r = document.documentElement.style;
    r.setProperty('--map-left', d.left + 'vw');
    r.setProperty('--map-bottom', d.bottom + 'vh');
    r.setProperty('--map-size', d.size + 'vh');
  }
  else if (d.type === 'align') document.getElementById('hud').classList.toggle('align', !!d.value);
});
['health','armour','food','water'].forEach(k => setValue(k, 100));
setValue('armour', 0);

// Tell the game script the UI has loaded so it can send its setup
fetch(`https://${GetParentResourceName()}/ready`, { method: 'POST', body: '{}' }).catch(() => {});
