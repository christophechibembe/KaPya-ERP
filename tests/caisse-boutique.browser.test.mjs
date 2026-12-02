// Clôture boutique : le facturier retrouve la même carte que la clôture globale
// (fonds initial, montant compté, note, totaux en direct) et peut imprimer son ticket.
import test from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { browserPath, openBrowser } from './browser-helper.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const now = new Date();
now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
const day = now.toISOString().slice(0, 10);
const previousDay = new Date(`${day}T12:00:00`);
previousDay.setDate(previousDay.getDate() - 1);
const previousDate = previousDay.toISOString().slice(0, 10);

test('clôture boutique : carte complète, totaux en direct et clôture facturier', { skip: !browserPath, timeout: 90000 }, async t => {
  const server = http.createServer(async (req, res) => {
    try {
      const pathname = new URL(req.url, 'http://localhost').pathname;
      if (pathname === '/') {
        res.setHeader('Content-Type', 'text/html');
        res.end('<!doctype html><main id="main"></main><script type="module" src="/test.js"></script>');
        return;
      }
      res.setHeader('Content-Type', 'text/javascript; charset=utf-8');
      if (pathname === '/test.js') {
        res.end(`import { renderShopClosures } from '/js/modules/caisse-boutiques.js';
          window.ready = renderShopClosures(document.querySelector('main'), { role: 'facturier' }, '${day}');`);
        return;
      }
      if (pathname === '/js/api.js') {
        res.end(`
          export const session = () => ({ uid: 'u1' });
          const state = { closures: [], previous: [{ business_date: '${previousDate}', counted_usd: 20, counted_fc: 56000 }], calls: [] };
          window.__state = state;
          export const db = {
            async select(table, query) {
              if (table === 'warehouses') return [{ id: 'w1', name: 'Boutique Centre' }];
              if (table === 'user_warehouses') return [{ warehouse_id: 'w1' }];
              if (table === 'cash_closures_shop') return query.includes('business_date=eq.') ? state.closures : state.previous;
              return [];
            },
            async rpc(name, args) {
              state.calls.push({ name, args });
              if (name === 'cash_close_summary_shop') return { business_date: args.p_day, warehouse_id: args.p_warehouse, exchange_rate: 2800, cash_sales: 100, credit_payments: 20, cash_in: 120 };
              if (name === 'mobile_money_total') return 15;
              if (name === 'save_shop_closure') {
                const expected = Math.round((args.p_open_usd + args.p_open_fc / 2800 + 120) * 100) / 100;
                const counted = Math.round((args.p_count_usd + args.p_count_fc / 2800) * 100) / 100;
                state.closures = [{
                  warehouse_id: args.p_warehouse, opening_usd: args.p_open_usd, opening_fc: args.p_open_fc,
                  counted_usd: args.p_count_usd, counted_fc: args.p_count_fc, exchange_rate: 2800,
                  expected_usd: expected, counted_total_usd: counted, difference_usd: Math.round((counted - expected) * 100) / 100,
                  cash_sales: 100, credit_payments: 20, note: args.p_note, closed_at: new Date().toISOString()
                }];
              }
              return {};
            }
          };`);
        return;
      }
      if (pathname === '/js/shops.js') { res.end(`export const loadShops = async () => [{ id: 'w1', name: 'Boutique Centre' }];`); return; }
      if (pathname === '/js/own-org.js') { res.end(`export const ownOrgRows = async () => [{ name: 'KaPya Test', phone: '000' }];`); return; }
      if (pathname === '/js/print.js') {
        res.end(`export const printHtml = html => { window.__printed = html; };
          export const companyLogo = logo => logo || '';`);
        return;
      }
      if (pathname === '/js/ui.js') {
        res.end(`export const esc = value => (value === null || value === undefined ? '' : String(value)).replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
          export const usdOnly = value => Number(value || 0).toLocaleString('fr-FR', { minimumFractionDigits: 2, maximumFractionDigits: 2 }) + ' $';
          export const ico = () => '<span class="ic"></span>';`);
        return;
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

  const initial = await page.evaluate(`(() => ({
    blocks: document.querySelectorAll('[data-shop-block]').length,
    texte: document.querySelector('[data-shop-block]')?.textContent || '',
    ouvertureUsd: document.querySelector('[name=opening_usd]')?.value,
    ouvertureFc: document.querySelector('[name=opening_fc]')?.value,
    comptes: [...document.querySelectorAll('[name=counted_usd],[name=counted_fc]')].map(i => i.value),
    attendu: document.querySelector('[data-shop-expected]')?.textContent || '',
    impression: !!document.querySelector('[data-shop-print]'),
    soumettre: !!document.querySelector('form[data-shop-close] [type=submit]')
  }))()`);
  assert.equal(initial.blocks, 1, 'le facturier ne voit que sa boutique');
  assert.match(initial.texte, /Compter la caisse/);
  assert.match(initial.texte, /Boutique Centre/);
  assert.equal(initial.ouvertureUsd, '20', 'le fonds initial vient de la clôture précédente');
  assert.equal(initial.ouvertureFc, '56000');
  assert.deepEqual(initial.comptes, ['', ''], 'les montants comptés restent à saisir');
  assert.match(initial.attendu, /160,00 \$/, 'attendu = 20 + 20 + 120');
  assert.ok(initial.impression, 'le bouton Imprimer est présent');
  assert.ok(initial.soumettre, 'le bouton Clôturer est présent');

  const apresSaisie = await page.evaluate(`(async () => {
    const usd = document.querySelector('[name=counted_usd]');
    const fc = document.querySelector('[name=counted_fc]');
    usd.value = '180'; usd.dispatchEvent(new Event('input', { bubbles: true }));
    fc.value = '0'; fc.dispatchEvent(new Event('input', { bubbles: true }));
    await new Promise(resolve => setTimeout(resolve, 30));
    return {
      attendu: document.querySelector('[data-shop-expected]')?.textContent || '',
      direct: document.querySelector('[data-shop-live]')?.textContent || ''
    };
  })()`);
  assert.match(apresSaisie.attendu, /160,00 \$/);
  assert.match(apresSaisie.direct, /Compté/);
  assert.match(apresSaisie.direct, /180,00 \$/);
  assert.match(apresSaisie.direct, /\+20,00 \$/, 'écart positif de 20 $');

  const sansNote = await page.evaluate(`(async () => {
    document.querySelector('[name=note]').value = '';
    document.querySelector('form[data-shop-close]').dispatchEvent(new Event('submit', { bubbles: true, cancelable: true }));
    await new Promise(resolve => setTimeout(resolve, 50));
    return {
      appel: window.__state.calls.some(c => c.name === 'save_shop_closure'),
      erreur: document.querySelector('[data-shop-error]')?.textContent || ''
    };
  })()`);
  assert.equal(sansNote.appel, false, 'un écart de 20 $ sans note ne doit pas être enregistré');
  assert.match(sansNote.erreur, /Écart supérieur à 1 \$/);

  await page.evaluate(`(() => {
    document.querySelector('[name=note]').value = 'contrôle du soir';
    document.querySelector('form[data-shop-close]').dispatchEvent(new Event('submit', { bubbles: true, cancelable: true }));
  })()`);
  await new Promise(resolve => setTimeout(resolve, 150));

  const enregistre = await page.evaluate(`(() => {
    const call = window.__state.calls.find(c => c.name === 'save_shop_closure');
    return {
      appel: call ? { usd: call.args.p_count_usd, note: call.args.p_note, boutique: call.args.p_warehouse } : null,
      formulaire: !!document.querySelector('form[data-shop-close]'),
      texte: document.querySelector('[data-shop-block]')?.textContent || '',
      impression: !!document.querySelector('[data-shop-print]')
    };
  })()`);
  assert.deepEqual(enregistre.appel, { usd: 180, note: 'contrôle du soir', boutique: 'w1' });
  assert.equal(enregistre.formulaire, false, 'le facturier ne peut plus corriger une clôture enregistrée');
  assert.match(enregistre.texte, /Détail de la clôture/);
  assert.match(enregistre.texte, /Boutique clôturée/);
  assert.ok(enregistre.impression, 'le ticket reste imprimable après clôture');

  const impression = await page.evaluate(`(async () => {
    document.querySelector('[data-shop-print]').click();
    await new Promise(resolve => setTimeout(resolve, 50));
    return window.__printed || '';
  })()`);
  assert.match(impression, /Clôture de caisse — Boutique Centre/);
  assert.match(impression, /Montant compté USD/);
  assert.match(impression, /Mobile money/, 'le mobile money reste sur le ticket réimprimé');
  assert.deepEqual(page.errors, []);
});
