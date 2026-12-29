import 'dart:io';

class VoiceNotePhoto {
  const VoiceNotePhoto({required this.id, required this.localPath});

  final String id;
  final String localPath;

  bool get exists => localPath.isNotEmpty && File(localPath).existsSync();

  Map<String, dynamic> toJson() => {'id': id, 'local_path': localPath};

  factory VoiceNotePhoto.fromJson(Map<String, dynamic> json) => VoiceNotePhoto(
    id: json['id']?.toString() ?? '',
    localPath: json['local_path']?.toString() ?? '',
  );
}

class VoiceNote {
  const VoiceNote({
    required this.id,
    required this.title,
    required this.transcript,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
    required this.photos,
    this.isDeleted = false,
  });

  final String id;
  final String title;
  final String transcript;
  final String language;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<VoiceNotePhoto> photos;
  final bool isDeleted;

  VoiceNote copyWith({
    String? title,
    String? transcript,
    String? language,
    DateTime? updatedAt,
    List<VoiceNotePhoto>? photos,
    bool? isDeleted,
  }) => VoiceNote(
    id: id,
    title: title ?? this.title,
    transcript: transcript ?? this.transcript,
    language: language ?? this.language,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    photos: photos ?? this.photos,
    isDeleted: isDeleted ?? this.isDeleted,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'transcript': transcript,
    'language': language,
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'is_deleted': isDeleted,
    'photos': photos.map((photo) => photo.toJson()).toList(),
  };

  factory VoiceNote.fromJson(Map<String, dynamic> json) => VoiceNote(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    transcript: json['transcript']?.toString() ?? '',
    language: json['language']?.toString() ?? 'en',
    createdAt:
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.now(),
    updatedAt:
        DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
        DateTime.now(),
    isDeleted: json['is_deleted'] == true,
    photos: (json['photos'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => VoiceNotePhoto.fromJson(Map<String, dynamic>.from(item)))
        .where((photo) => photo.id.isNotEmpty)
        .toList(),
  );
}
