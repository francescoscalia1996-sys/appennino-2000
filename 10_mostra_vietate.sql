-- ============================================================================
--  Appennino 2000 — scelta dell'utente sulle cime in riserva integrale
--  Aggiunge al profilo un campo booleano: true = mostra le cime vietate,
--  false = nascondile. Valore di partenza: true (nessuno perde di vista nulla).
--  Da incollare nel SQL Editor di Supabase e premere RUN.
-- ============================================================================

alter table public.profili
  add column if not exists mostra_vietate boolean not null default true;

-- controllo: la colonna deve comparire con valore true su tutti i profili
select nome, soprannome, pubblico, mostra_vietate from public.profili order by nome;
