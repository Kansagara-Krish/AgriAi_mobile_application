import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../models/voice_note.dart';
import 'api_service.dart';

class VoiceNotesService {
  VoiceNotesService({required this.apiService, required this.ownerId});

  final ApiService apiService;
  final String ownerId;
  bool _syncing = false;

  Future<Directory> _notesDirectory() async {
    final support = await getApplicationSupportDirectory();
    final safeOwner = base64Url
        .encode(utf8.encode(ownerId))
        .replaceAll('=', '');
    final directory = Directory('${support.path}/agriai_notes/$safeOwner');
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> _indexFile() async =>
      File('${(await _notesDirectory()).path}/notes.json');

  Future<List<VoiceNote>> loadLocal() async {
    try {
      final file = await _indexFile();
      if (!await file.exists()) return const [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => VoiceNote.fromJson(Map<String, dynamic>.from(item)))
          .where((note) => note.id.isNotEmpty)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocal(List<VoiceNote> notes) async {
    final file = await _indexFile();
    final sorted = [...notes]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await file.writeAsString(
      jsonEncode(sorted.map((note) => note.toJson()).toList()),
    );
  }

  Future<VoiceNote> create({
    required String title,
    required String transcript,
    required String language,
    required List<Uint8List> photoBytes,
  }) async {
    final now = DateTime.now().toUtc();
    final id = _newId();
    final photoDir = Directory('${(await _notesDirectory()).path}/$id');
    await photoDir.create(recursive: true);
    final photos = <VoiceNotePhoto>[];
    for (final bytes in photoBytes.take(5)) {
      final photoId = _newId();
      final path = '${photoDir.path}/$photoId.jpg';
      await File(path).writeAsBytes(bytes, flush: true);
      photos.add(VoiceNotePhoto(id: photoId, localPath: path));
    }
    final note = VoiceNote(
      id: id,
      title: _cleanTitle(title, transcript),
      transcript: transcript.trim(),
      language: language,
      createdAt: now,
      updatedAt: now,
      photos: photos,
    );
    final notes = await loadLocal();
    await _saveLocal([note, ...notes]);
    return note;
  }

  Future<VoiceNote> update({
    required VoiceNote note,
    required String title,
    required String transcript,
    required String language,
    required List<Uint8List> addedPhotos,
  }) async {
    final photoDir = Directory('${(await _notesDirectory()).path}/${note.id}');
    await photoDir.create(recursive: true);
    final photos = [...note.photos];
    final remaining = (5 - photos.length).clamp(0, 5);
    for (final bytes in addedPhotos.take(remaining)) {
      final photoId = _newId();
      final path = '${photoDir.path}/$photoId.jpg';
      await File(path).writeAsBytes(bytes, flush: true);
      photos.add(VoiceNotePhoto(id: photoId, localPath: path));
    }
    final updated = note.copyWith(
      title: _cleanTitle(title, transcript),
      transcript: transcript.trim(),
      language: language,
      updatedAt: DateTime.now().toUtc(),
      photos: photos,
      isDeleted: false,
    );
    final notes = await loadLocal();
    await _saveLocal(
      notes.map((item) => item.id == note.id ? updated : item).toList(),
    );
    return updated;
  }

  Future<void> delete(VoiceNote note) async {
    final tombstone = note.copyWith(
      updatedAt: DateTime.now().toUtc(),
      photos: const [],
      isDeleted: true,
    );
    for (final photo in note.photos) {
      try {
        await File(photo.localPath).delete();
      } catch (_) {}
    }
    final dir = Directory('${(await _notesDirectory()).path}/${note.id}');
    if (await dir.exists()) await dir.delete(recursive: true);
    final notes = await loadLocal();
    await _saveLocal(
      notes.map((item) => item.id == note.id ? tombstone : item).toList(),
    );
  }

  Future<bool> sync() async {
    if (_syncing) return false;
    _syncing = true;
    try {
      final local = await loadLocal();
      final remote = await apiService.getVoiceNotes();
      final remoteById = {
        for (final item in remote)
          if (item['note_id'] != null) item['note_id'].toString(): item,
      };
      final merged = <String, VoiceNote>{};

      for (final item in remote) {
        final id = item['note_id']?.toString() ?? '';
        if (id.isEmpty) continue;
        final serverUpdated =
            DateTime.tryParse(item['updated_at']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final cached = local.where((note) => note.id == id).firstOrNull;
        if (cached != null && cached.updatedAt.isAfter(serverUpdated)) {
          merged[id] = cached;
        } else {
          merged[id] = await _fromRemote(item, cached);
        }
      }
      for (final note in local) {
        if (!remoteById.containsKey(note.id)) merged[note.id] = note;
      }

      await _saveLocal(merged.values.toList());
      for (final note in merged.values) {
        final server = remoteById[note.id];
        final serverUpdated = server == null
            ? null
            : DateTime.tryParse(server['updated_at']?.toString() ?? '');
        if (serverUpdated == null || note.updatedAt.isAfter(serverUpdated)) {
          await _push(note);
        }
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _syncing = false;
    }
  }

  Future<VoiceNote> _fromRemote(
    Map<String, dynamic> item,
    VoiceNote? cached,
  ) async {
    final id = item['note_id']?.toString() ?? '';
    final photoIds = (item['photo_ids'] as List<dynamic>? ?? const [])
        .map((value) => value.toString())
        .toList();
    final photos = <VoiceNotePhoto>[];
    if (item['is_deleted'] != true) {
      final dir = Directory('${(await _notesDirectory()).path}/$id');
      await dir.create(recursive: true);
      for (final photoId in photoIds) {
        final cachedPhoto = cached?.photos
            .where((photo) => photo.id == photoId)
            .firstOrNull;
        if (cachedPhoto != null && await File(cachedPhoto.localPath).exists()) {
          photos.add(cachedPhoto);
          continue;
        }
        try {
          final bytes = await apiService.getVoiceNotePhoto(id, photoId);
          final path = '${dir.path}/$photoId.jpg';
          await File(path).writeAsBytes(bytes, flush: true);
          photos.add(VoiceNotePhoto(id: photoId, localPath: path));
        } catch (_) {}
      }
    }
    return VoiceNote(
      id: id,
      title: item['title']?.toString() ?? '',
      transcript: item['transcript']?.toString() ?? '',
      language: item['language']?.toString() ?? 'en',
      createdAt:
          DateTime.tryParse(item['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(item['updated_at']?.toString() ?? '') ??
          DateTime.now(),
      isDeleted: item['is_deleted'] == true,
      photos: photos,
    );
  }

  Future<void> _push(VoiceNote note) async {
    final photos = <Map<String, String>>[];
    if (!note.isDeleted) {
      for (final photo in note.photos) {
        final file = File(photo.localPath);
        if (!await file.exists()) {
          throw StateError('A saved note photo is missing from this device.');
        }
        photos.add({
          'photo_id': photo.id,
          'data_base64': base64Encode(await file.readAsBytes()),
        });
      }
    }
    await apiService.saveVoiceNote(
      noteId: note.id,
      title: note.title,
      transcript: note.transcript,
      language: note.language,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
      isDeleted: note.isDeleted,
      photos: photos,
    );
  }

  static String _cleanTitle(String title, String transcript) {
    final cleaned = title.trim();
    if (cleaned.isNotEmpty) return cleaned;
    final singleLine = transcript.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (singleLine.isEmpty) return 'Field note';
    return singleLine.length > 52
        ? '${singleLine.substring(0, 52)}…'
        : singleLine;
  }

  static String _newId() {
    final random = math.Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((value) => value.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
