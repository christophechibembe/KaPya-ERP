// Clôture de caisse par boutique. Chaque boutique clôture sa propre caisse chaque jour.
// La clôture globale (toute l'entreprise) reste celle de l'écran principal.
import { db, session } from '../api.js';
import { esc, usdOnly, ico } from '../ui.js';
import { loadShops } from '../shops.js';
import { ownOrgRows } from '../own-org.js';
import { shopCashTotals } from './caisse-metrics.mjs';
import { cashTicketDocument } from './caisse-ticket.mjs';
import { printHtml, companyLogo } from '../print.js';

const ROLES = ['admin', 'manager', 'facturier'];
const canCorrect = role => ['admin', 'manager'].includes(role);
const isoToday = () => {
  const d = new Date();
  d.setMinutes(d.getMinutes() - d.getTimezoneOffset());
  return d.toISOString().slice(0, 10);
};
const fr = value => value ? new Date(`${value}T12:00:00`).toLocaleDateString('fr-FR') : '—';
const amount = value => usdOnly(Number(value || 0));
const number = value => Number(value || 0).toLocaleString('fr-FR', { maximumFractionDigits: 2 });
const dual = (value, rate) => `<span class="cash-dual">${amount(value)}<small>≈ ${Math.round(Number(value || 0) * Number(rate || 0)).toLocaleString('fr-FR')} FC</small></span>`;
const sameMoney = (a, b) => Math.round((Number(a) || 0) * 100) === Math.round((Number(b) || 0) * 100);

