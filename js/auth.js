import { signIn, signUp, signOut, db, sendPasswordReset, setNewPassword, mfaStatus, mfaVerify } from './api.js';
import { esc } from './ui.js';

function card(root, title, fields, cta, onSubmit, extra = '') {
  const logo = document.documentElement.dataset.theme === 'dark' ? 'assets/logo-dark.png' : 'assets/logo.png';
  root.innerHTML = `<div class="auth"><form class="card" novalidate><img class="auth-logo" src="${logo}" alt="KaPya ERP" width="260"><h1>${title}</h1>
    ${fields.map(([id, label, type, ac]) => `<label for="${id}">${label}</label><input id="${id}" name="${id}" type="${type}" autocomplete="${ac}" required>`).join('')}
    <p class="err" role="alert" aria-live="assertive"></p>
    <button class="btn" type="submit">${cta}</button>${extra}<p class="auth-legal"><a href="guide.html">Guide d'utilisation</a> · <a href="confidentialite.html">Confidentialité et conditions</a></p></form></div>`;
  const f = root.querySelector('form'), err = f.querySelector('.err'), b = f.querySelector('button');
  f.addEventListener('submit', async e => {
    e.preventDefault(); err.textContent = '';
    const v = Object.fromEntries(new FormData(f));
    if (Object.values(v).some(x => !String(x).trim())) { err.textContent = 'Renseignez tous les champs.'; return; }
    b.disabled = true;
    try { await onSubmit(v); } catch (x) { err.textContent = x.message; b.disabled = false; }
  });
  f.querySelector('input').focus();
}

import { weakPasswordReason } from './password.js';

// Messages de connexion : on ne montre jamais le texte technique renvoyé par le serveur.
const LOGIN_ERRORS = [
  [/invalid login credentials|invalid_grant|invalid password/i, 'Adresse e-mail ou mot de passe incorrect.'],
  [/email not confirmed/i, 'Confirmez votre adresse e-mail grâce au lien reçu, puis réessayez.'],
  [/too many requests|rate limit|over_email_send_rate_limit/i, 'Trop de tentatives. Patientez quelques minutes avant de réessayer.'],
  [/user not found/i, 'Aucun compte ne correspond à cette adresse e-mail.'],
  [/failed to fetch|networkerror|load failed|network request failed|délai d[ée]passé|timeout/i, 'Connexion au serveur impossible. Vérifiez votre connexion Internet, puis réessayez.']
];

function loginError(e) {
  const raw = String(e?.message || '');
  const known = LOGIN_ERRORS.find(([pattern]) => pattern.test(raw));
  if (known) return known[1];
  if (typeof navigator !== 'undefined' && !navigator.onLine) {
    return 'Vous êtes hors connexion. La première connexion nécessite Internet.';
  }
  return 'Connexion impossible pour le moment. Vérifiez vos informations, puis réessayez.';
}

const EYE_OPEN = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12Z"/><circle cx="12" cy="12" r="3.2"/></svg>';
const EYE_OFF = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 3l18 18"/><path d="M10.6 6.1A9.8 9.8 0 0 1 12 6c6 0 9.5 6 9.5 6a15.6 15.6 0 0 1-3.1 3.8"/><path d="M6.4 6.5A15.2 15.2 0 0 0 2.5 12S6 18 12 18a9.9 9.9 0 0 0 4.4-1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg>';

