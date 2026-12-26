import 'package:caliva/utilities/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tamil locale month name is returned', () {
    final name = DateFormatters.monthName(1, 'ta');
    expect(name.isNotEmpty, isTrue);
    expect(name, isNot('January'));
  });
}
