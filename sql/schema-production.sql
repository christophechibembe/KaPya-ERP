-- KaPya ERP — schéma de production (instantané de référence)
-- Projet Supabase : ttplxlobehmwzfnxviej
-- Généré le 2026-11-20 01:11 par scripts/generer-schema.mjs
--
-- Ce fichier décrit la base telle qu'elle existe réellement. Il est destiné à la
-- documentation, à la comparaison et à la reconstruction d'un projet de test.
-- Il n'est jamais exécuté automatiquement et ne remplace pas une sauvegarde.
-- Une restauration réelle se fait avec supabase db dump puis psql.
set check_function_bodies = false;
set client_min_messages = warning;

create table public.app_errors (
  id bigint generated always as identity not null,
  org_id uuid,
  user_id uuid,
  role text,
  message text not null,
  source text,
  page text,
  app_version text,
  created_at timestamp with time zone not null
);

create table public.articles (
  id uuid not null,
  org_id uuid not null,
  sku text not null,
  name text not null,
  unit text not null,
  price_sell numeric(14,2) not null,
  price_buy numeric(14,2) not null,
  stock numeric(14,3) not null,
  min_stock numeric(14,3) not null,
  created_at timestamp with time zone,
  track_expiry boolean not null,
  barcode text,
  version integer not null,
  unit_weight numeric(14,3),
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);

create table public.audit_log (
  id bigint generated always as identity not null,
  org_id uuid not null,
  occurred_at timestamp with time zone not null,
  actor_id uuid,
  actor_name text not null,
  actor_role text not null,
  table_name text not null,
  record_id uuid,
  action text not null,
  summary text not null,
  before_data jsonb,
  after_data jsonb
);

create table public.auto_backups (
  id bigint generated always as identity not null,
  org_id uuid not null,
  created_at timestamp with time zone not null,
  tables_count integer not null,
  rows_total integer not null,
  payload jsonb not null
);

