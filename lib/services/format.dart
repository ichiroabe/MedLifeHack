import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

/// 経過時間などを「2時間13分」の形にする（分未満は切り捨て）。
String formatDuration(AppLocalizations l, Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  // ちょうど24時間などの間隔設定は「24時間」と出したいので、日表示は2日から
  if (h >= 48) return l.durDays(h ~/ 24, h % 24);
  if (h > 0) return m == 0 ? l.durHoursOnly(h) : l.durHours(h, m);
  return l.durMinutes(m);
}

/// 残り時間用。まだ NG なのに「あと0分」とならないよう、分未満は切り上げる。
String formatRemaining(AppLocalizations l, Duration d) => formatDuration(
  l,
  Duration(minutes: (d.inMilliseconds / Duration.millisecondsPerMinute).ceil()),
);

String formatTime(DateTime t) => DateFormat('H:mm').format(t);

String formatDate(AppLocalizations l, DateTime t) =>
    DateFormat.MMMEd(l.localeName).format(t);

/// [now] と同じ日なら時刻だけ、違う日なら日付も付ける。
String formatWhen(AppLocalizations l, DateTime t, DateTime now) {
  final sameDay =
      t.year == now.year && t.month == now.month && t.day == now.day;
  return sameDay ? formatTime(t) : '${formatDate(l, t)} ${formatTime(t)}';
}
