import 'dart:math';

import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/rmc_pagination.dart';
import 'package:housizy/features/rmc/domain/models/submit_rmc_lead_request.dart';

const _months = [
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

/// Calendar day in India (IST, UTC+5:30). India does not observe daylight saving.
DateTime indiaToday([DateTime? now]) {
  final utc = (now ?? DateTime.now()).toUtc();
  final india = utc.add(const Duration(hours: 5, minutes: 30));
  return DateTime(india.year, india.month, india.day);
}

/// Reads a civil date from `YYYY-MM-DD` without shifting the day through UTC.
DateTime? parseIndiaCalendarDate(String? raw) {
  if (raw == null) return null;
  final match = RegExp(r'(\d{4})-(\d{2})-(\d{2})').firstMatch(raw.trim());
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) return null;
  return date;
}

String formatIndiaDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String formatPourDate(String? raw) {
  final date = parseIndiaCalendarDate(raw);
  if (date == null) {
    final text = raw?.trim() ?? '';
    return text.isEmpty ? '' : text;
  }
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

String rmcStatusLabel(String status) {
  switch (status.trim().toUpperCase()) {
    case 'PENDING':
      return 'Pending';
    case 'IN_PROGRESS':
      return 'In progress';
    case 'SUCCESS':
      return 'Success';
    default:
      final text = status.trim();
      return text.isEmpty ? 'Pending' : text;
  }
}

String normalizeIndianMobile(String raw) {
  var digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 12 && digits.startsWith('91')) {
    digits = digits.substring(2);
  }
  if (digits.length == 11 && digits.startsWith('0')) {
    digits = digits.substring(1);
  }
  return digits;
}

bool isValidIndianMobile(String raw) {
  return RegExp(r'^[6-9]\d{9}$').hasMatch(normalizeIndianMobile(raw));
}

String generateUuidV4([Random? random]) {
  final rng = random ?? Random.secure();
  final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-'
      '${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-'
      '${hex.substring(20)}';
}

bool rmcHasMore({required RmcPagination pagination, required int itemCount}) {
  if (pagination.totalPages > 0) {
    return pagination.page < pagination.totalPages;
  }
  if (pagination.total > 0) return itemCount < pagination.total;
  return pagination.limit > 0 && itemCount >= pagination.limit;
}

bool shouldRefreshRmcListing(int? statusCode, String message) {
  if (statusCode == 409 ||
      statusCode == 401 ||
      statusCode == 403 ||
      statusCode == 404 ||
      (statusCode != null && statusCode >= 500)) {
    return false;
  }
  if (statusCode == 400 || statusCode == 422) return true;
  if (statusCode != null) return false;
  final lower = message.toLowerCase();
  return lower.contains('grade') ||
      lower.contains('pump') ||
      lower.contains('pour') ||
      lower.contains('quantity') ||
      lower.contains('listing');
}

class RmcQuoteDraft {
  final String? gradeKey;
  final String quantityText;
  final String? pumpKey;
  final DateTime? pourDate;
  final String name;
  final String mobile;
  final String siteAddress;

  const RmcQuoteDraft({
    required this.gradeKey,
    required this.quantityText,
    required this.pumpKey,
    required this.pourDate,
    required this.name,
    required this.mobile,
    required this.siteAddress,
  });
}

class RmcSelection {
  final String? gradeKey;
  final String? pumpKey;
  final DateTime? pourDate;

  const RmcSelection({this.gradeKey, this.pumpKey, this.pourDate});
}

RmcSelection reconcileRmcSelection({
  required RmcListing listing,
  required String? gradeKey,
  required String? pumpKey,
  required DateTime? pourDate,
}) {
  final gradeOk = listing.gradeOptions.any((option) => option.key == gradeKey);
  final pumpOk = listing.pumpOptions.any((option) => option.key == pumpKey);
  final earliest = listing.earliestPourDate;
  final dateOk =
      pourDate == null || earliest == null || !pourDate.isBefore(earliest);
  return RmcSelection(
    gradeKey: gradeOk ? gradeKey : null,
    pumpKey: pumpOk ? pumpKey : null,
    pourDate: dateOk ? pourDate : null,
  );
}

bool rmcSelectionCleared({
  required String? previousGrade,
  required String? previousPump,
  required DateTime? previousPourDate,
  required RmcSelection next,
}) {
  return (previousGrade != null && next.gradeKey == null) ||
      (previousPump != null && next.pumpKey == null) ||
      (previousPourDate != null && next.pourDate == null);
}

num? parseRmcQuantity(String text) {
  final value = num.tryParse(text.trim());
  if (value == null || value <= 0 || value.isNaN || value.isInfinite) {
    return null;
  }
  if (value == value.roundToDouble()) return value.toInt();
  return value;
}

String? validateRmcQuote({
  required RmcListing listing,
  required RmcQuoteDraft draft,
}) {
  if (listing.gradeOptions.isEmpty) {
    return 'Concrete grades are not available for this provider.';
  }
  if (draft.gradeKey == null ||
      !listing.gradeOptions.any((option) => option.key == draft.gradeKey)) {
    return 'Select a concrete grade.';
  }
  if (parseRmcQuantity(draft.quantityText) == null) {
    return 'Enter a quantity greater than 0.';
  }
  if (listing.pumpOptions.isEmpty) {
    return 'Pump options are not available for this provider.';
  }
  if (draft.pumpKey == null ||
      !listing.pumpOptions.any((option) => option.key == draft.pumpKey)) {
    return 'Select a pump option.';
  }
  final earliest = listing.earliestPourDate;
  if (draft.pourDate == null) return 'Select a pour date.';
  if (earliest != null && draft.pourDate!.isBefore(earliest)) {
    return 'Select a pour date on or after ${formatPourDate(formatIndiaDate(earliest))}.';
  }
  if (draft.name.trim().isEmpty) return 'Enter your name.';
  if (!isValidIndianMobile(draft.mobile)) {
    return 'Enter a valid 10-digit mobile number.';
  }
  if (draft.siteAddress.trim().isEmpty) return 'Enter the site address.';
  return null;
}

SubmitRmcLeadRequest buildRmcLeadRequest({
  required RmcListing listing,
  required RmcQuoteDraft draft,
  required String submissionId,
}) {
  final grade = listing.gradeOptions
      .firstWhere((option) => option.key == draft.gradeKey)
      .submitted;
  final pump = listing.pumpOptions
      .firstWhere((option) => option.key == draft.pumpKey)
      .submitted;
  return SubmitRmcLeadRequest(
    listingId: listing.id,
    submissionId: submissionId,
    grade: grade,
    quantity: parseRmcQuantity(draft.quantityText)!,
    pump: pump,
    pourDate: formatIndiaDate(draft.pourDate!),
    name: draft.name.trim(),
    mobile: normalizeIndianMobile(draft.mobile),
    siteAddress: draft.siteAddress.trim(),
  );
}

String formatRmcQuantity(num? quantity, String unit) {
  if (quantity == null) return unit;
  final text = quantity == quantity.roundToDouble()
      ? quantity.toInt().toString()
      : quantity.toString();
  if (unit.trim().isEmpty) return text;
  return '$text ${unit.trim()}';
}
