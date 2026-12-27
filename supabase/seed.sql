-- STEP 2: Run this file in Supabase > SQL Editor > New query > Run
-- Adds Mike's business details (placeholders to confirm) and five FICTIONAL sample requests.

insert into public.tenants (id, name, intro, phone, email, hours, licence_note, services)
values (
  'plumbing',
  'Mike''s Plumbing',
  'Plumbing service in [SERVICE AREA TO CONFIRM]. Tell us what is happening and we will get back to you.',
  '[PHONE TO CONFIRM]',
  '[EMAIL TO CONFIRM]',
  '[HOURS TO CONFIRM]',
  '[TO CONFIRM: wording of the Alberta licence statement]',
  '[
    {"id":"leaks-drains","name":"Leaks and drains","description":"[TO CONFIRM] Leaks, clogs and slow drains."},
    {"id":"fixtures","name":"Taps and toilets","description":"[TO CONFIRM] Dripping taps, running toilets and fixture repairs."},
    {"id":"water-heater","name":"Water heaters","description":"[TO CONFIRM] Water heater repair and service."}
  ]'::jsonb
)
on conflict (id) do nothing;

insert into public.requests (tenant_id, name, phone, email, address, service, urgency, description, status, consent, created_at) values
('plumbing','Test Customer One','403-555-0101','customer1@example.com','1200 Sample Road SW, Calgary, AB','leaks-drains','urgent','Kitchen sink drain is backing up slowly.','new', true, now() - interval '4 days'),
('plumbing','Test Customer Two','403-555-0102','customer2@example.com','45 Example Crescent NW, Calgary, AB','fixtures','routine','Bathroom tap drips constantly. Would like a quote.','contacted', true, now() - interval '3 days'),
('plumbing','Test Customer Three','403-555-0103','customer3@example.com','880 Demo Avenue NE, Calgary, AB','water-heater','emergency','Water heater is leaking onto the basement floor.','new', true, now() - interval '2 days'),
('plumbing','Test Customer Four','403-555-0104','customer4@example.com','15 Placeholder Way, Red Deer, AB','fixtures','routine','Toilet runs after flushing. Can you book a visit?','booked', true, now() - interval '1 day'),
('plumbing','Test Customer Five','403-555-0105','customer5@example.com','300 Fictional Drive SE, Calgary, AB','leaks-drains','urgent','Outdoor hose tap is leaking at the joint.','closed', true, now());
