// Tableau de bord du facturier : uniquement les ventes du jour de sa boutique,
// avec la présentation moderne de l'application. Aucun chiffre d'affaires ni bénéfice.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { staffShell, staffContent } from '../js/dashboard-staff.js';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const jour = {
  dayLabel: 'Résumé du 28/11/2026',
  dayShort: 'Aujourd’hui',
  sales: '300,00 $', cash: '100,00 $', credit: '200,00 $', receipt: '50,00 $', collected: '150,00 $',
  counts: { cash: 1, credit: 2, receipt: 3, sales: 3, all: 6 },
  rowsHtml: '<div class="tw"><table><tbody><tr><td>FACT-1</td></tr></tbody></table></div>'
};

test('la présentation classique du facturier est inchangée', () => {
  const html = staffShell('classic', { today: '2026-11-28', greet: '<p class="greet">Bonjour Jean</p>' });
  assert.match(html, /class="page-head owner-head"/);
  assert.match(html, /<h1>Activité du jour<\/h1>/);
  assert.match(html, /id="staff-day"/);
  assert.doesNotMatch(html, /id="owner-mode"/, 'aucun bouton de présentation dans l’ancien rendu');
  assert.equal(staffContent('classic', jour), null, 'le contenu classique reste dans accueil.js');
});

test('le rendu moderne mobile reprend l’en-tête et la barre d’actions de l’application', () => {
  const html = staffShell('modern_mobile', { today: '2026-11-28', userName: 'Jean Kabila', modeLabel: 'Moderne mobile', shopName: 'Boutique centre' });
  assert.match(html, /class="mdm staff-day"/);
  assert.match(html, /class="mdm-bar"/);
  assert.match(html, /assets\/logo-k\.png/);
  assert.match(html, /aria-label="Alertes et rappels"/);
  assert.match(html, /class="mdm-avatar"[^>]*>JK<\/a>/);
  assert.match(html, /Bonjour, Jean/);
  assert.match(html, /<h1>Tableau de bord<\/h1>/);
  assert.match(html, /Vue de votre activité du jour/);
  assert.match(html, /id="staff-day"/, 'la journée est choisie par une date');
  assert.doesNotMatch(html, /id="staff-period"/, 'aucune période agrégée pour le facturier');
  assert.doesNotMatch(html, /Chiffre d’affaires/, 'le facturier ne voit pas le chiffre d’affaires');
  assert.match(html, /id="staff-shop"[^>]*>Boutique centre<\/span>/);
  assert.doesNotMatch(html, /Toutes les boutiques/, 'le facturier ne peut pas changer de boutique');
  assert.doesNotMatch(html, /id="staff-shop"[^>]*disabled/, 'la boutique est une valeur verrouillée, pas un sélecteur');
  assert.match(html, /class="mdm-toolbar"/);
  assert.match(html, /class="mdm-new-sale" href="#\/vente"/);
  assert.match(html, /id="staff-updated"/);
  assert.match(html, /id="owner-mode"[^>]*>Présentation : Moderne mobile/);
  assert.match(html, /id="staff-refresh"/);
  assert.match(html, /id="staff-day-content" class="mdm-body"/);
});

test('le rendu moderne PC affiche les mêmes filtres et le même verrouillage', () => {
  const html = staffShell('modern_pc', { today: '2026-11-28', modeLabel: 'Moderne PC', shopName: 'Boutique centre' });
  assert.match(html, /class="mdp staff-day"/);
  assert.match(html, /<h1>Tableau de bord<\/h1>/);
  assert.match(html, /Vue de votre activité du jour/);
  assert.match(html, /id="staff-day"/);
  assert.doesNotMatch(html, /id="staff-period"/);
  assert.doesNotMatch(html, /Chiffre d’affaires/);
  assert.match(html, /id="staff-shop"[^>]*>Boutique centre<\/span>/);
  assert.doesNotMatch(html, /Toutes les boutiques/);
  assert.match(html, /id="owner-mode"[^>]*>Présentation : Moderne PC/);
  assert.match(html, /id="staff-refresh"/);
});

