class FarmReminder {
  const FarmReminder({
    required this.id,
    required this.title,
    required this.crop,
    required this.category,
    required this.scheduledAt,
    this.notes = '',
    this.completed = false,
    this.notificationsEnabled = true,
    this.remindOneDayBefore = false,
  });

  final String id;
  final String title;
  final String crop;
  final String category;
  final DateTime scheduledAt;
  final String notes;
  final bool completed;
  final bool notificationsEnabled;
  final bool remindOneDayBefore;

  FarmReminder copyWith({
    String? title,
    String? crop,
    String? category,
    DateTime? scheduledAt,
    String? notes,
    bool? completed,
    bool? notificationsEnabled,
    bool? remindOneDayBefore,
  }) => FarmReminder(
    id: id,
    title: title ?? this.title,
    crop: crop ?? this.crop,
    category: category ?? this.category,
    scheduledAt: scheduledAt ?? this.scheduledAt,
    notes: notes ?? this.notes,
    completed: completed ?? this.completed,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    remindOneDayBefore: remindOneDayBefore ?? this.remindOneDayBefore,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'crop': crop,
    'category': category,
    'scheduled_at': scheduledAt.toIso8601String(),
    'notes': notes,
    'completed': completed,
    'notifications_enabled': notificationsEnabled,
    'remind_one_day_before': remindOneDayBefore,
  };

  factory FarmReminder.fromJson(Map<String, dynamic> json) => FarmReminder(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    crop: json['crop']?.toString() ?? '',
    category: json['category']?.toString() ?? 'field_check',
    scheduledAt:
        DateTime.tryParse(json['scheduled_at']?.toString() ?? '') ??
        DateTime.now(),
    notes: json['notes']?.toString() ?? '',
    completed: json['completed'] == true,
    notificationsEnabled: json['notifications_enabled'] != false,
    remindOneDayBefore: json['remind_one_day_before'] == true,
  );
}
