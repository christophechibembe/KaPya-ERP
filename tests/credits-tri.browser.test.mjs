// Écran Crédits clients : le tri par défaut place la plus grande dette en tête,
// et le sélecteur permet de changer d'ordre sans recharger la page.
import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { browserPath, openBrowser } from './browser-helper.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

test('crédits clients : la plus grande dette est affichée en premier', { skip: !browserPath, timeout: 90000 }, async t => {
  const sales = [
    { id: 's1', customer_id: 'c1', number: 'TEST-1', payment: 'credit', paid: 0, sold_at: '2026-11-20', customer_label: 'Client A', customers: { name: 'Client A', phone: '' }, sale_lines: [{ qty: 1, unit_price: 100 }] },
    { id: 's2', customer_id: 'c2', number: 'TEST-2', payment: 'credit', paid: 0, sold_at: '2026-11-10', customer_label: 'Client B', customers: { name: 'Client B', phone: '' }, sale_lines: [{ qty: 1, unit_price: 500 }] },
    { id: 's3', customer_id: 'c3', number: 'TEST-3', payment: 'credit', paid: 0, sold_at: '2026-12-01', customer_label: 'Client C', customers: { name: 'Client C', phone: '' }, sale_lines: [{ qty: 1, unit_price: 300 }] }
  ];
  const server = http.createServer(async (req, res) => {
    try {
      const pathname = new URL(req.url, 'http://localhost').pathname;
      if (pathname === '/') { res.setHeader('Content-Type', 'text/html'); res.end('<!doctype html><link rel="stylesheet" href="/css/theme.css"><main id="main"></main><script type="module" src="/test.js"></script>'); return; }
      if (pathname === '/css/theme.css') { res.setHeader('Content-Type', 'text/css; charset=utf-8'); res.end(await readFile(path.join(root, 'css', 'theme.css'))); return; }
      res.setHeader('Content-Type', 'text/javascript; charset=utf-8');
      if (pathname === '/test.js') {
        res.end(`import {render} from '/js/modules/credits.js'; window.ready=render(document.querySelector('main'),{role:'admin'});`); return;
      }
      if (pathname === '/js/api.js') {
        res.end(`export const session=()=>({uid:'test'});export const newId=()=>crypto.randomUUID();
          export const db={
            select:async table=>{
              if(table==='sales') return ${JSON.stringify(sales)};
              if(table==='credit_notes') return [];
              return [];
            },
            rpc:async()=>{ throw new Error('hors ligne'); }
          };`); return;
      }
      const file = path.resolve(root, '.' + pathname);
      if (!file.startsWith(root + path.sep)) throw new Error('Chemin interdit');
      res.end(await readFile(file));
    } catch { res.writeHead(404); res.end(); }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());
  const page = await openBrowser(t);
  await page.goto(`http://127.0.0.1:${server.address().port}/`);
  await page.evaluate('window.ready');

  const etat = await page.evaluate(`(() => ({
    aTri: !!document.querySelector('#credit-sort'),
    valeur: document.querySelector('#credit-sort')?.value,
    grille: getComputedStyle(document.querySelector('.credit-filters')).display,
    typeFiltre: !!document.querySelector('#credit-kind'),
    clients: [...document.querySelectorAll('#credit-table tbody tr td:nth-child(3)')].map(cell => cell.textContent.trim()),
    restes: [...document.querySelectorAll('#credit-table tbody tr td:nth-child(6)')].map(cell => cell.textContent.trim())
  }))()`);
  assert.ok(etat.aTri, 'le sélecteur de tri doit être présent');
  assert.equal(etat.valeur, 'balance', 'le tri « plus grande dette » est actif par défaut');
  assert.equal(etat.grille, 'grid', 'les filtres sont disposés en grille compacte');
  assert.equal(etat.typeFiltre, false, 'le filtre Type inutile a été retiré');
  assert.deepEqual(etat.clients, ['Client B', 'Client C', 'Client A'], 'la plus grande dette doit être en tête');
  assert.deepEqual(etat.restes, ['500,00 $', '300,00 $', '100,00 $']);

  const parDate = await page.evaluate(`(async () => {
    const select = document.querySelector('#credit-sort');
    select.value = 'date_desc';
    select.dispatchEvent(new Event('change', { bubbles: true }));
    await new Promise(resolve => setTimeout(resolve, 60));
    return [...document.querySelectorAll('#credit-table tbody tr td:nth-child(3)')].map(cell => cell.textContent.trim());
  })()`);
  assert.deepEqual(parDate, ['Client C', 'Client A', 'Client B'], 'le tri par date reste disponible');
  assert.deepEqual(page.errors, []);
});
