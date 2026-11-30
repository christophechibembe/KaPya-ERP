// Tableau de bord calme : plus de rafraîchissement automatique périodique ni à
// chaque écriture ; un simple repère sur « Actualiser », et la position de lecture
// est conservée quand l'utilisateur actualise lui-même.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const source = await readFile(path.join(root, 'js/modules/accueil.js'), 'utf8');
const css = await readFile(path.join(root, 'css/theme.css'), 'utf8');
const i18n = await readFile(path.join(root, 'js/i18n.js'), 'utf8');

test('aucune boucle de rafraîchissement ni rafraîchissement au focus', () => {
  assert.doesNotMatch(source, /setInterval\(/, 'plus de rafraîchissement toutes les minutes');
  assert.doesNotMatch(source, /addEventListener\('focus', maybeRefresh\)/, 'le focus ne déclenche plus rien');
  assert.match(source, /Date\.now\(\) - lastRefresh > 120000/, 'retour d’onglet : au-delà de 2 minutes seulement');
});

test('une écriture signale le bouton sans reconstruire l’écran', () => {
  assert.match(source, /document\.addEventListener\('kp:sync', markPendingData/, 'l’événement ne déclenche pas refresh()');
  const mark = source.slice(source.indexOf('const markPendingData'), source.indexOf('const paintUpdated'));
  assert.match(mark, /paintPendingData\(\)/);
  const paint = source.slice(source.indexOf('const paintPendingData'), source.indexOf('const markPendingData'));
  assert.match(paint, /setRefreshLabel\('Actualiser · nouvelles données'\)/);
  assert.doesNotMatch(mark, /refresh\(/, 'aucun rechargement automatique');
  assert.match(source, /if \(pendingData\) paintPendingData\(\)/, 'le repère survit à un changement de présentation');
});

test('l’actualisation manuelle conserve la position de lecture', () => {
  const refresh = source.slice(source.indexOf('async function refresh()'), source.indexOf('// Un écriture'));
  assert.match(refresh, /const scrollY = window\.scrollY/);
  assert.match(refresh, /window\.scrollTo\(0, scrollY\)/);
  assert.match(refresh, /pendingData = false/);
  assert.match(refresh, /classList\.remove\('has-new'\)/);
});

test('le repère est discret et traduit', () => {
  assert.match(css, /#owner-refresh\.has-new/);
  assert.match(i18n, /'Actualiser · nouvelles données':/);
});
