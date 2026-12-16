import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const MAX_FILE_SIZE = 5 * 1024 * 1024;

const ALLOWED_TYPES: Record<string, string> = {
  "image/jpeg": "jpg",
  "image/png": "png",
  "image/webp": "webp",
};

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

function jsonResponse(data: object, status: number) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

// Controlla la firma binaria dei formati supportati.
function isValidImage(bytes: Uint8Array, mimeType: string): boolean {
  if (mimeType === "image/jpeg") {
    return bytes.length >= 3 &&
      bytes[0] === 0xff &&
      bytes[1] === 0xd8 &&
      bytes[2] === 0xff;
  }

  if (mimeType === "image/png") {
    const signature = [137, 80, 78, 71, 13, 10, 26, 10];

    return bytes.length >= 8 &&
      signature.every((value, index) => bytes[index] === value);
  }

  if (mimeType === "image/webp") {
    return bytes.length >= 12 &&
      String.fromCharCode(...bytes.slice(0, 4)) === "RIFF" &&
      String.fromCharCode(...bytes.slice(8, 12)) === "WEBP";
  }

  return false;
}

Deno.serve(async (req) => {
  // Supporto alle richieste CORS.
  if (req.method === "OPTIONS") {
    return new Response(null, {
      status: 204,
      headers: corsHeaders,
    });
  }

  // Accetta soltanto richieste POST.
  if (req.method !== "POST") {
    return jsonResponse({
      success: false,
      error: "Metodo non consentito",
    }, 405);
  }

  try {
    // Recupera le variabili d'ambiente.
    const curatorPin = Deno.env.get("CURATOR_PIN");
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!curatorPin || !supabaseUrl || !serviceRoleKey) {
      return jsonResponse({
        success: false,
        error: "Configurazione del server non disponibile",
      }, 500);
    }

    // Legge il corpo della richiesta.
    let body;

    try {
      body = await req.json();
    } catch {
      return jsonResponse({
        success: false,
        error: "Corpo della richiesta non valido",
      }, 400);
    }

    if (!body || typeof body !== "object" || Array.isArray(body)) {
      return jsonResponse({
        success: false,
        error: "Corpo della richiesta non valido",
      }, 400);
    }

    const { curator_pin, image_base64, mime_type } = body;

    // Verifica il PIN del curatore.
    if (
      typeof curator_pin !== "string" ||
      curator_pin !== curatorPin
    ) {
      return jsonResponse({
        success: false,
        error: "PIN non corretto",
      }, 401);
    }

    // Verifica la presenza dell'immagine.
    if (
      typeof image_base64 !== "string" ||
      image_base64.trim().length === 0
    ) {
      return jsonResponse({
        success: false,
        error: "Immagine mancante",
      }, 400);
    }

    // Verifica il formato dell'immagine.
    if (
      typeof mime_type !== "string" ||
      !Object.hasOwn(ALLOWED_TYPES, mime_type)
    ) {
      return jsonResponse({
        success: false,
        error: "Formato non supportato. Usa JPEG, PNG o WebP",
      }, 400);
    }

    // Controllo preliminare della dimensione Base64.
    if (image_base64.length > 4 * Math.ceil(MAX_FILE_SIZE / 3)) {
      return jsonResponse({
        success: false,
        error: "L'immagine supera il limite di 5 MB",
      }, 413);
    }

    // Decodifica l'immagine Base64.
    let imageBytes: Uint8Array;

    try {
      imageBytes = Uint8Array.from(
        atob(image_base64),
        (character) => character.charCodeAt(0),
      );
    } catch {
      return jsonResponse({
        success: false,
        error: "Codifica dell'immagine non valida",
      }, 400);
    }

    // Verifica la dimensione effettiva.
    if (imageBytes.length === 0) {
      return jsonResponse({
        success: false,
        error: "L'immagine è vuota",
      }, 400);
    }

    if (imageBytes.length > MAX_FILE_SIZE) {
      return jsonResponse({
        success: false,
        error: "L'immagine supera il limite di 5 MB",
      }, 413);
    }

    // Verifica la firma binaria del file.
    if (!isValidImage(imageBytes, mime_type)) {
      return jsonResponse({
        success: false,
        error: "Il contenuto del file non corrisponde al formato indicato",
      }, 400);
    }

    // Crea il client Supabase con privilegi lato server.
    const supabase = createClient(
      supabaseUrl,
      serviceRoleKey,
    );

    // Genera un nome univoco per l'immagine.
    const extension = ALLOWED_TYPES[mime_type];
    const fileName = `${crypto.randomUUID()}.${extension}`;

    // Carica l'immagine nel bucket.
    const { error: uploadError } = await supabase.storage
      .from("artwork-images")
      .upload(fileName, imageBytes, {
        contentType: mime_type,
        cacheControl: "3600",
        upsert: false,
      });

    if (uploadError) {
      console.error("Errore Storage:", uploadError.message);

      return jsonResponse({
        success: false,
        error: "Errore durante il caricamento dell'immagine",
      }, 500);
    }

    // Recupera l'URL pubblico dell'immagine.
    const { data } = supabase.storage
      .from("artwork-images")
      .getPublicUrl(fileName);

    return jsonResponse({
      success: true,
      message: "Immagine caricata correttamente",
      image_path: data.publicUrl,
      storage_path: fileName,
    }, 201);

  } catch (error) {
    console.error("Errore interno:", error);

    return jsonResponse({
      success: false,
      error: "Errore interno del server",
    }, 500);
  }
});