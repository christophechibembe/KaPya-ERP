-- KaPya ERP — ferme l'exécution anonyme des fonctions SECURITY DEFINER ajoutées
-- récemment autour des ventes et des remboursements de soldes clients.
--
-- Ces fonctions vérifient déjà la session et le rôle en interne ; le droit d'exécution
-- lui-même ne doit pas rester ouvert à anon. Rejouable : revoke puis grant.
revoke all on function public.guard_sale_line() from public, anon;
grant execute on function public.guard_sale_line() to authenticated;

revoke all on function public.refund_customer_deposit(uuid, numeric, text) from public, anon;
grant execute on function public.refund_customer_deposit(uuid, numeric, text) to authenticated;

revoke all on function public.refund_customer_opening_balance(uuid, numeric, text) from public, anon;
grant execute on function public.refund_customer_opening_balance(uuid, numeric, text) to authenticated;

notify pgrst, 'reload schema';
