-- Gives every person their own separate builds, components and photos.
-- Run ONCE in Supabase: SQL Editor > New query > paste all > Run.
-- Before running: (1) create David under Authentication > Users (Auto Confirm User ticked)
--                 (2) check both emails below.
-- Your existing data stays yours, and a copy of it is made for David.

-- Fix the membership check (it must read the "email" claim of the login token).
create or replace function public.is_member()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.allowed_users a
    where lower(a.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

-- 1. Add an owner to every row. Existing rows become yours.
alter table public.docs add column if not exists owner uuid references auth.users(id) on delete cascade;
update public.docs set owner = (select id from auth.users where lower(email) = lower('joshpries@gmail.com')) where owner is null;   -- YOUR email

do $$ begin
  if exists (select 1 from public.docs where owner is null) then
    raise exception 'Some rows have no owner. Check that your email above matches your Supabase login, then run again.';
  end if;
end $$;

alter table public.docs alter column owner set not null;
alter table public.docs alter column owner set default auth.uid();
alter table public.docs drop constraint if exists docs_pkey;
alter table public.docs add primary key (owner, kind, id);

-- 2. Each person can only see and change their own rows.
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

-- 3. Give David a starting copy of your data (safe to run again; it never overwrites his edits).
insert into public.allowed_users (email) values ('davidjoelpries@gmail.com') on conflict do nothing;
insert into public.docs (owner, kind, id, data)
select d.id, x.kind, x.id, x.data
from auth.users d
join auth.users me on lower(me.email) = lower('joshpries@gmail.com')                                   -- YOUR email
join public.docs x on x.owner = me.id
where lower(d.email) = lower('davidjoelpries@gmail.com')
on conflict (owner, kind, id) do nothing;

-- Check: this should list one row per person with their counts.
select u.email, count(*) as docs from public.docs x join auth.users u on u.id = x.owner group by u.email;
