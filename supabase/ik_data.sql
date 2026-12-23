-- Inventario K: almacenamiento aislado por cuenta
-- Ejecutar una sola vez en Supabase > SQL Editor.

create table if not exists public.ik_data (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.ik_data enable row level security;

drop policy if exists "ik_data_select_own" on public.ik_data;
create policy "ik_data_select_own"
on public.ik_data for select
to authenticated
using (auth.uid() = owner_id);

drop policy if exists "ik_data_insert_own" on public.ik_data;
create policy "ik_data_insert_own"
on public.ik_data for insert
to authenticated
with check (auth.uid() = owner_id);

drop policy if exists "ik_data_update_own" on public.ik_data;
create policy "ik_data_update_own"
on public.ik_data for update
to authenticated
using (auth.uid() = owner_id)
with check (auth.uid() = owner_id);

grant select, insert, update on public.ik_data to authenticated;
