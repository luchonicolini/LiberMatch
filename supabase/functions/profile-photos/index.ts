import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "jsr:@supabase/supabase-js@2";

const MAX_FILE_BYTES = 5 * 1024 * 1024; // 5 MB
const SIGNED_URL_TTL_SECONDS = 900; // 15 minutes
const BUCKET_ID = "profile-photos";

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

function isAtLeast18Argentina(birthDateIso: string | null | undefined): boolean {
  if (!birthDateIso) return false;
  const parts = birthDateIso.split("-").map((n) => Number.parseInt(n, 10));
  if (parts.length !== 3 || parts.some((n) => Number.isNaN(n))) return false;
  const [bYear, bMonth, bDay] = parts;

  // Current date in America/Argentina/Buenos_Aires (UTC-3, no DST).
  const nowUtcMs = Date.now();
  const argDate = new Date(nowUtcMs - 3 * 60 * 60 * 1000);
  const cYear = argDate.getUTCFullYear();
  const cMonth = argDate.getUTCMonth() + 1;
  const cDay = argDate.getUTCDate();

  let age = cYear - bYear;
  if (cMonth < bMonth || (cMonth === bMonth && cDay < bDay)) {
    age -= 1;
  }
  return age >= 18;
}

function detectFormat(
  bytes: Uint8Array,
): { mime: string; ext: string } | null {
  if (bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return { mime: "image/jpeg", ext: "jpg" };
  }
  if (
    bytes.length >= 8 &&
    bytes[0] === 0x89 &&
    bytes[1] === 0x50 &&
    bytes[2] === 0x4e &&
    bytes[3] === 0x47 &&
    bytes[4] === 0x0d &&
    bytes[5] === 0x0a &&
    bytes[6] === 0x1a &&
    bytes[7] === 0x0a
  ) {
    return { mime: "image/png", ext: "png" };
  }
  if (
    bytes.length >= 12 &&
    bytes[0] === 0x52 &&
    bytes[1] === 0x49 &&
    bytes[2] === 0x46 &&
    bytes[3] === 0x46 &&
    bytes[8] === 0x57 &&
    bytes[9] === 0x45 &&
    bytes[10] === 0x42 &&
    bytes[11] === 0x50
  ) {
    return { mime: "image/webp", ext: "webp" };
  }
  return null;
}

/**
 * Strips EXIF, GPS, XMP, and text metadata chunks from JPEG, PNG, and WebP
 * binaries before storing them in Supabase Storage (`docs/SECURITY.md`).
 */
function stripImageMetadata(bytes: Uint8Array, ext: string): Uint8Array {
  if (ext === "jpg") {
    return stripJpegMetadata(bytes);
  }
  if (ext === "png") {
    return stripPngMetadata(bytes);
  }
  if (ext === "webp") {
    return stripWebpMetadata(bytes);
  }
  return bytes;
}

function stripJpegMetadata(bytes: Uint8Array): Uint8Array {
  if (bytes.length < 4 || bytes[0] !== 0xff || bytes[1] !== 0xd8) return bytes;

  const chunks: Uint8Array[] = [bytes.subarray(0, 2)];
  let offset = 2;

  while (offset + 1 < bytes.length) {
    if (bytes[offset] !== 0xff) {
      // Malformed marker stream; copy remaining image data safely.
      chunks.push(bytes.subarray(offset));
      break;
    }

    // Skip padding 0xFF bytes.
    while (offset < bytes.length && bytes[offset] === 0xff) {
      offset += 1;
    }
    if (offset >= bytes.length) break;

    const marker = bytes[offset];
    offset += 1;

    // Standalone markers without length.
    if (marker === 0xd8 || marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
      chunks.push(new Uint8Array([0xff, marker]));
      continue;
    }
    // EOI
    if (marker === 0xd9) {
      chunks.push(new Uint8Array([0xff, 0xd9]));
      break;
    }
    // SOS: start of compressed scan data through end of file.
    if (marker === 0xda) {
      chunks.push(new Uint8Array([0xff, 0xda]));
      chunks.push(bytes.subarray(offset));
      break;
    }

    if (offset + 1 >= bytes.length) break;
    const segLength = (bytes[offset] << 8) | bytes[offset + 1];
    if (segLength < 2 || offset + segLength > bytes.length) {
      chunks.push(new Uint8Array([0xff, marker]));
      chunks.push(bytes.subarray(offset));
      break;
    }

    // Drop APP1..APP15 (0xE1..0xEF: EXIF, GPS, XMP, ICC/vendor tags) and COM (0xFE).
    const isMetadataSegment =
      (marker >= 0xe1 && marker <= 0xef) || marker === 0xfe;

    if (!isMetadataSegment) {
      chunks.push(new Uint8Array([0xff, marker]));
      chunks.push(bytes.subarray(offset, offset + segLength));
    }

    offset += segLength;
  }

  return concatChunks(chunks);
}

