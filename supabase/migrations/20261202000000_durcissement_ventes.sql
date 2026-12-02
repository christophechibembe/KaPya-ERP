-- KaPya ERP — durcissement des ventes : RLS par boutique, prix et remises contrôlés,
-- écritures directes fermées au profit des fonctions SECURITY DEFINER.
--
-- Objectif : un facturier ne peut agir que sur la boutique qui lui est attribuée.
-- Les lignes de vente ne sont plus modifiables directement par l'application : seules
-- create_sale(), update_sale(), les avoirs et les retours (SECURITY DEFINER) écrivent.
-- La suppression d'une vente reste possible : sales_d et le DELETE sur sales sont
-- conservés pour l'annulation déjà utilisée par l'application.

-- 1. Politiques RLS : lecture et écriture limitées à la boutique du facturier.
drop policy if exists sale_lines_r on public.sale_lines;
create policy sale_lines_r on public.sale_lines
  as permissive
  for select
  to authenticated
  using (
    org_id = public.my_org()
    and (
      public.my_shop() is null
      or exists (
        select 1 from public.sales s
        where s.id = sale_lines.sale_id
          and s.org_id = sale_lines.org_id
          and s.warehouse_id = public.my_shop()
      )
    )
  );

drop policy if exists sale_lines_i on public.sale_lines;
create policy sale_lines_i on public.sale_lines
  as permissive
  for insert
  to authenticated
  with check (
    org_id = public.my_org()
    and public.my_role() = any (array['admin', 'manager', 'facturier'])
    and exists (
      select 1 from public.sales s
      where s.id = sale_lines.sale_id
        and s.org_id = sale_lines.org_id
        and (public.my_shop() is null or s.warehouse_id = public.my_shop())
    )
  );

drop policy if exists sale_lines_u on public.sale_lines;
create policy sale_lines_u on public.sale_lines
  as permissive
  for update
  to authenticated
  using (
    org_id = public.my_org()
    and public.my_role() = any (array['admin', 'manager'])
    and (
      public.my_shop() is null
      or exists (
        select 1 from public.sales s
        where s.id = sale_lines.sale_id
          and s.org_id = sale_lines.org_id
          and s.warehouse_id = public.my_shop()
      )
    )
  )
  with check (
    org_id = public.my_org()
    and public.my_role() = any (array['admin', 'manager'])
    and exists (
      select 1 from public.sales s
      where s.id = sale_lines.sale_id
        and s.org_id = sale_lines.org_id
        and (public.my_shop() is null or s.warehouse_id = public.my_shop())
    )
  );

drop policy if exists sale_lines_d on public.sale_lines;
create policy sale_lines_d on public.sale_lines
  as permissive
  for delete
  to authenticated
  using (
    org_id = public.my_org()
    and public.my_role() = any (array['admin', 'manager'])
    and (
      public.my_shop() is null
      or exists (
        select 1 from public.sales s
        where s.id = sale_lines.sale_id
          and s.org_id = sale_lines.org_id
          and s.warehouse_id = public.my_shop()
      )
    )
  );

drop policy if exists sales_i on public.sales;
create policy sales_i on public.sales
  as permissive
  for insert
  to authenticated
  with check (
    org_id = public.my_org()
    and public.my_role() = any (array['admin', 'manager', 'facturier'])
    and (public.my_shop() is null or warehouse_id = public.my_shop())
  );

drop policy if exists sales_u on public.sales;
create policy sales_u on public.sales
  as permissive
  for update
  to authenticated
  using (
    org_id = public.my_org()
    and (
      public.my_role() = any (array['admin', 'manager'])
      or (public.my_role() = 'facturier' and warehouse_id = public.my_shop())
    )
  )
  with check (
    org_id = public.my_org()
    and (
      public.my_role() = any (array['admin', 'manager'])
      or (public.my_role() = 'facturier' and warehouse_id = public.my_shop())
    )
  );

-- La politique de lecture des paiements ne vérifiait pas la boutique : elle joignait
-- n'importe quelle vente de l'entreprise. On lie désormais le paiement à sa vente.
drop policy if exists sale_payments_r on public.sale_payments;
create policy sale_payments_r on public.sale_payments
  as permissive
  for select
  to authenticated
  using (
    org_id = public.my_org()
    and (
      public.my_shop() is null
      or exists (
        select 1 from public.sales s
        where s.id = sale_payments.sale_id
          and s.org_id = sale_payments.org_id
          and s.warehouse_id = public.my_shop()
      )
    )
  );

