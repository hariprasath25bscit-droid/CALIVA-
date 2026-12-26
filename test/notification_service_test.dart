import 'package:caliva/services/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('notification id is stable and positive per event', () {
    final a = NotificationService.notificationIdFor('event-1');
    final b = NotificationService.notificationIdFor('event-1');
    final c = NotificationService.notificationIdFor('event-2');
    expect(a, b);
    expect(a, isNonNegative);
    expect(a, isNot(c));
  });
}
