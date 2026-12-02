// Présentation du tableau de bord du facturier (ventes, crédits et encaissements).
// Les trois rendus affichent exactement les mêmes chiffres et les mêmes opérations :
// seul l'habillage change (classique, moderne PC, moderne mobile).
// Aucune requête ni calcul métier ici : l'écran fournit les valeurs déjà calculées.
import { esc, ico } from './ui.js';
import { MODE_LABELS } from './dashboard-modes.js';

const modern = mode => mode === 'modern_pc' || mode === 'modern_mobile';

// Périodes proposées au facturier. Le périmètre reste toujours sa boutique.
export const STAFF_PERIOD_OPTIONS = [
  ['today', 'Aujourd’hui'],
  ['yesterday', 'Hier'],
  ['7', '7 derniers jours'],
  ['30', '30 derniers jours'],
  ['month', 'Ce mois']
];
export const STAFF_PERIOD_LABELS = Object.fromEntries(STAFF_PERIOD_OPTIONS);

const isoDate = date => {
  const d = new Date(date.getTime() - date.getTimezoneOffset() * 60000);
  return d.toISOString().slice(0, 10);
};
const shiftDay = (value, days) => {
  const date = new Date(`${value}T12:00:00`);
  date.setDate(date.getDate() + days);
  return isoDate(date);
};

// Bornes incluses [from, to] d'une période, calculées sur la date locale.
export function staffPeriod(value, today) {
  const day = /^\d{4}-\d{2}-\d{2}$/.test(String(today || '')) ? today : isoDate(new Date());
  const period = STAFF_PERIOD_LABELS[value] ? value : '7';
  let from = day;
  let to = day;
  if (period === 'yesterday') {
    from = shiftDay(day, -1);
    to = from;
  } else if (period === '7') {
    from = shiftDay(day, -6);
  } else if (period === '30') {
    from = shiftDay(day, -29);
  } else if (period === 'month') {
    from = `${day.slice(0, 8)}01`;
  }
  return { period, from, to, label: STAFF_PERIOD_LABELS[period] };
}

function periodSelect(selected = '7') {
  const value = STAFF_PERIOD_LABELS[selected] ? selected : '7';
  return `<select id="staff-period" aria-label="Période">${STAFF_PERIOD_OPTIONS
    .map(([key, label]) => `<option value="${key}"${key === value ? ' selected' : ''}>${esc(label)}</option>`)
    .join('')}</select>`;
}

function shopField(mobile, shopName) {
  const label = shopName ? esc(shopName) : 'Aucune boutique';
  return `<div class="${mobile ? 'mdm-field' : 'mdp-field'}"><span class="${mobile ? 'sr' : ''}">Boutique</span><span class="staff-shop-value" id="staff-shop" title="Votre boutique">${label}</span></div>`;
}

