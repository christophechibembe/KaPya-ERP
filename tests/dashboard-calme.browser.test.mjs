// Parcours navigateur : après une écriture, le tableau se rafraîchit tout seul
// sans afficher de squelette ni faire sauter la lecture.
import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { browserPath, openBrowser } from './browser-helper.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const mime = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.png': 'image/png', '.webmanifest': 'application/manifest+json' };

test('tableau de bord : rafraîchissement automatique sans écran de chargement ni saut', { skip: !browserPath, timeout: 120000 }, async t => {
  const server = http.createServer(async (req, res) => {
    try {
      let pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
      if (pathname.endsWith('/')) pathname += 'index.html';
      const file = path.resolve(root, '.' + pathname);
      if (!file.startsWith(root + path.sep)) throw new Error('Chemin interdit');
      res.setHeader('Content-Type', (mime[path.extname(file)] || 'text/plain') + '; charset=utf-8');
      res.end(await readFile(file));
    } catch { res.writeHead(404); res.end(); }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());
  const page = await openBrowser(t);
  await page.viewport(390, 844);
  await page.goto(`http://127.0.0.1:${server.address().port}/demo/`);
  const until = condition => page.evaluate(`new Promise((resolve, reject) => {
    const end = Date.now() + 30000;
    const check = () => { if (${condition}) resolve(true); else if (Date.now() > end) reject(new Error('Attente : ' + ${JSON.stringify(condition)})); else setTimeout(check, 30); }; check();
  })`);
  await until(`document.querySelector('#owner-content') && !document.querySelector('#owner-content').textContent.includes('Chargement')`);

  await page.evaluate(`window.scrollTo(0, 120)`);
  const avant = await page.evaluate(`({ html: document.querySelector('#owner-content').innerHTML, scroll: window.scrollY })`);

  // Une écriture émet kp:sync : le tableau se recharge tout seul après 500 ms,
  // mais le contenu affiché ne doit jamais être remplacé par un squelette.
  await page.evaluate(`document.dispatchEvent(new Event('kp:sync'))`);
  const surveille = await page.evaluate(`new Promise(resolve => {
    let squelette = false;
    const end = Date.now() + 4000;
    const tick = () => {
      const text = document.querySelector('#owner-content')?.textContent || '';
      if (/Chargement des donn|Chargement des chiffres|mise à jour en cours/.test(text)) squelette = true;
      if (!document.querySelector('#owner-refresh')?.classList.contains('has-new') && Date.now() > end - 3500) return resolve({ squelette, text });
      if (Date.now() > end) return resolve({ squelette, text });
      setTimeout(tick, 20);
    };
    tick();
  })`);
  assert.equal(surveille.squelette, false, 'aucun écran de chargement ne doit apparaître');
  assert.ok(surveille.text.length > 20, 'le contenu reste affiché pendant le rafraîchissement');
  assert.equal(await page.evaluate(`document.querySelector('#owner-refresh').classList.contains('has-new')`), false, 'le repère disparaît après rafraîchissement');
  assert.match(await page.evaluate(`document.querySelector('#owner-refresh').textContent`), /Actualiser$/);
  assert.equal(await page.evaluate(`window.scrollY`), avant.scroll, 'la position de lecture est conservée');
  assert.equal(page.errors.filter(e => !/favicon/i.test(e)).length, 0);
});