create table public.business_expenses (
  id uuid not null,
  org_id uuid not null,
  label text not null,
  category text not null,
  amount numeric(14,2) not null,
  paid_at date not null,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.cash_closures (
  id uuid not null,
  org_id uuid not null,
  business_date date not null,
  opening_usd numeric(14,2) not null,
  opening_fc numeric(14,2) not null,
  counted_usd numeric(14,2) not null,
  counted_fc numeric(14,2) not null,
  exchange_rate numeric(14,2) not null,
  expected_usd numeric(14,2) not null,
  counted_total_usd numeric(14,2) not null,
  difference_usd numeric(14,2) not null,
  summary jsonb not null,
  note text not null,
  closed_by uuid,
  closed_at timestamp with time zone not null
);

create table public.cash_closures_shop (
  id uuid not null,
  org_id uuid not null,
  warehouse_id uuid not null,
  business_date date not null,
  opening_usd numeric(14,2) not null,
  opening_fc numeric(14,2) not null,
  counted_usd numeric(14,2) not null,
  counted_fc numeric(14,2) not null,
  exchange_rate numeric(14,2) not null,
  expected_usd numeric(14,2) not null,
  counted_total_usd numeric(14,2) not null,
  difference_usd numeric(14,2) not null,
  cash_sales numeric(14,2) not null,
  credit_payments numeric(14,2) not null,
  note text not null,
  closed_by uuid,
  closed_at timestamp with time zone not null
);

create table public.commercial_accounts (
  id uuid not null,
  contact_name text not null,
  contact_phone text not null,
  contact_email text not null,
  stage text not null,
  cycle text not null,
  price numeric(12,2),
  currency text not null,
  installed boolean not null,
  trained boolean not null,
  backup_checked boolean not null,
  isolation_checked boolean not null,
  notes text not null,
  updated_at timestamp with time zone not null
);

create table public.commercial_documents (
  id uuid not null,
  number bigint generated always as identity not null,
  kind text not null,
  prospect_id uuid,
  org_id uuid,
  customer_name text not null,
  customer_address text not null,
  title text not null,
  amount numeric(12,2) not null,
  currency text not null,
  cycle text not null,
  valid_until date not null,
  seller jsonb not null,
  conditions text not null,
  status text not null,
  created_by uuid not null,
  created_at timestamp with time zone not null,
  decided_at timestamp with time zone,
  decided_by uuid,
  decision_note text
);

create table public.commercial_dues (
  id uuid not null,
  org_id uuid not null,
  label text not null,
  amount numeric(12,2) not null,
  currency text not null,
  due_on date not null,
  period_start date not null,
  period_end date not null,
  created_at timestamp with time zone not null,
  created_by uuid not null,
  cancelled_at timestamp with time zone,
  cancelled_by uuid,
  cancel_reason text
);

create table public.commercial_payments (
  id uuid not null,
  receipt_number bigint generated always as identity not null,
  due_id uuid not null,
  org_name text not null,
  amount numeric(12,2) not null,
  received_on date not null,
  method text not null,
  reference text not null,
  created_at timestamp with time zone not null,
  created_by uuid not null,
  voided_at timestamp with time zone,
  voided_by uuid,
  void_reason text
);

create table public.commercial_resellers (
  id uuid not null,
  user_id uuid,
  name text not null,
  email text not null,
  phone text not null,
  rate numeric(5,2) not null,
  active boolean not null,
  created_at timestamp with time zone not null
);

create table public.commercial_seller (
  id text not null,
  name text not null,
  address text not null,
  email text not null,
  phone text not null,
  legal_id text not null,
  terms text not null,
  updated_at timestamp with time zone not null
);

create table public.company_codes (
  code text not null,
  company_name text not null,
  created_at timestamp with time zone not null,
  used_at timestamp with time zone,
  org_id uuid
);

create table public.credit_note_lines (
  id uuid not null,
  org_id uuid not null,
  credit_note_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_price numeric(14,2) not null
);

create table public.credit_notes (
  id uuid not null,
  org_id uuid not null,
  number text not null,
  sale_id uuid not null,
  customer_id uuid,
  issued_on date not null,
  total_usd numeric(14,2) not null,
  note text not null,
  created_by uuid,
  created_at timestamp with time zone not null,
  return_id uuid,
  vat_rate numeric(5,2)
);

create table public.customer_deposit_counters (
  org_id uuid not null,
  last_number integer not null
);

create table public.customer_deposits (
  id uuid not null,
  org_id uuid not null,
  customer_id uuid not null,
  receipt_number text not null,
  amount numeric(14,2) not null,
  remaining numeric(14,2) not null,
  received_at date not null,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.customer_opening_balances (
  id uuid not null,
  org_id uuid not null,
  customer_id uuid not null,
  source_batch text not null,
  source_reference text not null,
  opening_date date not null,
  currency text not null,
  opening_debt numeric(14,2) not null,
  opening_deposit numeric(14,2) not null,
  remaining_debt numeric(14,2) not null,
  remaining_deposit numeric(14,2) not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null,
  version integer not null
);

create table public.customer_return_lines (
  id uuid not null,
  org_id uuid not null,
  return_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_price numeric(14,2) not null
);

create table public.customer_returns (
  id uuid not null,
  org_id uuid not null,
  number text not null,
  sale_id uuid not null,
  warehouse_id uuid,
  returned_on date not null,
  total_usd numeric(14,2) not null,
  note text not null,
  created_by uuid,
  created_at timestamp with time zone not null,
  vat_rate numeric(5,2)
);

create table public.customer_setup (
  id uuid not null,
  steps jsonb not null,
  updated_at timestamp with time zone not null,
  updated_by uuid not null
);

create table public.customers (
  id uuid not null,
  org_id uuid not null,
  name text not null,
  phone text,
  email text,
  created_at timestamp with time zone,
  version integer not null,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);

create table public.dashboard_preferences (
  user_id uuid not null,
  blocks text[] not null,
  updated_at timestamp with time zone not null
);

create table public.document_counters (
  org_id uuid not null,
  kind text not null,
  last integer not null
);

create table public.inventories (
  id uuid not null,
  org_id uuid not null,
  warehouse_id uuid not null,
  status text not null,
  created_by uuid,
  created_at timestamp with time zone not null,
  validated_by uuid,
  validated_at timestamp with time zone
);

create table public.inventory_lines (
  id uuid not null,
  org_id uuid not null,
  inventory_id uuid not null,
  article_id uuid not null,
  theoretical numeric(14,3) not null,
  counted numeric(14,3)
);

create table public.invitations (
  id uuid not null,
  org_id uuid not null,
  email text,
  role text not null,
  invited_by uuid,
  created_at timestamp with time zone not null,
  expires_at timestamp with time zone not null,
  used_at timestamp with time zone,
  code text not null
);

create table public.invoice_counters (
  org_id uuid not null,
  last integer not null
);

create table public.number_ranges (
  org_id uuid not null,
  kind text not null,
  device text not null,
  from_n integer not null,
  to_n integer not null,
  created_at timestamp with time zone not null
);

create table public.organizations (
  id uuid not null,
  name text not null,
  created_at timestamp with time zone,
  address text,
  phone text,
  email text,
  tax_id text,
  rc text,
  logo text,
  status text not null,
  expires_at date,
  plan text not null,
  business_type text not null,
  hidden_features text[],
  receipt_footer text,
  discounts_enabled boolean not null,
  vat_enabled boolean not null,
  vat_rate numeric(5,2) not null,
  barcode_enabled boolean not null
);

create table public.paiements_abonnement (
  id uuid not null,
  org_id uuid not null,
  plan text not null,
  montant numeric(10,2) not null,
  reference text not null,
  statut text not null,
  created_at timestamp with time zone not null,
  validated_at timestamp with time zone
);

create table public.platform_admins (
  user_id uuid not null
);

create table public.platform_audit (
  id bigint generated always as identity not null,
  created_at timestamp with time zone not null,
  actor_id uuid,
  actor_email text,
  target_org uuid,
  action text not null,
  detail text not null
);

create table public.profiles (
  id uuid not null,
  org_id uuid,
  full_name text,
  role text not null,
  created_at timestamp with time zone,
  welcome_seen_at timestamp with time zone
);

create table public.proforma_lines (
  id uuid not null,
  org_id uuid not null,
  proforma_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_price numeric(14,2) not null
);

create table public.proformas (
  id uuid not null,
  org_id uuid not null,
  warehouse_id uuid,
  number text not null,
  customer_id uuid,
  customer_label text,
  issued_on date not null,
  valid_until date,
  total_usd numeric(14,2) not null,
  note text not null,
  status text not null,
  converted_sale_id uuid,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.purchase_lines (
  id uuid not null,
  org_id uuid not null,
  purchase_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_cost numeric(14,2) not null,
  warehouse_id uuid
);

create table public.purchase_order_lines (
  id uuid not null,
  org_id uuid not null,
  order_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_cost numeric(14,2) not null
);

create table public.purchase_orders (
  id uuid not null,
  org_id uuid not null,
  number text not null,
  supplier_id uuid,
  warehouse_id uuid not null,
  issued_on date not null,
  expected_on date,
  total_usd numeric(14,2) not null,
  status text not null,
  note text not null,
  purchase_id uuid,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.purchase_payment_balances (
  purchase_id uuid not null,
  org_id uuid not null,
  opening_balance numeric(14,2) not null,
  created_at timestamp with time zone not null
);

create table public.purchase_payments (
  id uuid not null,
  org_id uuid not null,
  purchase_id uuid not null,
  amount numeric(14,2) not null,
  paid_at date not null,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.purchases (
  id uuid not null,
  org_id uuid not null,
  supplier_id uuid,
  number text,
  bought_at date not null,
  created_at timestamp with time zone,
  usd_cdf numeric(14,2),
  payment_balance_opening numeric(14,2),
  warehouse_id uuid,
  vat_rate numeric(5,2)
);

create table public.push_subscriptions (
  id uuid not null,
  org_id uuid not null,
  user_id uuid not null,
  endpoint text not null,
  p256dh text not null,
  auth text not null,
  created_at timestamp with time zone not null
);

create table public.reseller_clients (
  id uuid not null,
  reseller_id uuid not null,
  client_label text not null,
  assigned_at timestamp with time zone not null
);

create table public.reseller_commissions (
  id uuid not null,
  payment_id uuid not null,
  reseller_id uuid not null,
  client_label text not null,
  base_amount numeric(12,2) not null,
  rate numeric(5,2) not null,
  amount numeric(12,2) not null,
  currency text not null,
  status text not null,
  created_at timestamp with time zone not null,
  created_by uuid not null,
  settled_at timestamp with time zone,
  settled_by uuid,
  settlement_reference text,
  cancelled_at timestamp with time zone,
  cancelled_by uuid,
  cancel_reason text
);

create table public.sale_cost_snapshots (
  sale_line_id uuid not null,
  org_id uuid not null,
  unit_cost_at_sale numeric(14,2) not null,
  cost_is_estimated boolean not null,
  created_at timestamp with time zone not null
);

create table public.sale_lines (
  id uuid not null,
  org_id uuid not null,
  sale_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_price numeric(14,2) not null,
  unit_cost_at_sale numeric(14,2),
  cost_is_estimated boolean not null,
  warehouse_id uuid,
  discount_pct numeric(5,2) not null,
  unit_cost numeric(14,4)
);

create table public.sale_payments (
  id uuid not null,
  org_id uuid not null,
  sale_id uuid not null,
  amount numeric(14,2) not null,
  paid_at date not null,
  kind text not null,
  created_by uuid,
  created_at timestamp with time zone not null,
  customer_deposit_id uuid,
  method text not null,
  reference text,
  operator text
);

create table public.sales (
  id uuid not null,
  org_id uuid not null,
  customer_id uuid,
  number text,
  sold_at date not null,
  created_at timestamp with time zone,
  usd_cdf numeric(14,2),
  customer_label text,
  payment text not null,
  paid numeric(14,2) not null,
  warehouse_id uuid,
  payment_method text not null,
  payment_reference text,
  payment_operator text,
  to_pickup boolean not null,
  vat_rate numeric(5,2)
);

create table public.sales_prospects (
  id uuid not null,
  company text not null,
  contact_name text not null,
  email text not null,
  phone text not null,
  stage text not null,
  next_on date,
  notes text not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null
);

create table public.settings (
  org_id uuid not null,
  usd_cdf numeric(14,2),
  rate_date date not null,
  printer_config jsonb
);

create table public.stock_lots (
  id uuid not null,
  org_id uuid not null,
  warehouse_id uuid not null,
  article_id uuid not null,
  lot_number text not null,
  expiry_date date,
  qty_left numeric(14,3) not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null
);

create table public.stock_moves (
  id uuid not null,
  org_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  reason text not null,
  ref_id uuid,
  created_at timestamp with time zone,
  warehouse_id uuid
);

create table public.supplier_return_lines (
  id uuid not null,
  org_id uuid not null,
  return_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  unit_cost numeric(14,2) not null
);

create table public.supplier_returns (
  id uuid not null,
  org_id uuid not null,
  number text not null,
  warehouse_id uuid not null,
  supplier_id uuid,
  returned_on date not null,
  note text not null,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.suppliers (
  id uuid not null,
  org_id uuid not null,
  name text not null,
  phone text,
  email text,
  created_at timestamp with time zone,
  version integer not null,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);

create table public.support_messages (
  id uuid not null,
  ticket_id uuid not null,
  author_id uuid not null,
  author_name text not null,
  is_staff boolean not null,
  body text not null,
  created_at timestamp with time zone not null
);

create table public.support_tickets (
  id uuid not null,
  number bigint generated always as identity not null,
  org_id uuid not null,
  subject text not null,
  category text not null,
  priority text not null,
  status text not null,
  created_by uuid not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null
);

create table public.transfer_lines (
  id uuid not null,
  org_id uuid not null,
  transfer_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null
);

create table public.transfers (
  id uuid not null,
  org_id uuid not null,
  number text not null,
  destination text not null,
  note text,
  moved_at date not null,
  created_by uuid,
  created_at timestamp with time zone not null,
  from_warehouse_id uuid,
  to_warehouse_id uuid
);

create table public.unit_options (
  id uuid not null,
  org_id uuid not null,
  label text not null,
  created_at timestamp with time zone not null
);

create table public.user_warehouses (
  user_id uuid not null,
  org_id uuid not null,
  warehouse_id uuid not null,
  updated_at timestamp with time zone not null,
  can_transfer_all boolean not null,
  can_receive_stock boolean not null
);

create table public.warehouse_stock (
  org_id uuid not null,
  warehouse_id uuid not null,
  article_id uuid not null,
  qty numeric(14,3) not null,
  updated_at timestamp with time zone not null
);

create table public.warehouses (
  id uuid not null,
  org_id uuid not null,
  name text not null,
  address text not null,
  is_default boolean not null,
  active boolean not null,
  created_at timestamp with time zone not null
);

create table public.worker_payments (
  id uuid not null,
  org_id uuid not null,
  worker_id uuid not null,
  paid_on date not null,
  amount numeric(14,2) not null,
  method text not null,
  note text,
  created_by uuid,
  created_at timestamp with time zone not null
);

create table public.workers (
  id uuid not null,
  org_id uuid not null,
  name text not null,
  role_label text,
  pay_kind text not null,
  usual_amount numeric(14,2) not null,
  active boolean not null,
  created_at timestamp with time zone not null
);

-- fonction accept_invitation()
CREATE OR REPLACE FUNCTION public.accept_invitation()
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  me uuid := auth.uid();
  em text;
  inv record;
  v_plan text;
  maxu int;
  used int;
begin
  if me is null then raise exception 'Connexion requise.'; end if;
  perform pg_advisory_xact_lock(hashtextextended(me::text, 0));
  perform 1 from public.profiles p where p.id = me for update;
  if (select p.org_id from public.profiles p where p.id = me) is not null then return null; end if;
  select u.email into em from auth.users u where u.id = me;
  select i.* into inv from public.invitations i
    where lower(i.email) = lower(em) and i.used_at is null and i.expires_at > now()
    order by i.created_at desc limit 1 for update;
  if not found then return null; end if;
  if inv.role not in ('manager','facturier','comptable','user') then
    raise exception 'Le rôle de cette invitation n’est pas autorisé.';
  end if;
  select o.plan into v_plan from public.organizations o where o.id = inv.org_id for update;
  if not found then raise exception 'Entreprise introuvable.'; end if;
  maxu := case v_plan when 'basique' then 3 when 'standard' then 10 else 1000000 end;
  select count(*) into used from public.profiles p where p.org_id = inv.org_id;
  if used >= maxu then raise exception 'Limite de sièges atteinte pour le forfait de cette entreprise.'; end if;
  insert into public.profiles(id, org_id, role) values(me, inv.org_id, inv.role)
    on conflict (id) do update set org_id = inv.org_id, role = inv.role;
  update public.invitations set used_at = now() where id = inv.id and used_at is null;
  return inv.org_id;
end
$function$
;

-- fonction apply_move()
CREATE OR REPLACE FUNCTION public.apply_move()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_wh numeric(14,3);
begin
  if not exists (select 1 from public.articles a where a.id = new.article_id and a.org_id = new.org_id) then
    raise exception 'Le produit du mouvement doit appartenir à la même entreprise.';
  end if;
  if new.warehouse_id is null or not exists (
    select 1 from public.warehouses w where w.id = new.warehouse_id and w.org_id = new.org_id
  ) then
    raise exception 'Le dépôt du mouvement doit appartenir à la même entreprise.';
  end if;

  insert into public.warehouse_stock(org_id, warehouse_id, article_id, qty)
    values (new.org_id, new.warehouse_id, new.article_id, 0) on conflict do nothing;
  select qty into v_wh from public.warehouse_stock
    where warehouse_id = new.warehouse_id and article_id = new.article_id for update;
  if new.qty < 0 and v_wh + new.qty < 0 then
    raise exception 'Stock insuffisant dans ce dépôt pour ce produit.';
  end if;
  if new.qty < 0 and (select a.stock from public.articles a where a.id = new.article_id and a.org_id = new.org_id) + new.qty < 0 then
    if new.reason = 'adjustment' then raise exception 'Ajustement impossible : le stock ne peut pas devenir négatif.';
    else raise exception 'une partie de ce stock a déjà été vendue ou ajustée.'; end if;
  end if;
  update public.warehouse_stock set qty = qty + new.qty
    where warehouse_id = new.warehouse_id and article_id = new.article_id and org_id = new.org_id;
  update public.articles set stock = stock + new.qty where id = new.article_id and org_id = new.org_id;
  return null;
end
$function$
;

-- fonction article_total_stock()
CREATE OR REPLACE FUNCTION public.article_total_stock()
 RETURNS TABLE(article_id uuid, total numeric)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select s.article_id, sum(s.qty)::numeric
  from public.warehouse_stock s
  where s.org_id = public.my_org()
    and public.my_role() in ('admin', 'manager')
  group by s.article_id;
$function$
;

-- fonction audit_row_change()
CREATE OR REPLACE FUNCTION public.audit_row_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid;
  v_id uuid;
  v_row jsonb;
  v_before jsonb := null;
  v_after jsonb := null;
  v_name text := '';
  v_role text := '';
  v_label text;
  v_verb text;
begin
  if tg_op = 'DELETE' then
    v_org := old.org_id; v_id := old.id; v_row := to_jsonb(old);
    v_before := v_row;
  else
    v_org := new.org_id; v_id := new.id; v_row := to_jsonb(new);
    v_after := v_row;
    -- Une mise à jour qui ne change que le montant payé (paiements crédit) est déjà journalisée à part.
    if tg_op = 'UPDATE' and (to_jsonb(old) - 'paid') = (to_jsonb(new) - 'paid') then
      return new;
    end if;
    if tg_op = 'UPDATE' then v_before := to_jsonb(old); end if;
  end if;

  -- Lignes de pièce : conservées avec l'en-tête lors d'une suppression (la suppression est en cascade).
  if tg_op = 'DELETE' and tg_table_name = 'sales' then
    v_before := v_before || jsonb_build_object('lines',
      coalesce((select jsonb_agg(to_jsonb(l)) from public.sale_lines l where l.sale_id = old.id), '[]'::jsonb));
  elsif tg_op = 'DELETE' and tg_table_name = 'purchases' then
    v_before := v_before || jsonb_build_object('lines',
      coalesce((select jsonb_agg(to_jsonb(l)) from public.purchase_lines l where l.purchase_id = old.id), '[]'::jsonb));
  end if;

  if auth.uid() is not null then
    select coalesce(p.full_name, ''), coalesce(p.role, '')
      into v_name, v_role
    from public.profiles p where p.id = auth.uid();
  end if;

  v_label := case tg_table_name
    when 'sales' then 'Vente'
    when 'sale_payments' then 'Paiement de crédit'
    when 'customer_deposits' then 'Acompte client'
    when 'purchases' then 'Achat'
    when 'purchase_payments' then 'Paiement fournisseur'
    when 'business_expenses' then 'Dépense'
    when 'cash_closures' then 'Clôture de caisse'
    else tg_table_name end;
  v_verb := case tg_op when 'INSERT' then 'création' when 'UPDATE' then 'modification' else 'suppression' end;

  insert into public.audit_log (
    org_id, actor_id, actor_name, actor_role, table_name, record_id, action, summary, before_data, after_data
  ) values (
    v_org, auth.uid(), v_name, v_role, tg_table_name, v_id, lower(tg_op), v_label || ' : ' || v_verb,
    v_before, v_after
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$function$
;

-- fonction backup_now()
CREATE OR REPLACE FUNCTION public.backup_now()
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare new_id bigint;
begin
  if auth.uid() is null or public.my_role() <> 'admin' then raise exception 'Réservé au gérant.'; end if;
  new_id := public.make_backup_for_org(public.my_org());
  perform public.push_backup_offsite(new_id);
  return new_id;
end;
$function$
;

-- fonction bootstrap_org(org_name text)
CREATE OR REPLACE FUNCTION public.bootstrap_org(org_name text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  me uuid := auth.uid();
  o uuid;
begin
  if me is null then raise exception 'Connexion requise.'; end if;
  if not public.is_platform_admin() then raise exception 'Seul le super administrateur peut créer une entreprise. Demandez un code d’activation.'; end if;
  perform pg_advisory_xact_lock(hashtextextended(me::text, 0));
  perform 1 from public.profiles p where p.id = me for update;
  if (select p.org_id from public.profiles p where p.id = me) is not null then
    raise exception 'Organisation déjà définie';
  end if;
  insert into public.organizations(name) values (org_name) returning id into o;
  insert into public.profiles(id, org_id, role) values (me, o, 'admin')
    on conflict (id) do update set org_id = o, role = 'admin';
  return o;
end
$function$
;

-- fonction bump_record_version()
CREATE OR REPLACE FUNCTION public.bump_record_version()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  -- Les ventes et les mouvements de stock ne comptent pas comme une modification de la fiche.
  if (to_jsonb(new) - 'stock' - 'version') = (to_jsonb(old) - 'stock' - 'version') then
    new.version := old.version;
  else
    new.version := coalesce(old.version, 0) + 1;
  end if;
  return new;
end; $function$
;

-- fonction cancel_commercial_due(p_id uuid, p_reason text)
CREATE OR REPLACE FUNCTION public.cancel_commercial_due(p_id uuid, p_reason text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès réservé à la plateforme.'
      using errcode = '42501';
  end if;

  if p_reason is null
    or length(trim(p_reason)) not between 3 and 500
  then
    raise exception 'Motif de 3 à 500 caractères requis.';
  end if;

  perform 1
  from public.commercial_dues
  where id = p_id
  for update;

  if not found then
    raise exception 'Appel introuvable.';
  end if;

  if exists(
    select 1
    from public.commercial_payments
    where due_id = p_id and voided_at is null
  ) then
    raise exception 'Annulez d’abord les paiements associés.';
  end if;

  update public.commercial_dues
  set cancelled_at = now(),
      cancelled_by = auth.uid(),
      cancel_reason = trim(p_reason)
  where id = p_id and cancelled_at is null;

  if not found then
    raise exception 'Appel déjà annulé.';
  end if;
end;
$function$
;

-- fonction cancel_credit_payment(p_payment_id uuid)
CREATE OR REPLACE FUNCTION public.cancel_credit_payment(p_payment_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_payment public.sale_payments%rowtype;
  v_sale public.sales%rowtype;
  v_role text := public.my_role();
begin
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier','comptable'), true) then raise exception 'Vous n’avez pas le droit d’annuler un paiement.'; end if;
  select * into v_payment from public.sale_payments where id = p_payment_id and org_id = public.my_org() and kind = 'payment' for update;
  if not found then raise exception 'Paiement introuvable ou non annulable.'; end if;
  select * into v_sale from public.sales where id = v_payment.sale_id and org_id = public.my_org() for update;
  if not found then raise exception 'Facture introuvable.'; end if;
  delete from public.sale_payments where id = v_payment.id;
  update public.sales set paid = greatest(coalesce(paid, 0) - v_payment.amount, 0) where id = v_sale.id;
end $function$
;

-- fonction cancel_proforma(p_id uuid)
CREATE OR REPLACE FUNCTION public.cancel_proforma(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  update public.proformas set status = 'cancelled'
  where id = p_id and org_id = public.my_org() and status = 'draft'
    and (public.my_shop() is null or warehouse_id = public.my_shop());
  if not found then raise exception 'Ce proforma ne peut pas être annulé.'; end if;
end;
$function$
;

-- fonction cancel_purchase_order(p_id uuid)
CREATE OR REPLACE FUNCTION public.cancel_purchase_order(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager') then raise exception 'Réservé au gérant et au responsable.'; end if;
  update public.purchase_orders set status = 'cancelled' where id = p_id and org_id = public.my_org() and status = 'draft';
  if not found then raise exception 'Ce bon ne peut pas être annulé.'; end if;
end; $function$
;

-- fonction cancel_reseller_commission(p_id uuid, p_reason text)
CREATE OR REPLACE FUNCTION public.cancel_reseller_commission(p_id uuid, p_reason text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès plateforme requis.'
      using errcode = '42501';
  end if;

  if p_reason is null
    or length(trim(p_reason)) not between 3 and 500
  then
    raise exception 'Motif requis.';
  end if;

  update public.reseller_commissions
  set status = 'annulee',
      cancelled_at = now(),
      cancelled_by = auth.uid(),
      cancel_reason = trim(p_reason)
  where id = p_id and status = 'a_payer';

  if not found then
    raise exception 'Commission absente, déjà payée ou annulée.';
  end if;
end;
$function$
;

-- fonction cash_close_summary(p_day date)
CREATE OR REPLACE FUNCTION public.cash_close_summary(p_day date DEFAULT CURRENT_DATE)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  v_role text := public.my_role();
  v_rate numeric(14,2);
  v_rate_date date;
  v_cash_sales numeric(14,2) := 0;
  v_advance_used numeric(14,2) := 0;
  v_credit_payments numeric(14,2) := 0;
  v_deposits numeric(14,2) := 0;
  v_supplier_payments numeric(14,2) := 0;
  v_expenses numeric(14,2) := 0;
  v_previous jsonb := null;
  v_closure jsonb := null;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if v_role = 'facturier' then raise exception 'La clôture globale est réservée au gérant et au responsable. Clôturez votre boutique.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier','comptable'), true) then
    raise exception 'Vous n’avez pas accès à la clôture de caisse.';
  end if;
  -- Tolère le décalage UTC lorsque l'entreprise est déjà passée au jour suivant localement.
  if p_day is null or p_day > current_date + 1 then raise exception 'La date doit être aujourd’hui ou antérieure.'; end if;

  select s.usd_cdf, s.rate_date into v_rate, v_rate_date
  from public.settings s where s.org_id = v_org;
  if coalesce(v_rate, 0) <= 0 then raise exception 'Le taux du jour doit être renseigné avant la clôture.'; end if;

  select coalesce(sum(l.qty * l.unit_price), 0) into v_cash_sales
  from public.sales s
  join public.sale_lines l on l.sale_id = s.id and l.org_id = s.org_id
  where s.org_id = v_org and s.sold_at = p_day and s.payment = 'cash' and coalesce(payment_method, 'cash') = 'cash';

  -- Un acompte déjà compté le jour de sa réception ne doit pas être recompté lorsqu’il sert une facture.
  select coalesce(sum(p.amount), 0) into v_advance_used
  from public.sale_payments p
  join public.sales s on s.id = p.sale_id and s.org_id = p.org_id
  where p.org_id = v_org and p.paid_at = p_day and p.kind = 'advance' and s.payment = 'cash' and coalesce(payment_method, 'cash') = 'cash';
  v_cash_sales := greatest(v_cash_sales - v_advance_used, 0);

  select coalesce(sum(p.amount), 0) into v_credit_payments
  from public.sale_payments p
  where p.org_id = v_org and p.paid_at = p_day and p.kind in ('initial','payment') and coalesce(p.method, 'cash') = 'cash';

  select coalesce(sum(d.amount), 0) into v_deposits
  from public.customer_deposits d
  where d.org_id = v_org and d.received_at = p_day;

  select coalesce(sum(p.amount), 0) into v_supplier_payments
  from public.purchase_payments p
  where p.org_id = v_org and p.paid_at = p_day;

  select coalesce(sum(e.amount), 0) into v_expenses
  from public.business_expenses e
  where e.org_id = v_org and e.paid_at = p_day;

  select jsonb_build_object(
    'business_date', c.business_date,
    'opening_usd', c.opening_usd, 'opening_fc', c.opening_fc,
    'counted_usd', c.counted_usd, 'counted_fc', c.counted_fc,
    'exchange_rate', c.exchange_rate, 'expected_usd', c.expected_usd,
    'counted_total_usd', c.counted_total_usd, 'difference_usd', c.difference_usd,
    'summary', c.summary, 'note', c.note, 'closed_at', c.closed_at,
    'closed_by_name', p.full_name
  ) into v_previous
  from public.cash_closures c
  left join public.profiles p on p.id = c.closed_by and p.org_id = c.org_id
  where c.org_id = v_org and c.business_date < p_day
  order by c.business_date desc limit 1;

  select jsonb_build_object(
    'business_date', c.business_date,
    'opening_usd', c.opening_usd, 'opening_fc', c.opening_fc,
    'counted_usd', c.counted_usd, 'counted_fc', c.counted_fc,
    'exchange_rate', c.exchange_rate, 'expected_usd', c.expected_usd,
    'counted_total_usd', c.counted_total_usd, 'difference_usd', c.difference_usd,
    'summary', c.summary, 'note', c.note, 'closed_at', c.closed_at,
    'closed_by_name', p.full_name
  ) into v_closure
  from public.cash_closures c
  left join public.profiles p on p.id = c.closed_by and p.org_id = c.org_id
  where c.org_id = v_org and c.business_date = p_day;

  return jsonb_build_object(
    'business_date', p_day,
    'exchange_rate', v_rate, 'rate_date', v_rate_date,
    'cash_sales', round(v_cash_sales, 2),
    'credit_payments', round(v_credit_payments, 2),
    'customer_deposits', round(v_deposits, 2),
    'cash_in', round(v_cash_sales + v_credit_payments + v_deposits, 2),
    'supplier_payments', round(v_supplier_payments, 2),
    'expenses', round(v_expenses, 2),
    'cash_out', round(v_supplier_payments + v_expenses, 2),
    'previous_close', v_previous,
    'closure', v_closure
  );
end;
$function$
;

-- fonction cash_close_summary_shop(p_day date, p_warehouse uuid)
CREATE OR REPLACE FUNCTION public.cash_close_summary_shop(p_day date, p_warehouse uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  v_rate numeric(14,2);
  v_cash numeric(14,2) := 0;
  v_adv numeric(14,2) := 0;
  v_cred numeric(14,2) := 0;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(public.my_role() not in ('admin','manager','facturier'), true) then raise exception 'Vous n’avez pas accès à la clôture de caisse.'; end if;
  if public.my_role() = 'facturier' and public.my_shop() is distinct from p_warehouse then raise exception 'Vous ne pouvez clôturer que votre boutique.'; end if;
  if not exists (select 1 from public.warehouses w where w.id = p_warehouse and w.org_id = v_org) then raise exception 'Boutique introuvable.'; end if;
  select s.usd_cdf into v_rate from public.settings s where s.org_id = v_org;
  if coalesce(v_rate, 0) <= 0 then raise exception 'Le taux du jour doit être renseigné avant la clôture.'; end if;

  select coalesce(sum(l.qty * l.unit_price), 0) into v_cash
  from public.sales s join public.sale_lines l on l.sale_id = s.id and l.org_id = s.org_id
  where s.org_id = v_org and s.sold_at = p_day and s.payment = 'cash' and coalesce(payment_method, 'cash') = 'cash' and s.warehouse_id = p_warehouse;

  select coalesce(sum(p.amount), 0) into v_adv
  from public.sale_payments p join public.sales s on s.id = p.sale_id and s.org_id = p.org_id
  where p.org_id = v_org and p.paid_at = p_day and p.kind = 'advance' and s.payment = 'cash' and coalesce(payment_method, 'cash') = 'cash' and s.warehouse_id = p_warehouse;
  v_cash := greatest(v_cash - v_adv, 0);

  select coalesce(sum(p.amount), 0) into v_cred
  from public.sale_payments p join public.sales s on s.id = p.sale_id and s.org_id = p.org_id
  where p.org_id = v_org and p.paid_at = p_day and p.kind in ('initial','payment') and coalesce(p.method, 'cash') = 'cash' and s.warehouse_id = p_warehouse;

  return jsonb_build_object(
    'business_date', p_day, 'warehouse_id', p_warehouse, 'exchange_rate', v_rate,
    'cash_sales', round(v_cash, 2), 'credit_payments', round(v_cred, 2), 'cash_in', round(v_cash + v_cred, 2));
end;
$function$
;

-- fonction consume_lots_fefo()
CREATE OR REPLACE FUNCTION public.consume_lots_fefo()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_left numeric := -new.qty; r record; v_take numeric; v_to uuid;
begin
  if new.qty >= 0 or new.reason not in ('sale','transfer','adjustment','supplier_return') then return null; end if;
  if not exists (select 1 from public.articles a where a.id = new.article_id and a.track_expiry) then return null; end if;
  if new.reason = 'transfer' then
    select t.to_warehouse_id into v_to from public.transfers t where t.id = new.ref_id;
  end if;
  for r in select id, lot_number, expiry_date, qty_left from public.stock_lots
           where article_id = new.article_id and warehouse_id = new.warehouse_id and qty_left > 0
           order by expiry_date asc nulls last, created_at asc for update loop
    exit when v_left <= 0;
    v_take := least(r.qty_left, v_left);
    update public.stock_lots set qty_left = qty_left - v_take where id = r.id;
    -- Un transfert emporte la date de péremption : le dépôt d'arrivée reçoit le même lot.
    if v_to is not null then
      insert into public.stock_lots (org_id, warehouse_id, article_id, lot_number, expiry_date, qty_left)
      values (new.org_id, v_to, new.article_id, r.lot_number, r.expiry_date, v_take);
    end if;
    v_left := v_left - v_take;
  end loop;
  return null;
end; $function$
;

-- fonction create_commercial_document(p_id uuid, p_data jsonb)
CREATE OR REPLACE FUNCTION public.create_commercial_document(p_id uuid, p_data jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_seller jsonb;
  v_old public.commercial_documents%rowtype;
  v_amount numeric;
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès plateforme requis.'
      using errcode = '42501';
  end if;

  select * into v_old
  from public.commercial_documents
  where id = p_id;

  if found then
    if v_old.created_by <> auth.uid()
      or v_old.kind is distinct from p_data ->> 'kind'
      or v_old.customer_name is distinct from
        trim(p_data ->> 'customer_name')
      or v_old.customer_address is distinct from
        coalesce(p_data ->> 'customer_address', '')
      or v_old.title is distinct from
        trim(p_data ->> 'title')
      or v_old.amount is distinct from
        (p_data ->> 'amount')::numeric
      or v_old.currency is distinct from p_data ->> 'currency'
      or v_old.cycle is distinct from p_data ->> 'cycle'
      or v_old.valid_until is distinct from
        (p_data ->> 'valid_until')::date
      or v_old.conditions is distinct from
        trim(p_data ->> 'conditions')
      or v_old.prospect_id is distinct from
        nullif(p_data ->> 'prospect_id', '')::uuid
      or v_old.org_id is distinct from
        nullif(p_data ->> 'org_id', '')::uuid
    then
      raise exception 'Identifiant déjà utilisé.';
    end if;

    return p_id;
  end if;

  select to_jsonb(s) - 'id' - 'updated_at'
  into v_seller
  from public.commercial_seller s
  where id = 'main';

  if v_seller is null
    or length(trim(v_seller ->> 'name')) = 0
    or length(trim(coalesce(v_seller ->> 'legal_id', ''))) = 0
    or length(trim(coalesce(v_seller ->> 'address', ''))) = 0
  then
    raise exception
      'Complétez le nom, l’adresse et l’identifiant légal du vendeur.';
  end if;

  v_amount := (p_data ->> 'amount')::numeric;

  if v_amount::text in ('NaN', 'Infinity', '-Infinity')
    or v_amount <> round(v_amount, 2)
  then
    raise exception 'Montant invalide.';
  end if;

  insert into public.commercial_documents(
    id, kind, prospect_id, org_id,
    customer_name, customer_address,
    title, amount, currency, cycle,
    valid_until, seller, conditions, created_by
  )
  values (
    p_id,
    p_data ->> 'kind',
    nullif(p_data ->> 'prospect_id', '')::uuid,
    nullif(p_data ->> 'org_id', '')::uuid,
    trim(p_data ->> 'customer_name'),
    coalesce(p_data ->> 'customer_address', ''),
    trim(p_data ->> 'title'),
    v_amount,
    p_data ->> 'currency',
    p_data ->> 'cycle',
    (p_data ->> 'valid_until')::date,
    v_seller,
    trim(p_data ->> 'conditions'),
    auth.uid()
  );

  return p_id;
end;
$function$
;

-- fonction create_commercial_due(p_id uuid, p_org uuid, p_label text, p_amount numeric, p_currency text, p_due_on date, p_period_start date, p_period_end date)
CREATE OR REPLACE FUNCTION public.create_commercial_due(p_id uuid, p_org uuid, p_label text, p_amount numeric, p_currency text, p_due_on date, p_period_start date, p_period_end date)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_old public.commercial_dues%rowtype;
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès réservé à la plateforme.'
      using errcode = '42501';
  end if;

  if p_id is null
    or p_amount is null
    or p_amount <= 0
    or p_amount::text in ('NaN','Infinity','-Infinity')
    or p_amount <> round(p_amount, 2)
  then
    raise exception
      'Montant positif avec deux décimales maximum requis.';
  end if;

  insert into public.commercial_dues(
    id, org_id, label, amount, currency,
    due_on, period_start, period_end, created_by
  )
  values(
    p_id, p_org, trim(p_label), p_amount, p_currency,
    p_due_on, p_period_start, p_period_end, auth.uid()
  )
  on conflict(id) do nothing;

  select * into v_old
  from public.commercial_dues
  where id = p_id;

  if v_old.org_id is distinct from p_org
    or v_old.label is distinct from trim(p_label)
    or v_old.amount is distinct from p_amount
    or v_old.currency is distinct from p_currency
    or v_old.due_on is distinct from p_due_on
    or v_old.period_start is distinct from p_period_start
    or v_old.period_end is distinct from p_period_end
  then
    raise exception
      'Identifiant déjà utilisé pour un autre appel de paiement.';
  end if;

  return p_id;
end;
$function$
;

-- fonction create_company_code(p_name text)
CREATE OR REPLACE FUNCTION public.create_company_code(p_name text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare c text;
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur.'; end if;
  if nullif(trim(coalesce(p_name,'')),'') is null then raise exception 'Indiquez le nom de l’entreprise.'; end if;
  insert into company_codes(company_name) values (trim(p_name)) returning code into c;
  return c;
end $function$
;

-- fonction create_credit_note(p_sale uuid, p_lines jsonb, p_note text, p_id uuid)
CREATE OR REPLACE FUNCTION public.create_credit_note(p_sale uuid, p_lines jsonb, p_note text DEFAULT ''::text, p_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  v_id uuid;
  v_num text;
  v_total numeric(14,2) := 0;
  v_sale record;
  l jsonb;
  v_qty numeric; v_price numeric; v_sold numeric; v_done numeric;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if public.my_role() not in ('admin','manager') then raise exception 'L’avoir est réservé au gérant et au responsable.'; end if;
  -- idempotence : un avoir déjà reçu (même identifiant) n'est pas recréé
  if p_id is not null and exists (select 1 from public.credit_notes where id = p_id and org_id = v_org) then
    return p_id;
  end if;
  v_id := coalesce(p_id, gen_random_uuid());
  select s.* into v_sale from public.sales s where s.id = p_sale and s.org_id = v_org;
  if v_sale is null then raise exception 'Facture introuvable.'; end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then raise exception 'L’avoir doit contenir au moins une ligne.'; end if;
  if length(coalesce(p_note, '')) > 500 then raise exception 'La note ne peut pas dépasser 500 caractères.'; end if;
  for l in select * from jsonb_array_elements(p_lines) loop
    v_qty := (l->>'qty')::numeric;
    if v_qty is null or v_qty <= 0 then raise exception 'Quantité invalide.'; end if;
    select coalesce(sum(sl.qty), 0), coalesce(max(sl.unit_price), 0) into v_sold, v_price
      from public.sale_lines sl where sl.sale_id = p_sale and sl.article_id = (l->>'article_id')::uuid;
    if v_sold = 0 then raise exception 'Cet article ne figure pas sur la facture.'; end if;
    select coalesce(sum(cl.qty), 0) into v_done
      from public.credit_note_lines cl join public.credit_notes cn on cn.id = cl.credit_note_id
      where cn.sale_id = p_sale and cl.article_id = (l->>'article_id')::uuid;
    if v_qty > v_sold - v_done then raise exception 'Quantité supérieure à celle restant sur la facture (%).', v_sold - v_done; end if;
    v_total := v_total + round(v_qty * v_price, 2);
  end loop;
  if v_total <= 0 then raise exception 'Le montant de l’avoir doit être supérieur à zéro.'; end if;
  v_num := public.next_document_number('avoir', 'AV');
  insert into public.credit_notes (id, org_id, number, sale_id, customer_id, total_usd, note, created_by, vat_rate)
  values (v_id, v_org, v_num, p_sale, v_sale.customer_id, v_total, trim(coalesce(p_note, '')), auth.uid(), v_sale.vat_rate);
  insert into public.credit_note_lines (org_id, credit_note_id, article_id, qty, unit_price)
  select v_org, v_id, (x->>'article_id')::uuid, (x->>'qty')::numeric,
    (select max(sl.unit_price) from public.sale_lines sl where sl.sale_id = p_sale and sl.article_id = (x->>'article_id')::uuid)
  from jsonb_array_elements(p_lines) x;
  return v_id;
end;
$function$
;

-- fonction create_customer_deposit(p_customer_id uuid, p_amount numeric, p_received_at date, p_id uuid)
CREATE OR REPLACE FUNCTION public.create_customer_deposit(p_customer_id uuid, p_amount numeric, p_received_at date DEFAULT CURRENT_DATE, p_id uuid DEFAULT gen_random_uuid())
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_existing public.customer_deposits%rowtype;
  v_number integer;
  v_amount numeric := round(coalesce(p_amount, 0), 2);
  v_debt numeric := 0;
  v_role text := public.my_role();
  v_received_at date := coalesce(p_received_at, current_date);
begin
  -- idempotence hors ligne : une opération déjà reçue (même identifiant) n'est pas recréée.
  if p_id is not null and exists (select 1 from public.customer_deposits t where t.id = p_id) then return p_id; end if;
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier','comptable'), true) then
    raise exception 'Vous n’avez pas le droit d’enregistrer un acompte.';
  end if;
  if p_id is null then raise exception 'Identifiant de dépôt manquant.'; end if;
  if v_amount <= 0 then raise exception 'Le montant doit être supérieur à zéro.'; end if;

  -- Une réponse perdue peut provoquer une nouvelle tentative après la validation du dépôt.
  select * into v_existing from public.customer_deposits where id = p_id;
  if found then
    if v_existing.org_id = public.my_org() and v_existing.customer_id = p_customer_id
       and v_existing.amount = v_amount and v_existing.received_at = v_received_at then
      return v_existing.id;
    end if;
    raise exception 'Cet identifiant de dépôt est déjà utilisé.';
  end if;

  perform 1 from public.customers where id = p_customer_id and org_id = public.my_org() for update;
  if not found then raise exception 'Client introuvable dans votre entreprise.'; end if;

  select coalesce(sum(balance), 0) into v_debt from (
    select greatest(coalesce(sum(l.qty * l.unit_price), 0) - coalesce(s.paid, 0), 0) as balance
    from public.sales s left join public.sale_lines l on l.sale_id = s.id and l.org_id = s.org_id
    where s.org_id = public.my_org() and s.customer_id = p_customer_id and s.payment = 'credit'
    group by s.id, s.paid
  ) open_sales;
  if v_debt > 0.005 then
    raise exception 'Dépôt impossible : ce client doit d’abord régler sa dette restante de %.', to_char(v_debt, 'FM999,999,990.00');
  end if;

  insert into public.customer_deposit_counters(org_id, last_number) values (public.my_org(), 1)
    on conflict (org_id) do update set last_number = customer_deposit_counters.last_number + 1
    returning last_number into v_number;
  insert into public.customer_deposits(id, org_id, customer_id, receipt_number, amount, remaining, received_at, created_by)
  values (p_id, public.my_org(), p_customer_id, 'AC-' || lpad(v_number::text, 6, '0'), v_amount, v_amount, v_received_at, auth.uid());
  return p_id;
end $function$
;

-- fonction delete_customer_deposit(p_id uuid)
-- Suppression d'un acompte jamais utilisé (26 novembre 2026). Mêmes garde-fous que
-- create_customer_deposit ; voir supabase/migrations/20261126000000_supprimer_acompte.sql.
CREATE OR REPLACE FUNCTION public.delete_customer_deposit(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_row public.customer_deposits%rowtype;
  v_role text := public.my_role();
begin
  if auth.uid() is null then raise exception 'Connexion requise pour cette action.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then
    raise exception 'Vous n’avez pas le droit de supprimer un acompte.';
  end if;
  if p_id is null then raise exception 'Identifiant de l’acompte manquant.'; end if;

  select * into v_row from public.customer_deposits where id = p_id and org_id = public.my_org();
  if not found then raise exception 'Acompte introuvable.'; end if;

  if exists (select 1 from public.sale_payments where customer_deposit_id = p_id) then
    raise exception 'Cet acompte est utilisé par une facture : il ne peut pas être supprimé.';
  end if;
  if coalesce(v_row.remaining, 0) < coalesce(v_row.amount, 0) then
    raise exception 'Cet acompte a déjà été utilisé : il ne peut pas être supprimé.';
  end if;

  delete from public.customer_deposits where id = p_id and org_id = public.my_org();
end;
$function$
;

-- fonction refund_customer_deposit(p_id uuid, p_amount numeric, p_note text)
-- Remboursement partiel ou complet d'un acompte client (solde disponible). On ne
-- modifie pas le montant initial ni le reçu : on diminue seulement le solde restant.
-- Aucun mouvement de caisse ni de stock n'est créé.
CREATE OR REPLACE FUNCTION public.refund_customer_deposit(p_id uuid, p_amount numeric, p_note text DEFAULT ''::text)
 RETURNS numeric
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_row public.customer_deposits%rowtype;
  v_role text := public.my_role();
  v_amount numeric := round(coalesce(p_amount, 0), 2);
begin
  if auth.uid() is null then raise exception 'Connexion requise pour cette action.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then
    raise exception 'Vous n’avez pas le droit de rembourser un acompte.';
  end if;
  if p_id is null then raise exception 'Identifiant de l’acompte manquant.'; end if;
  if v_amount <= 0 then raise exception 'Le montant du remboursement doit être supérieur à zéro.'; end if;

  select * into v_row from public.customer_deposits where id = p_id and org_id = public.my_org() for update;
  if not found then raise exception 'Acompte introuvable.'; end if;
  if v_amount > coalesce(v_row.remaining, 0) + 0.005 then
    raise exception 'Le remboursement dépasse le solde disponible de cet acompte (%).', v_row.remaining;
  end if;

  update public.customer_deposits
  set remaining = greatest(round(coalesce(remaining, 0) - v_amount, 2), 0)
  where id = p_id and org_id = public.my_org();
  return v_amount;
end $function$
;

-- fonction refund_customer_opening_balance(p_id uuid, p_amount numeric, p_kind text)
-- Remboursement partiel ou complet d'un solde d'ouverture (dette ou acompte).
-- Diminue uniquement remaining_debt ou remaining_deposit. Aucune vente fictive,
-- aucun dépôt de caisse, aucun mouvement de stock.
CREATE OR REPLACE FUNCTION public.refund_customer_opening_balance(p_id uuid, p_amount numeric, p_kind text DEFAULT 'deposit'::text)
 RETURNS numeric
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_row public.customer_opening_balances%rowtype;
  v_role text := public.my_role();
  v_amount numeric := round(coalesce(p_amount, 0), 2);
  v_kind text := lower(coalesce(p_kind, 'deposit'));
begin
  if auth.uid() is null then raise exception 'Connexion requise pour cette action.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then
    raise exception 'Vous n’avez pas le droit d’enregistrer ce remboursement.';
  end if;
  if p_id is null then raise exception 'Identifiant du solde d’ouverture manquant.'; end if;
  if v_amount <= 0 then raise exception 'Le montant du remboursement doit être supérieur à zéro.'; end if;
  if v_kind not in ('deposit', 'debt') then raise exception 'Type de remboursement invalide.'; end if;

  select * into v_row from public.customer_opening_balances where id = p_id and org_id = public.my_org() for update;
  if not found then raise exception 'Solde d’ouverture introuvable.'; end if;

  if v_kind = 'debt' then
    if v_amount > coalesce(v_row.remaining_debt, 0) + 0.005 then
      raise exception 'Le remboursement dépasse le solde restant de cette dette (%).', v_row.remaining_debt;
    end if;
    update public.customer_opening_balances
    set remaining_debt = greatest(round(coalesce(remaining_debt, 0) - v_amount, 2), 0), updated_at = now(), version = coalesce(version, 1) + 1
    where id = p_id and org_id = public.my_org();
  else
    if v_amount > coalesce(v_row.remaining_deposit, 0) + 0.005 then
      raise exception 'Le remboursement dépasse le solde disponible de cet acompte (%).', v_row.remaining_deposit;
    end if;
    update public.customer_opening_balances
    set remaining_deposit = greatest(round(coalesce(remaining_deposit, 0) - v_amount, 2), 0), updated_at = now(), version = coalesce(version, 1) + 1
    where id = p_id and org_id = public.my_org();
  end if;
  return v_amount;
end $function$
;

-- fonction create_customer_return(p_sale uuid, p_lines jsonb, p_note text, p_credit boolean, p_id uuid)
CREATE OR REPLACE FUNCTION public.create_customer_return(p_sale uuid, p_lines jsonb, p_note text DEFAULT ''::text, p_credit boolean DEFAULT false, p_id uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org(); v_role text := public.my_role(); v_id uuid; v_num text; v_sale record;
  v_total numeric(14,2) := 0; l jsonb; v_qty numeric; v_sold numeric; v_price numeric; v_before numeric;
  v_note_id uuid;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then raise exception 'Vous ne pouvez pas enregistrer de retour.'; end if;
  -- idempotence : un retour déjà reçu (même identifiant) n'est pas recréé et le stock n'est pas remis deux fois
  if p_id is not null and exists (select 1 from public.customer_returns where id = p_id and org_id = v_org) then
    return p_id;
  end if;
  v_id := coalesce(p_id, gen_random_uuid());
  select s.* into v_sale from public.sales s where s.id = p_sale and s.org_id = v_org;
  if v_sale is null then raise exception 'Facture introuvable.'; end if;
  if v_role = 'facturier' and public.my_shop() is distinct from v_sale.warehouse_id then raise exception 'Vous ne pouvez enregistrer un retour que pour votre boutique.'; end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then raise exception 'Le retour doit contenir au moins un article.'; end if;
  for l in select * from jsonb_array_elements(p_lines) loop
    v_qty := (l->>'qty')::numeric;
    if v_qty is null or v_qty <= 0 then raise exception 'Quantité invalide.'; end if;
    select coalesce(sum(sl.qty),0), coalesce(max(sl.unit_price),0) into v_sold, v_price from public.sale_lines sl where sl.sale_id = p_sale and sl.article_id = (l->>'article_id')::uuid;
    if v_sold = 0 then raise exception 'Cet article ne figure pas sur la facture.'; end if;
    select coalesce(sum(rl.qty),0) into v_before from public.customer_return_lines rl join public.customer_returns r on r.id = rl.return_id where r.sale_id = p_sale and rl.article_id = (l->>'article_id')::uuid;
    if v_qty > v_sold - v_before then raise exception 'Quantité supérieure à celle restant à retourner (%).', v_sold - v_before; end if;
    v_total := v_total + round(v_qty * v_price, 2);
  end loop;
  v_num := public.next_document_number('retour_client', 'RET');
  insert into public.customer_returns (id, org_id, number, sale_id, warehouse_id, total_usd, note, created_by, vat_rate)
  values (v_id, v_org, v_num, p_sale, v_sale.warehouse_id, v_total, trim(coalesce(p_note,'')), auth.uid(), v_sale.vat_rate);
  insert into public.customer_return_lines (org_id, return_id, article_id, qty, unit_price)
  select v_org, v_id, (x->>'article_id')::uuid, (x->>'qty')::numeric, (select max(sl.unit_price) from public.sale_lines sl where sl.sale_id = p_sale and sl.article_id = (x->>'article_id')::uuid) from jsonb_array_elements(p_lines) x;
  insert into public.stock_moves (org_id, article_id, qty, reason, ref_id, warehouse_id)
  select v_org, (x->>'article_id')::uuid, (x->>'qty')::numeric, 'client_return', v_id, v_sale.warehouse_id from jsonb_array_elements(p_lines) x;
  if p_credit and v_role in ('admin','manager') then
    v_note_id := public.create_credit_note(p_sale, p_lines, 'Retour ' || v_num || '. ' || trim(coalesce(p_note,'')));
    -- Lien explicite retour → avoir : le journal n'annulera ce retour qu'une fois.
    update public.credit_notes set return_id = v_id where id = v_note_id;
  end if;
  return v_id;
end;
$function$
;

-- fonction create_inventory(p_warehouse uuid)
CREATE OR REPLACE FUNCTION public.create_inventory(p_warehouse uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid := public.my_org();
  v_id uuid;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(public.my_role() not in ('admin', 'manager'), true) then
    raise exception 'Seul le gérant ou le responsable peut ouvrir un inventaire.';
  end if;
  if not exists (select 1 from public.warehouses w where w.id = p_warehouse and w.org_id = v_org and w.active) then
    raise exception 'Dépôt introuvable ou inactif.';
  end if;

  -- Un seul brouillon par dépôt : on reprend celui qui existe déjà.
  select i.id into v_id from public.inventories i
  where i.org_id = v_org and i.warehouse_id = p_warehouse and i.status = 'draft'
  order by i.created_at desc limit 1;
  if v_id is not null then return v_id; end if;

  insert into public.inventories (org_id, warehouse_id, created_by)
  values (v_org, p_warehouse, auth.uid())
  returning id into v_id;

  insert into public.inventory_lines (org_id, inventory_id, article_id, theoretical)
  select v_org, v_id, a.id, coalesce(ws.qty, 0)
  from public.articles a
  left join public.warehouse_stock ws
    on ws.article_id = a.id and ws.warehouse_id = p_warehouse and ws.org_id = v_org
  where a.org_id = v_org and a.archived_at is null;

  return v_id;
end;
$function$
;

-- fonction create_proforma(p_customer uuid, p_customer_label text, p_lines jsonb, p_note text, p_valid_until date, p_warehouse uuid)
CREATE OR REPLACE FUNCTION public.create_proforma(p_customer uuid, p_customer_label text, p_lines jsonb, p_note text DEFAULT ''::text, p_valid_until date DEFAULT NULL::date, p_warehouse uuid DEFAULT NULL::uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  v_role text := public.my_role();
  v_wh uuid := coalesce(p_warehouse, public.default_warehouse());
  v_id uuid := gen_random_uuid();
  v_num text;
  v_total numeric(14,2) := 0;
  l jsonb;
  v_qty numeric; v_price numeric;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then raise exception 'Vous ne pouvez pas créer de proforma.'; end if;
  if v_role = 'facturier' and public.my_shop() is distinct from v_wh then raise exception 'Vous ne pouvez créer des proformas que pour votre boutique.'; end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then raise exception 'Le proforma doit contenir au moins un article.'; end if;
  if length(coalesce(p_note, '')) > 500 then raise exception 'La note ne peut pas dépasser 500 caractères.'; end if;
  for l in select * from jsonb_array_elements(p_lines) loop
    v_qty := (l->>'qty')::numeric; v_price := (l->>'unit_price')::numeric;
    if v_qty is null or v_qty <= 0 then raise exception 'Quantité invalide.'; end if;
    if v_price is null or v_price < 0 then raise exception 'Prix invalide.'; end if;
    if not exists (select 1 from public.articles a where a.id = (l->>'article_id')::uuid and a.org_id = v_org) then raise exception 'Article introuvable.'; end if;
    v_total := v_total + round(v_qty * v_price, 2);
  end loop;
  v_num := public.next_document_number('proforma', 'PRO');
  insert into public.proformas (id, org_id, warehouse_id, number, customer_id, customer_label, valid_until, total_usd, note, status, created_by)
  values (v_id, v_org, v_wh, v_num, p_customer, nullif(trim(coalesce(p_customer_label, '')), ''), p_valid_until, v_total, trim(coalesce(p_note, '')), 'draft', auth.uid());
  insert into public.proforma_lines (org_id, proforma_id, article_id, qty, unit_price)
  select v_org, v_id, (x->>'article_id')::uuid, (x->>'qty')::numeric, (x->>'unit_price')::numeric from jsonb_array_elements(p_lines) x;
  return v_id;
end;
$function$
;

-- fonction create_purchase(p_supplier uuid, p_number text, p_date date, p_lines jsonb, p_id uuid, p_usd_cdf numeric, p_warehouse uuid, p_vat_rate numeric)
CREATE OR REPLACE FUNCTION public.create_purchase(p_supplier uuid, p_number text, p_date date, p_lines jsonb, p_id uuid DEFAULT NULL::uuid, p_usd_cdf numeric DEFAULT NULL::numeric, p_warehouse uuid DEFAULT NULL::uuid, p_vat_rate numeric DEFAULT NULL::numeric)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_id uuid := coalesce(p_id, gen_random_uuid());
  v_line record;
  v_wh uuid;
  v_role text := public.my_role();
begin
  -- idempotence hors ligne : une opération déjà reçue (même identifiant) n'est pas recréée.
  if p_id is not null and exists (select 1 from public.purchases t where t.id = p_id) then return p_id; end if;
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if v_role = 'facturier' then
    if p_warehouse is null or p_warehouse is distinct from public.my_shop() then raise exception 'Vous ne pouvez enregistrer une entrée de stock que dans votre dépôt.'; end if;
    if not coalesce((select uw.can_receive_stock from public.user_warehouses uw where uw.user_id = auth.uid() and uw.warehouse_id = p_warehouse), false) then
      raise exception 'Votre gérant ne vous a pas autorisé à enregistrer les entrées de stock. Demandez-lui de cocher l’option dans Paramètres.';
    end if;
  elsif coalesce(v_role not in ('admin','manager'), true) then raise exception 'Vous n’avez pas le droit d’enregistrer un achat.'; end if;
  if p_vat_rate is not null and (p_vat_rate < 0 or p_vat_rate > 100) then raise exception 'Taux de TVA invalide (entre 0 et 100).'; end if;
  if p_id is not null and exists (select 1 from public.purchases where id = p_id and org_id = public.my_org()) then return p_id; end if;
  if p_supplier is null or not exists (select 1 from public.suppliers where id = p_supplier and org_id = public.my_org()) then
    raise exception 'Fournisseur introuvable dans votre entreprise.';
  end if;
  if jsonb_array_length(coalesce(p_lines, '[]'::jsonb)) = 0 then raise exception 'Ajoutez au moins une ligne.'; end if;
  if (select count(*) from jsonb_array_elements(p_lines) l
      join public.articles a on a.id = (l->>'article_id')::uuid and a.org_id = public.my_org()) <> jsonb_array_length(p_lines) then
    raise exception 'Un article est introuvable dans votre entreprise.';
  end if;

  if p_warehouse is not null and not exists (select 1 from public.warehouses where id = p_warehouse and org_id = public.my_org() and active) then
    raise exception 'Dépôt introuvable ou inactif.';
  end if;
  v_wh := coalesce(p_warehouse, public.default_warehouse());
  insert into public.purchases(id, supplier_id, number, bought_at, usd_cdf, warehouse_id, vat_rate)
  values (v_id, p_supplier, coalesce(nullif(trim(coalesce(p_number, '')), ''), public.next_document_number('purchase', 'ACH')), coalesce(p_date, current_date), coalesce(p_usd_cdf, (select usd_cdf from public.settings limit 1)), v_wh, coalesce(p_vat_rate, public.current_vat_rate()));
  insert into public.purchase_lines(purchase_id, article_id, qty, unit_cost)
  select v_id, (l->>'article_id')::uuid, (l->>'qty')::numeric, (l->>'unit_cost')::numeric
  from jsonb_array_elements(p_lines) l
  join public.articles a on a.id = (l->>'article_id')::uuid and a.org_id = public.my_org();
  return v_id;
end $function$
;

-- fonction create_purchase_order(p_supplier uuid, p_warehouse uuid, p_lines jsonb, p_note text, p_expected date)
CREATE OR REPLACE FUNCTION public.create_purchase_order(p_supplier uuid, p_warehouse uuid, p_lines jsonb, p_note text DEFAULT ''::text, p_expected date DEFAULT NULL::date)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_org uuid := public.my_org(); v_id uuid := gen_random_uuid(); v_num text; v_total numeric(14,2) := 0; l jsonb; v_qty numeric; v_cost numeric;
begin
  if auth.uid() is null or v_org is null or public.my_role() not in ('admin','manager') then raise exception 'Réservé au gérant et au responsable.'; end if;
  if not exists (select 1 from public.warehouses w where w.id = p_warehouse and w.org_id = v_org) then raise exception 'Dépôt introuvable.'; end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then raise exception 'Le bon doit contenir au moins un article.'; end if;
  for l in select * from jsonb_array_elements(p_lines) loop
    v_qty := (l->>'qty')::numeric; v_cost := (l->>'unit_cost')::numeric;
    if v_qty is null or v_qty <= 0 then raise exception 'Quantité invalide.'; end if;
    if v_cost is null or v_cost < 0 then raise exception 'Prix invalide.'; end if;
    if not exists (select 1 from public.articles a where a.id = (l->>'article_id')::uuid and a.org_id = v_org) then raise exception 'Article introuvable.'; end if;
    v_total := v_total + round(v_qty * v_cost, 2);
  end loop;
  v_num := public.next_document_number('bon_commande', 'BC');
  insert into public.purchase_orders (id, org_id, number, supplier_id, warehouse_id, expected_on, total_usd, note)
  values (v_id, v_org, v_num, p_supplier, p_warehouse, p_expected, v_total, trim(coalesce(p_note, '')));
  insert into public.purchase_order_lines (org_id, order_id, article_id, qty, unit_cost)
  select v_org, v_id, (x->>'article_id')::uuid, (x->>'qty')::numeric, (x->>'unit_cost')::numeric from jsonb_array_elements(p_lines) x;
  return v_id;
end; $function$
;

-- fonction create_sale(p_customer uuid, p_number text, p_date date, p_lines jsonb, p_id uuid, p_usd_cdf numeric, p_customer_label text, p_payment text, p_paid numeric, p_deposit_id uuid, p_advance_amount numeric, p_warehouse uuid, p_vat_rate numeric)
CREATE OR REPLACE FUNCTION public.create_sale(p_customer uuid, p_number text, p_date date, p_lines jsonb, p_id uuid DEFAULT NULL::uuid, p_usd_cdf numeric DEFAULT NULL::numeric, p_customer_label text DEFAULT NULL::text, p_payment text DEFAULT 'cash'::text, p_paid numeric DEFAULT NULL::numeric, p_deposit_id uuid DEFAULT NULL::uuid, p_advance_amount numeric DEFAULT 0, p_warehouse uuid DEFAULT NULL::uuid, p_vat_rate numeric DEFAULT NULL::numeric)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  sid uuid;
  r record;
  total numeric := 0;
  v_initial numeric := 0;
  v_advance numeric := round(coalesce(p_advance_amount, 0), 2);
  v_deposit public.customer_deposits%rowtype;
  v_wh uuid;
  r_wh record;
begin
  -- idempotence hors ligne : une vente déjà reçue n'est pas recréée.
  if p_id is not null and exists (select 1 from public.sales s where s.id = p_id and s.org_id = public.my_org()) then return p_id; end if;
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if coalesce(public.my_role() not in ('admin','manager','facturier'), true) then raise exception 'Vous n’avez pas le droit de créer une facture.'; end if;
  if p_id is not null and exists (select 1 from sales where id = p_id and org_id = public.my_org()) then return p_id; end if;
  if jsonb_array_length(coalesce(p_lines,'[]'::jsonb))=0 then raise exception 'Ajoutez au moins une ligne.'; end if;
  if exists (select 1 from jsonb_array_elements(p_lines) l where coalesce((l->>'discount_pct')::numeric,0) > 0) and not coalesce((select o.discounts_enabled from public.organizations o where o.id = public.my_org()), false) then raise exception 'Les remises ne sont pas activées dans les paramètres de votre entreprise.'; end if;
  if exists (select 1 from jsonb_array_elements(p_lines) l where coalesce((l->>'discount_pct')::numeric,0) < 0 or coalesce((l->>'discount_pct')::numeric,0) > 100) then raise exception 'La remise doit être comprise entre 0 et 100 %%.'; end if;
  if public.my_role() = 'facturier' and exists (select 1 from jsonb_array_elements(p_lines) l where coalesce((l->>'discount_pct')::numeric,0) > 10) then raise exception 'Un facturier ne peut pas accorder plus de 10 %% de remise. Demandez au gérant.'; end if;
  if coalesce(p_payment,'cash') not in ('cash','credit') then raise exception 'Mode de paiement invalide.'; end if;
  if p_vat_rate is not null and (p_vat_rate < 0 or p_vat_rate > 100) then raise exception 'Taux de TVA invalide (entre 0 et 100).'; end if;
  if p_payment = 'credit' and p_customer is null then raise exception 'Choisissez un client dans la liste pour une facture à crédit.'; end if;
  if v_advance < 0 then raise exception 'Le montant de l’acompte utilisé est invalide.'; end if;
  if v_advance > 0 and (p_customer is null or p_deposit_id is null) then
    raise exception 'Sélectionnez un acompte du client à imputer sur cette facture.';
  end if;
  if p_customer is not null and not exists (select 1 from public.customers where id = p_customer and org_id = public.my_org()) then
    raise exception 'Client introuvable dans votre entreprise.';
  end if;
  -- Dépôt de sortie : celui choisi (actif, de l'entreprise) ou le dépôt principal.
  if p_warehouse is not null and not exists (select 1 from public.warehouses where id = p_warehouse and org_id = public.my_org() and active) then
    raise exception 'Dépôt introuvable ou inactif.';
  end if;
  v_wh := coalesce(p_warehouse, public.default_warehouse());
  if public.my_shop() = '00000000-0000-0000-0000-000000000000'::uuid then raise exception 'Aucune boutique n’est attribuée à votre compte. Demandez au gérant de vous en attribuer une.'; end if;
  if public.my_shop() is not null and v_wh is distinct from public.my_shop() then raise exception 'Vous ne pouvez vendre que dans votre boutique.'; end if;
  if p_payment = 'credit' then perform 1 from public.customers where id = p_customer and org_id = public.my_org() for update; end if;
  if (select count(*) from jsonb_array_elements(p_lines) l join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=public.my_org()) <> jsonb_array_length(p_lines) then
    raise exception 'Un article est introuvable dans votre entreprise.';
  end if;
  for r in select distinct (l->>'article_id') as aid from jsonb_array_elements(p_lines) l order by 1 loop
    perform pg_advisory_xact_lock(hashtextextended(r.aid, 0));
  end loop;
  for r_wh in select a.name, coalesce(s.qty, 0) as dispo
           from jsonb_array_elements(p_lines) l
           join public.articles a on a.id = (l->>'article_id')::uuid and a.org_id = public.my_org()
           left join public.warehouse_stock s on s.article_id = a.id and s.warehouse_id = v_wh
           group by a.id, a.name, s.qty
           having sum((l->>'qty')::numeric) > coalesce(s.qty, 0) loop
    raise exception 'Stock insuffisant dans ce dépôt pour % : % disponible(s).', r_wh.name, r_wh.dispo;
  end loop;
  for r in select a.name, a.stock from jsonb_array_elements(p_lines) l join articles a on a.id=(l->>'article_id')::uuid and a.org_id=public.my_org()
    group by a.id,a.name,a.stock having sum((l->>'qty')::numeric) > a.stock loop
    raise exception 'Stock insuffisant pour % : % disponible(s).', r.name, r.stock;
  end loop;
  select coalesce(sum((l->>'qty')::numeric * (l->>'unit_price')::numeric), 0) into total from jsonb_array_elements(p_lines) l;
  v_initial := case when coalesce(p_payment,'cash') = 'cash' then greatest(total - v_advance, 0) else least(greatest(coalesce(p_paid,0),0), total) end;
  if v_initial + v_advance > total then raise exception 'Les montants versé et imputé dépassent le total de la facture.'; end if;
  if v_advance > 0 then
    select * into v_deposit from public.customer_deposits
    where id = p_deposit_id and org_id = public.my_org() and customer_id = p_customer for update;
    if found then
      if v_advance > v_deposit.remaining then raise exception 'Le montant imputé dépasse le solde de l’acompte (%).', v_deposit.remaining; end if;
    else
      -- Acompte issu d’un solde d’ouverture (remaining_deposit) : accepté comme source d’imputation.
      perform 1 from public.customer_opening_balances
      where id = p_deposit_id and org_id = public.my_org() and customer_id = p_customer and remaining_deposit >= v_advance
      for update;
      if not found then raise exception 'Acompte introuvable pour ce client.'; end if;
    end if;
  end if;
  sid := coalesce(p_id, gen_random_uuid());
  insert into sales(id, customer_id, customer_label, number, sold_at, usd_cdf, payment, paid, warehouse_id, vat_rate)
    values (sid, p_customer, nullif(trim(coalesce(p_customer_label,'')), ''),
      coalesce(p_number, public.next_invoice_number()), coalesce(p_date, current_date),
      coalesce(p_usd_cdf, (select s.usd_cdf from public.settings s where s.org_id = public.my_org())), coalesce(p_payment,'cash'), v_initial + v_advance, v_wh, coalesce(p_vat_rate, public.current_vat_rate()));
  insert into sale_lines(sale_id, article_id, qty, unit_price, discount_pct)
    select sid, (l->>'article_id')::uuid, (l->>'qty')::numeric, (l->>'unit_price')::numeric, coalesce((l->>'discount_pct')::numeric,0) from jsonb_array_elements(p_lines) l
    join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=public.my_org();
  if v_initial > 0 and p_payment = 'credit' then
    insert into public.sale_payments(org_id, sale_id, amount, paid_at, kind, created_by)
    values (public.my_org(), sid, v_initial, coalesce(p_date,current_date), 'initial', auth.uid());
  end if;
  if v_advance > 0 then
    if v_deposit.id is not null then
      update public.customer_deposits set remaining = remaining - v_advance where id = v_deposit.id;
      insert into public.sale_payments(org_id, sale_id, amount, paid_at, kind, created_by, customer_deposit_id)
      values (public.my_org(), sid, v_advance, coalesce(p_date,current_date), 'advance', auth.uid(), v_deposit.id);
    else
      update public.customer_opening_balances
      set remaining_deposit = remaining_deposit - v_advance, updated_at = now()
      where id = p_deposit_id and org_id = public.my_org() and customer_id = p_customer;
      insert into public.sale_payments(org_id, sale_id, amount, paid_at, kind, created_by)
      values (public.my_org(), sid, v_advance, coalesce(p_date,current_date), 'advance', auth.uid());
    end if;
  end if;
  return sid;
end $function$
;

-- fonction create_stock_lot(p_warehouse uuid, p_article uuid, p_lot text, p_expiry date, p_qty numeric, p_note text)
CREATE OR REPLACE FUNCTION public.create_stock_lot(p_warehouse uuid, p_article uuid, p_lot text, p_expiry date, p_qty numeric, p_note text DEFAULT ''::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_org uuid := public.my_org(); v_id uuid := gen_random_uuid();
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager') then raise exception 'Réservé au gérant et au responsable.'; end if;
  if p_qty is null or p_qty <= 0 then raise exception 'Quantité invalide.'; end if;
  if not exists (select 1 from public.warehouses w where w.id = p_warehouse and w.org_id = v_org) then raise exception 'Dépôt introuvable.'; end if;
  if not exists (select 1 from public.articles a where a.id = p_article and a.org_id = v_org) then raise exception 'Article introuvable.'; end if;
  insert into public.stock_lots (id, org_id, warehouse_id, article_id, lot_number, expiry_date, qty_left)
  values (v_id, v_org, p_warehouse, p_article, trim(p_lot), p_expiry, p_qty);
  insert into public.stock_moves (org_id, article_id, qty, reason, ref_id, warehouse_id)
  values (v_org, p_article, p_qty, 'adjustment', v_id, p_warehouse);
  return v_id;
end; $function$
;

-- fonction create_supplier_return(p_warehouse uuid, p_supplier uuid, p_lines jsonb, p_note text)
CREATE OR REPLACE FUNCTION public.create_supplier_return(p_warehouse uuid, p_supplier uuid, p_lines jsonb, p_note text DEFAULT ''::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org(); v_id uuid := gen_random_uuid(); v_num text; l jsonb; v_qty numeric; v_have numeric;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if public.my_role() not in ('admin','manager') then raise exception 'Réservé au gérant et au responsable.'; end if;
  if not exists (select 1 from public.warehouses w where w.id = p_warehouse and w.org_id = v_org) then raise exception 'Dépôt introuvable.'; end if;
  if jsonb_typeof(p_lines) <> 'array' or jsonb_array_length(p_lines) = 0 then raise exception 'Le retour doit contenir au moins un article.'; end if;
  for l in select * from jsonb_array_elements(p_lines) loop
    v_qty := (l->>'qty')::numeric;
    if v_qty is null or v_qty <= 0 then raise exception 'Quantité invalide.'; end if;
    select coalesce(ws.qty,0) into v_have from public.warehouse_stock ws where ws.warehouse_id = p_warehouse and ws.article_id = (l->>'article_id')::uuid;
    if coalesce(v_have,0) < v_qty then raise exception 'Stock insuffisant dans ce dépôt (disponible : %).', coalesce(v_have,0); end if;
  end loop;
  v_num := public.next_document_number('retour_fournisseur', 'RFO');
  insert into public.supplier_returns (id, org_id, number, warehouse_id, supplier_id, note, created_by)
  values (v_id, v_org, v_num, p_warehouse, p_supplier, trim(coalesce(p_note,'')), auth.uid());
  insert into public.supplier_return_lines (org_id, return_id, article_id, qty, unit_cost)
  select v_org, v_id, (x->>'article_id')::uuid, (x->>'qty')::numeric, coalesce((select a.price_buy from public.articles a where a.id = (x->>'article_id')::uuid), 0) from jsonb_array_elements(p_lines) x;
  insert into public.stock_moves (org_id, article_id, qty, reason, ref_id, warehouse_id)
  select v_org, (x->>'article_id')::uuid, -(x->>'qty')::numeric, 'supplier_return', v_id, p_warehouse from jsonb_array_elements(p_lines) x;
  return v_id;
end;
$function$
;

-- fonction create_transfer(p_from uuid, p_to uuid, p_destination text, p_date date, p_lines jsonb, p_id uuid, p_note text)
CREATE OR REPLACE FUNCTION public.create_transfer(p_from uuid, p_to uuid, p_destination text, p_date date, p_lines jsonb, p_id uuid DEFAULT NULL::uuid, p_note text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare tid uuid; r record; num text; v_org uuid;
begin
  if p_id is not null and exists (select 1 from transfers where id = p_id) then return p_id; end if;
  if p_from is null or p_to is null or p_from = p_to then
    raise exception 'Choisissez deux dépôts différents.';
  end if;
  select org_id into v_org from warehouses where id = p_from;
  if v_org is null or not exists (select 1 from warehouses where id = p_to and org_id = v_org) then
    raise exception 'Les dépôts doivent appartenir à la même entreprise.';
  end if;
  if nullif(trim(coalesce(p_destination,'')),'') is null then raise exception 'Indiquez le vendeur ou la destination.'; end if;
  if jsonb_array_length(coalesce(p_lines,'[]'::jsonb)) = 0 then raise exception 'Ajoutez au moins un produit.'; end if;

  for r in select distinct (l->>'article_id') as aid from jsonb_array_elements(p_lines) l order by 1 loop
    perform pg_advisory_xact_lock(hashtextextended(r.aid, 0));
  end loop;

  -- Stock du dépôt d'origine
  for r in
    select a.name, coalesce(s.qty, 0) as dispo
    from jsonb_array_elements(p_lines) l
    join articles a on a.id = (l->>'article_id')::uuid
    left join warehouse_stock s on s.article_id = a.id and s.warehouse_id = p_from
    group by a.id, a.name, s.qty
    having sum((l->>'qty')::numeric) > coalesce(s.qty, 0)
  loop
    raise exception 'Stock insuffisant dans le dépôt d’origine pour % : % disponible(s).', r.name, r.dispo;
  end loop;

  num := public.next_document_number('transfer', 'TRF');
  tid := coalesce(p_id, gen_random_uuid());
  insert into transfers(id, number, destination, note, moved_at, from_warehouse_id, to_warehouse_id)
    values(tid, num, trim(p_destination), nullif(trim(coalesce(p_note,'')),''),
           coalesce(p_date, current_date), p_from, p_to);
  insert into transfer_lines(transfer_id, article_id, qty)
    select tid, (l->>'article_id')::uuid, (l->>'qty')::numeric from jsonb_array_elements(p_lines) l;
  return tid;
end
$function$
;

-- fonction create_warehouse_transfer(p_from uuid, p_to uuid, p_date date, p_lines jsonb, p_note text)
CREATE OR REPLACE FUNCTION public.create_warehouse_transfer(p_from uuid, p_to uuid, p_date date, p_lines jsonb, p_note text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid := public.my_org();
  v_role text := public.my_role();
  v_tid uuid := gen_random_uuid();
  v_num text;
  v_dest text;
  r record;
begin
  if public.my_role() = 'facturier' and not coalesce((select uw.can_transfer_all from public.user_warehouses uw where uw.user_id = auth.uid()), false) and p_from is distinct from public.my_shop() then
    raise exception 'Vous ne pouvez transférer que depuis votre boutique. Demandez au gérant l’autorisation de transférer depuis les autres dépôts.';
  end if;
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then raise exception 'Vous n’avez pas le droit de transférer du stock.'; end if;
  if p_from is null or p_to is null or p_from = p_to then raise exception 'Choisissez deux dépôts différents.'; end if;
  if jsonb_array_length(coalesce(p_lines, '[]'::jsonb)) = 0 then raise exception 'Ajoutez au moins un produit.'; end if;
  if (select count(*) from jsonb_array_elements(p_lines) l join public.articles a on a.id = (l->>'article_id')::uuid and a.org_id = v_org and a.org_id = v_org) <> jsonb_array_length(p_lines) then raise exception 'Un produit est introuvable dans votre entreprise.'; end if;
  if exists (select 1 from jsonb_array_elements(p_lines) l where coalesce((l->>'qty')::numeric, 0) <= 0) then raise exception 'Chaque quantité doit être supérieure à zéro.'; end if;
  if (select count(*) from public.warehouses where id in (p_from, p_to) and org_id = v_org and active) <> 2 then
    raise exception 'Dépôt introuvable ou inactif.';
  end if;
  select name into v_dest from public.warehouses where id = p_to;
  for r in select distinct (l->>'article_id') as aid from jsonb_array_elements(p_lines) l order by 1 loop
    perform pg_advisory_xact_lock(hashtextextended(r.aid, 0));
  end loop;
  for r in select a.name, coalesce(s.qty, 0) as dispo
           from jsonb_array_elements(p_lines) l
           join public.articles a on a.id = (l->>'article_id')::uuid and a.org_id = v_org
           left join public.warehouse_stock s on s.article_id = a.id and s.warehouse_id = p_from
           group by a.id, a.name, s.qty
           having sum((l->>'qty')::numeric) > coalesce(s.qty, 0) loop
    raise exception 'Stock insuffisant dans le dépôt source pour % : % disponible(s).', r.name, r.dispo;
  end loop;
  v_num := public.next_document_number('transfer', 'TRF');
  insert into public.transfers(id, org_id, number, destination, note, moved_at, from_warehouse_id, to_warehouse_id)
    values (v_tid, v_org, v_num, 'Dépôt : ' || v_dest, nullif(trim(coalesce(p_note, '')), ''), coalesce(p_date, current_date), p_from, p_to);
  insert into public.transfer_lines(org_id, transfer_id, article_id, qty)
    select v_org, v_tid, (l->>'article_id')::uuid, (l->>'qty')::numeric from jsonb_array_elements(p_lines) l;
  return v_tid;
end $function$
;

-- fonction create_worker(p_name text, p_role text, p_kind text, p_usual numeric)
CREATE OR REPLACE FUNCTION public.create_worker(p_name text, p_role text, p_kind text, p_usual numeric)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare wid uuid;
begin
  if my_role() <> 'admin' then raise exception 'Accès réservé au gérant.'; end if;
    if not public.plan_allows('personnel') then raise exception 'Le personnel n’est pas inclus dans votre formule.'; end if;
      if nullif(trim(coalesce(p_name,'')),'') is null then raise exception 'Indiquez le nom.'; end if;
        insert into workers(org_id, name, role_label, pay_kind, usual_amount)
            values (my_org(), trim(p_name), nullif(trim(coalesce(p_role,'')),''), coalesce(p_kind,'fixed'), coalesce(p_usual,0))
                returning id into wid;
                  return wid;
                  end $function$
;

-- fonction credit_sales_all()
CREATE OR REPLACE FUNCTION public.credit_sales_all()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(q.x order by q.sold desc), '[]'::jsonb) from (
    select s.sold_at as sold,
      jsonb_build_object(
        'id', s.id, 'customer_id', s.customer_id, 'number', s.number, 'sold_at', s.sold_at, 'customer_label', s.customer_label,
        'payment', s.payment, 'paid', s.paid,
        'credit_notes_total', (select coalesce(sum(cn.total_usd), 0) from public.credit_notes cn where cn.sale_id = s.id),
        'usd_cdf', s.usd_cdf,
        'customers', (select jsonb_build_object('name', c.name, 'phone', c.phone) from public.customers c where c.id = s.customer_id),
        'sale_lines', coalesce((select jsonb_agg(jsonb_build_object('qty', l.qty, 'unit_price', l.unit_price,
            'articles', (select jsonb_build_object('sku', a.sku, 'name', a.name) from public.articles a where a.id = l.article_id)))
          from public.sale_lines l where l.sale_id = s.id), '[]'::jsonb),
        'sale_payments', coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'amount', p.amount, 'paid_at', p.paid_at, 'kind', p.kind,
            'created_at', p.created_at, 'customer_deposit_id', p.customer_deposit_id,
            'customer_deposits', (select jsonb_build_object('receipt_number', d.receipt_number) from public.customer_deposits d where d.id = p.customer_deposit_id)))
          from public.sale_payments p where p.sale_id = s.id), '[]'::jsonb)
      ) as x
    from public.sales s
    where s.org_id = public.my_org() and s.payment = 'credit'
  ) q
$function$
;

-- fonction customer_debts()
CREATE OR REPLACE FUNCTION public.customer_debts()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_object_agg(k, v), '{}'::jsonb) from (
    select k, sum(d) as v from (
      select coalesce(s.customer_id::text, 'label:' || coalesce(s.customer_label, '')) as k,
             greatest(0, coalesce((select sum(sl.qty * sl.unit_price) from public.sale_lines sl where sl.sale_id = s.id), 0) - coalesce(s.paid, 0) - coalesce((select sum(cn.total_usd) from public.credit_notes cn where cn.sale_id = s.id), 0)) as d
      from public.sales s
      where s.org_id = public.my_org() and s.payment = 'credit'
    ) z group by k
  ) x
$function$
;

-- fonction customer_org()
CREATE OR REPLACE FUNCTION public.customer_org()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select p.org_id
  from public.profiles p
  join public.organizations o on o.id = p.org_id
  where p.id = auth.uid()
    and o.status = 'active'
    and (
      o.expires_at is null
      or o.expires_at >= current_date
    )
$function$
;

-- fonction decide_commercial_document(p_id uuid, p_status text, p_note text)
CREATE OR REPLACE FUNCTION public.decide_commercial_document(p_id uuid, p_status text, p_note text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès plateforme requis.'
      using errcode = '42501';
  end if;

  if p_status not in ('accepte', 'refuse')
    or p_note is null
    or length(trim(p_note)) not between 3 and 1000
  then
    raise exception 'Décision et référence de preuve requises.';
  end if;

  update public.commercial_documents
  set status = p_status,
      decision_note = trim(p_note),
      decided_at = now(),
      decided_by = auth.uid()
  where id = p_id and status = 'brouillon';

  if not found then
    raise exception 'Document absent ou déjà décidé.';
  end if;
end;
$function$
;

-- fonction default_warehouse()
CREATE OR REPLACE FUNCTION public.default_warehouse()
 RETURNS uuid
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select public.warehouse_of_org(public.my_org())
$function$
;

-- fonction delete_company(p_org uuid, p_confirm text)
CREATE OR REPLACE FUNCTION public.delete_company(p_org uuid, p_confirm text)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_name text; v_own uuid; v_actor uuid := auth.uid(); v_email text; t record; n bigint; total bigint := 0; pass int := 0; left_rows bigint;
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur de KaPya.'; end if;
  select name into v_name from public.organizations where id = p_org;
  if v_name is null then raise exception 'Entreprise introuvable.'; end if;
  select org_id into v_own from public.profiles where id = v_actor;
  if v_own = p_org then raise exception 'Vous ne pouvez pas supprimer l’entreprise à laquelle votre compte est rattaché.'; end if;
  if trim(coalesce(p_confirm, '')) <> v_name then raise exception 'Le nom saisi ne correspond pas. Suppression annulée.'; end if;
  select email into v_email from auth.users where id = v_actor;
  insert into public.platform_audit (actor_id, actor_email, target_org, action, detail)
  values (v_actor, v_email, p_org, 'suppression', format('entreprise « %s » supprimée avec toutes ses données', v_name));
  -- Suppression table par table, répétée tant qu'une dépendance bloque : les lignes enfants partent avant les parents.
  loop
    pass := pass + 1;
    left_rows := 0;
    for t in select c.relname as tbl from pg_class c join pg_namespace ns on ns.oid = c.relnamespace
             where ns.nspname = 'public' and c.relkind = 'r' and c.relname <> 'organizations'
               and exists (select 1 from information_schema.columns col where col.table_schema = 'public' and col.table_name = c.relname and col.column_name = 'org_id')
    loop
      begin
        execute format('delete from public.%I where org_id = $1', t.tbl) using p_org;
        get diagnostics n = row_count;
        total := total + n;
      exception when foreign_key_violation then
        left_rows := left_rows + 1;
      end;
    end loop;
    exit when left_rows = 0 or pass >= 12;
  end loop;
  if exists (select 1 from public.profiles where org_id = p_org) then null; end if;
  delete from public.organizations where id = p_org;
  return total::integer;
end; $function$
;

-- fonction delete_worker(p_worker uuid)
CREATE OR REPLACE FUNCTION public.delete_worker(p_worker uuid)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare
  v_rows integer;
begin
  -- Réservé au gérant (rôle admin de son profil)
  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'admin') then
    raise exception 'Réservé au gérant';
  end if;

  if exists (select 1 from public.worker_payments where worker_id = p_worker) then
    update public.workers set active = false where id = p_worker;
    get diagnostics v_rows = row_count;
    if v_rows = 0 then raise exception 'Personne introuvable'; end if;
    return 'archived';
  end if;

  delete from public.workers where id = p_worker;
  get diagnostics v_rows = row_count;
  if v_rows = 0 then raise exception 'Personne introuvable'; end if;
  return 'deleted';
end;
$function$
;

-- fonction find_article_by_barcode(p_code text)
CREATE OR REPLACE FUNCTION public.find_article_by_barcode(p_code text)
 RETURNS TABLE(id uuid, sku text, name text, unit text, price_sell numeric, stock numeric)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select a.id, a.sku, a.name, a.unit, a.price_sell, a.stock from public.articles a
  where a.org_id = public.my_org() and a.barcode = trim(p_code) limit 1
$function$
;

-- fonction freeze_sale_line_cost()
CREATE OR REPLACE FUNCTION public.freeze_sale_line_cost()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if new.unit_cost is null then
    select a.price_buy into new.unit_cost from public.articles a where a.id = new.article_id;
  end if;
  return new;
end;
$function$
;

-- fonction generate_reseller_commission(p_id uuid, p_payment uuid)
CREATE OR REPLACE FUNCTION public.generate_reseller_commission(p_id uuid, p_payment uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_payment public.commercial_payments%rowtype;
  v_org uuid;
  v_currency text;
  v_reseller public.commercial_resellers%rowtype;
  v_label text;
  v_reseller_id uuid;
  v_existing uuid;
  v_amount numeric;
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès plateforme requis.'
      using errcode = '42501';
  end if;

  select * into v_payment
  from public.commercial_payments
  where id = p_payment
  for update;

  if not found or v_payment.voided_at is not null then
    raise exception 'Paiement absent ou annulé.';
  end if;

  select id into v_existing
  from public.reseller_commissions
  where payment_id = p_payment;

  if found then
    return v_existing;
  end if;

  select org_id, currency into v_org, v_currency
  from public.commercial_dues
  where id = v_payment.due_id;

  select client_label, reseller_id
  into v_label, v_reseller_id
  from public.reseller_clients
  where id = v_org
  for share;

  select * into v_reseller
  from public.commercial_resellers
  where id = v_reseller_id and active
  for share;

  if not found then
    raise exception 'Aucun revendeur actif attribué à ce client.';
  end if;

  v_amount := round(
    v_payment.amount * v_reseller.rate / 100,
    2
  );

  if v_amount <= 0 then
    raise exception 'Commission nulle : vérifiez le taux.';
  end if;

  insert into public.reseller_commissions(
    id, payment_id, reseller_id, client_label,
    base_amount, rate, amount, currency, created_by
  )
  values (
    p_id, p_payment, v_reseller.id, v_label,
    v_payment.amount, v_reseller.rate,
    v_amount, v_currency, auth.uid()
  );

  return p_id;
end;
$function$
;

-- fonction guard_admin()
CREATE OR REPLACE FUNCTION public.guard_admin()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  if old.id = auth.uid() and new.role <> 'admin'
     and (select count(*) from public.profiles where org_id = old.org_id and role = 'admin') <= 1 then
    raise exception 'Il doit rester au moins un administrateur.';
  end if;
  return new;
end $function$
;

-- fonction guard_credit_paid_amount()
CREATE OR REPLACE FUNCTION public.guard_credit_paid_amount()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_receipts numeric;
begin
  select coalesce(sum(p.amount), 0) into v_receipts
  from public.sale_payments p where p.sale_id = old.id and p.org_id = old.org_id;
  if new.paid < v_receipts then
    raise exception 'Le montant payé ne peut pas être inférieur aux versements déjà enregistrés.';
  end if;
  return new;
end $function$
;

-- fonction guard_document_org_links()
CREATE OR REPLACE FUNCTION public.guard_document_org_links()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if tg_table_name = 'sales' then
    if new.customer_id is not null and not exists (
      select 1 from public.customers c where c.id = new.customer_id and c.org_id = new.org_id
    ) then
      raise exception 'Le client de la vente doit appartenir à la même entreprise.';
    end if;
  elsif tg_table_name = 'purchases' then
    if new.supplier_id is not null and not exists (
      select 1 from public.suppliers s where s.id = new.supplier_id and s.org_id = new.org_id
    ) then
      raise exception 'Le fournisseur de l’achat doit appartenir à la même entreprise.';
    end if;
  else
    raise exception 'Table de document non prise en charge.';
  end if;

  if new.warehouse_id is not null and not exists (
    select 1 from public.warehouses w where w.id = new.warehouse_id and w.org_id = new.org_id
  ) then
    raise exception 'Le dépôt du document doit appartenir à la même entreprise.';
  end if;
  return new;
end
$function$
;

-- fonction guard_org_delete()
CREATE OR REPLACE FUNCTION public.guard_org_delete()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_has_data boolean;
begin
  if coalesce(current_setting('kapya.allow_company_delete', true), '') = 'on' then return old; end if;
  select exists (select 1 from public.profiles where org_id = old.id) or exists (select 1 from public.sales where org_id = old.id) into v_has_data;
  if v_has_data then
    raise exception 'Suppression refusée : cette entreprise a des membres ou des ventes. Pour la supprimer volontairement, une opération de maintenance doit la confirmer.';
  end if;
  return old;
end; $function$
;

-- fonction guard_org_plan()
CREATE OR REPLACE FUNCTION public.guard_org_plan()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if (new.plan is distinct from old.plan or new.status is distinct from old.status or new.expires_at is distinct from old.expires_at)
     and not public.is_platform_admin() then
    raise exception 'Seul l’administrateur de la plateforme peut modifier la formule, le statut ou l’échéance.';
  end if;
  return new;
end $function$
;

-- fonction guard_payment_commissions()
CREATE OR REPLACE FUNCTION public.guard_payment_commissions()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if old.voided_at is null
    and new.voided_at is not null
  then
    if exists (
      select 1
      from public.reseller_commissions
      where payment_id = old.id and status = 'payee'
    ) then
      raise exception
        'Commission déjà versée : réconciliez le versement avant toute correction de ce paiement.';
    end if;

    update public.reseller_commissions
    set status = 'annulee',
        cancelled_at = now(),
        cancelled_by = auth.uid(),
        cancel_reason = 'Annulation du paiement associé'
    where payment_id = old.id and status = 'a_payer';
  end if;

  return new;
end;
$function$
;

-- fonction guard_plan_transfers()
CREATE OR REPLACE FUNCTION public.guard_plan_transfers()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.plan_allows('transferts') then
    raise exception 'Les transferts entre dépôts ne sont pas inclus dans votre formule.';
  end if;
  if new.from_warehouse_id is null or new.to_warehouse_id is null
     or new.from_warehouse_id = new.to_warehouse_id then
    raise exception 'Choisissez deux dépôts différents.';
  end if;
  if not exists (
    select 1 from public.warehouses w
    where w.id = new.from_warehouse_id and w.org_id = new.org_id and w.active
  ) or not exists (
    select 1 from public.warehouses w
    where w.id = new.to_warehouse_id and w.org_id = new.org_id and w.active
  ) then
    raise exception 'Les dépôts du transfert doivent être actifs et appartenir à la même entreprise.';
  end if;
  return new;
end
$function$
;

-- fonction guard_warehouse_update()
CREATE OR REPLACE FUNCTION public.guard_warehouse_update()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.is_default and not old.is_default then raise exception 'Le dépôt principal est fixé à la création de l’entreprise.'; end if;
  if old.is_default and (not new.active or not new.is_default) then
    raise exception 'Le dépôt principal ne peut pas être désactivé.';
  end if;
  if old.active and not new.active and exists (
       select 1 from public.warehouse_stock s where s.warehouse_id = old.id and s.qty <> 0) then
    raise exception 'Ce dépôt contient encore du stock. Transférez-le avant de le désactiver.';
  end if;
  return new;
end $function$
;

-- fonction initialize_new_purchase_balance()
CREATE OR REPLACE FUNCTION public.initialize_new_purchase_balance()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.purchase_payment_balances(purchase_id, org_id, opening_balance)
  select new.purchase_id, new.org_id, (
    select coalesce(sum(l.qty * l.unit_cost), 0) from public.purchase_lines l
    where l.purchase_id = new.purchase_id and l.org_id = new.org_id
  )
  on conflict (purchase_id) do update set opening_balance = excluded.opening_balance;
  return null;
end $function$
;

-- fonction initialize_purchase_balance(p_purchase_id uuid, p_remaining numeric)
CREATE OR REPLACE FUNCTION public.initialize_purchase_balance(p_purchase_id uuid, p_remaining numeric)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_total numeric(14,2); v_balance numeric(14,2) := round(coalesce(p_remaining, 0), 2);
begin
  if auth.uid() is null or coalesce(public.my_role() <> 'admin', true) then raise exception 'Seul le gérant peut initialiser une dette fournisseur.'; end if;
  select coalesce(sum(qty * unit_cost), 0) into v_total from public.purchase_lines where purchase_id = p_purchase_id and org_id = public.my_org();
  if not exists (select 1 from public.purchases where id = p_purchase_id and org_id = public.my_org()) then raise exception 'Facture fournisseur introuvable.'; end if;
  if v_balance < 0 or v_balance > v_total then raise exception 'Le solde initial doit être compris entre 0 et le total de la facture (%).', to_char(v_total, 'FM999,999,990.00'); end if;
  insert into public.purchase_payment_balances(purchase_id,org_id,opening_balance)
  values (p_purchase_id,public.my_org(),v_balance) on conflict (purchase_id) do nothing;
  if not found then raise exception 'Le solde de cette facture est déjà initialisé.'; end if;
  return p_purchase_id;
end $function$
;

-- fonction is_platform_admin()
CREATE OR REPLACE FUNCTION public.is_platform_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ select exists (select 1 from platform_admins where user_id = auth.uid()) $function$
;

-- fonction is_reseller()
CREATE OR REPLACE FUNCTION public.is_reseller()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select exists (
    select 1
    from public.commercial_resellers
    where user_id = auth.uid() and active
  )
$function$
;

-- fonction join_org(p_code text)
CREATE OR REPLACE FUNCTION public.join_org(p_code text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  me uuid := auth.uid();
  inv record;
  v_plan text;
  maxu int;
  used int;
begin
  if me is null then raise exception 'Connexion requise.'; end if;
  perform pg_advisory_xact_lock(hashtextextended(me::text, 0));
  perform 1 from public.profiles p where p.id = me for update;
  if (select p.org_id from public.profiles p where p.id = me) is not null then
    raise exception 'Vous appartenez déjà à une entreprise.';
  end if;
  select i.* into inv from public.invitations i
    where i.code = upper(trim(p_code)) and i.used_at is null and i.expires_at > now()
    for update;
  if not found then raise exception 'Code d''invitation invalide ou expiré.' using errcode = 'KP404'; end if;
  if inv.role not in ('manager','facturier','comptable','user') then
    raise exception 'Le rôle de cette invitation n’est pas autorisé.';
  end if;
  select o.plan into v_plan from public.organizations o where o.id = inv.org_id for update;
  if not found then raise exception 'Entreprise introuvable.'; end if;
  maxu := case v_plan when 'basique' then 3 when 'standard' then 10 else 1000000 end;
  select count(*) into used from public.profiles p where p.org_id = inv.org_id;
  if used >= maxu then raise exception 'Limite de sièges atteinte pour le forfait de cette entreprise.'; end if;
  insert into public.profiles(id, org_id, role) values (me, inv.org_id, inv.role)
    on conflict (id) do update set org_id = inv.org_id, role = inv.role;
  update public.invitations set used_at = now() where id = inv.id and used_at is null;
  return inv.org_id;
end
$function$
;

-- fonction line_takes_document_warehouse()
CREATE OR REPLACE FUNCTION public.line_takes_document_warehouse()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_parent_org uuid;
  v_parent_warehouse uuid;
begin
  if tg_table_name = 'sale_lines' then
    select s.org_id, s.warehouse_id into v_parent_org, v_parent_warehouse
    from public.sales s where s.id = new.sale_id;
  else
    select p.org_id, p.warehouse_id into v_parent_org, v_parent_warehouse
    from public.purchases p where p.id = new.purchase_id;
  end if;

  if not found or v_parent_org is distinct from new.org_id then
    raise exception 'Le document parent doit appartenir à la même entreprise.';
  end if;
  if not exists (select 1 from public.articles a where a.id = new.article_id and a.org_id = new.org_id) then
    raise exception 'Le produit doit appartenir à la même entreprise.';
  end if;

  if new.warehouse_id is null then new.warehouse_id := v_parent_warehouse; end if;
  if new.warehouse_id is not null and not exists (
    select 1 from public.warehouses w where w.id = new.warehouse_id and w.org_id = new.org_id
  ) then
    raise exception 'Le dépôt doit appartenir à la même entreprise.';
  end if;
  return new;
end
$function$
;

-- fonction log_org_changes()
CREATE OR REPLACE FUNCTION public.log_org_changes()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_actor uuid := auth.uid(); v_email text; v_changes text := '';
begin
  select email into v_email from auth.users where id = v_actor;
  if new.name is distinct from old.name then v_changes := v_changes || format('nom : « %s » → « %s » ; ', old.name, new.name); end if;
  if new.plan is distinct from old.plan then v_changes := v_changes || format('formule : %s → %s ; ', old.plan, new.plan); end if;
  if new.status is distinct from old.status then v_changes := v_changes || format('statut : %s → %s ; ', old.status, new.status); end if;
  if new.expires_at is distinct from old.expires_at then v_changes := v_changes || format('échéance : %s → %s ; ', old.expires_at, new.expires_at); end if;
  if new.address is distinct from old.address or new.phone is distinct from old.phone or new.email is distinct from old.email or new.tax_id is distinct from old.tax_id or new.rc is distinct from old.rc then v_changes := v_changes || 'coordonnées modifiées ; '; end if;
  if (new.logo is distinct from old.logo) then v_changes := v_changes || case when new.logo is null then 'logo retiré ; ' else 'logo modifié ; ' end; end if;
  if new.receipt_footer is distinct from old.receipt_footer then v_changes := v_changes || 'pied de page modifié ; '; end if;
  if v_changes <> '' then
    insert into public.platform_audit (actor_id, actor_email, target_org, action, detail) values (v_actor, v_email, new.id, 'entreprise', v_changes);
  end if;
  return new;
end; $function$
;

-- fonction log_platform_admin_changes()
CREATE OR REPLACE FUNCTION public.log_platform_admin_changes()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_actor uuid := auth.uid(); v_email text;
begin
  select email into v_email from auth.users where id = v_actor;
  if tg_op = 'INSERT' then
    insert into public.platform_audit (actor_id, actor_email, action, detail) values (v_actor, v_email, 'super_admin', format('super administrateur ajouté : %s', new.user_id));
  else
    insert into public.platform_audit (actor_id, actor_email, action, detail) values (v_actor, v_email, 'super_admin', format('super administrateur retiré : %s', old.user_id));
  end if;
  return coalesce(new, old);
end; $function$
;

-- fonction log_profile_changes()
CREATE OR REPLACE FUNCTION public.log_profile_changes()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_actor uuid := auth.uid(); v_email text;
begin
  select email into v_email from auth.users where id = v_actor;
  if new.role is distinct from old.role or new.org_id is distinct from old.org_id then
    insert into public.platform_audit (actor_id, actor_email, target_org, action, detail)
    values (v_actor, v_email, new.org_id, 'membre', format('compte %s : rôle %s → %s, entreprise %s → %s', new.id, old.role, new.role, old.org_id, new.org_id));
  end if;
  return new;
end; $function$
;

-- fonction make_backup_for_org(p_org uuid)
CREATE OR REPLACE FUNCTION public.make_backup_for_org(p_org uuid)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  tables text[] := array['settings','warehouses','customers','suppliers','articles','invoice_counters','customer_deposit_counters',
    'sales','sale_lines','sale_payments','sale_cost_snapshots','customer_deposits','purchases','purchase_lines','purchase_payments',
    'purchase_payment_balances','stock_moves','business_expenses','cash_closures','transfers','transfer_lines','audit_log'];
  t text;
  rows_json jsonb;
  n int;
  data jsonb := '{}'::jsonb;
  total int := 0;
  new_id bigint;
begin
  foreach t in array tables loop
    execute format('select coalesce(jsonb_agg(x), ''[]''::jsonb), count(*) from (select * from public.%I where org_id = $1) x', t)
      into rows_json, n using p_org;
    data := data || jsonb_build_object(t, rows_json);
    total := total + n;
  end loop;
  insert into public.auto_backups (org_id, tables_count, rows_total, payload)
  values (p_org, array_length(tables, 1), total,
    jsonb_build_object('app', 'KaPya ERP', 'format', 1, 'exported_at', now(), 'data', data))
  returning id into new_id;
  return new_id;
end;
$function$
;

-- fonction mark_proforma_converted(p_id uuid, p_sale uuid)
CREATE OR REPLACE FUNCTION public.mark_proforma_converted(p_id uuid, p_sale uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  update public.proformas set status = 'converted', converted_sale_id = p_sale
  where id = p_id and org_id = public.my_org() and status = 'draft';
  if not found then raise exception 'Ce proforma ne peut plus être transformé.'; end if;
end;
$function$
;

-- fonction mark_welcome_seen()
CREATE OR REPLACE FUNCTION public.mark_welcome_seen()
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  update public.profiles set welcome_seen_at = coalesce(welcome_seen_at, now()) where id = auth.uid();
$function$
;

-- fonction mobile_money_total(p_day date, p_warehouse uuid)
CREATE OR REPLACE FUNCTION public.mobile_money_total(p_day date, p_warehouse uuid)
 RETURNS numeric
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v numeric;
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  if public.my_role() = 'facturier' and public.my_shop() is distinct from p_warehouse then raise exception 'Vous ne pouvez voir que votre boutique.'; end if;
  select coalesce(sum(l.qty * l.unit_price), 0) into v
  from public.sales s join public.sale_lines l on l.sale_id = s.id and l.org_id = s.org_id
  where s.org_id = public.my_org() and s.sold_at = p_day and s.payment = 'cash' and coalesce(s.payment_method, 'cash') <> 'cash' and s.warehouse_id = p_warehouse;
  return round(v, 2);
end; $function$
;

-- fonction move_takes_default_warehouse()
CREATE OR REPLACE FUNCTION public.move_takes_default_warehouse()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.warehouse_id is null then new.warehouse_id := public.warehouse_of_org(new.org_id); end if;
  return new;
end $function$
;

-- fonction my_org()
CREATE OR REPLACE FUNCTION public.my_org()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select o.id from profiles p join organizations o on o.id = p.org_id
  where p.id = auth.uid() and o.status = 'active' and (o.expires_at is null or o.expires_at >= current_date) $function$
;

-- fonction my_role()
CREATE OR REPLACE FUNCTION public.my_role()
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$ select role from public.profiles where id=auth.uid() $function$
;

-- fonction my_shop()
CREATE OR REPLACE FUNCTION public.my_shop()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select case when public.my_role() is distinct from 'facturier' then null
    else coalesce((select uw.warehouse_id from public.user_warehouses uw where uw.user_id = auth.uid()),
                  '00000000-0000-0000-0000-000000000000'::uuid) end
$function$
;

-- fonction next_document_number(p_kind text, p_prefix text)
CREATE OR REPLACE FUNCTION public.next_document_number(p_kind text, p_prefix text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v int; o uuid := public.my_org();
begin
  if o is null then raise exception 'Connexion requise.'; end if;
  insert into public.document_counters as c (org_id, kind, last) values (o, p_kind, 1)
    on conflict (org_id, kind) do update set last = c.last + 1 returning c.last into v;
  return p_prefix || '-' || lpad(v::text, 5, '0');
end
$function$
;

-- fonction next_invoice_number()
CREATE OR REPLACE FUNCTION public.next_invoice_number()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v int;
begin
  insert into invoice_counters as c (org_id, last) values (public.my_org(), 1)
    on conflict (org_id) do update set last = c.last + 1 returning c.last into v;
  return 'FAC-' || lpad(v::text, 5, '0');
end $function$
;

-- fonction open_support_ticket(p_id uuid, p_org uuid, p_subject text, p_category text, p_priority text, p_body text)
CREATE OR REPLACE FUNCTION public.open_support_ticket(p_id uuid, p_org uuid, p_subject text, p_category text, p_priority text, p_body text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid;
  v_old public.support_tickets%rowtype;
  v_name text;
begin
  v_org := case
    when public.is_platform_admin() then p_org
    else public.customer_org()
  end;

  if v_org is null
    or (p_org is not null and p_org <> v_org)
  then
    raise exception 'Entreprise non autorisée.'
      using errcode = '42501';
  end if;

  select * into v_old
  from public.support_tickets
  where id = p_id;

  if found then
    if v_old.created_by <> auth.uid()
      or v_old.org_id <> v_org
      or v_old.subject <> trim(p_subject)
      or v_old.category <> p_category
      or v_old.priority <> p_priority
      or not exists (
        select 1
        from public.support_messages
        where id = p_id and body = trim(p_body)
      )
    then
      raise exception 'Identifiant déjà utilisé.';
    end if;

    return p_id;
  end if;

  insert into public.support_tickets(
    id, org_id, subject, category, priority, created_by
  )
  values (
    p_id, v_org, trim(p_subject),
    p_category, p_priority, auth.uid()
  );

  select coalesce(nullif(full_name, ''), 'Utilisateur')
  into v_name
  from public.profiles
  where id = auth.uid();

  insert into public.support_messages(
    id, ticket_id, author_id, author_name, is_staff, body
  )
  values (
    p_id, p_id, auth.uid(),
    coalesce(v_name, 'Équipe KAPYA'),
    public.is_platform_admin(),
    trim(p_body)
  );

  return p_id;
end;
$function$
;

-- fonction paiements_en_attente()
CREATE OR REPLACE FUNCTION public.paiements_en_attente()
 RETURNS TABLE(id uuid, org_id uuid, org_name text, plan text, montant numeric, reference text, created_at timestamp with time zone)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select p.id, p.org_id, o.name, p.plan, p.montant, p.reference, p.created_at
  from paiements_abonnement p join organizations o on o.id = p.org_id
  where public.is_platform_admin() and p.statut = 'en_attente'
  order by p.created_at;
$function$
;

-- fonction plan_allows(p_feature text)
CREATE OR REPLACE FUNCTION public.plan_allows(p_feature text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select case (select o.plan from public.organizations o where o.id = public.my_org())
    when 'premium' then true
    when 'standard' then p_feature in ('depots','transferts','alertes','exports','comptabilite','sauvegarde','whatsapp')
    else false
  end
$function$
;

-- fonction plan_max_users()
CREATE OR REPLACE FUNCTION public.plan_max_users()
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
  select case (select o.plan from public.organizations o where o.id = public.my_org())
    when 'basique' then 3
    when 'standard' then 10
    else 1000000
  end
$function$
;

-- fonction purchase_line_move()
CREATE OR REPLACE FUNCTION public.purchase_line_move()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_org uuid;
begin
  if tg_op = 'INSERT' then
    select p.org_id into v_org from public.purchases p where p.id = new.purchase_id;
    if not found or v_org is distinct from new.org_id then
      raise exception 'L’achat doit appartenir à la même entreprise que ses lignes.';
    end if;
    if not exists (select 1 from public.articles a where a.id = new.article_id and a.org_id = new.org_id) then
      raise exception 'Le produit doit appartenir à la même entreprise.';
    end if;
    insert into public.stock_moves(org_id, article_id, qty, reason, ref_id, warehouse_id)
      values (new.org_id, new.article_id, new.qty, 'purchase', new.id, new.warehouse_id);
  else
    insert into public.stock_moves(org_id, article_id, qty, reason, ref_id, warehouse_id)
      values (old.org_id, old.article_id, -old.qty, 'purchase', old.id, old.warehouse_id);
  end if;
  return null;
end
$function$
;

-- fonction push_backup_offsite(p_id bigint)
CREATE OR REPLACE FUNCTION public.push_backup_offsite(p_id bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  r record;
  token text;
begin
  select b.org_id, b.created_at, b.payload into r from public.auto_backups b where b.id = p_id;
  if r is null then return null; end if;
  select ds.decrypted_secret into token from vault.decrypted_secrets ds where ds.name = 'backup_token';
  if token is null then return null; end if;
  return net.http_post(
    url := 'https://kapya-backup.kapya-erp.workers.dev/backup',
    body := r.payload,
    headers := jsonb_build_object(
      'Authorization', 'Bearer ' || token,
      'Content-Type', 'application/json',
      'X-Backup-Org', r.org_id::text,
      'X-Backup-Id', p_id::text,
      'X-Backup-Date', to_char(r.created_at at time zone 'UTC', 'YYYY-MM-DD"T"HH24-MI-SS"Z"')
    ),
    timeout_milliseconds := 20000
  );
end;
$function$
;

-- fonction rebuild_warehouse_stock(p_org uuid)
CREATE OR REPLACE FUNCTION public.rebuild_warehouse_stock(p_org uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from public.warehouse_stock where org_id = p_org;
  insert into public.warehouse_stock(org_id, warehouse_id, article_id, qty)
    select org_id, warehouse_id, article_id, sum(qty) from public.stock_moves
    where org_id = p_org and warehouse_id is not null group by org_id, warehouse_id, article_id;
end $function$
;

-- fonction receive_purchase_order(p_id uuid)
CREATE OR REPLACE FUNCTION public.receive_purchase_order(p_id uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare o record; v_lines jsonb; v_purchase uuid := gen_random_uuid();
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager') then raise exception 'Réservé au gérant et au responsable.'; end if;
  select * into o from public.purchase_orders where id = p_id and org_id = public.my_org();
  if o is null then raise exception 'Bon introuvable.'; end if;
  if o.status <> 'draft' then raise exception 'Ce bon ne peut plus être reçu.'; end if;
  if o.supplier_id is null then raise exception 'Choisissez un fournisseur avant la réception.'; end if;
  select jsonb_agg(jsonb_build_object('article_id', article_id, 'qty', qty, 'unit_cost', unit_cost)) into v_lines from public.purchase_order_lines where order_id = p_id;
  perform public.create_purchase(o.supplier_id, null, current_date, v_lines, v_purchase, null, o.warehouse_id);
  update public.purchase_orders set status = 'received', purchase_id = v_purchase where id = p_id;
  return v_purchase;
end; $function$
;

-- fonction record_business_expense(p_label text, p_category text, p_amount numeric, p_paid_at date)
CREATE OR REPLACE FUNCTION public.record_business_expense(p_label text, p_category text, p_amount numeric, p_paid_at date DEFAULT CURRENT_DATE)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare v_id uuid := gen_random_uuid(); v_amount numeric(14,2) := round(coalesce(p_amount, 0), 2);
begin
  if auth.uid() is null or coalesce(public.my_role() <> 'admin', true) then raise exception 'Seul le gérant peut enregistrer une dépense.'; end if;
  if length(trim(coalesce(p_label,''))) not between 1 and 120 then raise exception 'Indiquez une description (120 caractères maximum).'; end if;
  if length(trim(coalesce(p_category,''))) not between 1 and 60 then raise exception 'Indiquez une catégorie (60 caractères maximum).'; end if;
  if v_amount <= 0 then raise exception 'Le montant doit être supérieur à zéro.'; end if;
  insert into public.business_expenses(id, org_id, label, category, amount, paid_at, created_by)
  values (v_id, public.my_org(), trim(p_label), trim(p_category), v_amount, coalesce(p_paid_at,current_date), auth.uid());
  return v_id;
end $function$
;

-- fonction record_commercial_payment(p_id uuid, p_due uuid, p_amount numeric, p_received_on date, p_method text, p_reference text)
CREATE OR REPLACE FUNCTION public.record_commercial_payment(p_id uuid, p_due uuid, p_amount numeric, p_received_on date, p_method text, p_reference text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_due public.commercial_dues%rowtype;
  v_old public.commercial_payments%rowtype;
  v_paid numeric;
  v_name text;
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès réservé à la plateforme.'
      using errcode = '42501';
  end if;

  if p_id is null
    or p_amount is null
    or p_amount <= 0
    or p_amount::text in ('NaN','Infinity','-Infinity')
    or p_amount <> round(p_amount, 2)
  then
    raise exception
      'Montant positif avec deux décimales maximum requis.';
  end if;

  select * into v_due
  from public.commercial_dues
  where id = p_due
  for update;

  if not found then
    raise exception 'Appel de paiement introuvable.';
  end if;

  select * into v_old
  from public.commercial_payments
  where id = p_id;

  if found then
    if v_old.due_id is distinct from p_due
      or v_old.amount is distinct from p_amount
      or v_old.received_on is distinct from p_received_on
      or v_old.method is distinct from p_method
      or v_old.reference is distinct from coalesce(trim(p_reference), '')
    then
      raise exception
        'Identifiant déjà utilisé pour un autre paiement.';
    end if;

    return p_id;
  end if;

  if v_due.cancelled_at is not null then
    raise exception 'Cet appel de paiement est annulé.';
  end if;

  select coalesce(sum(amount), 0) into v_paid
  from public.commercial_payments
  where due_id = p_due and voided_at is null;

  if p_amount > v_due.amount - v_paid then
    raise exception 'Le paiement dépasse le solde restant.';
  end if;

  select name into v_name
  from public.organizations
  where id = v_due.org_id;

  insert into public.commercial_payments(
    id, due_id, org_name, amount, received_on,
    method, reference, created_by
  )
  values(
    p_id, p_due, v_name, p_amount, p_received_on,
    p_method, coalesce(trim(p_reference), ''), auth.uid()
  );

  return p_id;
end;
$function$
;

-- fonction record_credit_payment(p_sale_id uuid, p_amount numeric, p_paid_at date, p_id uuid)
CREATE OR REPLACE FUNCTION public.record_credit_payment(p_sale_id uuid, p_amount numeric, p_paid_at date DEFAULT CURRENT_DATE, p_id uuid DEFAULT gen_random_uuid())
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_sale public.sales%rowtype;
  v_payment public.sale_payments%rowtype;
  v_total numeric;
  v_role text := public.my_role();
begin
  -- idempotence hors ligne : une opération déjà reçue (même identifiant) n'est pas recréée.
  if p_id is not null and exists (select 1 from public.sale_payments t where t.id = p_id) then return p_id; end if;
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier','comptable'), true) then
    raise exception 'Vous n’avez pas le droit d’enregistrer un paiement.';
  end if;
  if p_id is null then raise exception 'Identifiant de paiement manquant.'; end if;
  if p_amount is null then raise exception 'Le montant doit être supérieur à zéro.'; end if;
  p_amount := round(p_amount, 2);
  if p_amount <= 0 then raise exception 'Le montant doit être supérieur à zéro.'; end if;

  select * into v_sale from public.sales
  where id = p_sale_id and org_id = public.my_org()
  for update;
  if not found then raise exception 'Facture introuvable dans votre entreprise.'; end if;

  -- Une réponse réseau perdue peut entraîner une nouvelle tentative après validation côté serveur.
  select * into v_payment from public.sale_payments where id = p_id;
  if found then
    if v_payment.org_id = v_sale.org_id and v_payment.sale_id = p_sale_id
       and v_payment.amount = p_amount and v_payment.paid_at = coalesce(p_paid_at, current_date)
       and v_payment.kind = 'payment' then
      return v_payment.id;
    end if;
    raise exception 'Cet identifiant de paiement est déjà utilisé.';
  end if;

  if v_sale.payment <> 'credit' then raise exception 'Cette facture n’est pas à crédit.'; end if;
  select round(coalesce(sum(l.qty * l.unit_price), 0), 2) into v_total
  from public.sale_lines l where l.sale_id = v_sale.id and l.org_id = v_sale.org_id;
  if p_amount > v_total - coalesce(v_sale.paid, 0) then
    raise exception 'Le paiement dépasse le solde restant (%).', greatest(v_total - coalesce(v_sale.paid, 0), 0);
  end if;

  insert into public.sale_payments(id, org_id, sale_id, amount, paid_at, kind, created_by)
  values (p_id, v_sale.org_id, v_sale.id, p_amount, coalesce(p_paid_at, current_date), 'payment', auth.uid());
  update public.sales set paid = coalesce(paid, 0) + p_amount where id = v_sale.id;
  return p_id;
end $function$
;

-- fonction record_credit_payment_method(p_sale_id uuid, p_amount numeric, p_paid_at date, p_id uuid, p_method text, p_reference text)
CREATE OR REPLACE FUNCTION public.record_credit_payment_method(p_sale_id uuid, p_amount numeric, p_paid_at date, p_id uuid, p_method text, p_reference text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_id uuid; v_ref text := nullif(trim(coalesce(p_reference, '')), '');
begin
  if not exists (select 1 from public.sales s where s.id = p_sale_id and s.org_id = public.my_org()) then raise exception 'Facture introuvable.'; end if;
  if p_method not in ('cash','mobile_money','bank') then raise exception 'Mode de paiement inconnu.'; end if;
  if p_method <> 'cash' and (v_ref is null or char_length(v_ref) < 3) then
    raise exception 'Saisissez la référence de la transaction (mobile money ou virement).';
  end if;
  v_id := public.record_credit_payment(p_sale_id, p_amount, p_paid_at, p_id);
  update public.sale_payments set method = p_method, reference = case when p_method = 'cash' then null else v_ref end where id = v_id and org_id = public.my_org();
  return v_id;
end; $function$
;

-- fonction record_purchase_payment(p_purchase_id uuid, p_amount numeric, p_paid_at date)
CREATE OR REPLACE FUNCTION public.record_purchase_payment(p_purchase_id uuid, p_amount numeric, p_paid_at date DEFAULT CURRENT_DATE)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_paid numeric(14,2);
  v_opening numeric(14,2);
  v_amount numeric(14,2) := round(coalesce(p_amount, 0), 2);
  v_id uuid := gen_random_uuid();
begin
  if auth.uid() is null or coalesce(public.my_role() <> 'admin', true) then raise exception 'Seul le gérant peut enregistrer un paiement fournisseur.'; end if;
  perform 1 from public.purchases where id = p_purchase_id and org_id = public.my_org() for update;
  if not found then raise exception 'Facture fournisseur introuvable.'; end if;
  if v_amount <= 0 then raise exception 'Le montant doit être supérieur à zéro.'; end if;
  select opening_balance into v_opening from public.purchase_payment_balances where purchase_id = p_purchase_id and org_id = public.my_org();
  if v_opening is null then raise exception 'Initialisez d’abord le solde restant de cette ancienne facture.'; end if;
  select coalesce(sum(amount), 0) into v_paid from public.purchase_payments where purchase_id = p_purchase_id and org_id = public.my_org();
  if v_amount > v_opening - v_paid + 0.005 then raise exception 'Le paiement dépasse le solde fournisseur restant (%).', to_char(greatest(v_opening-v_paid,0), 'FM999,999,990.00'); end if;
  insert into public.purchase_payments(id, org_id, purchase_id, amount, paid_at, created_by)
  values (v_id, public.my_org(), p_purchase_id, v_amount, coalesce(p_paid_at,current_date), auth.uid());
  return v_id;
end $function$
;

-- fonction record_worker_payment(p_worker uuid, p_amount numeric, p_date date, p_method text, p_note text)
CREATE OR REPLACE FUNCTION public.record_worker_payment(p_worker uuid, p_amount numeric, p_date date, p_method text, p_note text)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
                  declare pid uuid;
                  begin
                    if my_role() <> 'admin' then raise exception 'Accès réservé au gérant.'; end if;
                      if not public.plan_allows('personnel') then raise exception 'Le personnel n’est pas inclus dans votre formule.'; end if;
                        if not exists (select 1 from workers where id = p_worker and org_id = my_org()) then raise exception 'Travailleur introuvable.'; end if;
                          if coalesce(p_amount,0) <= 0 then raise exception 'Le montant doit être supérieur à 0.'; end if;
                            insert into worker_payments(org_id, worker_id, paid_on, amount, method, note)
                                values (my_org(), p_worker, coalesce(p_date, current_date), p_amount, coalesce(p_method,'cash'), nullif(trim(coalesce(p_note,'')),''))
                                    returning id into pid;
                                      return pid;
                                      end $function$
;

-- fonction redeem_company_code(p_code text)
CREATE OR REPLACE FUNCTION public.redeem_company_code(p_code text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  me uuid := auth.uid();
  cc record;
  o uuid;
begin
  if me is null then raise exception 'Connexion requise.'; end if;
  perform pg_advisory_xact_lock(hashtextextended(me::text, 0));
  perform 1 from public.profiles p where p.id = me for update;
  if (select p.org_id from public.profiles p where p.id = me) is not null then
    raise exception 'Vous appartenez déjà à une entreprise.';
  end if;
  select c.* into cc from public.company_codes c
    where c.code = upper(trim(p_code)) for update;
  if not found then raise exception 'Code invalide.' using errcode = 'KP404'; end if;
  if cc.used_at is not null then raise exception 'Ce code a déjà été utilisé.'; end if;
  insert into public.organizations(name) values (cc.company_name) returning id into o;
  insert into public.profiles(id, org_id, role) values (me, o, 'admin')
    on conflict (id) do update set org_id = o, role = 'admin';
  update public.company_codes set used_at = now(), org_id = o where code = cc.code;
  return o;
end
$function$
;

-- fonction register_purchase_lots(p_purchase uuid, p_lots jsonb)
CREATE OR REPLACE FUNCTION public.register_purchase_lots(p_purchase uuid, p_lots jsonb)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org(); v_wh uuid; l jsonb; v_qty numeric; v_bought numeric; v_n int := 0; v_track boolean; v_sum numeric;
begin
  if auth.uid() is null or v_org is null or public.my_role() not in ('admin','manager') then raise exception 'Réservé au gérant et au responsable.'; end if;
  select p.warehouse_id into v_wh from public.purchases p where p.id = p_purchase and p.org_id = v_org;
  if v_wh is null then raise exception 'Achat introuvable.'; end if;
  if jsonb_typeof(p_lots) <> 'array' or jsonb_array_length(p_lots) = 0 then raise exception 'Aucun lot à enregistrer.'; end if;
  for l in select * from jsonb_array_elements(p_lots) loop
    v_qty := (l->>'qty')::numeric;
    select a.track_expiry into v_track from public.articles a where a.id = (l->>'article_id')::uuid and a.org_id = v_org;
    if not found or not v_track then raise exception 'Cet article n''est pas suivi par date de péremption.'; end if;
    select coalesce(sum(pl.qty),0) into v_bought from public.purchase_lines pl where pl.purchase_id = p_purchase and pl.article_id = (l->>'article_id')::uuid;
    if v_bought = 0 then raise exception 'Cet article ne figure pas sur l''achat.'; end if;
    -- Somme de tous les lots de cet article dans la saisie (plusieurs lignes du même produit).
    select coalesce(sum((x->>'qty')::numeric),0) into v_sum from jsonb_array_elements(p_lots) x where (x->>'article_id') = (l->>'article_id');
    if v_qty is null or v_qty <= 0 then raise exception 'Quantité de lot invalide.'; end if;
    if v_sum > v_bought then raise exception 'Les lots dépassent la quantité achetée (%).', v_bought; end if;
    if length(trim(coalesce(l->>'lot_number',''))) = 0 then raise exception 'Le numéro de lot est obligatoire.'; end if;
    insert into public.stock_lots (org_id, warehouse_id, article_id, lot_number, expiry_date, qty_left)
    values (v_org, v_wh, (l->>'article_id')::uuid, trim(l->>'lot_number'), nullif(l->>'expiry_date','')::date, v_qty);
    v_n := v_n + 1;
  end loop;
  return v_n;
end; $function$
;

-- fonction rejeter_paiement(p_id uuid)
CREATE OR REPLACE FUNCTION public.rejeter_paiement(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur.'; end if;
  update paiements_abonnement set statut = 'rejete', validated_at = now()
  where id = p_id and statut = 'en_attente';
end $function$
;

-- fonction remove_member(p_user uuid)
CREATE OR REPLACE FUNCTION public.remove_member(p_user uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if public.my_role() <> 'admin' then raise exception 'Réservé au gérant.'; end if;
  if p_user = auth.uid() then raise exception 'Vous ne pouvez pas vous retirer vous-même.'; end if;
  update profiles set org_id = null, role = 'user'
   where id = p_user and org_id = public.my_org();
  if not found then raise exception 'Membre introuvable dans votre entreprise.'; end if;
end $function$
;

-- fonction renew_commercial_subscription(p_org uuid, p_expected date)
CREATE OR REPLACE FUNCTION public.renew_commercial_subscription(p_org uuid, p_expected date)
 RETURNS date
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_cycle text;
  v_expiry date;
  v_base date;
  v_new date;
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès réservé à l’administrateur de la plateforme.'
      using errcode = '42501';
  end if;

  select expires_at into v_expiry
  from public.organizations
  where id = p_org
  for update;

  if not found then
    raise exception 'Entreprise introuvable.';
  end if;

  if v_expiry is distinct from p_expected then
    raise exception 'Échéance modifiée. Rechargez la liste.';
  end if;

  select cycle into v_cycle
  from public.commercial_accounts
  where id = p_org
  for update;

  if not found then
    raise exception 'Enregistrez la fiche commerciale avant le renouvellement.';
  end if;

  v_base := greatest(
    current_date,
    coalesce(v_expiry, current_date)
  );

  v_new := (
    v_base +
    case when v_cycle = 'annuel'
      then interval '1 year'
      else interval '1 month'
    end
  )::date;

  update public.organizations
  set expires_at = v_new, status = 'active'
  where id = p_org;

  return v_new;
end;
$function$
;

-- fonction reply_support_ticket(p_id uuid, p_ticket uuid, p_body text)
CREATE OR REPLACE FUNCTION public.reply_support_ticket(p_id uuid, p_ticket uuid, p_body text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid;
  v_name text;
  v_old public.support_messages%rowtype;
begin
  select org_id into v_org
  from public.support_tickets
  where id = p_ticket
  for update;

  if not found
    or not (
      public.is_platform_admin()
      or v_org = public.customer_org()
    )
    or (
      not public.is_platform_admin()
      and public.customer_org() is null
    )
  then
    raise exception 'Demande non autorisée.'
      using errcode = '42501';
  end if;

  select * into v_old
  from public.support_messages
  where id = p_id;

  if found then
    if v_old.author_id <> auth.uid()
      or v_old.ticket_id <> p_ticket
      or v_old.body <> trim(p_body)
    then
      raise exception 'Identifiant déjà utilisé.';
    end if;

    return p_id;
  end if;

  select coalesce(nullif(full_name, ''), 'Utilisateur')
  into v_name
  from public.profiles
  where id = auth.uid();

  insert into public.support_messages(
    id, ticket_id, author_id, author_name, is_staff, body
  )
  values (
    p_id, p_ticket, auth.uid(),
    coalesce(v_name, 'Équipe KAPYA'),
    public.is_platform_admin(),
    trim(p_body)
  );

  update public.support_tickets
  set updated_at = now(),
      status = case
        when status = 'resolu' then 'ouvert'
        else status
      end
  where id = p_ticket;

  return p_id;
end;
$function$
;

-- fonction reserve_invoice_range(p_device text, p_size integer)
CREATE OR REPLACE FUNCTION public.reserve_invoice_range(p_device text, p_size integer DEFAULT 50)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare o uuid := public.my_org(); v int; start_n int;
begin
  if auth.uid() is null or o is null then raise exception 'Connexion requise.'; end if;
  if public.my_role() not in ('admin','manager','facturier') then raise exception 'Droit insuffisant.'; end if;
  if p_size < 1 or p_size > 200 then raise exception 'Taille de plage invalide.'; end if;
  insert into invoice_counters as c (org_id, last) values (o, p_size)
    on conflict (org_id) do update set last = c.last + p_size returning c.last into v;
  start_n := v - p_size + 1;
  insert into number_ranges (org_id, kind, device, from_n, to_n) values (o, 'FAC', p_device, start_n, v);
  return jsonb_build_object('prefix', 'FAC-', 'from', start_n, 'to', v);
end
$function$
;

-- fonction reserve_number_range(p_kind text, p_prefix text, p_device text, p_size integer)
CREATE OR REPLACE FUNCTION public.reserve_number_range(p_kind text, p_prefix text, p_device text, p_size integer DEFAULT 50)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare o uuid := public.my_org(); v int; start_n int;
begin
  if o is null then raise exception 'Connexion requise.'; end if;
  if p_size < 1 or p_size > 500 then raise exception 'Taille de plage invalide.'; end if;
  insert into public.document_counters as c (org_id, kind, last) values (o, p_kind, p_size)
    on conflict (org_id, kind) do update set last = c.last + p_size returning c.last into v;
  start_n := v - p_size + 1;
  insert into public.number_ranges (org_id, kind, device, from_n, to_n) values (o, p_kind, p_device, start_n, v);
  return jsonb_build_object('prefix', p_prefix, 'from', start_n, 'to', v);
end
$function$
;

-- fonction restore_backup(p_data jsonb)
CREATE OR REPLACE FUNCTION public.restore_backup(p_data jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  -- Ordre de restauration : chaque table n'arrive qu'après celles qu'elle référence.
  v_tables text[] := array[
    'settings','warehouses','customers','suppliers','articles','invoice_counters','customer_deposit_counters',
    'sales','sale_lines','customer_deposits','sale_payments','sale_cost_snapshots',
    'purchases','purchase_lines','purchase_payments','purchase_payment_balances',
    'stock_moves','business_expenses','cash_closures','transfers','transfer_lines','audit_log'];
  v_name text;
  v_rows jsonb;
  v_fixed jsonb;
  v_counts jsonb := '{}'::jsonb;
  v_warnings jsonb := '[]'::jsonb;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if public.my_role() <> 'admin' then raise exception 'Seul le gérant peut restaurer une sauvegarde.'; end if;
  if not public.plan_allows('restauration') then raise exception 'La restauration de sauvegarde est réservée à la formule Premium.'; end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object' then raise exception 'Fichier de sauvegarde invalide.'; end if;

  foreach v_name in array v_tables loop
    if p_data ? v_name and jsonb_typeof(p_data -> v_name) <> 'array' then
      raise exception 'Table « % » invalide dans la sauvegarde.', v_name;
    end if;
  end loop;

  -- Les références doivent pointer vers des lignes du même fichier restauré.
  if exists (select 1 from jsonb_array_elements(coalesce(p_data->'sales','[]'::jsonb)) r
             where nullif(r->>'customer_id','') is not null
               and not exists (select 1 from jsonb_array_elements(coalesce(p_data->'customers','[]'::jsonb)) c where c->>'id'=r->>'customer_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'sales','[]'::jsonb)) r
             where nullif(r->>'warehouse_id','') is not null
               and not exists (select 1 from jsonb_array_elements(coalesce(p_data->'warehouses','[]'::jsonb)) w where w->>'id'=r->>'warehouse_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchases','[]'::jsonb)) r
             where nullif(r->>'supplier_id','') is not null
               and not exists (select 1 from jsonb_array_elements(coalesce(p_data->'suppliers','[]'::jsonb)) s where s->>'id'=r->>'supplier_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchases','[]'::jsonb)) r
             where nullif(r->>'warehouse_id','') is not null
               and not exists (select 1 from jsonb_array_elements(coalesce(p_data->'warehouses','[]'::jsonb)) w where w->>'id'=r->>'warehouse_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'sale_lines','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'sales','[]'::jsonb)) s where s->>'id'=r->>'sale_id')
                or not exists (select 1 from jsonb_array_elements(coalesce(p_data->'articles','[]'::jsonb)) a where a->>'id'=r->>'article_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchase_lines','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchases','[]'::jsonb)) p where p->>'id'=r->>'purchase_id')
                or not exists (select 1 from jsonb_array_elements(coalesce(p_data->'articles','[]'::jsonb)) a where a->>'id'=r->>'article_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'customer_deposits','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'customers','[]'::jsonb)) c where c->>'id'=r->>'customer_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'sale_payments','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'sales','[]'::jsonb)) s where s->>'id'=r->>'sale_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchase_payments','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchases','[]'::jsonb)) p where p->>'id'=r->>'purchase_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchase_payment_balances','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'purchases','[]'::jsonb)) p where p->>'id'=r->>'purchase_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'transfers','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'warehouses','[]'::jsonb)) w where w->>'id'=r->>'from_warehouse_id')
                or not exists (select 1 from jsonb_array_elements(coalesce(p_data->'warehouses','[]'::jsonb)) w where w->>'id'=r->>'to_warehouse_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'transfer_lines','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'transfers','[]'::jsonb)) t where t->>'id'=r->>'transfer_id')
                or not exists (select 1 from jsonb_array_elements(coalesce(p_data->'articles','[]'::jsonb)) a where a->>'id'=r->>'article_id'))
     or exists (select 1 from jsonb_array_elements(coalesce(p_data->'stock_moves','[]'::jsonb)) r
             where not exists (select 1 from jsonb_array_elements(coalesce(p_data->'articles','[]'::jsonb)) a where a->>'id'=r->>'article_id'))
  then
    raise exception 'La sauvegarde contient des références manquantes ou incohérentes.';
  end if;

  -- Verrou sur l'entreprise : deux restaurations simultanées ne peuvent pas se chevaucher.
  perform 1 from public.organizations o where o.id = v_org for update;
  if exists (select 1 from public.sales where org_id = v_org)
     or exists (select 1 from public.purchases where org_id = v_org)
     or exists (select 1 from public.customers where org_id = v_org)
     or exists (select 1 from public.articles where org_id = v_org) then
    raise exception 'La restauration n’est possible que dans une entreprise vide (aucune vente, achat, client ni produit).';
  end if;

  -- Dépôts : ceux de la sauvegarde remplacent le dépôt principal créé à l'avance (entreprise vide).
  delete from public.warehouses where org_id = v_org;

  -- Les déclencheurs métier (stock, coûts, numérotation, historique) sont désactivés le temps de l'import :
  -- stocks et coûts viennent de la sauvegarde telle quelle, sans double comptage.
  -- Les contraintes de clés étrangères restent actives.
  foreach v_name in array v_tables loop
    execute format('alter table public.%I disable trigger user', v_name);
  end loop;

  foreach v_name in array v_tables loop
    v_rows := coalesce(p_data -> v_name, '[]'::jsonb);
    if jsonb_typeof(v_rows) <> 'array' then raise exception 'Table « % » invalide dans la sauvegarde.', v_name; end if;
    if jsonb_array_length(v_rows) > 0 then
      -- Rattache chaque ligne à l'entreprise courante.
      -- Le numéro du journal est attribué par la base (il est unique pour toutes les entreprises).
      select coalesce(jsonb_agg((case when v_name = 'audit_log' then r - 'id' else r end)
                        || jsonb_build_object('org_id', v_org)), '[]'::jsonb)
        into v_fixed
      from jsonb_array_elements(v_rows) r;
      if v_name = 'audit_log' then
        execute 'insert into public.audit_log (org_id, occurred_at, actor_id, actor_name, actor_role, table_name, record_id, action, summary, before_data, after_data)
                 select org_id, occurred_at, actor_id, actor_name, actor_role, table_name, record_id, action, summary, before_data, after_data
                 from jsonb_populate_recordset(null::public.audit_log, $1)'
          using v_fixed;
      else
        execute format(
          'insert into public.%I overriding system value select * from jsonb_populate_recordset(null::public.%I, $1)',
          v_name, v_name)
          using v_fixed;
      end if;
    end if;
    v_counts := v_counts || jsonb_build_object(v_name, jsonb_array_length(v_rows));
  end loop;

  foreach v_name in array v_tables loop
    execute format('alter table public.%I enable trigger user', v_name);
  end loop;

  -- Sauvegardes anciennes (sans dépôts) : tout va au dépôt principal. Puis stock par dépôt recalculé.
  perform public.warehouse_of_org(v_org);
  update public.sales set warehouse_id = public.warehouse_of_org(v_org) where org_id = v_org and warehouse_id is null;
  update public.purchases set warehouse_id = public.warehouse_of_org(v_org) where org_id = v_org and warehouse_id is null;
  update public.sale_lines l set warehouse_id = s.warehouse_id from public.sales s
    where s.id = l.sale_id and l.org_id = v_org and l.warehouse_id is null;
  update public.purchase_lines l set warehouse_id = pu.warehouse_id from public.purchases pu
    where pu.id = l.purchase_id and l.org_id = v_org and l.warehouse_id is null;
  update public.transfers set from_warehouse_id = public.warehouse_of_org(v_org)
    where org_id = v_org and from_warehouse_id is null;
  update public.stock_moves set warehouse_id = public.warehouse_of_org(v_org) where org_id = v_org and warehouse_id is null;
  perform public.rebuild_warehouse_stock(v_org);


  -- Le numéro du journal repart après les lignes restaurées.
  perform setval(pg_get_serial_sequence('public.audit_log', 'id'),
    greatest((select coalesce(max(a.id), 0) from public.audit_log a), 1), true);

  -- Contrôle non bloquant : le stock de chaque produit doit correspondre à la somme de ses mouvements.
  select coalesce(jsonb_agg(jsonb_build_object(
           'produit', a.name, 'stock', a.stock, 'mouvements', coalesce(m.total, 0))), '[]'::jsonb)
    into v_warnings
  from public.articles a
  left join (select article_id, sum(qty) as total from public.stock_moves
             where org_id = v_org group by article_id) m on m.article_id = a.id
  where a.org_id = v_org and a.stock <> coalesce(m.total, 0);

  insert into public.audit_log (org_id, actor_id, actor_name, actor_role, table_name, record_id, action, summary, after_data)
  select v_org, auth.uid(), coalesce(p.full_name, ''), coalesce(p.role, ''), 'sauvegarde', null, 'insert',
         'Restauration de sauvegarde', jsonb_build_object('counts', v_counts)
  from public.profiles p where p.id = auth.uid();

  return jsonb_build_object('counts', v_counts, 'warnings', v_warnings);
end;
$function$
;

-- fonction restore_customer_deposit_on_sale_delete()
CREATE OR REPLACE FUNCTION public.restore_customer_deposit_on_sale_delete()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  update public.customer_deposits d
  set remaining = least(d.amount, d.remaining + p.amount)
  from public.sale_payments p
  where p.sale_id = old.id and p.org_id = old.org_id and p.kind = 'advance'
    and p.customer_deposit_id = d.id and d.org_id = old.org_id;
  return old;
end $function$
;

-- fonction rls_auto_enable()
CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$
;

-- fonction run_daily_backups()
CREATE OR REPLACE FUNCTION public.run_daily_backups()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare o record; n int := 0; new_id bigint;
begin
  for o in select id from public.organizations where status = 'active' loop
    new_id := public.make_backup_for_org(o.id);
    perform public.push_backup_offsite(new_id);
    n := n + 1;
  end loop;
  delete from public.auto_backups where created_at < now() - interval '14 days';
  return n;
end;
$function$
;

-- fonction sale_line_move()
CREATE OR REPLACE FUNCTION public.sale_line_move()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_org uuid;
begin
  if tg_op = 'INSERT' then
    select s.org_id into v_org from public.sales s where s.id = new.sale_id;
    if not found or v_org is distinct from new.org_id then
      raise exception 'La facture doit appartenir à la même entreprise que ses lignes.';
    end if;
    if not exists (select 1 from public.articles a where a.id = new.article_id and a.org_id = new.org_id) then
      raise exception 'Le produit doit appartenir à la même entreprise.';
    end if;
    insert into public.stock_moves(org_id, article_id, qty, reason, ref_id, warehouse_id)
      values (new.org_id, new.article_id, -new.qty, 'sale', new.id, new.warehouse_id);
  else
    insert into public.stock_moves(org_id, article_id, qty, reason, ref_id, warehouse_id)
      values (old.org_id, old.article_id, old.qty, 'sale', old.id, old.warehouse_id);
  end if;
  return null;
end
$function$
;

-- fonction save_cash_closure(p_day date, p_opening_usd numeric, p_opening_fc numeric, p_counted_usd numeric, p_counted_fc numeric, p_note text)
CREATE OR REPLACE FUNCTION public.save_cash_closure(p_day date, p_opening_usd numeric, p_opening_fc numeric, p_counted_usd numeric, p_counted_fc numeric, p_note text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  v_role text := public.my_role();
  v_data jsonb;
  v_rate numeric(14,2);
  v_open_usd numeric(14,2) := round(coalesce(p_opening_usd, 0), 2);
  v_open_fc numeric(14,2) := round(coalesce(p_opening_fc, 0), 2);
  v_count_usd numeric(14,2) := round(coalesce(p_counted_usd, 0), 2);
  v_count_fc numeric(14,2) := round(coalesce(p_counted_fc, 0), 2);
  v_in numeric(14,2);
  v_out numeric(14,2);
  v_expected numeric(14,2);
  v_counted_total numeric(14,2);
  v_difference numeric(14,2);
  v_old public.cash_closures%rowtype;
  v_summary jsonb;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if v_role = 'facturier' then raise exception 'La clôture globale est réservée au gérant et au responsable. Clôturez votre boutique.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then
    raise exception 'Seul le gérant, le responsable ou le facturier peut clôturer la caisse.';
  end if;
  -- Supabase peut rester sur la veille UTC pendant les premières heures du jour local.
  if p_day < current_date or p_day > current_date + 1 then raise exception 'Seule la clôture de la journée en cours peut être enregistrée ou corrigée.'; end if;
  if v_open_usd < 0 or v_open_fc < 0 or v_count_usd < 0 or v_count_fc < 0 then
    raise exception 'Les montants saisis ne peuvent pas être négatifs.';
  end if;
  if length(coalesce(p_note, '')) > 500 then raise exception 'La note ne peut pas dépasser 500 caractères.'; end if;

  -- Sérialise les tentatives de clôture pour l’entreprise afin qu’un deuxième facturier ne puisse pas écraser la première.
  if exists (select 1 from public.warehouses w where w.org_id = v_org and w.active and not exists (select 1 from public.cash_closures_shop c where c.org_id = v_org and c.warehouse_id = w.id and c.business_date = p_day)) then raise exception 'Clôturez d’abord chaque boutique (caisse par boutique) avant la clôture globale.'; end if;
  perform 1 from public.organizations o where o.id = v_org for update;
  select * into v_old from public.cash_closures
  where org_id = v_org and business_date = p_day for update;
  if found and v_role not in ('admin','manager') then
    raise exception 'Cette journée est déjà clôturée. Demandez au gérant ou au responsable de la corriger.';
  end if;

  v_data := public.cash_close_summary(p_day);
  v_rate := (v_data->>'exchange_rate')::numeric;
  v_in := (v_data->>'cash_in')::numeric;
  v_out := (v_data->>'cash_out')::numeric;
  v_expected := round(v_open_usd + v_open_fc / v_rate + v_in - v_out, 2);
  v_counted_total := round(v_count_usd + v_count_fc / v_rate, 2);
  v_difference := round(v_counted_total - v_expected, 2);
  v_summary := jsonb_build_object(
    'rate_date', v_data->'rate_date',
    'cash_sales', v_data->'cash_sales',
    'credit_payments', v_data->'credit_payments',
    'customer_deposits', v_data->'customer_deposits',
    'cash_in', v_data->'cash_in',
    'supplier_payments', v_data->'supplier_payments',
    'expenses', v_data->'expenses', 'cash_out', v_data->'cash_out'
  );

  insert into public.cash_closures (
    org_id, business_date, opening_usd, opening_fc, counted_usd, counted_fc,
    exchange_rate, expected_usd, counted_total_usd, difference_usd,
    summary, note, closed_by, closed_at
  ) values (
    v_org, p_day, v_open_usd, v_open_fc, v_count_usd, v_count_fc,
    v_rate, v_expected, v_counted_total, v_difference,
    v_summary, trim(coalesce(p_note, '')), auth.uid(), now()
  )
  on conflict (org_id, business_date) do update set
    opening_usd = excluded.opening_usd, opening_fc = excluded.opening_fc,
    counted_usd = excluded.counted_usd, counted_fc = excluded.counted_fc,
    exchange_rate = excluded.exchange_rate, expected_usd = excluded.expected_usd,
    counted_total_usd = excluded.counted_total_usd, difference_usd = excluded.difference_usd,
    summary = excluded.summary, note = excluded.note,
    closed_by = excluded.closed_by, closed_at = excluded.closed_at;

  return public.cash_close_summary(p_day);
end;
$function$
;

-- fonction save_customer_setup(p_steps jsonb)
CREATE OR REPLACE FUNCTION public.save_customer_setup(p_steps jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid;
  v_key text;
begin
  v_org := public.customer_org();

  if v_org is null or not exists (
    select 1
    from public.profiles
    where id = auth.uid()
      and role in ('admin', 'manager')
  ) then
    raise exception
      'Seul le gérant ou responsable peut enregistrer le démarrage.'
      using errcode = '42501';
  end if;

  if p_steps is null
    or jsonb_typeof(p_steps) <> 'object'
  then
    raise exception 'Étapes invalides.';
  end if;

  for v_key in select jsonb_object_keys(p_steps) loop
    if v_key not in (
      'entreprise', 'produits', 'clients', 'vente', 'sauvegarde'
    ) or jsonb_typeof(p_steps -> v_key) <> 'boolean' then
      raise exception 'Étape invalide.';
    end if;
  end loop;

  insert into public.customer_setup(id, steps, updated_by)
  values (v_org, p_steps, auth.uid())
  on conflict(id) do update
    set steps = excluded.steps,
        updated_by = excluded.updated_by,
        updated_at = now();
end;
$function$
;

-- fonction save_shop_closure(p_day date, p_warehouse uuid, p_open_usd numeric, p_open_fc numeric, p_count_usd numeric, p_count_fc numeric, p_note text)
CREATE OR REPLACE FUNCTION public.save_shop_closure(p_day date, p_warehouse uuid, p_open_usd numeric, p_open_fc numeric, p_count_usd numeric, p_count_fc numeric, p_note text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_org uuid := public.my_org();
  v_role text := public.my_role();
  v_data jsonb;
  v_rate numeric(14,2);
  v_oU numeric(14,2) := round(coalesce(p_open_usd, 0), 2);
  v_oF numeric(14,2) := round(coalesce(p_open_fc, 0), 2);
  v_cU numeric(14,2) := round(coalesce(p_count_usd, 0), 2);
  v_cF numeric(14,2) := round(coalesce(p_count_fc, 0), 2);
  v_expected numeric(14,2);
  v_counted numeric(14,2);
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then raise exception 'Vous ne pouvez pas clôturer la caisse.'; end if;
  if v_role = 'facturier' and public.my_shop() is distinct from p_warehouse then raise exception 'Vous ne pouvez clôturer que votre boutique.'; end if;
  if p_day < current_date or p_day > current_date + 1 then raise exception 'Seule la clôture de la journée en cours peut être enregistrée.'; end if;
  if v_oU < 0 or v_oF < 0 or v_cU < 0 or v_cF < 0 then raise exception 'Les montants saisis ne peuvent pas être négatifs.'; end if;
  if length(coalesce(p_note, '')) > 500 then raise exception 'La note ne peut pas dépasser 500 caractères.'; end if;

  perform 1 from public.organizations o where o.id = v_org for update;
  if v_role not in ('admin','manager') and exists (select 1 from public.cash_closures_shop c where c.org_id = v_org and c.warehouse_id = p_warehouse and c.business_date = p_day) then
    raise exception 'Cette boutique est déjà clôturée. Demandez au gérant ou au responsable de la corriger.';
  end if;

  v_data := public.cash_close_summary_shop(p_day, p_warehouse);
  v_rate := (v_data->>'exchange_rate')::numeric;
  v_expected := round(v_oU + v_oF / v_rate + (v_data->>'cash_in')::numeric, 2);
  v_counted := round(v_cU + v_cF / v_rate, 2);

  insert into public.cash_closures_shop (org_id, warehouse_id, business_date, opening_usd, opening_fc, counted_usd, counted_fc,
    exchange_rate, expected_usd, counted_total_usd, difference_usd, cash_sales, credit_payments, note, closed_by, closed_at)
  values (v_org, p_warehouse, p_day, v_oU, v_oF, v_cU, v_cF, v_rate, v_expected, v_counted, round(v_counted - v_expected, 2),
    (v_data->>'cash_sales')::numeric, (v_data->>'credit_payments')::numeric, trim(coalesce(p_note, '')), auth.uid(), now())
  on conflict (org_id, warehouse_id, business_date) do update set
    opening_usd = excluded.opening_usd, opening_fc = excluded.opening_fc, counted_usd = excluded.counted_usd, counted_fc = excluded.counted_fc,
    exchange_rate = excluded.exchange_rate, expected_usd = excluded.expected_usd, counted_total_usd = excluded.counted_total_usd,
    difference_usd = excluded.difference_usd, cash_sales = excluded.cash_sales, credit_payments = excluded.credit_payments,
    note = excluded.note, closed_by = excluded.closed_by, closed_at = excluded.closed_at;

  return v_data;
end;
$function$
;

-- fonction search_sales(p_term text, p_limit integer, p_offset integer)
CREATE OR REPLACE FUNCTION public.search_sales(p_term text, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0)
 RETURNS SETOF uuid
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select s.id
  from public.sales s
  where s.org_id = public.my_org()
    and (
      s.number ilike '%' || p_term || '%'
      or s.customer_label ilike '%' || p_term || '%'
      or exists (
        select 1 from public.customers c
        where c.id = s.customer_id and c.name ilike '%' || p_term || '%'
      )
      or exists (
        select 1 from public.sale_lines l
        join public.articles a on a.id = l.article_id
        where l.sale_id = s.id and (a.name ilike '%' || p_term || '%' or a.sku ilike '%' || p_term || '%')
      )
    )
  order by s.sold_at desc, s.created_at desc
  limit p_limit offset p_offset;
$function$
;

-- fonction set_barcode_enabled(p_on boolean)
CREATE OR REPLACE FUNCTION public.set_barcode_enabled(p_on boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid := public.my_org();
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if public.my_role() <> 'admin' then raise exception 'Seul le gérant peut modifier ce réglage.'; end if;
  update public.organizations set barcode_enabled = coalesce(p_on, false) where id = v_org;
end;
$function$
;

-- fonction set_business_type(p_type text)
CREATE OR REPLACE FUNCTION public.set_business_type(p_type text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if public.my_role() <> 'admin' then raise exception 'Réservé au gérant.'; end if;
  update public.organizations set business_type = p_type where id = public.my_org();
end; $function$
;

-- fonction set_company_header(p_org uuid, p_name text, p_address text, p_phone text, p_email text, p_tax_id text, p_rc text)
CREATE OR REPLACE FUNCTION public.set_company_header(p_org uuid, p_name text, p_address text, p_phone text, p_email text, p_tax_id text, p_rc text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur de KaPya.'; end if;
  if char_length(trim(coalesce(p_name, ''))) < 2 then raise exception 'Indiquez le nom de l’entreprise.'; end if;
  update public.organizations set
    name = trim(p_name),
    address = nullif(trim(coalesce(p_address, '')), ''),
    phone = nullif(trim(coalesce(p_phone, '')), ''),
    email = nullif(trim(coalesce(p_email, '')), ''),
    tax_id = nullif(trim(coalesce(p_tax_id, '')), ''),
    rc = nullif(trim(coalesce(p_rc, '')), '')
  where id = p_org;
  if not found then raise exception 'Entreprise introuvable.'; end if;
end; $function$
;

-- fonction set_company_logo(p_org uuid, p_logo text)
CREATE OR REPLACE FUNCTION public.set_company_logo(p_org uuid, p_logo text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur de KaPya.'; end if;
  if p_logo is not null and p_logo <> '' then
    if p_logo !~* '^data:image/(png|jpeg|jpg|webp);base64,' then raise exception 'Le logo doit être une image PNG, JPEG ou WebP.'; end if;
    if length(p_logo) > 200000 then raise exception 'Le logo est trop lourd (150 Ko maximum).'; end if;
  end if;
  update public.organizations set logo = nullif(p_logo, '') where id = p_org;
  if not found then raise exception 'Entreprise introuvable.'; end if;
end; $function$
;

-- fonction set_discounts_enabled(p_on boolean)
CREATE OR REPLACE FUNCTION public.set_discounts_enabled(p_on boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if public.my_role() <> 'admin' then raise exception 'Réservé au gérant.'; end if;
  update public.organizations set discounts_enabled = coalesce(p_on, false) where id = public.my_org();
end; $function$
;

-- fonction set_hidden_features(p_list text[])
CREATE OR REPLACE FUNCTION public.set_hidden_features(p_list text[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if public.my_role() <> 'admin' then raise exception 'Réservé au gérant.'; end if;
  update public.organizations set hidden_features = coalesce(p_list, '{}') where id = public.my_org();
end; $function$
;

-- fonction set_initial_payment_method(p_sale uuid, p_method text, p_reference text, p_operator text)
CREATE OR REPLACE FUNCTION public.set_initial_payment_method(p_sale uuid, p_method text, p_reference text DEFAULT NULL::text, p_operator text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_ref text := nullif(trim(coalesce(p_reference, '')), ''); v_sale record;
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  if p_method not in ('cash','mobile_money','bank') then raise exception 'Mode de paiement inconnu.'; end if;
  if p_method <> 'cash' and (v_ref is null or char_length(v_ref) < 3) then raise exception 'Saisissez la référence de la transaction (mobile money ou virement).'; end if;
  if p_method = 'mobile_money' and p_operator not in ('airtel','mpesa','orange','autre') then raise exception 'Choisissez l’opérateur mobile money.'; end if;
  select s.* into v_sale from public.sales s where s.id = p_sale and s.org_id = public.my_org();
  if v_sale is null then raise exception 'Facture introuvable.'; end if;
  if public.my_role() = 'facturier' and v_sale.warehouse_id is distinct from public.my_shop() then raise exception 'Vous ne pouvez modifier que les ventes de votre boutique.'; end if;
  update public.sale_payments set method = p_method, reference = case when p_method = 'cash' then null else v_ref end,
    operator = case when p_method = 'mobile_money' then p_operator else null end
  where sale_id = p_sale and kind = 'initial';
end; $function$
;

-- fonction set_inventory_count(p_inventory uuid, p_article uuid, p_counted numeric)
CREATE OR REPLACE FUNCTION public.set_inventory_count(p_inventory uuid, p_article uuid, p_counted numeric)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid := public.my_org();
  v_status text;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(public.my_role() not in ('admin', 'manager'), true) then
    raise exception 'Seul le gérant ou le responsable peut compter un inventaire.';
  end if;
  if p_counted is not null and (p_counted < 0 or p_counted <> round(p_counted, 3)) then
    raise exception 'La quantité comptée doit être positive, avec trois décimales au plus.';
  end if;

  select status into v_status from public.inventories
  where id = p_inventory and org_id = v_org for update;
  if not found then raise exception 'Inventaire introuvable.'; end if;
  if v_status <> 'draft' then raise exception 'Cet inventaire est déjà validé.'; end if;

  update public.inventory_lines set counted = p_counted
  where inventory_id = p_inventory and article_id = p_article and org_id = v_org;
  if not found then raise exception 'Ce produit ne fait pas partie de cet inventaire.'; end if;
end;
$function$
;

-- fonction set_receipt_footer(p_org uuid, p_text text)
CREATE OR REPLACE FUNCTION public.set_receipt_footer(p_org uuid, p_text text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur de KaPya.'; end if;
  if length(coalesce(p_text, '')) > 500 then raise exception 'Le pied de page ne peut pas dépasser 500 caractères.'; end if;
  update public.organizations set receipt_footer = nullif(trim(coalesce(p_text, '')), '') where id = p_org;
  if not found then raise exception 'Entreprise introuvable.'; end if;
end; $function$
;

-- fonction set_sale_payment_method(p_sale uuid, p_method text, p_reference text, p_operator text)
CREATE OR REPLACE FUNCTION public.set_sale_payment_method(p_sale uuid, p_method text, p_reference text DEFAULT NULL::text, p_operator text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_ref text := nullif(trim(coalesce(p_reference, '')), ''); v_sale record;
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  if p_method not in ('cash','mobile_money','bank') then raise exception 'Mode de paiement inconnu.'; end if;
  if p_method <> 'cash' and (v_ref is null or char_length(v_ref) < 3) then raise exception 'Saisissez la référence de la transaction (mobile money ou virement).'; end if;
  if p_method = 'mobile_money' and p_operator not in ('airtel','mpesa','orange','autre') then raise exception 'Choisissez l’opérateur mobile money.'; end if;
  select s.* into v_sale from public.sales s where s.id = p_sale and s.org_id = public.my_org();
  if v_sale is null then raise exception 'Facture introuvable.'; end if;
  if public.my_role() = 'facturier' and v_sale.warehouse_id is distinct from public.my_shop() then raise exception 'Vous ne pouvez modifier que les ventes de votre boutique.'; end if;
  update public.sales set payment_method = p_method, payment_reference = case when p_method = 'cash' then null else v_ref end,
    payment_operator = case when p_method = 'mobile_money' then p_operator else null end where id = p_sale;
end; $function$
;

-- fonction set_sale_pickup(p_sale uuid, p_pickup boolean)
CREATE OR REPLACE FUNCTION public.set_sale_pickup(p_sale uuid, p_pickup boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  update public.sales set to_pickup = coalesce(p_pickup, false) where id = p_sale and org_id = public.my_org();
  if not found then raise exception 'Facture introuvable.'; end if;
end; $function$
;

-- fonction set_support_status(p_ticket uuid, p_status text)
CREATE OR REPLACE FUNCTION public.set_support_status(p_ticket uuid, p_status text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès plateforme requis.'
      using errcode = '42501';
  end if;

  update public.support_tickets
  set status = p_status, updated_at = now()
  where id = p_ticket;

  if not found then
    raise exception 'Demande introuvable.';
  end if;
end;
$function$
;

-- fonction set_vat(p_on boolean, p_rate numeric)
CREATE OR REPLACE FUNCTION public.set_vat(p_on boolean, p_rate numeric)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if p_rate is null or p_rate < 0 or p_rate > 100 then
    raise exception 'Taux de TVA invalide';
  end if;
  -- « role » : colonne du rôle dans profiles
  if not exists (select 1 from public.profiles where id = auth.uid() and role = 'admin') then
    raise exception 'Réservé à l''administrateur';
  end if;
  update public.organizations
     set vat_enabled = p_on, vat_rate = p_rate
   where id = (select org_id from public.profiles where id = auth.uid());
end;
$function$
;

-- fonction current_vat_rate()
-- Taux à figer sur une pièce au moment de sa création : 0 si la TVA est désactivée.
CREATE OR REPLACE FUNCTION public.current_vat_rate()
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select case when coalesce(o.vat_enabled, false) then coalesce(o.vat_rate, 0) else 0 end
  from public.organizations o
  where o.id = public.my_org()
$function$
;

-- fonction settle_reseller_commission(p_id uuid, p_reference text)
CREATE OR REPLACE FUNCTION public.settle_reseller_commission(p_id uuid, p_reference text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès plateforme requis.'
      using errcode = '42501';
  end if;

  if p_reference is null
    or length(trim(p_reference)) not between 3 and 200
  then
    raise exception 'Référence du versement requise.';
  end if;

  perform 1
  from public.commercial_payments
  where id = (
    select payment_id
    from public.reseller_commissions
    where id = p_id
  )
  for update;

  update public.reseller_commissions c
  set status = 'payee',
      settled_at = now(),
      settled_by = auth.uid(),
      settlement_reference = trim(p_reference)
  where c.id = p_id
    and c.status = 'a_payer'
    and exists (
      select 1
      from public.commercial_payments p
      where p.id = c.payment_id
        and p.voided_at is null
    );

  if not found then
    raise exception 'Commission non payable ou paiement annulé.';
  end if;
end;
$function$
;

-- fonction snapshot_sale_line_cost()
CREATE OR REPLACE FUNCTION public.snapshot_sale_line_cost()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.sale_cost_snapshots(sale_line_id,org_id,unit_cost_at_sale,cost_is_estimated)
  select new.id,new.org_id,coalesce(a.price_buy,0),false
  from public.articles a where a.id = new.article_id and a.org_id = new.org_id;
  if not found then raise exception 'Article introuvable dans votre entreprise.'; end if;
  return null;
end $function$
;

-- fonction touch_updated_at()
CREATE OR REPLACE FUNCTION public.touch_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  new.updated_at := now();
  return new;
end;
$function$
;

-- fonction transfer_line_move()
CREATE OR REPLACE FUNCTION public.transfer_line_move()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_from uuid; v_to uuid; v_org uuid;
begin
  select t.from_warehouse_id, t.to_warehouse_id, t.org_id
    into v_from, v_to, v_org
  from public.transfers t where t.id = new.transfer_id;

  if not found or v_org is distinct from new.org_id then
    raise exception 'Le transfert doit appartenir à la même entreprise que ses lignes.';
  end if;
  if not exists (select 1 from public.articles a where a.id = new.article_id and a.org_id = new.org_id) then
    raise exception 'Le produit doit appartenir à la même entreprise.';
  end if;
  if coalesce(new.qty, 0) <= 0 then raise exception 'La quantité transférée doit être supérieure à zéro.'; end if;
  if v_from is null or v_to is null or not exists (
    select 1 from public.warehouses w where w.id = v_from and w.org_id = new.org_id
  ) or not exists (
    select 1 from public.warehouses w where w.id = v_to and w.org_id = new.org_id
  ) then
    raise exception 'Les deux dépôts du transfert doivent appartenir à la même entreprise.';
  end if;

  insert into public.stock_moves(org_id, article_id, qty, reason, ref_id, warehouse_id)
    values (new.org_id, new.article_id, -new.qty, 'transfer', new.transfer_id, v_from);
  insert into public.stock_moves(org_id, article_id, qty, reason, ref_id, warehouse_id)
    values (new.org_id, new.article_id, new.qty, 'transfer', new.transfer_id, v_to);
  return null;
end
$function$
;

-- fonction update_credit_payment(p_payment_id uuid, p_amount numeric, p_paid_at date)
CREATE OR REPLACE FUNCTION public.update_credit_payment(p_payment_id uuid, p_amount numeric, p_paid_at date)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_payment public.sale_payments%rowtype;
  v_sale public.sales%rowtype;
  v_total numeric;
  v_new_paid numeric;
  v_role text := public.my_role();
begin
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier','comptable'), true) then raise exception 'Vous n’avez pas le droit de modifier un paiement.'; end if;
  p_amount := round(coalesce(p_amount, 0), 2);
  if p_amount <= 0 then raise exception 'Le montant doit être supérieur à zéro.'; end if;
  select * into v_payment from public.sale_payments where id = p_payment_id and org_id = public.my_org() and kind = 'payment' for update;
  if not found then raise exception 'Paiement introuvable ou non modifiable.'; end if;
  select * into v_sale from public.sales where id = v_payment.sale_id and org_id = public.my_org() for update;
  if not found then raise exception 'Facture introuvable.'; end if;
  select round(coalesce(sum(l.qty * l.unit_price), 0), 2) into v_total from public.sale_lines l where l.sale_id = v_sale.id and l.org_id = v_sale.org_id;
  v_new_paid := coalesce(v_sale.paid, 0) - v_payment.amount + p_amount;
  if v_new_paid > v_total then raise exception 'Le nouveau montant dépasse le total de la facture.'; end if;
  update public.sale_payments set amount = p_amount, paid_at = coalesce(p_paid_at, current_date) where id = v_payment.id;
  update public.sales set paid = v_new_paid where id = v_sale.id;
end $function$
;

-- fonction update_sale(p_id uuid, p_customer uuid, p_customer_label text, p_date date, p_lines jsonb, p_payment text, p_paid numeric, p_deposit_id uuid, p_advance_amount numeric)
CREATE OR REPLACE FUNCTION public.update_sale(p_id uuid, p_customer uuid, p_customer_label text, p_date date, p_lines jsonb, p_payment text, p_paid numeric, p_deposit_id uuid DEFAULT NULL::uuid, p_advance_amount numeric DEFAULT 0)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare
  r record;
  total numeric := 0;
  v_wh uuid;
begin
  if auth.uid() is null then raise exception 'Connexion requise.'; end if;
  if public.my_role() not in ('admin','manager','facturier') then
    raise exception 'Vous n’avez pas le droit de modifier cette facture.';
  end if;
  if not exists (select 1 from public.sales where id = p_id and org_id = public.my_org()) then
    raise exception 'Facture introuvable dans votre entreprise.';
  end if;
  if jsonb_array_length(coalesce(p_lines,'[]'::jsonb)) = 0 then
    raise exception 'Ajoutez au moins un produit.';
  end if;
  if coalesce(p_payment,'cash') not in ('cash','credit') then
    raise exception 'Mode de paiement invalide.';
  end if;
  if coalesce(p_advance_amount,0) <> 0 or p_deposit_id is not null then
    raise exception 'Une facture existante ne peut pas utiliser un nouvel acompte lors de sa modification.';
  end if;

  -- Dépôt de la facture : c'est son stock qui doit suffire
  select warehouse_id into v_wh from public.sales where id = p_id and org_id = public.my_org();

  delete from public.sale_lines where sale_id = p_id;
  for r in
    select distinct (l->>'article_id') as aid
    from jsonb_array_elements(p_lines) l order by 1
  loop
    perform pg_advisory_xact_lock(hashtextextended(r.aid, 0));
  end loop;

  for r in
    select a.name, coalesce(s.qty, 0) as dispo
    from jsonb_array_elements(p_lines) l
    join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=public.my_org()
    left join public.warehouse_stock s on s.article_id = a.id and s.warehouse_id = v_wh
    group by a.id, a.name, s.qty
    having sum((l->>'qty')::numeric) > coalesce(s.qty, 0)
  loop
    raise exception 'Stock insuffisant pour % : % disponible(s).', r.name, r.dispo;
  end loop;

  if (select count(*) from jsonb_array_elements(p_lines) l
      join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=public.my_org())
      <> jsonb_array_length(p_lines) then
    raise exception 'Un article est introuvable dans votre entreprise.';
  end if;

  select coalesce(sum((l->>'qty')::numeric * (l->>'unit_price')::numeric),0)
    into total from jsonb_array_elements(p_lines) l;
  update public.sales set
    customer_id = p_customer,
    customer_label = nullif(trim(coalesce(p_customer_label,'')),''),
    sold_at = coalesce(p_date, sold_at),
    payment = coalesce(p_payment,'cash'),
    paid = case when coalesce(p_payment,'cash') = 'cash'
      then total else least(greatest(coalesce(p_paid,0),0), total) end
  where id = p_id and org_id = public.my_org();

  insert into public.sale_lines(sale_id, article_id, qty, unit_price, discount_pct)
    select p_id, (l->>'article_id')::uuid, (l->>'qty')::numeric, (l->>'unit_price')::numeric, coalesce((l->>'discount_pct')::numeric,0)
    from jsonb_array_elements(p_lines) l
    join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=public.my_org();
  return p_id;
end
$function$
;

-- fonction validate_inventory(p_inventory uuid)
CREATE OR REPLACE FUNCTION public.validate_inventory(p_inventory uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_org uuid := public.my_org();
  v_inv public.inventories%rowtype;
  v_ligne record;
  v_actuel numeric(14,3);
  v_ecart numeric(14,3);
  v_corrections integer := 0;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(public.my_role() not in ('admin', 'manager'), true) then
    raise exception 'Seul le gérant ou le responsable peut valider un inventaire.';
  end if;

  select * into v_inv from public.inventories
  where id = p_inventory and org_id = v_org for update;
  if not found then raise exception 'Inventaire introuvable.'; end if;
  if v_inv.status <> 'draft' then raise exception 'Cet inventaire est déjà validé.'; end if;

  for v_ligne in
    select article_id, counted from public.inventory_lines
    where inventory_id = p_inventory and counted is not null order by article_id
  loop
    select qty into v_actuel from public.warehouse_stock
    where org_id = v_org and warehouse_id = v_inv.warehouse_id and article_id = v_ligne.article_id;
    v_ecart := round(v_ligne.counted - coalesce(v_actuel, 0), 3);
    if v_ecart <> 0 then
      -- La contrainte sur stock_moves n'autorise pas de motif dédié : on utilise
      -- 'adjustment' et ref_id pointe vers l'inventaire pour garder la trace.
      insert into public.stock_moves (org_id, article_id, qty, reason, ref_id, warehouse_id)
      values (v_org, v_ligne.article_id, v_ecart, 'adjustment', p_inventory, v_inv.warehouse_id);
      v_corrections := v_corrections + 1;
    end if;
  end loop;

  update public.inventories
  set status = 'validated', validated_by = auth.uid(), validated_at = now()
  where id = p_inventory;

  return v_corrections;
end;
$function$
;

-- fonction valider_paiement(p_id uuid)
CREATE OR REPLACE FUNCTION public.valider_paiement(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare p paiements_abonnement%rowtype;
begin
  if not public.is_platform_admin() then raise exception 'Réservé au super administrateur.'; end if;
  select * into p from paiements_abonnement where id = p_id for update;
  if not found then raise exception 'Paiement introuvable.'; end if;
  if p.statut <> 'en_attente' then raise exception 'Ce paiement a déjà été traité.'; end if;
  update organizations set
    plan = p.plan,
    status = 'active',
    expires_at = (greatest(coalesce(expires_at::timestamptz, now()), now()) + interval '30 days')::date
  where id = p.org_id;
  update paiements_abonnement set statut = 'valide', validated_at = now() where id = p_id;
end $function$
;

-- fonction void_commercial_payment(p_id uuid, p_reason text)
CREATE OR REPLACE FUNCTION public.void_commercial_payment(p_id uuid, p_reason text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  v_due uuid;
begin
  if not coalesce(public.is_platform_admin(), false) then
    raise exception 'Accès réservé à la plateforme.'
      using errcode = '42501';
  end if;

  if p_reason is null
    or length(trim(p_reason)) not between 3 and 500
  then
    raise exception 'Motif de 3 à 500 caractères requis.';
  end if;

  select due_id into v_due
  from public.commercial_payments
  where id = p_id;

  if not found then
    raise exception 'Paiement introuvable.';
  end if;

  perform 1
  from public.commercial_dues
  where id = v_due
  for update;

  update public.commercial_payments
  set voided_at = now(),
      voided_by = auth.uid(),
      void_reason = trim(p_reason)
  where id = p_id and voided_at is null;

  if not found then
    raise exception 'Paiement déjà annulé.';
  end if;
end;
$function$
;

-- fonction warehouse_of_org(p_org uuid)
CREATE OR REPLACE FUNCTION public.warehouse_of_org(p_org uuid)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id uuid;
begin
  select id into v_id from public.warehouses where org_id = p_org and is_default;
  if v_id is null then
    insert into public.warehouses(org_id, name, is_default) values (p_org, 'Dépôt principal', true)
      on conflict do nothing returning id into v_id;
    if v_id is null then
      select id into v_id from public.warehouses where org_id = p_org and is_default;
    end if;
  end if;
  return v_id;
end $function$
;

alter table public.app_errors alter column org_id set default public.my_org();

alter table public.app_errors alter column user_id set default auth.uid();

alter table public.app_errors alter column role set default public.my_role();

alter table public.app_errors alter column created_at set default now();

alter table public.articles alter column id set default gen_random_uuid();

alter table public.articles alter column org_id set default public.my_org();

alter table public.articles alter column unit set default 'pce'::text;

alter table public.articles alter column price_sell set default 0;

alter table public.articles alter column price_buy set default 0;

alter table public.articles alter column stock set default 0;

alter table public.articles alter column min_stock set default 0;

alter table public.articles alter column created_at set default now();

alter table public.articles alter column track_expiry set default false;

alter table public.articles alter column version set default 1;

alter table public.articles alter column updated_at set default now();

alter table public.audit_log alter column occurred_at set default now();

alter table public.audit_log alter column actor_name set default ''::text;

alter table public.audit_log alter column actor_role set default ''::text;

alter table public.audit_log alter column summary set default ''::text;

alter table public.auto_backups alter column created_at set default now();

alter table public.business_expenses alter column id set default gen_random_uuid();

alter table public.business_expenses alter column org_id set default public.my_org();

alter table public.business_expenses alter column paid_at set default CURRENT_DATE;

alter table public.business_expenses alter column created_by set default auth.uid();

alter table public.business_expenses alter column created_at set default now();

alter table public.cash_closures alter column id set default gen_random_uuid();

alter table public.cash_closures alter column opening_usd set default 0;

alter table public.cash_closures alter column opening_fc set default 0;

alter table public.cash_closures alter column summary set default '{}'::jsonb;

alter table public.cash_closures alter column note set default ''::text;

alter table public.cash_closures alter column closed_at set default now();

alter table public.cash_closures_shop alter column id set default gen_random_uuid();

alter table public.cash_closures_shop alter column org_id set default public.my_org();

alter table public.cash_closures_shop alter column opening_usd set default 0;

alter table public.cash_closures_shop alter column opening_fc set default 0;

alter table public.cash_closures_shop alter column counted_usd set default 0;

alter table public.cash_closures_shop alter column counted_fc set default 0;

alter table public.cash_closures_shop alter column cash_sales set default 0;

alter table public.cash_closures_shop alter column credit_payments set default 0;

alter table public.cash_closures_shop alter column note set default ''::text;

alter table public.cash_closures_shop alter column closed_at set default now();

alter table public.commercial_accounts alter column contact_name set default ''::text;

alter table public.commercial_accounts alter column contact_phone set default ''::text;

alter table public.commercial_accounts alter column contact_email set default ''::text;

alter table public.commercial_accounts alter column stage set default 'pilote'::text;

alter table public.commercial_accounts alter column cycle set default 'mensuel'::text;

alter table public.commercial_accounts alter column currency set default 'USD'::text;

alter table public.commercial_accounts alter column installed set default false;

alter table public.commercial_accounts alter column trained set default false;

alter table public.commercial_accounts alter column backup_checked set default false;

alter table public.commercial_accounts alter column isolation_checked set default false;

alter table public.commercial_accounts alter column notes set default ''::text;

alter table public.commercial_accounts alter column updated_at set default now();

alter table public.commercial_documents alter column customer_address set default ''::text;

alter table public.commercial_documents alter column status set default 'brouillon'::text;

alter table public.commercial_documents alter column created_at set default now();

alter table public.commercial_dues alter column created_at set default now();

alter table public.commercial_payments alter column reference set default ''::text;

alter table public.commercial_payments alter column created_at set default now();

alter table public.commercial_resellers alter column email set default ''::text;

alter table public.commercial_resellers alter column phone set default ''::text;

alter table public.commercial_resellers alter column rate set default 0;

alter table public.commercial_resellers alter column active set default true;

alter table public.commercial_resellers alter column created_at set default now();

alter table public.commercial_seller alter column id set default 'main'::text;

alter table public.commercial_seller alter column name set default ''::text;

alter table public.commercial_seller alter column address set default ''::text;

alter table public.commercial_seller alter column email set default ''::text;

alter table public.commercial_seller alter column phone set default ''::text;

alter table public.commercial_seller alter column legal_id set default ''::text;

alter table public.commercial_seller alter column terms set default ''::text;

alter table public.commercial_seller alter column updated_at set default now();

alter table public.company_codes alter column code set default upper(substr(md5(((random())::text || (clock_timestamp())::text)), 1, 8));

alter table public.company_codes alter column created_at set default now();

alter table public.credit_note_lines alter column id set default gen_random_uuid();

alter table public.credit_note_lines alter column org_id set default public.my_org();

alter table public.credit_notes alter column id set default gen_random_uuid();

alter table public.credit_notes alter column org_id set default public.my_org();

alter table public.credit_notes alter column issued_on set default CURRENT_DATE;

alter table public.credit_notes alter column note set default ''::text;

alter table public.credit_notes alter column created_by set default auth.uid();

alter table public.credit_notes alter column created_at set default now();

alter table public.customer_deposit_counters alter column last_number set default 0;

alter table public.customer_deposits alter column id set default gen_random_uuid();

alter table public.customer_deposits alter column org_id set default public.my_org();

alter table public.customer_deposits alter column received_at set default CURRENT_DATE;

alter table public.customer_deposits alter column created_by set default auth.uid();

alter table public.customer_deposits alter column created_at set default now();

alter table public.customer_opening_balances alter column id set default gen_random_uuid();

alter table public.customer_opening_balances alter column org_id set default public.my_org();

alter table public.customer_opening_balances alter column currency set default 'USD'::text;

alter table public.customer_opening_balances alter column opening_debt set default 0;

alter table public.customer_opening_balances alter column opening_deposit set default 0;

alter table public.customer_opening_balances alter column remaining_debt set default 0;

alter table public.customer_opening_balances alter column remaining_deposit set default 0;

alter table public.customer_opening_balances alter column created_at set default now();

alter table public.customer_opening_balances alter column updated_at set default now();

alter table public.customer_opening_balances alter column version set default 1;

alter table public.customer_return_lines alter column id set default gen_random_uuid();

alter table public.customer_return_lines alter column org_id set default public.my_org();

alter table public.customer_returns alter column id set default gen_random_uuid();

alter table public.customer_returns alter column org_id set default public.my_org();

alter table public.customer_returns alter column returned_on set default CURRENT_DATE;

alter table public.customer_returns alter column total_usd set default 0;

alter table public.customer_returns alter column note set default ''::text;

alter table public.customer_returns alter column created_by set default auth.uid();

alter table public.customer_returns alter column created_at set default now();

alter table public.customer_setup alter column steps set default '{}'::jsonb;

alter table public.customer_setup alter column updated_at set default now();

alter table public.customers alter column id set default gen_random_uuid();

alter table public.customers alter column org_id set default public.my_org();

alter table public.customers alter column created_at set default now();

alter table public.customers alter column version set default 1;

alter table public.customers alter column updated_at set default now();

alter table public.dashboard_preferences alter column updated_at set default now();

alter table public.document_counters alter column last set default 0;

alter table public.inventories alter column id set default gen_random_uuid();

alter table public.inventories alter column org_id set default public.my_org();

alter table public.inventories alter column status set default 'draft'::text;

alter table public.inventories alter column created_by set default auth.uid();

alter table public.inventories alter column created_at set default now();

alter table public.inventory_lines alter column id set default gen_random_uuid();

alter table public.inventory_lines alter column org_id set default public.my_org();

alter table public.inventory_lines alter column theoretical set default 0;

alter table public.invitations alter column id set default gen_random_uuid();

alter table public.invitations alter column invited_by set default auth.uid();

alter table public.invitations alter column created_at set default now();

alter table public.invitations alter column expires_at set default (now() + '7 days'::interval);

alter table public.invoice_counters alter column last set default 0;

alter table public.number_ranges alter column created_at set default now();

alter table public.organizations alter column id set default gen_random_uuid();

alter table public.organizations alter column created_at set default now();

alter table public.organizations alter column status set default 'active'::text;

alter table public.organizations alter column plan set default 'standard'::text;

alter table public.organizations alter column business_type set default 'commerce'::text;

alter table public.organizations alter column discounts_enabled set default false;

alter table public.organizations alter column vat_enabled set default false;

alter table public.organizations alter column vat_rate set default 16;

alter table public.organizations alter column barcode_enabled set default false;

alter table public.paiements_abonnement alter column id set default gen_random_uuid();

alter table public.paiements_abonnement alter column statut set default 'en_attente'::text;

alter table public.paiements_abonnement alter column created_at set default now();

alter table public.platform_audit alter column created_at set default now();

alter table public.profiles alter column role set default 'user'::text;

alter table public.profiles alter column created_at set default now();

alter table public.proforma_lines alter column id set default gen_random_uuid();

alter table public.proforma_lines alter column org_id set default public.my_org();

alter table public.proformas alter column id set default gen_random_uuid();

alter table public.proformas alter column org_id set default public.my_org();

alter table public.proformas alter column issued_on set default CURRENT_DATE;

alter table public.proformas alter column total_usd set default 0;

alter table public.proformas alter column note set default ''::text;

alter table public.proformas alter column status set default 'draft'::text;

alter table public.proformas alter column created_by set default auth.uid();

alter table public.proformas alter column created_at set default now();

alter table public.purchase_lines alter column id set default gen_random_uuid();

alter table public.purchase_lines alter column org_id set default public.my_org();

alter table public.purchase_lines alter column unit_cost set default 0;

alter table public.purchase_order_lines alter column id set default gen_random_uuid();

alter table public.purchase_order_lines alter column org_id set default public.my_org();

alter table public.purchase_order_lines alter column unit_cost set default 0;

alter table public.purchase_orders alter column id set default gen_random_uuid();

alter table public.purchase_orders alter column org_id set default public.my_org();

alter table public.purchase_orders alter column issued_on set default CURRENT_DATE;

alter table public.purchase_orders alter column total_usd set default 0;

alter table public.purchase_orders alter column status set default 'draft'::text;

alter table public.purchase_orders alter column note set default ''::text;

alter table public.purchase_orders alter column created_by set default auth.uid();

alter table public.purchase_orders alter column created_at set default now();

alter table public.purchase_payment_balances alter column org_id set default public.my_org();

alter table public.purchase_payment_balances alter column created_at set default now();

alter table public.purchase_payments alter column id set default gen_random_uuid();

alter table public.purchase_payments alter column org_id set default public.my_org();

alter table public.purchase_payments alter column paid_at set default CURRENT_DATE;

alter table public.purchase_payments alter column created_by set default auth.uid();

alter table public.purchase_payments alter column created_at set default now();

alter table public.purchases alter column id set default gen_random_uuid();

alter table public.purchases alter column org_id set default public.my_org();

alter table public.purchases alter column bought_at set default CURRENT_DATE;

alter table public.purchases alter column created_at set default now();

alter table public.purchases alter column warehouse_id set default public.default_warehouse();

alter table public.push_subscriptions alter column id set default gen_random_uuid();

alter table public.push_subscriptions alter column user_id set default auth.uid();

alter table public.push_subscriptions alter column created_at set default now();

alter table public.reseller_clients alter column assigned_at set default now();

alter table public.reseller_commissions alter column status set default 'a_payer'::text;

alter table public.reseller_commissions alter column created_at set default now();

alter table public.sale_cost_snapshots alter column org_id set default public.my_org();

alter table public.sale_cost_snapshots alter column unit_cost_at_sale set default 0;

alter table public.sale_cost_snapshots alter column cost_is_estimated set default false;

alter table public.sale_cost_snapshots alter column created_at set default now();

alter table public.sale_lines alter column id set default gen_random_uuid();

alter table public.sale_lines alter column org_id set default public.my_org();

alter table public.sale_lines alter column unit_price set default 0;

alter table public.sale_lines alter column cost_is_estimated set default false;

alter table public.sale_lines alter column discount_pct set default 0;

alter table public.sale_payments alter column id set default gen_random_uuid();

alter table public.sale_payments alter column org_id set default public.my_org();

alter table public.sale_payments alter column paid_at set default CURRENT_DATE;

alter table public.sale_payments alter column kind set default 'payment'::text;

alter table public.sale_payments alter column created_by set default auth.uid();

alter table public.sale_payments alter column created_at set default now();

alter table public.sale_payments alter column method set default 'cash'::text;

alter table public.sales alter column id set default gen_random_uuid();

alter table public.sales alter column org_id set default public.my_org();

alter table public.sales alter column sold_at set default CURRENT_DATE;

alter table public.sales alter column created_at set default now();

alter table public.sales alter column payment set default 'cash'::text;

alter table public.sales alter column paid set default 0;

alter table public.sales alter column warehouse_id set default public.default_warehouse();

alter table public.sales alter column payment_method set default 'cash'::text;

alter table public.sales alter column to_pickup set default false;

alter table public.sales_prospects alter column contact_name set default ''::text;

alter table public.sales_prospects alter column email set default ''::text;

alter table public.sales_prospects alter column phone set default ''::text;

alter table public.sales_prospects alter column stage set default 'a_contacter'::text;

alter table public.sales_prospects alter column notes set default ''::text;

alter table public.sales_prospects alter column created_at set default now();

alter table public.sales_prospects alter column updated_at set default now();

alter table public.settings alter column org_id set default public.my_org();

alter table public.settings alter column rate_date set default CURRENT_DATE;

alter table public.stock_lots alter column id set default gen_random_uuid();

alter table public.stock_lots alter column org_id set default public.my_org();

alter table public.stock_lots alter column qty_left set default 0;

alter table public.stock_lots alter column created_at set default now();

alter table public.stock_lots alter column updated_at set default now();

alter table public.stock_moves alter column id set default gen_random_uuid();

alter table public.stock_moves alter column org_id set default public.my_org();

alter table public.stock_moves alter column created_at set default now();

alter table public.supplier_return_lines alter column id set default gen_random_uuid();

alter table public.supplier_return_lines alter column org_id set default public.my_org();

alter table public.supplier_return_lines alter column unit_cost set default 0;

alter table public.supplier_returns alter column id set default gen_random_uuid();

alter table public.supplier_returns alter column org_id set default public.my_org();

alter table public.supplier_returns alter column returned_on set default CURRENT_DATE;

alter table public.supplier_returns alter column note set default ''::text;

alter table public.supplier_returns alter column created_by set default auth.uid();

alter table public.supplier_returns alter column created_at set default now();

alter table public.suppliers alter column id set default gen_random_uuid();

alter table public.suppliers alter column org_id set default public.my_org();

alter table public.suppliers alter column created_at set default now();

alter table public.suppliers alter column version set default 1;

alter table public.suppliers alter column updated_at set default now();

alter table public.support_messages alter column created_at set default now();

alter table public.support_tickets alter column status set default 'ouvert'::text;

alter table public.support_tickets alter column created_at set default now();

alter table public.support_tickets alter column updated_at set default now();

alter table public.transfer_lines alter column id set default gen_random_uuid();

alter table public.transfer_lines alter column org_id set default public.my_org();

alter table public.transfers alter column id set default gen_random_uuid();

alter table public.transfers alter column org_id set default public.my_org();

alter table public.transfers alter column moved_at set default CURRENT_DATE;

alter table public.transfers alter column created_by set default auth.uid();

alter table public.transfers alter column created_at set default now();

alter table public.transfers alter column from_warehouse_id set default public.default_warehouse();

alter table public.unit_options alter column id set default gen_random_uuid();

alter table public.unit_options alter column org_id set default public.my_org();

alter table public.unit_options alter column created_at set default now();

alter table public.user_warehouses alter column org_id set default public.my_org();

alter table public.user_warehouses alter column updated_at set default now();

alter table public.user_warehouses alter column can_transfer_all set default false;

alter table public.user_warehouses alter column can_receive_stock set default false;

alter table public.warehouse_stock alter column qty set default 0;

alter table public.warehouse_stock alter column updated_at set default now();

alter table public.warehouses alter column id set default gen_random_uuid();

alter table public.warehouses alter column org_id set default public.my_org();

alter table public.warehouses alter column address set default ''::text;

alter table public.warehouses alter column is_default set default false;

alter table public.warehouses alter column active set default true;

alter table public.warehouses alter column created_at set default now();

alter table public.worker_payments alter column id set default gen_random_uuid();

alter table public.worker_payments alter column org_id set default public.my_org();

alter table public.worker_payments alter column paid_on set default CURRENT_DATE;

alter table public.worker_payments alter column method set default 'cash'::text;

alter table public.worker_payments alter column created_by set default auth.uid();

alter table public.worker_payments alter column created_at set default now();

alter table public.workers alter column id set default gen_random_uuid();

alter table public.workers alter column org_id set default public.my_org();

alter table public.workers alter column pay_kind set default 'fixed'::text;

alter table public.workers alter column usual_amount set default 0;

alter table public.workers alter column active set default true;

alter table public.workers alter column created_at set default now();

alter table public.app_errors add constraint app_errors_app_version_check CHECK ((char_length(app_version) <= 20));

alter table public.app_errors add constraint app_errors_message_check CHECK ((char_length(message) <= 500));

alter table public.app_errors add constraint app_errors_page_check CHECK ((char_length(page) <= 200));

alter table public.app_errors add constraint app_errors_pkey PRIMARY KEY (id);

alter table public.app_errors add constraint app_errors_source_check CHECK ((char_length(source) <= 200));

alter table public.articles add constraint articles_barcode_check CHECK (((barcode IS NULL) OR ((char_length(barcode) >= 4) AND (char_length(barcode) <= 32))));

alter table public.articles add constraint articles_org_id_sku_key UNIQUE (org_id, sku);

alter table public.articles add constraint articles_pkey PRIMARY KEY (id);

alter table public.articles add constraint articles_unit_weight_check CHECK (((unit_weight IS NULL) OR (unit_weight > (0)::numeric)));

alter table public.audit_log add constraint audit_log_action_check CHECK ((action = ANY (ARRAY['insert'::text, 'update'::text, 'delete'::text])));

alter table public.audit_log add constraint audit_log_pkey PRIMARY KEY (id);

alter table public.auto_backups add constraint auto_backups_pkey PRIMARY KEY (id);

alter table public.business_expenses add constraint business_expenses_amount_check CHECK ((amount > (0)::numeric));

alter table public.business_expenses add constraint business_expenses_category_check CHECK (((length(TRIM(BOTH FROM category)) >= 1) AND (length(TRIM(BOTH FROM category)) <= 60)));

alter table public.business_expenses add constraint business_expenses_label_check CHECK (((length(TRIM(BOTH FROM label)) >= 1) AND (length(TRIM(BOTH FROM label)) <= 120)));

alter table public.business_expenses add constraint business_expenses_pkey PRIMARY KEY (id);

alter table public.cash_closures add constraint cash_closures_counted_fc_check CHECK ((counted_fc >= (0)::numeric));

alter table public.cash_closures add constraint cash_closures_counted_usd_check CHECK ((counted_usd >= (0)::numeric));

alter table public.cash_closures add constraint cash_closures_exchange_rate_check CHECK ((exchange_rate > (0)::numeric));

alter table public.cash_closures add constraint cash_closures_opening_fc_check CHECK ((opening_fc >= (0)::numeric));

alter table public.cash_closures add constraint cash_closures_opening_usd_check CHECK ((opening_usd >= (0)::numeric));

alter table public.cash_closures add constraint cash_closures_org_id_business_date_key UNIQUE (org_id, business_date);

alter table public.cash_closures add constraint cash_closures_pkey PRIMARY KEY (id);

alter table public.cash_closures_shop add constraint cash_closures_shop_org_id_warehouse_id_business_date_key UNIQUE (org_id, warehouse_id, business_date);

alter table public.cash_closures_shop add constraint cash_closures_shop_pkey PRIMARY KEY (id);

alter table public.commercial_accounts add constraint commercial_accounts_currency_check CHECK ((currency = ANY (ARRAY['USD'::text, 'CDF'::text, 'EUR'::text])));

alter table public.commercial_accounts add constraint commercial_accounts_cycle_check CHECK ((cycle = ANY (ARRAY['mensuel'::text, 'annuel'::text])));

alter table public.commercial_accounts add constraint commercial_accounts_pkey PRIMARY KEY (id);

alter table public.commercial_accounts add constraint commercial_accounts_price_check CHECK ((price >= (0)::numeric));

alter table public.commercial_accounts add constraint commercial_accounts_stage_check CHECK ((stage = ANY (ARRAY['pilote'::text, 'client'::text, 'arrete'::text])));

alter table public.commercial_documents add constraint commercial_documents_amount_check CHECK (((amount >= (0)::numeric) AND ((amount)::text <> 'NaN'::text)));

alter table public.commercial_documents add constraint commercial_documents_conditions_check CHECK (((length(TRIM(BOTH FROM conditions)) >= 1) AND (length(TRIM(BOTH FROM conditions)) <= 10000)));

alter table public.commercial_documents add constraint commercial_documents_currency_check CHECK ((currency = ANY (ARRAY['USD'::text, 'CDF'::text, 'EUR'::text])));

alter table public.commercial_documents add constraint commercial_documents_customer_name_check CHECK (((length(TRIM(BOTH FROM customer_name)) >= 1) AND (length(TRIM(BOTH FROM customer_name)) <= 200)));

alter table public.commercial_documents add constraint commercial_documents_cycle_check CHECK ((cycle = ANY (ARRAY['unique'::text, 'mensuel'::text, 'annuel'::text])));

alter table public.commercial_documents add constraint commercial_documents_kind_check CHECK ((kind = ANY (ARRAY['devis'::text, 'contrat'::text])));

alter table public.commercial_documents add constraint commercial_documents_number_key UNIQUE (number);

alter table public.commercial_documents add constraint commercial_documents_pkey PRIMARY KEY (id);

alter table public.commercial_documents add constraint commercial_documents_seller_check CHECK ((jsonb_typeof(seller) = 'object'::text));

alter table public.commercial_documents add constraint commercial_documents_status_check CHECK ((status = ANY (ARRAY['brouillon'::text, 'accepte'::text, 'refuse'::text])));

alter table public.commercial_documents add constraint commercial_documents_title_check CHECK (((length(TRIM(BOTH FROM title)) >= 1) AND (length(TRIM(BOTH FROM title)) <= 200)));

alter table public.commercial_dues add constraint commercial_dues_amount_check CHECK ((amount > (0)::numeric));

alter table public.commercial_dues add constraint commercial_dues_check CHECK ((period_end >= period_start));

alter table public.commercial_dues add constraint commercial_dues_check1 CHECK ((((cancelled_at IS NULL) AND (cancelled_by IS NULL) AND (cancel_reason IS NULL)) OR ((cancelled_at IS NOT NULL) AND (cancelled_by IS NOT NULL) AND ((length(TRIM(BOTH FROM cancel_reason)) >= 3) AND (length(TRIM(BOTH FROM cancel_reason)) <= 500)))));

alter table public.commercial_dues add constraint commercial_dues_currency_check CHECK ((currency = ANY (ARRAY['USD'::text, 'CDF'::text, 'EUR'::text])));

alter table public.commercial_dues add constraint commercial_dues_label_check CHECK (((length(TRIM(BOTH FROM label)) >= 1) AND (length(TRIM(BOTH FROM label)) <= 200)));

alter table public.commercial_dues add constraint commercial_dues_pkey PRIMARY KEY (id);

alter table public.commercial_payments add constraint commercial_payments_amount_check CHECK ((amount > (0)::numeric));

alter table public.commercial_payments add constraint commercial_payments_check CHECK ((((voided_at IS NULL) AND (voided_by IS NULL) AND (void_reason IS NULL)) OR ((voided_at IS NOT NULL) AND (voided_by IS NOT NULL) AND ((length(TRIM(BOTH FROM void_reason)) >= 3) AND (length(TRIM(BOTH FROM void_reason)) <= 500)))));

alter table public.commercial_payments add constraint commercial_payments_method_check CHECK ((method = ANY (ARRAY['cash'::text, 'mobile_money'::text, 'bank'::text, 'other'::text])));

alter table public.commercial_payments add constraint commercial_payments_pkey PRIMARY KEY (id);

alter table public.commercial_payments add constraint commercial_payments_receipt_number_key UNIQUE (receipt_number);

alter table public.commercial_payments add constraint commercial_payments_reference_check CHECK ((length(reference) <= 200));

alter table public.commercial_resellers add constraint commercial_resellers_name_check CHECK (((length(TRIM(BOTH FROM name)) >= 1) AND (length(TRIM(BOTH FROM name)) <= 200)));

alter table public.commercial_resellers add constraint commercial_resellers_pkey PRIMARY KEY (id);

alter table public.commercial_resellers add constraint commercial_resellers_rate_check CHECK (((rate >= (0)::numeric) AND (rate <= (100)::numeric)));

alter table public.commercial_resellers add constraint commercial_resellers_user_id_key UNIQUE (user_id);

alter table public.commercial_seller add constraint commercial_seller_id_check CHECK ((id = 'main'::text));

alter table public.commercial_seller add constraint commercial_seller_pkey PRIMARY KEY (id);

alter table public.commercial_seller add constraint commercial_seller_terms_check CHECK ((length(terms) <= 10000));

alter table public.company_codes add constraint company_codes_pkey PRIMARY KEY (code);

alter table public.credit_note_lines add constraint credit_note_lines_pkey PRIMARY KEY (id);

alter table public.credit_note_lines add constraint credit_note_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.credit_note_lines add constraint credit_note_lines_unit_price_check CHECK ((unit_price >= (0)::numeric));

alter table public.credit_notes add constraint credit_notes_org_id_number_key UNIQUE (org_id, number);

alter table public.credit_notes add constraint credit_notes_pkey PRIMARY KEY (id);

alter table public.credit_notes add constraint credit_notes_total_usd_check CHECK ((total_usd > (0)::numeric));

alter table public.customer_deposit_counters add constraint customer_deposit_counters_pkey PRIMARY KEY (org_id);

alter table public.customer_deposits add constraint customer_deposits_amount_check CHECK ((amount > (0)::numeric));

alter table public.customer_deposits add constraint customer_deposits_check CHECK (((remaining >= (0)::numeric) AND (remaining <= amount)));

alter table public.customer_deposits add constraint customer_deposits_org_id_receipt_number_key UNIQUE (org_id, receipt_number);

alter table public.customer_deposits add constraint customer_deposits_pkey PRIMARY KEY (id);

alter table public.customer_opening_balances add constraint customer_opening_balances_check CHECK (((remaining_debt >= (0)::numeric) AND (remaining_debt <= opening_debt)));

alter table public.customer_opening_balances add constraint customer_opening_balances_check1 CHECK (((remaining_deposit >= (0)::numeric) AND (remaining_deposit <= opening_deposit)));

alter table public.customer_opening_balances add constraint customer_opening_balances_check2 CHECK ((((opening_debt > (0)::numeric) AND (opening_deposit = (0)::numeric)) OR ((opening_deposit > (0)::numeric) AND (opening_debt = (0)::numeric))));

alter table public.customer_opening_balances add constraint customer_opening_balances_currency_check CHECK ((currency = 'USD'::text));

alter table public.customer_opening_balances add constraint customer_opening_balances_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT;

alter table public.customer_opening_balances add constraint customer_opening_balances_opening_debt_check CHECK ((opening_debt >= (0)::numeric));

alter table public.customer_opening_balances add constraint customer_opening_balances_opening_deposit_check CHECK ((opening_deposit >= (0)::numeric));

alter table public.customer_opening_balances add constraint customer_opening_balances_org_id_customer_id_source_batch_key UNIQUE (org_id, customer_id, source_batch);

alter table public.customer_opening_balances add constraint customer_opening_balances_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE RESTRICT;

alter table public.customer_opening_balances add constraint customer_opening_balances_org_id_source_batch_source_refere_key UNIQUE (org_id, source_batch, source_reference);

alter table public.customer_opening_balances add constraint customer_opening_balances_pkey PRIMARY KEY (id);

alter table public.customer_opening_balances add constraint customer_opening_balances_version_check CHECK ((version >= 1));

alter table public.customer_return_lines add constraint customer_return_lines_pkey PRIMARY KEY (id);

alter table public.customer_return_lines add constraint customer_return_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.customer_return_lines add constraint customer_return_lines_unit_price_check CHECK ((unit_price >= (0)::numeric));

alter table public.customer_returns add constraint customer_returns_org_id_number_key UNIQUE (org_id, number);

alter table public.customer_returns add constraint customer_returns_pkey PRIMARY KEY (id);

alter table public.customer_setup add constraint customer_setup_pkey PRIMARY KEY (id);

alter table public.customer_setup add constraint customer_setup_steps_check CHECK ((jsonb_typeof(steps) = 'object'::text));

alter table public.customers add constraint customers_pkey PRIMARY KEY (id);

alter table public.dashboard_preferences add constraint dashboard_preferences_pkey PRIMARY KEY (user_id);

alter table public.document_counters add constraint document_counters_pkey PRIMARY KEY (org_id, kind);

alter table public.inventories add constraint inventories_pkey PRIMARY KEY (id);

alter table public.inventories add constraint inventories_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'validated'::text])));

alter table public.inventory_lines add constraint inventory_lines_counted_check CHECK (((counted IS NULL) OR (counted >= (0)::numeric)));

alter table public.inventory_lines add constraint inventory_lines_inventory_id_article_id_key UNIQUE (inventory_id, article_id);

alter table public.inventory_lines add constraint inventory_lines_pkey PRIMARY KEY (id);

alter table public.invitations add constraint invitations_email_check CHECK ((POSITION(('@'::text) IN (email)) > 1));

alter table public.invitations add constraint invitations_pkey PRIMARY KEY (id);

alter table public.invitations add constraint invitations_role_check CHECK ((role = ANY (ARRAY['manager'::text, 'facturier'::text, 'comptable'::text, 'user'::text])));

alter table public.invoice_counters add constraint invoice_counters_pkey PRIMARY KEY (org_id);

alter table public.number_ranges add constraint number_ranges_pkey PRIMARY KEY (org_id, kind, device, from_n);

alter table public.organizations add constraint organizations_business_type_check CHECK ((business_type = ANY (ARRAY['commerce'::text, 'alimentation'::text, 'services'::text, 'restauration'::text, 'autre'::text])));

alter table public.organizations add constraint organizations_pkey PRIMARY KEY (id);

alter table public.organizations add constraint organizations_plan_check CHECK ((plan = ANY (ARRAY['basique'::text, 'standard'::text, 'premium'::text])));

alter table public.organizations add constraint organizations_receipt_footer_check CHECK ((char_length(receipt_footer) <= 500));

alter table public.organizations add constraint organizations_status_check CHECK ((status = ANY (ARRAY['active'::text, 'suspended'::text])));

alter table public.paiements_abonnement add constraint paiements_abonnement_pkey PRIMARY KEY (id);

alter table public.paiements_abonnement add constraint paiements_abonnement_plan_check CHECK ((plan = ANY (ARRAY['basique'::text, 'standard'::text, 'premium'::text])));

alter table public.paiements_abonnement add constraint paiements_abonnement_statut_check CHECK ((statut = ANY (ARRAY['en_attente'::text, 'valide'::text, 'rejete'::text])));

alter table public.platform_admins add constraint platform_admins_pkey PRIMARY KEY (user_id);

alter table public.platform_audit add constraint platform_audit_pkey PRIMARY KEY (id);

alter table public.profiles add constraint profiles_pkey PRIMARY KEY (id);

alter table public.profiles add constraint profiles_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text, 'comptable'::text, 'user'::text])));

alter table public.proforma_lines add constraint proforma_lines_pkey PRIMARY KEY (id);

alter table public.proforma_lines add constraint proforma_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.proforma_lines add constraint proforma_lines_unit_price_check CHECK ((unit_price >= (0)::numeric));

alter table public.proformas add constraint proformas_org_id_number_key UNIQUE (org_id, number);

alter table public.proformas add constraint proformas_pkey PRIMARY KEY (id);

alter table public.proformas add constraint proformas_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'converted'::text, 'cancelled'::text])));

alter table public.purchase_lines add constraint purchase_lines_pkey PRIMARY KEY (id);

alter table public.purchase_lines add constraint purchase_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.purchase_order_lines add constraint purchase_order_lines_pkey PRIMARY KEY (id);

alter table public.purchase_order_lines add constraint purchase_order_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.purchase_order_lines add constraint purchase_order_lines_unit_cost_check CHECK ((unit_cost >= (0)::numeric));

alter table public.purchase_orders add constraint purchase_orders_org_id_number_key UNIQUE (org_id, number);

alter table public.purchase_orders add constraint purchase_orders_pkey PRIMARY KEY (id);

alter table public.purchase_orders add constraint purchase_orders_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'received'::text, 'cancelled'::text])));

alter table public.purchase_payment_balances add constraint purchase_payment_balances_opening_balance_check CHECK ((opening_balance >= (0)::numeric));

alter table public.purchase_payment_balances add constraint purchase_payment_balances_pkey PRIMARY KEY (purchase_id);

alter table public.purchase_payments add constraint purchase_payments_amount_check CHECK ((amount > (0)::numeric));

alter table public.purchase_payments add constraint purchase_payments_pkey PRIMARY KEY (id);

alter table public.purchases add constraint purchases_pkey PRIMARY KEY (id);

alter table public.push_subscriptions add constraint push_subscriptions_endpoint_key UNIQUE (endpoint);

alter table public.push_subscriptions add constraint push_subscriptions_pkey PRIMARY KEY (id);

alter table public.reseller_clients add constraint reseller_clients_client_label_check CHECK (((length(TRIM(BOTH FROM client_label)) >= 1) AND (length(TRIM(BOTH FROM client_label)) <= 200)));

alter table public.reseller_clients add constraint reseller_clients_pkey PRIMARY KEY (id);

alter table public.reseller_commissions add constraint reseller_commissions_amount_check CHECK ((amount > (0)::numeric));

alter table public.reseller_commissions add constraint reseller_commissions_currency_check CHECK ((currency = ANY (ARRAY['USD'::text, 'CDF'::text, 'EUR'::text])));

alter table public.reseller_commissions add constraint reseller_commissions_payment_id_key UNIQUE (payment_id);

alter table public.reseller_commissions add constraint reseller_commissions_pkey PRIMARY KEY (id);

alter table public.reseller_commissions add constraint reseller_commissions_status_check CHECK ((status = ANY (ARRAY['a_payer'::text, 'payee'::text, 'annulee'::text])));

alter table public.sale_cost_snapshots add constraint sale_cost_snapshots_pkey PRIMARY KEY (sale_line_id);

alter table public.sale_lines add constraint sale_lines_discount_pct_check CHECK (((discount_pct >= (0)::numeric) AND (discount_pct <= (100)::numeric)));

alter table public.sale_lines add constraint sale_lines_pkey PRIMARY KEY (id);

alter table public.sale_lines add constraint sale_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.sale_payments add constraint sale_payments_amount_check CHECK ((amount > (0)::numeric));

alter table public.sale_payments add constraint sale_payments_kind_check CHECK ((kind = ANY (ARRAY['initial'::text, 'payment'::text, 'advance'::text])));

alter table public.sale_payments add constraint sale_payments_method_check CHECK ((method = ANY (ARRAY['cash'::text, 'mobile_money'::text, 'bank'::text])));

alter table public.sale_payments add constraint sale_payments_operator_check CHECK ((operator = ANY (ARRAY['airtel'::text, 'mpesa'::text, 'orange'::text, 'autre'::text])));

alter table public.sale_payments add constraint sale_payments_pkey PRIMARY KEY (id);

alter table public.sale_payments add constraint sale_payments_reference_check CHECK ((char_length(reference) <= 80));

alter table public.sales add constraint sales_payment_check CHECK ((payment = ANY (ARRAY['cash'::text, 'credit'::text])));

alter table public.sales add constraint sales_payment_method_check CHECK ((payment_method = ANY (ARRAY['cash'::text, 'mobile_money'::text, 'bank'::text])));

alter table public.sales add constraint sales_payment_operator_check CHECK ((payment_operator = ANY (ARRAY['airtel'::text, 'mpesa'::text, 'orange'::text, 'autre'::text])));

alter table public.sales add constraint sales_payment_reference_check CHECK ((char_length(payment_reference) <= 80));

alter table public.sales add constraint sales_pkey PRIMARY KEY (id);

alter table public.sales_prospects add constraint sales_prospects_company_check CHECK (((length(TRIM(BOTH FROM company)) >= 1) AND (length(TRIM(BOTH FROM company)) <= 200)));

alter table public.sales_prospects add constraint sales_prospects_notes_check CHECK ((length(notes) <= 5000));

alter table public.sales_prospects add constraint sales_prospects_pkey PRIMARY KEY (id);

alter table public.sales_prospects add constraint sales_prospects_stage_check CHECK ((stage = ANY (ARRAY['a_contacter'::text, 'demo_prevue'::text, 'essai'::text, 'gagne'::text, 'perdu'::text])));

alter table public.settings add constraint settings_pkey PRIMARY KEY (org_id);

alter table public.settings add constraint settings_usd_cdf_check CHECK ((usd_cdf > (0)::numeric));

alter table public.stock_lots add constraint stock_lots_lot_number_check CHECK (((char_length(lot_number) >= 1) AND (char_length(lot_number) <= 60)));

alter table public.stock_lots add constraint stock_lots_pkey PRIMARY KEY (id);

alter table public.stock_lots add constraint stock_lots_qty_left_check CHECK ((qty_left >= (0)::numeric));

alter table public.stock_moves add constraint stock_moves_pkey PRIMARY KEY (id);

alter table public.stock_moves add constraint stock_moves_reason_check CHECK ((reason = ANY (ARRAY['sale'::text, 'purchase'::text, 'adjustment'::text, 'transfer'::text, 'client_return'::text, 'supplier_return'::text])));

alter table public.supplier_return_lines add constraint supplier_return_lines_pkey PRIMARY KEY (id);

alter table public.supplier_return_lines add constraint supplier_return_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.supplier_returns add constraint supplier_returns_org_id_number_key UNIQUE (org_id, number);

alter table public.supplier_returns add constraint supplier_returns_pkey PRIMARY KEY (id);

alter table public.suppliers add constraint suppliers_pkey PRIMARY KEY (id);

alter table public.support_messages add constraint support_messages_body_check CHECK (((length(TRIM(BOTH FROM body)) >= 1) AND (length(TRIM(BOTH FROM body)) <= 5000)));

alter table public.support_messages add constraint support_messages_pkey PRIMARY KEY (id);

alter table public.support_tickets add constraint support_tickets_category_check CHECK ((category = ANY (ARRAY['technique'::text, 'abonnement'::text, 'utilisation'::text, 'autre'::text])));

alter table public.support_tickets add constraint support_tickets_number_key UNIQUE (number);

alter table public.support_tickets add constraint support_tickets_pkey PRIMARY KEY (id);

alter table public.support_tickets add constraint support_tickets_priority_check CHECK ((priority = ANY (ARRAY['normale'::text, 'urgente'::text])));

alter table public.support_tickets add constraint support_tickets_status_check CHECK ((status = ANY (ARRAY['ouvert'::text, 'en_cours'::text, 'resolu'::text])));

alter table public.support_tickets add constraint support_tickets_subject_check CHECK (((length(TRIM(BOTH FROM subject)) >= 3) AND (length(TRIM(BOTH FROM subject)) <= 200)));

alter table public.transfer_lines add constraint transfer_lines_pkey PRIMARY KEY (id);

alter table public.transfer_lines add constraint transfer_lines_qty_check CHECK ((qty > (0)::numeric));

alter table public.transfers add constraint transfers_pkey PRIMARY KEY (id);

alter table public.unit_options add constraint unit_options_label_check CHECK (((char_length(TRIM(BOTH FROM label)) >= 1) AND (char_length(TRIM(BOTH FROM label)) <= 30)));

alter table public.unit_options add constraint unit_options_org_id_label_key UNIQUE (org_id, label);

alter table public.unit_options add constraint unit_options_pkey PRIMARY KEY (id);

alter table public.user_warehouses add constraint user_warehouses_pkey PRIMARY KEY (user_id);

alter table public.warehouse_stock add constraint warehouse_stock_pkey PRIMARY KEY (warehouse_id, article_id);

alter table public.warehouses add constraint warehouses_name_check CHECK (((length(TRIM(BOTH FROM name)) >= 1) AND (length(TRIM(BOTH FROM name)) <= 80)));

alter table public.warehouses add constraint warehouses_pkey PRIMARY KEY (id);

alter table public.worker_payments add constraint worker_payments_amount_check CHECK ((amount > (0)::numeric));

alter table public.worker_payments add constraint worker_payments_method_check CHECK ((method = ANY (ARRAY['cash'::text, 'mobile_money'::text, 'bank'::text])));

alter table public.worker_payments add constraint worker_payments_pkey PRIMARY KEY (id);

alter table public.workers add constraint workers_name_check CHECK ((length(TRIM(BOTH FROM name)) > 0));

alter table public.workers add constraint workers_pay_kind_check CHECK ((pay_kind = ANY (ARRAY['fixed'::text, 'daily'::text])));

alter table public.workers add constraint workers_pkey PRIMARY KEY (id);

alter table public.workers add constraint workers_usual_amount_check CHECK ((usual_amount >= (0)::numeric));

alter table public.articles add constraint articles_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.audit_log add constraint audit_log_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.audit_log add constraint audit_log_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.business_expenses add constraint business_expenses_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.cash_closures add constraint cash_closures_closed_by_fkey FOREIGN KEY (closed_by) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.cash_closures add constraint cash_closures_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.cash_closures_shop add constraint cash_closures_shop_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE;

alter table public.commercial_accounts add constraint commercial_accounts_id_fkey FOREIGN KEY (id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.commercial_documents add constraint commercial_documents_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE RESTRICT;

alter table public.commercial_documents add constraint commercial_documents_prospect_id_fkey FOREIGN KEY (prospect_id) REFERENCES sales_prospects(id) ON DELETE RESTRICT;

alter table public.commercial_dues add constraint commercial_dues_org_id_fkey FOREIGN KEY (org_id) REFERENCES commercial_accounts(id) ON DELETE RESTRICT;

alter table public.commercial_payments add constraint commercial_payments_due_id_fkey FOREIGN KEY (due_id) REFERENCES commercial_dues(id) ON DELETE RESTRICT;

alter table public.company_codes add constraint company_codes_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE SET NULL;

alter table public.credit_note_lines add constraint credit_note_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.credit_note_lines add constraint credit_note_lines_credit_note_id_fkey FOREIGN KEY (credit_note_id) REFERENCES credit_notes(id) ON DELETE CASCADE;

alter table public.credit_notes add constraint credit_notes_return_id_fkey FOREIGN KEY (return_id) REFERENCES customer_returns(id);

alter table public.credit_notes add constraint credit_notes_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES sales(id);

alter table public.customer_deposit_counters add constraint customer_deposit_counters_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.customer_deposits add constraint customer_deposits_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT;

alter table public.customer_deposits add constraint customer_deposits_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.customer_return_lines add constraint customer_return_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.customer_return_lines add constraint customer_return_lines_return_id_fkey FOREIGN KEY (return_id) REFERENCES customer_returns(id) ON DELETE CASCADE;

alter table public.customer_returns add constraint customer_returns_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES sales(id);

alter table public.customer_returns add constraint customer_returns_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id);

alter table public.customer_setup add constraint customer_setup_id_fkey FOREIGN KEY (id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.customers add constraint customers_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.inventories add constraint inventories_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.inventories add constraint inventories_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.inventory_lines add constraint inventory_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE;

alter table public.inventory_lines add constraint inventory_lines_inventory_id_fkey FOREIGN KEY (inventory_id) REFERENCES inventories(id) ON DELETE CASCADE;

alter table public.inventory_lines add constraint inventory_lines_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.invitations add constraint invitations_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES auth.users(id) ON DELETE SET NULL;

alter table public.invitations add constraint invitations_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.invoice_counters add constraint invoice_counters_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.platform_admins add constraint platform_admins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.profiles add constraint profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.profiles add constraint profiles_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.proforma_lines add constraint proforma_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.proforma_lines add constraint proforma_lines_proforma_id_fkey FOREIGN KEY (proforma_id) REFERENCES proformas(id) ON DELETE CASCADE;

alter table public.proformas add constraint proformas_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);

alter table public.proformas add constraint proformas_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id);

alter table public.purchase_lines add constraint purchase_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.purchase_lines add constraint purchase_lines_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.purchase_lines add constraint purchase_lines_purchase_id_fkey FOREIGN KEY (purchase_id) REFERENCES purchases(id) ON DELETE CASCADE;

alter table public.purchase_lines add constraint purchase_lines_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.purchase_order_lines add constraint purchase_order_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.purchase_order_lines add constraint purchase_order_lines_order_id_fkey FOREIGN KEY (order_id) REFERENCES purchase_orders(id) ON DELETE CASCADE;

alter table public.purchase_orders add constraint purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id);

alter table public.purchase_orders add constraint purchase_orders_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id);

alter table public.purchase_payment_balances add constraint purchase_payment_balances_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.purchase_payment_balances add constraint purchase_payment_balances_purchase_id_fkey FOREIGN KEY (purchase_id) REFERENCES purchases(id) ON DELETE RESTRICT;

alter table public.purchase_payments add constraint purchase_payments_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.purchase_payments add constraint purchase_payments_purchase_id_fkey FOREIGN KEY (purchase_id) REFERENCES purchases(id) ON DELETE RESTRICT;

alter table public.purchases add constraint purchases_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.purchases add constraint purchases_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id);

alter table public.purchases add constraint purchases_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.reseller_clients add constraint reseller_clients_id_fkey FOREIGN KEY (id) REFERENCES commercial_accounts(id) ON DELETE RESTRICT;

alter table public.reseller_clients add constraint reseller_clients_reseller_id_fkey FOREIGN KEY (reseller_id) REFERENCES commercial_resellers(id) ON DELETE RESTRICT;

alter table public.reseller_commissions add constraint reseller_commissions_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES commercial_payments(id) ON DELETE RESTRICT;

alter table public.reseller_commissions add constraint reseller_commissions_reseller_id_fkey FOREIGN KEY (reseller_id) REFERENCES commercial_resellers(id) ON DELETE RESTRICT;

alter table public.sale_cost_snapshots add constraint sale_cost_snapshots_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.sale_cost_snapshots add constraint sale_cost_snapshots_sale_line_id_fkey FOREIGN KEY (sale_line_id) REFERENCES sale_lines(id) ON DELETE CASCADE;

alter table public.sale_lines add constraint sale_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.sale_lines add constraint sale_lines_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.sale_lines add constraint sale_lines_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE;

alter table public.sale_lines add constraint sale_lines_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.sale_payments add constraint sale_payments_customer_deposit_id_fkey FOREIGN KEY (customer_deposit_id) REFERENCES customer_deposits(id) ON DELETE RESTRICT;

alter table public.sale_payments add constraint sale_payments_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.sale_payments add constraint sale_payments_sale_id_fkey FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE;

alter table public.sales add constraint sales_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES customers(id);

alter table public.sales add constraint sales_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.sales add constraint sales_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.settings add constraint settings_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.stock_lots add constraint stock_lots_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.stock_lots add constraint stock_lots_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id);

alter table public.stock_moves add constraint stock_moves_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.stock_moves add constraint stock_moves_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.stock_moves add constraint stock_moves_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.supplier_return_lines add constraint supplier_return_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.supplier_return_lines add constraint supplier_return_lines_return_id_fkey FOREIGN KEY (return_id) REFERENCES supplier_returns(id) ON DELETE CASCADE;

alter table public.supplier_returns add constraint supplier_returns_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES suppliers(id);

alter table public.supplier_returns add constraint supplier_returns_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id);

alter table public.suppliers add constraint suppliers_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id);

alter table public.support_messages add constraint support_messages_ticket_id_fkey FOREIGN KEY (ticket_id) REFERENCES support_tickets(id) ON DELETE RESTRICT;

alter table public.support_tickets add constraint support_tickets_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE RESTRICT;

alter table public.transfer_lines add constraint transfer_lines_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id);

alter table public.transfer_lines add constraint transfer_lines_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.transfer_lines add constraint transfer_lines_transfer_id_fkey FOREIGN KEY (transfer_id) REFERENCES transfers(id) ON DELETE CASCADE;

alter table public.transfers add constraint transfers_from_warehouse_id_fkey FOREIGN KEY (from_warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.transfers add constraint transfers_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.transfers add constraint transfers_to_warehouse_id_fkey FOREIGN KEY (to_warehouse_id) REFERENCES warehouses(id) ON DELETE RESTRICT;

alter table public.user_warehouses add constraint user_warehouses_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE;

alter table public.warehouse_stock add constraint warehouse_stock_article_id_fkey FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE;

alter table public.warehouse_stock add constraint warehouse_stock_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.warehouse_stock add constraint warehouse_stock_warehouse_id_fkey FOREIGN KEY (warehouse_id) REFERENCES warehouses(id) ON DELETE CASCADE;

alter table public.warehouses add constraint warehouses_org_id_fkey FOREIGN KEY (org_id) REFERENCES organizations(id) ON DELETE CASCADE;

alter table public.worker_payments add constraint worker_payments_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES workers(id);

CREATE INDEX app_errors_created_idx ON public.app_errors USING btree (created_at DESC);

CREATE UNIQUE INDEX articles_barcode_org_uidx ON public.articles USING btree (org_id, barcode) WHERE (barcode IS NOT NULL);

CREATE INDEX audit_log_org_time_idx ON public.audit_log USING btree (org_id, occurred_at DESC);

CREATE INDEX audit_log_record_idx ON public.audit_log USING btree (record_id);

CREATE INDEX auto_backups_org_idx ON public.auto_backups USING btree (org_id, created_at DESC);

CREATE INDEX business_expenses_org_paid_idx ON public.business_expenses USING btree (org_id, paid_at DESC);

CREATE INDEX cash_closures_org_day_idx ON public.cash_closures USING btree (org_id, business_date DESC);

CREATE INDEX commercial_dues_org_date ON public.commercial_dues USING btree (org_id, due_on);

CREATE INDEX commercial_payments_due ON public.commercial_payments USING btree (due_id);

CREATE UNIQUE INDEX credit_notes_org_number_uniq ON public.credit_notes USING btree (org_id, number) WHERE (number ~ '^AV-[0-9]+$'::text);

CREATE INDEX customer_deposits_org_customer_idx ON public.customer_deposits USING btree (org_id, customer_id, received_at DESC);

CREATE UNIQUE INDEX customer_returns_org_number_uniq ON public.customer_returns USING btree (org_id, number) WHERE (number ~ '^RET-[0-9]+$'::text);

CREATE INDEX idx_articles_org_updated ON public.articles USING btree (org_id, updated_at);

CREATE INDEX idx_customers_org_updated ON public.customers USING btree (org_id, updated_at);

CREATE INDEX idx_stock_lots_org_updated ON public.stock_lots USING btree (org_id, updated_at);

CREATE INDEX idx_suppliers_org_updated ON public.suppliers USING btree (org_id, updated_at);

CREATE INDEX idx_warehouse_stock_org_updated ON public.warehouse_stock USING btree (org_id, updated_at);

CREATE INDEX inventories_draft_idx ON public.inventories USING btree (org_id, warehouse_id) WHERE (status = 'draft'::text);

CREATE INDEX inventory_lines_inventory_idx ON public.inventory_lines USING btree (inventory_id);

CREATE UNIQUE INDEX invitations_code_key ON public.invitations USING btree (code);

CREATE UNIQUE INDEX invitations_pending_uniq ON public.invitations USING btree (org_id, lower(email)) WHERE (used_at IS NULL);

CREATE INDEX platform_audit_created_idx ON public.platform_audit USING btree (created_at DESC);

CREATE UNIQUE INDEX proformas_org_number_uniq ON public.proformas USING btree (org_id, number) WHERE (number ~ '^PRO-[0-9]+$'::text);

CREATE UNIQUE INDEX purchase_orders_org_number_uniq ON public.purchase_orders USING btree (org_id, number) WHERE (number ~ '^BC-[0-9]+$'::text);

CREATE INDEX purchase_payments_org_paid_idx ON public.purchase_payments USING btree (org_id, paid_at DESC);

CREATE UNIQUE INDEX purchases_org_number_uniq ON public.purchases USING btree (org_id, number) WHERE (number ~ '^ACH-[0-9]+$'::text);

CREATE INDEX sale_lines_article_idx ON public.sale_lines USING btree (article_id, sale_id);

CREATE UNIQUE INDEX sale_payments_initial_uq ON public.sale_payments USING btree (sale_id) WHERE (kind = 'initial'::text);

CREATE INDEX sale_payments_org_date_idx ON public.sale_payments USING btree (org_id, paid_at DESC);

CREATE UNIQUE INDEX sales_org_number_uniq ON public.sales USING btree (org_id, number) WHERE (number ~~ 'FAC-%'::text);

CREATE INDEX sales_sold_at_idx ON public.sales USING btree (org_id, sold_at DESC);

CREATE UNIQUE INDEX supplier_returns_org_number_uniq ON public.supplier_returns USING btree (org_id, number) WHERE (number ~ '^RFO-[0-9]+$'::text);

CREATE INDEX support_messages_ticket ON public.support_messages USING btree (ticket_id, created_at);

CREATE INDEX support_tickets_org ON public.support_tickets USING btree (org_id, updated_at);

CREATE UNIQUE INDEX transfers_org_number_uniq ON public.transfers USING btree (org_id, number) WHERE (number ~ '^TRF-[0-9]+$'::text);

CREATE UNIQUE INDEX warehouses_name_uq ON public.warehouses USING btree (org_id, lower(name));

CREATE UNIQUE INDEX warehouses_one_default ON public.warehouses USING btree (org_id) WHERE is_default;

-- trigger t_bump_version sur articles
CREATE TRIGGER t_bump_version BEFORE UPDATE ON public.articles FOR EACH ROW EXECUTE FUNCTION bump_record_version();

-- trigger trg_touch_articles sur articles
CREATE TRIGGER trg_touch_articles BEFORE INSERT OR UPDATE ON public.articles FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

-- trigger audit_business_expenses sur business_expenses
CREATE TRIGGER audit_business_expenses AFTER INSERT OR DELETE OR UPDATE ON public.business_expenses FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger audit_cash_closures sur cash_closures
CREATE TRIGGER audit_cash_closures AFTER INSERT OR UPDATE ON public.cash_closures FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger commercial_payment_commissions sur commercial_payments
CREATE TRIGGER commercial_payment_commissions BEFORE UPDATE OF voided_at ON public.commercial_payments FOR EACH ROW EXECUTE FUNCTION guard_payment_commissions();

-- trigger audit_customer_deposits sur customer_deposits
CREATE TRIGGER audit_customer_deposits AFTER INSERT OR DELETE OR UPDATE ON public.customer_deposits FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger t_bump_version sur customers
CREATE TRIGGER t_bump_version BEFORE UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION bump_record_version();

-- trigger trg_touch_customers sur customers
CREATE TRIGGER trg_touch_customers BEFORE INSERT OR UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

-- trigger t_guard_org_delete sur organizations
CREATE TRIGGER t_guard_org_delete BEFORE DELETE ON public.organizations FOR EACH ROW EXECUTE FUNCTION guard_org_delete();

-- trigger t_guard_org_plan sur organizations
CREATE TRIGGER t_guard_org_plan BEFORE UPDATE ON public.organizations FOR EACH ROW EXECUTE FUNCTION guard_org_plan();

-- trigger t_log_org_changes sur organizations
CREATE TRIGGER t_log_org_changes AFTER UPDATE ON public.organizations FOR EACH ROW EXECUTE FUNCTION log_org_changes();

-- trigger t_log_platform_admin sur platform_admins
CREATE TRIGGER t_log_platform_admin AFTER INSERT OR DELETE ON public.platform_admins FOR EACH ROW EXECUTE FUNCTION log_platform_admin_changes();

-- trigger t_guard_admin sur profiles
CREATE TRIGGER t_guard_admin BEFORE UPDATE OF role ON public.profiles FOR EACH ROW EXECUTE FUNCTION guard_admin();

-- trigger t_log_profile_changes sur profiles
CREATE TRIGGER t_log_profile_changes AFTER UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION log_profile_changes();

-- trigger t_initialize_new_purchase_balance sur purchase_lines
CREATE TRIGGER t_initialize_new_purchase_balance AFTER INSERT ON public.purchase_lines FOR EACH ROW EXECUTE FUNCTION initialize_new_purchase_balance();

-- trigger t_purchase_line sur purchase_lines
CREATE TRIGGER t_purchase_line AFTER INSERT OR DELETE ON public.purchase_lines FOR EACH ROW EXECUTE FUNCTION purchase_line_move();

-- trigger t_purchase_line_warehouse sur purchase_lines
CREATE TRIGGER t_purchase_line_warehouse BEFORE INSERT ON public.purchase_lines FOR EACH ROW EXECUTE FUNCTION line_takes_document_warehouse();

-- trigger audit_purchase_payments sur purchase_payments
CREATE TRIGGER audit_purchase_payments AFTER INSERT OR DELETE OR UPDATE ON public.purchase_payments FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger audit_purchases_delete sur purchases
CREATE TRIGGER audit_purchases_delete BEFORE DELETE ON public.purchases FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger audit_purchases_insert_update sur purchases
CREATE TRIGGER audit_purchases_insert_update AFTER INSERT OR UPDATE ON public.purchases FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger t_guard_purchases_org_links sur purchases
CREATE TRIGGER t_guard_purchases_org_links BEFORE INSERT OR UPDATE OF org_id, supplier_id, warehouse_id ON public.purchases FOR EACH ROW EXECUTE FUNCTION guard_document_org_links();

-- trigger t_sale_line sur sale_lines
CREATE TRIGGER t_sale_line AFTER INSERT OR DELETE ON public.sale_lines FOR EACH ROW EXECUTE FUNCTION sale_line_move();

-- trigger t_sale_line_warehouse sur sale_lines
CREATE TRIGGER t_sale_line_warehouse BEFORE INSERT ON public.sale_lines FOR EACH ROW EXECUTE FUNCTION line_takes_document_warehouse();

-- trigger t_snapshot_sale_line_cost sur sale_lines
CREATE TRIGGER t_snapshot_sale_line_cost AFTER INSERT ON public.sale_lines FOR EACH ROW EXECUTE FUNCTION snapshot_sale_line_cost();

-- trigger trg_freeze_sale_line_cost sur sale_lines
CREATE TRIGGER trg_freeze_sale_line_cost BEFORE INSERT ON public.sale_lines FOR EACH ROW EXECUTE FUNCTION freeze_sale_line_cost();

-- trigger audit_sale_payments sur sale_payments
CREATE TRIGGER audit_sale_payments AFTER INSERT OR DELETE OR UPDATE ON public.sale_payments FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger audit_sales_delete sur sales
CREATE TRIGGER audit_sales_delete BEFORE DELETE ON public.sales FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger audit_sales_insert_update sur sales
CREATE TRIGGER audit_sales_insert_update AFTER INSERT OR UPDATE ON public.sales FOR EACH ROW EXECUTE FUNCTION audit_row_change();

-- trigger t_guard_credit_paid_amount sur sales
CREATE TRIGGER t_guard_credit_paid_amount BEFORE UPDATE OF paid ON public.sales FOR EACH ROW EXECUTE FUNCTION guard_credit_paid_amount();

-- trigger t_guard_sales_org_links sur sales
CREATE TRIGGER t_guard_sales_org_links BEFORE INSERT OR UPDATE OF org_id, customer_id, warehouse_id ON public.sales FOR EACH ROW EXECUTE FUNCTION guard_document_org_links();

-- trigger t_restore_customer_deposit_on_sale_delete sur sales
CREATE TRIGGER t_restore_customer_deposit_on_sale_delete BEFORE DELETE ON public.sales FOR EACH ROW EXECUTE FUNCTION restore_customer_deposit_on_sale_delete();

-- trigger trg_touch_stock_lots sur stock_lots
CREATE TRIGGER trg_touch_stock_lots BEFORE INSERT OR UPDATE ON public.stock_lots FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

-- trigger t_apply_move sur stock_moves
CREATE TRIGGER t_apply_move AFTER INSERT ON public.stock_moves FOR EACH ROW EXECUTE FUNCTION apply_move();

-- trigger t_consume_lots sur stock_moves
CREATE TRIGGER t_consume_lots AFTER INSERT ON public.stock_moves FOR EACH ROW EXECUTE FUNCTION consume_lots_fefo();

-- trigger t_move_warehouse sur stock_moves
CREATE TRIGGER t_move_warehouse BEFORE INSERT ON public.stock_moves FOR EACH ROW EXECUTE FUNCTION move_takes_default_warehouse();

-- trigger t_bump_version sur suppliers
CREATE TRIGGER t_bump_version BEFORE UPDATE ON public.suppliers FOR EACH ROW EXECUTE FUNCTION bump_record_version();

-- trigger trg_touch_suppliers sur suppliers
CREATE TRIGGER trg_touch_suppliers BEFORE INSERT OR UPDATE ON public.suppliers FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

-- trigger t_transfer_line sur transfer_lines
CREATE TRIGGER t_transfer_line AFTER INSERT ON public.transfer_lines FOR EACH ROW EXECUTE FUNCTION transfer_line_move();

-- trigger t_guard_plan_transfers sur transfers
CREATE TRIGGER t_guard_plan_transfers BEFORE INSERT ON public.transfers FOR EACH ROW EXECUTE FUNCTION guard_plan_transfers();

-- trigger trg_touch_warehouse_stock sur warehouse_stock
CREATE TRIGGER trg_touch_warehouse_stock BEFORE INSERT OR UPDATE ON public.warehouse_stock FOR EACH ROW EXECUTE FUNCTION touch_updated_at();

-- trigger t_guard_warehouse_update sur warehouses
CREATE TRIGGER t_guard_warehouse_update BEFORE UPDATE ON public.warehouses FOR EACH ROW EXECUTE FUNCTION guard_warehouse_update();

alter table public.app_errors enable row level security;

alter table public.articles enable row level security;

alter table public.audit_log enable row level security;

alter table public.auto_backups enable row level security;

alter table public.business_expenses enable row level security;

alter table public.cash_closures enable row level security;

alter table public.cash_closures_shop enable row level security;

alter table public.commercial_accounts enable row level security;

alter table public.commercial_documents enable row level security;

alter table public.commercial_dues enable row level security;

alter table public.commercial_payments enable row level security;

alter table public.commercial_resellers enable row level security;

alter table public.commercial_seller enable row level security;

alter table public.company_codes enable row level security;

alter table public.credit_note_lines enable row level security;

alter table public.credit_notes enable row level security;

alter table public.customer_deposit_counters enable row level security;

alter table public.customer_deposits enable row level security;

alter table public.customer_opening_balances enable row level security;

alter table public.customer_return_lines enable row level security;

alter table public.customer_returns enable row level security;

alter table public.customer_setup enable row level security;

alter table public.customers enable row level security;

alter table public.dashboard_preferences enable row level security;

alter table public.document_counters enable row level security;

alter table public.inventories enable row level security;

alter table public.inventory_lines enable row level security;

alter table public.invitations enable row level security;

alter table public.invoice_counters enable row level security;

alter table public.number_ranges enable row level security;

alter table public.organizations enable row level security;

alter table public.paiements_abonnement enable row level security;

alter table public.platform_admins enable row level security;

alter table public.platform_audit enable row level security;

alter table public.profiles enable row level security;

alter table public.proforma_lines enable row level security;

alter table public.proformas enable row level security;

alter table public.purchase_lines enable row level security;

alter table public.purchase_order_lines enable row level security;

alter table public.purchase_orders enable row level security;

alter table public.purchase_payment_balances enable row level security;

alter table public.purchase_payments enable row level security;

alter table public.purchases enable row level security;

alter table public.push_subscriptions enable row level security;

alter table public.reseller_clients enable row level security;

alter table public.reseller_commissions enable row level security;

alter table public.sale_cost_snapshots enable row level security;

alter table public.sale_lines enable row level security;

alter table public.sale_payments enable row level security;

alter table public.sales enable row level security;

alter table public.sales_prospects enable row level security;

alter table public.settings enable row level security;

alter table public.stock_lots enable row level security;

alter table public.stock_moves enable row level security;

alter table public.supplier_return_lines enable row level security;

alter table public.supplier_returns enable row level security;

alter table public.suppliers enable row level security;

alter table public.support_messages enable row level security;

alter table public.support_tickets enable row level security;

alter table public.transfer_lines enable row level security;

alter table public.transfers enable row level security;

alter table public.unit_options enable row level security;

alter table public.user_warehouses enable row level security;

alter table public.warehouse_stock enable row level security;

alter table public.warehouses enable row level security;

alter table public.worker_payments enable row level security;

alter table public.workers enable row level security;

create policy app_errors_insert on public.app_errors
  as permissive
  for insert
  to authenticated
  with check ((user_id = auth.uid()));

create policy app_errors_read on public.app_errors
  as permissive
  for select
  to authenticated
  using (is_platform_admin());

create policy articles_d on public.articles
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy articles_i on public.articles
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy articles_r on public.articles
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy articles_u on public.articles
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy audit_log_read on public.audit_log
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text])) AND plan_allows('historique'::text)));

create policy auto_backups_read on public.auto_backups
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy business_expenses_r on public.business_expenses
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy cash_closures_read on public.cash_closures
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'comptable'::text]))));

create policy cash_closures_shop_r on public.cash_closures_shop
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy commercial_platform_only on public.commercial_accounts
  as permissive
  for all
  to authenticated
  using (( SELECT is_platform_admin() AS is_platform_admin))
  with check (( SELECT is_platform_admin() AS is_platform_admin));

create policy documents_admin on public.commercial_documents
  as permissive
  for select
  to authenticated
  using (is_platform_admin());

create policy commercial_dues_platform on public.commercial_dues
  as permissive
  for select
  to authenticated
  using (( SELECT is_platform_admin() AS is_platform_admin));

create policy commercial_payments_platform on public.commercial_payments
  as permissive
  for select
  to authenticated
  using (( SELECT is_platform_admin() AS is_platform_admin));

create policy resellers_insert on public.commercial_resellers
  as permissive
  for insert
  to authenticated
  with check (is_platform_admin());

create policy resellers_read on public.commercial_resellers
  as permissive
  for select
  to authenticated
  using ((is_platform_admin() OR ((user_id = auth.uid()) AND active)));

create policy resellers_update on public.commercial_resellers
  as permissive
  for update
  to authenticated
  using (is_platform_admin())
  with check (is_platform_admin());

create policy seller_admin on public.commercial_seller
  as permissive
  for all
  to authenticated
  using (is_platform_admin())
  with check (is_platform_admin());

create policy company_codes_i on public.company_codes
  as permissive
  for insert
  to authenticated
  with check (is_platform_admin());

create policy company_codes_r on public.company_codes
  as permissive
  for select
  to authenticated
  using (is_platform_admin());

create policy credit_note_lines_r on public.credit_note_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (EXISTS ( SELECT 1
   FROM credit_notes c
  WHERE (c.id = credit_note_lines.credit_note_id)))));

create policy credit_notes_r on public.credit_notes
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (EXISTS ( SELECT 1
   FROM sales s
  WHERE (s.id = credit_notes.sale_id)))));

create policy customer_deposit_counters_read on public.customer_deposit_counters
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy customer_deposits_r on public.customer_deposits
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy customer_opening_balances_r on public.customer_opening_balances
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy customer_return_lines_r on public.customer_return_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (EXISTS ( SELECT 1
   FROM customer_returns r
  WHERE (r.id = customer_return_lines.return_id)))));

create policy customer_returns_r on public.customer_returns
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy setup_read on public.customer_setup
  as permissive
  for select
  to authenticated
  using ((is_platform_admin() OR (id = customer_org())));

create policy customers_d on public.customers
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy customers_i on public.customers
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy customers_r on public.customers
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy customers_u on public.customers
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy dashboard_preferences_own on public.dashboard_preferences
  as permissive
  for all
  to authenticated
  using ((user_id = auth.uid()))
  with check ((user_id = auth.uid()));

create policy inventories_r on public.inventories
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy inventory_lines_r on public.inventory_lines
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy invitations_d on public.invitations
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy invitations_i on public.invitations
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text) AND (role = ANY (ARRAY['manager'::text, 'facturier'::text, 'comptable'::text, 'user'::text])) AND (( SELECT count(*) AS count
   FROM profiles p
  WHERE (p.org_id = my_org())) < plan_max_users())));

