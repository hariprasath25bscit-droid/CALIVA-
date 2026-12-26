import 'package:caliva/repositories/cultural_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seed catalog is Tamil-culture focused', () {
    final repo = CulturalRepository();
    final ids = repo.all.map((e) => e.id).toSet();
    expect(ids, contains('pongal'));
    expect(ids, contains('kolam'));
    expect(ids, isNot(contains('christmas')));
  });
}
