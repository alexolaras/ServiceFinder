import '../../l10n/generated/app_localizations.dart';

class LocalizedDateFormatter {
  const LocalizedDateFormatter._();

  static String weekday(AppLocalizations l10n, int weekday) =>
      switch (weekday) {
        DateTime.monday => l10n.weekday_monday,
        DateTime.tuesday => l10n.weekday_tuesday,
        DateTime.wednesday => l10n.weekday_wednesday,
        DateTime.thursday => l10n.weekday_thursday,
        DateTime.friday => l10n.weekday_friday,
        DateTime.saturday => l10n.weekday_saturday,
        _ => l10n.weekday_sunday,
      };

  static String month(AppLocalizations l10n, int month) => switch (month) {
        DateTime.january => l10n.month_january,
        DateTime.february => l10n.month_february,
        DateTime.march => l10n.month_march,
        DateTime.april => l10n.month_april,
        DateTime.may => l10n.month_may,
        DateTime.june => l10n.month_june,
        DateTime.july => l10n.month_july,
        DateTime.august => l10n.month_august,
        DateTime.september => l10n.month_september,
        DateTime.october => l10n.month_october,
        DateTime.november => l10n.month_november,
        _ => l10n.month_december,
      };

  static String monthShort(AppLocalizations l10n, int month) =>
      switch (month) {
        DateTime.january => l10n.month_short_jan,
        DateTime.february => l10n.month_short_feb,
        DateTime.march => l10n.month_short_mar,
        DateTime.april => l10n.month_short_apr,
        DateTime.may => l10n.month_short_may,
        DateTime.june => l10n.month_short_jun,
        DateTime.july => l10n.month_short_jul,
        DateTime.august => l10n.month_short_aug,
        DateTime.september => l10n.month_short_sep,
        DateTime.october => l10n.month_short_oct,
        DateTime.november => l10n.month_short_nov,
        _ => l10n.month_short_dec,
      };

  /// e.g. "Monday, January 5, 2026" / "Luni, ianuarie 5, 2026"
  static String fullDate(AppLocalizations l10n, DateTime dt) {
    return '${weekday(l10n, dt.weekday)}, ${month(l10n, dt.month)} ${dt.day}, ${dt.year}';
  }

  /// e.g. "Jan 5, 2026" / "ian. 5, 2026"
  static String shortDate(AppLocalizations l10n, DateTime dt) {
    return '${monthShort(l10n, dt.month)} ${dt.day}, ${dt.year}';
  }

  /// Looks up an English day key (Monday..Sunday) and returns the localized weekday name.
  static String weekdayFromEnglishKey(AppLocalizations l10n, String key) =>
      switch (key) {
        'Monday' => l10n.weekday_monday,
        'Tuesday' => l10n.weekday_tuesday,
        'Wednesday' => l10n.weekday_wednesday,
        'Thursday' => l10n.weekday_thursday,
        'Friday' => l10n.weekday_friday,
        'Saturday' => l10n.weekday_saturday,
        'Sunday' => l10n.weekday_sunday,
        _ => key,
      };
}
