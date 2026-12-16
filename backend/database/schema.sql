BEGIN;

CREATE TABLE public.artworks (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title TEXT NOT NULL,
    artist TEXT NOT NULL,
    year TEXT NOT NULL,
    art_movement TEXT NOT NULL,
    image_path TEXT NOT NULL,
    historical_info TEXT NOT NULL,
    description TEXT
);

ALTER TABLE public.artworks ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.questions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    artwork_id BIGINT NOT NULL
        REFERENCES public.artworks(id) ON DELETE CASCADE,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    language TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;

-- Permessi utenti pubblici
REVOKE ALL ON TABLE public.artworks FROM anon, authenticated;
REVOKE ALL ON TABLE public.questions FROM anon, authenticated;

GRANT SELECT ON TABLE public.artworks TO anon, authenticated;

CREATE POLICY "Allow public read access to artworks"
ON public.artworks
FOR SELECT
TO anon, authenticated
USING (true);

-- Backend permessi
GRANT SELECT, INSERT, UPDATE ON TABLE public.artworks TO service_role;
GRANT USAGE ON SEQUENCE public.artworks_id_seq TO service_role;

GRANT SELECT, INSERT ON TABLE public.questions TO service_role;
GRANT USAGE ON SEQUENCE public.questions_id_seq TO service_role;

COMMIT;