// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navRecord => 'Record';

  @override
  String get navHistory => 'History';

  @override
  String get navStats => 'Charts';

  @override
  String get addMedicine => 'Add medicine';

  @override
  String get editMedicine => 'Edit medicine';

  @override
  String get emptyMedicines => 'Add a medicine to start recording';

  @override
  String get emptyHistory => 'No doses recorded yet';

  @override
  String get statusOk => 'OK to take';

  @override
  String get statusNg => 'Do not take';

  @override
  String remaining(String time) {
    return '$time left';
  }

  @override
  String nextAt(String time) {
    return 'Can be taken from $time';
  }

  @override
  String get elapsedLabel => 'Since last dose';

  @override
  String get lastDoseLabel => 'Last dose';

  @override
  String get noDoseYet => 'No dose recorded yet';

  @override
  String get count24hLabel => 'Last 24 hours';

  @override
  String count24h(int count) {
    return '$count';
  }

  @override
  String count24hMax(int count, int max) {
    return '$count / $max';
  }

  @override
  String get reasonLimit => '24-hour limit reached';

  @override
  String intervalInfo(String time) {
    return 'At least $time apart';
  }

  @override
  String get takeNow => 'Taken now';

  @override
  String get takeAt => 'Record another time';

  @override
  String recorded(String name, String time) {
    return 'Recorded $name at $time';
  }

  @override
  String get undo => 'Undo';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get ngConfirmTitle => 'It is not time yet';

  @override
  String ngConfirmBody(String name, String time, String remaining) {
    return '$name should not be taken until $time ($remaining left). Record a dose anyway?';
  }

  @override
  String get recordAnyway => 'Record anyway';

  @override
  String get futureError => 'A future time cannot be recorded';

  @override
  String get fieldName => 'Medicine name';

  @override
  String get fieldDose => 'Amount per dose (optional)';

  @override
  String get fieldDoseHint => 'e.g. 1 tablet';

  @override
  String get fieldIntervalHours => 'Interval (hours)';

  @override
  String get fieldIntervalMinutes => 'Minutes';

  @override
  String get fieldMax => 'Max doses in 24 hours (optional)';

  @override
  String get errName => 'Enter a name';

  @override
  String get errInterval => 'Must be 1 minute or more';

  @override
  String get errMinutes => '0-59';

  @override
  String get errMax => 'Enter 1 or more';

  @override
  String get disclaimer =>
      'OK / NG is only a guide based on the interval and limit you set. Follow your doctor, pharmacist or the package leaflet.';

  @override
  String deleteMedicineTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String deleteMedicineBody(int count) {
    return 'All $count recorded doses will be deleted too. This cannot be undone.';
  }

  @override
  String get doseDeleted => 'Dose deleted';

  @override
  String get editTime => 'Change time';

  @override
  String get periodDay => 'Day';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get previousPeriod => 'Previous';

  @override
  String get nextPeriod => 'Next';

  @override
  String get allMedicines => 'All medicines';

  @override
  String get totalDoses => 'Doses';

  @override
  String get peakHour => 'Busiest hour';

  @override
  String timesCount(int count) {
    return '$count';
  }

  @override
  String hourRange(int from) {
    return '$from:00';
  }

  @override
  String get chartByDay => 'Doses per day';

  @override
  String get chartByHour => 'Doses by hour';

  @override
  String get noData => 'No doses in this period';

  @override
  String get showTable => 'Show as table';

  @override
  String durDays(int d, int h) {
    return '${d}d ${h}h';
  }

  @override
  String durHours(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String durHoursOnly(int h) {
    return '${h}h';
  }

  @override
  String durMinutes(int m) {
    return '${m}m';
  }
}
