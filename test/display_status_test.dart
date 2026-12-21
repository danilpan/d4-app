import 'package:flutter_test/flutter_test.dart';

import 'package:d4_app/models/display_status.dart';

void main() {
  test('status json from the display', () {
    final s = DisplayStatus.fromJson({
      'v': 1,
      'node': {'linked': true, 'age_s': 3, 'vbat': 13.8, 'dtc': false},
      'phones': 2,
    });
    expect(s.nodeLinked, isTrue);
    expect(s.nodeAgeS, 3);
    expect(s.vbat, 13.8);
    expect(s.phones, 2);
  });

  test('node never seen: age -1, no battery', () {
    final s = DisplayStatus.fromJson({
      'v': 1,
      'node': {'linked': false, 'age_s': -1, 'dtc': false},
      'phones': 1,
    });
    expect(s.nodeLinked, isFalse);
    expect(s.nodeAgeS, -1);
    expect(s.vbat, isNull);
  });
}
