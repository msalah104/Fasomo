import 'package:fasomo/core/notifications/run_out_planner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_copy.dart';

void main() {
  List<(DateTime, String)> plan({DateTime? alarms, DateTime? reminders}) => [
    for (final notice in RunOutPlanner.plan(
      alarmsEndAt: alarms,
      remindersEndAt: reminders,
      copy: const TestCopy(),
    ))
      (notice.fireAt, notice.title),
  ];

  test('nothing runs out, nothing to say', () {
    expect(plan(), isEmpty);
  });

  test('an alarm before dawn is announced the evening before', () {
    expect(plan(alarms: DateTime(2027, 3, 15, 1, 14)), [
      (DateTime(2027, 3, 11, 20), 'runout-alarms-soon'),
      (DateTime(2027, 3, 14, 20), 'runout-alarms-last'),
    ]);
  });

  test('the last notice always comes before the last reminder', () {
    expect(plan(reminders: DateTime(2027, 3, 15, 20)).last, (
      DateTime(2027, 3, 14, 20),
      'runout-reminders-last',
    ));
    expect(plan(reminders: DateTime(2027, 3, 15, 21)).last, (
      DateTime(2027, 3, 15, 20),
      'runout-reminders-last',
    ));
  });

  test('two that end close together are one warning, about the earlier', () {
    expect(
      plan(
        alarms: DateTime(2027, 3, 15, 1),
        reminders: DateTime(2027, 3, 17, 7),
      ).map((notice) => notice.$2),
      ['runout-alarms-soon', 'runout-alarms-last'],
    );
    expect(
      plan(
        alarms: DateTime(2027, 3, 15, 1),
        reminders: DateTime(2027, 3, 13, 7),
      ).map((notice) => notice.$2),
      ['runout-reminders-soon', 'runout-reminders-last'],
    );
  });

  test('never more than the budget keeps for them', () {
    expect(
      plan(alarms: DateTime(2027, 3, 15), reminders: DateTime(2027, 5)).length,
      RunOutPlanner.maxNotices,
    );
  });
}
