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

  static String formatTimeAgo(String? date) {
    if (date == null || date.isEmpty) return "-";

    try {
      final parsed = DateTime.parse(date).toLocal();
      final now = DateTime.now();

      final difference = now.difference(parsed);

      if (difference.isNegative) {
        return "Just now";
      }

      if (difference.inSeconds < 10) {
        return "Just now";
      }

      if (difference.inSeconds < 60) {
        return "${difference.inSeconds}s ago";
      }

      if (difference.inMinutes < 60) {
        return difference.inMinutes == 1
            ? "1 min ago"
            : "${difference.inMinutes} mins ago";
      }

      if (difference.inHours < 24) {
        return difference.inHours == 1
            ? "1 hr ago"
            : "${difference.inHours} hrs ago";
      }

      if (difference.inDays < 7) {
        return difference.inDays == 1
            ? "1 day ago"
            : "${difference.inDays} days ago";
      }

      if (difference.inDays < 30) {
        final weeks = difference.inDays ~/ 7;

        return weeks == 1 ? "1 week ago" : "$weeks weeks ago";
      }

      if (difference.inDays < 365) {
        final months = difference.inDays ~/ 30;

        return months == 1 ? "1 month ago" : "$months months ago";
      }

      final years = difference.inDays ~/ 365;

      return years == 1 ? "1 year ago" : "$years years ago";
    } catch (_) {
      return "-";
    }
  }
}
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(DateTime? d) =>
    d == null ? '-' : '${d.day} ${_months[d.month - 1]} ${d.year}';