import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'api.dart';
import 'models.dart';
import 'widgets.dart';

// ---------------------------------------------------------------------------
// Accesso del curatore tramite PIN
// ---------------------------------------------------------------------------
class CuratorLoginPage extends StatefulWidget {
  const CuratorLoginPage({super.key});

  @override
  State<CuratorLoginPage> createState() => _CuratorLoginPageState();
}

class _CuratorLoginPageState extends State<CuratorLoginPage> {
  final _pin = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_loading) return;

    final pin = _pin.text.trim();

    if (pin.isEmpty) {
      setState(() => _error = 'Inserisci il PIN');
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });

    try {
      await api.loginCurator(pin);

      if (!mounted) {
        api.logoutCurator();
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const CuratorHomePage(),
        ),
      );

      if (!mounted) return;

      api.logoutCurator();

      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = (e is ApiException && e.status == 401)
            ? 'PIN non corretto'
            : errorText(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Accesso curatori')),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Icon(Icons.museum_outlined, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            const Text(
              'Inserisci il PIN del curatore per gestire le schede e consultare le domande dei visitatori.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _pin,
              obscureText: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _login(),
              decoration: const InputDecoration(labelText: 'PIN'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _login,
              child: _loading
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Accedi'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Home del curatore: domande dei visitatori + elenco delle schede da rivedere
// ---------------------------------------------------------------------------
class CuratorHomePage extends StatefulWidget {
  const CuratorHomePage({super.key});

  @override
  State<CuratorHomePage> createState() => _CuratorHomePageState();
}

class _CuratorHomePageState extends State<CuratorHomePage> {
  late Future<List<Artwork>> _future = api.getArtworks();

  void _reload() {
    setState(() => _future = api.getArtworks());
  }

  void _logout() {
    api.logoutCurator();
    // torna al catalogo pubblico: l'area riservata non è più raggiungibile
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  Future<void> _edit(Artwork artwork) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DescriptionEditorPage(artwork: artwork)),
    );
    if (saved == true && mounted) {
      _reload(); // ricarica i dati dell'opera dopo il salvataggio
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scheda aggiornata')),
      );
    }
  }

  Future<void> _manageArtwork([Artwork? artwork]) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ArtworkFormPage(artwork: artwork),
      ),
    );

    if (saved == true && mounted) {
      _reload();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            artwork == null
                ? 'Opera aggiunta correttamente'
                : 'Opera modificata correttamente',
          ),
        ),
      );
    }
  }

  void _showArtworkActions(Artwork artwork) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  artwork.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Modifica informazioni'),
                subtitle: const Text(
                  'Titolo, artista, datazione e informazioni storiche',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _manageArtwork(artwork);
                },
              ),
              ListTile(
                leading: const Icon(Icons.auto_awesome),
                title: const Text('Gestisci scheda AI'),
                subtitle: const Text(
                  'Genera, modifica e approva la descrizione',
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _edit(artwork);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Area curatore'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Esci',
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<List<Artwork>>(
        future: _future,
        builder: (context, snapshot) {
          final children = <Widget>[
            Card(
              margin: const EdgeInsets.only(bottom: 20),
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const QuestionsPage()),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: scheme.primaryContainer,
                        child: Icon(Icons.forum_outlined,
                            color: scheme.onPrimaryContainer),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Domande dei visitatori',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            Text(
                              'Scopri cosa chiedono i visitatori, per migliorare le schede',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _manageArtwork(),
              icon: const Icon(Icons.add),
              label: const Text('Aggiungi opera'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Padding(
              padding: EdgeInsets.only(bottom: 8, left: 4),
              child: Text(
                'Schede delle opere',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ];

          if (snapshot.connectionState != ConnectionState.done) {
            children.add(const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ));
          } else if (snapshot.hasError) {
            children.add(Padding(
              padding: const EdgeInsets.all(16),
              child: Center(child: Text(errorText(snapshot.error!))),
            ));
          } else {
            for (final a in snapshot.data!) {
              children.add(Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading:
                  ArtworkImage(path: a.imagePath, width: 56, height: 56),
                  title: Text(a.title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  subtitle: Text(a.artistLabel),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showArtworkActions(a),
                ),
              ));
            }
          }

          return ListView(padding: const EdgeInsets.all(16), children: children);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Revisione della scheda: l'AI propone, il curatore modifica e approva
// ---------------------------------------------------------------------------
class DescriptionEditorPage extends StatefulWidget {
  final Artwork artwork;

  const DescriptionEditorPage({super.key, required this.artwork});

  @override
  State<DescriptionEditorPage> createState() => _DescriptionEditorPageState();
}

class _DescriptionEditorPageState extends State<DescriptionEditorPage> {
  late final TextEditingController _text =
  TextEditingController(text: widget.artwork.description);
  String? _error;
  String? _notice;
  bool _generating = false;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    setState(() {
      _error = null;
      _notice = null;
      _generating = true;
    });
    try {
      final generated = await api.generateDescription(widget.artwork.id);
      _text.text = generated;
      _notice = 'Scheda generata: controllala e modificala prima di salvare.';
    } catch (e) {
      _error = errorText(e);
    }
    if (mounted) setState(() => _generating = false);
  }

  Future<void> _save() async {
    final description = _text.text.trim();
    if (description.isEmpty) {
      setState(() => _error = 'La scheda non può essere vuota');
      return;
    }
    if (description.length > 5000) {
      setState(() => _error = 'La scheda può avere al massimo 5000 caratteri');
      return;
    }
    setState(() {
      _error = null;
      _notice = null;
      _saving = true;
    });
    try {
      await api.saveDescription(widget.artwork.id, description);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() {
        _error = errorText(e);
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final busy = _generating || _saving;

    return Scaffold(
      appBar: AppBar(title: Text(widget.artwork.title)),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.artwork.artistLabel,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: busy ? null : _generate,
              icon: _generating
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                  _generating ? 'Genero la scheda…' : 'Genera nuova scheda con AI'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _text,
              maxLines: 12,
              decoration: const InputDecoration(
                labelText: 'Scheda dell\'opera',
                alignLabelWithHint: true,
              ),
            ),
            if (_notice != null) ...[
              const SizedBox(height: 12),
              Text(_notice!, style: TextStyle(color: scheme.primary)),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: scheme.error)),
            ],
            const SizedBox(height: 8),
            const Text(
              'Le informazioni storico-artistiche non vengono modificate.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: busy ? null : _save,
              child: _saving
                  ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text('Approva e salva'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Domande dei visitatori (dalla più recente)
// ---------------------------------------------------------------------------
class QuestionsPage extends StatelessWidget {
  const QuestionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Domande dei visitatori')),
      body: FutureBuilder<List<VisitorQuestion>>(
        future: api.getQuestions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(errorText(snapshot.error!)));
          }
          final questions = snapshot.data!;
          if (questions.isEmpty) {
            return const Center(
                child: Text('Nessuna domanda ricevuta finora'));
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final q = questions[index];
              final info = [
                if (q.artworkTitle.isNotEmpty) q.artworkTitle,
                if (q.language.isNotEmpty) q.language.toUpperCase(),
                q.when,
              ].join(' • ');

              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  childrenPadding:
                  const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  title: Text(
                    q.question,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(info, style: const TextStyle(fontSize: 13)),
                  ),
                  children: [
                    const Text('Risposta di Artèa',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(q.answer,
                        style: const TextStyle(fontSize: 15, height: 1.4)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Inserimento e modifica delle informazioni di un'opera
// ---------------------------------------------------------------------------
class ArtworkFormPage extends StatefulWidget {
  final Artwork? artwork;

  const ArtworkFormPage({super.key, this.artwork});

  @override
  State<ArtworkFormPage> createState() => _ArtworkFormPageState();
}

class _ArtworkFormPageState extends State<ArtworkFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();

  static const _maxFileSize = 5 * 1024 * 1024;

  late final TextEditingController _title;
  late final TextEditingController _artist;
  late final TextEditingController _year;
  late final TextEditingController _movement;
  late final TextEditingController _historicalInfo;

  // Gestione dell'immagine.
  late String _imagePath;
  Uint8List? _selectedImage;
  String? _selectedMimeType;
  String? _uploadedImagePath;

  bool _saving = false;
  bool _picking = false;
  String? _error;

  bool get _isEditing => widget.artwork != null;
  bool get _busy => _saving || _picking;

  @override
  void initState() {
    super.initState();

    final artwork = widget.artwork;

    _title = TextEditingController(text: artwork?.title ?? '');
    _artist = TextEditingController(text: artwork?.artist ?? '');
    _year = TextEditingController(text: artwork?.date ?? '');
    _movement = TextEditingController(text: artwork?.movement ?? '');

    _imagePath = artwork?.imagePath ?? '';

    _historicalInfo = TextEditingController(
      text: artwork?.historicalInfo ?? '',
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    _year.dispose();
    _movement.dispose();
    _historicalInfo.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obbligatorio';
    }

    if (value.length > 5000) {
      return 'Massimo 5000 caratteri';
    }

    return null;
  }

  // Riconosce il formato attraverso il contenuto del file.
  String? _detectMimeType(Uint8List bytes) {
    // JPEG
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }

    // PNG
    const pngSignature = [
      137, 80, 78, 71, 13, 10, 26, 10,
    ];

    if (bytes.length >= 8) {
      bool isPng = true;

      for (int i = 0; i < pngSignature.length; i++) {
        if (bytes[i] != pngSignature[i]) {
          isPng = false;
          break;
        }
      }

      if (isPng) return 'image/png';
    }

    // WebP
    if (bytes.length >= 12 &&
        String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
        String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
      return 'image/webp';
    }

    return null;
  }

  // Seleziona un'immagine dalla galleria.
  Future<void> _pickImage() async {
    if (_busy) return;

    setState(() {
      _picking = true;
      _error = null;
    });

    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      // L'utente ha annullato la selezione.
      if (file == null) return;

      final fileSize = await file.length();

      if (fileSize > _maxFileSize) {
        throw ApiException(
          'L’immagine supera il limite di 5 MB',
        );
      }

      final bytes = await file.readAsBytes();
      final mimeType = _detectMimeType(bytes);

      if (mimeType == null) {
        throw ApiException(
          'Formato non supportato. Usa JPEG, PNG o WebP',
        );
      }

      if (!mounted) return;

      setState(() {
        _selectedImage = bytes;
        _selectedMimeType = mimeType;
        _uploadedImagePath = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e is ApiException
            ? e.message
            : 'Impossibile selezionare l’immagine';
      });
    } finally {
      if (mounted) {
        setState(() => _picking = false);
      }
    }
  }

  // Annulla la selezione e ripristina l'immagine originale.
  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null;
      _selectedMimeType = null;
      _uploadedImagePath = null;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    if (!_formKey.currentState!.validate()) return;

    // Una nuova opera deve avere un'immagine.
    if (_selectedImage == null && _imagePath.isEmpty) {
      setState(() {
        _error = 'Seleziona un’immagine dell’opera';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      String finalImagePath = _imagePath;

      // Carica l'immagine solo al momento del salvataggio.
      if (_selectedImage != null) {
        _uploadedImagePath ??= await api.uploadArtworkImage(
          imageBytes: _selectedImage!,
          mimeType: _selectedMimeType!,
        );

        finalImagePath = _uploadedImagePath!;
      }

      if (_isEditing) {
        await api.updateArtwork(
          artworkId: widget.artwork!.id,
          title: _title.text.trim(),
          artist: _artist.text.trim(),
          year: _year.text.trim(),
          artMovement: _movement.text.trim(),
          imagePath: finalImagePath,
          historicalInfo: _historicalInfo.text.trim(),
        );
      } else {
        await api.addArtwork(
          title: _title.text.trim(),
          artist: _artist.text.trim(),
          year: _year.text.trim(),
          artMovement: _movement.text.trim(),
          imagePath: finalImagePath,
          historicalInfo: _historicalInfo.text.trim(),
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = errorText(e);
        _saving = false;
      });
    }
  }

  Widget _field(
      TextEditingController controller,
      String label, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !_busy,
        maxLines: maxLines,
        validator: _validate,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }

  // Sezione dedicata all'immagine dell'opera.
  Widget _imageSection(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Immagine dell’opera',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        // Anteprima dell'immagine appena selezionata.
        if (_selectedImage != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(
              _selectedImage!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) {
                return Container(
                  height: 200,
                  color: const Color(0xFFF0E3E0),
                  child: const Center(
                    child: Text('Anteprima non disponibile'),
                  ),
                );
              },
            ),
          )

        // Immagine già associata all'opera.
        else if (_imagePath.isNotEmpty)
          ArtworkImage(
            path: _imagePath,
            width: double.infinity,
            height: 200,
            fit: BoxFit.contain,
          )

        // Segnaposto per una nuova opera.
        else
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: const Color(0xFFF0E3E0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 48,
                  color: scheme.primary,
                ),
                const SizedBox(height: 8),
                const Text('Nessuna immagine selezionata'),
              ],
            ),
          ),

        const SizedBox(height: 12),

        OutlinedButton.icon(
          onPressed: _busy ? null : _pickImage,
          icon: const Icon(Icons.photo_library_outlined),
          label: Text(
            _picking
                ? 'Selezione in corso...'
                : (_selectedImage != null || _imagePath.isNotEmpty)
                ? 'Cambia immagine'
                : 'Seleziona immagine',
          ),
        ),

        if (_selectedImage != null)
          TextButton.icon(
            onPressed: _busy ? null : _removeSelectedImage,
            icon: const Icon(Icons.close),
            label: Text(
              _isEditing
                  ? 'Ripristina immagine originale'
                  : 'Rimuovi selezione',
            ),
          ),

        const SizedBox(height: 4),

        const Text(
          'Formati supportati: JPEG, PNG e WebP. Massimo 5 MB.',
          style: TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _isEditing ? 'Modifica opera' : 'Aggiungi opera',
          ),
        ),
        body: SingleChildScrollView(
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  _isEditing
                      ? Icons.edit_outlined
                      : Icons.add_photo_alternate_outlined,
                  size: 56,
                  color: scheme.primary,
                ),

                const SizedBox(height: 24),

                _field(_title, 'Titolo'),
                _field(_artist, 'Artista'),
                _field(_year, 'Datazione'),
                _field(_movement, 'Corrente artistica'),

                _imageSection(context),

                _field(
                  _historicalInfo,
                  'Informazioni storico-artistiche',
                  maxLines: 8,
                ),

                if (_isEditing)
                  const Text(
                    'La descrizione approvata non verrà modificata. '
                        'Se necessario, potrai aggiornarla tramite '
                        'la gestione della scheda AI.',
                    style: TextStyle(fontSize: 13),
                  ),

                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(color: scheme.error),
                  ),
                ],

                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _saving
                        ? 'Salvataggio in corso...'
                        : 'Salva opera',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}