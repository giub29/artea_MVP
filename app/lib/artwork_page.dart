
import 'package:flutter/material.dart';

import 'chat_page.dart';
import 'models.dart';
import 'widgets.dart';

/// Scheda di un'opera, con il pulsante per parlare con l'assistente.
class ArtworkPage extends StatelessWidget {
  final Artwork artwork;

  const ArtworkPage({super.key, required this.artwork});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final details = [
      if (artwork.date.isNotEmpty) artwork.date,
      if (artwork.movement.isNotEmpty) artwork.movement,
    ].join(' • ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheda opera'),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Immagine dell'opera
                    Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0E3E0),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: ArtworkImage(
                        path: artwork.imagePath,
                        fit: BoxFit.contain,
                        radius: 22,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Titolo
                    Text(
                      artwork.title,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: scheme.onSurface,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Artista
                    Text(
                      artwork.artistLabel,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: scheme.primary,
                      ),
                    ),

                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        details,
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.secondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],

                    const SizedBox(height: 24),

                    Divider(
                      color: scheme.primary.withValues(alpha: 0.25),
                    ),

                    const SizedBox(height: 16),

                    // Descrizione
                    Text(
                      'Scheda',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: scheme.primary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      artwork.description.trim().isEmpty
                          ? 'La scheda dell’opera è in fase di preparazione.'
                          : artwork.description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),

                    // Informazioni storico-artistiche
                    if (artwork.historicalInfo.isNotEmpty) ...[
                      const SizedBox(height: 28),

                      Text(
                        'Informazioni storico-artistiche',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: scheme.primary,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        artwork.historicalInfo,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Pulsante assistente
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton.icon(
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Chiedi ad Artèa'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatPage(artwork: artwork),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
