-- KaPya ERP : soldes d'ouverture des clients (01 décembre 2026).
--
-- Les lots importés avant l'existence de la fiche client (ex. SANJA-2026-11-30,
-- CLI0407 / AGABE) sont portés en dette ou en acompte via cette table. Les
-- soldes restent la source unique des rapports clients : la dette ventile (ventes
-- à crédit) et le solde d'ouverture (dettes préexistantes) ; les acomptes sont les
-- restes disponibles de l'ouverture ou les dépôts enregistrés.
--
-- Sécurité :
--   - RLS activée, lecture limitée à l'organisation (org_id = my_org()) ;
--   - aucune politique d'écriture : ces soldes sont des données d'import, gérées
--     côté serveur, jamais modifiées depuis l'application ;
--   - aucune écriture automatique : aucune vente fictive, aucun dépôt de caisse,
--     aucun mouvement de stock n'est créé par cette migration.

create table if not exists public.customer_opening_balances (
  id uuid not null default gen_random_uuid(),
  org_id uuid not null default public.my_org() references public.organizations on delete restrict,
  customer_id uuid not null references public.customers on delete restrict,
  source_batch text not null,
  source_reference text not null,
  opening_date date not null,
  currency text not null default 'USD'::text,
  opening_debt numeric(14,2) not null default 0,
  opening_deposit numeric(14,2) not null default 0,
  remaining_debt numeric(14,2) not null default 0,
  remaining_deposit numeric(14,2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  version integer not null default 1,
  constraint customer_opening_balances_pkey primary key (id),
  constraint customer_opening_balances_currency_check check (currency = 'USD'::text),
  constraint customer_opening_balances_opening_debt_check check (opening_debt >= 0),
  constraint customer_opening_balances_opening_deposit_check check (opening_deposit >= 0),
  constraint customer_opening_balances_check check (remaining_debt >= 0 and remaining_debt <= opening_debt),
  constraint customer_opening_balances_check1 check (remaining_deposit >= 0 and remaining_deposit <= opening_deposit),
  constraint customer_opening_balances_check2 check ((opening_debt > 0 and opening_deposit = 0) or (opening_deposit > 0 and opening_debt = 0)),
  constraint customer_opening_balances_version_check check (version >= 1),
  constraint customer_opening_balances_org_id_customer_id_source_batch_key unique (org_id, customer_id, source_batch),
  constraint customer_opening_balances_org_id_source_batch_source_refere_key unique (org_id, source_batch, source_reference)
);

alter table public.customer_opening_balances enable row level security;
drop policy if exists customer_opening_balances_r on public.customer_opening_balances;
create policy customer_opening_balances_r on public.customer_opening_balances
  as permissive
  for select
  to authenticated
  using (org_id = my_org());
revoke all on public.customer_opening_balances from public;
revoke insert, update, delete on public.customer_opening_balances from authenticated;
revoke insert, update, delete on public.customer_opening_balances from anon;
grant select on public.customer_opening_balances to authenticated;
notify pgrst, 'reload schema';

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



-- fonction refund_customer_deposit(p_id uuid, p_amount numeric, p_note text)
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
end $function$;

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
end $function$;

revoke all on function public.refund_customer_deposit(uuid, numeric, text) from public;
grant execute on function public.refund_customer_deposit(uuid, numeric, text) to authenticated;
revoke all on function public.refund_customer_opening_balance(uuid, numeric, text) from public;
grant execute on function public.refund_customer_opening_balance(uuid, numeric, text) to authenticated;