// Écran de connexion validé (maquette du 2 décembre 2026) : panneau gauche illustré,
// formulaire moderne à droite. Les autres étapes d'authentification gardent la carte simple.
function renderLogin(root, done) {
  root.innerHTML = `<div class="auth auth-login">
  <section class="al-left" aria-label="KaPya ERP, gérez mieux et vendez plus">
    <div class="al-deco" aria-hidden="true"></div>
    <div class="al-left-inner">
      <div class="al-brand"><img class="al-brand-logo" src="assets/login/logo-kapya-white.png" alt="KaPya ERP" width="240" height="79"></div>
      <div class="al-copy">
        <h1 class="al-title">Gérez mieux.<br><span class="al-accent">Vendez plus.</span></h1>
        <p class="al-lead">Votre commerce, même sans Internet.</p>
        <p class="al-offline"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 2l20 20"/><path d="M8.5 8.6A10.9 10.9 0 0 1 12 8c5.2 0 8.5 4 8.5 4a15.6 15.6 0 0 1-2.3 2.6"/><path d="M5.2 5.3A15.7 15.7 0 0 0 3.5 12S6.8 16 12 16c1 0 1.9-.1 2.7-.4"/><circle cx="12" cy="19" r="1"/></svg><span>Mode hors connexion</span></p>
      </div>
      <div class="al-visual" aria-hidden="false">
        <figure class="al-photo al-photo-hardware">
          <img src="assets/login/quincaillerie.webp" alt="Gestion du stock dans une quincaillerie" width="548" height="420" loading="lazy" decoding="async">
        </figure>
        <figure class="al-photo al-photo-shop">
          <img src="assets/login/boutique-mode.webp" alt="Deux commerçantes dans une boutique de mode" width="548" height="420" loading="lazy" decoding="async">
        </figure>
        <figure class="al-photo al-photo-supermarket">
          <img src="assets/login/supermarche.webp" alt="Encaissement et lecture des codes-barres dans un supermarché" width="548" height="420" loading="lazy" decoding="async">
        </figure>
        <figure class="al-photo al-photo-main">
          <img src="assets/login/marchande-or.webp" alt="Commerçante en tenue dorée utilisant KaPya sur son téléphone" width="700" height="700" fetchpriority="high" decoding="async">
        </figure>
      </div>
    </div>
  </section>
  <section class="al-right" aria-labelledby="al-heading">
    <p class="al-status" role="status" aria-live="polite" data-online="true"><span class="al-dot" aria-hidden="true"></span><span class="al-status-text">En ligne</span></p>
    <div class="al-form-panel">
      <img class="al-icon" src="assets/login/logo-k.png" alt="KaPya ERP" width="76" height="84">
      <h2 class="al-heading" id="al-heading">Se connecter à KaPya</h2>
      <p class="al-sub">Accédez à votre espace de gestion.</p>
      <form class="al-form" id="al-form" novalidate aria-labelledby="al-heading">
        <div class="al-field">
          <label for="email">Adresse e-mail</label>
          <input id="email" name="email" type="email" placeholder="Votre adresse e-mail" autocomplete="email" inputmode="email" autocapitalize="none" spellcheck="false" aria-describedby="al-error" required>
        </div>
        <div class="al-field">
          <label for="password">Mot de passe</label>
          <div class="al-password">
            <input id="password" name="password" type="password" placeholder="Votre mot de passe" autocomplete="current-password" aria-describedby="al-error" required>
            <button class="al-eye" id="al-eye" type="button" aria-label="Afficher le mot de passe" aria-pressed="false" aria-controls="password">${EYE_OPEN}</button>
          </div>
        </div>
        <p class="al-error" id="al-error" role="alert" aria-live="assertive"></p>
        <button class="al-submit" type="submit"><span class="al-spinner" aria-hidden="true"></span><span class="al-submit-label">Se connecter</span></button>
        <a class="al-forgot" href="#" id="al-forgot">Mot de passe oublié ?</a>
      </form>
      <div class="al-divider" aria-hidden="true"></div>
      <button class="al-btn-outline" id="al-register" type="button">Créer un compte</button>
      <a class="al-demo" href="/demo/">Essayer la démo sans inscription</a>
      <footer class="al-footer">
        <span>© KaPya Digital</span>
        <div class="al-footer-links" role="navigation" aria-label="Liens utiles">
          <a href="guide.html#s15">Assistance</a>
          <span aria-hidden="true">·</span>
          <a href="guide.html">Guide d’utilisation</a>
          <span aria-hidden="true">·</span>
          <a href="confidentialite.html">Confidentialité</a>
        </div>
      </footer>
    </div>
  </section>
</div>`;

  const form = root.querySelector('#al-form');
  const email = root.querySelector('#email');
  const password = root.querySelector('#password');
  const error = root.querySelector('#al-error');
  const submit = root.querySelector('.al-submit');
  const label = root.querySelector('.al-submit-label');
  const eye = root.querySelector('#al-eye');
  const status = root.querySelector('.al-status');
  const statusText = root.querySelector('.al-status-text');

  const userValid = () => {
    if (!email.value.trim()) { fail(email, 'Renseignez votre adresse e-mail.'); return false; }
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.value.trim())) { fail(email, 'Saisissez une adresse e-mail valide.'); return false; }
    if (!password.value) { fail(password, 'Renseignez votre mot de passe.'); return false; }
    return true;
  };

  const fail = (field, message) => {
    error.textContent = message;
    field.setAttribute('aria-invalid', 'true');
    field.focus();
  };

  const loading = on => {
    submit.disabled = on;
    submit.classList.toggle('is-loading', on);
    submit.setAttribute('aria-busy', String(on));
    label.textContent = on ? 'Connexion…' : 'Se connecter';
  };

  // Statut réseau : on met à jour l'indicateur sans jamais reconstruire le formulaire,
  // pour conserver l'adresse et le mot de passe déjà saisis.
  const controller = new AbortController();
  const showNetwork = () => {
    if (!root.contains(status)) { controller.abort(); return; }
    const online = navigator.onLine;
    status.dataset.online = String(online);
    statusText.textContent = online ? 'En ligne' : 'Hors connexion';
  };
  showNetwork();
  addEventListener('online', showNetwork, { signal: controller.signal });
  addEventListener('offline', showNetwork, { signal: controller.signal });

  [email, password].forEach(field => {
    field.addEventListener('input', () => {
      field.removeAttribute('aria-invalid');
      if (error.textContent) error.textContent = '';
    });
  });

  eye.addEventListener('click', () => {
    const show = password.type === 'password';
    password.type = show ? 'text' : 'password';
    eye.setAttribute('aria-pressed', String(show));
    eye.setAttribute('aria-label', show ? 'Masquer le mot de passe' : 'Afficher le mot de passe');
    eye.innerHTML = show ? EYE_OFF : EYE_OPEN;
    password.focus({ preventScroll: true });
  });

  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (submit.disabled) return;
    error.textContent = '';
    email.removeAttribute('aria-invalid');
    password.removeAttribute('aria-invalid');
    if (!userValid()) return;
    if (!navigator.onLine) {
      error.textContent = 'Vous êtes hors connexion. La première connexion nécessite Internet.';
      return;
    }
    loading(true);
    try {
      await signIn(email.value.trim(), password.value);
      const st = await mfaStatus().catch(() => ({ needs: false }));
      if (st.needs) return renderMfa(root, done, st.factorId);
      done();
    } catch (x) {
      error.textContent = loginError(x);
      loading(false);
      submit.focus({ preventScroll: true });
    }
  });

  root.querySelector('#al-register').addEventListener('click', () => { controller.abort(); renderAuth(root, done, 'up'); });
  root.querySelector('#al-forgot').addEventListener('click', event => { event.preventDefault(); controller.abort(); renderReset(root, done); });
  email.focus({ preventScroll: true });
}

