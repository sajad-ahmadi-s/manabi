import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import 'package:manabi/features/exam_creation/logic/parse_exam_number.dart';

/// Material reads year/month/day directly but compares dates by instant.
/// Keep the local midnight instant while exposing Jalali calendar fields.
final class _JalaliDay extends DateTime {
  _JalaliDay(this.jalali)
    : super.fromMillisecondsSinceEpoch(
        jalali.toDateTime().millisecondsSinceEpoch,
      );

  final Jalali jalali;

  @override
  int get year => jalali.year;
  @override
  int get month => jalali.month;
  @override
  int get day => jalali.day;
}

final class JalaliCalendarDelegate extends CalendarDelegate<DateTime> {
  const JalaliCalendarDelegate();

  static Jalali toJalali(DateTime date) =>
      date is _JalaliDay ? date.jalali : Jalali.fromDateTime(date);

  @override
  DateTime now() => dateOnly(DateTime.now());

  @override
  DateTime dateOnly(DateTime date) {
    if (date is _JalaliDay) return date;
    return _JalaliDay(Jalali.fromDateTime(DateUtils.dateOnly(date)));
  }

  @override
  int monthDelta(DateTime startDate, DateTime endDate) =>
      DateUtils.monthDelta(dateOnly(startDate), dateOnly(endDate));

  @override
  DateTime addMonthsToMonthDate(DateTime monthDate, int monthsToAdd) {
    final date = toJalali(monthDate);
    return _JalaliDay(Jalali(date.year, date.month).addMonths(monthsToAdd));
  }

  @override
  DateTime addDaysToDate(DateTime date, int days) =>
      _JalaliDay(toJalali(dateOnly(date)).addDays(days));

  @override
  int firstDayOffset(
    int year,
    int month,
    MaterialLocalizations localizations,
  ) => (getMonth(year, month).weekday - localizations.firstDayOfWeekIndex) % 7;

  @override
  int getDaysInMonth(int year, int month) => Jalali(year, month).monthLength;

  @override
  DateTime getMonth(int year, int month) => getDay(year, month, 1);

  @override
  DateTime getDay(int year, int month, int day) =>
      _JalaliDay(Jalali(year, month, day));

  @override
  String formatMonthYear(DateTime date, MaterialLocalizations localizations) {
    final f = toJalali(date).formatter;
    return '${f.mN} ${f.yyyy}';
  }

  @override
  String formatMediumDate(DateTime date, MaterialLocalizations localizations) =>
      formatShortMonthDay(date, localizations);

  @override
  String formatShortMonthDay(
    DateTime date,
    MaterialLocalizations localizations,
  ) {
    final f = toJalali(date).formatter;
    return '${f.dd} ${f.mN}';
  }

  @override
  String formatShortDate(DateTime date, MaterialLocalizations localizations) {
    final f = toJalali(date).formatter;
    return '${f.dd} ${f.mN} ${f.yyyy}';
  }

  @override
  String formatFullDate(DateTime date, MaterialLocalizations localizations) =>
      '${toJalali(date).formatter.wN} ${formatShortDate(date, localizations)}';

  @override
  String formatCompactDate(DateTime date, MaterialLocalizations localizations) {
    final f = toJalali(date).formatter;
    return '${f.yyyy}/${f.mm}/${f.dd}';
  }

  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    final parts = inputString?.split('/').map(parseExamNumber).toList();
    if (parts case [final int year, final int month, final int day]) {
      try {
        return getDay(year, month, day);
      } on DateException {
        return null;
      }
    }
    return null;
  }

  @override
  String dateHelpText(MaterialLocalizations localizations) => 'yyyy/mm/dd';
}
