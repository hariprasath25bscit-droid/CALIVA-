import 'package:caliva/utilities/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DateFormatters clamps month rollover', () {
    final jan31 = DateTime(2026, 1, 31);
    final next = DateFormatters.addMonths(jan31, 1);
    expect(next.month, 2);
    expect(next.day, 28);
  });
}
