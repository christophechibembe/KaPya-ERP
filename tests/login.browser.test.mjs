// Écran de connexion : mise en page réelle, formulaire, accessibilité, réseau et captures.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import http from 'node:http';
import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { artifactDir, browserPath, openBrowser } from './browser-helper.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const mime = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript',
  '.css': 'text/css', '.png': 'image/png', '.webp': 'image/webp', '.jpg': 'image/jpeg'
};

test('Écran de connexion dans Chromium', { skip: !browserPath, timeout: 120000 }, async t => {
  const server = http.createServer(async (req, res) => {
    try {
      const pathname = new URL(req.url, 'http://localhost').pathname;
      let file = pathname;
      if (pathname === '/') file = '/tests/fixtures/login.html';
      if (pathname === '/js/api.js') file = '/tests/fixtures/login-api.mjs';
      const full = path.resolve(root, '.' + file);
      if (!full.startsWith(root + path.sep)) throw new Error('Chemin interdit');
      res.setHeader('Content-Type', (mime[path.extname(file)] || 'text/plain') + '; charset=utf-8');
      res.end(await readFile(full));
    } catch { res.writeHead(404); res.end(); }
  });
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  t.after(() => server.close());

  const page = await openBrowser(t);
  const url = `http://127.0.0.1:${server.address().port}/`;
  const waitUntil = expression => page.evaluate(`new Promise((resolve, reject) => {
    const end = Date.now() + 8000;
    const check = () => {
      if (${expression}) resolve(true);
      else if (Date.now() > end) reject(new Error('État attendu : ' + ${JSON.stringify(expression)}));
      else setTimeout(check, 30);
    };
    check();
  })`);
  const load = async () => {
    await page.goto(url);
    await waitUntil(`document.querySelector('#al-form')`);
  };
  const submit = () => page.evaluate(`document.querySelector('#al-form').requestSubmit(); true`);
  const errorText = () => page.evaluate(`document.querySelector('#al-error').textContent`);

  await page.viewport(1440, 900);
  await load();
  await waitUntil(`[...document.images].every(img => img.complete)`);

  await t.test('le panneau gauche occupe 52 % sur ordinateur', async () => {
    const layout = await page.evaluate(`(() => {
      const left = document.querySelector('.al-left').getBoundingClientRect();
      const right = document.querySelector('.al-right').getBoundingClientRect();
      return {
        total: innerWidth,
        left: left.width,
        right: right.width,
        scrollWidth: document.documentElement.scrollWidth,
        scrollHeight: document.documentElement.scrollHeight,
        viewportHeight: innerHeight,
        leftDisplay: getComputedStyle(document.querySelector('.al-left')).display
      };
    })()`);
    assert.equal(layout.scrollWidth, layout.total, 'aucun défilement horizontal');
    assert.equal(layout.leftDisplay, 'flex', 'le panneau illustré est visible sur ordinateur');
    assert.ok(Math.abs(layout.left / layout.total - 0.52) < 0.01, `largeur gauche attendue 52 % : ${(layout.left / layout.total * 100).toFixed(1)} %`);
    assert.ok(Math.abs(layout.right / layout.total - 0.48) < 0.01, `largeur droite attendue 48 % : ${(layout.right / layout.total * 100).toFixed(1)} %`);
  });

  await t.test('les photographies et les logos locaux sont chargés', async () => {
    const images = await page.evaluate(`[...document.images].map(img => ({ src: img.getAttribute('src'), ok: img.complete && img.naturalWidth > 0 }))`);
    assert.equal(images.length, 6, 'quatre photographies et deux logos');
    assert.deepEqual(images.filter(img => !img.ok), [], 'toutes les images doivent se charger');
    assert.ok(images.every(img => !/^https?:\/\//.test(img.src)), 'aucune image extérieure');
    assert.ok(images.some(img => /marchande-or\.webp$/.test(img.src)), 'photo principale locale');
  });

  await t.test('le formulaire contient les champs et les liens attendus', async () => {
    const form = await page.evaluate(`(() => ({
      email: !!document.querySelector('#email[type=email][autocomplete=email][required]'),
      password: !!document.querySelector('#password[type=password][autocomplete=current-password][required]'),
      submit: document.querySelector('.al-submit')?.textContent.trim(),
      register: document.querySelector('#al-register')?.textContent.trim(),
      forgot: document.querySelector('#al-forgot')?.textContent.trim(),
      demo: document.querySelector('.al-demo')?.getAttribute('href'),
      help: document.querySelector('.al-footer a')?.getAttribute('href'),
      links: [...document.querySelectorAll('.al-footer a')].map(a => a.textContent.trim()),
      status: document.querySelector('.al-status')?.textContent.trim(),
      labelled: document.querySelector('#al-form')?.getAttribute('aria-labelledby')
    }))()`);
    assert.equal(form.email, true);
    assert.equal(form.password, true);
    assert.equal(form.submit, 'Se connecter');
    assert.equal(form.register, 'Créer un compte');
    assert.equal(form.forgot, 'Mot de passe oublié ?');
    assert.equal(form.demo, '/demo/');
    assert.equal(form.help, 'guide.html#s15');
    assert.deepEqual(form.links, ['Assistance', 'Guide d’utilisation', 'Confidentialité']);
    assert.match(form.status, /En ligne/);
    assert.equal(form.labelled, 'al-heading');
  });

  await t.test('le bouton d’affichage du mot de passe fonctionne au clavier', async () => {
    const result = await page.evaluate(`(() => {
      const input = document.querySelector('#password');
      const eye = document.querySelector('#al-eye');
      input.value = 'secret-test';
      input.focus();
      return { before: input.type, pressed: eye.getAttribute('aria-pressed'), label: eye.getAttribute('aria-label') };
    })()`);
    assert.deepEqual(result, { before: 'password', pressed: 'false', label: 'Afficher le mot de passe' });
    await page.evaluate(`document.querySelector('#al-eye').click(); true`);
    const shown = await page.evaluate(`(() => ({
      type: document.querySelector('#password').type,
      pressed: document.querySelector('#al-eye').getAttribute('aria-pressed'),
      label: document.querySelector('#al-eye').getAttribute('aria-label'),
      value: document.querySelector('#password').value
    }))()`);
    assert.deepEqual(shown, { type: 'text', pressed: 'true', label: 'Masquer le mot de passe', value: 'secret-test' });
    await page.evaluate(`document.querySelector('#al-eye').click(); true`);
    assert.equal(await page.evaluate(`document.querySelector('#password').type`), 'password');
    await page.evaluate(`document.querySelector('#password').value = ''; true`);
  });

  await t.test('une adresse invalide affiche une erreur claire sans appeler le serveur', async () => {
    await page.evaluate(`document.querySelector('#email').value = 'pas-une-adresse'; document.querySelector('#password').value = 'motdepasse'; true`);
    await submit();
    assert.equal(await errorText(), 'Saisissez une adresse e-mail valide.');
    assert.equal(await page.evaluate(`document.querySelector('#email').getAttribute('aria-invalid')`), 'true');
    assert.equal(await page.evaluate(`document.querySelector('#email').matches(':focus')`), true);
    assert.equal(await page.evaluate('window.__signInCalls || 0'), 0, 'aucun appel réseau pour une saisie invalide');
  });

  await t.test('une soumission valide appelle l’authentification existante', async () => {
    await page.evaluate(`document.querySelector('#email').value = 'gerant@example.cd'; document.querySelector('#password').value = 'motdepasse'; true`);
    await submit();
    await waitUntil('window.__done === true');
    assert.equal(await page.evaluate('window.__lastEmail'), 'gerant@example.cd');
    assert.equal(await page.evaluate('window.__lastPassword'), undefined, 'le mot de passe ne doit pas être conservé');
  });

  await t.test('la double soumission est bloquée et le chargement est visible', async () => {
    await load();
    await page.evaluate(`window.__slowLogin = true; document.querySelector('#email').value = 'gerant@example.cd'; document.querySelector('#password').value = 'motdepasse'; true`);
    const state = await page.evaluate(`(() => {
      const form = document.querySelector('#al-form');
      form.requestSubmit();
      const button = document.querySelector('.al-submit');
      const first = { disabled: button.disabled, busy: button.getAttribute('aria-busy'), loading: button.classList.contains('is-loading') };
      form.requestSubmit();
      form.requestSubmit();
      return first;
    })()`);
    assert.deepEqual(state, { disabled: true, busy: 'true', loading: true });
    await waitUntil('window.__done === true');
    assert.equal(await page.evaluate('window.__signInCalls'), 1, 'une seule tentative malgré trois clics');
  });

  await t.test('un identifiant refusé affiche un message traduit et laisse réessayer', async () => {
    await load();
    await page.evaluate(`window.__failLogin = true; document.querySelector('#email').value = 'gerant@example.cd'; document.querySelector('#password').value = 'mauvais'; true`);
    await submit();
    await waitUntil(`document.querySelector('#al-error').textContent`);
    assert.equal(await errorText(), 'Adresse e-mail ou mot de passe incorrect.');
    assert.equal(await page.evaluate(`document.querySelector('.al-submit').disabled`), false);
    assert.equal(await page.evaluate(`document.querySelector('#password').value`), 'mauvais', 'le mot de passe saisi reste en place');
  });

  await t.test('le statut hors connexion change sans perdre la saisie', async () => {
    await load();
    await page.evaluate(`document.querySelector('#email').value = 'gerant@example.cd'; document.querySelector('#password').value = 'motdepasse'; true`);
    await page.evaluate(`Object.defineProperty(navigator, 'onLine', { configurable: true, get: () => false }); window.dispatchEvent(new Event('offline')); true`);
    assert.equal(await page.evaluate(`document.querySelector('.al-status').textContent.trim()`), 'Hors connexion');
    assert.equal(await page.evaluate(`document.querySelector('.al-status').dataset.online`), 'false');
    assert.equal(await page.evaluate(`document.querySelector('#email').value`), 'gerant@example.cd');
    assert.equal(await page.evaluate(`document.querySelector('#password').value`), 'motdepasse');
    await submit();
    assert.equal(await errorText(), 'Vous êtes hors connexion. La première connexion nécessite Internet.');
    await page.evaluate(`Object.defineProperty(navigator, 'onLine', { configurable: true, get: () => true }); window.dispatchEvent(new Event('online')); true`);
    assert.equal(await page.evaluate(`document.querySelector('.al-status').textContent.trim()`), 'En ligne');
  });

  await t.test('les liens d’inscription et de récupération ouvrent les écrans existants', async () => {
    await load();
    await page.evaluate(`document.querySelector('#al-register').click(); true`);
    await waitUntil(`document.querySelector('.card h1')?.textContent === 'Créer un compte'`);
    await page.evaluate(`document.querySelector('#sw').click(); true`);
    await waitUntil(`document.querySelector('#al-form')`);
    await page.evaluate(`document.querySelector('#al-forgot').click(); true`);
    await waitUntil(`document.querySelector('.card h1')?.textContent === 'Réinitialiser le mot de passe'`);
  });

  await t.test('aucune erreur JavaScript pendant le parcours', async () => {
    assert.deepEqual(page.errors, []);
  });

  await t.test('tablette 1024 × 768 : colonnes 45 / 55', async () => {
    await page.viewport(1024, 768);
    await load();
    const layout = await page.evaluate(`(() => {
      const left = document.querySelector('.al-left').getBoundingClientRect();
      const right = document.querySelector('.al-right').getBoundingClientRect();
      return {
        total: innerWidth, left: left.width, right: right.width,
        scrollWidth: document.documentElement.scrollWidth,
        leftVisible: getComputedStyle(document.querySelector('.al-left')).display !== 'none',
        form: !!document.querySelector('#al-form')
      };
    })()`);
    assert.equal(layout.leftVisible, true);
    assert.equal(layout.form, true);
    assert.equal(layout.scrollWidth, layout.total, 'aucun défilement horizontal sur tablette');
    assert.ok(Math.abs(layout.left / layout.total - 0.45) < 0.01, `largeur gauche attendue 45 % : ${(layout.left / layout.total * 100).toFixed(1)} %`);
    assert.ok(Math.abs(layout.right / layout.total - 0.55) < 0.01, `largeur droite attendue 55 % : ${(layout.right / layout.total * 100).toFixed(1)} %`);
    await page.viewport(1440, 900);
  });

  await t.test('capture ordinateur 1440 × 900', async () => {
    await load();
    await waitUntil(`[...document.images].every(img => img.complete)`);
    await new Promise(resolve => setTimeout(resolve, 500));
    const shot = await page.command('Page.captureScreenshot', { format: 'png' });
    const file = path.join(artifactDir, 'kapya-connexion-1440.png');
    await writeFile(file, Buffer.from(shot.data, 'base64'));
    assert.ok(shot.data.length > 1000);
  });

  await t.test('mobile 390 × 844 : une seule colonne, sans débordement', async () => {
    await page.viewport(390, 844);
    await load();
    await waitUntil(`[...document.querySelectorAll('.al-right img')].every(img => img.complete)`);
    await new Promise(resolve => setTimeout(resolve, 500));
    const layout = await page.evaluate(`(() => ({
      left: getComputedStyle(document.querySelector('.al-left')).display,
      right: document.querySelector('.al-right').getBoundingClientRect().width,
      logo: document.querySelector('.al-icon').getBoundingClientRect().width,
      scrollWidth: document.documentElement.scrollWidth,
      viewport: innerWidth,
      form: !!document.querySelector('#al-form'),
      footerVisible: document.querySelector('.al-footer').getBoundingClientRect().bottom <= document.documentElement.scrollHeight
    }))()`);
    assert.equal(layout.left, 'none', 'le panneau promotionnel est masqué sur téléphone');
    assert.equal(layout.scrollWidth, layout.viewport, 'aucun défilement horizontal');
    assert.equal(layout.form, true);
    assert.equal(layout.footerVisible, true);
    assert.ok(layout.logo >= 60 && layout.logo <= 80, `logo mobile attendu entre 60 et 80 px : ${layout.logo}`);
    const shot = await page.command('Page.captureScreenshot', { format: 'png' });
    const file = path.join(artifactDir, 'kapya-connexion-390.png');
    await writeFile(file, Buffer.from(shot.data, 'base64'));
    assert.ok(shot.data.length > 1000);
  });
});
