import 'package:caliva/utilities/regions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Regions are Tamil-culture focused', () {
    expect(Regions.filters, contains(Regions.tamilNadu));
    expect(Regions.filters, contains(Regions.tamilDiaspora));
    expect(Regions.filters, isNot(contains('Worldwide')));
    expect(Regions.filters, isNot(contains('Americas')));
  });
}
