import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// 過去の日時を選ばせる。キャンセル時と未来の時刻を選んだときは null。
Future<DateTime?> pickPastTime(BuildContext context, DateTime initial) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = AppLocalizations.of(context).futureError;
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    initialDate: initial.isAfter(now) ? now : initial,
    firstDate: DateTime(2000),
    lastDate: now,
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  if (time == null) return null;
  final picked = DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  if (picked.isAfter(DateTime.now())) {
    messenger.showSnackBar(SnackBar(content: Text(message)));
    return null;
  }
  return picked;
}