-- 2. Contrôles de défense en profondeur sur chaque ligne de vente.
alter table public.sale_lines
  add constraint sale_lines_unit_price_check check (unit_price >= 0) not valid;
alter table public.sale_lines
  validate constraint sale_lines_unit_price_check;

create or replace function public.guard_sale_line()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public', 'pg_temp'
as $function$
declare
  v_sale public.sales%rowtype;
  v_price numeric(14,2);
  v_role text := public.my_role();
begin
  if new.qty is null or new.qty <= 0 then
    raise exception 'La quantité doit être supérieure à zéro.';
  end if;
  if new.unit_price is null or new.unit_price < 0 then
    raise exception 'Le prix unitaire ne peut pas être négatif.';
  end if;
  if new.discount_pct is null then new.discount_pct := 0; end if;
  if new.discount_pct < 0 or new.discount_pct > 100 then
    raise exception 'La remise doit être comprise entre 0 et 100 %%.';
  end if;

  select s.* into v_sale
  from public.sales s
  where s.id = new.sale_id and s.org_id = new.org_id;
  if not found then
    raise exception 'La vente de cette ligne est introuvable dans votre entreprise.';
  end if;

  if not exists (
    select 1 from public.articles a
    where a.id = new.article_id and a.org_id = v_sale.org_id
  ) then
    raise exception 'Le produit de cette ligne doit appartenir à la même entreprise.';
  end if;

  -- Une ligne ne peut jamais être rattachée à un autre dépôt que celui de sa vente.
  new.warehouse_id := v_sale.warehouse_id;

  if v_role = 'facturier' then
    if v_sale.warehouse_id is distinct from public.my_shop() then
      raise exception 'Vous ne pouvez modifier que les ventes de votre boutique.';
    end if;
    if new.discount_pct > 10 then
      raise exception 'Un facturier ne peut pas accorder plus de 10 %% de remise. Demandez au gérant.';
    end if;
  end if;

  return new;
end
$function$;

drop trigger if exists t_sale_line_guard on public.sale_lines;
create trigger t_sale_line_guard
  before insert or update on public.sale_lines
  for each row execute function public.guard_sale_line();

-- 3. update_sale devient SECURITY DEFINER : il doit continuer à fonctionner quand les
-- écritures directes sur sales et sale_lines sont révoquées. Il contrôle en plus la
-- boutique du facturier et les lignes reçues (quantité, prix, remise).
CREATE OR REPLACE FUNCTION public.update_sale(p_id uuid, p_customer uuid, p_customer_label text, p_date date, p_lines jsonb, p_payment text, p_paid numeric, p_deposit_id uuid DEFAULT NULL::uuid, p_advance_amount numeric DEFAULT 0)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
declare
  r record;
  total numeric := 0;
  v_wh uuid;
  v_org uuid := public.my_org();
  v_role text := public.my_role();
  v_sale public.sales%rowtype;
