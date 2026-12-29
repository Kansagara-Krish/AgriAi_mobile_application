import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../components/agri_header_back_button.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../models/voice_note.dart';
import 'note_photo_viewer.dart';
import '../providers/app_provider.dart';
import '../services/speech_locale.dart';
import '../services/voice_notes_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({
    super.key,
    this.initialTranscript,
    this.initialPhotos = const [],
  });
  final String? initialTranscript;
  final List<Uint8List> initialPhotos;
  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> with WidgetsBindingObserver {
  VoiceNotesService? _service;
  List<VoiceNote> _notes = [];
  Timer? _retry;
  bool _loading = true, _synced = false, _opened = false;
  bool _syncNoticePending = false, _showSyncNotice = false;
  Timer? _syncNoticeTimer;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_service != null || _error != null) return;
    final provider = context.read<AppProvider>();
    final owner = provider.currentUser?['id']?.toString() ?? '';
    if (owner.isEmpty) {
      _error = 'Please sign in again to open your private notes.';
      _loading = false;
      return;
    }
    _service = VoiceNotesService(
      apiService: provider.apiService,
      ownerId: owner,
    );
    WidgetsBinding.instance.addObserver(this);
    _load();
    _retry = Timer.periodic(const Duration(seconds: 35), (_) => _sync());
    if (!_opened &&
        ((widget.initialTranscript?.trim().isNotEmpty ?? false) ||
            widget.initialPhotos.isNotEmpty)) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _edit(
            initialText: widget.initialTranscript ?? '',
            initialPhotos: widget.initialPhotos,
          );
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _retry?.cancel();
    _syncNoticeTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final local = await _service!.loadLocal();
    if (!mounted) return;
    setState(() {
      _notes = local;
      _loading = false;
    });
    await _sync();
  }

  Future<void> _sync() async {
    if (_service == null) return;
    final ok = await _service!.sync();
    if (!mounted) return;
    final notes = await _service!.loadLocal();
    if (!mounted) return;
    final showSyncedNotice = ok && _syncNoticePending;
    if (showSyncedNotice) _syncNoticePending = false;
    setState(() {
      _synced = ok;
      _notes = notes;
      if (showSyncedNotice) _showSyncNotice = true;
    });
    if (showSyncedNotice) {
      _syncNoticeTimer?.cancel();
      _syncNoticeTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) setState(() => _showSyncNotice = false);
      });
    }
  }

  Future<void> _edit({
    VoiceNote? note,
    String initialText = '',
    List<Uint8List> initialPhotos = const [],
  }) async {
    final language = context.read<AppProvider>().currentLocale.languageCode;
    final draft = await showModalBottomSheet<_Draft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NoteEditor(
        note: note,
        initialText: initialText,
        initialPhotos: initialPhotos,
        language: language,
      ),
    );
    if (!mounted || draft == null) return;
    try {
      final saved = note == null
          ? await _service!.create(
              title: draft.title,
              transcript: draft.text,
              language: draft.language,
              photoBytes: draft.photos,
            )
          : await _service!.update(
              note: note,
              title: draft.title,
              transcript: draft.text,
              language: draft.language,
              addedPhotos: draft.photos,
            );
      if (!mounted) return;
      setState(
        () => _notes = [saved, ..._notes.where((n) => n.id != saved.id)],
      );
      _syncNoticePending = true;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.notesSavedToast)),
      );
      await _sync();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notesSaveFailed),
            backgroundColor: AppTheme.alertRed,
          ),
        );
      }
    }
  }

  Future<void> _delete(VoiceNote note) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.notesDelete),
        content: Text(l10n.notesDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _service!.delete(note);
    if (mounted) setState(() => _notes.removeWhere((n) => n.id == note.id));
    _syncNoticePending = true;
    await _sync();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = _notes.where((n) => !n.isDeleted).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.notesTitle),
        actions: [
          IconButton(
            tooltip: l10n.notesSyncNow,
            onPressed: _sync,
            icon: Icon(
              _synced ? Icons.cloud_done_outlined : Icons.sync_rounded,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.notesNew),
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryGreen,
        onRefresh: _sync,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? ListView(
                children: [
                  const SizedBox(height: 90),
                  Center(child: Text(_error!)),
                ],
              )
            : visible.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(26, 64, 26, 100),
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 58,
                    color: AppTheme.primaryGreen.withValues(alpha: .6),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.notesEmptyTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.primaryDarkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.notesEmptyBody,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary(context)),
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: FilledButton.icon(
                      onPressed: () => _edit(),
                      icon: const Icon(Icons.mic_none_rounded),
                      label: Text(l10n.notesNew),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                children: [
                  if (_showSyncNotice) ...[
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F5EC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_done_outlined,
                            size: 18,
                            color: AppTheme.primaryGreen,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(l10n.notesSynced)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 12),
                  ...visible.map(
                    (note) => _NoteCard(
                      note: note,
                      date: DateFormat.yMMMd(
                        Localizations.localeOf(context).languageCode,
                      ).add_jm().format(note.createdAt.toLocal()),
                      onEdit: () => _edit(note: note),
                      onDelete: () => _delete(note),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.date,
    required this.onEdit,
    required this.onDelete,
  });
  final VoiceNote note;
  final String date;
  final VoidCallback onEdit, onDelete;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onEdit,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.borderColor(context)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0xFFE8F4EB),
                        child: Icon(
                          Icons.notes_rounded,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              date,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textSecondary(context),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') onEdit();
                          if (v == 'delete') onDelete();
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: 'edit',
                            child: Text(l10n.notesEdit),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(l10n.notesDelete),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (note.transcript.trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      note.transcript,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(height: 1.4),
                    ),
                  ],
                  if (note.photos.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 76,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: note.photos.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final p = note.photos[i];
                          return GestureDetector(
                            onTap: p.exists
                                ? () async {
                                    final bytes = await File(p.localPath)
                                        .readAsBytes();
                                    if (!context.mounted) return;
                                    await openNotePhoto(context, bytes);
                                  }
                                : null,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: p.exists
                                  ? Image.file(
                                      File(p.localPath),
                                      width: 76,
                                      height: 76,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: 76,
                                      color: const Color(0xFFE8F4EB),
                                      child: const Icon(
                                        Icons.image_not_supported_outlined,
                                      ),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: Text(l10n.notesEdit),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Draft {
  const _Draft(this.title, this.text, this.language, this.photos);
  final String title, text, language;
  final List<Uint8List> photos;
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor({
    required this.note,
    required this.initialText,
    required this.initialPhotos,
    required this.language,
  });
  final VoiceNote? note;
  final String initialText, language;
  final List<Uint8List> initialPhotos;
  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final TextEditingController _title, _text;
  final _speech = SpeechToText(), _picker = ImagePicker();
  final List<Uint8List> _photos = [];
  bool _listening = false;
  String _prefix = '';
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _text = TextEditingController(
      text: widget.note?.transcript ?? widget.initialText,
    );
    _photos.addAll(widget.initialPhotos);
  }

  @override
  void dispose() {
    _speech.stop();
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _toggleSpeech() async {
    final l10n = AppLocalizations.of(context)!;
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }

    void showSpeechUnavailable() {
      if (!mounted) return;
      setState(() => _listening = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.notesSpeechUnavailable)));
    }

    try {
      final ready = await _speech.initialize(
        onStatus: (status) {
          if (mounted && (status == 'done' || status == 'notListening')) {
            setState(() => _listening = false);
          }
        },
        onError: (_) => showSpeechUnavailable(),
      );
      if (!ready) {
        showSpeechUnavailable();
        return;
      }

      _prefix = _text.text.trim();
      final locales = await _speech.locales();
      final locale = speechLocaleIdForLanguage(
        widget.language,
        locales.map((item) => item.localeId),
      );
      if (mounted) setState(() => _listening = true);
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: locale,
          listenFor: const Duration(minutes: 2),
          pauseFor: const Duration(seconds: 4),
        ),
        onResult: (result) {
          final words = result.recognizedWords.trim();
          if (words.isEmpty) return;
          final prefix = _prefix.isEmpty ? '' : '$_prefix\n';
          _text.value = TextEditingValue(
            text: '$prefix$words',
            selection: TextSelection.collapsed(
              offset: prefix.length + words.length,
            ),
          );
        },
      );
    } catch (_) {
      showSpeechUnavailable();
    }
  }

  Future<void> _addPhoto(ImageSource source) async {
    if ((widget.note?.photos.length ?? 0) + _photos.length >= 5) return;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 78,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (mounted) setState(() => _photos.add(bytes));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.notesPhotoFailed),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final existing = widget.note?.photos ?? const <VoiceNotePhoto>[];
    final count = existing.length + _photos.length;
    final canAdd = count < 5;
    return FractionallySizedBox(
      heightFactor: .94,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 11),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderColor(context),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 8, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.sticky_note_2_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.note == null ? l10n.notesNew : l10n.notesEdit,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
                children: [
                  TextField(
                    controller: _title,
                    maxLength: 160,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.notesTitleField,
                      hintText: l10n.notesTitleHint,
                      prefixIcon: const Icon(Icons.title_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _text,
                    minLines: 4,
                    maxLines: 8,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.notesTranscriptField,
                      hintText: l10n.notesTranscriptHint,
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: _toggleSpeech,
                    icon: Icon(
                      _listening
                          ? Icons.stop_circle_outlined
                          : Icons.mic_none_rounded,
                    ),
                    label: Text(
                      _listening ? l10n.notesStopSpeaking : l10n.notesSpeak,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: canAdd
                              ? () => _addPhoto(ImageSource.camera)
                              : null,
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: Text(l10n.notesTakePhoto),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: canAdd
                              ? () => _addPhoto(ImageSource.gallery)
                              : null,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(l10n.notesChoosePhoto),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '$count / 5',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (existing.isNotEmpty || _photos.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 72,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ...existing.map(
                            (p) => Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: GestureDetector(
                                onTap: () async {
                                  final bytes = await File(p.localPath)
                                      .readAsBytes();
                                  if (!context.mounted) return;
                                  await openNotePhoto(context, bytes);
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    File(p.localPath),
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          ..._photos.map(
                            (b) => Padding(
                              padding: const EdgeInsetsDirectional.only(end: 8),
                              child: GestureDetector(
                                onTap: () => openNotePhoto(context, b),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.memory(
                                    b,
                                    width: 72,
                                    height: 72,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    l10n.notesPrivateHint,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppTheme.textSecondary(context)),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.pop(
                      context,
                      _Draft(
                        _title.text.trim(),
                        _text.text.trim(),
                        widget.language,
                        List.of(_photos),
                      ),
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.commonSave),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
