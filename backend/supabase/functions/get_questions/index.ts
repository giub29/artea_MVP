import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (req.method !== "POST") {
    return new Response(
      JSON.stringify({ error: "Metodo non consentito" }),
      {
        status: 405,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      }
    );
  }

  try {
    // Lettura del PIN dalla richiesta
    const { curator_pin } = await req.json();

    // Recupero del PIN memorizzato nei Secrets
    const expectedPin = Deno.env.get("CURATOR_PIN");

    // Verifica della configurazione del server
    if (!expectedPin) {
      return Response.json(
        { error: "Configurazione del curatore mancante" },
        { status: 500, headers: corsHeaders }
      );
    }

    // Verifica del PIN del curatore
    if (
      typeof curator_pin !== "string" ||
      curator_pin !== expectedPin
    ) {
      return Response.json(
        { error: "Accesso non autorizzato" },
        { status: 401, headers: corsHeaders }
      );
    }
    // Connessione al database Supabase
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // Recupero delle domande e delle opere associate
    const { data, error } = await supabase
      .from("questions")
      .select(`
        id,
        artwork_id,
        question,
        answer,
        language,
        created_at,
        artworks (
          title,
          artist
        )
      `)
      .order("created_at", { ascending: false });

    if (error) {
      throw error;
    }

    // Restituzione delle domande
    return new Response(
      JSON.stringify({
        success: true,
        count: data.length,
        questions: data,
      }),
      {
        status: 200,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      }
    );

  } catch (error) {
    console.error(error);

    return new Response(
      JSON.stringify({
        success: false,
        error: "Errore durante il recupero delle domande",
      }),
      {
        status: 500,
        headers: {
          ...corsHeaders,
          "Content-Type": "application/json",
        },
      }
    );
  }
});