create policy invitations_r on public.invitations
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy invoice_counters_read on public.invoice_counters
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy number_ranges_org on public.number_ranges
  as permissive
  for all
  to authenticated
  using ((org_id = my_org()))
  with check ((org_id = my_org()));

create policy organizations_pa on public.organizations
  as permissive
  for select
  to authenticated
  using (is_platform_admin());

create policy organizations_pu on public.organizations
  as permissive
  for update
  to authenticated
  using (is_platform_admin())
  with check (true);

create policy organizations_r on public.organizations
  as permissive
  for select
  to authenticated
  using ((id = my_org()));

create policy organizations_u on public.organizations
  as permissive
  for update
  to authenticated
  using (((id = my_org()) AND (my_role() = 'admin'::text)))
  with check ((id = my_org()));

create policy pay_insert on public.paiements_abonnement
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy pay_read_own on public.paiements_abonnement
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy platform_admins_select on public.platform_admins
  as permissive
  for select
  to authenticated
  using (is_platform_admin());

create policy platform_audit_read on public.platform_audit
  as permissive
  for select
  to authenticated
  using (is_platform_admin());

create policy profiles_d on public.profiles
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy profiles_r on public.profiles
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) OR (id = auth.uid())));

create policy profiles_u on public.profiles
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy proforma_lines_r on public.proforma_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (EXISTS ( SELECT 1
   FROM proformas p
  WHERE (p.id = proforma_lines.proforma_id)))));

