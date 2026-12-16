/// Primo valore non vuoto tra le chiavi indicate (tollera nomi di colonna diversi).
String firstOf(Map<String, dynamic> m, List<String> keys) {
  for (final k in keys) {
    final v = m[k];
    if (v != null && v.toString().trim().isNotEmpty) return v.toString();
  }
  return '';
}

class Artwork {
  final int id;
  final String title;
  final String artist;
  final String date;
  final String movement;
  final String imagePath;
  final String historicalInfo;
  final String description;

  const Artwork({
    required this.id,
    required this.title,
    required this.artist,
    required this.date,
    required this.movement,
    required this.imagePath,
    required this.historicalInfo,
    required this.description,
  });

  String get artistLabel => artist.isEmpty ? 'Autore sconosciuto' : artist;

  factory Artwork.fromJson(Map<String, dynamic> j) => Artwork(
    id: (j['id'] as num).toInt(),
    title: firstOf(j, ['title', 'titolo']),
    artist: firstOf(j, ['artist', 'author', 'autore']),
    date: firstOf(j, ['date', 'dating', 'year', 'datazione']),
    movement: firstOf(j,
        ['movement', 'art_movement', 'artistic_movement', 'movimento']),
    imagePath: firstOf(j, ['image_path', 'image']),
    historicalInfo: firstOf(j, ['historical_info']),
    description: firstOf(j, ['description']),
  );
}

class ChatMessage {
  final String text;
  final bool fromUser;

  const ChatMessage({required this.text, required this.fromUser});
}

/// Un'interazione di un visitatore (domanda + risposta dell'assistente).
class VisitorQuestion {
  final String question;
  final String answer;
  final String language;
  final String createdAt;
  final String artworkTitle;
  final String artworkArtist;

  const VisitorQuestion({
    required this.question,
    required this.answer,
    required this.language,
    required this.createdAt,
    required this.artworkTitle,
    required this.artworkArtist,
  });

  /// Data e ora in formato leggibile (gg/mm/aaaa hh:mm).
  String get when {
    final d = DateTime.tryParse(createdAt)?.toLocal();
    if (d == null) return createdAt;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  factory VisitorQuestion.fromJson(Map<String, dynamic> j) {
    // il titolo dell'opera può arrivare piatto o dentro un oggetto annidato
    Map<String, dynamic> nested = {};
    final n = j['artworks'] ?? j['artwork'];
    if (n is Map) nested = Map<String, dynamic>.from(n);

    final title = firstOf(j, ['artwork_title', 'title']);
    final artist = firstOf(j, ['artwork_artist', 'artist', 'author']);

    return VisitorQuestion(
      question: firstOf(j, ['question', 'domanda']),
      answer: firstOf(j, ['answer', 'response', 'risposta']),
      language: firstOf(j, ['language', 'lang', 'language_code']),
      createdAt: firstOf(j, ['created_at', 'asked_at', 'timestamp', 'date']),
      artworkTitle:
      title.isNotEmpty ? title : firstOf(nested, ['title', 'titolo']),
      artworkArtist: artist.isNotEmpty
          ? artist
          : firstOf(nested, ['artist', 'author', 'autore']),
    );
  }
}