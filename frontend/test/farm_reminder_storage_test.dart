import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:frontend/models/farm_reminder.dart';
import 'package:frontend/services/farm_reminder_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('saved reminders reload without initializing notifications', () async {
    SharedPreferences.setMockInitialValues({});
    final service = FarmReminderService.instance;
    final reminder = FarmReminder(
      id: 'saved-reminder',
      title: 'Check the crop leaves',
      crop: 'Cotton',
      category: 'field_check',
      scheduledAt: DateTime(2027, 1, 15, 9),
      notificationsEnabled: false,
    );

    await service.saveReminders([reminder]);
    final restored = await service.loadReminders();

    expect(restored, hasLength(1));
    expect(restored.single.id, reminder.id);
    expect(restored.single.title, reminder.title);
    expect(restored.single.crop, reminder.crop);
  });
}