function stripPngMetadata(bytes: Uint8Array): Uint8Array {
  if (bytes.length < 8) return bytes;
  const droppedTypes = new Set(["eXIf", "tEXt", "zTXt", "iTXt", "tIME"]);
  const chunks: Uint8Array[] = [bytes.subarray(0, 8)];
  let offset = 8;

  while (offset + 8 <= bytes.length) {
    const view = new DataView(bytes.buffer, bytes.byteOffset + offset, 4);
    const dataLen = view.getUint32(0, false);
    const totalChunkLen = 12 + dataLen;
    if (offset + totalChunkLen > bytes.length) {
      chunks.push(bytes.subarray(offset));
      break;
    }

    const type = String.fromCharCode(
      bytes[offset + 4],
      bytes[offset + 5],
      bytes[offset + 6],
      bytes[offset + 7],
    );

    if (!droppedTypes.has(type)) {
      chunks.push(bytes.subarray(offset, offset + totalChunkLen));
    }

    offset += totalChunkLen;
    if (type === "IEND") break;
  }

  return concatChunks(chunks);
}

function stripWebpMetadata(bytes: Uint8Array): Uint8Array {
  if (bytes.length < 12) return bytes;
  const payloadChunks: Uint8Array[] = [bytes.subarray(8, 12)]; // "WEBP"
  let offset = 12;

  while (offset + 8 <= bytes.length) {
    const fourCC = String.fromCharCode(
      bytes[offset],
      bytes[offset + 1],
      bytes[offset + 2],
      bytes[offset + 3],
    );
    const view = new DataView(bytes.buffer, bytes.byteOffset + offset + 4, 4);
    const chunkSize = view.getUint32(0, true);
    const paddedSize = chunkSize + (chunkSize % 2);
    const totalLen = 8 + paddedSize;

    if (offset + totalLen > bytes.length) {
      payloadChunks.push(bytes.subarray(offset));
      break;
    }

    if (fourCC !== "EXIF" && fourCC !== "XMP ") {
      payloadChunks.push(bytes.subarray(offset, offset + totalLen));
    }

    offset += totalLen;
  }

  const payload = concatChunks(payloadChunks);
  const riffHeader = new Uint8Array(8);
  riffHeader.set([0x52, 0x49, 0x46, 0x46], 0); // "RIFF"
  new DataView(riffHeader.buffer).setUint32(4, payload.length, true);

  return concatChunks([riffHeader, payload]);
}

function concatChunks(chunks: Uint8Array[]): Uint8Array {
  let total = 0;
  for (const c of chunks) total += c.length;
  const out = new Uint8Array(total);
  let pos = 0;
  for (const c of chunks) {
    out.set(c, pos);
    pos += c.length;
  }
  return out;
}

