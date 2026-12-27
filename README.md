# Mike's Plumbing - Demo Website

Simple setup. Three parts: database, server functions, website.

## Files
- `supabase/schema.sql` - tables, security rules, photo storage (run 1st)
- `supabase/seed.sql` - Mike's details (placeholders) and 5 fictional sample requests (run 2nd)
- `supabase/make-admin.sql` - makes Mike an admin (run 3rd, after creating his login)
- `supabase/functions/chat/index.ts` - AI assistant with emergency check
- `supabase/functions/submit-request/index.ts` - saves requests and emails Mike
- `lovable-prompt.md` - the prompt that builds the website in Lovable

## Setup

1. **Supabase**: create a project at supabase.com.
2. **Database**: SQL Editor > New query > paste `schema.sql` > Run. Then repeat with `seed.sql`.
3. **Mike's login**: Authentication > Users > Add user. Use mackjackus@gmail.com and a strong password. Then in SQL Editor run `make-admin.sql`. It should show one row with Mike's email. If it shows nothing, the user doesn't exist yet, so create it first.
4. **Turn off public sign-up**: Authentication > Sign In / Providers (or Settings). Switch off new sign-ups.
5. **Secrets**: Edge Functions > Secrets. Add:
   - `ANTHROPIC_API_KEY`
   - `EMAIL_API_KEY` (from Resend)
   - `NOTIFY_EMAIL` = mackjackus@gmail.com
   - `EMERGENCY_NUMBER` = leave as TO CONFIRM until Mike confirms
   - `EMAIL_FROM` (optional, your verified sender)
6. **Functions**: Edge Functions > Create function. Name one `chat` and paste its file. Name the other `submit-request` and paste its file. Deploy both.
7. **GitHub**: create a repository, upload this whole folder, and commit. Never upload a file that contains keys.
8. **Website**: in Lovable, create a project, connect it to Supabase, and paste `lovable-prompt.md`. Lovable can sync to your GitHub repo. To host on Vercel instead, import the same GitHub repo into Vercel and deploy. Vercel hosts only the website. The database and functions stay on Supabase.

## Test before showing clients
- A submitted request appears in the admin requests table.
- An email arrives at mackjackus@gmail.com (check spam).
- The chat answers a dripping tap with general information.
- "gas smell" and "sparks from the outlet" get the emergency message.
- The form won't submit without the consent tick.

## Before production
- Replace every TO CONFIRM item with Mike's real details.
- Get the privacy notice and terms written.
- Have Mike review the AI answers.
- Delete the sample requests: `delete from public.requests where name like 'Test Customer%';`
