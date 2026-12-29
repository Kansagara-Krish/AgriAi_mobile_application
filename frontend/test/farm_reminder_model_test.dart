import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/farm_reminder.dart';

void main() {
  test('one-day-before setting survives reminder serialization', () {
    final reminder = FarmReminder(
      id: 'reminder-1',
      title: 'Check the cotton leaves',
      crop: 'Cotton',
      category: 'pest_check',
      scheduledAt: DateTime(2026, 12, 30, 9),
      remindOneDayBefore: true,
    );

    final restored = FarmReminder.fromJson(reminder.toJson());

    expect(restored.title, reminder.title);
    expect(restored.scheduledAt, reminder.scheduledAt);
    expect(restored.remindOneDayBefore, isTrue);
  });

  test('older saved reminders default to no early alert', () {
    final reminder = FarmReminder.fromJson({
      'id': 'old-reminder',
      'title': 'Water the field',
      'scheduled_at': '2026-12-30T09:00:00.000',
    });

    expect(reminder.remindOneDayBefore, isFalse);
  });
}
