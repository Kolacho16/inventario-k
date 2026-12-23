-- Inventario K: almacenamiento aislado por cuenta
create table if not exists public.ik_data (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{"clients":[],"products":[],"cart":[],"selected":null,"sales":[],"payments":[]}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.ik_data enable row level security;

drop policy if exists "Cada cuenta lee sus datos" on public.ik_data;
create policy "Cada cuenta lee sus datos"
  on public.ik_data for select
  to authenticated
  using (auth.uid() = owner_id);

drop policy if exists "Cada cuenta crea sus datos" on public.ik_data;
create policy "Cada cuenta crea sus datos"
  on public.ik_data for insert
  to authenticated
  with check (auth.uid() = owner_id);

drop policy if exists "Cada cuenta actualiza sus datos" on public.ik_data;
create policy "Cada cuenta actualiza sus datos"
  on public.ik_data for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

-- No se habilita acceso anonimo ni permisos para otras cuentas.
grant select, insert, update on public.ik_data to authenticated;
revoke all on public.ik_data from anon;
