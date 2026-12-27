# Lovable prompt (paste into Lovable, after Supabase is set up and connected)

Build a responsive, accessible website for "Mike's Plumbing" using React and Supabase.
Show a banner at the top: "DEMO - sample data" (I will remove it before production).

PUBLIC PAGE (/)
- Header with business name and intro, from the "tenants" table where id = 'plumbing'.
- "Our services" cards from the services list in that row.
- "Recent work" gallery from the "gallery" table (location, caption), images from the "gallery" storage bucket. Show "Photos coming soon" if empty.
- "Request service" form: name, phone, email, address, service (dropdown from the tenant's services), urgency (routine, urgent, emergency), description (max 2000), and a required checkbox: "I agree that Mike's Plumbing may contact me about this request."
  On submit, call the Supabase Edge Function "submit-request" with the form data and tenant_id "plumbing". Show the success or error message from the response.
- "Ask our assistant" chat. Call the Edge Function "chat" with tenant_id "plumbing" and the last 10 messages. Show each reply. Keep the conversation in component state only.
- Footer links to /privacy and /terms.

/privacy and /terms
- Placeholder pages with the headings and the text "[TO CONFIRM: privacy notice]" and "[TO CONFIRM: terms of service]". Do not write legal wording.

/admin
- Email and password login with Supabase Auth. There is no sign-up page.
- After login, a Requests table: date, urgency, service, name, phone, email, address, description, and a status dropdown (new, contacted, booked, closed). Changing the dropdown updates the row.
- Gallery section: upload a JPG, PNG or WebP under 5 MB to the "gallery" bucket, choose location (Calgary, Alberta, Other) and caption, then insert a row in the "gallery" table with the file path. Allow delete.
- Log out button.

RULES
- Never put any API key in front-end code. Only call Edge Functions and Supabase with the public anon key.
- Labels on every input, visible keyboard focus, sufficient colour contrast.
- Mobile-first layout.
- Clear loading and error messages everywhere.