create policy proformas_r on public.proformas
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy purchase_lines_d on public.purchase_lines
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy purchase_lines_i on public.purchase_lines
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy purchase_lines_r on public.purchase_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'comptable'::text, 'user'::text]))) OR ((org_id = my_org()) AND (my_role() = 'facturier'::text) AND (EXISTS ( SELECT 1 FROM public.purchases p WHERE p.id = purchase_id AND p.warehouse_id = my_shop()))));

create policy purchase_lines_u on public.purchase_lines
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy purchase_order_lines_r on public.purchase_order_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (EXISTS ( SELECT 1
   FROM purchase_orders o
  WHERE (o.id = purchase_order_lines.order_id)))));

create policy purchase_orders_r on public.purchase_orders
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'comptable'::text, 'user'::text]))));

create policy purchase_payment_balances_r on public.purchase_payment_balances
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy purchase_payments_r on public.purchase_payments
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy purchases_d on public.purchases
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy purchases_i on public.purchases
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy purchases_r on public.purchases
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'comptable'::text, 'user'::text]))) OR ((org_id = my_org()) AND (my_role() = 'facturier'::text) AND (warehouse_id = my_shop())));

create policy purchases_u on public.purchases
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy push_own on public.push_subscriptions
  as permissive
  for all
  to authenticated
  using ((user_id = auth.uid()))
  with check (((user_id = auth.uid()) AND (org_id = my_org())));

