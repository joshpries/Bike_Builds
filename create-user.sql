-- Lets a person sign in. Run in Supabase: SQL Editor > New query > Run.
-- Step 1 (here): allow the email to read and write data.
insert into public.allowed_users (email) values ('davidjoelpries@gmail.com') on conflict do nothing;
-- Step 2 (dashboard, not SQL): Authentication > Users > Add user > Create new user,
-- enter the same email and a password, and tick "Auto Confirm User".
