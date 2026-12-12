// The site's icons: 24×24 line drawings in currentColor, so every theme colors them. Parts with a
// class move (see "Icons" in style.css): .d draws itself, the rest are named for what they do.

const d = (path: string, i = 0) => `<path class="d" pathLength="1"${i ? ` style="--i:${i}"` : ''} d="${path}"/>`;

const ICONS = {
  git: `<circle cx="6" cy="5" r="2"/><circle cx="6" cy="19" r="2"/><circle cx="18" cy="7" r="2"/>${d('M6 7v10')}${d('M18 9c0 5-12 3-12 8', 1)}`,
  sparkle: `<path class="tw" d="M11 3c.6 4.2 1.8 5.4 6 6-4.2.6-5.4 1.8-6 6-.6-4.2-1.8-5.4-6-6 4.2-.6 5.4-1.8 6-6z"/><path class="tw" style="--i:1" d="M18.5 14.5c.2 1.4.6 1.8 2 2-1.4.2-1.8.6-2 2-.2-1.4-.6-1.8-2-2 1.4-.2 1.8-.6 2-2z"/>`,
  check: d('M5 12.5l4.5 4.5L19 7'),
  commit: `<circle cx="12" cy="12" r="3.5"/>${d('M3 12h5.5')}${d('M15.5 12H21', 1)}`,
  eye: `<g class="lid"><path d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></g>`,
  shield: `<g class="pulse"><path d="M12 3l8 3v6c0 4.5-3.4 8-8 9-4.6-1-8-4.5-8-9V6z"/>${d('M8.5 12l2.5 2.5 4.5-5')}</g>`,
  refresh: `<g class="spin"><path d="M20 11a8 8 0 0 0-14.3-4.3L4 8.5"/><path d="M4 4v4.5h4.5"/><path d="M4 13a8 8 0 0 0 14.3 4.3l1.7-1.8"/><path d="M20 20v-4.5h-4.5"/></g>`,
  gauge: `<path d="M4 18a8 8 0 1 1 16 0"/><path d="M12 6v1.5M6.3 8.3l1 1M17.7 8.3l-1 1"/><path class="needle" d="M12 18l3.5-5"/>`,
  search: `<g class="sweep"><circle cx="11" cy="11" r="6"/><path d="M15.5 15.5L20 20"/></g>`,
  chat: `<path d="M4 5h16v11H9.5L5 20v-4H4z"/><circle class="dot" cx="8.5" cy="10.5" r=".8" fill="currentColor"/><circle class="dot" style="--i:1" cx="12" cy="10.5" r=".8" fill="currentColor"/><circle class="dot" style="--i:2" cx="15.5" cy="10.5" r=".8" fill="currentColor"/>`,
  folder: `<path d="M3 6.5A1.5 1.5 0 0 1 4.5 5H9l2 2h8.5A1.5 1.5 0 0 1 21 8.5v9a1.5 1.5 0 0 1-1.5 1.5h-15A1.5 1.5 0 0 1 3 17.5z"/>`,
  users: `<circle cx="9" cy="8" r="3"/><path d="M3.5 19c0-3 2.5-5 5.5-5s5.5 2 5.5 5"/><circle cx="17" cy="9" r="2.5"/><path d="M16 14.2c2.6-.3 4.5 1.6 4.5 4.3"/>`,
  book: `<path d="M12 6.5c-2-1.5-5-2-8-1.5v13c3-.5 6 0 8 1.5 2-1.5 5-2 8-1.5V5c-3-.5-6 0-8 1.5z"/><path d="M12 6.5V20"/>`,
  terminal: `<rect x="3" y="4" width="18" height="16" rx="1.5"/><path d="M7 9.5l3 2.5-3 2.5"/><path class="blink" d="M12.5 15H17"/>`,
  window: `<rect x="3" y="4" width="18" height="16" rx="1.5"/><path d="M3 8.5h18"/><circle cx="6" cy="6.25" r=".5" fill="currentColor"/><circle cx="8" cy="6.25" r=".5" fill="currentColor"/>`,
  layers: `<path d="M12 3l9 5-9 5-9-5z"/><path d="M3 12.5l9 5 9-5"/><path d="M3 16.5l9 5 9-5"/>`,
  cpu: `<rect x="7" y="7" width="10" height="10" rx="1"/><path d="M10 3v4M14 3v4M10 17v4M14 17v4M3 10h4M3 14h4M17 10h4M17 14h4"/>`,
  wand: `<path d="M4 20l11-11"/><path d="M13 7l2 2"/><path class="tw" d="M18 3v3M16.5 4.5h3"/><path class="tw" style="--i:1" d="M20 10v2M19 11h2M8 3v2M7 4h2"/>`,
  palette: `<path d="M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.8 1.8-1.7 0-1.5-1.3-1.8-1.3-3 0-1 .8-1.8 1.8-1.8H17a4 4 0 0 0 4-4C21 6.3 17 3 12 3z"/><circle cx="7.5" cy="11.5" r="1" fill="currentColor"/><circle cx="10" cy="7.5" r="1" fill="currentColor"/><circle cx="15" cy="7.5" r="1" fill="currentColor"/>`,
  braces: `<path d="M8 4c-2 0-2.5 1-2.5 3v2c0 1.5-.8 2.5-2 3 1.2.5 2 1.5 2 3v2c0 2 .5 3 2.5 3"/><path d="M16 4c2 0 2.5 1 2.5 3v2c0 1.5.8 2.5 2 3-1.2.5-2 1.5-2 3v2c0 2-.5 3-2.5 3"/>`,
  plug: `<path d="M9 3v5M15 3v5"/><path d="M6 8h12v3a6 6 0 0 1-12 0z"/><path d="M12 17v4"/>`,
  file: `<path d="M6 3h8l4 4v14H6z"/><path d="M14 3v4h4"/><path d="M9 12h6M9 16h6"/>`,
  image: `<rect x="3" y="4" width="18" height="16" rx="1.5"/><circle cx="9" cy="9.5" r="1.5"/><path d="M21 16l-5-5-9 9"/>`,
  github: `<path fill="currentColor" stroke="none" d="M12 2C6.48 2 2 6.58 2 12.25c0 4.53 2.87 8.37 6.84 9.73.5.09.68-.22.68-.49l-.01-1.73c-2.78.62-3.37-1.37-3.37-1.37-.45-1.18-1.11-1.5-1.11-1.5-.91-.64.07-.62.07-.62 1 .07 1.53 1.06 1.53 1.06.89 1.57 2.34 1.12 2.91.85.09-.66.35-1.12.63-1.38-2.22-.26-4.56-1.14-4.56-5.07 0-1.12.39-2.03 1.03-2.75-.1-.26-.45-1.3.1-2.71 0 0 .84-.28 2.75 1.05A9.3 9.3 0 0 1 12 6.84c.85 0 1.71.12 2.51.34 1.91-1.33 2.75-1.05 2.75-1.05.55 1.41.2 2.45.1 2.71.64.72 1.03 1.63 1.03 2.75 0 3.94-2.34 4.8-4.57 5.06.36.32.68.94.68 1.9l-.01 2.81c0 .27.18.59.69.49A10.1 10.1 0 0 0 22 12.25C22 6.58 17.52 2 12 2z"/>`,
  tag: `<path d="M3 12V4h8l10 10-8 8z"/><circle cx="7.5" cy="8.5" r="1.2"/>`,
  scale: `<path d="M12 3v18M8 21h8M5 7h14"/><path d="M6 7l-3 6.5a3 3 0 0 0 6 0zM18 7l-3 6.5a3 3 0 0 0 6 0z"/>`,
  lock: `<rect x="5" y="10" width="14" height="10" rx="1.5"/><path d="M8 10V7a4 4 0 0 1 8 0v3"/><path d="M12 14v2"/>`,
  eyeoff: `<path d="M3 3l18 18"/><path d="M10.6 6.1L12 6c6.4 0 10 6 10 6a17 17 0 0 1-3.1 3.6M6.6 6.6C3.7 8.3 2 12 2 12s3.6 6 10 6c1.8 0 3.3-.4 4.6-1.1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>`,
  cog: `<circle cx="12" cy="12" r="3"/><circle cx="12" cy="12" r="6.5"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>`,
  columns: `<rect x="3" y="4" width="7.5" height="16" rx="1"/><rect x="13.5" y="4" width="7.5" height="16" rx="1"/>`,
  question: `<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6v.6"/><path d="M12 17h.01"/>`,
  buoy: `<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4"/><path d="M5.6 5.6l3.6 3.6M14.8 14.8l3.6 3.6M18.4 5.6l-3.6 3.6M9.2 14.8l-3.6 3.6"/>`,
  home: `<path d="M3 11l9-7 9 7"/><path d="M5.5 9.5V20h13V9.5"/><path d="M10 20v-5h4v5"/>`,
  play: `<circle cx="12" cy="12" r="9"/><path d="M10 8.5v7l6-3.5z"/>`,
  download: `<path d="M12 4v11"/><path d="M7 10.5l5 5 5-5"/><path d="M5 20h14"/>`,
  arrow: `<path d="M5 12h14M13 6l6 6-6 6"/>`,
};
export type Icon = keyof typeof ICONS;

/** An icon, hidden from screen readers: the text next to it says what it means. */
export const icon = (name: Icon, cls = '') =>
  `<svg class="ic ic-${name}${cls ? ` ${cls}` : ''}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false">${ICONS[name]}</svg>`;

/** Two lines of sea, drifting: one wavelength of each is 120 wide, so a 120 shift loops. */
export function sea(cls = '') {
  const swell = (y: number, h: number) =>
    `M-120 ${y}` + Array.from({ length: 12 }, () => ` q30 ${-h} 60 0 t60 0`).join('');
  return `<svg class="sealine${cls ? ` ${cls}` : ''}" viewBox="0 0 1200 60" preserveAspectRatio="xMidYMid slice" aria-hidden="true" focusable="false">
<path class="drift" d="${swell(26, 12)}"/>
<path class="drift back" d="${swell(40, 8)}"/>
</svg>`;
}
