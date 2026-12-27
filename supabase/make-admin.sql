-- STEP 3: Run AFTER creating Mike's user in Supabase > Authentication > Users.
-- Replace the email below only if Mike's login uses a different one.

insert into public.admins (user_id)
select id from auth.users where email = 'mackjackus@gmail.com'
on conflict (user_id) do nothing;

-- Check: this should show one row with Mike's email.
select u.email from public.admins a join auth.users u on u.id = a.user_id;
