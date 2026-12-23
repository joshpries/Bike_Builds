-- Bike Builds: run this once in Supabase (SQL Editor > New query > Run).

-- Every person has their own separate set of builds, components and photos (owner = their login).
create table if not exists public.docs (
  owner      uuid not null default auth.uid() references auth.users(id) on delete cascade,
  kind       text not null check (kind in ('builds','components','photos')),
  id         text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (owner, kind, id)
);

-- Only emails listed here can read or write anything.
create table if not exists public.allowed_users (
  email text primary key
);

grant usage on schema public to authenticated;
grant select, insert, update, delete on public.docs to authenticated;

alter table public.docs enable row level security;
alter table public.allowed_users enable row level security;  -- no policies: the browser can never read this table

create or replace function public.is_member()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.allowed_users a
    where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
revoke all on function public.is_member() from public, anon;
grant execute on function public.is_member() to authenticated;

drop policy if exists "members read"   on public.docs;
drop policy if exists "members insert" on public.docs;
drop policy if exists "members update" on public.docs;
drop policy if exists "members delete" on public.docs;
drop policy if exists "own read" on public.docs;
drop policy if exists "own insert" on public.docs;
drop policy if exists "own update" on public.docs;
drop policy if exists "own delete" on public.docs;
create policy "own read"   on public.docs for select to authenticated using (public.is_member() and owner = auth.uid());
create policy "own insert" on public.docs for insert to authenticated with check (public.is_member() and owner = auth.uid());
create policy "own update" on public.docs for update to authenticated using (public.is_member() and owner = auth.uid()) with check (public.is_member() and owner = auth.uid());
create policy "own delete" on public.docs for delete to authenticated using (public.is_member() and owner = auth.uid());

-- Live updates between open tabs and people.
alter publication supabase_realtime add table public.docs;

-- If you already ran an earlier version of this file, run just these two lines:
--   grant usage on schema public to authenticated;
--   grant select, insert, update, delete on public.docs to authenticated;

-- Add yourself (and anyone else) here, using the same email as their login:
-- insert into public.allowed_users (email) values ('you@example.com'), ('teammate@example.com');
