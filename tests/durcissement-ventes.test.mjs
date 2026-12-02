// Contrôles statiques de la migration de durcissement des ventes (2 décembre 2026).
// Ils ne remplacent pas un test sur une base isolée : ils empêchent seulement qu'une
// future modification rouvre les écritures directes ou retire les garde-fous.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const migration = await readFile(path.join(root, 'supabase', 'migrations', '20261202000000_durcissement_ventes.sql'), 'utf8');
const sequences = await readFile(path.join(root, 'supabase', 'migrations', '20261202000001_droits_anon_sequences.sql'), 'utf8');
const fonctions = await readFile(path.join(root, 'supabase', 'migrations', '20261202000002_fermer_fonctions_anon_ventes.sql'), 'utf8');
const css = await readFile(path.join(root, 'css', 'theme.css'), 'utf8');
const imprimable = await readFile(path.join(root, 'js', 'print.js'), 'utf8');

test('update_sale reste exécutable après la fermeture des écritures directes', () => {
  assert.match(migration, /CREATE OR REPLACE FUNCTION public\.update_sale[\s\S]*?SECURITY DEFINER[\s\S]*?SET search_path TO 'public', 'pg_temp'/i);
  assert.match(migration, /if v_role = 'facturier' and v_sale\.warehouse_id is distinct from public\.my_shop\(\)/i);
});

test('les écritures directes sur les ventes sont fermées, l’annulation reste possible', () => {
  assert.match(migration, /revoke insert, update, truncate, references, trigger on table public\.sales from authenticated/i);
  assert.match(migration, /grant select, delete on table public\.sales to authenticated/i);
  assert.match(migration, /revoke insert, update, delete, truncate, references, trigger on table public\.sale_lines from authenticated/i);
  assert.match(migration, /grant select on table public\.sale_lines to authenticated/i);
});

test('les lignes de vente contrôlent prix, remise, boutique et entreprise', () => {
  assert.match(migration, /add constraint sale_lines_unit_price_check check \(unit_price >= 0\) not valid/i);
  assert.match(migration, /create trigger t_sale_line_guard[\s\S]*?before insert or update on public\.sale_lines/i);
  assert.match(migration, /new\.discount_pct > 10/i);
  assert.match(migration, /v_sale\.warehouse_id is distinct from public\.my_shop\(\)/i);
  assert.match(migration, /a\.org_id = v_sale\.org_id/i);
});

test('la lecture des lignes et des paiements est limitée à la boutique du facturier', () => {
  for (const nom of ['sale_lines_r', 'sale_lines_i', 'sale_lines_u', 'sale_lines_d', 'sale_payments_r']) {
    const bloc = migration.match(new RegExp(`create policy ${nom}[\\s\\S]*?;`, 'i'))?.[0] || '';
    assert.match(bloc, /public\.my_shop\(\)/i, `${nom} doit contrôler la boutique`);
  }
});

test('les droits anon sur les tables et séquences publiques sont révoqués', () => {
  assert.match(migration, /revoke all privileges on table public\.%I from anon/i);
  assert.match(migration, /revoke all privileges on sequence public\.%I from anon/i);
  assert.match(sequences, /revoke all privileges on all sequences in schema public from anon/i);
  assert.match(migration, /revoke truncate, references, trigger on table public\.%I from authenticated/i);
  assert.match(fonctions, /revoke all on function public\.guard_sale_line\(\) from public, anon/i);
  assert.match(fonctions, /revoke all on function public\.refund_customer_deposit\(uuid, numeric, text\) from public, anon/i);
  assert.match(fonctions, /revoke all on function public\.refund_customer_opening_balance\(uuid, numeric, text\) from public, anon/i);
});

test('le logo imprimé est agrandi sans dépasser les largeurs de papier', () => {
  assert.match(imprimable, /max-width:55mm;max-height:30mm/);
  assert.match(css, /#print-area \.plogo\{[^}]*max-height:70px;max-width:160px/);
  assert.match(css, /#print-area \.doc\.t55 \.plogo\{max-height:55px;max-width:120px\}/);
  assert.match(css, /paper-80 \.plogo \{ max-width: 32mm; max-height: 22mm; \}/);
});
