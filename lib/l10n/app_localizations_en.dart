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
  String get undo => 'Undo';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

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

  @override
  String get settings => 'Settings';

  @override
  String get addManually => 'Enter manually';

  @override
  String get importFromPhoto => 'Import medication record';

  @override
  String get fieldUsage => 'Directions (optional)';

  @override
  String get fieldUsageHint => 'e.g. 3 times a day after meals';

  @override
  String get aiSettings => 'AI (Gemini)';

  @override
  String get aiSettingsBody =>
      'Used to read photos of your medication record and to get medicine summaries. Not needed otherwise.';

  @override
  String get apiKey => 'Gemini API key';

  @override
  String get apiKeyHelp =>
      'Get one from Google AI Studio (aistudio.google.com). It is stored encrypted on this device. Save an empty value to delete it.';

  @override
  String get showKey => 'Show key';

  @override
  String get hideKey => 'Hide key';

  @override
  String get model => 'Model';

  @override
  String get fetchModels => 'Choose from available models';

  @override
  String get settingsSaved => 'Settings saved';

  @override
  String get noApiKey => 'Register a Gemini API key in Settings first';

  @override
  String get openSettings => 'Open settings';

  @override
  String get importPrivacy =>
      'Photos are sent to the Google Gemini API. On the free tier, Google may use them to improve its products and people may review them, and Google asks you not to submit personal or sensitive information. A paid-tier API key is recommended. Keep names and birth dates out of the photo.';

  @override
  String get takePhoto => 'Camera';

  @override
  String get pickPhotos => 'Gallery';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get analyze => 'Send and read';

  @override
  String get analyzing => 'Reading…';

  @override
  String get importFailed => 'Could not read the photo';

  @override
  String get cannotPick => 'Could not get the photo';

  @override
  String get noMedicineFound =>
      'No medicines found. Try again in good light with the text in focus.';

  @override
  String get reviewNote =>
      'AI can misread. Always compare with the original record.';

  @override
  String get importTarget => 'Import as';

  @override
  String get targetNew => 'New medicine';

  @override
  String targetExisting(String name) {
    return 'Existing: $name';
  }

  @override
  String get approveChanges => 'Check the items to overwrite';

  @override
  String get noChanges => 'Same as registered. Nothing to change.';

  @override
  String currentValue(String value) {
    return 'Now: $value';
  }

  @override
  String newValue(String value) {
    return 'New: $value';
  }

  @override
  String get notSet => 'Not set';

  @override
  String get labelName => 'Medicine name';

  @override
  String get labelDose => 'Amount per dose';

  @override
  String get labelUsage => 'Directions';

  @override
  String get labelInterval => 'Interval';

  @override
  String get labelMax => 'Max doses in 24 hours';

  @override
  String get intervalMissing =>
      'The record does not state an interval. Check with your doctor or pharmacist and enter it.';

  @override
  String get applyImport => 'Import';

  @override
  String get nothingSelected => 'Nothing selected to import';

  @override
  String imported(int added, int updated) {
    return '$added added, $updated updated';
  }

  @override
  String get importCamera => 'Scan record with camera';

  @override
  String get importGallery => 'Choose record photos';

  @override
  String get trackMedicine => 'Evaluate OK / NG';

  @override
  String get trackMedicineBody =>
      'Evaluated from the time since the last dose. An interval is required.';

  @override
  String get importUntrackedNote =>
      'New medicines are added as \"Not evaluated\". Afterwards, use the Medicines tab to put them in a group or start evaluating OK / NG.';

  @override
  String get importQr => 'Scan medication QR code';

  @override
  String get qrHint =>
      'Place the QR codes from the pharmacy one at a time in the frame';

  @override
  String qrProgress(int read, int total) {
    return 'Read $read of $total. Show the next QR code';
  }

  @override
  String get qrNotNotebook => 'This is not a medication record QR code';

  @override
  String get qrNoMedicine => 'This QR code contains no medicines';

  @override
  String get cameraDenied =>
      'The camera is not available. Allow camera access for MedLifeHack in system settings.';

  @override
  String get retry => 'Try again';

  @override
  String get reviewNoteQr =>
      'Compare with the original record. QR code data is processed only on this device.';

  @override
  String get reviewTitle => 'Review medicines';

  @override
  String get addGroup => 'Create a group';

  @override
  String get editGroup => 'Edit group';

  @override
  String get groupName => 'Group name';

  @override
  String get groupPresets =>
      'On waking,After breakfast,After lunch,After dinner,Bedtime';

  @override
  String get groupMedicines => 'Medicines to record together';

  @override
  String get groupNote =>
      'A medicine can be in several groups. Medicines marked \"Not evaluated\" can be recorded, but no OK / NG is shown.';

  @override
  String get errGroupEmpty => 'Select at least one medicine';

  @override
  String get deleteGroupBody => 'Medicines and dose records are kept.';

  @override
  String get notEvaluated => 'Not evaluated';

  @override
  String takeGroupNow(int count) {
    return 'Took all $count now';
  }

  @override
  String groupRecorded(String name, int count, String time) {
    return 'Recorded $name ($count) at $time';
  }

  @override
  String get groupNgTitle => 'Some medicines are not due yet';

  @override
  String get recordExceptNg => 'Record all except NG';

  @override
  String get recordAll => 'Record all including NG';

  @override
  String get navMedicines => 'Medicines';

  @override
  String get groups => 'Groups';

  @override
  String get groupsBody =>
      'The groups you create here appear on the Record tab. A group can contain a single medicine.';

  @override
  String get medicinesBody =>
      'Turn on the switch to evaluate OK / NG (an interval is required).';

  @override
  String get noGroup => 'No group (not shown on the Record tab)';

  @override
  String get homeNoMedicine =>
      'Add medicines and create a group on the Medicines tab to record doses here';

  @override
  String get homeNoGroup =>
      'Doses are recorded by group. Create a group such as \"After breakfast\" on the Medicines tab';

  @override
  String get openMedicines => 'Open the Medicines tab';

  @override
  String get ungrouped =>
      'Some medicines cannot be recorded because they are not in a group';

  @override
  String get fieldHospital => 'Prescribed by (optional)';

  @override
  String get fieldHospitalHint => 'e.g. City Hospital, Internal Medicine';

  @override
  String get labelHospital => 'Prescribed by';

  @override
  String prescribedBy(String name) {
    return 'From: $name';
  }

  @override
  String get fieldSummary => 'About this medicine (optional)';

  @override
  String get askSummary => 'Get a summary from AI by name';

  @override
  String get summaryAsking => 'Looking up…';

  @override
  String get summaryPrivacy =>
      'Only the medicine name is sent to the Google Gemini API. ';

  @override
  String get summaryNote =>
      'AI can be wrong. Check the package insert or ask your pharmacist for accurate information.';

  @override
  String get summaryOverwrite => 'The current text will be overwritten.';

  @override
  String get summaryByAi => '[Summary by AI]';

  @override
  String get summaryCautions => '■ Cautions';

  @override
  String get summarySideEffects => '■ Main side effects';

  @override
  String summaryUnknown(String name) {
    return 'No summary found for \"$name\". Check that the name is correct.';
  }

  @override
  String get summaryFailed => 'Could not get the summary';

  @override
  String get aiLanguage => 'English';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Auto';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get appearanceBody => '\"Auto\" follows the device setting.';
}
