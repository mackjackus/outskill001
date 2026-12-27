// Supabase Edge Function: saves a request and emails Mike.
// Deploy name: submit-request
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "content-type, authorization, apikey",
};
const hits = new Map<string, number[]>(); // 10 requests per 15 min per visitor (demo level)

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  const json = (body: unknown, status = 200) =>
    new Response(JSON.stringify(body), { status, headers: { ...cors, "content-type": "application/json" } });

  const ip = req.headers.get("x-forwarded-for") ?? "unknown";
  const now = Date.now();
  const recent = (hits.get(ip) ?? []).filter((t) => now - t < 15 * 60 * 1000);
  if (recent.length >= 10) return json({ error: "Too many requests. Please try again later." }, 429);
  recent.push(now);
  hits.set(ip, recent);

  const b = await req.json();
  if (b.consent !== true) return json({ error: "Please tick the consent box." }, 400);

  const clean = (v: unknown, max: number) => String(v ?? "").trim().slice(0, max);
  const urgency = ["routine", "urgent", "emergency"].includes(b.urgency) ? b.urgency : "routine";
  const row = {
    tenant_id: clean(b.tenant_id, 50),
    name: clean(b.name, 100),
    phone: clean(b.phone, 30),
    email: clean(b.email, 120),
    address: clean(b.address, 200),
    service: clean(b.service, 50),
    urgency,
    description: clean(b.description, 2000),
    consent: true,
  };
  if (!row.name || !row.phone || !row.email || !row.address || !row.description) {
    return json({ error: "Please fill in all required fields." }, 400);
  }
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(row.email)) {
    return json({ error: "Please check the email address." }, 400);
  }

  const supabase = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const { data: t } = await supabase.from("tenants").select("name, services").eq("id", row.tenant_id).single();
  if (!t) return json({ error: "Unknown business" }, 400);
  if (!(t.services as { id: string }[]).some((s) => s.id === row.service)) {
    return json({ error: "Please choose a service." }, 400);
  }

  const { data: saved, error } = await supabase.from("requests").insert(row).select().single();
  if (error) return json({ error: "Could not save your request. Please try again." }, 500);

  // Email Mike. Does not block the customer's response.
  fetch("https://api.resend.com/emails", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      authorization: `Bearer ${Deno.env.get("EMAIL_API_KEY")}`,
    },
    body: JSON.stringify({
      from: Deno.env.get("EMAIL_FROM") ?? "Requests <onboarding@resend.dev>",
      to: [Deno.env.get("NOTIFY_EMAIL")],
      reply_to: row.email,
      subject: `[${urgency.toUpperCase()}] New ${t.name} request: ${row.service}`,
      text: `New request for ${t.name}
Urgency: ${urgency}
Service: ${row.service}
Name: ${row.name}
Phone: ${row.phone}
Email: ${row.email}
Address: ${row.address}

Description:
${row.description}`,
    }),
  }).catch((e) => console.error("Email failed", e));

  return json({ ok: true, id: saved.id }, 201);
});
