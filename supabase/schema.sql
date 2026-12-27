-- STEP 1: Run this whole file in Supabase > SQL Editor > New query > Run

create table if not exists public.tenants (
  id text primary key,
  name text not null,
  intro text,
  phone text,
  email text,
  hours text,
  licence_note text,
  services jsonb not null default '[]'
);

create table if not exists public.requests (
  id uuid primary key default gen_random_uuid(),
  tenant_id text not null references public.tenants(id),
  name text not null,
  phone text not null,
  email text not null,
  address text not null,
  service text not null,
  urgency text not null check (urgency in ('routine','urgent','emergency')),
  description text not null,
  status text not null default 'new' check (status in ('new','contacted','booked','closed')),
  consent boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.gallery (
  id uuid primary key default gen_random_uuid(),
  tenant_id text not null references public.tenants(id),
  location text not null check (location in ('Calgary','Alberta','Other')),
  caption text,
  path text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);

alter table public.tenants enable row level security;
alter table public.requests enable row level security;
alter table public.gallery enable row level security;
alter table public.admins enable row level security;

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

drop policy if exists "public read tenants" on public.tenants;
drop policy if exists "public read gallery" on public.gallery;
drop policy if exists "admin all tenants" on public.tenants;
drop policy if exists "admin read requests" on public.requests;
drop policy if exists "admin update requests" on public.requests;
drop policy if exists "admin all gallery" on public.gallery;

create policy "public read tenants" on public.tenants for select using (true);
create policy "public read gallery" on public.gallery for select using (true);
create policy "admin all tenants" on public.tenants for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "admin read requests" on public.requests for select to authenticated
  using (public.is_admin());
create policy "admin update requests" on public.requests for update to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "admin all gallery" on public.gallery for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- Photo storage bucket
insert into storage.buckets (id, name, public) values ('gallery', 'gallery', true)
on conflict (id) do nothing;

drop policy if exists "public read gallery files" on storage.objects;
drop policy if exists "admin upload gallery files" on storage.objects;
drop policy if exists "admin delete gallery files" on storage.objects;
create policy "public read gallery files" on storage.objects for select
  using (bucket_id = 'gallery');
create policy "admin upload gallery files" on storage.objects for insert to authenticated
  with check (bucket_id = 'gallery' and public.is_admin());
create policy "admin delete gallery files" on storage.objects for delete to authenticated
  using (bucket_id = 'gallery' and public.is_admin());
