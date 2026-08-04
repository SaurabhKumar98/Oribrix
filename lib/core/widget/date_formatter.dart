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
}
