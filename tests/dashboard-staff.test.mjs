// Tableau de bord du facturier : les trois présentations gardent les mêmes chiffres,
// le classique reste inchangé et les rendus modernes ajoutent la période et le CA.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { staffShell, staffContent, staffPeriod } from '../js/dashboard-staff.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const jour = {
  periodLabel: '7 derniers jours',
  rangeLabel: 'Du 22/11/2026 au 28/11/2026',
  revenue: '300,00 $', cash: '100,00 $', credit: '200,00 $', receipt: '50,00 $', collected: '150,00 $',
  counts: { cash: 1, credit: 2, receipt: 3, sales: 3, all: 6 },
  rowsHtml: '<div class="tw"><table><tbody><tr><td>FACT-1</td></tr></tbody></table></div>'
};

test('les périodes du facturier sont calculées sur des bornes incluses', () => {
  assert.deepEqual(staffPeriod('today', '2026-11-28'), { period: 'today', from: '2026-11-28', to: '2026-11-28', label: 'Aujourd’hui' });
  assert.deepEqual(staffPeriod('yesterday', '2026-11-28'), { period: 'yesterday', from: '2026-11-27', to: '2026-11-27', label: 'Hier' });
  assert.deepEqual(staffPeriod('7', '2026-11-28'), { period: '7', from: '2026-11-22', to: '2026-11-28', label: '7 derniers jours' });
  assert.deepEqual(staffPeriod('30', '2026-11-28'), { period: '30', from: '2026-10-30', to: '2026-11-28', label: '30 derniers jours' });
  assert.deepEqual(staffPeriod('month', '2026-11-28'), { period: 'month', from: '2026-11-01', to: '2026-11-28', label: 'Ce mois' });
  assert.equal(staffPeriod('inconnue', '2026-11-28').period, '7', 'une valeur inconnue retombe sur 7 jours');
});

test('la présentation classique du facturier est inchangée', () => {
  const html = staffShell('classic', { today: '2026-11-28', greet: '<p class="greet">Bonjour Jean</p>' });
  assert.match(html, /class="page-head owner-head"/);
  assert.match(html, /<h1>Activité du jour<\/h1>/);
  assert.match(html, /id="staff-day"/);
  assert.doesNotMatch(html, /id="owner-mode"/, 'aucun bouton de présentation dans l’ancien rendu');
  assert.equal(staffContent('classic', jour), null, 'le contenu classique reste dans accueil.js');
});

test('le rendu moderne mobile affiche période, boutique verrouillée et CA', () => {
  const html = staffShell('modern_mobile', { today: '2026-11-28', greet: '<p class="greet">Bonjour Jean</p>', modeLabel: 'Moderne mobile', period: '7', shopName: 'Boutique centre' });
  assert.match(html, /class="mdm staff-day"/);
  assert.match(html, /<h1>Tableau de bord<\/h1>/);
  assert.match(html, /id="staff-period"/);
  assert.match(html, /<option value="7" selected>7 derniers jours<\/option>/);
  assert.match(html, /id="staff-shop"[^>]*>Boutique centre<\/span>/);
  assert.doesNotMatch(html, /Toutes les boutiques/, 'le facturier ne peut pas changer de boutique');
  assert.doesNotMatch(html, /id="staff-shop"[^>]*disabled/, 'la boutique est une valeur verrouillée, pas un sélecteur');
  assert.doesNotMatch(html, /id="staff-day"/, 'la période remplace la date unique');
  assert.match(html, /id="owner-mode"[^>]*>Présentation : Moderne mobile/);
  assert.match(html, /id="staff-refresh"/);
  assert.match(html, /id="staff-day-content" class="mdm-body"/);
});

test('le rendu moderne PC affiche les mêmes filtres et le même verrouillage', () => {
  const html = staffShell('modern_pc', { today: '2026-11-28', modeLabel: 'Moderne PC', period: 'month', shopName: 'Boutique centre' });
  assert.match(html, /class="mdp staff-day"/);
  assert.match(html, /<h1>Tableau de bord<\/h1>/);
  assert.match(html, /id="staff-period"/);
  assert.match(html, /<option value="month" selected>Ce mois<\/option>/);
  assert.match(html, /id="staff-shop"[^>]*>Boutique centre<\/span>/);
  assert.doesNotMatch(html, /Toutes les boutiques/);
  assert.match(html, /id="owner-mode"[^>]*>Présentation : Moderne PC/);
  assert.match(html, /id="staff-refresh"/);
});

test('les deux rendus modernes affichent les mêmes chiffres et opérations', () => {
  for (const mode of ['modern_mobile', 'modern_pc']) {
    const html = staffContent(mode, jour);
    const valeurs = [jour.revenue, jour.cash, jour.credit, jour.receipt, '22/11/2026', 'FACT-1'];
    if (mode === 'modern_mobile') valeurs.push(jour.collected);
    for (const valeur of valeurs) {
      assert.ok(html.includes(valeur), `${mode} doit afficher ${valeur}`);
    }
    assert.match(html, /Opérations de la période/);
    assert.match(html, /class="tw"/);
    assert.doesNotMatch(html, /Bénéfice|coût|Rentabilité/, 'aucune donnée de bénéfice pour le facturier');
  }
  assert.match(staffContent('modern_mobile', jour), /class="mdm-hero"[^>]*aria-label="Chiffre d’affaires"/);
  assert.match(staffContent('modern_mobile', jour), /class="mdm-kpis"/);
  assert.match(staffContent('modern_mobile', jour), /Total encaissé/);
  assert.match(staffContent('modern_pc', jour), /class="mdp-kpis"/);
  assert.match(staffContent('modern_pc', jour), /Chiffre d’affaires/);
});

test('le vide reste explicite dans le rendu moderne', () => {
  const html = staffContent('modern_mobile', { ...jour, rowsHtml: '<p class="staff-activity-empty">Aucune vente ni aucun encaissement enregistré du 22/11/2026 au 28/11/2026.</p>' });
  assert.match(html, /Aucune vente ni aucun encaissement/);
});

test('l’écran du facturier filtre explicitement sur sa boutique et câble période, actualisation et présentation', async () => {
  const source = await readFile(path.join(root, 'js/modules/accueil.js'), 'utf8');
  assert.match(source, /staffShell\(activeMode/, 'la coquille suit la présentation résolue');
  assert.match(source, /staffContent\(activeMode/, 'le contenu suit la présentation résolue');
  const branche = source.slice(source.indexOf("ctx?.role === 'facturier'"), source.indexOf('const classicPage'));
  assert.match(branche, /user_warehouses/, 'la boutique vient de user_warehouses, comme my_shop()');
  assert.match(branche, /warehouse_id=eq\.\$\{shopId\}/, 'les ventes sont filtrées sur la boutique');
  assert.match(branche, /sales\.warehouse_id=eq\.\$\{shopId\}/, 'les encaissements sont filtrés sur la boutique');
  assert.doesNotMatch(branche, /shopSelectHtml|Toutes les boutiques/, 'aucun sélecteur toutes boutiques');
  assert.match(branche, /staffPeriod\(/, 'la période est prise en compte');
  assert.match(branche, /owner-mode/, 'le bouton de présentation doit exister pour le facturier');
  assert.match(branche, /setDashboardMode\(nextDashboardMode\(\), ctx\?\.id\)/, 'le bouton doit changer la présentation');
  assert.match(branche, /staff-refresh/, 'l’actualisation doit être câblée');
});
