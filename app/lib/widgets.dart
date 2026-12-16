import 'package:flutter/material.dart';

/// Immagine di un'opera dagli asset locali o da Supabase Storage.
/// Se l'immagine non è disponibile mostra un segnaposto.
class ArtworkImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  const ArtworkImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final placeholder = Container(
      width: width,
      height: height,
      color: const Color(0xFFF0E3E0),
      child: Icon(
        Icons.palette_outlined,
        color: scheme.primary,
        size: 36,
      ),
    );

    // Distingue le immagini remote dagli asset locali.
    final isRemote = path.startsWith('https://') ||
        path.startsWith('http://');

    Widget image;

    if (path.isEmpty) {
      image = placeholder;
    } else if (isRemote) {
      // Immagine remota, ad esempio da Supabase Storage.
      image = Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return Container(
            width: width,
            height: height,
            color: const Color(0xFFF0E3E0),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.primary,
              ),
            ),
          );
        },
        errorBuilder: (_, error, _) {
          debugPrint(
            'Errore caricamento immagine remota: $path ($error)',
          );
          return placeholder;
        },
      );
    } else {
      // Immagine presente negli asset locali.
      image = Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, error, _) {
          debugPrint(
            'Immagine non trovata: $path ($error)',
          );
          return placeholder;
        },
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: image,
    );
  }
}