create policy reseller_clients_insert on public.reseller_clients
  as permissive
  for insert
  to authenticated
  with check (is_platform_admin());

create policy reseller_clients_read on public.reseller_clients
  as permissive
  for select
  to authenticated
  using ((is_platform_admin() OR (EXISTS ( SELECT 1
   FROM commercial_resellers r
  WHERE ((r.id = reseller_clients.reseller_id) AND (r.user_id = auth.uid()) AND r.active)))));

create policy reseller_clients_update on public.reseller_clients
  as permissive
  for update
  to authenticated
  using (is_platform_admin())
  with check (is_platform_admin());

create policy commissions_read on public.reseller_commissions
  as permissive
  for select
  to authenticated
  using ((is_platform_admin() OR (EXISTS ( SELECT 1
   FROM commercial_resellers r
  WHERE ((r.id = reseller_commissions.reseller_id) AND (r.user_id = auth.uid()) AND r.active)))));

create policy sale_cost_snapshots_r on public.sale_cost_snapshots
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy sale_lines_d on public.sale_lines
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy sale_lines_i on public.sale_lines
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy sale_lines_r on public.sale_lines
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy sale_lines_u on public.sale_lines
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy sale_payments_r on public.sale_payments
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (EXISTS ( SELECT 1
   FROM sales s
  WHERE (s.id = sale_payments.sale_id))))));

