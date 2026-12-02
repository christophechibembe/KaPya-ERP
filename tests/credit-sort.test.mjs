// Tri de l'écran Crédits clients : la plus grande dette doit venir en premier
// par défaut, sans modifier les données ni l'ordre fourni.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { sortCreditRows, CREDIT_SORTS } from '../js/credit-sort.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const credits = await readFile(path.join(root, 'js/modules/credits.js'), 'utf8');
const sw = await readFile(path.join(root, 'sw.js'), 'utf8');
const i18n = await readFile(path.join(root, 'js/i18n.js'), 'utf8');
const theme = await readFile(path.join(root, 'css/theme.css'), 'utf8');

const rows = [
  { id: 'a', number: 'CLI0001', sold_at: '2026-11-30', customer: 'DOUTEUR HERO', balance: 117 },
  { id: 'b', number: 'CLI0002', sold_at: '2026-11-29', customer: 'ALPHA', balance: 4200.5 },
  { id: 'c', number: 'CLI0003', sold_at: '2026-12-01', customer: 'ZETA', balance: 310 },
  { id: 'd', number: 'CLI0004', sold_at: '2026-11-01', customer: 'BETA', balance: 310 }
];

test('par défaut, la plus grande dette passe devant', () => {
  assert.deepEqual(sortCreditRows(rows).map(row => row.id), ['b', 'c', 'd', 'a']);
  assert.deepEqual(sortCreditRows(rows, 'balance').map(row => row.balance), [4200.5, 310, 310, 117]);
  // À dette égale, la plus récente d'abord.
  assert.deepEqual(sortCreditRows(rows, 'balance').slice(1, 3).map(row => row.id), ['c', 'd']);
});

test('les autres ordres restent disponibles', () => {
  assert.deepEqual(sortCreditRows(rows, 'date_desc').map(row => row.id), ['c', 'a', 'b', 'd']);
  assert.deepEqual(sortCreditRows(rows, 'date_asc').map(row => row.id), ['d', 'b', 'a', 'c']);
  assert.deepEqual(sortCreditRows(rows, 'customer').map(row => row.id), ['b', 'd', 'a', 'c']);
  assert.ok(CREDIT_SORTS.includes('balance'));
});

test('un ordre inconnu ne casse pas la liste et l’entrée n’est pas modifiée', () => {
  const copie = rows.map(row => ({ ...row }));
  assert.deepEqual(sortCreditRows(rows, 'inconnu').map(row => row.id), ['b', 'c', 'd', 'a']);
  assert.deepEqual(rows, copie, 'le tableau source ne doit pas être trié sur place');
  assert.deepEqual(sortCreditRows(null).length, 0);
});

test('l’écran propose le tri et l’applique avant le rendu', () => {
  assert.match(credits, /id="credit-sort"/);
  assert.match(credits, /<option value="balance" selected>Plus grande dette<\/option>/);
  assert.match(credits, /import \{ sortCreditRows \} from '\.\.\/credit-sort\.mjs'/);
  assert.match(credits, /const ordered = sortCreditRows\(visible, sortOrder\)/);
  assert.match(credits, /\$\('#credit-sort'\)\.addEventListener\('change', draw\)/);
  assert.match(credits, /class="credit-filters"/);
  assert.doesNotMatch(credits, /id="credit-kind"/, 'le filtre Type inutile est retiré');
  assert.match(theme, /\.credit-filters\{[^}]*display:grid/);
  assert.ok(sw.includes("'./js/credit-sort.mjs'"), 'le module doit être copié hors ligne');
  for (const texte of ['Trier par', 'Plus grande dette', 'Date (récente)', 'Date (ancienne)', 'Client (A-Z)']) {
    assert.ok(i18n.includes(`'${texte}':`), `traduction manquante : ${texte}`);
  }
});
