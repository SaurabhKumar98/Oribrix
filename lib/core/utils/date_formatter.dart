import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String formatDate(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date).toLocal();
      return DateFormat("dd MMM yyyy").format(parsed);
    } catch (_) {
      return "-";
    }
  }

  static String formatDateTime(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date).toLocal();
      return DateFormat("dd MMM yyyy, hh:mm a").format(parsed);
    } catch (_) {
      return "-";
    }
  }

  static String formatTime(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date).toLocal();
      return DateFormat("hh:mm a").format(parsed);
    } catch (_) {
      return "-";
    }
  }

  static String formatFullDate(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date).toLocal();
      return DateFormat("EEEE, dd MMM yyyy").format(parsed);
    } catch (_) {
      return "-";
    }
  }

  static String formatDate2(DateTime? date) {
    if (date == null) {
      return 'Date unavailable';
    }

    final localDate = date.toLocal();

    final day = localDate.day.toString().padLeft(2, '0');

    final month = localDate.month.toString().padLeft(2, '0');

    final year = localDate.year.toString();

    final hour = localDate.hour == 0
        ? 12
        : localDate.hour > 12
        ? localDate.hour - 12
        : localDate.hour;

    final minute = localDate.minute.toString().padLeft(2, '0');

    final period = localDate.hour >= 12 ? 'PM' : 'AM';

    return '$day/$month/$year • $hour:$minute $period';
  }

  static String formatMonthName(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) {
      return value;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
