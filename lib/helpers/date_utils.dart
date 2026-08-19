/// Shared date-formatting helpers so screens don't hand-roll date strings.
class AppDateUtils {
  static const _short = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const _long = [
    '', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  /// "2026-04-18" → "18 Apr 2026"
  static String formatShort(String raw) => _format(raw, _short);

  /// "2026-04-18" → "18 April 2026"
  static String formatLong(String raw) => _format(raw, _long);

  /// Date range, short months:
  /// same year      → "18 Apr – 20 Apr 2026"
  /// different year → "28 Dec 2026 – 2 Jan 2027"
  /// end empty / same day / unparseable → "18 Apr 2026"
  static String formatRangeShort(String rawStart, String rawEnd) =>
      _formatRange(rawStart, rawEnd, _short);

  /// Date range, long months: "18 April – 20 April 2026"
  static String formatRangeLong(String rawStart, String rawEnd) =>
      _formatRange(rawStart, rawEnd, _long);

  /// Any ISO-8601 timestamp → "April 2026" (month + year only).
  static String formatMonthYear(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_long[dt.month]} ${dt.year}';
    } catch (_) {
      return raw;
    }
  }

  /// Any ISO-8601 timestamp → "18 Apr 2026, 03:45 PM"
  static String formatDateTime(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      final date = '${dt.day} ${_short[dt.month]} ${dt.year}';
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final min  = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour < 12 ? 'AM' : 'PM';
      return '$date, $hour:$min $ampm';
    } catch (_) {
      return raw;
    }
  }

  static String _formatRange(String rawStart, String rawEnd, List<String> months) {
    // Dates can arrive as "YYYY-MM-DD HH:mm:ss" — keep the date part only.
    final startStr = rawStart.split(' ').first;
    final endStr   = rawEnd.split(' ').first;

    final start = DateTime.tryParse(startStr);
    final end   = DateTime.tryParse(endStr);
    if (start == null || end == null || !end.isAfter(start)) {
      return _format(startStr, months);
    }

    final endPart = '${end.day} ${months[end.month]} ${end.year}';
    final startPart = start.year == end.year
        ? '${start.day} ${months[start.month]}'
        : '${start.day} ${months[start.month]} ${start.year}';
    return '$startPart – $endPart';
  }

  static String _format(String raw, List<String> months) {
    try {
      final parts = raw.split('-');
      if (parts.length != 3) return raw;
      final day   = int.parse(parts[2]);
      final month = int.parse(parts[1]);
      return '$day ${months[month]} ${parts[0]}';
    } catch (_) {
      return raw;
    }
  }
}
