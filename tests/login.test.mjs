// Contrôles statiques de l'écran de connexion : structure, styles, hors-ligne et sécurité.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const lire = fichier => readFile(path.join(root, fichier), 'utf8');

const auth = await lire('js/auth.js');
const css = await lire('css/auth-login.css');
const index = await lire('index.html');
const sw = await lire('sw.js');

test('seul le mode connexion utilise le nouvel écran scindé', () => {
  assert.match(auth, /export function renderAuth\(root, done, mode = 'in'\) \{\s*if \(mode === 'in'\) return renderLogin\(root, done\);/,
    'renderAuth doit déléguer uniquement le mode « in »');
  assert.match(auth, /function renderLogin\(root, done\)/);
  assert.match(auth, /renderMfa\(root, done, st\.factorId\)/, 'la double authentification est conservée');
  assert.match(auth, /await signIn\(email\.value\.trim\(\), password\.value\)/, 'la connexion existante est réutilisée');
});

test('le panneau droit contient le formulaire complet', () => {
  for (const attendu of [
    /id="email"[^>]*type="email"[^>]*autocomplete="email"/,
    /id="password"[^>]*type="password"[^>]*autocomplete="current-password"/,
    /id="al-eye"[^>]*aria-pressed="false"/,
    /class="al-submit"[^>]*type="submit"/,
    /id="al-forgot"/,
    /id="al-register"[^>]*type="button"/,
    /href="\/demo\/"/,
    /href="guide\.html#s15"/,
    /href="guide\.html"/,
    /href="confidentialite\.html"/
  ]) assert.match(auth, attendu);
});

test('les images sont locales, dimensionnées et différées', () => {
  const sources = [...auth.matchAll(/src="(assets\/login\/[^"]+)"/g)].map(m => m[1]);
  assert.deepEqual(new Set(sources), new Set([
    'assets/login/logo-kapya-white.png',
    'assets/login/logo-k.png',
    'assets/login/quincaillerie.webp',
    'assets/login/boutique-mode.webp',
    'assets/login/supermarche.webp',
    'assets/login/marchande-or.webp'
  ]));
  for (const balise of auth.match(/<img [^>]*src="assets\/login\/[^>]+>/g) || []) {
    assert.match(balise, /width="\d+"/, `largeur intrinsèque manquante : ${balise}`);
    assert.match(balise, /height="\d+"/, `hauteur intrinsèque manquante : ${balise}`);
  }
  assert.match(auth, /loading="lazy"/, 'les photos secondaires sont différées');
  assert.doesNotMatch(auth, /https?:\/\/[^"']+\.(?:png|jpe?g|webp|svg)/, 'aucune image extérieure');
});

test('la mise en page respecte 52/48, 45/55 et le mobile', () => {
  assert.match(css, /grid-template-columns:\s*52%\s+48%/);
  assert.match(css, /@media \(min-width: 901px\) and \(max-width: 1200px\)[\s\S]*?grid-template-columns:\s*45%\s+55%/);
  assert.match(css, /@media \(max-width: 900px\)[\s\S]*?\.al-left\s*\{\s*display:\s*none/);
  assert.match(css, /prefers-reduced-motion: reduce/);
  assert.match(css, /\.al-submit:focus-visible/);
  assert.match(css, /\.al-field input:focus/);
});

test('le service worker précharge les visuels de connexion', () => {
  for (const fichier of [
    './css/auth-login.css',
    './assets/login/marchande-or.webp',
    './assets/login/quincaillerie.webp',
    './assets/login/boutique-mode.webp',
    './assets/login/supermarche.webp',
    './assets/login/logo-kapya-white.png',
    './assets/login/logo-k.png'
  ]) assert.ok(sw.includes(`'${fichier}'`), `${fichier} doit être dans SHELL`);
  assert.match(index, /<link rel="stylesheet" href="css\/auth-login\.css">/);
  assert.match(index, /<link rel="preload" as="image" href="assets\/login\/marchande-or\.webp"/);
});

test('aucun mot de passe n’est stocké ni journalisé', () => {
  assert.doesNotMatch(auth, /localStorage[^\n]*password/i);
  assert.doesNotMatch(auth, /console\.(?:log|info|debug|warn|error)[^\n]*password/i);
  assert.doesNotMatch(auth, /sessionStorage[^\n]*password/i);
  assert.doesNotMatch(auth, /password\s*:\s*[^\n]*localStorage/i);
});
