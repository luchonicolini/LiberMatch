import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const BUCKETS = ["profile-photos", "verification-selfies"];

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return jsonResponse({ error: "Method not allowed" }, 405);
  }

  const authHeader = req.headers.get("Authorization") ?? "";
  const token = authHeader.replace(/^Bearer\s+/i, "").trim();
  if (!token) {
    return jsonResponse({ error: "Missing Authorization token" }, 401);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  if (!supabaseUrl || !serviceRoleKey) {
    return jsonResponse({ error: "Server configuration missing" }, 500);
  }

  const admin = createClient(supabaseUrl, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: userData, error: userErr } = await admin.auth.getUser(token);
  if (userErr || !userData.user) {
    return jsonResponse({ error: "Invalid or expired session" }, 401);
  }

  const callerId = userData.user.id;

  // 1. Delete private media objects owned by the user across private buckets.
  for (const bucket of BUCKETS) {
    const { data: objects } = await admin.storage
      .from(bucket)
      .list(callerId, { limit: 100 });

    if (objects && objects.length > 0) {
      const paths = objects
        .filter((obj) => obj.name && obj.name.length > 0)
        .map((obj) => `${callerId}/${obj.name}`);
      if (paths.length > 0) {
        await admin.storage.from(bucket).remove(paths);
      }
    }
  }

  // 2. Delete the auth.users account; ON DELETE CASCADE removes profiles,
  // political affinity, profile_photos, swipes, matches, messages, and blocks.
  const { error: deleteErr } = await admin.auth.admin.deleteUser(callerId);
  if (deleteErr) {
    return jsonResponse(
      { error: "Failed to delete user account." },
      500,
    );
  }

  return jsonResponse({ deleted: true });
});
