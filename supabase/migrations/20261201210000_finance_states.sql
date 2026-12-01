-- Mamamía con cuentas: una fila por persona con todo su estado (el mismo JSON que
-- antes vivía en localStorage). Cada quien solo puede leer y escribir su fila.
-- Para deshacer: supabase/rollback/20261201210000_finance_states.down.sql

create table public.finance_states (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  data       jsonb not null,
  version    bigint not null default 1,
  updated_at timestamptz not null default now(),
  constraint finance_states_version_positive check (version > 0),
  constraint finance_states_data_is_object check (jsonb_typeof(data) = 'object'),
  -- Tope generoso (años de movimientos ocupan unos cientos de KB) para que nadie
  -- use la tabla como disco duro.
  constraint finance_states_data_size check (pg_column_size(data) < 5 * 1024 * 1024)
);

comment on table public.finance_states is
  'Estado completo de Mamamía por persona. version sube en cada guardado para detectar choques entre dispositivos.';

alter table public.finance_states enable row level security;

create policy "Leer solo mi estado"
  on public.finance_states for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "Crear solo mi estado"
  on public.finance_states for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy "Actualizar solo mi estado"
  on public.finance_states for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Sin política de borrado: la fila solo desaparece si se borra la cuenta (cascada).
revoke all on public.finance_states from anon, authenticated;
grant select, insert, update on public.finance_states to authenticated;

-- Guardado con control de versión. El cliente manda la versión sobre la que hizo
-- sus cambios; si en la nube ya hay otra (otro dispositivo guardó antes), no pisa
-- nada y devuelve la versión actual para que la app avise.
--   p_base_version = 0  → primera vez: crea la fila.
--   p_base_version = n  → actualiza solo si la fila sigue en la versión n.
-- Devuelve {saved, version, updated_at}.
create or replace function public.save_finance_state(p_data jsonb, p_base_version bigint)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid     uuid := auth.uid();
  v_version bigint;
  v_updated timestamptz;
begin
  if v_uid is null then
    raise exception 'Sin sesión' using errcode = '42501';
  end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object' then
    raise exception 'Datos inválidos' using errcode = '22023';
  end if;

  if p_base_version = 0 then
    insert into public.finance_states (user_id, data, version)
    values (v_uid, p_data, 1)
    on conflict (user_id) do nothing
    returning version, updated_at into v_version, v_updated;
  else
    update public.finance_states as f
       set data = p_data, version = f.version + 1, updated_at = now()
     where f.user_id = v_uid and f.version = p_base_version
    returning f.version, f.updated_at into v_version, v_updated;
  end if;

  if v_version is not null then
    return jsonb_build_object('saved', true, 'version', v_version, 'updated_at', v_updated);
  end if;

  select f.version, f.updated_at into v_version, v_updated
    from public.finance_states as f
   where f.user_id = v_uid;

  return jsonb_build_object('saved', false, 'version', v_version, 'updated_at', v_updated);
end;
$$;

revoke all on function public.save_finance_state(jsonb, bigint) from public, anon;
grant execute on function public.save_finance_state(jsonb, bigint) to authenticated;
