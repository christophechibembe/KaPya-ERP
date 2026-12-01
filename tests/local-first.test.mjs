// Local-first : copies interrogeables, stock hors ligne et écritures fileables.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { localSelect } from '../js/offline-query.mjs';

// api.js lit la session au chargement du module : stubs minimaux avant import.
class MemoryStorage {
  getItem(key) { return Object.prototype.hasOwnProperty.call(this, key) ? this[key] : null; }
  setItem(key, value) { this[key] = String(value); }
  removeItem(key) { delete this[key]; }
}
globalThis.localStorage = new MemoryStorage();
globalThis.sessionStorage = new MemoryStorage();
const doc = new EventTarget();
doc.head = { append: () => {} };
doc.createElement = tag => ({ tag });
globalThis.document = doc;
const { offlineArticleTotals } = await import('../js/api.js');

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const api = await readFile(path.join(root, 'js/api.js'), 'utf8');
const stocks = await readFile(path.join(root, 'js/modules/stocks.js'), 'utf8');
const offlineQuery = await readFile(path.join(root, 'js/offline-query.mjs'), 'utf8');

test('localSelect applique limite et décalage (écran Achats paginé)', () => {
  const rows = [{ id: 'a' }, { id: 'b' }, { id: 'c' }, { id: 'd' }];
  assert.deepEqual(localSelect('/rest/v1/articles?select=id&order=id.asc&limit=2&offset=2', rows).map(r => r.id), ['c', 'd']);
  assert.deepEqual(localSelect('/rest/v1/articles?select=id&limit=1&offset=0', rows).map(r => r.id), ['a']);
  assert.equal(localSelect('/rest/v1/articles?select=id&offset=-1', rows), undefined);
  assert.match(offlineQuery, /offset = Math\.floor\(n\)/);
});

test('le stock total hors ligne vient de la copie locale ajustée', () => {
  const rows = [{ id: 'a1', stock: 12 }, { id: 'a2', stock: 0 }];
  assert.deepEqual(offlineArticleTotals(rows), [{ article_id: 'a1', total: 12 }, { article_id: 'a2', total: 0 }]);
  const bloc = api.slice(api.indexOf('export async function selectArticlesWithTotal'), api.indexOf('// Une pièce de la file'));
  assert.match(bloc, /catch \{ tot = offlineArticleTotals\(rows\); \}/);
});

test('stock visible aussi pour un facturier : stock lu en base + repli si article_total_stock est vide', () => {
  assert.match(api, /ART_COLS = '[^']*\bstock\b/, 'la colonne stock est sélectionnée');
  const bloc = api.slice(api.indexOf('export async function selectArticlesWithTotal'), api.indexOf('// Une pièce de la file'));
  assert.match(bloc, /m\.get\(r\.id\) \?\? Number\(r\.stock \|\| 0\)/, 'repli sur articles.stock quand article_total_stock ne renvoie rien');
});

test('les tables critiques sont copiées et interrogeables hors ligne', () => {
  for (const table of ['warehouse_stock', 'organizations', 'profiles', 'user_warehouses', 'settings']) {
    assert.match(api, new RegExp(`${table}: '/rest/v1/${table}\\?`), `${table} doit avoir une copie canonique`);
  }
  const paths = api.slice(api.indexOf('const OFFLINE_PATHS'), api.indexOf('const ARCHIVABLE'));
  assert.ok(paths.includes('transfers: `/rest/v1/transfers?'), 'transfers doit être copié');
  assert.match(paths, /warehouse_stock: '\/rest\/v1\/warehouse_stock\?select=id,warehouse_id,article_id,qty/);
  assert.match(paths, /organizations: '\/rest\/v1\/organizations\?select=\*'/);
  const offlineTables = api.slice(api.indexOf('export const OFFLINE_TABLES'), api.indexOf('// ── Plages'));
  assert.match(offlineTables, /customers: '\/rest\/v1\/customers\?select=\*&order=name&archived_at=is\.null'/, 'la clé de copie doit porter le même filtre archived_at que la clé préchargée');
  assert.match(offlineTables, /suppliers: '\/rest\/v1\/suppliers\?select=\*&order=name&archived_at=is\.null'/);
  const prefetch = api.slice(api.indexOf('const PREFETCH'), api.indexOf('const ARCHIVABLE'));
  assert.match(prefetch, /OFFLINE_PATHS\.warehouse_stock/);
  assert.match(prefetch, /OFFLINE_PATHS\.transfers/);
  assert.match(prefetch, /OFFLINE_PATHS\.user_warehouses/);
  // Les clients / fournisseurs : les clés OFFLINE_TABLES portent archived_at=is.null
  // (cohérent avec la liste préchargée via db.select), les clés PREFETCH sont des chemins d'initiale.
  assert.match(prefetch, /\/rest\/v1\/customers\?select=\*&order=name/, 'les clients doivent être préchargés');
});

test('les ajustements de stock et marques de vente sont mis en file avec effet local', () => {
  for (const fn of ['record_stock_adjustment', 'record_credit_payment_method', 'update_credit_payment', 'cancel_credit_payment', 'set_sale_pickup']) {
    assert.match(api, new RegExp(`${fn}: '`), `${fn} doit être dans QUEUE`);
  }
  const apply = api.slice(api.indexOf('async function applyLocalQueuedChange'), api.indexOf('async function markQueuedChangeSynced'));
  assert.match(apply, /fn === 'record_stock_adjustment'/);
  assert.match(apply, /fn === 'set_sale_pickup'/);
  assert.match(apply, /record_credit_payment_method/);
  assert.match(stocks, /id: newId\(\), article_id: id, qty: \+v\.qty/, 'l’ajustement porte un identifiant idempotent');
});
