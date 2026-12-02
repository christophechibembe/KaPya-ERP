// Parcours navigateur : le tableau de bord ne « se recharge » plus en boucle et
// laisse défiler normalement, même quand des écritures émettent kp:sync en rafale.
import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { browserPath, openBrowser } from './browser-helper.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const mime = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.png': 'image/png', '.webmanifest': 'application/manifest+json' };

test('tableau de bord : défilement stable sous une rafale de synchronisations', { skip: !browserPath, timeout: 120000 }, async t => {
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

  const etat = await page.evaluate(`(() => {
    window.scrollTo(0, 0);
    const cible = document.querySelector('#owner-content');
    window.__premier = cible.firstElementChild;
    window.scrollTo(0, 240);
    return { y: window.scrollY, hauteur: document.documentElement.scrollHeight, premier: !!window.__premier };
  })()`);
  assert.ok(etat.y > 0, 'la page doit pouvoir défiler');
  assert.ok(etat.hauteur > etat.y, 'le contenu doit dépasser la position testée');

  // Une rafale à 700 ms : chaque événement dépasse l'anti-rebond de 500 ms, donc
  // chaque synchronisation déclenche bien un rafraîchissement complet des chiffres.
  const resultat = await page.evaluate(`(async () => {
    let tirs = 0, squelettes = 0;
    const minuterie = setInterval(() => { tirs++; document.dispatchEvent(new Event('kp:sync')); }, 700);
    const surveillance = setInterval(() => {
      const texte = document.querySelector('#owner-content')?.textContent || '';
      if (/Chargement des donn|Chargement des chiffres|mise à jour en cours/.test(texte)) squelettes++;
    }, 50);
    await new Promise(resolve => setTimeout(resolve, 4200));
    clearInterval(minuterie); clearInterval(surveillance);
    await new Promise(resolve => setTimeout(resolve, 900));
    return {
      tirs, squelettes,
      y: window.scrollY,
      memePremier: document.querySelector('#owner-content')?.firstElementChild === window.__premier,
      texte: document.querySelector('#owner-content')?.textContent || ''
    };
  })()`);
  assert.ok(resultat.tirs >= 4, 'la rafale doit réellement émettre plusieurs synchronisations');
  assert.equal(resultat.squelettes, 0, 'aucun écran de chargement ne doit apparaître pendant la rafale');
  assert.ok(Math.abs(resultat.y - 240) <= 2, `la position de lecture doit rester stable (obtenu : ${resultat.y})`);
  assert.ok(resultat.memePremier, 'un contenu inchangé ne doit pas être reconstruit (pas de saut ni de perte de focus)');
  assert.ok(resultat.texte.length > 20, 'le contenu reste affiché');
  assert.equal(page.errors.filter(e => !/favicon/i.test(e)).length, 0);
});
