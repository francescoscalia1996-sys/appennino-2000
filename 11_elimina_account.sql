-- ============================================================================
--  Appennino 2000 — cancellare il proprio account
--  Questa funzione permette a un utente di eliminare definitivamente il
--  proprio accesso. Una pagina web non ha i permessi per farlo, quindi la
--  funzione gira con i privilegi necessari ma cancella SOLO chi la chiama.
--  Da incollare nel SQL Editor di Supabase e premere RUN una volta sola.
-- ============================================================================

create or replace function public.elimina_mio_account()
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  mio_id uuid;
begin
  mio_id := auth.uid();

  if mio_id is null then
    raise exception 'Nessun utente collegato';
  end if;

  -- i dati dell'app (le spunte e il profilo)
  delete from public.spunte  where user_id = mio_id;
  delete from public.profili where id = mio_id;

  -- l'accesso vero e proprio
  delete from auth.users where id = mio_id;
end;
$$;

-- solo chi e' collegato puo' chiamarla
revoke all on function public.elimina_mio_account() from public, anon;
grant execute on function public.elimina_mio_account() to authenticated;

-- controllo: la funzione deve esistere
select proname from pg_proc where proname = 'elimina_mio_account';
