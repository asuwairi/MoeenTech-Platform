import '../l10n/app_localizations.dart';

String friendlyDay(DateTime date, S s) {
  final d = DateTime(date.year, date.month, date.day);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final diff = d.difference(today).inDays;
  if (diff == 0) return s.today;
  if (diff == 1) return s.tomorrow;
  if (diff == -1) return s.yesterday;
  if (diff > 1) return s.inDays('$diff');
  return s.daysAgo('${-diff}');
}

String clock(DateTime date) {
  final h = date.hour.toString().padLeft(2, '0');
  final m = date.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String shortDate(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
