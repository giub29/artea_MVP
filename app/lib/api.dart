import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

// La chiave "publishable" è pensata per stare nel front-end.
// La Service Role Key e la chiave Gemini NON vanno mai messe qui.
const String supabaseUrl = 'https://xmioxcuxmvgqmzrkzvqi.supabase.co';
const String supabaseKey = 'sb_publishable_nYWblh99R-OML6RNUTU2pw_SvT3uLHg';

/// Errore con un messaggio già pronto da mostrare all'utente.
class ApiException implements Exception {
  final String message;
  final int? status;

  ApiException(this.message, {this.status});

  @override
  String toString() => message;
}

String errorText(Object e) =>
    e is ApiException ? e.message : 'Impossibile contattare il server';

String _messageFor(int? status) {
  switch (status) {
    case 400:
      return 'Dati non validi';
    case 401:
      return 'Accesso non autorizzato';
    case 404:
      return 'Opera non trovata';
    case 413:
      return 'L’immagine supera il limite di 5 MB';
    case 502:
      return 'Errore temporaneo del servizio: riprova tra poco';
    default:
      return 'Errore del server';
  }
}

class ArteaApi {
  SupabaseClient get _db => Supabase.instance.client;

  // Il PIN del curatore resta solo in memoria: mai nel codice, mai su disco.
  String? _curatorPin;

  bool get isCuratorLoggedIn => _curatorPin != null;

  String get _pin {
    final pin = _curatorPin;
    if (pin == null) {
      throw ApiException('Accesso non autorizzato', status: 401);
    }
    return pin;
  }

  // --- Chiamata a una Edge Function ----------------------------------------
  Future<Map<String, dynamic>> _call(
      String function, Map<String, dynamic> body) async {
    Map<String, dynamic> map = {};
    try {
      final res = await _db.functions.invoke(function, body: body);
      var data = res.data;
      if (data is String) data = jsonDecode(data);
      if (data is Map) {
        map = Map<String, dynamic>.from(data);
      } else if (data is List) {
        map = {'items': data};
      }
    } on FunctionException catch (e) {
      throw ApiException(_messageFor(e.status), status: e.status);
    } catch (_) {
      throw ApiException('Impossibile contattare il server');
    }
    debugPrint('[$function] risposta: $map'); // utile per controllare i campi
    if (map['success'] == false) {
      throw ApiException(map['error']?.toString() ?? 'Errore del server');
    }
    return map;
  }

  String? _text(Map<String, dynamic> map, List<String> keys) {
    final s = firstOf(map, keys);
    return s.isEmpty ? null : s;
  }

  // --- Visitatore -------------------------------------------------------------
  Future<List<Artwork>> getArtworks() async {
    try {
      final rows = await _db.from('artworks').select().order('id');
      return rows.map<Artwork>((r) => Artwork.fromJson(r)).toList();
    } catch (e) {
      debugPrint('getArtworks: $e');
      throw ApiException('Impossibile caricare le opere');
    }
  }

  /// La risposta arriva nella stessa lingua della domanda (lo decide il back-end).
  Future<String> askQuestion({
    required int artworkId,
    required String question,
  }) async {
    final map = await _call(
        'ask_question', {'artwork_id': artworkId, 'question': question});
    final answer = _text(map, ['answer', 'response', 'risposta', 'text']);
    if (answer == null) throw ApiException('Risposta non disponibile');
    return answer;
  }

  // --- Curatore ---------------------------------------------------------------
  /// Il PIN si verifica chiamando get_questions: se è sbagliato risponde 401.
  Future<void> loginCurator(String pin) async {
    await _call('get_questions', {'curator_pin': pin});
    _curatorPin = pin;
  }

  void logoutCurator() => _curatorPin = null;

  /// Genera una nuova scheda: NON viene salvata, il curatore deve approvarla.
  Future<String> generateDescription(int artworkId) async {
    final map = await _call('generate_description',
        {'artwork_id': artworkId, 'curator_pin': _pin});
    final text = _text(
        map, ['description', 'generated_description', 'text', 'content']);
    if (text == null) throw ApiException('Scheda non disponibile');
    return text;
  }

  Future<void> saveDescription(int artworkId, String description) async {
    await _call('save_description', {
      'artwork_id': artworkId,
      'description': description,
      'curator_pin': _pin,
    });
  }

  /// Carica un'immagine nello Storage e restituisce il suo URL pubblico.
  Future<String> uploadArtworkImage({
    required Uint8List imageBytes,
    required String mimeType,
  }) async {
    const maxFileSize = 5 * 1024 * 1024;

    const allowedTypes = {
      'image/jpeg',
      'image/png',
      'image/webp',
    };

    if (imageBytes.isEmpty) {
      throw ApiException('L’immagine selezionata è vuota');
    }

    if (imageBytes.length > maxFileSize) {
      throw ApiException('L’immagine supera il limite di 5 MB');
    }

    if (!allowedTypes.contains(mimeType)) {
      throw ApiException('Formato non supportato. Usa JPEG, PNG o WebP');
    }

    final map = await _call('upload_artwork_image', {
      'curator_pin': _pin,
      'image_base64': base64Encode(imageBytes),
      'mime_type': mimeType,
    });

    final imagePath = _text(map, ['image_path']);

    if (imagePath == null) {
      throw ApiException(
        'Immagine caricata, ma URL non disponibile',
      );
    }

    return imagePath;
  }

  /// Inserisce una nuova opera nel catalogo.
  Future<Artwork> addArtwork({
    required String title,
    required String artist,
    required String year,
    required String artMovement,
    required String imagePath,
    required String historicalInfo,
  }) async {
    final map = await _call('add_artwork', {
      'title': title,
      'artist': artist,
      'year': year,
      'art_movement': artMovement,
      'image_path': imagePath,
      'historical_info': historicalInfo,
      'curator_pin': _pin,
    });

    final artwork = map['artwork'];

    if (artwork is! Map) {
      throw ApiException('Opera inserita, ma risposta del server non valida');
    }

    return Artwork.fromJson(
      Map<String, dynamic>.from(artwork),
    );
  }

  /// Modifica le informazioni di un'opera esistente.
  Future<Artwork> updateArtwork({
    required int artworkId,
    required String title,
    required String artist,
    required String year,
    required String artMovement,
    required String imagePath,
    required String historicalInfo,
  }) async {
    final map = await _call('update_artwork', {
      'artwork_id': artworkId,
      'title': title,
      'artist': artist,
      'year': year,
      'art_movement': artMovement,
      'image_path': imagePath,
      'historical_info': historicalInfo,
      'curator_pin': _pin,
    });

    final artwork = map['artwork'];

    if (artwork is! Map) {
      throw ApiException('Opera modificata, ma risposta del server non valida');
    }

    return Artwork.fromJson(
      Map<String, dynamic>.from(artwork),
    );
  }

  /// Tutte le interazioni dei visitatori, dalla più recente.
  Future<List<VisitorQuestion>> getQuestions() async {
    final map = await _call('get_questions', {'curator_pin': _pin});
    final raw = map['questions'] ??
        map['interactions'] ??
        map['data'] ??
        map['items'] ??
        [];
    return (raw as List)
        .whereType<Map>()
        .map((m) => VisitorQuestion.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  }
}

final ArteaApi api = ArteaApi();