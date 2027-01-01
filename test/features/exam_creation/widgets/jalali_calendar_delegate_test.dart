import 'package:manabi/features/exam_creation/widgets/jalali_calendar_delegate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const calendar = JalaliCalendarDelegate();
  const labels = DefaultMaterialLocalizations();

  test('keeps the local day when moving from leap Esfand to Nowruz', () {
    final leapDay = calendar.dateOnly(DateTime(2025, 3, 20, 19));
    expect(calendar.formatCompactDate(leapDay, labels), '1403/12/30');
    final nowruz = calendar.addDaysToDate(leapDay, 1);
    expect(calendar.formatCompactDate(nowruz, labels), '1404/01/01');
    expect(nowruz, DateTime(2025, 3, 21));
    expect(calendar.addMonthsToMonthDate(leapDay, 1), nowruz);
    expect(calendar.monthDelta(leapDay, nowruz), 1);
    expect(calendar.firstDayOffset(1404, 1, labels), DateTime.friday);
    expect(calendar.getDaysInMonth(1404, 12), 29);
  });

  test('parses local digits and rejects invalid calendar dates', () {
    for (final value in ['۱۴۰۴/۰۱/۰۱', '١٤٠٤/٠١/٠١', '1404/1/1']) {
      expect(calendar.parseCompactDate(value, labels), DateTime(2025, 3, 21));
    }
    for (final value in [null, '', '1404/12/30', '1404/13/01', '1404/1/x']) {
      expect(calendar.parseCompactDate(value, labels), isNull);
    }
  });
}
