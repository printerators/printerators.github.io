// Builds the landing page into _site/: landing/index.html with a card for every generator in shared/apps.js, and the
// landing page's images. scripts/build.sh runs it; it needs no Swift, so it can run alone: node scripts/build-landing.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { APPS } from '../shared/apps.js';

export const MARKER = '<!-- generators: filled in from shared/apps.js by scripts/build-landing.mjs -->';

const escapeHtml = text => String(text).replace(/[&<>]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]));

export function card(app) {
  return `      <a class="card" href="${app.url}">
        <div class="body">
          <svg class="logo" viewBox="0 0 30 30" aria-hidden="true">${app.logo}</svg>
          <h2>${escapeHtml(app.name)}</h2>
          <p>${escapeHtml(app.summary)}</p>
          <span class="open">Open the generator →</span>
        </div>
      </a>`;
}

// The landing page with the marker replaced by the generators' cards
export function renderLanding(template, apps = APPS) {
  if (template.split(MARKER).length !== 2) throw new Error('landing/index.html needs the generators marker exactly once');
  return template.replace(MARKER, apps.map(card).join('\n\n'));
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
  const landing = path.join(root, 'landing'), out = path.join(root, '_site');
  fs.mkdirSync(out, { recursive: true });
  fs.writeFileSync(path.join(out, 'index.html'), renderLanding(fs.readFileSync(path.join(landing, 'index.html'), 'utf8')));
  for (const file of fs.readdirSync(landing)) {
    if (file !== 'index.html' && file !== 'README.md') fs.cpSync(path.join(landing, file), path.join(out, file), { recursive: true });
  }
  console.log(`Landing page with ${APPS.length} generators in _site/`);
}