function decodeBase64(b64: string): Uint8Array {
  const normalized = b64.includes(",") ? b64.split(",")[1] : b64;
  const bin = atob(normalized);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) {
    bytes[i] = bin.charCodeAt(i);
  }
  return bytes;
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

  let payload: Record<string, unknown>;
  try {
    payload = await req.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON payload" }, 400);
  }

  const action = payload.action;

  // Check caller profile eligibility (18+).
  const { data: callerProfile } = await admin
    .from("profiles")
    .select("id, birth_date, is_onboarding_complete")
    .eq("id", callerId)
    .maybeSingle();

  if (!callerProfile || !isAtLeast18Argentina(callerProfile.birth_date)) {
    return jsonResponse(
      { error: "18+ verified profile is required before accessing photos." },
      403,
    );
  }

  if (action === "upload") {
    const position = Number(payload.position ?? 0);
    const base64Data = String(payload.base64Data ?? "");

    if (!Number.isInteger(position) || position < 0 || position > 5) {
      return jsonResponse({ error: "Invalid photo slot position (0..5)." }, 400);
    }
    if (!base64Data) {
      return jsonResponse({ error: "Missing image data." }, 400);
    }

    let rawBytes: Uint8Array;
    try {
      rawBytes = decodeBase64(base64Data);
    } catch {
      return jsonResponse({ error: "Malformed base64 image data." }, 400);
    }

    if (rawBytes.length === 0 || rawBytes.length > MAX_FILE_BYTES) {
      return jsonResponse({ error: "Image must be under 5 MB." }, 400);
    }

    const format = detectFormat(rawBytes);
    if (!format) {
      return jsonResponse(
        { error: "Unsupported image format. Allowed: JPEG, PNG, WebP." },
        400,
      );
    }

    const cleanedBytes = stripImageMetadata(rawBytes, format.ext);
    const storagePath = `${callerId}/${crypto.randomUUID()}.${format.ext}`;

    // Check if slot already has a photo so we delete the old object after replacing.
    const { data: existingPhoto } = await admin
      .from("profile_photos")
      .select("id, storage_path")
      .eq("user_id", callerId)
      .eq("position", position)
      .maybeSingle();

    const { error: uploadErr } = await admin.storage
      .from(BUCKET_ID)
      .upload(storagePath, cleanedBytes, {
        contentType: format.mime,
        upsert: false,
      });

    if (uploadErr) {
      return jsonResponse({ error: "Failed to store photo." }, 500);
    }

    const { data: savedRow, error: dbErr } = await admin
      .from("profile_photos")
      .upsert(
        {
          user_id: callerId,
          storage_path: storagePath,
          position,
          moderation_status: "pending_review",
        },
        { onConflict: "user_id,position" },
      )
      .select("id, position, moderation_status, storage_path")
      .single();

    if (dbErr || !savedRow) {
      await admin.storage.from(BUCKET_ID).remove([storagePath]);
      return jsonResponse({ error: "Failed to register photo metadata." }, 500);
    }

    if (existingPhoto?.storage_path && existingPhoto.storage_path !== storagePath) {
      await admin.storage.from(BUCKET_ID).remove([existingPhoto.storage_path]);
    }

    const { data: signed } = await admin.storage
      .from(BUCKET_ID)
      .createSignedUrl(storagePath, SIGNED_URL_TTL_SECONDS);

    return jsonResponse({
      photo: {
        id: savedRow.id,
        position: savedRow.position,
        moderationStatus: savedRow.moderation_status,
        signedUrl: signed?.signedUrl ?? null,
      },
    });
  }

  if (action === "delete") {
    const photoId = String(payload.photoId ?? "").trim();
    if (!photoId) {
      return jsonResponse({ error: "Missing photoId." }, 400);
    }

    const { data: photo } = await admin
      .from("profile_photos")
      .select("id, user_id, storage_path")
      .eq("id", photoId)
      .eq("user_id", callerId)
      .maybeSingle();

    if (!photo) {
      return jsonResponse({ error: "Photo not found." }, 404);
    }

    await admin.storage.from(BUCKET_ID).remove([photo.storage_path]);
    await admin.from("profile_photos").delete().eq("id", photo.id);

    return jsonResponse({ deleted: true, id: photo.id });
  }

  if (action === "signed_urls") {
    const rawIds = Array.isArray(payload.userIds) ? payload.userIds : [];
    const requestedIds = Array.from(
      new Set(
        rawIds
          .filter((v): v is string => typeof v === "string" && v.trim().length > 0)
          .slice(0, 40),
      ),
    );

    if (requestedIds.length === 0) {
      return jsonResponse({ photosByUser: {} });
    }

    const otherIds = requestedIds.filter((id) => id !== callerId);
    const allowedOtherIds = new Set<string>();

    if (otherIds.length > 0 && callerProfile.is_onboarding_complete === true) {
      // Check blocks in either direction.
      const { data: blocks } = await admin
        .from("blocks")
        .select("blocker_id, blocked_id")
        .or(`blocker_id.eq.${callerId},blocked_id.eq.${callerId}`);

      const blockedSet = new Set<string>();
      for (const b of blocks ?? []) {
        if (b.blocker_id === callerId) blockedSet.add(b.blocked_id);
        if (b.blocked_id === callerId) blockedSet.add(b.blocker_id);
      }

      // Check active matches so matched partners remain visible even if discovery is paused.
      const { data: matches } = await admin
        .from("matches")
        .select("user_a, user_b")
        .or(`user_a.eq.${callerId},user_b.eq.${callerId}`);

      const matchedPartners = new Set<string>();
      for (const m of matches ?? []) {
        matchedPartners.add(m.user_a === callerId ? m.user_b : m.user_a);
      }

      const candidateIds = otherIds.filter((id) => !blockedSet.has(id));
      if (candidateIds.length > 0) {
        const { data: targetProfiles } = await admin
          .from("profiles")
          .select("id, birth_date, is_onboarding_complete, is_discovery_enabled")
          .in("id", candidateIds);

        for (const tp of targetProfiles ?? []) {
          const eligible =
            tp.is_onboarding_complete === true &&
            isAtLeast18Argentina(tp.birth_date) &&
            (tp.is_discovery_enabled === true || matchedPartners.has(tp.id));
          if (eligible) {
            allowedOtherIds.add(tp.id);
          }
        }
      }
    }

    const finalUserIds = [
      ...(requestedIds.includes(callerId) ? [callerId] : []),
      ...Array.from(allowedOtherIds),
    ];

    if (finalUserIds.length === 0) {
      return jsonResponse({ photosByUser: {} });
    }

    const { data: photoRows } = await admin
      .from("profile_photos")
      .select("id, user_id, storage_path, position, moderation_status")
      .in("user_id", finalUserIds)
      .order("position", { ascending: true });

    const visibleRows = (photoRows ?? []).filter((row) => {
      if (row.user_id === callerId) {
        return row.moderation_status !== "removed";
      }
      return (
        row.moderation_status === "approved" ||
        row.moderation_status === "pending_review"
      );
    });

    if (visibleRows.length === 0) {
      return jsonResponse({ photosByUser: {} });
    }

    const paths = visibleRows.map((r) => r.storage_path);
    const { data: signedList } = await admin.storage
      .from(BUCKET_ID)
      .createSignedUrls(paths, SIGNED_URL_TTL_SECONDS);

    const urlByPath = new Map<string, string>();
    for (const item of signedList ?? []) {
      if (item.path && item.signedUrl) {
        urlByPath.set(item.path, item.signedUrl);
      }
    }

    const photosByUser: Record<
      string,
      Array<{
        id: string;
        position: number;
        moderationStatus: string;
        signedUrl: string;
      }>
    > = {};

    for (const row of visibleRows) {
      const signedUrl = urlByPath.get(row.storage_path);
      if (!signedUrl) continue;
      if (!photosByUser[row.user_id]) {
        photosByUser[row.user_id] = [];
      }
      photosByUser[row.user_id].push({
        id: row.id,
        position: row.position,
        moderationStatus: row.moderation_status,
        signedUrl,
      });
    }

    return jsonResponse({ photosByUser });
  }

  return jsonResponse({ error: "Unsupported action." }, 400);
});