test('les deux rendus modernes affichent seulement les ventes du jour', () => {
  for (const mode of ['modern_mobile', 'modern_pc']) {
    const html = staffContent(mode, jour);
    for (const valeur of [jour.cash, jour.credit, jour.receipt, jour.collected, '28/11/2026', 'FACT-1']) {
      assert.ok(html.includes(valeur), `${mode} doit afficher ${valeur}`);
    }
    assert.match(html, /Opérations du jour/);
    assert.match(html, /class="tw"/);
    assert.doesNotMatch(html, /Chiffre d’affaires|Bénéfice|coût|Rentabilité/, 'aucun chiffre d’affaires ni bénéfice pour le facturier');
  }
  const mobile = staffContent('modern_mobile', jour);
  assert.match(mobile, /class="mdm-hero"[^>]*aria-label="Ventes du jour"/);
  assert.match(mobile, /<b>300,00 \$<\/b>/, 'le hero montre les ventes du jour');
  assert.match(mobile, /Aujourd’hui/);
  assert.match(mobile, /class="mdm-kpis"/);
  assert.match(mobile, /Total encaissé/);
  assert.match(staffContent('modern_pc', jour), /class="mdp-kpis"/);
  assert.doesNotMatch(staffContent('modern_pc', jour), /class="mdm-hero"/, 'pas de hero mobile sur PC');
});

test('le vide reste explicite dans le rendu moderne', () => {
  const html = staffContent('modern_mobile', { ...jour, rowsHtml: '<p class="staff-activity-empty">Aucune vente ni aucun encaissement enregistré le 28/11/2026.</p>' });
  assert.match(html, /Aucune vente ni aucun encaissement/);
});

test('l’écran du facturier filtre sur sa boutique et ne charge que la journée', async () => {
  const source = await readFile(path.join(root, 'js/modules/accueil.js'), 'utf8');
  assert.match(source, /staffShell\(activeMode/, 'la coquille suit la présentation résolue');
  assert.match(source, /staffContent\(activeMode/, 'le contenu suit la présentation résolue');
  const branche = source.slice(source.indexOf("ctx?.role === 'facturier'"), source.indexOf('const classicPage'));
  assert.match(branche, /user_warehouses/, 'la boutique vient de user_warehouses, comme my_shop()');
  assert.match(branche, /classList\.add\('kp-dashboard-page'\)/, 'le facturier doit utiliser la coquille du tableau de bord');
  assert.match(branche, /classList\.remove\('kp-dashboard-page'\)/, 'la coquille doit être rendue aux autres pages en quittant');  assert.match(branche, /warehouse_id=eq\.\$\{shopId\}/, 'les ventes sont filtrées sur la boutique');
  assert.match(branche, /sales\.warehouse_id=eq\.\$\{shopId\}/, 'les encaissements sont filtrés sur la boutique');
  assert.doesNotMatch(branche, /shopSelectHtml|Toutes les boutiques/, 'aucun sélecteur toutes boutiques');
  assert.doesNotMatch(branche, /staffPeriod|staff-period/, 'aucune période agrégée pour le facturier');
  assert.match(branche, /sold_at=gte\.\$\{day\}&sold_at=lt\.\$\{until\}/, 'les ventes sont bornées à la journée');
  assert.match(branche, /owner-mode/, 'le bouton de présentation doit exister pour le facturier');
  assert.match(branche, /setDashboardMode\(nextDashboardMode\(\), ctx\?\.id\)/, 'le bouton doit changer la présentation');
  assert.match(branche, /staff-refresh/, 'l’actualisation doit être câblée');
  assert.match(branche, /staff-updated/, 'l’heure du dernier calcul doit être mise à jour');
  assert.doesNotMatch(branche, /revenue:|Chiffre d’affaires/, 'le facturier ne reçoit aucun chiffre d’affaires');
});