create policy sales_d on public.sales
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND ((my_role() = ANY (ARRAY['admin'::text, 'manager'::text])) OR ((my_role() = 'facturier'::text) AND (warehouse_id = my_shop())))));

create policy sales_i on public.sales
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy sales_r on public.sales
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy sales_u on public.sales
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND ((my_role() = ANY (ARRAY['admin'::text, 'manager'::text])) OR ((my_role() = 'facturier'::text) AND (warehouse_id = my_shop())))))
  with check ((org_id = my_org()));

create policy prospects_admin on public.sales_prospects
  as permissive
  for all
  to authenticated
  using (is_platform_admin())
  with check (is_platform_admin());

create policy settings_i on public.settings
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy settings_r on public.settings
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy settings_u on public.settings
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)))
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy stock_lots_r on public.stock_lots
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy stock_moves_i on public.stock_moves
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (reason = 'adjustment'::text) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))) OR ((org_id = my_org()) AND (reason = 'adjustment'::text) AND (my_role() = 'facturier'::text) AND (warehouse_id = my_shop()) AND (EXISTS ( SELECT 1 FROM public.user_warehouses uw WHERE uw.user_id = auth.uid() AND uw.warehouse_id = stock_moves.warehouse_id AND uw.can_receive_stock))));

create policy stock_moves_r on public.stock_moves
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy supplier_return_lines_r on public.supplier_return_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (EXISTS ( SELECT 1
   FROM supplier_returns r
  WHERE (r.id = supplier_return_lines.return_id)))));

