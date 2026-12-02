import 'package:intl/intl.dart';

/// Helper untuk menampilkan tanggal dan waktu dalam format Indonesia.
///
/// Catatan: locale `id` diinisialisasi di `main.dart` melalui
/// `initializeDateFormatting('id')`.
class DateHelpers {
  DateHelpers._();

  static String formatFullDate(DateTime date) =>
      DateFormat('EEEE, d MMMM yyyy', 'id').format(date);

  static String formatDate(DateTime date) =>
      DateFormat('d MMMM yyyy', 'id').format(date);

  static String formatShortDate(DateTime date) =>
      DateFormat('d MMM yyyy', 'id').format(date);

  static String formatTime(DateTime date) => DateFormat('HH:mm').format(date);

  static String formatDateTime(DateTime date) =>
      '${formatDate(date)} • ${formatTime(date)}';

  static String formatTimeRange(DateTime start, DateTime end) =>
      '${formatTime(start)} - ${formatTime(end)}';

  /// Contoh: "2 Desember 2026 • 08:00 - 11:00".
  static String formatSessionSchedule(DateTime start, DateTime end) =>
      '${formatDate(start)} • ${formatTimeRange(start, end)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Label hari yang ramah pengguna: Hari ini, Besok, Kemarin, atau tanggal.
  static String dayLabel(DateTime date) {
    final DateTime now = DateTime.now();
    if (isSameDay(date, now)) return 'Hari ini';
    if (isSameDay(date, now.add(const Duration(days: 1)))) return 'Besok';
    if (isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return 'Kemarin';
    }
    return formatDate(date);
  }

  /// Waktu relatif singkat untuk aktivitas terakhir.
  static String relativeTime(DateTime date) {
    final Duration difference = DateTime.now().difference(date);
    if (difference.inMinutes < 1) return 'Baru saja';
    if (difference.inMinutes < 60) return '${difference.inMinutes} menit lalu';
    if (difference.inHours < 24) return '${difference.inHours} jam lalu';
    if (difference.inDays < 7) return '${difference.inDays} hari lalu';
    return formatDate(date);
  }
}