export async function renderShopClosures(box, ctx, day) {
  const role = ctx?.role;
  if (!ROLES.includes(role)) { box.innerHTML = ''; return; }
  const businessDay = /^\d{4}-\d{2}-\d{2}$/.test(String(day)) ? day : isoToday();
  const today = isoToday();
  box.innerHTML = '<div class="card empty">Chargement des clôtures par boutique…</div>';
  try {
    let shops = await loadShops();
    if (role === 'facturier') {
      const mine = await db.select('user_warehouses', `select=warehouse_id&user_id=eq.${session().uid}`).catch(() => []);
      const myShop = mine[0]?.warehouse_id;
      shops = shops.filter(shop => shop.id === myShop);
    }
    if (!shops.length) { box.innerHTML = '<div class="card empty">Aucune boutique à clôturer.</div>'; return; }

    const closures = await db.select('cash_closures_shop', `select=warehouse_id,opening_usd,opening_fc,counted_usd,counted_fc,exchange_rate,expected_usd,counted_total_usd,difference_usd,cash_sales,credit_payments,note,closed_at&business_date=eq.${businessDay}`).catch(() => []);
    const items = await Promise.all(shops.map(async shop => {
      const done = closures.find(row => row.warehouse_id === shop.id) || null;
      const [summary, previous, mobile] = await Promise.all([
        db.rpc('cash_close_summary_shop', { p_day: businessDay, p_warehouse: shop.id }).catch(() => null),
        done ? Promise.resolve([]) : db.select('cash_closures_shop', `select=counted_usd,counted_fc,business_date&warehouse_id=eq.${shop.id}&business_date=lt.${businessDay}&order=business_date.desc&limit=1`).catch(() => []),
        db.rpc('mobile_money_total', { p_day: businessDay, p_warehouse: shop.id }).catch(() => null)
      ]);
      return { shop, done, summary, previous: previous[0] || null, mobile };
    }));

    let orgPromise = null;
    const loadOrg = () => orgPromise || (orgPromise = ownOrgRows('name,address,phone,email,tax_id,rc,logo,receipt_footer')
      .then(rows => rows[0] || {}).catch(() => ({})));

    async function printShopClosure(data) {
      const org = await loadOrg();
      const details = [org.address, org.phone && `Tél. : ${org.phone}`, org.email && `E-mail : ${org.email}`, org.tax_id && `NIF : ${org.tax_id}`, org.rc && `RC : ${org.rc}`]
        .filter(Boolean).map(esc).join(' · ');
      const article = `<article class="classic-cash-report paper-80"><header><img class="plogo" src="${esc(companyLogo(org.logo))}" alt="Logo"><b>${esc(org.name || 'KaPya ERP')}</b><p>Récapitulatif de caisse boutique</p>${details ? `<p>${details}</p>` : ''}</header>
        <h1>Clôture de caisse — ${esc(data.shop.name)}</h1><p class="classic-date">Date : <b>${fr(businessDay)}</b></p>
        <table><thead><tr><th>Désignation</th><th class="r">Montant</th></tr></thead><tbody>
        <tr><td>Ventes au comptant</td><td class="r">${amount(data.cashSales)}</td></tr>
        <tr><td>Paiements de crédits reçus</td><td class="r">${amount(data.creditPayments)}</td></tr>
        <tr><td>Total encaissé</td><td class="r">${amount(data.cashIn)}</td></tr>
        <tr><td>Fonds initial USD</td><td class="r">${amount(data.openingUsd)}</td></tr>
        <tr><td>Fonds initial FC</td><td class="r">${number(data.openingFc)} FC</td></tr>
        <tr class="classic-total"><th>Montant attendu</th><th class="r">${amount(data.expected)}<br>${Math.round(data.expected * data.rate).toLocaleString('fr-FR')} FC</th></tr>
        <tr><td>Montant compté USD</td><td class="r">${amount(data.countedUsd)}</td></tr>
        <tr><td>Montant compté FC</td><td class="r">${number(data.countedFc)} FC</td></tr>
        <tr class="classic-total"><th>Écart</th><th class="r">${data.difference > 0 ? '+' : ''}${amount(data.difference)}<br>${data.difference > 0 ? '+' : ''}${Math.round(data.difference * data.rate).toLocaleString('fr-FR')} FC</th></tr>
        ${data.mobile != null ? `<tr><td>Mobile money (hors caisse)</td><td class="r">${amount(data.mobile)}</td></tr>` : ''}
        </tbody></table><p>Montants convertis au taux appliqué de 1 $ = ${number(data.rate)} FC.</p>
        ${data.note ? `<p>Note : ${esc(data.note)}</p>` : ''}<footer>Clôture de caisse boutique · KaPya Digital</footer></article>`;
      printHtml(cashTicketDocument(article));
    }

    function cardHtml(item) {
      const { shop, done, summary, previous, mobile } = item;
      const rate = Number(done?.exchange_rate || summary?.exchange_rate || 0);
      const cashSales = Number(done?.cash_sales ?? summary?.cash_sales ?? 0);
      const creditPayments = Number(done?.credit_payments ?? summary?.credit_payments ?? 0);
      const cashIn = Number(summary?.cash_in ?? (cashSales + creditPayments));
      const openingUsd = Number(done?.opening_usd ?? previous?.counted_usd ?? 0);
      const openingFc = Number(done?.opening_fc ?? previous?.counted_fc ?? 0);
      const countedUsd = done ? Number(done.counted_usd) : '';
      const countedFc = done ? Number(done.counted_fc) : '';
      const base = shopCashTotals({ openingUsd, openingFc, countedUsd: done?.counted_usd, countedFc: done?.counted_fc, cashIn, rate });
      const expected = done ? Number(done.expected_usd || base.expected) : base.expected;
      const countedTotal = done ? Number(done.counted_total_usd || base.counted) : base.counted;
      const difference = done ? Number(done.difference_usd || base.difference) : base.difference;
      const editable = ROLES.includes(role) && businessDay === today && (!done || canCorrect(role));
      const changed = done && summary && (!sameMoney(summary.cash_sales, done.cash_sales) || !sameMoney(summary.credit_payments, done.credit_payments));
      const closedAt = done?.closed_at ? new Date(done.closed_at).toLocaleString('fr-FR') : '—';
      const previousHint = !done && previous
        ? `<p class="cash-previous-hint">Fonds initial proposé depuis la clôture du ${fr(previous.business_date)}. Vous pouvez le corriger.</p>`
        : !done ? '<p class="cash-previous-hint">Aucune clôture précédente trouvée : vérifiez les fonds initiaux avant de compter.</p>' : '';
      const banner = done
        ? `<div class="cash-closed-banner">${ico('check')} <span>Boutique clôturée le ${closedAt}</span></div>${changed ? '<div class="cash-changed-banner">De nouveaux encaissements ont été enregistrés après cette clôture. Demandez au gérant ou au responsable de la corriger.</div>' : ''}`
        : '<div class="cash-open-banner">Journée non clôturée</div>';
      const rateNotice = rate > 0 ? '' : '<div class="cash-rate-notice">Le taux du jour est absent. Renseignez-le dans Paramètres avant de clôturer.</div>';
      const mobileLine = mobile != null ? `<p class="shop-close-flow"><span>Mobile money : <b>${amount(mobile)}</b> (hors caisse, à vérifier sur le téléphone)</span></p>` : '';

      const form = `<form data-shop-close="${esc(shop.id)}" class="cash-form">
        <div class="cash-form-row"><div><label for="shop-open-usd-${esc(shop.id)}">Fonds initial en USD</label><input id="shop-open-usd-${esc(shop.id)}" name="opening_usd" type="number" min="0" step="0.01" inputmode="decimal" value="${esc(openingUsd)}" required></div><div><label for="shop-open-fc-${esc(shop.id)}">Fonds initial en FC</label><input id="shop-open-fc-${esc(shop.id)}" name="opening_fc" type="number" min="0" step="1" inputmode="decimal" value="${esc(openingFc)}" required></div></div>
        <div class="cash-form-row"><div><label for="shop-count-usd-${esc(shop.id)}">Montant compté en USD</label><input id="shop-count-usd-${esc(shop.id)}" name="counted_usd" type="number" min="0" step="0.01" inputmode="decimal" value="${esc(countedUsd)}" placeholder="0,00" required></div><div><label for="shop-count-fc-${esc(shop.id)}">Montant compté en FC</label><input id="shop-count-fc-${esc(shop.id)}" name="counted_fc" type="number" min="0" step="1" inputmode="decimal" value="${esc(countedFc)}" placeholder="0" required></div></div>
        <label for="shop-note-${esc(shop.id)}">Note sur l’écart ou la journée <span class="muted">(obligatoire si l’écart dépasse 1 $)</span></label><textarea id="shop-note-${esc(shop.id)}" name="note" maxlength="500" rows="3" placeholder="Ex. différence vérifiée, dépense non encore enregistrée…">${esc(done?.note || '')}</textarea>
        <div class="cash-live-total" data-shop-live aria-live="polite"></div><p class="err" data-shop-error role="alert"></p>
        <div class="acts cash-actions"><span class="cash-print-format muted">Impression : ticket 80 mm</span><button class="ghost" type="button" data-shop-print>Imprimer</button><button class="btn" type="submit">${done ? 'Enregistrer la correction' : 'Clôturer la journée'}</button></div><p class="cash-print-hint">Dans la fenêtre d’impression, choisissez votre imprimante de tickets 80 mm.</p>
      </form>`;

      const readonly = done ? `<div class="cash-readonly"><div>
          <p><b>Montant attendu :</b> ${dual(expected, rate)} · <b>Compté :</b> ${dual(countedTotal, rate)}</p>
          <p><b>Écart :</b> <b class="${difference < -.005 ? 'negative' : difference > .005 ? 'positive' : ''}">${difference > 0 ? '+' : ''}${amount(difference)}</b></p>
          <p>${esc(done.note || 'Aucune note ajoutée.')}</p>
        </div><div><span class="cash-print-format muted">Impression : ticket 80 mm</span><button class="ghost" type="button" data-shop-print>Imprimer la clôture</button><p class="cash-print-hint">Dans la fenêtre d’impression, choisissez votre imprimante de tickets 80 mm.</p></div></div>`
        : `<p class="muted">${businessDay === today ? 'La saisie est réservée au gérant, au responsable et au facturier.' : 'La clôture peut être enregistrée uniquement pour la journée en cours.'} Aucune clôture n’est disponible à cette date.</p>`;

      return `<section class="shop-close" data-shop-block="${esc(shop.id)}">
        <section class="cash-summary-grid">
          <article class="card cash-flow-card"><span>Encaissements boutique</span><b>${dual(cashIn, rate)}</b><small>Ventes comptant ${amount(cashSales)} · Crédits ${amount(creditPayments)}</small></article>
          <article class="card cash-flow-card"><span>Fonds initial</span><b>${dual(openingUsd + (rate > 0 ? openingFc / rate : 0), rate)}</b><small>USD ${amount(openingUsd)} · FC ${number(openingFc)}</small></article>
          <article class="card cash-flow-card cash-expected-card"><span>Montant attendu</span><b data-shop-expected>${dual(expected, rate)}</b><small>Fonds initial + encaissements du jour</small></article>
        </section>
        ${banner}${rateNotice}
        <article class="card cash-close-card">
          <div class="sec-head"><div><h2>${done ? 'Détail de la clôture' : 'Compter la caisse'} — ${esc(shop.name)}</h2><p class="muted">Saisissez les billets et pièces en USD et en francs congolais.</p></div><span class="cash-rate">1 $ = ${number(rate)} FC</span></div>
          ${mobileLine}
          ${editable ? form : readonly}
        </article>
        ${previousHint}
      </section>`;
    }

    const intro = role === 'facturier'
      ? '<section class="shop-closures-head"><h2>Ma caisse</h2><p class="muted">Comptez les billets et les pièces, puis clôturez votre boutique.</p></section>'
      : '<section class="shop-closures-head"><h2>Clôture par boutique</h2><p class="muted">Chaque boutique clôture sa caisse. La clôture globale est la somme des boutiques, plus les acomptes, dépenses et paiements fournisseurs de l’entreprise.</p></section>';
    box.innerHTML = `${intro}${items.map(cardHtml).join('')}`;

    box.querySelectorAll('[data-shop-block]').forEach(block => {
      const item = items.find(entry => entry.shop.id === block.dataset.shopBlock);
      if (!item) return;
      const form = block.querySelector('form[data-shop-close]');
      if (!form) {
        block.querySelector('[data-shop-print]')?.addEventListener('click', () => {
          const done = item.done;
          printShopClosure({
            shop: item.shop,
            rate: Number(done.exchange_rate || 0),
            cashSales: Number(done.cash_sales || 0),
            creditPayments: Number(done.credit_payments || 0),
            cashIn: Number(done.cash_sales || 0) + Number(done.credit_payments || 0),
            openingUsd: Number(done.opening_usd || 0),
            openingFc: Number(done.opening_fc || 0),
            countedUsd: Number(done.counted_usd || 0),
            countedFc: Number(done.counted_fc || 0),
            expected: Number(done.expected_usd || 0),
            counted: Number(done.counted_total_usd || 0),
            difference: Number(done.difference_usd || 0),
            note: done.note || '',
            mobile: item.mobile
          });
        });
        return;
      }

      const rate = Number(item.done?.exchange_rate || item.summary?.exchange_rate || 0);
      const cashIn = Number(item.summary?.cash_in ?? (Number(item.done?.cash_sales || 0) + Number(item.done?.credit_payments || 0)));
      const expectedCard = block.querySelector('[data-shop-expected]');
      const live = block.querySelector('[data-shop-live]');
      const totalsNow = () => {
        const f = new FormData(form);
        return shopCashTotals({
          openingUsd: f.get('opening_usd'), openingFc: f.get('opening_fc'),
          countedUsd: f.get('counted_usd'), countedFc: f.get('counted_fc'),
          cashIn, rate
        });
      };
      const compute = () => {
        const totals = totalsNow();
        if (expectedCard) expectedCard.innerHTML = dual(totals.expected, rate);
        live.innerHTML = `<span>Attendu : <b>${dual(totals.expected, rate)}</b></span><span>Compté : <b>${dual(totals.counted, rate)}</b></span><span class="${totals.difference < -.005 ? 'negative' : totals.difference > .005 ? 'positive' : ''}">Écart : <b>${totals.difference > 0.005 ? '+' : ''}${dual(totals.difference, rate)}</b></span>`;
      };
      form.querySelectorAll('input').forEach(input => input.addEventListener('input', compute));
      compute();

      block.querySelector('[data-shop-print]')?.addEventListener('click', () => {
        const f = new FormData(form);
        const totals = totalsNow();
        printShopClosure({
          shop: item.shop, rate, cashIn,
          cashSales: Number(item.summary?.cash_sales ?? item.done?.cash_sales ?? 0),
          creditPayments: Number(item.summary?.credit_payments ?? item.done?.credit_payments ?? 0),
          openingUsd: Number(f.get('opening_usd') || 0),
          openingFc: Number(f.get('opening_fc') || 0),
          countedUsd: Number(f.get('counted_usd') || 0),
          countedFc: Number(f.get('counted_fc') || 0),
          expected: totals.expected, counted: totals.counted, difference: totals.difference,
          note: String(f.get('note') || '').trim(), mobile: item.mobile
        });
      });

      form.addEventListener('submit', async event => {
        event.preventDefault();
        const button = form.querySelector('[type=submit]');
        const errorBox = form.querySelector('[data-shop-error]');
        button.disabled = true;
        errorBox.textContent = '';
        try {
          const f = new FormData(form);
          const totals = totalsNow();
          const note = String(f.get('note') || '').trim();
          // Un écart important doit être expliqué avant d'être enregistré.
          if (Math.abs(totals.difference) > 1 && !note) {
            errorBox.textContent = 'Écart supérieur à 1 $ : expliquez la différence dans la note avant de clôturer.';
            button.disabled = false;
            return;
          }
          await db.rpc('save_shop_closure', {
            p_day: businessDay, p_warehouse: item.shop.id,
            p_open_usd: Number(f.get('opening_usd') || 0), p_open_fc: Number(f.get('opening_fc') || 0),
            p_count_usd: Number(f.get('counted_usd') || 0), p_count_fc: Number(f.get('counted_fc') || 0),
            p_note: note
          });
          await renderShopClosures(box, ctx, businessDay);
        } catch (error) {
          errorBox.textContent = error.message || 'La clôture n’a pas pu être enregistrée.';
          button.disabled = false;
        }
      });
    });
  } catch (error) {
    box.innerHTML = `<div class="card"><p class="err">Clôture par boutique indisponible : ${esc(error.message || 'erreur')}.</p></div>`;
  }
}
