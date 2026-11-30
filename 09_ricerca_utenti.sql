-- ============================================================================
--  Appennino 2000 — ricerca utenti pubblici e confronto cime
--  Struttura reale verificata:
--    profili (id, nome, creato_il, regione, presentazione, foto_url, social,
--             pubblico, foto_path, soprannome)
--    cime    (id, gruppo, nome, quota, sezione)
--    spunte  (user_id, cima_id, fatta_il, note, invernale, foto_path, foto_ridotta)
--  Da incollare nel SQL Editor di Supabase e premere RUN una volta sola.
-- ============================================================================

-- si eliminano prima: serve quando cambia il tipo di ritorno della funzione
drop function if exists public.cerca_utenti(text);
drop function if exists public.cime_di(text);
drop function if exists public.catene_di(text);

-- 1) ricerca: nome, cognome, soprannome o regione
create or replace function public.cerca_utenti(termine text)
returns table (
  nome text, soprannome text, regione text, foto_path text, social jsonb, fatte integer
)
language sql
security definer
set search_path = public
as $$
  select p.nome, p.soprannome, p.regione, p.foto_path, p.social,
         (select count(*) from public.spunte s where s.user_id = p.id)::int as fatte
    from public.profili p
   where p.pubblico = true
     and p.soprannome is not null
     and (
       termine is null or termine = ''
       or p.nome ilike '%' || termine || '%'
       or p.soprannome ilike '%' || termine || '%'
     )
   order by fatte desc, p.nome
   limit 40;
$$;

grant execute on function public.cerca_utenti(text) to anon, authenticated;

-- 2) le cime fatte da un utente pubblico, con nome, quota e catena
create or replace function public.cime_di(soprannome_utente text)
returns table (cima_id integer, nome text, quota integer, gruppo text, sezione text)
language sql
security definer
set search_path = public
as $$
  with u as (
    select id from public.profili
     where pubblico = true and lower(soprannome) = lower(soprannome_utente)
     limit 1
  )
  select c.id, c.nome, c.quota, c.gruppo, c.sezione
    from public.cime c
    join public.spunte s on s.cima_id = c.id
    join u on s.user_id = u.id
   order by c.quota desc;
$$;

grant execute on function public.cime_di(text) to anon, authenticated;

-- 3) i conteggi per catena, per il confronto
create or replace function public.catene_di(soprannome_utente text)
returns table (gruppo text, totali integer, fatte integer)
language sql
security definer
set search_path = public
as $$
  with u as (
    select id from public.profili
     where pubblico = true and lower(soprannome) = lower(soprannome_utente)
     limit 1
  )
  select c.gruppo::text, count(*)::int, count(s.cima_id)::int
    from public.cime c
    left join public.spunte s on s.cima_id = c.id and s.user_id = (select id from u)
   group by c.gruppo
   order by c.gruppo;
$$;

grant execute on function public.catene_di(text) to anon, authenticated;

-- controllo 1: deve restituire la riga di Ilaria
select * from public.cerca_utenti('ilaria');

-- controllo 2: i profili pubblici
select nome, soprannome, regione, pubblico from public.profili order by nome;


-- 4) la preferenza dell'utente sulle cime in riserva integrale
create or replace function public.mostra_vietate_di(soprannome_utente text)
returns boolean
language sql
security definer
set search_path = public
as $$
  select coalesce(
    (select p.mostra_vietate from public.profili p
      where pubblico = true and lower(p.soprannome) = lower(soprannome_utente) limit 1),
    true);
$$;

grant execute on function public.mostra_vietate_di(text) to anon, authenticated;

-- controllo: mostra la preferenza dei profili pubblici
select nome, soprannome, pubblico, mostra_vietate from public.profili order by nome;
