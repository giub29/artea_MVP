import { createClient } from "npm:@supabase/supabase-js@2";

Deno.serve(async (req) => {
  try {
    // 1. Verifica del metodo HTTP
    if (req.method !== "POST") {
      return Response.json(
        { error: "Metodo non consentito" },
        { status: 405 }
      );
    }

    // 2. Recupero dei dati della richiesta
    const {
      title,
      artist,
      year,
      art_movement,
      image_path,
      historical_info,
      curator_pin
    } = await req.json();

    // 3. Recupero del PIN dai Secrets
    const expectedPin = Deno.env.get("CURATOR_PIN");

    if (!expectedPin) {
      return Response.json(
        { error: "Configurazione del curatore mancante" },
        { status: 500 }
      );
    }

    // 4. Verifica del PIN del curatore
    if (
      typeof curator_pin !== "string" ||
      curator_pin !== expectedPin
    ) {
      return Response.json(
        { error: "Accesso non autorizzato" },
        { status: 401 }
      );
    }

    // 5. Validazione dei dati
    const fields = {
      title,
      artist,
      year,
      art_movement,
      image_path,
      historical_info
    };

    for (const [field, value] of Object.entries(fields)) {
      if (
        typeof value !== "string" ||
        value.trim().length === 0 ||
        value.length > 5000
      ) {
        return Response.json(
          { error: `Campo ${field} non valido` },
          { status: 400 }
        );
      }
    }

    // 6. Connessione al database Supabase
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!
    );

    // 7. Inserimento della nuova opera
    const { data, error } = await supabase
      .from("artworks")
      .insert({
        title: title.trim(),
        artist: artist.trim(),
        year: year.trim(),
        art_movement: art_movement.trim(),
        image_path: image_path.trim(),
        historical_info: historical_info.trim(),
        description: null
      })
      .select()
      .single();

    if (error) {
      console.error(error);

      return Response.json(
        { error: "Errore durante l'inserimento dell'opera" },
        { status: 500 }
      );
    }

    // 8. Conferma dell'inserimento
    return Response.json(
      {
        success: true,
        message: "Opera inserita correttamente",
        artwork: data
      },
      { status: 201 }
    );

  } catch (error) {
    if (error instanceof SyntaxError) {
      return Response.json(
        { error: "Richiesta JSON non valida" },
        { status: 400 }
      );
    }

    console.error(error);

    return Response.json(
      { error: "Errore interno del server" },
      { status: 500 }
    );
  }
});