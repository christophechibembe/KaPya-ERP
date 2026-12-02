// Présentation du tableau de bord du facturier : uniquement les ventes du jour
// (cash, crédit, paiements reçus) de sa boutique. Aucun chiffre d'affaires,
// aucun bénéfice, aucune autre boutique.
// Les trois rendus affichent exactement les mêmes chiffres et les mêmes opérations :
// seul l'habillage change (classique, moderne PC, moderne mobile).
// Aucune requête ni calcul métier ici : l'écran fournit les valeurs déjà calculées.
import { esc, ico } from './ui.js';
import { MODE_LABELS } from './dashboard-modes.js';

const modern = mode => mode === 'modern_pc' || mode === 'modern_mobile';

const initials = name => {
  const parts = String(name || 'KaPya').trim().split(/\s+/).filter(Boolean);
  return (parts.map(part => part[0]).join('').slice(0, 2) || 'KP').toLocaleUpperCase('fr');
};

function shopField(mobile, shopName) {
  const label = shopName ? esc(shopName) : 'Aucune boutique';
  return `<div class="${mobile ? 'mdm-field' : 'mdp-field'}"><span class="${mobile ? 'sr' : ''}">Boutique</span><span class="staff-shop-value" id="staff-shop" title="Votre boutique">${label}</span></div>`;
}

function dayField(mobile, today) {
  return `<label class="${mobile ? 'mdm-field' : 'mdp-field'}"><span class="${mobile ? 'sr' : ''}">Date</span><input type="date" id="staff-day" value="${esc(today)}"></label>`;
}

// Coquille de l'écran. Le rendu classique reste strictement inchangé.
export function staffShell(mode, { today, greet = '', userName = '', modeLabel = '', shopName = '' }) {
  const label = modeLabel || MODE_LABELS[mode] || '';
  if (!modern(mode)) return `<div class="page-head owner-head"><div><h1>Activité du jour</h1>${greet}<p class="sub">Ventes cash, ventes à crédit et paiements de crédits reçus.</p></div><label class="owner-filters"><span>Date</span><input type="date" id="staff-day" value="${esc(today)}"></label></div><div id="staff-day-content" aria-live="polite"><div class="card empty">Chargement…</div></div>`;
  const mobile = mode === 'modern_mobile';
  const wrap = mobile ? 'mdm' : 'mdp';
  const first = String(userName || '').trim().split(/\s+/)[0] || '';
  const header = mobile
    ? `<header class="mdm-header">
      <div class="mdm-bar">
        <div class="mdm-brand"><img src="assets/logo-k.png" alt="" width="28" height="32"><span><b>KaPya</b><small>ERP</small></span></div>
        <div class="mdm-bar-actions">
          <a class="mdm-iconbtn" href="#/alertes" aria-label="Alertes et rappels">${ico('bell')}</a>
          <a class="mdm-avatar" href="#/parametres" aria-label="Paramètres">${esc(initials(userName))}</a>
        </div>
      </div>
      <p class="mdm-hello">${esc(first ? `Bonjour, ${first}` : 'Bonjour,')}</p>
      <h1>Tableau de bord</h1>
      <p class="mdm-header-note">Vue de votre activité du jour</p>
    </header>`
    : `<header class="mdp-head"><div class="mdp-title">${greet ? `<p class="mdp-greet">${greet}</p>` : ''}<h1>Tableau de bord</h1><p class="mdp-sub">Vue de votre activité du jour</p></div></header>`;
  const actions = mobile
    ? `<details class="mdm-menu"><summary aria-label="Actions">${ico('dots')}</summary><div class="mdm-menu-body">
        <button id="staff-refresh" type="button">${ico('refresh')}<span>Actualiser</span></button>
        <button id="owner-mode" type="button">Présentation : ${esc(label)}</button>
      </div></details>`
    : `<div class="mdp-actions">
        <button class="ghost" id="staff-refresh" type="button" title="Recharger les chiffres maintenant">${ico('refresh')}<span>Actualiser</span></button>
        <button class="ghost" id="owner-mode" type="button" title="Changer la présentation du tableau de bord">Présentation : ${esc(label)}</button>
      </div>`;
  const toolbar = mobile
    ? `<div class="mdm-toolbar">
      <a class="mdm-new-sale" href="#/vente">${ico('plus')}<span>Nouvelle vente</span></a>
      <p class="muted owner-updated" id="staff-updated" aria-live="polite">Chiffres à jour · …</p>
    </div>`
    : '';
  return `<div class="${wrap} staff-day">${header}
    <div class="${mobile ? 'mdm-filters' : 'mdp-filters'}" role="search" aria-label="Filtres du tableau de bord">
      ${dayField(mobile, today)}
      ${shopField(mobile, shopName)}
      ${actions}
    </div>
    ${toolbar}
    <div id="staff-day-content" class="${mobile ? 'mdm-body' : 'mdp-body'}" aria-live="polite"><div class="card empty">Chargement…</div></div>
  </div>`;
}

const card = (label, value, note, icon, tone) => `<article class="mdp-card mdp-kpi t-${tone}"><div class="mdp-kpi-top"><span class="mdp-ico">${ico(icon)}</span><span class="mdp-kpi-label">${esc(label)}</span></div><b>${value}</b><span class="mdp-kpi-note">${esc(note)}</span></article>`;

// Contenu de la journée. Retourne null pour le rendu classique, dont le balisage
// reste dans accueil.js. `rowsHtml` est fourni par l'écran (échappement et tri identiques).
export function staffContent(mode, { dayLabel, dayShort, sales, cash, credit, receipt, collected, counts, rowsHtml }) {
  if (!modern(mode)) return null;
  const mobile = mode === 'modern_mobile';
  const head = `<div class="mdp-card-head"><div><h2>Opérations du jour</h2><p>${esc(dayLabel)}</p></div></div>`;
  const activity = `<section class="${mobile ? 'mdm-card mdm-activity' : 'mdp-card mdp-activity'}">${head}${rowsHtml}</section>`;
  const kpis = `<section class="${mobile ? 'mdm-kpis' : 'mdp-kpis'}" aria-label="Ventes du jour">
      ${card('Ventes cash', cash, `${counts.cash} facture(s)`, 'cash', 'green')}
      ${card('Ventes à crédit', credit, `${counts.credit} facture(s)`, 'invoice', 'blue')}
      ${card('Paiements reçus', receipt, `${counts.receipt} versement(s)`, 'coins', 'purple')}
      ${card('Total encaissé', collected, 'Ventes cash + paiements reçus', 'wallet', 'orange')}
    </section>`;
  if (!mobile) return `<p class="owner-period-label">${esc(dayLabel)}</p>${kpis}${activity}`;
  const hero = `<section class="mdm-hero" aria-label="Ventes du jour">
      <div class="mdm-hero-top"><span>Ventes du jour</span><span class="mdm-hero-ico">${ico('sales')}</span></div>
      <b>${sales}</b>
      <div class="mdm-hero-foot"><span>${counts.sales} vente(s)</span><span>${esc(dayShort)}</span></div>
    </section>`;
  return `${hero}${kpis}${activity}`;
}
