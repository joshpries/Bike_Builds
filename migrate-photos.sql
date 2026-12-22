-- Run once in Supabase (SQL Editor > New query > Run) if you set up the database before build photos existed.
alter table public.docs drop constraint if exists docs_kind_check;
alter table public.docs add constraint docs_kind_check check (kind in ('builds','components','photos'));