export function renderAuth(root, done, mode = 'in') {
  if (mode === 'in') return renderLogin(root, done);
  const swap = mode === 'in'
    ? `<p>Pas de compte ? <a href="#" id="sw">Créer un compte</a></p><p><a href="#" id="forgot">Mot de passe oublié ?</a></p>` : `<p>Déjà inscrit ? <a href="#" id="sw">Se connecter</a></p>`;
  card(root, mode === 'in' ? 'Se connecter' : 'Créer un compte',
    [['email', 'Adresse e-mail', 'email', 'email'], ['password', 'Mot de passe (8 caractères minimum)', 'password', mode === 'in' ? 'current-password' : 'new-password']],
    mode === 'in' ? 'Se connecter' : 'Créer le compte',
    async v => {
      if (mode === 'in') { await signIn(v.email, v.password); const st = await mfaStatus().catch(() => ({ needs: false })); if (st.needs) return renderMfa(root, done, st.factorId); return done(); }
      const weak = weakPasswordReason(v.password, v.email);
  if (weak) throw new Error(weak);
      const r = await signUp(v.email, v.password);
      if (r.confirm) { root.innerHTML = '<div class="auth"><div class="card"><h1>Vérifiez votre boîte mail</h1><p>Cliquez sur le lien de confirmation, puis connectez-vous.</p></div></div>'; return; }
      done();
    }, swap + '<p><a class="btn ghost" href="/demo/">Essayer la démo sans inscription</a></p>');
  root.querySelector('#sw').addEventListener('click', e => { e.preventDefault(); renderAuth(root, done, mode === 'in' ? 'up' : 'in'); });
  root.querySelector('#forgot')?.addEventListener('click', e => { e.preventDefault(); renderReset(root, done); });
}

