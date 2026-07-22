import 'package:flutter_test/flutter_test.dart';
import 'package:my_finance/models/saving_goal.dart';

void main() {
  test('saving goal fromJson and toJson works correctly', () {
    final goal = SavingGoal(
      id: 3,
      namaTujuan: 'Dana Darurat',
      targetNominal: 5000000,
      terkumpul: 1250000,
      deadline: DateTime(2027, 1, 1),
    );

    final map = goal.toJson();
    final parsed = SavingGoal.fromJson(map);

    expect(parsed.id, 3);
    expect(parsed.namaTujuan, 'Dana Darurat');
    expect(parsed.targetNominal, 5000000);
    expect(parsed.terkumpul, 1250000);
    expect(parsed.deadline, DateTime(2027, 1, 1));
  });
}
