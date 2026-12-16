import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'api.dart';
import 'artwork_page.dart';
import 'curator_pages.dart';
import 'models.dart';
import 'widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  runApp(const ArteaApp());
}

class ArteaApp extends StatelessWidget {
  const ArteaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Artèa',

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFA65F72),
          secondary: const Color(0xFF667C64),
          surface: const Color(0xFFFFFDF9),
        ),

        scaffoldBackgroundColor: const Color(0xFFF7F0E5),


        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFA65F72),
          foregroundColor: Color(0xFFFFFDF9),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w600,
            color: Color(0xFFFFFDF9),
          ),
          iconTheme: IconThemeData(
            color: Color(0xFFFFFDF9),
          ),
        ),


        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          filled: true,
          fillColor: const Color(0xFFFFFDF9),
        ),

        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFA65F72),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),

      // Tocco fuori da un campo di testo = la tastiera si chiude
      builder: (context, child) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: child,
      ),
      home: const CatalogPage(),
    );
  }
}

// ---------------------------------------------------------------------------
// Catalogo delle opere (schermata iniziale del visitatore)
// ---------------------------------------------------------------------------
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late Future<List<Artwork>> _future;

  @override
  void initState() {
    super.initState();
    _future = api.getArtworks();
  }

  Future<void> _reload() async {
    if (!mounted) return;

    final future = api.getArtworks();

    setState(() {
      _future = future;
    });

    try {
      await future;
    } catch (_) {
      // L'errore viene gestito dal FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        toolbarHeight: 72,
        centerTitle: true,
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(
              'assets/images/logoProva.png',
              height: 55,
              width: 44,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text('Artèa'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            tooltip: 'Area curatore',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => api.isCuratorLoggedIn
                      ? const CuratorHomePage()
                      : const CuratorLoginPage(),
                ),
              );

              if (!mounted) return;

              api.logoutCurator();
              await _reload();
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Artwork>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorText(snapshot.error!)),
                  const SizedBox(height: 12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        minimumSize: const Size(140, 48)),
                    onPressed: _reload,
                    child: const Text('Riprova'),
                  ),
                ],
              ),
            );
          }
          final artworks = snapshot.data!;
          if (artworks.isEmpty) {
            return const Center(child: Text('Nessuna opera in catalogo'));
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: artworks.length,
              itemBuilder: (context, index) =>
                  ArtworkCard(artwork: artworks[index]),
            ),
          );
        },
      ),
    );
  }
}

class ArtworkCard extends StatelessWidget {
  final Artwork artwork;

  const ArtworkCard({super.key, required this.artwork});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final subtitle = [artwork.artistLabel, if (artwork.date.isNotEmpty) artwork.date]
        .join(' • ');

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 10,
      ),
      //margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ArtworkPage(artwork: artwork)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              ArtworkImage(
                path: artwork.imagePath,
                width: 112,
                height: 112,
              ),
              //ArtworkImage(path: artwork.imagePath, width: 84, height: 84),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artwork.title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 14)),
                    if (artwork.movement.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        artwork.movement,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}