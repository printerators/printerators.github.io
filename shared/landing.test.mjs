// The landing page is built from the same list of generators as their menus (scripts/build-landing.mjs)
import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import { JSDOM } from 'jsdom';
import { APPS } from './apps.js';
import { MARKER, renderLanding } from '../scripts/build-landing.mjs';

const template = fs.readFileSync(new URL('../landing/index.html', import.meta.url), 'utf8');

test('the landing page has a card for every generator, in the list\'s order', () => {
  const d = new JSDOM(renderLanding(template)).window.document;
  const cards = [...d.querySelectorAll('.grid a.card')];
  assert.deepEqual(cards.map(a => a.href), APPS.map(a => a.url));
  assert.deepEqual(cards.map(a => a.querySelector('h2').textContent), APPS.map(a => a.name));
  assert.deepEqual(cards.map(a => a.querySelector('p').textContent), APPS.map(a => a.summary));
  assert.ok(cards.every(a => a.querySelector('svg.logo')?.children.length), 'each with its logo');
  assert.equal(d.body.innerHTML.includes(MARKER), false, 'and the marker is gone');
});

test('names and summaries are text, and the marker must be there exactly once', () => {
  const html = renderLanding(template, [{ id: 'x', name: '<b>x</b>', summary: 'a & b', url: 'https://printerators.github.io/x/', logo: '<rect/>' }]);
  const d = new JSDOM(html).window.document;
  assert.equal(d.querySelector('.card h2').textContent, '<b>x</b>');
  assert.equal(d.querySelector('.card p').textContent, 'a & b');
  assert.throws(() => renderLanding('<p>no marker</p>'));
  assert.throws(() => renderLanding(MARKER + MARKER));
});