create policy supplier_returns_r on public.supplier_returns
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'comptable'::text]))));

create policy suppliers_d on public.suppliers
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy suppliers_i on public.suppliers
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy suppliers_r on public.suppliers
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'comptable'::text, 'user'::text]))));

create policy suppliers_u on public.suppliers
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy messages_read on public.support_messages
  as permissive
  for select
  to authenticated
  using ((is_platform_admin() OR (EXISTS ( SELECT 1
   FROM support_tickets t
  WHERE ((t.id = support_messages.ticket_id) AND (t.org_id = customer_org()))))));

create policy tickets_read on public.support_tickets
  as permissive
  for select
  to authenticated
  using ((is_platform_admin() OR (org_id = customer_org())));

create policy transfer_lines_i on public.transfer_lines
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy transfer_lines_r on public.transfer_lines
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (EXISTS ( SELECT 1
   FROM transfers t
  WHERE (t.id = transfer_lines.transfer_id))))));

create policy transfers_i on public.transfers
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy transfers_r on public.transfers
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (from_warehouse_id = my_shop()) OR (to_warehouse_id = my_shop()) OR (created_by = auth.uid()))));

create policy unit_options_delete on public.unit_options
  as permissive
  for delete
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy unit_options_insert on public.unit_options
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text, 'facturier'::text]))));

