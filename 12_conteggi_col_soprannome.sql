drop function if exists public.conteggi_cime(text);

create or replace function public.conteggi_cime(soprannome_utente text)
returns table (
  fatte integer, totali integer, mancanti integer,
  alpinistiche integer, vietate integer, invernali integer
)
language sql
security definer
set search_path = public
as $$
  with u as (
    select id from public.profili
     where pubblico = true and lower(soprannome) = lower(soprannome_utente)
     limit 1
  )
  select
    (select count(*) from public.spunte s, u where s.user_id = u.id)::int,
    (select count(*) from public.cime)::int,
    (select count(*) from public.cime c where c.sezione = 'normale'
       and not exists (select 1 from public.spunte s, u where s.user_id = u.id and s.cima_id = c.id))::int,
    (select count(*) from public.cime c where c.sezione = 'alpinistiche'
       and exists (select 1 from public.spunte s, u where s.user_id = u.id and s.cima_id = c.id))::int,
    (select count(*) from public.cime c where c.sezione = 'vietate'
       and exists (select 1 from public.spunte s, u where s.user_id = u.id and s.cima_id = c.id))::int,
    (select count(*) from public.spunte s, u where s.user_id = u.id and s.invernale)::int;
$$;

grant execute on function public.conteggi_cime(text) to anon, authenticated;
