// Tableau de bord : rafraîchissement complet après une écriture, mais sans écran
// de chargement ni saut de position (l'ancien contenu reste affiché jusque-là).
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

test('une écriture rafraîchit tout le tableau après un court délai', () => {
  assert.match(source, /document\.addEventListener\('kp:sync', scheduleRefresh/, 'l’événement déclenche bien un rafraîchissement');
  const plan = source.slice(source.indexOf('const scheduleRefresh'), source.indexOf("document.addEventListener('kp:sync'"));
  assert.match(plan, /refresh\(\{ keepContent: true \}\)/);
  assert.match(plan, /setTimeout\([\s\S]*500\)/, 'anti-rebond : une seule passe pour plusieurs écritures');
});

test('le rafraîchissement automatique garde l’ancien contenu affiché', () => {
  assert.match(source, /async function renderDashboard\(\{ keepContent = false \}/);
  const bloc = source.slice(source.indexOf('if (!keepContent) {'), source.indexOf('const blocksReady'));
  assert.match(bloc, /innerHTML = placeholder/);
  assert.match(bloc, /Chargement des données/);
  const refresh = source.slice(source.indexOf('async function refresh('), source.indexOf('// Après une écriture'));
  assert.match(refresh, /renderDashboard\(\{ keepContent \}\)/);
  assert.match(refresh, /pendingData = false/);
});

test('la position de lecture est préservée sans la forcer pendant le chargement', () => {
  // Le contenu n'est réécrit que s'il change, et la position est restaurée dans la
  // même tâche que l'écriture : plus de window.scrollTo qui ramenait l'utilisateur
  // en arrière s'il avait défilé pendant un chargement lent.
  assert.match(source, /const paintContent = html =>/);
  const paint = source.slice(source.indexOf('const paintContent = html =>'), source.indexOf('function setRangeControls'));
  assert.match(paint, /if \(html === lastRenderedHtml && target\.childElementCount\) return;/);
  assert.match(paint, /const y = window\.scrollY/);
  assert.match(paint, /if \(window\.scrollY !== y\) window\.scrollTo\(0, y\)/);
  const refresh = source.slice(source.indexOf('async function refresh('), source.indexOf('// Après une écriture'));
  assert.doesNotMatch(refresh, /window\.scrollTo\(0, scrollY\)/, 'aucun saut de défilement forcé dans refresh()');
  assert.match(refresh, /while \(queued && alive\(\) && \+\+passes < 5\)/, 'le rejeu est borné, sans récursion');
});

test('une erreur pendant un rafraîchissement silencieux ne remplace pas le contenu affiché', () => {
  const bloc = source.slice(source.indexOf('async function renderDashboard'), source.indexOf('// La période précédente'));
  const catchBloc = bloc.slice(bloc.indexOf('} catch (error) {'), bloc.indexOf('} finally {'));
  assert.ok(catchBloc.includes('if (!keepContent)'), 'seul un chargement initial pose le message d’erreur');
});

test('le repère reste discret et traduit', () => {
  assert.match(css, /#owner-refresh\.has-new/);
  assert.match(i18n, /'Actualiser · nouvelles données':/);
});