// Coquille de l'écran. Le rendu classique reste strictement inchangé.
export function staffShell(mode, { today, greet = '', modeLabel = '', period = '7', shopName = '' }) {
  const label = modeLabel || MODE_LABELS[mode] || '';
  if (!modern(mode)) return `<div class="page-head owner-head"><div><h1>Activité du jour</h1>${greet}<p class="sub">Ventes cash, ventes à crédit et paiements de crédits reçus.</p></div><label class="owner-filters"><span>Date</span><input type="date" id="staff-day" value="${esc(today)}"></label></div><div id="staff-day-content" aria-live="polite"><div class="card empty">Chargement…</div></div>`;
  const mobile = mode === 'modern_mobile';
  const wrap = mobile ? 'mdm' : 'mdp';
  const header = mobile
    ? `<header class="mdm-header">${greet ? `<p class="mdm-hello">${greet}</p>` : ''}<h1>Tableau de bord</h1><p class="mdm-header-note">Votre activité commerciale : ventes, crédits et encaissements.</p></header>`
    : `<header class="mdp-head"><div class="mdp-title">${greet ? `<p class="mdp-greet">${greet}</p>` : ''}<h1>Tableau de bord</h1><p class="mdp-sub">Votre activité commerciale : ventes, crédits et encaissements.</p></div></header>`;
  const actions = mobile
    ? `<details class="mdm-menu"><summary aria-label="Actions">${ico('dots')}</summary><div class="mdm-menu-body">
        <button id="staff-refresh" type="button">${ico('refresh')}<span>Actualiser</span></button>
        <button id="owner-mode" type="button">Présentation : ${esc(label)}</button>
      </div></details>`
    : `<div class="mdp-actions">
        <button class="ghost" id="staff-refresh" type="button" title="Recharger les chiffres maintenant">${ico('refresh')}<span>Actualiser</span></button>
        <button class="ghost" id="owner-mode" type="button" title="Changer la présentation du tableau de bord">Présentation : ${esc(label)}</button>
      </div>`;
  return `<div class="${wrap} staff-day">${header}
    <div class="${mobile ? 'mdm-filters' : 'mdp-filters'}" role="search" aria-label="Filtres du tableau de bord">
      <label class="${mobile ? 'mdm-field' : 'mdp-field'}"><span class="${mobile ? 'sr' : ''}">Période</span>${periodSelect(period)}</label>
      ${shopField(mobile, shopName)}
      ${actions}
    </div>
    <div id="staff-day-content" class="${mobile ? 'mdm-body' : 'mdp-body'}" aria-live="polite"><div class="card empty">Chargement…</div></div>
  </div>`;
}

const card = (label, value, note, icon, tone) => `<article class="mdp-card mdp-kpi t-${tone}"><div class="mdp-kpi-top"><span class="mdp-ico">${ico(icon)}</span><span class="mdp-kpi-label">${esc(label)}</span></div><b>${value}</b><span class="mdp-kpi-note">${esc(note)}</span></article>`;

// Contenu de la période. Retourne null pour le rendu classique, dont le balisage reste
// dans accueil.js. `rowsHtml` est fourni par l'écran (échappement et tri identiques).
export function staffContent(mode, { periodLabel, rangeLabel, revenue, cash, credit, receipt, collected, counts, rowsHtml }) {
  if (!modern(mode)) return null;
  const mobile = mode === 'modern_mobile';
  const head = `<div class="mdp-card-head"><div><h2>Opérations de la période</h2><p>${esc(rangeLabel)}</p></div></div>`;
  const activity = `<section class="${mobile ? 'mdm-card mdm-activity' : 'mdp-card mdp-activity'}">${head}${rowsHtml}</section>`;
  if (mobile) return `<section class="mdm-hero" aria-label="Chiffre d’affaires">
      <div class="mdm-hero-top"><span>Chiffre d’affaires</span><span class="mdm-hero-ico">${ico('sales')}</span></div>
      <b>${revenue}</b>
      <div class="mdm-hero-foot"><span>${counts.sales} vente(s)</span><span>${esc(periodLabel)}</span></div>
    </section>
    <section class="mdm-kpis" aria-label="Indicateurs de la période">
      ${card('Ventes cash', cash, `${counts.cash} facture(s)`, 'cash', 'green')}
      ${card('Ventes à crédit', credit, `${counts.credit} facture(s)`, 'invoice', 'blue')}
      ${card('Paiements reçus', receipt, `${counts.receipt} versement(s)`, 'coins', 'purple')}
      ${card('Total encaissé', collected, 'Ventes cash + paiements reçus', 'wallet', 'orange')}
    </section>${activity}`;
  return `<p class="owner-period-label">${esc(rangeLabel)}</p>
    <section class="mdp-kpis">
      ${card('Chiffre d’affaires', revenue, `${counts.sales} vente(s)`, 'sales', 'blue')}
      ${card('Ventes cash', cash, `${counts.cash} facture(s)`, 'cash', 'green')}
      ${card('Ventes à crédit', credit, `${counts.credit} facture(s)`, 'invoice', 'blue')}
      ${card('Paiements reçus', receipt, `${counts.receipt} versement(s)`, 'coins', 'purple')}
    </section>${activity}`;
}
