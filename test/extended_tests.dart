import 'package:flutter_test/flutter_test.dart';
import 'package:admin_cafe/models/settings_item.dart';
import 'package:admin_cafe/providers/notifications_provider.dart';

void main() {
  group('SettingsItem Model Tests', () {
    test('Can parse SettingsItem from JSON and output JSON', () {
      final json = {
        'key': 'pos_theme',
        'value': '{"color": "brown", "dark_mode": true}',
      };

      final item = SettingsItem.fromJson(json);
      expect(item.key, 'pos_theme');
      expect(item.value, '{"color": "brown", "dark_mode": true}');

      final outJson = item.toJson();
      expect(outJson['key'], 'pos_theme');
      expect(outJson['value'], '{"color": "brown", "dark_mode": true}');
    });
  });

  group('NotificationsProvider Tests', () {
    test('Can add, read, and clear notifications', () {
      final provider = NotificationsProvider();
      expect(provider.notifications.isEmpty, true);
      expect(provider.unreadCount, 0);

      provider.addNotification(
        title: "Test Alert",
        message: "Something happened!",
      );

      expect(provider.notifications.length, 1);
      expect(provider.unreadCount, 1);
      expect(provider.notifications.first.title, "Test Alert");

      provider.markAllAsRead();
      expect(provider.unreadCount, 0);
      expect(provider.notifications.first.isRead, true);

      provider.clearAll();
      expect(provider.notifications.isEmpty, true);
    });
  });
}