// Rattachement à une entreprise par code (activation ou invitation). Un code invalide renvoie le code d'erreur KP404 :
// on ne lit plus le texte du message.
async function joinWithCode(code) {
  try { await db.rpc('join_org', { p_code: code }); }
  catch (e) { if (e.code !== 'KP404') throw e; await db.rpc('redeem_company_code', { p_code: code }); }
}
export function renderOrg(root, done) {
  // Un nouveau compte ne peut pas créer d'entreprise : seul le super administrateur accorde l'accès, par code.
  card(root, 'Activer votre accès', [['code', 'Code d’activation ou d’invitation', 'text', 'one-time-code']], 'Valider',
    async v => { await joinWithCode(v.code.trim()); done(); },
    '<p class="muted">Votre compte est créé, mais il n’est rattaché à aucune entreprise. Demandez à l’administrateur de KaPya ERP un code d’activation pour votre entreprise.</p><p><a href="#" id="logout-org">Se déconnecter</a></p>');
  root.querySelector('#logout-org').addEventListener('click', e => { e.preventDefault(); signOut(); location.reload(); });
}
function renderJoin(root, done) {
  card(root, 'Rejoindre une entreprise', [['code', 'Code d’invitation ou d’activation', 'text', 'one-time-code']], 'Valider',
    async v => { await joinWithCode(v.code.trim()); done(); },
    '<p><a href="#" id="back">Retour</a></p>');
  root.querySelector('#back').addEventListener('click', e => { e.preventDefault(); renderOrg(root, done); });
}

// ---- Mot de passe oublié ----
export function renderReset(root, done) {
  card(root, 'Réinitialiser le mot de passe', [['email', 'Adresse e-mail', 'email', 'email']], 'Envoyer le lien',
    async v => {
      await sendPasswordReset(v.email);
      root.innerHTML = '<div class="auth"><div class="card"><h1>Vérifiez votre boîte mail</h1><p>Si un compte existe pour cette adresse, un lien de réinitialisation vient d’être envoyé.</p></div></div>';
    },
    '<p><a href="#" id="back-in">Retour à la connexion</a></p>');
  root.querySelector('#back-in').addEventListener('click', e => { e.preventDefault(); renderAuth(root, done, 'in'); });
}

// Lien reçu par e-mail : le lien contient les jetons dans l'adresse. Retourne true si la page a été prise en charge.
export function recoveryFromLink(root, done) {
  const p = new URLSearchParams(location.hash.slice(1));
  if (p.get('type') !== 'recovery' || !p.get('access_token')) return false;
  const token = p.get('access_token');
  history.replaceState(null, '', location.pathname + location.search);
  card(root, 'Nouveau mot de passe', [['password', 'Nouveau mot de passe (8 caractères minimum)', 'password', 'new-password']], 'Enregistrer',
    async v => {
      const weak = weakPasswordReason(v.password, '');
      if (weak) throw new Error(weak);
      await setNewPassword(token, v.password);
      renderAuth(root, done, 'in');
    });
  return true;
}

// ---- Double authentification : code demandé après le mot de passe ----
export function renderMfa(root, done, factorId) {
  card(root, 'Code de vérification', [['code', 'Code à 6 chiffres (application d’authentification)', 'text', 'one-time-code']], 'Valider',
    async v => {
      try { await mfaVerify(factorId, v.code); } catch { throw new Error('Code incorrect ou expiré. Réessayez avec le code affiché actuellement.'); }
      done();
    },
    '<p><a href="#" id="mfa-out">Se déconnecter</a></p>');
  root.querySelector('#mfa-out').addEventListener('click', e => { e.preventDefault(); signOut(); location.reload(); });
}
