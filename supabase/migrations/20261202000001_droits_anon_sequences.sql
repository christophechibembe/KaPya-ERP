-- KaPya ERP — complément au durcissement du 2 décembre 2026.
-- La boucle de la migration précédente lisait information_schema.sequences, qui ne
-- renvoyait aucune ligne pour le rôle de migration : les séquences publiques gardaient
-- donc leur droit USAGE pour anon. On révoque ici explicitement toutes les séquences.
--
-- Aucun écran ne lit une séquence avant connexion ; service_role et authenticated
-- conservent leurs droits directs.
revoke all privileges on all sequences in schema public from anon;

notify pgrst, 'reload schema';