create policy unit_options_select on public.unit_options
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy user_warehouses_r on public.user_warehouses
  as permissive
  for select
  to authenticated
  using (((user_id = auth.uid()) OR ((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text])))));

create policy user_warehouses_w on public.user_warehouses
  as permissive
  for all
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)))
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy warehouse_stock_r on public.warehouse_stock
  as permissive
  for select
  to authenticated
  using (((org_id = my_org()) AND ((my_shop() IS NULL) OR (warehouse_id = my_shop()))));

create policy warehouses_i on public.warehouses
  as permissive
  for insert
  to authenticated
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text])) AND (NOT is_default) AND plan_allows('depots'::text)));

create policy warehouses_r on public.warehouses
  as permissive
  for select
  to authenticated
  using ((org_id = my_org()));

create policy warehouses_u on public.warehouses
  as permissive
  for update
  to authenticated
  using (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))))
  with check (((org_id = my_org()) AND (my_role() = ANY (ARRAY['admin'::text, 'manager'::text]))));

create policy worker_payments_admin on public.worker_payments
  as permissive
  for all
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)))
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text)));

create policy workers_admin on public.workers
  as permissive
  for all
  to authenticated
  using (((org_id = my_org()) AND (my_role() = 'admin'::text)))
  with check (((org_id = my_org()) AND (my_role() = 'admin'::text)));

grant delete, insert, references, select, trigger, truncate, update on table public.app_errors to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.app_errors to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.articles to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.articles to authenticated;

grant select on table public.audit_log to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.auto_backups to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.auto_backups to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.business_expenses to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.business_expenses to authenticated;

grant select on table public.cash_closures to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.cash_closures_shop to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.cash_closures_shop to authenticated;

grant insert, select, update on table public.commercial_accounts to authenticated;

grant select on table public.commercial_documents to authenticated;

grant select on table public.commercial_dues to authenticated;

grant select on table public.commercial_payments to authenticated;

grant insert, select, update on table public.commercial_resellers to authenticated;

grant insert, select, update on table public.commercial_seller to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.company_codes to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.company_codes to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.credit_note_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.credit_note_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.credit_notes to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.credit_notes to authenticated;

grant select on table public.customer_deposit_counters to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.customer_deposits to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.customer_deposits to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.customer_return_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.customer_return_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.customer_returns to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.customer_returns to authenticated;

grant select on table public.customer_setup to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.customers to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.customers to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.dashboard_preferences to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.dashboard_preferences to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.document_counters to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.document_counters to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.inventories to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.inventory_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.invitations to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.invitations to authenticated;

grant select on table public.invoice_counters to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.number_ranges to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.number_ranges to authenticated;

grant delete, insert, references, select, trigger, truncate on table public.organizations to anon;

grant delete, insert, references, select, trigger, truncate on table public.organizations to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.paiements_abonnement to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.paiements_abonnement to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.platform_audit to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.platform_audit to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.profiles to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.profiles to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.proforma_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.proforma_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.proformas to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.proformas to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_order_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_order_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_orders to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_orders to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_payment_balances to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_payment_balances to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_payments to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.purchase_payments to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.purchases to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.purchases to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.push_subscriptions to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.push_subscriptions to authenticated;

grant insert, select, update on table public.reseller_clients to authenticated;

grant select on table public.reseller_commissions to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.sale_cost_snapshots to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.sale_cost_snapshots to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.sale_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.sale_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.sale_payments to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.sale_payments to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.sales to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.sales to authenticated;

grant insert, select, update on table public.sales_prospects to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.settings to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.settings to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.stock_lots to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.stock_lots to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.stock_moves to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.stock_moves to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.supplier_return_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.supplier_return_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.supplier_returns to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.supplier_returns to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.suppliers to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.suppliers to authenticated;

grant select on table public.support_messages to authenticated;

grant select on table public.support_tickets to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.transfer_lines to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.transfer_lines to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.transfers to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.transfers to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.unit_options to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.unit_options to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.user_warehouses to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.user_warehouses to authenticated;

grant select on table public.warehouse_stock to authenticated;

grant insert, references, select, trigger, truncate, update on table public.warehouses to anon;

grant insert, references, select, trigger, truncate, update on table public.warehouses to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.worker_payments to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.worker_payments to authenticated;

grant delete, insert, references, select, trigger, truncate, update on table public.workers to anon;

grant delete, insert, references, select, trigger, truncate, update on table public.workers to authenticated;

grant execute on function public.article_total_stock() to authenticated;

grant execute on function public.backup_now() to authenticated;

grant execute on function public.bump_record_version() to authenticated;

grant execute on function public.cancel_commercial_due(p_id uuid, p_reason text) to authenticated;

grant execute on function public.cancel_credit_payment(p_payment_id uuid) to authenticated;

grant execute on function public.cancel_proforma(p_id uuid) to authenticated;

grant execute on function public.cancel_purchase_order(p_id uuid) to authenticated;

grant execute on function public.cancel_reseller_commission(p_id uuid, p_reason text) to authenticated;

grant execute on function public.cash_close_summary(p_day date) to authenticated;

grant execute on function public.cash_close_summary_shop(p_day date, p_warehouse uuid) to authenticated;

grant execute on function public.consume_lots_fefo() to authenticated;

grant execute on function public.create_commercial_document(p_id uuid, p_data jsonb) to authenticated;

grant execute on function public.create_commercial_due(p_id uuid, p_org uuid, p_label text, p_amount numeric, p_currency text, p_due_on date, p_period_start date, p_period_end date) to authenticated;

grant execute on function public.create_company_code(p_name text) to authenticated;

grant execute on function public.create_credit_note(p_sale uuid, p_lines jsonb, p_note text, p_id uuid) to authenticated;

grant execute on function public.create_customer_deposit(p_customer_id uuid, p_amount numeric, p_received_at date, p_id uuid) to authenticated;

grant execute on function public.create_customer_return(p_sale uuid, p_lines jsonb, p_note text, p_credit boolean, p_id uuid) to authenticated;

grant execute on function public.create_inventory(p_warehouse uuid) to authenticated;

grant execute on function public.create_proforma(p_customer uuid, p_customer_label text, p_lines jsonb, p_note text, p_valid_until date, p_warehouse uuid) to authenticated;

grant execute on function public.create_purchase(p_supplier uuid, p_number text, p_date date, p_lines jsonb, p_id uuid, p_usd_cdf numeric, p_warehouse uuid, p_vat_rate numeric) to authenticated;

grant execute on function public.create_purchase_order(p_supplier uuid, p_warehouse uuid, p_lines jsonb, p_note text, p_expected date) to authenticated;

grant execute on function public.create_sale(p_customer uuid, p_number text, p_date date, p_lines jsonb, p_id uuid, p_usd_cdf numeric, p_customer_label text, p_payment text, p_paid numeric, p_deposit_id uuid, p_advance_amount numeric, p_warehouse uuid, p_vat_rate numeric) to authenticated;

grant execute on function public.create_stock_lot(p_warehouse uuid, p_article uuid, p_lot text, p_expiry date, p_qty numeric, p_note text) to authenticated;

grant execute on function public.create_supplier_return(p_warehouse uuid, p_supplier uuid, p_lines jsonb, p_note text) to authenticated;

grant execute on function public.create_transfer(p_from uuid, p_to uuid, p_destination text, p_date date, p_lines jsonb, p_id uuid, p_note text) to authenticated;

grant execute on function public.create_warehouse_transfer(p_from uuid, p_to uuid, p_date date, p_lines jsonb, p_note text) to authenticated;

grant execute on function public.create_worker(p_name text, p_role text, p_kind text, p_usual numeric) to authenticated;

grant execute on function public.credit_sales_all() to authenticated;

grant execute on function public.current_vat_rate() to authenticated;

grant execute on function public.customer_debts() to authenticated;

grant execute on function public.customer_org() to authenticated;

grant execute on function public.decide_commercial_document(p_id uuid, p_status text, p_note text) to authenticated;

grant execute on function public.default_warehouse() to authenticated;

grant execute on function public.delete_company(p_org uuid, p_confirm text) to authenticated;

grant execute on function public.delete_customer_deposit(p_id uuid) to authenticated;

grant execute on function public.refund_customer_deposit(p_id uuid, p_amount numeric, p_note text) to authenticated;

grant execute on function public.refund_customer_opening_balance(p_id uuid, p_amount numeric, p_kind text) to authenticated;

grant execute on function public.delete_worker(p_worker uuid) to authenticated;

grant execute on function public.find_article_by_barcode(p_code text) to authenticated;

grant execute on function public.freeze_sale_line_cost() to authenticated;

grant execute on function public.generate_reseller_commission(p_id uuid, p_payment uuid) to authenticated;

grant execute on function public.guard_org_delete() to authenticated;

grant execute on function public.guard_payment_commissions() to authenticated;

grant execute on function public.initialize_purchase_balance(p_purchase_id uuid, p_remaining numeric) to authenticated;

grant execute on function public.is_platform_admin() to authenticated;

grant execute on function public.is_reseller() to authenticated;

grant execute on function public.join_org(p_code text) to authenticated;

grant execute on function public.log_org_changes() to authenticated;

grant execute on function public.log_platform_admin_changes() to authenticated;

grant execute on function public.log_profile_changes() to authenticated;

grant execute on function public.mark_proforma_converted(p_id uuid, p_sale uuid) to authenticated;

grant execute on function public.mark_welcome_seen() to authenticated;

grant execute on function public.mobile_money_total(p_day date, p_warehouse uuid) to authenticated;

grant execute on function public.my_org() to authenticated;

grant execute on function public.my_role() to authenticated;

grant execute on function public.my_shop() to authenticated;

grant execute on function public.next_document_number(p_kind text, p_prefix text) to authenticated;

grant execute on function public.open_support_ticket(p_id uuid, p_org uuid, p_subject text, p_category text, p_priority text, p_body text) to authenticated;

grant execute on function public.paiements_en_attente() to authenticated;

grant execute on function public.plan_allows(p_feature text) to authenticated;

grant execute on function public.plan_max_users() to authenticated;

grant execute on function public.receive_purchase_order(p_id uuid) to authenticated;

grant execute on function public.record_business_expense(p_label text, p_category text, p_amount numeric, p_paid_at date) to authenticated;

grant execute on function public.record_commercial_payment(p_id uuid, p_due uuid, p_amount numeric, p_received_on date, p_method text, p_reference text) to authenticated;

grant execute on function public.record_credit_payment(p_sale_id uuid, p_amount numeric, p_paid_at date, p_id uuid) to authenticated;

grant execute on function public.record_credit_payment_method(p_sale_id uuid, p_amount numeric, p_paid_at date, p_id uuid, p_method text, p_reference text) to authenticated;

grant execute on function public.record_purchase_payment(p_purchase_id uuid, p_amount numeric, p_paid_at date) to authenticated;

grant execute on function public.record_worker_payment(p_worker uuid, p_amount numeric, p_date date, p_method text, p_note text) to authenticated;

grant execute on function public.redeem_company_code(p_code text) to authenticated;

grant execute on function public.register_purchase_lots(p_purchase uuid, p_lots jsonb) to authenticated;

grant execute on function public.rejeter_paiement(p_id uuid) to authenticated;

grant execute on function public.remove_member(p_user uuid) to authenticated;

grant execute on function public.renew_commercial_subscription(p_org uuid, p_expected date) to authenticated;

grant execute on function public.reply_support_ticket(p_id uuid, p_ticket uuid, p_body text) to authenticated;

grant execute on function public.reserve_invoice_range(p_device text, p_size integer) to authenticated;

grant execute on function public.reserve_number_range(p_kind text, p_prefix text, p_device text, p_size integer) to authenticated;

grant execute on function public.restore_backup(p_data jsonb) to authenticated;

grant execute on function public.save_cash_closure(p_day date, p_opening_usd numeric, p_opening_fc numeric, p_counted_usd numeric, p_counted_fc numeric, p_note text) to authenticated;

grant execute on function public.save_customer_setup(p_steps jsonb) to authenticated;

grant execute on function public.save_shop_closure(p_day date, p_warehouse uuid, p_open_usd numeric, p_open_fc numeric, p_count_usd numeric, p_count_fc numeric, p_note text) to authenticated;

grant execute on function public.search_sales(p_term text, p_limit integer, p_offset integer) to authenticated;

grant execute on function public.set_barcode_enabled(p_on boolean) to authenticated;

grant execute on function public.set_business_type(p_type text) to authenticated;

grant execute on function public.set_company_header(p_org uuid, p_name text, p_address text, p_phone text, p_email text, p_tax_id text, p_rc text) to authenticated;

grant execute on function public.set_company_logo(p_org uuid, p_logo text) to authenticated;

grant execute on function public.set_discounts_enabled(p_on boolean) to authenticated;

grant execute on function public.set_hidden_features(p_list text[]) to authenticated;

grant execute on function public.set_initial_payment_method(p_sale uuid, p_method text, p_reference text, p_operator text) to authenticated;

grant execute on function public.set_inventory_count(p_inventory uuid, p_article uuid, p_counted numeric) to authenticated;

grant execute on function public.set_receipt_footer(p_org uuid, p_text text) to authenticated;

grant execute on function public.set_sale_payment_method(p_sale uuid, p_method text, p_reference text, p_operator text) to authenticated;

grant execute on function public.set_sale_pickup(p_sale uuid, p_pickup boolean) to authenticated;

grant execute on function public.set_support_status(p_ticket uuid, p_status text) to authenticated;

grant execute on function public.set_vat(p_on boolean, p_rate numeric) to authenticated;

grant execute on function public.settle_reseller_commission(p_id uuid, p_reference text) to authenticated;

grant execute on function public.touch_updated_at() to authenticated;

grant execute on function public.update_credit_payment(p_payment_id uuid, p_amount numeric, p_paid_at date) to authenticated;

grant execute on function public.update_sale(p_id uuid, p_customer uuid, p_customer_label text, p_date date, p_lines jsonb, p_payment text, p_paid numeric, p_deposit_id uuid, p_advance_amount numeric) to authenticated;

grant execute on function public.validate_inventory(p_inventory uuid) to authenticated;

grant execute on function public.valider_paiement(p_id uuid) to authenticated;

grant execute on function public.void_commercial_payment(p_id uuid, p_reason text) to authenticated;
