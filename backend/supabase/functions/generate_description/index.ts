
import { createClient } from "npm:@supabase/supabase-js@2";

Deno.serve(async (req) => {
  try {
    // 1. Ricezione dell'identificativo dell'opera
    const { artwork_id, curator_pin } = await req.json();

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

    if (!Number.isInteger(artwork_id) || artwork_id <= 0) {
      return Response.json(
        { error: "artwork_id non valido" },
        { status: 400 }
      );
    }

    // 2. Connessione al database Supabase
    const supabase = createClient(
      Deno.env.get("SUPABASE_URL")!,
      Deno.env.get("SUPABASE_ANON_KEY")!
    );

    // 3. Recupero delle informazioni dell'opera
    const { data: artwork, error } = await supabase
      .from("artworks")
      .select("title, artist, year, art_movement, historical_info")
      .eq("id", artwork_id)
      .single();

    if (error || !artwork) {
      return Response.json(
        { error: "Opera non trovata o non accessibile" },
        { status: 404 }
      );
    }

    // 4. Costruzione del prompt
    const prompt = `
Sei un assistente museale di Artèa.

Genera una descrizione dell'opera destinata ai visitatori
di un museo.

Titolo: ${artwork.title}
Artista: ${artwork.artist}
Anno: ${artwork.year}
Movimento artistico: ${artwork.art_movement}
Informazioni storiche: ${artwork.historical_info}

Regole:
- Scrivi in italiano.
- Utilizza un linguaggio chiaro e coinvolgente.
- Produci una descrizione di circa 100 parole.
- Utilizza esclusivamente le informazioni fornite.
- Non inventare dettagli storici o visivi.
- Restituisci soltanto la descrizione, senza titoli
  o formattazione Markdown.
`;

    // 5. Recupero della chiave API Gemini
    const apiKey = Deno.env.get("GEMINI_API_KEY");

    if (!apiKey) {
      return Response.json(
        { error: "Chiave API Gemini non configurata" },
        { status: 500 }
      );
    }

    // 6. Chiamata al modello Gemini
    const model = "gemini-3.5-flash-lite";

    const response = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "x-goog-api-key": apiKey
        },
        body: JSON.stringify({
          contents: [
            {
              parts: [{ text: prompt }]
            }
          ],
          generationConfig: {
            temperature: 0.3
          }
        })
      }
    );

    const result = await response.json();

    if (!response.ok) {
      console.error("Gemini status:", response.status);
      return Response.json(
        { error: "Errore nella comunicazione con Gemini" },
        { status: 502 }
      );
    }

    // 7. Estrazione della descrizione generata
    const description = result.candidates?.[0]?.content?.parts
      ?.filter((part: { thought?: boolean }) => !part.thought)
      .map((part: { text?: string }) => part.text ?? "")
      .join("")
      .trim();

    if (!description) {
      return Response.json(
        { error: "Nessuna descrizione generata" },
        { status: 502 }
      );
    }

    // 8. Restituzione della descrizione al curatore
    return Response.json({
      success: true,
      artwork_id: artwork_id,
      description: description
    });

  } catch (error) {
    console.error(error);

    return Response.json(
      { error: "Errore durante la generazione" },
      { status: 500 }
    );
  }
});
