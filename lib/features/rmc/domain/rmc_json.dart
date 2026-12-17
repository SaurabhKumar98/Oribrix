import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/errors/app_exception.dart';

Map<String, dynamic> rmcMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

List<dynamic> rmcList(dynamic value) {
  if (value is List) return value;
  return const [];
}

String rmcString(dynamic value) {
  if (value == null) return '';
  final text = value.toString().trim();
  if (text.isEmpty || text.toLowerCase() == 'null') return '';
  return text;
}

num? rmcNum(dynamic value) {
  if (value is num) return value;
  if (value == null) return null;
  return num.tryParse(value.toString().trim());
}

void ensureRmcSuccess(Map<String, dynamic> json) {
  if (json['success'] == false) {
    final message = rmcString(json['message']);
    throw AppException(
      message: message.isEmpty
          ? 'Something went wrong. Please try again.'
          : message,
    );
  }
}

String rmcMediaUrl(String raw) {
  final value = raw.trim();
  if (value.isEmpty) return '';
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  if (value.startsWith('/')) return '${ApiConstants.baseUrl}$value';
  return value;
}

String rmcLocationText(dynamic value) {
  if (value == null) return '';
  if (value is String) return rmcString(value);
  if (value is Map) {
    const keys = [
      'formatted',
      'fullAddress',
      'address',
      'line1',
      'area',
      'city',
      'state',
      'name',
    ];
    final parts = <String>[];
    for (final key in keys) {
      final text = rmcString(value[key]);
      if (text.isNotEmpty && !parts.contains(text)) parts.add(text);
    }
    if (parts.isNotEmpty) return parts.join(', ');
  }
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null' || text.startsWith('{')) return '';
  return text;
}

String rmcCategoryText(dynamic value) {
  if (value is Map) {
    return rmcString(value['name'] ?? value['category'] ?? value['label']);
  }
  return rmcString(value);
}
