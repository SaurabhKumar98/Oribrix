import 'dart:convert';

/// Pulls a readable error from whatever the server returned — JSON body,
/// plain text, or HTML gateway pages — without dumping raw markup.
String? extractApiErrorMessage(dynamic data) {
  if (data == null) return null;

  if (data is Map) {
    final map = Map<String, dynamic>.from(data);
    for (final key in const [
      'message',
      'error',
      'msg',
      'detail',
      'errorMessage',
      'error_description',
    ]) {
      final value = map[key];
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isNotEmpty && !_looksLikeHtml(text)) {
        return text;
      }
    }

    final errors = map['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first?.toString().trim() ?? '';
      if (first.isNotEmpty && !_looksLikeHtml(first)) return first;
    }
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) {
        final text = first.first.toString().trim();
        if (text.isNotEmpty) return text;
      } else {
        final text = first?.toString().trim() ?? '';
        if (text.isNotEmpty) return text;
      }
    }
    return null;
  }

  if (data is List && data.isNotEmpty) {
    return extractApiErrorMessage(data.first);
  }

  if (data is! String) return null;

  final text = data.trim();
  if (text.isEmpty) return null;

  // Backend sometimes returns a JSON string body.
  if (text.startsWith('{') || text.startsWith('[')) {
    try {
      return extractApiErrorMessage(jsonDecode(text));
    } catch (_) {}
  }

  if (_looksLikeHtml(text)) {
    return _messageFromHtml(text);
  }

  // Plain server text — keep it, but don't flood the UI.
  return text.length > 280 ? '${text.substring(0, 277)}...' : text;
}

bool _looksLikeHtml(String text) {
  final lower = text.toLowerCase();
  return lower.contains('<html') ||
      lower.contains('<!doctype') ||
      lower.contains('<head') ||
      lower.contains('<body') ||
      (lower.contains('<title') && lower.contains('</title>'));
}

String? _messageFromHtml(String html) {
  final title = RegExp(
    r'<title[^>]*>(.*?)</title>',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(html)?.group(1);

  final h1 = RegExp(
    r'<h1[^>]*>(.*?)</h1>',
    caseSensitive: false,
    dotAll: true,
  ).firstMatch(html)?.group(1);

  for (final raw in [title, h1]) {
    final cleaned = _stripTags(raw ?? '').trim();
    if (cleaned.isNotEmpty) return cleaned;
  }

  return null;
}

String _stripTags(String value) {
  return value
      .replaceAll(RegExp(r'<[^>]*>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
