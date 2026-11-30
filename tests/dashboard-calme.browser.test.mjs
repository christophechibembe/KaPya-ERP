// Parcours navigateur : une écriture ne doit pas faire sauter le tableau de bord.
import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { browserPath, openBrowser } from './browser-helper.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const mime = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.png': 'image/png', '.webmanifest': 'application/manifest+json' };

test('tableau de bord : une écriture ne reconstruit pas l’écran, l’utilisateur actualise quand il veut', { skip: !browserPath, timeout: 120000 }, async t => {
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

  const avant = await page.evaluate(`({
    html: document.querySelector('#owner-content').innerHTML,
    label: document.querySelector('#owner-refresh')?.textContent || '',
    scroll: window.scrollY
  })`);
  assert.match(avant.label, /Actualiser/);

  // Une écriture réussie émet kp:sync : le tableau doit rester en place.
  await page.evaluate(`document.dispatchEvent(new Event('kp:sync'))`);
  await new Promise(resolve => setTimeout(resolve, 1200));
  const apres = await page.evaluate(`({
    html: document.querySelector('#owner-content').innerHTML,
    label: document.querySelector('#owner-refresh')?.textContent || '',
    marque: document.querySelector('#owner-refresh')?.classList.contains('has-new') || false
  })`);
  assert.equal(apres.html, avant.html, 'le contenu ne doit pas être reconstruit sous les yeux de l’utilisateur');
  assert.match(apres.label, /nouvelles données/, 'un repère discret doit inviter à actualiser');
  assert.equal(apres.marque, true);

  // L'utilisateur décide : le repère disparaît après son actualisation.
  await page.evaluate(`document.querySelector('#owner-refresh').click()`);
  await until(`!document.querySelector('#owner-refresh').classList.contains('has-new')`);
  const final = await page.evaluate(`document.querySelector('#owner-refresh').textContent`);
  assert.match(final, /Actualiser$/);
  assert.equal(page.errors.filter(e => !/favicon/i.test(e)).length, 0);
});
