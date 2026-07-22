import 'package:flutter_test/flutter_test.dart';
import 'package:my_finance/models/saving_goal.dart';

void main() {
  group('Saving goal progress calculation', () {
    test('returns expected progress for normal values', () {
      final progress = calculateSavingProgress(
        terkumpul: 250000,
        targetNominal: 1000000,
      );

      expect(progress, 0.25);
    });

    test('clamps progress to 1.0 when exceeded target', () {
      final progress = calculateSavingProgress(
        terkumpul: 1250000,
        targetNominal: 1000000,
      );

      expect(progress, 1.0);
    });

    test('returns 0 when target is zero or below', () {
      final progress = calculateSavingProgress(
        terkumpul: 50000,
        targetNominal: 0,
      );

      expect(progress, 0);
    });
  });
}
