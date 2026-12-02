// Résilience réseau : une requête qui n'aboutit jamais ne doit pas laisser
// l'application en chargement permanent. Elle est abandonnée, puis la copie
// locale prend le relais (ou une erreur « hors ligne » claire est renvoyée).
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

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
// Session valide : aucun renouvellement de jeton ne vient parasiter la mesure.
globalThis.localStorage.setItem('kp.session', JSON.stringify({ access: 'jeton', refresh: 'r', uid: 'u1', exp: Date.now() + 3600 * 1000 }));

// Serveur muet : la requête ne répond jamais, mais respecte l'annulation.
globalThis.fetch = (url, options = {}) => new Promise((resolve, reject) => {
  const signal = options.signal;
  if (signal) signal.addEventListener('abort', () => reject(Object.assign(new Error('aborted'), { name: 'AbortError' })));
});

const api = await import('../js/api.js');
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const apiSource = await readFile(path.join(root, 'js/api.js'), 'utf8');
const accueil = await readFile(path.join(root, 'js/modules/accueil.js'), 'utf8');
const bootstrap = await readFile(path.join(root, 'js/bootstrap.js'), 'utf8');

test('une lecture qui ne répond jamais est abandonnée, puis traitée hors ligne', async () => {
  api.setNetworkTimeout(60);
  const started = Date.now();
  await assert.rejects(() => api.db.select('sales'), error => error.offline === true, 'la lecture doit basculer sur la copie locale / hors ligne');
  assert.ok(Date.now() - started < 2000, 'le délai réseau borne réellement l’attente');
  api.setNetworkTimeout(20000);
});

test('le délai réseau est présent sur les lectures et les écritures', () => {
  assert.match(apiSource, /AbortController/);
  assert.match(apiSource, /controller\.abort\(\)/);
  assert.match(apiSource, /export let NET_TIMEOUT_MS = 20000/);
  assert.match(apiSource, /WRITE_TIMEOUT_MS = 45000/);
});

test('les mouvements de stock sont copiés pour le tableau de bord hors ligne', () => {
  assert.match(apiSource, /stock_moves: `\/rest\/v1\/stock_moves\?select=id,article_id,warehouse_id,qty,reason,created_at/);
  assert.match(apiSource, /OFFLINE_PATHS\.stock_moves/);
  // Le bloc est facultatif : son absence ne doit plus faire tomber tout le tableau de bord.
  assert.match(accueil, /stock_moves[\s\S]{0,400}?\.catch\(\(\) => \[\]\)/);
});

test('une synchronisation sans changement ne réveille plus les écrans ouverts', () => {
  assert.match(apiSource, /if \(changed\) emit\(\)/);
  assert.doesNotMatch(apiSource, /markSyncResult\(networkStop\); emit\(\)/, 'plus d’émission systématique toutes les 5 minutes');
});

test('l’écran de démarrage ne peut pas bloquer la page indéfiniment', () => {
  assert.match(bootstrap, /addEventListener\('DOMContentLoaded', hideSplash/);
  assert.match(bootstrap, /setTimeout\(hideSplash, 4000\)/);
});
