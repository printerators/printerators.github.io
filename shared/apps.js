// The generators on printerators.github.io: the one list of them. Every generator's header menu is built from it
// (mountAppMenu, below), and so are the landing page's cards (scripts/build-landing.mjs). A generator's id is its folder
// in generators/ and its address. Its description is one line for the menu; its summary, a sentence or two, and its
// logo, the inside of a 30 × 30 SVG, are for its card on the landing page.

export const HOME = 'https://printerators.github.io/';

// The Printerators logo with its name, kept on the home page so every generator shows the same one
export const WORDMARK = HOME + 'wordmark.png';

export const APPS = [
  {
    id: 'drawer-organizer',
    name: 'Drawer Organizer',
    description: 'Dividers from wooden planks and 3D-printed connectors',
    url: 'https://printerators.github.io/drawer-organizer/',
    summary: 'Plan dividers for any drawer. You cut the wooden planks and print the connectors that join them. You get a cut list and the STL files.',
    logo: '<rect x="1.5" y="4" width="27" height="22" rx="5" fill="#c9965b"/><rect x="4" y="6.5" width="22" height="17" rx="2.5" fill="#efe5d2"/><path d="M12.5 6.5v17M12.5 15h13.5" stroke="#b98242" stroke-width="2.4"/>',
  },
  {
    id: 'desk-hooks',
    name: 'Desk Hooks',
    description: 'Hooks that clamp over a desk edge, for bags and backpacks',
    url: 'https://printerators.github.io/desk-hooks/',
    summary: 'Hooks that clamp over the edge of your desk or table, for bags and backpacks, sized to its thickness. No screws or glue needed.',
    logo: '<rect x="2" y="5" width="16" height="4" rx="1.5" fill="#c9965b"/><path d="M18 3.5v19.5a4.5 4.5 0 009 0v-4" fill="none" stroke="#2f6f5e" stroke-width="3" stroke-linecap="round"/><path d="M2 3.5h16M2 10.5h16" stroke="#2f6f5e" stroke-width="3" stroke-linecap="round"/>',
  },
  {
    id: 'pegboard-hooks',
    name: 'Pegboard Hooks',
    description: 'Hooks, tool holders and shelves for Skådis and pegboard',
    url: 'https://printerators.github.io/pegboard-hooks/',
    summary: 'Hooks, tool holders and shelves for IKEA Skådis and standard 1/4" or 1/8" pegboard.',
    logo: '<rect x="2" y="2" width="26" height="26" rx="4" fill="#e3cfa9"/><g fill="#b98242"><circle cx="8" cy="8" r="1.6"/><circle cx="15" cy="8" r="1.6"/><circle cx="22" cy="8" r="1.6"/><circle cx="8" cy="15" r="1.6"/><circle cx="22" cy="15" r="1.6"/><circle cx="8" cy="22" r="1.6"/><circle cx="15" cy="22" r="1.6"/><circle cx="22" cy="22" r="1.6"/></g><path d="M15 13v6a3.5 3.5 0 007 0v-2" fill="none" stroke="#2f6f5e" stroke-width="2.6" stroke-linecap="round"/>',
  },
  {
    id: 'tiny-hooks',
    name: 'Tiny Hooks',
    description: 'Small stick-on hooks for keys, cables and tools',
    url: 'https://printerators.github.io/tiny-hooks/',
    summary: 'Small hooks to stick on a wall or a cabinet door with tape or glue, for keys, cables and small tools. Set the peg and the plate, and print.',
    logo: '<rect x="3" y="21" width="24" height="5" rx="1.5" fill="#c9965b"/><path d="M19.5 22L16 6.5" fill="none" stroke="#2f6f5e" stroke-width="5" stroke-linecap="round"/>',
  },
  {
    id: 'egg-holder',
    name: 'Egg Holder',
    description: 'A tray that holds eggs upright, sized to fit',
    url: 'https://printerators.github.io/egg-holder/',
    summary: 'A tray that holds eggs upright, for the fridge or the counter. Set its size and it gets as many holes as fit.',
    logo: '<rect x="2" y="11" width="26" height="5" rx="2" fill="#2f6f5e"/><path d="M5 16v8M25 16v8" stroke="#2f6f5e" stroke-width="2.6" stroke-linecap="round"/><ellipse cx="9.5" cy="9" rx="3.6" ry="4.6" fill="#f3e6cf" stroke="#c9965b" stroke-width="1.2"/><ellipse cx="20.5" cy="9" rx="3.6" ry="4.6" fill="#f3e6cf" stroke="#c9965b" stroke-width="1.2"/>',
  },
];

// Puts the page's title into `root` as a breadcrumb: "Printerators / Current app", where the Printerators logo links
// to the home page and the app's name, the page's h1, opens a dropdown listing every generator, with `current`
// marked as the one you're in. With no known `current`, the dropdown is called "Generators". Names are text nodes, so
// they can't inject markup. The dropdown closes on a click elsewhere and on Escape.
export function mountAppMenu(root, current, apps = APPS) {
  const doc = root.ownerDocument;
  const el = (tag, props = {}) => Object.assign(doc.createElement(tag), props);
  const here = apps.find(app => app.id === current);
  const menu = el('details', { className: 'apps' });
  const summary = el('summary', { title: 'Other generators' });
  summary.append(el('h1', { textContent: here ? here.name : 'Generators' }));
  const list = el('ul');
  for (const app of apps) {
    const link = el('a', { href: app.url });
    link.append(el('b', { textContent: app.name }), el('small', { textContent: app.description }));
    if (app.id === current) {
      link.setAttribute('aria-current', 'page');
      link.append(el('em', { textContent: 'You are here' }));
    }
    const item = el('li');
    item.append(link);
    list.append(item);
  }
  menu.append(summary, list);
  const home = el('a', { href: HOME, className: 'home', title: 'All generators' });
  home.append(el('img', { src: WORDMARK, alt: 'Printerators', width: 123, height: 24 }));
  root.append(home, el('span', { className: 'sep', textContent: '/', ariaHidden: 'true' }), menu);
  doc.addEventListener('click', e => { if (menu.open && !menu.contains(e.target)) menu.open = false; });
  doc.addEventListener('keydown', e => {
    if (e.key === 'Escape' && menu.open) { menu.open = false; summary.focus(); }
  });
  return menu;
}