begin
  if auth.uid() is null or v_org is null then raise exception 'Connexion requise.'; end if;
  if coalesce(v_role not in ('admin','manager','facturier'), true) then
    raise exception 'Vous n’avez pas le droit de modifier cette facture.';
  end if;

  select s.* into v_sale
  from public.sales s
  where s.id = p_id and s.org_id = v_org
  for update;
  if not found then
    raise exception 'Facture introuvable dans votre entreprise.';
  end if;
  if v_role = 'facturier' and v_sale.warehouse_id is distinct from public.my_shop() then
    raise exception 'Vous ne pouvez modifier que les ventes de votre boutique.';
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

  if exists (
    select 1 from jsonb_array_elements(p_lines) l
    where (l->>'qty') is null or (l->>'qty')::numeric <= 0
  ) then
    raise exception 'La quantité doit être supérieure à zéro.';
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_lines) l
    where (l->>'unit_price') is null or (l->>'unit_price')::numeric < 0
  ) then
    raise exception 'Le prix unitaire ne peut pas être négatif.';
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_lines) l
    where coalesce((l->>'discount_pct')::numeric,0) < 0
       or coalesce((l->>'discount_pct')::numeric,0) > 100
  ) then
    raise exception 'La remise doit être comprise entre 0 et 100 %%.';
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_lines) l
    where coalesce((l->>'discount_pct')::numeric,0) > 0
  ) and not coalesce((select o.discounts_enabled from public.organizations o where o.id = v_org), false) then
    raise exception 'Les remises ne sont pas activées dans les paramètres de votre entreprise.';
  end if;
  if v_role = 'facturier' and exists (
    select 1 from jsonb_array_elements(p_lines) l
    where coalesce((l->>'discount_pct')::numeric,0) > 10
  ) then
    raise exception 'Un facturier ne peut pas accorder plus de 10 %% de remise. Demandez au gérant.';
  end if;

  if p_customer is not null and not exists (
    select 1 from public.customers c where c.id = p_customer and c.org_id = v_org
  ) then
    raise exception 'Client introuvable dans votre entreprise.';
  end if;
  if coalesce(p_payment,'cash') = 'credit' and p_customer is null then
    raise exception 'Choisissez un client dans la liste pour une facture à crédit.';
  end if;

  -- Dépôt de la facture : c'est son stock qui doit suffire.
  v_wh := v_sale.warehouse_id;

  delete from public.sale_lines where sale_id = p_id and org_id = v_org;
  for r in
    select distinct (l->>'article_id') as aid
    from jsonb_array_elements(p_lines) l order by 1
  loop
    perform pg_advisory_xact_lock(hashtextextended(r.aid, 0));
  end loop;

  for r in
    select a.name, coalesce(s.qty, 0) as dispo
    from jsonb_array_elements(p_lines) l
    join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=v_org
    left join public.warehouse_stock s on s.article_id = a.id and s.warehouse_id = v_wh
    group by a.id, a.name, s.qty
    having sum((l->>'qty')::numeric) > coalesce(s.qty, 0)
  loop
    raise exception 'Stock insuffisant pour % : % disponible(s).', r.name, r.dispo;
  end loop;

  if (select count(*) from jsonb_array_elements(p_lines) l
      join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=v_org)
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
  where id = p_id and org_id = v_org;

  insert into public.sale_lines(sale_id, article_id, qty, unit_price, discount_pct)
    select p_id, (l->>'article_id')::uuid, (l->>'qty')::numeric, (l->>'unit_price')::numeric, coalesce((l->>'discount_pct')::numeric,0)
    from jsonb_array_elements(p_lines) l
    join public.articles a on a.id=(l->>'article_id')::uuid and a.org_id=v_org;
  return p_id;
end
$function$;

-- 4. set_sale_pickup vérifie la boutique du facturier, comme les autres RPC de vente.
CREATE OR REPLACE FUNCTION public.set_sale_pickup(p_sale uuid, p_pickup boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_sale record;
begin
  if auth.uid() is null or public.my_role() not in ('admin','manager','facturier') then raise exception 'Non autorisé.'; end if;
  select s.* into v_sale from public.sales s
  where s.id = p_sale and s.org_id = public.my_org();
  if v_sale is null then raise exception 'Facture introuvable.'; end if;
  if public.my_role() = 'facturier' and v_sale.warehouse_id is distinct from public.my_shop() then
    raise exception 'Vous ne pouvez modifier que les ventes de votre boutique.';
  end if;
  update public.sales set to_pickup = coalesce(p_pickup, false) where id = p_sale;
end; $function$;

-- 5. Les écritures directes sur les ventes passent par les fonctions contrôlées.
--    On conserve SELECT et le DELETE nécessaire à l'annulation d'une vente.
revoke all privileges on table public.sale_lines from anon;
revoke insert, update, delete, truncate, references, trigger on table public.sale_lines from authenticated;
grant select on table public.sale_lines to authenticated;

revoke all privileges on table public.sales from anon;
revoke insert, update, truncate, references, trigger on table public.sales from authenticated;
grant select, delete on table public.sales to authenticated;

-- Les rôles anonymes n'ont plus aucun droit sur les tables ni les séquences publiques.
-- Les comptes connectés gardent leurs droits, moins TRUNCATE / REFERENCES / TRIGGER,
-- qui ne sont jamais utilisés par l'application et ne sont pas filtrés par RLS.
do $do$
declare r record;
begin
  for r in select tablename from pg_tables where schemaname = 'public' loop
    execute format('revoke all privileges on table public.%I from anon', r.tablename);
    execute format('revoke truncate, references, trigger on table public.%I from authenticated', r.tablename);
  end loop;
  for r in select sequence_name from information_schema.sequences where sequence_schema = 'public' loop
    execute format('revoke all privileges on sequence public.%I from anon', r.sequence_name);
  end loop;
end
$do$;

notify pgrst, 'reload schema';
