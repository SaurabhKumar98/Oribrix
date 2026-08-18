import 'package:flutter/material.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openDocument(BuildContext context, String documentUrl) async {
  final url = documentUrl.trim();

  if (url.isEmpty) {
    return;
  }

  final uri = Uri.tryParse(url);

  if (uri == null || !uri.hasScheme) {
    AppToast.error(context, "Invalid document URL");

    return;
  }

  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      AppToast.error(context, 'Unable to open document');
    }
  } catch (e) {
    debugPrint('Open document error: $e');

    if (context.mounted) {
      AppToast.error(context, 'Unable to open document');
    }
  }
}
