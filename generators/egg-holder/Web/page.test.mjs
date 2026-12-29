// Tests of the page in a simulated browser (jsdom) wired to the real WebAssembly model.
// They need the built site: run scripts/build.sh egg-holder first, then `npm test`. Without it they are skipped.
import test from 'node:test';
import assert from 'node:assert/strict';
import { JSDOM } from 'jsdom';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

// The generator's built site, _site/<id>, where <id> is its folder in generators/
const here = path.dirname(fileURLToPath(import.meta.url));
const site = path.resolve(here, '..', '..', '..', '_site', path.basename(path.resolve(here, '..')));
const built = fs.existsSync(path.join(site, 'model.wasm'));

test('the page, in a simulated browser', { skip: built ? false : 'build the site first: scripts/build.sh egg-holder' }, async () => {
  const load = file => import(pathToFileURL(path.join(site, file)).href);
  const THREE = await load('vendor/three-0.170.0/build/three.module.min.js');
  const { fetchModel, fetchResources, ModelSession } = await load('runner.js');
  const sleep = ms => new Promise(r => setTimeout(r, ms));
  const until = async (condition, ms = 5000) => { const end = Date.now() + ms; while (!condition() && Date.now() < end) await sleep(20); };

  const server = http.createServer((req, res) => {
    const file = path.join(site, decodeURIComponent(new URL(req.url, 'http://x').pathname));
    if (!file.startsWith(site) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) { res.writeHead(404); res.end(); return; }
    res.writeHead(200, { 'Content-Type': file.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream' });
    fs.createReadStream(file).pipe(res);
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const base = `http://127.0.0.1:${server.address().port}/`;

  try {
    const html = fs.readFileSync(path.join(site, 'index.html'), 'utf8');
    const pageScript = html.match(/<script type="module">([\s\S]*?)<\/script>/)[1];
    const markup = html.replace(/<script[\s\S]*?<\/script>/g, '');

    // The model builder is replaced by one that runs the real WebAssembly model in this process
    const url = base + 'model.wasm';
    const [bytes, res] = await Promise.all([fetchModel(url), fetchResources(url)]);
    const session = new ModelSession(await WebAssembly.compile(bytes), res);
    const { catalog } = await session.listParameters();
    const model = catalog.models.find(m => m.name === 'holder');
    const requested = [];
    class ModelBuilder {
      async load() { return { catalog }; }
      async export(name, values) { requested.push([name, values]); return session.export(name, values); }
    }
    const modules = { three: THREE, 'builder.js': { ModelBuilder }, 'apps.js': await load('apps.js') };
    const script = pageScript.replace(/^import\s+([\s\S]*?)\s+from\s+"([^"]+)";?[ \t]*$/gm, (all, what, from) => {
      const name = from === 'three' ? 'three' : from.replace(/^.*\//, '').replace(/\?.*$/, '');
      const star = what.match(/^\*\s+as\s+(\w+)$/);
      return star ? `const ${star[1]} = __m[${JSON.stringify(name)}];` : `const ${what} = __m[${JSON.stringify(name)}];`;
    }) + '\nreturn { parseStl, values: () => values };';

    const open = async (storage, hash = '') => {
      const w = new JSDOM(markup, { pretendToBeVisual: true, url: base + hash }).window;
      w.ResizeObserver = class { observe() {} };
      w.HTMLCanvasElement.prototype.getContext = () => null;
      if (storage !== undefined) w.localStorage.setItem('egg-holder-settings', storage);
      const errors = [];
      w.addEventListener('error', e => errors.push(e.message));
      const api = await new Function('__m', 'window', 'document', 'location', 'URL', 'Blob', 'ResizeObserver', 'localStorage',
        'return (async () => {' + script + '})();')(modules, w, w.document, w.location, URL, w.Blob, w.ResizeObserver, w.localStorage);
      const d = w.document;
      await until(() => !d.getElementById('download').disabled);
      return { w, d, api, errors };
    };
    const sizeOf = data => {
      const g = new THREE.BufferGeometry();
      const view = new DataView(data.buffer, data.byteOffset, data.byteLength), n = view.getUint32(80, true);
      const lo = [Infinity, Infinity, Infinity], hi = [-Infinity, -Infinity, -Infinity];
      for (let i = 0; i < n; i++) for (let v = 0; v < 3; v++) for (let a = 0; a < 3; a++) {
        const x = view.getFloat32(84 + i * 50 + 12 + v * 12 + a * 4, true);
        lo[a] = Math.min(lo[a], x); hi[a] = Math.max(hi[a], x);
      }
      g.dispose();
      return hi.map((x, a) => +(x - lo[a]).toFixed(2));
    };

    const { w, d, api, errors } = await open();
    const at = label => model.parameters.findIndex(q => q.label === label);
    const keyOf = label => model.parameters[at(label)].key;

    // --- a slider for each setting, with the model's own ranges and defaults: the standard 15-egg tray ---
    assert.deepEqual(model.parameters.map(q => q.label), ['Width', 'Length', 'Height']);
    assert.deepEqual(model.parameters.map(q => q.default), [138, 248, 26]);
    assert.deepEqual(model.parameters.map(q => [q.minimum, q.maximum]), [[50, 250], [50, 300], [26, 60]]);
    assert.equal(d.querySelectorAll('#params input[type=range]').length, 3);
    assert.ok(d.getElementById('loading').classList.contains('done'), 'the loading screen goes away');

    // --- the header reads Printerators / Egg Holder, whose menu links the other generators ---
    assert.equal(d.querySelector('#apps a.home')?.href, 'https://printerators.github.io/');
    assert.equal(d.querySelector('#apps summary')?.textContent, 'Egg Holder');
    assert.equal(d.querySelector('#apps a[aria-current="page"]')?.href, 'https://printerators.github.io/egg-holder/');

    // --- the default tray is built for the preview: 138 x 248 x 26 (EggPlateTests.swift) ---
    await until(() => requested.length > 0);
    assert.deepEqual(requested[0][1], Object.fromEntries(model.parameters.map(q => [q.key, q.default])), 'built with the defaults');
    assert.deepEqual(sizeOf((await session.export('holder', requested[0][1])).data), [138, 248, 26]);

    // --- moving a slider rebuilds with that value, by the model's key ---
    requested.length = 0;
    const width = d.getElementById('p' + at('Width'));
    width.value = '92'; width.dispatchEvent(new w.Event('input', { bubbles: true }));
    assert.equal(d.getElementById('n' + at('Width')).value, '92', 'the number box follows the slider');
    await until(() => requested.length > 0);
    assert.equal(requested.at(-1)[1][keyOf('Width')], 92);
    assert.deepEqual(sizeOf((await session.export('holder', requested.at(-1)[1])).data), [92, 248, 26]);

    // --- typing a value out of range is held to the range and to the step ---
    const height = d.getElementById('n' + at('Height'));
    height.value = '10'; height.dispatchEvent(new w.Event('change', { bubbles: true }));
    assert.equal(api.values().Height, 26, 'held to the minimum, which leaves the eggs room');
    height.value = '30.4'; height.dispatchEvent(new w.Event('change', { bubbles: true }));
    assert.equal(api.values().Height, 30, 'and to whole millimetres');

    // --- the download is the STL of what the sliders say, upside down as it prints ---
    let saved = null, name = '';
    const createObjectURL = URL.createObjectURL;
    URL.createObjectURL = blob => { saved = blob; return 'blob:test'; };
    w.HTMLAnchorElement.prototype.click = function () { name = this.download; };
    await d.getElementById('download').onclick();
    URL.createObjectURL = createObjectURL;
    assert.equal(name, 'egg-holder.stl');
    assert.deepEqual(sizeOf(new Uint8Array(await saved.arrayBuffer())), [92, 248, 30]);

    // --- the settings are kept, and bad saved values are not trusted ---
    await sleep(400);
    const kept = JSON.parse(w.localStorage.getItem('egg-holder-settings'));
    assert.deepEqual([kept.Width, kept.Height], [92, 30], 'saved by label');
    const again = await open(JSON.stringify(kept));
    assert.equal(again.d.getElementById('n' + at('Width')).value, '92', 'a reloaded page shows them');
    const hostile = await open(JSON.stringify({ Width: 'wide', Length: 1e6 }));
    assert.equal(hostile.api.values().Width, 138, 'a saved value that is not a number falls back to the default');
    assert.equal(hostile.api.values().Length, 300, 'one out of range is held to the range');
    const broken = await open('{not json');
    assert.equal(broken.api.values().Width, 138, 'unreadable storage is ignored');

    // --- Share copies a link with the settings; the link opens them, and saves nothing until something changes ---
    let copied = '';
    w.prompt = (message, text) => { copied = text; };
    await d.getElementById('share').onclick();
    const shared = new URL(copied);
    assert.equal(shared.origin + shared.pathname, base, 'a link to this page');
    assert.equal(new URLSearchParams(shared.hash.slice(1)).get(keyOf('Width')), '92', 'with each setting by the model\'s key');
    const linked = await open(JSON.stringify({ Width: 200 }), `#${keyOf('Width')}=180`);
    assert.equal(linked.api.values().Width, 180, 'the link wins over the saved settings');
    assert.equal(linked.api.values().Length, 248, 'and what it leaves out is the default');
    await sleep(400);
    assert.equal(JSON.parse(linked.w.localStorage.getItem('egg-holder-settings')).Width, 200, 'the visitor\'s own settings are kept');
    const linkedBox = linked.d.getElementById('n' + at('Width'));
    linkedBox.value = '150'; linkedBox.dispatchEvent(new linked.w.Event('change', { bubbles: true }));
    assert.equal(linked.w.location.hash, '', 'a change takes the link out of the address bar');

    // --- reset ---
    d.getElementById('reset').dispatchEvent(new w.MouseEvent('click', { bubbles: true }));
    assert.deepEqual(api.values(), { Width: 138, Length: 248, Height: 26 }, 'reset puts every setting back');

    // --- no WebGL here, so the preview says so, and the page threw nothing ---
    await sleep(300);
    assert.match(d.getElementById('pvMsg').textContent, /WebGL/);
    assert.deepEqual([...errors, ...again.errors, ...hostile.errors, ...broken.errors, ...linked.errors], []);
  } finally {
    server.close();
  }
});
