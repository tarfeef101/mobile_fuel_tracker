import 'package:flutter_test/flutter_test.dart';

import 'package:fuel_tracker/widgets/option_sheet.dart';

void main() {
  group('orderWithPinned', () {
    test('keeps original order with no pins', () {
      expect(orderWithPinned(['A', 'B', 'C'], const []), ['A', 'B', 'C']);
    });

    test('moves pinned codes to the front in pin order', () {
      expect(
        orderWithPinned(['A', 'B', 'C', 'D'], ['C', 'A']),
        ['C', 'A', 'B', 'D'],
      );
    });

    test('includes pinned codes missing from options', () {
      expect(orderWithPinned(['A', 'B'], ['X']), ['X', 'A', 'B']);
    });

    test('ignores duplicate pins', () {
      expect(orderWithPinned(['A', 'B'], ['B', 'B', 'A']), ['B', 'A']);
    });

    test('ignores duplicate options', () {
      expect(orderWithPinned(['A', 'A', 'B'], ['B']), ['B', 'A']);
    });
  });
}
