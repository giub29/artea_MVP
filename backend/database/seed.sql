BEGIN;
SET LOCAL standard_conforming_strings = on;

INSERT INTO public.artworks
    (id, title, artist, year, art_movement, image_path, historical_info, description)
OVERRIDING SYSTEM VALUE
VALUES

-- OPERA 1: VASO PORTLAND
(
    1,
    'Vaso Portland',
    'Autore sconosciuto',
    'Circa 1-25 d.C.',
    'Arte romana',
    'assets/images/vaso_portland.jpeg',
    $info$
Il Vaso Portland è un manufatto romano in vetro
cammeo, realizzato a Roma tra il 1 e il 25 d.C.
Il suo autore è sconosciuto.

Presenta un corpo in vetro blu scuro con decorazioni
bianche in rilievo e due anse.
Misura 24,5 cm di altezza e raggiunge un diametro
massimo di 17,7 cm.

La tecnica di realizzazione prevedeva la sovrapposizione
di due strati di vetro mediante immersione e soffiatura.
Dopo il raffreddamento, lo strato bianco esterno veniva
inciso per ottenere le figure decorative.

Le scene raffigurate richiamano la mitologia classica,
con riferimenti all'amore e al matrimonio.
La presenza di una creatura marina suggerisce
un'ambientazione legata al mare.
L'identificazione precisa dei personaggi e il significato
complessivo delle scene rimangono oggetto di dibattito.

È stato ipotizzato che il vaso fosse destinato
a essere un dono nuziale.

Le circostanze esatte del ritrovamento non sono note.
La sua presenza è documentata nel 1601 nella collezione
del cardinale Francesco Maria del Monte.
Successivamente appartenne alla famiglia Barberini
e alla famiglia dei duchi di Portland.

Josiah Wedgwood contribuì alla sua notorietà
realizzandone diverse riproduzioni.

Il vaso fu depositato presso il British Museum
nel 1810 e acquistato dal museo nel 1945.
Oggi è conservato al British Museum di Londra.

Fonte: British Museum, scheda The Portland Vase,
numero di inventario 1945,0927.1,
pubblicata su Google Arts & Culture.
$info$,
    'Il Vaso Portland è un raffinato manufatto romano in vetro cammeo, realizzato a Roma tra il 1 e il 25 d.C. da un autore sconosciuto. Il corpo in vetro blu scuro presenta decorazioni bianche in rilievo, ottenute attraverso la sovrapposizione e l''incisione di due strati di vetro. Le scene raffigurate richiamano la mitologia classica, con riferimenti all''amore e al matrimonio, ma la loro interpretazione rimane oggetto di dibattito. Secondo alcune ipotesi, il vaso potrebbe essere stato un dono nuziale. Oggi è conservato presso il British Museum di Londra.'
),

-- OPERA 2: LA PRIMAVERA
(
    2,
    'La Primavera',
    'Sandro Botticelli',
    'Circa 1480',
    'Rinascimento',
    'assets/images/primavera.jpeg',
    'Dipinto realizzato a tempera grassa su 
    tavola, conservato presso le Gallerie 
    degli Uffizi di Firenze.
    La composizione comprende nove figure
    della mitologia classica.
    Al centro si trova Venere, sovrastata
    da Cupido. A sinistra sono rappresentati
    Mercurio e le tre Grazie. A destra
    compaiono Zefiro, Clori e Flora.
    La vegetazione è caratterizzata da una
    grande varietà di specie botaniche.
    L''opera è legata alla famiglia Medici
    e celebra temi quali amore, armonia
    e prosperità. Il suo significato
    complessivo rimane oggetto di diverse
    interpretazioni.
    Fonte: Gallerie degli Uffizi.',
    'La Primavera è un celebre dipinto realizzato a tempera grassa su tavola da Sandro Botticelli intorno al 1480 e conservato alle Gallerie degli Uffizi di Firenze. L''opera, legata alla famiglia Medici, celebra amore, armonia e prosperità attraverso nove figure della mitologia classica. Al centro troneggia Venere, sovrastata da Cupido; a sinistra troviamo Mercurio e le tre Grazie, mentre a destra compaiono Zefiro, Clori e Flora. Il tutto è immerso in una vegetazione ricca di una grande varietà di specie botaniche. Il significato complessivo di questo capolavoro del Rinascimento rimane ancora oggi oggetto di diverse interpretazioni.'
),

-- OPERA 3: NIKE DI SAMOTRACIA
(
    3,
    'Nike di Samotracia',
    'Autore sconosciuto',
    'Circa 190 a.C.',
    'Arte ellenistica',
    'assets/images/nike_samotracia.jpeg',
    $info$
La Nike di Samotracia è una scultura greca
di epoca ellenistica, databile intorno al 190 a.C.
Il suo autore è sconosciuto.

Rappresenta Nike, la dea greca della vittoria,
nell'atto di posarsi sulla prua di una nave da guerra.

La statua è realizzata in marmo di Paros,
mentre la nave e il basamento sono in marmo di Lartos.

La statua misura 328 cm di altezza e ha un peso
stimato di 2.000 kg.
Il monumento completo raggiunge un'altezza
di 564 cm e un peso stimato di 32.000 kg.

La figura femminile presenta ali spiegate,
mentre le vesti sembrano aderire al corpo
e muoversi sotto l'azione del vento.
Il panneggio e la postura trasmettono dinamismo
e teatralità, caratteristiche dell'arte ellenistica.

La testa e le braccia non sono state ritrovate
nella loro interezza.
Sono stati recuperati alcuni frammenti della mano destra.
Le parti mancanti delle ali sono state integrate
durante gli interventi di restauro.

L'opera si trovava originariamente nel Santuario
dei Grandi Dei sull'isola greca di Samotracia.

Probabilmente fu realizzata come offerta votiva
per celebrare una vittoria navale.
È stata ipotizzata una committenza legata
agli abitanti dell'isola di Rodi, ma questa
attribuzione non è definitiva.

La scultura fu scoperta nel 1863 dal diplomatico
francese Charles Champoiseau.

Nel corso del tempo è stata sottoposta a diversi
interventi di ricostruzione e restauro.

Oggi è conservata presso il Museo del Louvre
di Parigi, sulla scalinata Daru, nell'ala Denon,
sala 703.

Fonte: Museo del Louvre, scheda Victoire de Samothrace
e approfondimento A stairway to Victory.
$info$,
    'La scultura in marmo raffigura una figura femminile alata, priva della testa e delle braccia, collocata su un basamento a forma di prua di nave. Il panneggio aderente al corpo, le ali spiegate e la disposizione delle vesti suggeriscono movimento, dinamismo e la presenza del vento.'
);

-- Allinea la sequenza agli ID importati.
SELECT setval(
    pg_get_serial_sequence('public.artworks', 'id'),
    (SELECT MAX(id) FROM public.artworks),
    true
);

COMMIT;