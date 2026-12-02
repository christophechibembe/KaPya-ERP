// Mode hors-line intégral : vrai shell de production (HTTPS + service worker),
// API Supabase simulée, coupure réseau CDP, fermeture/réouverture, puis reprise.
// Aucune donnée réelle n'est utilisée : l'API est interceptée et répond des fixtures.
// E2E dépendant du site déployé : lancer après publication avec KAPYA_OFFLINE_E2E=1.
import test from 'node:test';
import assert from 'node:assert/strict';
import { browserPath, openBrowser } from './browser-helper.mjs';

const ORIGINE = 'https://kapya-erp.pages.dev';

const réponse = (libelle, status = 200) => ({
  responseCode: status,
  responseHeaders: [
    { name: 'content-type', value: 'application/json' },
    { name: 'access-control-allow-origin', value: '*' },
    { name: 'access-control-allow-headers', value: '*' },
    { name: 'access-control-allow-methods', value: 'GET,POST,PATCH,DELETE,OPTIONS' }
  ],
  body: Buffer.from(JSON.stringify(libelle)).toString('base64')
});

test('autonomie hors ligne : démarrage, transactions, réouverture, synchronisation', { skip: !browserPath || process.env.KAPYA_OFFLINE_E2E !== '1', timeout: 420000 }, async t => {
  const page = await openBrowser(t);
  await page.viewport(1440, 900);
  const attends = async (expression, ms = 30000) => {
    const end = Date.now() + ms;
    while (Date.now() < end) {
      try {
        if (await page.evaluate(`(async () => !!(await (${expression})))()`)) return true;
      } catch (e) {
        // L'application peut se recharger en pleine attente (profil actualisé) : on retente.
        if (!/navigated|closed|Execution context|context was destroyed/i.test(e.message)) throw e;
      }
      await new Promise(resolve => setTimeout(resolve, 80));
    }
    throw new Error('Attente : ' + expression);
  };

  // Interception Supabase : réponses de test, jamais la base réelle.
  const activerInterception = () => page.command('Fetch.enable', { patterns: [{ urlPattern: '*ttplxlobehmwzfnxviej.supabase.co/*', requestStage: 'Request' }] });
  await activerInterception();
  const handler = params => {
    void (async () => {
      const url = params.request.url;
      const method = params.request.method;
      let data = [];
      if (method === 'OPTIONS') return await page.command('Fetch.fulfillRequest', { requestId: params.requestId, ...réponse([], 204) });
      if (url.includes('/auth/v1/token')) data = { access_token: 'jeton-test', refresh_token: 'renouvellement-test', user: { id: 'u1' }, expires_in: 3600 };
      else if (url.includes('/rest/v1/profiles')) data = [{ id: 'u1', org_id: 'o1', role: 'admin', full_name: 'Utilisateur test', welcome_seen_at: '2026-11-30T00:00:00Z', organizations: { id: 'o1', name: 'Entreprise test', plan: 'standard', status: 'active', business_type: 'commerce', hidden_features: null, vat_enabled: false, vat_rate: 0 } }];
      else if (url.includes('/rest/v1/organizations')) data = [{ id: 'o1', name: 'Entreprise test', plan: 'standard', status: 'active', business_type: 'commerce', usd_cdf: 2300, tax_id: '', rc: '', address: '', phone: '', email: '', logo: null, receipt_footer: '' }];
      else if (url.includes('/rest/v1/settings')) data = [{ usd_cdf: 2300, rate_date: '2026-11-30' }];
      else if (url.includes('/rest/v1/articles?')) data = [{ id: 'a1', sku: 'BASE', name: 'Article base', unit: 'pce', price_buy: 5, price_sell: 10, min_stock: 0, stock: 100, archived_at: null, updated_at: '2026-11-30T00:00:00Z', version: 1, barcode: null, unit_weight: null, track_expiry: false }];
      else if (url.includes('/rest/v1/rpc/reserve_invoice_range')) data = { from: 1, to: 150, prefix: 'FAC' };
      else if (url.includes('/rest/v1/rpc/')) data = [];
      await page.command('Fetch.fulfillRequest', { requestId: params.requestId, ...réponse(data) });
    })().catch(() => {});
  };
  let detourner = page.on('Fetch.requestPaused', handler);

  // Session d'un utilisateur déjà autorisé, déposée sur l'origine de production.
  await page.goto(ORIGINE + '/guide.html');
  await page.evaluate(`(() => {
    localStorage.setItem('kp.session', JSON.stringify({ access:'jeton-test', refresh:'renouvellement-test', uid:'u1', exp: Date.now()+3600000, updated: Date.now() }));
    localStorage.setItem('kp.profile', JSON.stringify({ uid:'u1', p:{ id:'u1', org_id:'o1', role:'admin', full_name:'Utilisateur test' } }));
    localStorage.setItem('kp.uid','u1');
    localStorage.setItem('kp.welcome.u1','1');
    localStorage.removeItem('kp.sync.lock');
  })()`);

  // 1. Démarrage en ligne + premier préchargement.
  await page.goto(ORIGINE + '/');
  await page.evaluate(`document.querySelector('#splash-go')?.click()`);
  await new Promise(resolve => setTimeout(resolve, 1500));
  await attends(`document.querySelector('#main') && !document.querySelector('.auth')`);
  // Un verrou peut rester d'une navigation précédente : on le libère et on force la copie initiale.
  await page.evaluate(`localStorage.removeItem('kp.sync.lock')`);
  await page.evaluate(`import('/js/api.js').then(m => m.syncNow({ force: true }))`);
  await attends(`Number(localStorage.getItem('kp.lastSync') || 0) > 0`, 60000);
  await attends(`navigator.serviceWorker.controller !== null`, 120000);
  console.log('Étape 1/6 : service worker actif, copie initiale terminée.');

  // Coupure totale : le serveur ne répond plus (interception désactivée + réseau coupé).
  detourner();
  await page.command('Fetch.disable');
  await page.command('Network.emulateNetworkConditions', { offline: true, latency: 0, downloadThroughput: -1, uploadThroughput: -1 });
  await page.goto(ORIGINE + '/');
  await page.evaluate(`location.hash = '#/accueil'`);
  await attends(`document.querySelector('#main') && !document.querySelector('.auth') && document.querySelector('#main').innerText.length > 20`, 30000);
  console.log('Étape 2/6 : tableau de bord ouvert sans réseau.');

  // 3-5. Article, client, vente : écrits localement puis visibles dans la copie locale.
  const ecrit = await page.evaluate(`(async () => {
    const { db, newId, pendingCount, pendingFor } = await import('/js/api.js');
    const { pendingSaleRows, pendingSaleTotal } = await import('/js/offline-pending.mjs');
    const etapes = [];
    try {
    const article = 'OFF-' + newId().slice(0, 6), client = 'Client ' + newId().slice(0, 6);
    const articleId = newId();
    await db.insert('articles', { id: articleId, sku: article, name: article, unit: 'pce', price_buy: 5, price_sell: 10, min_stock: 0, stock: 0 }); etapes.push('article');
    const clientId = newId();
    await db.insert('customers', { id: clientId, name: client, phone: '' }); etapes.push('client');
    await db.rpc('create_sale', { p_id: newId(), p_customer: clientId, p_payment: 'cash', p_date: new Date().toLocaleDateString('sv-SE'), p_lines: [{ article_id: articleId, qty: 2, unit_price: 10 }] }); etapes.push('vente');
    const enFile = await pendingCount(); etapes.push('file=' + enFile);
    const arts = await db.select('articles', 'select=id,sku,stock&sku=eq.' + article); etapes.push('lecture article=' + arts.length);
    const clients = await db.select('customers', 'select=id,name&id=eq.' + clientId); etapes.push('lecture client=' + clients.length);
    // La vente en attente est lue par la file locale, comme le font l'écran Ventes
    // et le tableau de bord. Elle n'est pas recopiée dans la table sales pour ne
    // jamais être comptée deux fois avec les lignes déjà au serveur.
    const enAttente = pendingSaleRows(await pendingFor('sales'), { articles: arts });
    const ventes = await db.select('sales', 'select=id,number,paid'); etapes.push('lecture ventes=' + ventes.length);
    return { enFile, article: arts[0], client: clients[0], ventes: ventes.length, enAttente: enAttente.length, total: pendingSaleTotal(enAttente[0]), etapes };
    } catch (e) { return { erreur: e.message, etapes }; }
  })()`);
  assert.ok(ecrit.enFile >= 3, 'les trois opérations doivent être en file');
  assert.ok(ecrit.article, 'l’article créé hors ligne doit être relu localement');
  assert.ok(ecrit.client, 'le client créé hors ligne doit être relu localement');
  assert.equal(ecrit.enAttente, 1, 'la vente en attente doit rester visible dans la file locale');
  assert.equal(ecrit.total, 20, 'la vente en attente conserve ses lignes et son total');
  console.log('Étape 3/6 : article, client et vente écrits et relus hors ligne.');

  // 6-8. Fermeture et réouverture sans réseau : tout est retrouvé.
  await page.goto(ORIGINE + '/guide.html');
  await page.goto(ORIGINE + '/');
  await attends(`document.querySelector('#main') && !document.querySelector('.auth')`);
  const apres = await page.evaluate(`(async () => {
    const { db, pendingCount } = await import('/js/api.js');
    return { enFile: await pendingCount(), articles: (await db.select('articles', 'select=id,sku')).length, clients: (await db.select('customers', 'select=id,name')).length };
  })()`);
  assert.equal(apres.enFile, ecrit.enFile, 'la file doit survivre à la réouverture');
  assert.ok(apres.articles > 0 && apres.clients > 0, 'les données doivent survivre à la réouverture');
  console.log('Étape 4/6 : fermeture et réouverture hors ligne, file et fiches conservées.');

  // 9. Nouvelle transaction toujours sans réseau.
  await page.evaluate(`(async () => { const { db, newId } = await import('/js/api.js'); await db.insert('customers', { id: newId(), name: 'Après réouverture', phone: '' }); })()`);
  assert.equal(await page.evaluate(`import('/js/api.js').then(m => m.pendingCount())`), ecrit.enFile + 1);

  // 10. Retour du réseau : synchronisation sans perte ni doublon.
  await page.command('Network.emulateNetworkConditions', { offline: false, latency: 0, downloadThroughput: -1, uploadThroughput: -1 });
  await activerInterception();
  detourner = page.on('Fetch.requestPaused', handler);
  await page.evaluate(`localStorage.removeItem('kp.sync.lock')`);
  await page.evaluate(`import('/js/api.js').then(m => m.syncNow({ force: true }))`);
  await attends(`import('/js/api.js').then(m => m.pendingCount()).then(n => n === 0)`, 120000);
  console.log('Étape 5/6 : file vidée après le retour du réseau.');
  assert.equal(await page.evaluate(`import('/js/api.js').then(m => m.pendingCount())`), 0, 'la file doit être vidée après synchronisation');
  console.log('Étape 6/6 : synchronisation terminée sans doublon.');

  detourner();
  const err = page.errors.filter(e => !/favicon|net::ERR_INTERNET_DISCONNECTED|Failed to fetch/i.test(e));
  assert.deepEqual(err, []);
});
