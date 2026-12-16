
import { createClient } from "npm:@supabase/supabase-js@2";

Deno.serve(async (req) => {
  try {
    const { artwork_id, description, curator_pin } = await req.json();

    // Recupero del PIN memorizzato nei Secrets
    const expectedPin = Deno.env.get("CURATOR_PIN");

    // Verifica della configurazione del server
    if (!expectedPin) {
      return Response.json(
        { error: "Configurazione del curatore mancante" },
        { status: 500 }
      );
    }

    // Verifica del PIN del curatore
    if (
      typeof curator_pin !== "string" ||
      curator_pin !== expectedPin
    ) {
      return Response.json(
        { error: "Accesso non autorizzato" },
        { status: 401 }
      );
    }

    // 2. Validazione dei dati
    if (!Number.isInteger(artwork_id) || artwork_id <= 0) {
      return Response.json(
        { error: "artwork_id non valido" },
        { status: 400 }
      );
    }

    if (typeof description !== "string" ||
        description.trim().length === 0 ||
        description.length > 5000) {
      return Response.json(
        { error: "Descrizione non valida" },
        { status: 400 }
      );
    }

    // 3. Connessione al database Supabase
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // 4. Aggiornamento della descrizione
    const { data, error } = await supabase
      .from("artworks")
      .update({
        description: description.trim()
      })
      .eq("id", artwork_id)
      .select("id, description")
      .maybeSingle();

    if (error) {
      console.error(error);

      return Response.json(
        { error: "Errore durante il salvataggio" },
        { status: 500 }
      );
    }

    if (!data) {
      return Response.json(
        { error: "Opera non trovata" },
        { status: 404 }
      );
    }

    // 5. Conferma del salvataggio
    return Response.json({
      success: true,
      message: "Descrizione salvata correttamente",
      artwork_id: data.id,
      description: data.description
    });

  } catch (error) {
    console.error(error);

    return Response.json(
      { error: "Errore interno del server" },
      { status: 500 }
    );
  }
});
